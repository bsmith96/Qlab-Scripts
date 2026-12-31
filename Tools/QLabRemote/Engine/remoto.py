from consulta import ask
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from meters import Peaks
peaks=Peaks()
meter_routes={}
import json,secrets,time,re
from http.server import BaseHTTPRequestHandler,HTTPServer

import os
import ipaddress
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'Shared'))
import ShowControl as sc
if __name__=='__main__':
    import engine
    if os.getenv('QLAB_MANAGED')!='1':
        os.execv(str(engine.base.parent/'remote'),['remote','start'])
    guard=engine.lock('engine.lock')
    if not guard:sys.exit('Engine running.')
projects=ask('/workspaces')['data']
if not projects:sys.exit('Open the workspace in QLab.')
ws=projects[0]
if os.getenv('QLAB_WORKSPACE'):
    ws=next(w for w in projects if w['uniqueID']==os.environ['QLAB_WORKSPACE'])
elif len(projects)>1:
    for i,item in enumerate(projects,1):print(i,item['displayName'])
    index=int(input('Workspace number: '))
    if not 1<=index<=len(projects):sys.exit('Invalid selection')
    ws=projects[index-1]
peer=os.getenv('QLAB_BACKUP')
from access import Access,PAGES
auth=Access({})
if peer:
    remote=ipaddress.IPv4Address(peer)
    if not remote.is_private or remote.is_loopback or remote.is_unspecified:sys.exit('Use the private IP of the second Mac.')
print('Workspace ID',ws['uniqueID'])
prefix='/workspace/'+ws['uniqueID']
deadline=0
epoch=secrets.token_hex(12)
def workspace_menu(d):
    global ws,prefix,deadline,epoch
    choices=ask('/workspaces')['data']
    wanted=d.get('workspace')
    if wanted and wanted!=ws['uniqueID']:
        if d.get('epoch')!=epoch:raise ValueError('Selection expired. Refresh the list.')
        item=next((w for w in choices if w['uniqueID']==wanted),None)
        if not item:raise ValueError('Workspace closed')
        path='/workspace/'+sc.uid(wanted)
        check=ask(path+'/cueLists')
        if check.get('status')!='ok' or not any(x['type']=='Cue List' for x in check['data']):
            raise ValueError('Check OSC access and workspace cue lists')
        import engine,manager_ab
        guard=engine.lock('command.lock')
        if not guard:raise ValueError('Engine busy. Try again.')
        with guard:
            cfg=engine.settings()
            session=json.loads(engine.state.read_text())
            engine.save(engine.config,dict(cfg,workspace=wanted))
            try:engine.save(engine.state,dict(session,workspace=wanted))
            except Exception:
                engine.save(engine.config,cfg)
                raise
            ws,prefix,deadline=item,path,0
            import monitor
            monitor.loaded.clear()
            restore_permissions()
            auth.sessions.clear()
            manager_ab.pending=None
            epoch=secrets.token_hex(12)
    return dict(epoch=epoch,current=ws['uniqueID'],items=[[w['uniqueID'],w.get('displayName',w['uniqueID'])] for w in choices])

def read(path):
    r=ask(prefix+path)
    if r['status']!='ok':raise ValueError('Check QLab OSC permissions')
    return r['data']

def flatten(items,depth=0):
    for x in items:
        yield dict(id=x['uniqueID'],name=x['listName'],num=x['number'],type=x['type'],depth=depth,color=x.get('colorName/live') or x.get('colorName'),armed=x.get('armed',True),flag=x.get('flagged'),broken=x.get('isBroken',False),group=x['type']=='Group' or bool(x.get('cues')),continueMode=x.get('continueMode'))
        yield from flatten(x.get('cues',[]),depth+1)

