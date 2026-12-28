"""Local process supervisor for QLab Remote."""
import argparse,fcntl,ipaddress,json,os,subprocess,sys,time,socket
from pathlib import Path

base=Path(__file__).resolve().parent
root=Path.home()/'Library/Application Support/QLab Remote'
root.mkdir(parents=True,exist_ok=True,mode=0o700)
os.umask(0o077)
state=root/'session.json'
config=root/'config.json'
stopfile=root/'stop'
log=root/'engine.log'

def lock(name):
    f=(root/name).open('a')
    try:fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
    except BlockingIOError:
        f.close()
        return None
    return f

def active():
    f=lock('engine.lock')
    if not f:return True
    f.close()
    return False

def save(path,d):
    tmp=path.with_suffix('.tmp')
    tmp.write_text(json.dumps(d))
    tmp.replace(path)

def lan_address():
    """Prefer the default hardware interface, then connected LANs without a gateway."""
    def output(*args):
        try:
            return subprocess.run(args,capture_output=True,text=True,timeout=2).stdout.strip()
        except (OSError,subprocess.TimeoutExpired):
            return ''
    route=output('/sbin/route','-n','get','default')
    primary=next((l.split(':',1)[1].strip() for l in route.splitlines() if l.strip().startswith('interface:')),'')
    networks=[ipaddress.ip_network(n) for n in ('10.0.0.0/8','172.16.0.0/12','192.168.0.0/16')]
    for name in dict.fromkeys([primary]+output('/sbin/ifconfig','-l').split()):
        if not (name.startswith('en') and name[2:].isdigit()):continue
        try:ip=ipaddress.IPv4Address(output('/usr/sbin/ipconfig','getifaddr',name))
        except ValueError:continue
        if any(ip in net for net in networks):return str(ip)
    return '127.0.0.1'

def refresh_host(c):
    if not c['auto_ip']:return
    old=c['host']
    c['host']=lan_address()
    if not c['workspace'] or old==c['host']:return
    # Keep per-workspace permissions when DHCP changes the address.
    def profile(host):
        key='|'.join((c['workspace'],host,str(c['port']),'B' if c['backup'] else 'A')).encode().hex()
        return root/f'permissions-{key}.json'
    previous,target=profile(old),profile(c['host'])
    if previous.exists() and not target.exists():
        preset=json.loads(previous.read_text())
        save(target,dict(preset,host=c['host']))

def settings():
    defaults=dict(host='127.0.0.1',backup='',workspace='',port=8795,backup_port=8795)
    saved=json.loads(config.read_text()) if config.exists() else {}
    defaults['auto_ip']=saved.get('host')!='127.0.0.1'
    return {k:saved.get(k,v) for k,v in defaults.items()}

def legacy():
    def out(*args):
        return subprocess.run(args,capture_output=True,text=True).stdout.strip()
    pid=out('/usr/sbin/lsof','-nP','-t','-iTCP:8795','-sTCP:LISTEN')
    if pid.isdigit() and out('/bin/ps','-p',pid,'-o','command=').endswith(' remoto.py 127.0.0.1') and ('n'+str(base)) in out('/usr/sbin/lsof','-a','-p',pid,'-d','cwd','-Fn').splitlines():
        return int(pid)

def stop():
    if not active():return
    stopfile.touch()
    for _ in range(200):
        if not active():return
        time.sleep(.1)
    sys.exit('Shutdown pending. Wait for the current query.')

def launch(args):
    if args.action=='restart':stop()
    if not active():
        if legacy():sys.exit('Previous instance running. Choose Quit previous instance or ./remote stop-legacy.')
        c=settings()
        if args.action=='wizard':
            address=input('IP of this Mac [automatic]: ').strip()
            c['auto_ip']=not address
            if address:c['host']=address
            c['backup']=input('IP of Mac B or Enter for normal operation: ').strip()
            c['port']=input(f"HTTP port [{c['port']}]: ").strip() or c['port']
            c['workspace']=''
        refresh_host(c)
        validate(c)
        with socket.socket() as s:
            s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
            try:s.bind((c['host'],c['port']))
            except OSError:sys.exit(f"Address {c['host']}:{c['port']} unavailable. Check the IP and port.")
        from consulta import ask
        items=ask('/workspaces')['data']
        if not items:sys.exit('Open a workspace in QLab.')
        if not c['workspace']:
            if len(items)>1:
                choices='\n'.join(f"{i+1} {w['displayName']}" for i,w in enumerate(items))
                if not sys.stdin.isatty():sys.exit('Set the workspace by UUID or number.\n'+choices)
                print(choices)
                c['workspace']=input('Workspace number: ').strip()
            else:c['workspace']=items[0]['uniqueID']
        if c['workspace'].isdigit() and 1<=int(c['workspace'])<=len(items):
            c['workspace']=items[int(c['workspace'])-1]['uniqueID']
        if not any(i['uniqueID']==c['workspace'] for i in items):sys.exit('Workspace closed or invalid. Review settings.')
        validate(c)
        save(config,c)
        state.unlink(missing_ok=True)
        stopfile.unlink(missing_ok=True)
        with log.open('w') as output:
            proc=subprocess.Popen([sys.executable,'-u','-B','remoto.py',c['host']],cwd=base,start_new_session=True,
                stdin=subprocess.DEVNULL,stdout=output,stderr=output,
                env=dict(os.environ,QLAB_WORKSPACE=c['workspace'],QLAB_BACKUP=c['backup'],QLAB_HTTP_PORT=str(c['port']),QLAB_MANAGED='1'))
        for _ in range(150):
            if proc.poll()!=None:sys.exit('Failed to start • '+log.read_text().strip().split('\n')[-1])
            if state.exists():break
            time.sleep(.1)
        else:sys.exit('Still starting. Check ./remote status.')
    if not state.exists():sys.exit('Engine changing state.')
    url=json.loads(state.read_text())['url']
    if '#' in url:sys.exit('Restart the engine to remove the admin key.')
    print(url)
    if args.action=='start' and not args.no_open:subprocess.run(['/usr/bin/open',url.rstrip('/')+'/login'],check=True)

