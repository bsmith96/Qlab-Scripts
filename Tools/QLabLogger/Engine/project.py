import sys,re,sqlite3
from contextlib import closing
from pathlib import Path

def resolve(url):
    match=re.fullmatch(r'qlabshowlogger://open/([a-zA-Z0-9-]{1,100})',url)
    if not match:
        raise ValueError('Link inválido')
    ws=match[1]
    folder=Path.home()/'Library/Application Support/QLab Show Logger/Sessions'/ws/'Recordings'
    for db in sorted(folder.glob('*.sqlite'),reverse=True):
        try:
            with closing(sqlite3.connect(db.as_uri()+'?mode=ro',uri=True,timeout=.2)) as conn:
                item=conn.execute('SELECT project FROM destination WHERE workspace=?',(ws,)).fetchone()
        except sqlite3.Error:
            continue
        if item and item[0]:
            p=Path(item[0])
            if p.is_absolute() and p.suffix.lower() in ('.qlab4', '.qlab5') and p.is_file() and not p.is_symlink():
                return p
            break
    raise ValueError('Projeto indisponível')

if __name__=='__main__':
    print(resolve(sys.argv[1]))