def seek_to(d,rows,head):
    cid=sc.uid(d['target'])
    import monitor
    ids=[c.get('uniqueID') for c in read('/selectedCues') or []]
    cue=monitor.media_for(monitor.selected(rows,head,ids),rows,read)
    if not cue or cid!=cue['id'] or cue['type'] not in ('Audio','Video'):
        raise ValueError('Media changed. Check the waveform.')
    path='/cue_id/'+cid+'/'
    duration=float(read(path+'currentDuration') or read(path+'duration'))
    ratio=float(d['ratio'])
    if not (0<=ratio<1 and 0<duration<1e9):raise ValueError('Invalid position')
    def command(name,*values):
        sc.osc('127.0.0.1',prefix+path+name,*values,fire=True)
    resume=bool(read(path+'isRunning')) and not read(path+'isPaused')
    position=duration*ratio
    if not resume:
        command('loadActionAt',position)
        monitor.loaded[epoch,cid]=position
        return
    command('pause')
    try:
        for _ in range(20):
            if read(path+'isPaused'):break
            time.sleep(.015)
        else:raise ValueError('QLab did not confirm pause')
        time.sleep(.04)
        command('loadActionAt',position)
        for _ in range(10):
            time.sleep(.02)
            if abs(float(read(path+'actionElapsed'))-position)<.25:return
        raise ValueError('Check the media position in QLab.')
    finally:
        command('resume')

def edit_cue(d,rows):
    import monitor,math
    field=d.get('field')
    target=sc.uid(d['target'])
    if field not in ('name','number','notes','target','targetMode','flagged','duration','preWait','postWait','continueMode') or not any(c['id']==target for c in rows):
        raise ValueError('Check the cue and field.')
    if read('/showMode') not in (False,0):raise ValueError('Exit Show Mode to edit.')
    base='/cue_id/'+target+'/'
    if field=='target':
        kind=next(c['type'] for c in rows if c['id']==target)
        if kind in ('Audio','Video','MIDI File'):
            field='fileTarget'
        else:
            try:patch=read(base+'targetMode')==1
            except ValueError:patch=False
            field='patchTargetID' if patch else 'cueTargetNumber'
        if 'value' in d and d.get('targetField')!=field:raise ValueError('Target type changed.')
    path=base+field
    try:old=read(path)
    except ValueError:
        if field=='targetMode':raise ValueError('This cue cannot switch between cue and patch.')
        raise
    if 'value' not in d:return dict(value=old,targetField=field)
    if old!=d.get('previous'):raise ValueError('Field changed in QLab. Reopen it.')
    value=d['value']
    if field in ('name','number','notes','fileTarget','cueTargetNumber','patchTargetID'):
        if not isinstance(value,str) or len(value)>(8192 if field=='notes' else 1024) or chr(0) in value:
            raise ValueError('Invalid or overly long text.')
        if field=='fileTarget' and (not Path(value).is_absolute() or not Path(value).is_file()):
            raise ValueError('Enter the full path of a file on this Mac.')
    elif field=='flagged':
        if type(value)!=bool:raise ValueError('Invalid flag.')
    elif field=='targetMode':
        if type(value)!=int or value not in (0,1):raise ValueError('Invalid target type.')
    elif field=='continueMode':
        if type(value)!=int or value not in (0,1,2):raise ValueError('Invalid continue mode.')
    else:
        if type(value) not in (float,int) or not math.isfinite(value) or not 0<=value<=1e7:raise ValueError('Invalid time.')
        value=float(value)
    sc.osc('127.0.0.1',prefix+path,value,fire=True)
    monitor.cache.pop((epoch,target),None)
    time.sleep(.05)
    actual=read(path)
    if actual!=value and not (type(value)==float and isinstance(actual,(int,float)) and abs(actual-value)<.005):
        raise ValueError('QLab did not confirm the value. Check the cue and Edit permission.')
    return dict(value=actual)

