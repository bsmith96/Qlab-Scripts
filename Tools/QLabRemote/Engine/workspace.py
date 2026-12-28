"""Resolve by workspace UUID at display time and again before sharing."""
import subprocess,json,sys,re
from pathlib import Path
from consulta import ask

def path_for(uid):
    if not re.fullmatch('[A-Za-z0-9-]+',uid):raise ValueError('Invalid UUID')
    out=subprocess.check_output(['osascript','-e',f'tell application id "com.figure53.QLab.5" to get path of (first workspace whose unique id is "{uid}")'],text=True).strip()
    if not out.startswith('/') or not Path(out).exists():raise ValueError('Save the workspace before sharing.')
    return Path(out).resolve()

def share(uid,expected,mode):
    folder=path_for(uid).parent
    if str(folder)!=expected or folder in [Path('/'),Path.home(),Path('/Users'),Path('/Volumes')] or folder.parent==Path.home():
        raise ValueError('Use a dedicated project subfolder and refresh the selection.')
    name='QLab-'+uid
    shares=json.loads(subprocess.check_output(['/usr/sbin/sharing','-l','-f','json']))
    if name in shares and shares[name]['path']!=str(folder):raise ValueError('Share already points to another folder.')
    if any(Path(v['path']).resolve()==folder and k!=name for k,v in shares.items()):raise ValueError('Folder already shared by macOS.')
    args=['-e',name] if name in shares else ['-a',str(folder),'-n',name]
    if mode=='remove':args=['-r',name]
    else:args+=['-S',name,'-s','001','-g','000','-R','0' if mode=='edit' else '1']
    script='''on run argv
set cmd to "/usr/sbin/sharing"
repeat with x in argv
set cmd to cmd & " " & quoted form of (contents of x)
end repeat
do shell script cmd with administrator privileges
end run'''
    subprocess.run(['osascript','-e',script,'--',*args],check=True)
    print('Share removed' if mode=='remove' else 'SMB • '+name+' • '+mode)

if __name__=='__main__':
    try:
        if len(sys.argv)>1:share(*sys.argv[1:])
        else:
            rows=[]
            for w in ask('/workspaces')['data']:
                try:folder=str(path_for(w['uniqueID']).parent)
                except Exception:folder=''
                rows.append(dict(id=w['uniqueID'],name=w['displayName'],folder=folder))
            print(json.dumps(rows))
    except Exception as e:sys.exit(str(e))
