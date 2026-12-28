"""Local A/B operator console. All sessions start offline."""
from pathlib import Path
import ipaddress, json, secrets, sys, time
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'Shared'))
import ShowControl as sc

root=Path.home()/'Library/Application Support/QLab AB'
pending=None

def config(d):
    hosts=[ipaddress.IPv4Address(d[k]) for k in ('a','b')]
    if hosts[0]==hosts[1] or any(not h.is_private or h.is_loopback or h.is_unspecified or h.is_link_local or h.is_reserved for h in hosts):
        raise ValueError('Use two different private addresses')
    return tuple(map(str,hosts)),sc.uid(d['ws']),sc.uid(d['list'])

def stopped(read):
    if read('/showMode') is not False or read('/runningOrPausedCues/uniqueIDs')!=[]:
        raise ValueError('Stop B and switch it to Edit Mode')

def plan(read,name):
    stopped(read)
    patches=read('/settings/audio/patchList')
    ids={p['uniqueID'] for p in patches}
    matches=[p for p in patches if p['name']==name] or [p for p in patches if p['name'].startswith(name+' - ')]
    if not name or len(matches)!=1:raise ValueError('Check the backup patch name')
    target= sc.uid(matches[0]['uniqueID'])
    lists=read('/cueLists')
    if len(matches[0]['routing'])!=sc.channels(lists,read):raise ValueError('Check Memo and patch channels')
    changes={}
    skipped=0
    for c in sc.walk(lists):
        if c.get('type') not in ('Audio','Video','Mic','Camera'):continue
        cid=sc.uid(c['uniqueID'])
        old=read('/cue_id/'+cid+'/audioOutputPatchID')
        if old in ('','none','ndi-output'):
            skipped+=1
        elif old not in ids:raise ValueError('Unknown source patch in '+cid)
        elif old!=target:changes[cid]=old
    return dict(target=target,changes=changes,skipped=skipped)

def apply(read,write,p):
    done=[]
    def set_one(path,target):
        write(path,target)
        for _ in range(5):
            time.sleep(.06)
            if read(path)==target:return
        raise ValueError('No confirmation from B')
    try:
        for cid,old in p['changes'].items():
            path='/cue_id/'+sc.uid(cid)+'/audioOutputPatchID'
            stopped(read)
            if read(path)!=old:raise ValueError('Source patch changed')
            done.append((path,old))
            set_one(path,p['target'])
    except Exception as exc:
        failed=[]
        for path,old in reversed(done):
            try:
                stopped(read)
                current=read(path)
                if current==p['target']:set_one(path,old)
                elif current!=old:failed.append(path)
            except Exception:failed.append(path)
        raise ValueError(str(exc)+' • Check B and the log. Pending '+str(failed)) from exc

def handle(d):
    global pending
    op=d['op']
    if d.get('demo',True):
        pending=None
        return 'SIMULATION  •  A and B aligned  •  6 channels\nPreview on B • 12 media cues → '+(d.get('patch') or 'OUT 1-2')+'\nNo connection to QLab.'
    hosts,ws,listing=config(d)
    if op=='status':
        s=sc.pair(hosts,ws,listing)
        return '\n'.join([('✓ ' if ok else '⚠ ')+k for k,ok in s['checks'].items()]+[k.upper()+' • '+str(s[k]['head'])+'\n'+'\n'.join(s[k]['patches']) for k in ('a','b')])
    if op not in ('plan','apply'):raise ValueError('Invalid operation')
    base='/workspace/'+ws
    def read(path):return sc.osc(hosts[1],base+path)
    def write(path,val):sc.osc(hosts[1],base+path,val,fire=True)
    if [w['uniqueID'] for w in sc.osc(hosts[1],'/workspaces')]!=[ws]:raise ValueError('Open only the backup workspace on B')
    name=d['patch'].strip()
    p=plan(read,name)
    signature=(hosts,ws,listing,name,p)
    if op=='plan':
        token=secrets.token_hex(12)
        pending=(signature,token,time.monotonic())
        return dict(token=token,message=f"B • {len(p['changes'])} media cues → {name}\nUnchanged (no patch or NDI) • {p['skipped']}\n"+json.dumps(p,indent=2))
    saved,pending=pending,None
    if not saved or signature!=saved[0] or d.get('token')!=saved[1] or time.monotonic()-saved[2]>180:
        raise ValueError('Run preview again')
    root.mkdir(parents=True,exist_ok=True)
    log=root/(ws+'-patch-'+str(time.time_ns())+'.json')
    with log.open('x') as f:json.dump(dict(host=hosts[1],workspace=ws,**p),f)
    apply(read,write,p)
    return 'B • Changes verified. Log saved to '+str(log)

if __name__=='__main__':
    import os
    os.execv(str(Path(__file__).resolve().parent.parent/'remote'),['remote','ab'])