cart_cache={}
def cart_layout(uid,rows):
    ids=tuple(c['id'] for c in rows)
    cached=cart_cache.get(uid)
    if not cached or cached[:2]!=(epoch,ids) or time.monotonic()-cached[2]>10:
        try:
            cols=int(read('/cue_id/'+sc.uid(uid)+'/cartColumns'))
            height=int(read('/cue_id/'+sc.uid(uid)+'/cartRows'))
            coords=[read('/cue_id/'+sc.uid(i)+'/cartPosition') for i in ids]
            if not 1<=cols<=128 or any(not (1<=r<=256 and 1<=c<=cols) for r,c in coords):return 0
            cart_cache[uid]=cached=(epoch,ids,time.monotonic(),cols,coords,height)
        except (TypeError,ValueError,OSError,KeyError):return 0
    for row,pos in zip(rows,cached[4]):row['pos']=pos
    return cached[3]

def prepare_script(cue):
    if cue['type']!='Script':return
    import subprocess
    source='''tell application id "com.figure53.QLab.5"
      if (unique ID of front workspace) is not "%s" then return "wrong"
      if (count of workspaces) > 1 and not frontmost then
        activate
        repeat 20 times
          if frontmost then exit repeat
          delay 0.025
        end repeat
        if not frontmost then return "inactive"
      end if
      return unique ID of front workspace
    end tell''' % sc.uid(ws['uniqueID'])
    result=subprocess.run(['osascript','-e',source],capture_output=True,text=True,timeout=3)
    if result.stdout.strip()!=ws['uniqueID']:
        raise ValueError('Bring the engine workspace to the front in QLab and check Automation permission.')

def patch_channels(d,p):
    outputs=len(p.get('routing',[]))
    inputs=int(p.get('cueOutputChannels') or 0)
    if not outputs:return {}
    base=sc.patch_path(p)+'/level/'
    def level(i,j):
        try:return sc.db(read(base+f'{i}/{j}/live'))
        except (ValueError,TypeError):return None
    channel=d.get('channel')
    if channel is not None:
        if peer or 'level' not in d:raise PermissionError()
        i,j=channel
        if type(i)!=int or type(j)!=int or not (0<=i<=inputs and 1<=j<=outputs):raise ValueError('Invalid channel')
        v=sc.db(d['level'])
        old=level(i,j)
        if old is None or not -120<=v<=12 or abs(old-float(d['previous']))>.001:raise ValueError('Value invalid or changed in QLab.')
        sc.osc('127.0.0.1',prefix+base+f'{i}/{j}/live',float(v),fire=True)
        time.sleep(.05)
        actual=level(i,j)
        if actual is None or abs(actual-v)>.05:raise ValueError('Check the LIVE level in QLab.')
    i=d.get('input',1)
    if type(i)!=int or not 1<=i<=inputs:i=1
    return dict(outputs=[level(0,j) for j in range(1,outputs+1)],inputs=inputs,input=i,
                routes=[level(i,j) for j in range(1,outputs+1)] if inputs else [])

