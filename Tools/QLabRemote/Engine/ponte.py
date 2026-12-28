import socket,time,select,json,re
from pathlib import Path
from carregar import osc
import remoto
from remoto import run,read,ask,prefix
from time import monotonic as now
sock=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
sock.bind(('127.0.0.1',53921))
cache={}
def show(k,v):
    if cache.get(k)!=v:
        osc('/ipad/'+k,v)
        cache[k]=v
mapping=Path(__file__).with_name('regioes.json')
regions=json.loads(mapping.read_text())
r=corner=0
step=1
edit=0
labels=['TL','TR','BL','BR']
def video(cmd,s):
    global r,corner,step,edit
    if not regions or not s['stages']:
        show('stage','PROJECTION   /   '+str(len(s['stages']))+' STAGES')
        show('region','Set up a QLab stage and map corners in regioes.json')
        show('pos','ADJUSTMENTS LOCKED')
        return
    if cmd=='cycle':r=(r+1)%len(regions);edit=0
    if cmd.startswith('corner'):corner=int(cmd[-1]);edit=0
    if cmd=='step':step=11-step
    if cmd=='edit':edit=0 if edit>now() else now()+30
    a=regions[r]
    p=[a['stage'],a['region'],a['sub'],a['points'][corner]]
    xy=run(dict(point=p))['value']
    if isinstance(xy,str):xy=list(map(int,re.findall(r'-?\d+',xy)))
    if isinstance(xy,dict):xy=[xy['x'],xy['y']]
    x,y=xy
    if edit>now():
        if cmd=='grid':
            path='/settings/video/stage/'+p[0]+'/region/'+p[1]+'/enableGrid'
            ask(prefix+path,int(not read(path)))
        if cmd in ['left','right','up','down']:
            dest=[x+step*((cmd=='right')-(cmd=='left')),y+step*((cmd=='up')-(cmd=='down'))]
            run(dict(point=p,old=read('/settings/video/stage/'+p[0]+'/region/'+p[1]+'/subregionIndex/'+str(p[2])+'/controlPointIndex/'+str(p[3])),xy=dest))
    show('stage',p[0]+'   /   '+p[1])
    show('region','UNLOCKED' if edit>now() else 'LOCKED')
    show('pos',f'{labels[corner]}   X {x}   Y {y}   ·   {step} px')
colors=dict(red='#bb454d',orange='#d88637',yellow='#d3a837',green='#229869',blue='#347ec1',purple='#865fc4',magenta='#a85699',grey='#667485')
def clean(text):
    return str(text).replace('{','(').replace('}',')').replace('<','‹').replace('>','›').replace('\0','')[:140]
def label(c):
    n=c['number']
    name=c['listName']
    return clean((n+'   ' if n and n!=name else '')+name)
def tree(rows,depth=0):
    for c in rows:
        yield c,depth
        yield from tree(c.get('cues',[]),depth+1)
def data(key,rows):
    show(key+'data','~'+json.dumps(rows,ensure_ascii=False,separators=(',',':')))
def switch(items,current,command,left,right):
    ids=[x['uniqueID'] for x in items]
    if not ids:return None
    ix=ids.index(current) if current in ids else 0
    return items[(ix+(command==right)-(command==left))%len(items)]
def address(c):
    return '/cue_id/'+c['uniqueID']
def positions(cart):
    columns=read(address(cart)+'/cartColumns')
    return columns,{x['uniqueID']:read(address(x)+'/cartPosition') for x in cart['cues']}
