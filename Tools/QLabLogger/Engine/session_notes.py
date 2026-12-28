"""Session-scoped notes, independent of the event stream and browser storage."""
from contextlib import closing
from pathlib import Path
import json, os, re, sqlite3, sys, tempfile, time

ROOT = Path.home()/'Library/Application Support/QLab Show Logger'
LINK = re.compile(r'qlabshowlogger://note/([A-Za-z0-9-]{1,100})/(\d{8}-\d{6}-\d{6}-[A-Za-z0-9-]{1,8})')

def read(db):
    if db.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='session_notes'").fetchone():
        row=db.execute('SELECT body,revision FROM session_notes WHERE id=1').fetchone()
        if row:
            return row
    return '',0

def write(db, body, expected):
    if len(body)>3000 or '\0' in body:
        raise ValueError('Use at most 3000 characters.')
    db.execute('CREATE TABLE IF NOT EXISTS session_notes(id INTEGER PRIMARY KEY CHECK(id=1),body TEXT NOT NULL,revision INTEGER NOT NULL)')
    if read(db)[1]!=expected:
        raise ValueError('The note changed. Reopen the editor before saving.')
    db.execute('INSERT OR REPLACE INTO session_notes VALUES(1,?,?)',(body,expected+1))

def identify(url):
    match=LINK.fullmatch(url)
    if not match:
        raise ValueError('Invalid session link.')
    ws,key=match.groups()
    path=ROOT/'Sessions'/ws/'Recordings'/(key+'.sqlite')
    if not path.is_file() or path.is_symlink() or path.resolve()!=path:
        raise ValueError('Original recording unavailable on this Mac.')
    return path,ws

def check(db,ws):
    first=db.execute('SELECT workspace,utc FROM events ORDER BY seq LIMIT 1').fetchone()
    if not first or first[0]!=ws:
        raise ValueError('Workspace mismatch.')
    if db.execute('SELECT source,event FROM events ORDER BY seq DESC LIMIT 1').fetchone()!=('logger','session_end'):
        raise ValueError('Session has not ended.')
    return first[1]

def report_path(db,path,ws):
    if db.execute("SELECT 1 FROM sqlite_master WHERE name='destination'").fetchone():
        row=db.execute('SELECT project,custom FROM destination WHERE workspace=?',(ws,)).fetchone()
        if row:
            project,custom=row
            if custom or project:
                folder=Path(custom) if custom else Path(project).parent/'Show Logs'
                yield folder/(path.stem+'.html')
    yield Path.home()/'Documents/QLab Logs'/(path.stem+'.html')
    yield path.with_suffix('.html')

def update_html(path,ws,utc,body,revision):
    text=path.read_text(encoding='utf8')
    first=json.JSONDecoder().raw_decode(text.split('id="data" type="application/json">[',1)[1])[0]
    if (first['workspace'],first['utc'])!=(ws,utc):
        raise ValueError('Report mismatch.')
    prefix,rest=text.split('id="cfg">',1)
    config,suffix=rest.split('</script>',1)
    cfg=json.loads(config)
    cfg.update(sessionNote=body,noteRevision=revision)
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        out=Path(tmp)/path.name
        out.write_text(prefix+'id="cfg">'+json.dumps(cfg).replace('<',r'\u003c')+'</script>'+suffix,encoding='utf8')
        out.replace(path)

def edit(url,body=None,expected=None):
    path,ws=identify(url)
    for _ in range(300):
        if not path.with_suffix('.pending').exists():
            break
        time.sleep(.1)
    else:
        raise ValueError('Export still pending. Reopen notes from the final report.')
    with closing(sqlite3.connect(path.as_uri()+'?mode=rw',uri=True,timeout=3)) as db:
        utc=check(db,ws)
        if body is None:
            return read(db)
        body=body.replace('\r\n','\n').replace('\r','\n').strip()
        with db:
            db.execute('BEGIN IMMEDIATE')
            write(db,body,expected)
        # Serialize report updates against other note writers. Never re-decode a newer show.
        with db:
            db.execute('BEGIN IMMEDIATE')
            body,rev=read(db)
            updated=False
            try:
                for report in dict.fromkeys(report_path(db,path,ws)):
                    if not report.is_file() or report.is_symlink():
                        continue
                    update_html(report,ws,utc,body,rev)
                    import logger
                    project=db.execute('SELECT project FROM destination WHERE workspace=?',(ws,)).fetchone() if db.execute("SELECT 1 FROM sqlite_master WHERE name='destination'").fetchone() else None
                    title=Path(project[0]).stem if project and project[0] else ''
                    records=logger.history_page(report.parent,ws,title)
                    if records is not None and (logger.ROOT/'.historico.sqlite').exists():
                        logger.update_catalog(report.parent,ws,title,records)
                    updated=True
                    copy=report.with_suffix('.sqlite')
                    if copy.is_file() and not copy.is_symlink() and not copy.samefile(path):
                        with closing(sqlite3.connect(copy.as_uri()+'?mode=rw',uri=True)) as other, other:
                            if check(other,ws)!=utc:
                                raise ValueError('Export mismatch.')
                            other.execute('BEGIN IMMEDIATE')
                            write(other,body,expected)
            except (OSError,ValueError,IndexError,KeyError,sqlite3.Error) as e:
                raise ValueError('Saved in SQLite. Check exported copies or run Report again.') from e
            return 'Saved. Reload the report to see the note.' if updated else 'Saved in SQLite. Run Report to refresh the HTML.'

if __name__=='__main__':
    os.umask(0o077)
    try:
        if len(sys.argv)==2:
            note,revision=edit(sys.argv[1])
            print(str(revision)+'|'+note,end='')
        else:
            print(edit(sys.argv[1],sys.stdin.read(),int(sys.argv[2])))
    except (ValueError,OSError,sqlite3.Error) as exc:
        sys.exit(str(exc))