def run(d):
    global deadline
    if peer and 'xy' in d:raise ValueError('Read-only A/B monitor')
    if d.get('action')=='panic':
        if peer or d.get('tab')!='show':raise ValueError('Read only')
        sc.osc('127.0.0.1',prefix+'/panic',fire=True)
        import monitor
        monitor.loaded.clear()
        return {'sent':True}
    if d.get('tab')=='volume':
        if d.get('meters') is True:
            route=meter_routes.get((ws['uniqueID'],d.get('patch')))
            return dict(meters=peaks.read(*route) if route and not peer else [])
        patches=read('/settings/audio/patchList') or []
        meter_routes.clear()
        for p in patches:
            meter_routes[ws['uniqueID'],p['uniqueID']]=(p['name'],p.get('routing') or [])
        options=[[p['uniqueID'],p['name']] for p in patches]
        patch=d.get('patch')
        if not patch and options:
            patch=next((i for i,n in options if n=='OUT 1-2' or n.startswith('OUT 1-2 - ')),options[0][0])
        if patch and patch not in [i for i,n in options]:raise ValueError('Patch removed. Refresh selection.')
        channels=patch_channels(d,next(p for p in patches if p['uniqueID']==patch)) if patch else {}
        if 'level' in d and 'channel' not in d:
            if peer or not patch:raise PermissionError()
            sc.local('write',ws['uniqueID'],patch,d['previous'],d['level'],remote=True)
        return dict(**channels,workspace=ws['displayName'],patches=options,patch=patch,level=sc.local('read',ws['uniqueID'],patch) if patch else None)
    if 'meshEdit' in d:
        if peer or d.get('tab')!='projection':raise PermissionError()
        stage,region,sub=d['meshEdit']
        base=f'/settings/video/stageID/{sc.uid(stage)}/regionID/{sc.uid(region)}'
        if 'toggle' in d:
            field=d['toggle']
            if field not in ('enableGrid','enableGuide') or type(d['enabled'])!=bool:
                raise ValueError('Invalid projection option')
            path=base+'/'+field
            ask(prefix+path,int(d['enabled']))
            return dict(value=read(path))
        def points():
            obj=next((r for s in read('/settings/video/stages') if s['uniqueID']==stage
                      for r in s['regions'] if r['uniqueID']==region),None)
            if not obj:raise ValueError('Region removed or changed in QLab')
            parts=obj.get('meshSubregions') or [obj]
            if type(sub)!=int or not 0<=sub<len(parts):raise ValueError('Subregion unavailable')
            return [[p['outputPoint'][k] for k in ('x','y')] for p in parts[sub]['controlPoints']]
        original=points()
        if not original or original!=d['old']:raise ValueError('Mapping changed in QLab. Check the points.')
        dx,dy=d['delta']
        idx=d['vertex']
        if not all(type(n)==int and abs(n)<=65536 for n in (dx,dy)) or (idx is not None and (type(idx)!=int or not 0<=idx<len(original))):
            raise ValueError('Invalid offset or point')
        absolute=d.get('coordinates')
        if absolute is not None and (idx is not None or not isinstance(absolute,list) or len(absolute)!=len(original)
                or any(not isinstance(pair,list) or len(pair)!=2 or any(type(v)!=int or abs(v)>65536 for v in pair) for pair in absolute)):
            raise ValueError('Invalid coordinates')
        target=[p[:] for p in original]
        for i,(x,y) in enumerate(original):
            if idx is not None and i!=idx:continue
            target[i]=absolute[i] if absolute is not None else [round(x)+dx,round(y)+dy]
            if target[i]==original[i]:continue
            ask(prefix+base+f'/subregionIndex/{sub}/controlPointIndex/{i}',*target[i])
        for delay in (0,.025,.075):
            if delay:time.sleep(delay)
            actual=points()
            if actual==target:return dict(value=actual)
        raise ValueError('Move incomplete. Check QLab geometry and Edit permission.')
    if 'point' in d:
        stage,region,sub,index=d['point']
        if not all(re.fullmatch(r'[\w .-]+',v) for v in (stage,region)) or min(int(sub),int(index))<0:
            raise ValueError('Check names and indexes')
        if d.get('ids'):
            path=f'/settings/video/stageID/{sc.uid(stage)}/regionID/{sc.uid(region)}'
        else:path=f'/settings/video/stage/{stage}/region/{region}'
        path+=f'/subregionIndex/{int(sub)}/controlPointIndex/{int(index)}'
        old=read(path)
        if 'xy' in d:
            if old!=d['old']:raise ValueError('Point changed. Refresh the data.')
            x,y=d['xy']
            if type(x)!=int or type(y)!=int:raise ValueError('Use integer coordinates')
            ask(prefix+path,x,y)
            time.sleep(.1)
        return {'value':read(path)}
    if d.get('tab')=='projection' and not d.get('action'):
        return dict(stages=read('/settings/video/stages') if d.get('tab')=='projection' else [],workspace=ws['displayName'])
    all_lists=read('/cueLists')
    lists=[x for x in all_lists if x['type']=='Cue List' or (d.get('tab')=='show' and x['type'] in ('Cart','Cue Cart'))]
    if not lists:raise ValueError('No list available')
    current=next((x for x in lists if x['uniqueID']==d.get('list')),next((x for x in lists if x['type']=='Cue List'),lists[0]))
    selected=None
    if d.get('followSelection') and not d.get('action') and d.get('tab')=='show':
        selected=[c.get('uniqueID') for c in read('/selectedCues') or []]
        if selected:
            current=next((x for x in lists if x['uniqueID']==selected[0] or
                          any(c['id']==selected[0] for c in flatten(x.get('cues',[])))),current)
    elif d.get('follow') and not d.get('action') and d.get('tab')=='show':
        try:
            standby=read('/cue/playhead/uniqueID')
            current=next((x for x in lists if x['type']=='Cue List' and any(c['id']==standby for c in flatten(x['cues']))),current)
        except (OSError,ValueError):
            pass
    uid=current['uniqueID']
    base='/cue_id/'+uid
    rows=list(flatten(current['cues']))
    cart=current['type']!='Cue List'
    head=None if cart else read(base+'/playheadID')
    undo_scripts=[c for x in lists if x['type']!='Cue List' for c in flatten(x.get('cues',[]))
                  if c['type']=='Script' and c['armed'] and c['name'].strip().casefold() in ('undo go','undo go.scpt')]
    undo=undo_scripts[0] if len(undo_scripts)==1 else None
    action=d.get('action')
    if action and (peer or d.get('tab','show')!='show'):
        raise ValueError('Transport disabled in Monitor')
    if action:
        if action=='edit' and d.get('list')==uid:return edit_cue(d,rows)
        if d.get('list')!=uid or head!=d.get('head') or time.monotonic()<deadline:
            raise ValueError('Position changed or command too fast')
        deadline=time.monotonic()+(.35 if action in ('go','auditionGo','undo','startCart') else .045)
        if action in ('pauseAll','resumeAll'):
            command='pause' if action=='pauseAll' else 'resume'
            sc.osc('127.0.0.1',prefix+'/'+command,fire=True)
        elif action in ('preview','auditionPreview','panicSelected','togglePause'):
            ids=[c['uniqueID'] for c in read('/selectedCues') or []]
            by_id={c['id']:c for c in rows}
            if not ids or not isinstance(d.get('selection'),list) or set(ids)!=set(d['selection']) or not all(cid in by_id for cid in ids):
                raise ValueError('Check the QLab selection in the current list.')
            command='panic' if action=='panicSelected' else action
            for cid in ids:
                if action in ('preview','auditionPreview'):prepare_script(by_id[cid])
                sc.osc('127.0.0.1',prefix+'/cue_id/'+sc.uid(cid)+'/'+command,fire=True)
        elif cart:
            if action!='startCart':raise ValueError('Click a cart cue.')
            cue=next((c for c in rows if c['id']==d.get('target')),None)
            if not cue or not cue['armed'] or cue['type'] in ('Memo','Empty'):
                raise ValueError('Choose an armed cart cue.')
            prepare_script(cue)
            ask(prefix+'/cue_id/'+sc.uid(cue['id'])+'/start')
        elif action=='seek':
            seek_to(d,rows,head)
        elif action in ('select','move'):
            target=sc.uid(d['target'])
            if not any(c['id']==target for c in rows):raise ValueError('Cue outside list')
            sc.osc('127.0.0.1',prefix+'/select_id/'+target,fire=True)
            if action=='move':
                sc.osc('127.0.0.1',prefix+base+'/playheadID',target,fire=True)
        elif action in ('previous','next'):
            ask(prefix+base+'/playhead/'+action)
        elif action in ('go','auditionGo') and head:
            trigger=next(c for c in rows if c['id']==head)
            if trigger['type']=='Start':
                target=read('/cue_id/'+sc.uid(head)+'/cueTargetID')
                trigger=next((c for x in lists for c in flatten(x.get('cues',[])) if c['id']==target),trigger)
            prepare_script(trigger)
            if action=='auditionGo':sc.osc('127.0.0.1',prefix+base+'/auditionGo',fire=True)
            else:ask(prefix+base+'/go')
        elif action=='undo' and undo and d.get('undo')==undo['id']:
            prepare_script(undo)
            ask(prefix+'/cue_id/'+sc.uid(undo['id'])+'/start')
        else:raise ValueError('Command unavailable')
        time.sleep(.08)
        if not cart:head=read(base+'/playheadID')
    active=list(flatten(read('/runningOrPausedCues/shallow')))
    extra=dict(cart=cart,columns=cart_layout(uid,rows) if cart else 0)
    if extra['columns']:extra['cartRows']=cart_cache[uid][5]
    if d.get('tab')=='show':
        extra['shortcutVersion']=1
        extra['selected']=selected if selected is not None else [c.get('uniqueID') for c in (read('/selectedCues') or [])]
        import monitor
        extra.update(monitor.enrich(rows,head,active,read,dict(d,scope=epoch,selected=extra['selected'])))
    if d.get('tab') in ('time','show','notes'):
        for c in active:
            if d.get('tab')=='show' or c['type']=='Wait' or (d.get('tab')=='time' and c['type'] in ('Audio','Video','Fade')):
                path='/cue_id/'+sc.uid(c['id'])
                try:c.update(elapsed=read(path+'/actionElapsed'),duration=read(path+'/currentDuration'),paused=read(path+'/isPaused'))
                except (ValueError,OSError):continue
                if c['type']=='Audio' and d.get('tab') in ('show','time'):
                    import monitor
                    c.update(monitor.audio_loop(read,path,c['duration']))
                if d.get('tab')=='show':
                    for prop in ('preWaitElapsed','postWaitElapsed'):
                        try:c[prop]=read(path+'/'+prop)
                        except (ValueError,OSError):pass
    if d.get('tab')=='notes':
        index=next((i for i,c in enumerate(rows) if c['id']==head),None)
        extra['waits']=[c for c in active if c['type']=='Wait' and c.get('elapsed') is not None]
        extra['notes']=[]
        for delta in (-1,0,1):
            if index is None or not 0<=index+delta<len(rows):
                extra['notes'].append(None)
                continue
            cue=rows[index+delta]
            extra['notes'].append(dict(**cue,text=read('/cue_id/'+sc.uid(cue['id'])+'/notes')))
        if read(base+'/playheadID')!=head:raise ValueError('Playhead moved')
    if d.get('tab')=='ab':
        try:
            if peer:extra['ab']=sc.pair(('127.0.0.1',peer),ws['uniqueID'],uid)
            else:extra['ab']={'a':sc.snapshot('127.0.0.1',ws['uniqueID'],uid)}
        except (KeyError,TypeError) as exc:extra['abError']='Incomplete A/B data. Check the list and active cues in both workspaces.'
        except Exception as exc:extra['abError']=str(exc) or 'No response'
    return dict(**extra,peer=bool(peer),workspaceID=ws['uniqueID'],workspace=ws['displayName'],lists=[ [x['uniqueID'],('Cart · ' if x['type']!='Cue List' else '')+x['listName']] for x in lists],list=uid,rows=rows,head=head,active=active,undo=undo,stages=read('/settings/video/stages') if d.get('tab')=='projection' else [])