wsid=lid=cid=lastcart=lasthead=None
locked=False
refresh=deadline=cartcheck=0
confirm=None
ready=False
print('QLab iPad • OSC 53921',flush=True)
while True:
    cmd=''
    if select.select([sock],[],[],.7)[0]:
        packet=sock.recv(4096)
        if not packet.startswith(b'/ipad/'):continue
        cmd=packet.split(b'\0')[0][6:].decode('ascii','ignore')
    try:
        if now()>refresh:cache.clear();refresh=now()+5
        spaces={w['uniqueID']:w for w in ask('/workspaces')['data']}
        op,_,target=cmd.partition('/')
        chosen=target if op=='spaces' and target in spaces else wsid
        if chosen not in spaces:chosen=next(iter(spaces),None) if len(spaces)==1 else None
        data('spaces',[[k,('●   ' if k==chosen else '')+clean(w['displayName']),'#42d69c' if k==chosen else '#75a3d7'] for k,w in spaces.items()])
        if chosen!=wsid:
            wsid=chosen
            lid=cid=lastcart=lasthead=confirm=None
            edit=0
            ready=False
            if wsid:
                remoto.ws=spaces[wsid]
                prefix=remoto.prefix='/workspace/'+wsid
        if not wsid:raise ValueError('Choose a workspace in Settings')
        if not ready:cmd=op=''
        if cmd=='locktouch':locked=not locked
        lists=read('/cueLists')
        carts=[x for x in lists if x['type']=='Cart']
        current=switch([x for x in lists if x['type']=='Cue List'],lid,cmd,'listprev','listnext')
        cart=switch(carts,cid,cmd,'cartprev','cartnext')
        if not current:raise ValueError('No cue list')
        if current['uniqueID']!=lid:cmd=op=''
        lid=current['uniqueID']
        cid=cart['uniqueID'] if cart else None
        base=address(current)
        cues=list(tree(current['cues']))
        byid={c['uniqueID']:c for c,d in cues}
        scripts={x['uniqueID']:x for x in cart['cues'] if x['type']!='Memo' and x['armed']} if cart else {}
        undo=[x for a in carts for x in a['cues'] if x['type']=='Script' and x['armed'] and x['name'].strip().casefold()=='undo go']
        head=read(base+'/playheadID')
        if op=='cues' and not locked and target in byid and target!=head:
            ask(prefix+base+'/playheadID',target)
            time.sleep(.06)
        if cmd in ('previous','next','go','undo') and now()>deadline:
            if cmd in ('previous','next'):ask(prefix+base+'/playhead/'+cmd)
            if cmd=='go' and head in byid and head==lasthead:ask(prefix+base+'/go')
            if cmd=='undo' and len(undo)==1:ask(prefix+address(undo[0])+'/start')
            deadline=now()+(.45 if cmd in ('go','undo') else .09)
            time.sleep(.06)
        if op=='pads' and target in scripts:
            if confirm and confirm[0]==target and now()<confirm[1]:
                confirm=None
                ask(prefix+address(scripts[target])+'/start')
            else:confirm=(target,now()+1.6)
        elif cmd:confirm=None
        if cmd:head=read(base+'/playheadID')
        lasthead=head
        active=read('/runningOrPausedCues/shallow')
        show('workspace',spaces[wsid]['displayName'])
        show('listname',current['listName'])
        show('count',f'ACTIVE   /   {len(active)}')
        show('activeTitle',f'ACTIVE AND PAUSED   /   {len(active)}')
        show('touchState','Scroll only' if locked else 'Tap to move playhead')
        show('undoState','Undo Go  ·  '+undo[0]['number'] if len(undo)==1 else 'Undo Go unavailable')
        data('cues',[[c['uniqueID'],('›  '*d)+label(c)+'     ·     '+c['type'],colors.get(c['colorName'],'#7193ba')] for c,d in cues])
        data('live',[['',label(c)+'    ·    '+c['type'],'#22aa83'] for c in active] or [['','No active cues','#6088ac']])
        show('head',head or 'none')
        show('notetitle','NOTES    /    '+label(byid[head]) if head in byid else 'NOTES')
        show('notes',(read('/cue_id/'+head+'/notes') or 'No notes') if head in byid else '—')
        if cart:
            signature=(cid,tuple(x['uniqueID'] for x in cart['cues']))
            if signature!=lastcart or now()>cartcheck:
                cols,pos=positions(cart)
                lastcart=signature
                cartcheck=now()+45
            data('pads',[[x['uniqueID'] if x['uniqueID'] in scripts else '',label(x),colors.get(x['colorName'],'#445975'),*pos[x['uniqueID']],cols] for x in cart['cues']])
            show('cartname','Tap again  ·  '+label(scripts[confirm[0]]) if confirm and confirm[0] in scripts and now()<confirm[1] else cart['listName']+'    /    double-tap to run')
        else:
            data('pads',[])
            show('cartname','No cart')
        try:video(cmd,{'stages':read('/settings/video/stages')})
        except Exception:edit=0;show('pos','Check mapping')
        ready=True
    except Exception as e:
        ready=False
        edit=0
        confirm=None
        for k in ('cues','live','pads'):data(k,[])
        for k in ('notes','notetitle','count','listname','cartname','activeTitle','undoState','pos'):show(k,'—')
        show('workspace',str(e)[:45] or 'Check QLab')
        print(str(e),flush=True)
        time.sleep(.6)
