"""Copy one bundled project into a new, verified local directory."""
import hashlib,sys,shutil,tempfile,subprocess
from pathlib import Path
from datetime import datetime

def inventory(folder):
    files={}
    for p in folder.rglob('*'):
        if p.is_symlink():raise ValueError('External or symbolic link • '+str(p))
        if p.is_dir() or p.name=='.DS_Store':continue
        if not p.is_file():raise ValueError('Special file • '+str(p))
        digest=hashlib.sha256()
        with p.open('rb') as stream:
            for part in iter(lambda:stream.read(1048576),b''):digest.update(part)
        files[p.relative_to(folder)]=digest.digest()
    return files

def copy(src,dest):
    if not src.is_dir() or dest.is_relative_to(src):raise ValueError('Choose the consolidated project folder.')
    dest.mkdir(exist_ok=True,parents=True)
    if not any(p.suffix.lower().startswith('.qlab') for p in src.iterdir()):raise ValueError('Select the folder containing the QLab workspace.')
    tmp=Path(tempfile.mkdtemp(dir=dest,prefix='.recebendo-'))
    final=dest/(src.name+' '+datetime.now().strftime('%Y-%m-%d %H%M%S-%f'))
    try:
        before=inventory(src)
        if not before:raise ValueError('Empty project')
        subprocess.run(['/usr/bin/ditto',src,tmp],check=True)
        if inventory(tmp)!=before or inventory(src)!=before:raise ValueError('Source changed or copy incomplete')
        tmp.rename(final)
    finally:
        if tmp.exists():shutil.rmtree(tmp)
    return final

if __name__=='__main__':
    try:print(copy(Path(sys.argv[1]).resolve(),Path.home()/'Movies/QLab Backups'))
    except Exception as e:sys.exit(str(e))