tabs=('show','notes','time','projection','ab','volume')
grants={}
def permit(token,d,local):
    tab=d.get('tab')
    grant=auth.resolve(token,tab,grants)
    if d.get('action')=='edit' and not (grant['full'] or (local and grant['role']=='control')):raise PermissionError()
    if 'meshEdit' in d and (tab!='projection' or grant['mode']!='edit'):raise PermissionError()
    if 'level' in d and (tab!='volume' or grant['mode']!='edit'):raise PermissionError()
    if ('point' in d or 'xy' in d) and tab!='projection':raise PermissionError()
    if d.get('action') and tab!='show':raise PermissionError()
    if ('xy' in d or d.get('action')) and grant['mode']!='edit':raise PermissionError()
    return grant

def profile():
    key='|'.join((ws['uniqueID'],host,str(port),'B' if peer else 'A')).encode().hex()
    return engine.root/f'permissions-{key}.json'

def save_permissions(pages):
    engine.save(profile(),dict(workspace=ws['uniqueID'],host=host,port=str(port),pages=pages))

def restore_permissions():
    grants.clear()
    legacy=engine.root/'next-access.json'
    path=profile()
    source=path if path.exists() else legacy
    pages={tab:'view' for tab in tabs}
    if not peer:pages['show']='edit'
    if source.exists():
        preset=json.loads(source.read_text())
        if (preset['workspace'],preset['host'],preset['port'])==(ws['uniqueID'],host,str(port)):
            pages=preset['pages']
            if pages.get('show')=='dialogs':pages['show']='edit'
            if source==legacy:
                save_permissions(pages)
                legacy.unlink()
    for page,mode in pages.items():
        if not peer or mode=='view':configure(dict(page=page,mode=mode),persist=False)