def validate(c):
    for k in ('host','backup'):
        if k=='backup' and not c[k]:continue
        ip=ipaddress.IPv4Address(c[k])
        if not ip.is_private or ip.is_unspecified or ip.is_reserved or (k=='backup' and (ip.is_loopback or c[k]==c['host'])):raise ValueError('Check the private IP addresses of A and B')
    for k in ('port','backup_port'):
        if not str(c[k]).isascii() or not str(c[k]).isdigit() or not 1024<=int(c[k])<=65535:
            raise ValueError('Choose a port from 1024 to 65535.')
        c[k]=int(c[k])

def main():
    p=argparse.ArgumentParser()
    p.add_argument('action',choices='start stop restart status health config wizard ab stop-legacy'.split())
    for k in ('host','backup','workspace','port','backup-port'):p.add_argument('--'+k)
    p.add_argument('--no-open',action='store_true')
    a=p.parse_args()
    guard=lock('command.lock')
    if not guard:sys.exit('Another operation is in progress.')
    if a.action=='ab':
        subprocess.run(['/usr/bin/open',str(base.parent/'QLab Remote.app'),'--args','--ab'],check=True)
    elif a.action=='config':
        c=settings()
        for k in c:
            v=getattr(a,k,None)
            if k=='host' and v is not None:
                c['auto_ip']=v=='auto'
                if c['auto_ip']:continue
            if v!=None:c[k]=v
        if a.host or not active():refresh_host(c)
        validate(c)
        save(config,c)
        print(json.dumps(c,indent=2))
    elif a.action=='health':
        if not active() or not state.exists():
            print('Previous instance active' if legacy() else 'Stopped')
            return
        import http.client,urllib.parse
        d=json.loads(state.read_text())
        host=urllib.parse.urlsplit(d['url']).hostname
        def sample(port):
            t=time.monotonic()
            client=http.client.HTTPConnection(host,port,timeout=1.5)
            try:
                client.request('GET','/monitor')
                r=client.getresponse()
                r.read()
                return (time.monotonic()-t)*1000 if r.status in (200,302) else None
            except (OSError,http.client.HTTPException):return None
            finally:client.close()
        def probe(port):
            import statistics
            if sample(port) is None:return 'no response'
            values=[sample(port) for _ in range(5)]
            if None in values:return 'unstable'
            return f'HTTP median {statistics.median(values):.2f} ms'
        age=int(time.time()-d.get('started',state.stat().st_mtime))
        print(f"PID {d['pid']}   •   {age//3600:02}:{age//60%60:02}:{age%60:02}   •   {host}")
        port=urllib.parse.urlsplit(d['url']).port
        print(f'Remote  {host}:{port}  '+probe(port))
        try:
            from consulta import ask
            w=next(w for w in ask('/workspaces')['data'] if w['uniqueID']==d.get('workspace'))
            print('QLab  '+w.get('displayName',w['uniqueID']))
        except (ConnectionRefusedError,TimeoutError):print('QLab unavailable. Open a workspace and check OSC on TCP port 53000.')
        except Exception:print('QLab • workspace unavailable')
    elif a.action=='status':
        if active():print('Running',state.read_text() if state.exists() else 'changing state')
        else:print('Previous instance active' if legacy() else 'Stopped')
    elif a.action=='stop-legacy':
        pid=legacy()
        if not pid or active():sys.exit('No previous instance found.')
        os.kill(pid,2)
    elif a.action=='stop':stop()
    else:launch(a)
if __name__=='__main__':
    try:main()
    except Exception as exc:sys.exit('Remote • '+str(exc))