def configure(d,persist=True):
    tab=d.get('page')
    if tab:
        mode=d['mode']
        if tab not in tabs or mode not in ('off','view','edit'):raise ValueError('Invalid permission')
        if mode=='edit' and (peer or tab not in ('show','projection','volume')):raise ValueError('Read only')
        if persist:
            pages={k:v['mode'] for k,v in grants.items()}
            if mode=='off':pages.pop(tab,None)
            else:pages[tab]=d['mode']
            save_permissions(pages)
        if mode=='off':grants.pop(tab,None)
        else:
            grants[tab]=dict(mode=mode,token=secrets.token_urlsafe(32 if tab=="show" else 24))
            if mode=='edit':grants[tab]['guest']=secrets.token_urlsafe(32)
    return dict(grants=grants,peer=bool(peer))

class Handler(BaseHTTPRequestHandler):
    def log_message(self,*args):pass
    def reply(self,body,mime):
        self.send_response(200)
        self.send_header('Content-Type',mime+'; charset=utf-8')
        self.send_header('Cache-Control','no-store')
        self.send_header('Content-Security-Policy',"frame-ancestors 'self'")
        self.end_headers()
        self.wfile.write(body)
    def local(self):
        return self.client_address[0]==self.server.server_address[0]
    def do_GET(self):
        path=self.path.partition('?')[0]
        parts=path.split('/')
        if (path in ('/login','/monitor','/control','/guest/show','/guest/projection','/guest/volume') or
                len(parts)==3 and parts[1] in ('control','monitor','login') and parts[2] in PAGES):
            return self.reply((Path(__file__).resolve().parents[1]/'Web/login.html').read_bytes(),'text/html')
        if self.path in ('/config','/workspaces','/permissions','/backup'):return self.send_error(403)
        if path=='/' or path[1:] not in PAGES:
            role='login'
            self.send_response(302)
            self.send_header('Location','/'+role)
            self.send_header('Cache-Control','no-store')
            self.end_headers()
            return
        path=Path(__file__).resolve().parents[1]/'Web/index.html'
        if getattr(self.server,'stamp',None)!=path.stat().st_mtime_ns:
            self.server.stamp=path.stat().st_mtime_ns
            self.server.page=path.read_bytes()
        self.reply(self.server.page,'text/html')
    def do_POST(self):
        token=self.headers.get('X-Key')
        if self.path not in ('/','/login','/logout'):return self.send_error(403)
        try:
            d=json.loads(self.rfile.read(min(65536,int(self.headers['Content-Length']))))
            if self.path=='/logout':
                if self.headers.get('X-Remote')!='logout':raise PermissionError()
                tokens=d.get('tokens')
                if not isinstance(tokens,list) or not all(isinstance(t,str) for t in tokens):
                    raise PermissionError()
                for session in tokens:auth.sessions.pop(session,None)
                result=dict(ok=True)
            elif self.path=='/login':
                if self.headers.get('X-Remote')!='login':raise PermissionError()
                result=auth.login(d,self.client_address[0],grants)
            else:
                grant=permit(token,d,self.local())
                if grant['mode']!='view':d.pop('follow',None)
                if d.get('epoch')!=epoch:
                    if d.get('action') or 'meshEdit' in d or 'point' in d or 'level' in d:raise ValueError('Workspace changed. Refresh the page.')
                    d.pop('list',None)
                tab=d.get('tab')
                result=run(d)
                if tab!='show':
                    keep={'volume':['meters','patches','patch','level','outputs','inputs','input','routes'],'notes':['notes','waits'],'time':['active'],'ab':['ab','abError','workspaceID','list'],'projection':['stages','value']}[tab]
                    result={k:v for k,v in result.items() if k in keep+['workspace']}
                result.update(epoch=epoch,pages=grant['pages'],role=grant['role'],
                              canEditCues=(grant['full'] or (self.local() and grant['role']=='control')) and tab=="show" and grant["mode"]=="edit" and not peer,peer=bool(peer),readOnly=bool(peer) or grant.get('mode')!='edit')
        except PermissionError:return self.send_error(403)
        except Exception as e:result={'error':str(e) or 'Check the list and workspace'}
        self.reply(json.dumps(result).encode(),'application/json')
if __name__=='__main__':
    host=sys.argv[1] if len(sys.argv)>1 else '127.0.0.1'
    port=int(os.environ.get('QLAB_HTTP_PORT','8795'))
    import socketserver,select
    class LocalPermissions(socketserver.StreamRequestHandler):
        def handle(self):
            self.connection.settimeout(1)
            try:
                request=json.loads(self.rfile.readline(2048))
                if request.get('op')=='workspace':
                    result=workspace_menu(request)
                elif request.get('op')=='pair':
                    import manager_ab
                    result=manager_ab.handle(json.loads(request['data']))
                    if isinstance(result,str):result=dict(message=result)
                elif request.get('page') and request.get('epoch')!=epoch:
                    raise ValueError('Workspace changed. Refresh permissions.')
                else:result=dict(configure(request),epoch=epoch,address=f'http://{host}:{port}',
                            workspace=ws.get('displayName',ws['uniqueID']))
            except Exception as exc:
                result=dict(error=str(exc))
            self.wfile.write(json.dumps(result).encode())
    server=HTTPServer((host,port),Handler)
    endpoint=engine.root/'rede.sock'
    endpoint.unlink(missing_ok=True)
    local_server=socketserver.UnixStreamServer(str(endpoint),LocalPermissions)
    endpoint.chmod(0o600)
    peaks.listen(engine.root)
    import subprocess
    beacon=None
    if host!='127.0.0.1':
        identity=engine.root/'device'
        if not identity.exists():identity.write_text('QR-'+secrets.token_hex(10))
        beacon=subprocess.Popen(['/usr/bin/dns-sd','-R',identity.read_text(),'_qlabremote._tcp','local',str(port)],stdout=subprocess.DEVNULL)
    access=engine.root/'active-access.json'
    access.unlink(missing_ok=True)
    policy=engine.root/'access.json'
    auth=Access(json.loads(policy.read_text()) if policy.exists() else {})
    restore_permissions()
    try:
        engine.save(access,auth.codes)
        engine.save(engine.state,dict(url=f'http://{host}:{port}/',pid=os.getpid(),started=time.time(),workspace=ws["uniqueID"]))
        server.timeout=.3
        while not engine.stopfile.exists():
            ready,_,_=select.select([local_server,server],[],[],.3)
            for listener in ready:listener.handle_request()
    except KeyboardInterrupt:
        pass
    finally:
        if beacon and beacon.poll() is None:
            beacon.terminate()
            beacon.wait()
        peaks.close()
        local_server.server_close()
        endpoint.unlink(missing_ok=True)
        server.server_close()
        access.unlink(missing_ok=True)
        engine.state.unlink(missing_ok=True)
