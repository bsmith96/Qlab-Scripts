"""QLab 4/5 Show Logger. No transport commands."""
import subprocess, struct, argparse, csv, datetime, getpass, json, os, re, select, socket, sqlite3, sys, time
from pathlib import Path
from contextlib import ExitStack, closing
import tempfile
import concurrent.futures
import recovery
import session_notes
import timing
from event_writer import Writer, INSERT
from wire import Stream, message, decode

# Manager installs one runtime per major. Standalone installations remain V5.
QLAB_MAJOR = 4 if Path(__file__).resolve().parents[2].name == 'V4' else 5

ROOT = Path.home() / 'Documents' / 'QLab Logs'
now = time.monotonic
EVENT = '/qlab/event/workspace/'

class Log:
    def __init__(self, folder, ws):
        folder.mkdir(parents=True, exist_ok=True)
        name = datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f') + '-' + ws[:8]
        self.path = folder / (name+'.sqlite')
        self.db = sqlite3.connect(self.path, isolation_level=None)
        self.db.execute('PRAGMA synchronous=FULL')
        self.db.execute('PRAGMA journal_mode=WAL')
        self.db.execute('''CREATE TABLE events(seq INTEGER PRIMARY KEY, utc TEXT, elapsed_ms INTEGER,
            workspace TEXT, source TEXT, event TEXT, number TEXT, name TEXT, cue_id TEXT,
            type TEXT, details TEXT)''')
        self.start = time.monotonic_ns()
        self.ws = ws
        print(self.path, flush=True)

    writer = None

    def async_writer(self,observer,lock):
        self.writer = Writer(self.path,observer,lock)

    def drain(self):
        if self.writer:
            self.writer.finish()
            self.writer = None

    def add(self, source, event, cue=(), details=None):
        stamp = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='milliseconds')
        elapsed = (time.monotonic_ns()-self.start)//1000000
        fields = [str(x) for x in cue[:4]]
        fields += ['']*(4-len(fields))
        extra = json.dumps(details,ensure_ascii=False) if details is not None else ''
        row = (stamp,elapsed,self.ws,source,event,*fields,extra)
        if self.writer:
            if source=='logger' and event in ('heartbeat','session_end'):
                row = (*row[:-1],json.dumps({'peak_buffer_bytes':self.writer.peak_bytes}))
            try:
                self.writer.send(row,critical=(source=='operator' or event in ('session_start','session_end','gap')))
            except OSError as exc:
                raise RuntimeError('SQLite writer disconnected') from exc
        else:
            self.db.execute(INSERT,row)
        if event not in ('heartbeat','workspace_tree') and sys.stdout.isatty():
            print(stamp,source,event,*[ascii(x) for x in fields[:2]+[extra] if x],flush=True)

SETTINGS = Path.home() / 'Library/Application Support/QLab Show Logger/exports.json'

def resource(folder, name):
    # The installer bundles resources alongside the Python modules.
    engine = Path(__file__).resolve().parent
    return engine.parent / folder / name if engine.name == 'Engine' else engine / name


def options():
    try:
        config = json.loads(SETTINGS.read_text())
        return config.get('EXPORT_SQLITE') is True, config.get('EXPORT_JSONL') is True
    except (OSError, ValueError, AttributeError):
        return False, False

def project_path(ws):
    if not re.fullmatch('[a-zA-Z0-9-]+',ws):
        return None
    script = f'''if not (application id "com.figure53.QLab.{QLAB_MAJOR}" is running) then return ""
    tell application id "com.figure53.QLab.{QLAB_MAJOR}"
        set matches to every workspace whose unique id is "{ws}"
        if (count matches) is not 1 then return ""
        return path of item 1 of matches
    end tell'''
    try:
        value = subprocess.check_output(['/usr/bin/osascript','-e',script],
            timeout=3,stderr=subprocess.DEVNULL,text=True).rstrip('\n')
        path = Path(value)
        if path.is_absolute() and path.suffix.lower()==f'.qlab{QLAB_MAJOR}' and path.exists():
            return path
    except (OSError,subprocess.SubprocessError):
        pass
    return None

def export(path, preview=False, flags=None, workspace_file=None):
    with closing(sqlite3.connect(path.resolve().as_uri()+'?mode=ro',uri=True)) as db:
        db.execute('BEGIN')
        last = db.execute('SELECT source,event FROM events ORDER BY seq DESC LIMIT 1').fetchone()
        saved = None
        incomplete = not preview and last != ('logger','session_end')
        if db.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='destination'").fetchone():
            workspace,project,custom = db.execute('SELECT * FROM destination').fetchone()
            current = None if custom else project_path(workspace)
            saved = current or (Path(project) if project else None)
            folder = Path(custom) if custom else (saved.parent/'Show Logs' if saved and saved.exists() else ROOT)
        else:
            folder = path.parent
        versions = []
        if not preview and not db.execute("SELECT 1 FROM events WHERE event='workspace_tree' LIMIT 1").fetchone():
            candidate = workspace_file or saved
            if candidate:
                try:
                    versions = session_versions(db,candidate,db.execute('SELECT workspace FROM events LIMIT 1').fetchone()[0])
                except Exception as exc:
                    print('Workspace indisponível:',type(exc).__name__,file=sys.stderr)
        for target in dict.fromkeys([folder,ROOT,path.parent]):
            try:
                target.mkdir(parents=True,exist_ok=True)
                output = target/path.name
                if preview:
                    output = output.with_suffix('.preview.sqlite')
                elif incomplete:
                    output = output.with_suffix('.recuperado.sqlite')
                write_outputs(db,output,flags if flags is not None else options(),path,
                              'preview' if preview else 'incomplete' if incomplete else 'complete',versions)
                return output.with_suffix('.html')
            except OSError as exc:
                print('Falha ao exportar:',exc,file=sys.stderr)
        raise OSError('Nenhum destino disponível para exportação')

def marker_ids(ws):
    if not re.fullmatch('[A-Za-z0-9-]{1,100}',ws):
        return set()
    script=f'''if not (application id "com.figure53.QLab.{QLAB_MAJOR}" is running) then return ""
    tell application id "com.figure53.QLab.{QLAB_MAJOR}"
        tell (first workspace whose unique id is "{ws}")
            set ids to uniqueID of every cue whose q type is "Script" and script source contains "qlab.recall.show-logger-marker"
            set AppleScript's text item delimiters to linefeed
            return ids as text
        end tell
    end tell'''
    try:
        return set(subprocess.check_output(['/usr/bin/osascript','-e',script],text=True,timeout=4,stderr=subprocess.DEVNULL).splitlines())
    except (OSError,subprocess.SubprocessError):
        return set()

def general_link():
    return f'<a class="home" style="color:inherit" href="{(ROOT/"historico-geral.html").as_uri()}">QLab Show Logger</a>'

def note_link(url, path):
    from html import escape
    try:
        with path.open('rb') as report:
            head=report.read(65536).decode('utf8','ignore')
            if 'id="noteButton"' not in head:
                return ''
            config=head.partition('id="cfg">')[2]
            while config and '</script>' not in config:
                chunk=report.read(65536)
                if not chunk:
                    break
                config+=chunk.decode('utf8','ignore')
            note=json.loads(config.partition('</script>')[0]).get('sessionNote')
            if not isinstance(note,str) or not note.strip():
                return ''
    except (OSError,ValueError,AttributeError):
        return ''
    return f'<a class="noteLink" href="{url}#notes" title="{escape(note.strip(),quote=True)}" aria-label="Session notes"><svg aria-hidden="true" width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"><path d="M5 4h14q2 0 2 2v10q0 2-2 2h-9l-5 4v-4q-2 0-2-2V6q0-2 2-2Z"/><path d="M7 9h10M7 13h7"/></svg></a>'

NOTE_STYLE = """<style>.sessionLine{display:grid;grid-template-columns:minmax(0,1fr) 42px;align-items:stretch}
.sessionLine .noteLink{display:grid;place-items:center;color:#82e0ce;padding:0;grid-template-columns:auto;border-top:1px solid #334451}
.sessionLine .noteLink:hover{background:#203142}</style>"""

def update_catalog(folder,ws,title,records):
    from html import escape
    ROOT.mkdir(parents=True,exist_ok=True)
    target=ROOT/'historico-geral.html'
    with closing(sqlite3.connect(ROOT/'.historico.sqlite')) as db, db:
        db.execute('CREATE TABLE IF NOT EXISTS reports (folder, workspace, title, stamp, file, label, priority, PRIMARY KEY(folder,file))')
        db.execute('DELETE FROM reports WHERE folder=? AND workspace=?',(str(folder.resolve()),ws))
        db.executemany('INSERT OR REPLACE INTO reports VALUES(?,?,?,?,?,?,?)',
                       [(str(folder.resolve()),ws,title,*record) for record in records])
        groups={}
        for base,key,name,stamp,file,label,_ in db.execute('SELECT * FROM reports ORDER BY stamp DESC,priority,file'):
            path=Path(base)/file
            if not path.is_file() or path.is_symlink():
                continue
            group=groups.setdefault(key,dict(title='',logs={}))
            if name and not group['title']:
                group['title']=name
            group['logs'].setdefault(stamp,(path,label))
        count=sum(len(g['logs']) for g in groups.values())
        page="""<!doctype html><html lang="en-GB"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>All projects · QLab Show Logger</title><style>
body{background:#10161e;color:#e3edf3;font:15px system-ui;margin:22px 4vw}
header,a,span{color:#82e0ce}header{font-weight:600;line-height:32px}
h1{font-size:32px;letter-spacing:-1px;margin:6px 0 20px}small{font:14px system-ui;color:#9eb1c6}
details{margin-bottom:20px}summary{cursor:pointer;font-size:18px;font-weight:600;padding:12px 0}
summary small{margin-left:12px}a{text-decoration:none}a:hover{text-decoration:underline}
.row{display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;padding:12px;border-top:1px solid #334451;font-variant-numeric:tabular-nums;color:inherit}
.row:hover{background:#203142;text-decoration:none}
</style><header>QLab Show Logger</header>"""
        page+=NOTE_STYLE+f'<h1>All projects <small>{len(groups)} projects · {count} sessions</small></h1>'
        for key,group in groups.items():
            logs=group['logs']
            page+=f'<details open><summary title="{escape(key)}">{escape(group["title"] or key)}<small>{len(logs)}</small></summary>'
            for stamp,(path,label) in logs.items():
                date=datetime.datetime.fromtimestamp(stamp)
                page+=f'<div class="sessionLine"><a class="row" href="{path.as_uri()}"><b>{date:%d/%m/%Y · %H:%M:%S}</b><span>{escape(label.replace("Sessão","Session"))}</span></a>{note_link(path.as_uri(),path)}</div>'
            page+='</details>'
        with tempfile.TemporaryDirectory(dir=ROOT) as tmp:
            new=Path(tmp)/target.name
            new.write_text(page+'</html>',encoding='utf8')
            new.replace(target)

def history_link(ws,title='Session'):
    from html import escape
    if not re.fullmatch('[a-zA-Z0-9-]+',ws or ''):
        return 'QLab / Show Logger'
    return f'<a href="historico-{ws}.html" style="color:inherit;text-underline-offset:4px" title="View logs for this workspace">{escape(title)}</a>'

FAILURE_EVENT = re.compile(r'gap|.*failed|.*denied|error|offline|overflow|media_skipped|media_timeout|media_pending',re.I)

def report_failures(path):
    try:
        with path.open('rb') as stream:
            stream.seek(max(0,path.stat().st_size-128))
            cached=re.search(rb'<!--failures:(\d+)-->\s*$',stream.read())
            if cached:
                return int(cached[1])
        # Older reports only store the original events.
        payload=path.read_text(encoding='utf8').split('id="data" type="application/json">',1)[1].split('</script>',1)[0]
        return sum(bool(FAILURE_EVENT.fullmatch(row.get('event') or '')) for row in json.loads(payload))
    except (OSError,ValueError,IndexError,AttributeError,TypeError):
        return None

def history_page(folder,ws,title=''):
    from html import escape
    from urllib.parse import quote
    if not re.fullmatch('[a-zA-Z0-9-]+',ws or ''):
        return
    target=folder/f'historico-{ws}.html'
    entries=[]
    records=[]
    for path in folder.glob('*.html'):
        if path.name.startswith('historico-') or path.is_symlink() or not path.is_file():
            continue
        try:
            with path.open('rb') as stream:
                head=stream.read(1048576).decode('utf8','ignore')
            first=json.JSONDecoder().raw_decode(head.split('id="data" type="application/json">[',1)[1])[0]
            if not isinstance(first,dict) or first.get('workspace')!=ws:
                continue
            stamp=datetime.datetime.fromisoformat(first['utc']).astimezone()
        except (ValueError,TypeError,IndexError,KeyError,OSError):
            continue
        duration=re.search(r'(Session|Sessão|Show) · ([0-9:.]+)',head.split('</header>')[0])
        status='Preview' if path.stem.endswith('.preview') else 'Recovered' if path.stem.endswith('.recuperado') else 'Report'
        label=status
        if duration:
            parts=re.fullmatch(r'(\d+):(\d{2}):(\d{2})(?:\.(\d+))?',duration.group(2))
            if parts:
                h,m,sec,frac=parts.groups()
                seconds=int(h)*3600+int(m)*60+int(sec)+int(bool((frac or '').strip('0')))
                label=duration.group(1).replace('Sessão','Session')+' · '+timing.duration(seconds*1000)[:-4]
        if duration and status!='Report':
            label+=' · '+status
        records.append((stamp.timestamp(),path.name,label,{'Report':0,'Recovered':1,'Preview':2}[status]))
        failures=report_failures(path)
        badge='alert' if failures else 'ok' if failures==0 else 'unknown'
        total=failures if failures is not None else '—'
        entries.append((stamp,f'<div class="sessionLine"><a href="{quote(path.name)}"><b>{stamp:%d/%m/%Y · %H:%M:%S} <time datetime="{stamp.isoformat()}"></time></b><span>{label}<span class="faults {badge}">Failures: {total}</span></span><small>{escape(path.name)}</small></a>{note_link(quote(path.name),path)}</div>'))
    page="""<!doctype html><html lang="en-GB"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>History · Show Logger</title><style>
body{background:#10161e;color:#e3edf3;font:15px system-ui;margin:22px 4vw 0}header{display:flex;align-items:center;min-height:32px}
time{display:inline-block;color:#9eb1c6;font-size:14px;font-weight:400;margin-left:6px}header,span{color:#82e0ce}header,small{overflow-wrap:anywhere}html{scrollbar-gutter:stable}header{font-weight:600}h1{font-size:32px;line-height:40px;letter-spacing:-1px;font-weight:550}
a{color:inherit;text-decoration:none;display:grid;grid-template-columns:1fr auto;gap:8px;border-top:1px solid #334451;padding:18px 12px}
a:hover,a:focus{background:#203142}small{grid-column:1/-1;color:#9eb1c6}b,span{font-variant-numeric:tabular-nums}
@media(max-width:560px){a{grid-template-columns:1fr}}</style>"""
    suffix='&nbsp;/ '+escape(title) if title else ''
    page+=NOTE_STYLE+f'<header data-workspace="{ws}">{general_link()}{suffix}</header>'
    page+=r"""<style>
 header a.home{display:inline;border:0;padding:0;user-select:text}header a.home:hover{text-decoration:underline;background:none}
 .toolbar{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;margin:6px 0 14px}
h1{margin:0}.actions{display:flex;gap:8px;flex-wrap:wrap}
button{font:500 13px system-ui;color:#b9cad9;background:transparent;border:1px solid #384c5f;border-radius:6px;padding:6px 10px;cursor:pointer}
button:hover,button:focus-visible{color:#82e0ce;border-color:currentColor;background:#182633}
output:not(:empty){display:block;color:#adc2d3;font-size:13px;margin-bottom:12px}
</style><div class="toolbar"><h1>Log history</h1>
<style>.faults.ok{visibility:hidden}.faults{display:inline-block;margin-left:16px;font-weight:600;min-width:75px}.alert{color:#ff8585}.unknown{color:#9eb1c6}
#split{color:#82e0ce;border-color:#43776e}#split[aria-pressed=true]{background:#20403e}
button:disabled{opacity:.45;cursor:default}output a{display:inline-block;border:0;padding:4px 8px;color:#82e0ce;text-decoration:underline;overflow-wrap:anywhere}
.actions[hidden]{display:none}.actions{align-items:center}.toolbar{position:sticky;top:0;z-index:2;background:#10161e;padding:5px 0}a{user-select:none;-webkit-user-select:none;touch-action:pan-y}a.chosen{background:#163338;box-shadow:inset 3px 0 #82e0ce}a.chosen b:before{content:"✓  ";color:#82e0ce}</style>
<div id="actions" hidden class="actions" role="group" aria-label="Export history">
<span id="amount"></span><button id="toggle">Select all</button>
<button id="split" aria-pressed="false" title="Switch between a single file and one file per session">Combined</button>
<button id="summary">↓ Timing</button><button id="json">↓ JSON</button><button id="jsonl">↓ JSONL</button>
<button id="full" title="Select the Show Logs folder to export all events">↓ Full CSV</button>
<button id="media" title="Audio and video CSV with estimated durations. Select the Show Logs folder">↓ QLab Media Log</button>
</div></div>
<input id="folder" type="file" webkitdirectory multiple hidden>
<output id="message" role="status"></output>
<script>
const mediaHeader='Date,Time,Cue,Cue Number,File Path,Duration,Start File Time,Rate Adjusted,Title,Artist,Album,Copyright,Publisher';
const fields=['seq','utc','elapsed_ms','workspace','source','event','number','name','cue_id','type','details','armed','inferred_from'];
const pad=n=>String(n).padStart(2,'0');
const clock=s=>[Math.floor(s/3600),Math.floor(s/60)%60,s%60].map(pad).join(':');
function mediaRows(rows){
 const result=[],active=new Map(),targets=new Map();
 for(const r of rows){
  const id=r.cue_id;
  if(r.source==='logger'&&['gap','overflow'].includes(r.event)){active.clear();targets.clear()}
  if(!id)continue;
  if(r.armed!=='N'&&r.source==='QLab'&&r.event==='cue/start'&&/^(audio|video)$/i.test(r.type)){
   const d=new Date(r.utc),date=[d.getFullYear(),pad(d.getMonth()+1),pad(d.getDate())].join('/');
   const time=[d.getHours(),d.getMinutes(),d.getSeconds()].map(pad).join(':');
   const line=[date,time,r.name,r.number,'','','','','','','','',''];
   result.push(line);
   active.set(id,{line,start:r.elapsed_ms});
   targets.set(id,line);
  }else if((r.event==='media_target'||r.event==='media_cached')&&targets.has(id)){
   try{const path=JSON.parse(r.details);if(typeof path==='string')targets.get(id)[4]=path}catch{}
   targets.delete(id);
  }else if(r.source==='QLab'&&r.event==='cue/stop'&&active.has(id)){
   const {line,start}=active.get(id);
   if(r.elapsed_ms>=start)line[5]=clock(Math.round((r.elapsed_ms-start)/1000));
   active.delete(id);
  }
 }
 return result.filter(line=>! /\.(?:png|jpe?g|tiff?|heic|bmp|pdf|psd)$/i.test(line[4]));
}
function csvLine(values){
 return values.map(v=>{
  let s=String(v??'');
  if(/^\s*[=+@-]/.test(s))s="'"+s;
  return /[",\r\n]/.test(s)?'"'+s.replaceAll('"','""')+'"':s;
 }).join(',')+'\r\n';
}
function readRows(text){
 const tag='<script id="data" type="application/json">',a=text.indexOf(tag),b=text.indexOf('<\/script>',a);
 if(a<0||b<0)throw Error('Invalid report');
 return JSON.parse(text.slice(a+tag.length,b));
}
async function consolidate(files,names,ws,mode){
 const media=mode==='media';
 const parts=[(media?mediaHeader:'session,'+fields.join(','))+'\r\n'];
 if(mode==='summary'||mode==='jsonl')parts.length=0;
 if(mode==='json')parts[0]='[';
 const seen=new Set();
 let count=0;
 const ordered=names.slice().reverse();
 const rank=n=>n.endsWith('.preview.html')?2:n.endsWith('.recuperado.html')?1:0;
 const best=new Map();
 for(const name of ordered){
  const base=name.replace(/(?:\.preview|\.recuperado)?\.html$/,'');
  if(!best.has(base)||rank(name)<rank(best.get(base)))best.set(base,name);
 }
 for(const name of best.values()){
  const file=files.get(name);
  if(!file)throw Error('Select the correct folder. Missing '+name);
  const text=await file.text(),rows=readRows(text);
  if(!rows.length||rows.some(r=>r.workspace!==ws))throw Error('Workspace mismatch in '+name);
  const key=rows[0].utc;
  if(seen.has(key))continue;
  seen.add(key);
  if(mode==='json'||mode==='jsonl'){
   const chunk=rows.map(r=>JSON.stringify({session:name,...r}));
   if(mode==='json')parts.push((count?',':'')+chunk.join(','));
   else parts.push(chunk.join('\n')+'\n');
   count+=rows.length;continue
  }
  if(mode==='summary'){
   const match=text.match(/id="summaryData">([\s\S]*?)<\/script>/);
   if(!match)throw Error('Summary unavailable in '+name);
   const csv=JSON.parse(match[1]).replace(/^\uFEFF/,'');
   if(!parts.length)parts.push(csv.slice(0,csv.indexOf('\n')+1));
   const body=csv.slice(csv.indexOf('\n')+1);
   parts.push(body);count+=(body.match(/\n/g)||[]).length;continue
  }
  const lines=media?mediaRows(rows):rows.map(r=>[name,...fields.map(k=>r[k])]);
  parts.push(lines.map(csvLine).join(''));
  count+=lines.length;
 }
 if(mode==='json')parts.push(']');
 return {parts,count,sessions:seen.size};
}
const folder=document.getElementById('folder'),msg=document.getElementById('message');
const formats={full:'events.csv',media:'media log.csv',summary:'timing.csv',json:'events.json',jsonl:'events.jsonl'};
const split=document.getElementById('split');
let individual=false,request=null;
split.onclick=()=>{
 individual=!individual;
 split.setAttribute('aria-pressed',String(individual));
 split.textContent=individual?'Individual':'Combined';
};
for(const mode of Object.keys(formats))document.getElementById(mode).onclick=()=>{
 if(!chosen.size)return;
 const names=entries.filter(a=>chosen.has(a)).map(a=>decodeURIComponent(a.getAttribute('href')).normalize());
 request={mode,individual,names};
 folder.value='';folder.click();
};
function clearMessage(){
 for(const link of msg.querySelectorAll('a'))URL.revokeObjectURL(link.href);
 msg.textContent='';
}
folder.onchange=async()=>{
 if(!folder.files.length||!request)return;
 const {mode,individual,names}=request;
 clearMessage();
 try{
  msg.textContent='Exporting…';
  const files=new Map([...folder.files].filter(f=>f.webkitRelativePath.split('/').length===2).map(f=>[f.name.normalize(),f]));
  const ws=document.querySelector('header').dataset.workspace;
  const batches=individual?names.map(name=>[name]):[names];
  const links=[];
  let total=0;
  for(const batch of batches){
   const {parts,count}=await consolidate(files,batch,ws,mode);
   const prefix=individual?batch[0].replace(/\.html$/i,''):ws;
   const type=mode==='json'?'application/json':mode==='jsonl'?'application/x-ndjson':'text/csv;charset=utf-8';
   links.push({name:prefix+' '+formats[mode],blob:new Blob(parts,{type})});
   total+=count;
  }
  msg.textContent=links.length+(links.length===1?' file':' files')+' · '+total+' records ';
  for(const file of links){
   const a=document.createElement('a');
   a.href=URL.createObjectURL(file.blob);
   a.download=a.textContent=file.name;
   msg.append(a);a.click();
  }
 }catch(e){msg.textContent=e.message}
};
</script>"""
    page+=''.join(row for _,row in sorted(entries,reverse=True))
    page+="""<script>
const entries=[...document.querySelectorAll('.sessionLine > a:not(.noteLink)')];
const chosen=new Set();
const bar=document.getElementById('actions'),toggle=document.getElementById('toggle');
let anchor=-1,subtract=false;
const undoList=[],redoList=[];
function remember(){
 const state=JSON.stringify({ids:entries.flatMap((a,i)=>chosen.has(a)?[i]:[]),anchor,subtract});
 if(undoList.at(-1)===state)return;
 undoList.push(state);if(undoList.length>100)undoList.shift();
 redoList.length=0;
}
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'){
  endDrag();chosen.clear();anchor=-1;sync();bar.hidden=true;return;
 }
 if(!(e.metaKey||e.ctrlKey)||e.altKey)return;
 const key=e.key.toLowerCase();
 if(key==='a'){
  e.preventDefault();entries.forEach(a=>chosen.add(a));anchor=-1;sync();
 }else if(key==='z'){
  e.preventDefault();endDrag();
  if(e.shiftKey){if(!redoList.length)return;undoList.push(redoList.pop())}
  else{if(undoList.length<2)return;redoList.push(undoList.pop())}
  const s=JSON.parse(undoList.at(-1));
  chosen.clear();s.ids.forEach(i=>chosen.add(entries[i]));anchor=s.anchor;subtract=s.subtract;sync();
 }
});
let idleTimer;
function keepSelection(){
 clearTimeout(idleTimer);
 if(!bar.hidden&&!chosen.size)idleTimer=setTimeout(()=>{bar.hidden=true},5000);
}
for(const event of ['pointermove','pointerdown','keydown','click','wheel','focusin'])document.addEventListener(event,keepSelection);
function sync(){
 if(!drag)remember();
 if(chosen.size)bar.hidden=false;
 keepSelection();
 for(const id of Object.keys(formats))document.getElementById(id).disabled=!chosen.size;
 toggle.textContent=chosen.size===entries.length?'Deselect all':'Select all';
 document.getElementById('amount').textContent=chosen.size+' of '+entries.length;
 entries.forEach(a=>a.classList.toggle('chosen',chosen.has(a)));
 clearMessage();
}
toggle.onclick=()=>{
 anchor=-1;
 if(chosen.size===entries.length)chosen.clear();else entries.forEach(a=>chosen.add(a));
 sync()
};
let drag=null,hold,block=false;
function choose(i){
 chosen.clear();drag.original.forEach(a=>chosen.add(a));
 for(let j=Math.min(i,drag.first);j<=Math.max(i,drag.first);j++){
  if(drag.remove)chosen.delete(entries[j]);else chosen.add(entries[j]);
 }
 sync();
}
entries.forEach((a,i)=>{
 a.draggable=false;
 a.title='Press and hold to select, then drag across other sessions';
 a.onpointerdown=e=>{
  if(e.button!==0)return;
  block=false;
  const start=()=>{
   if(!e.shiftKey||anchor<0){anchor=i;subtract=chosen.has(a)}
   drag={first:anchor,remove:subtract,original:new Set(chosen)};block=true;choose(i)
  };
  if(!bar.hidden||e.shiftKey||e.metaKey||e.ctrlKey)start();else hold=setTimeout(start,420);
 };
 a.onclick=e=>{if(block||!bar.hidden||e.metaKey||e.shiftKey||e.ctrlKey){e.preventDefault();block=false}};
 a.onkeydown=e=>{if(e.key===' '){e.preventDefault();anchor=i;subtract=chosen.has(a);if(chosen.has(a))chosen.delete(a);else chosen.add(a);sync()}};
 a.oncontextmenu=e=>{if(drag)e.preventDefault()};
});
document.addEventListener('pointermove',e=>{
 if(!drag)return;
 const i=entries.indexOf(document.elementFromPoint(e.clientX,e.clientY)?.closest('a'));
 if(i>=0&&drag.last!==i){drag.last=i;choose(i)}
});
function endDrag(){clearTimeout(hold);if(drag){drag=null;remember()}}
document.addEventListener('pointerup',endDrag);
document.addEventListener('pointercancel',endDrag);
sync();
const relative=new Intl.RelativeTimeFormat('en-GB',{numeric:'always'});
function age(ms){
 const seconds=Math.floor(ms/1000);
 if(Math.abs(seconds)<60)return 'now';
 for(const [unit,size] of [['year',31536000],['month',2592000],['week',604800],['day',86400],['hour',3600],['minute',60]]){
  if(Math.abs(seconds)>=size)return relative.format(-Math.trunc(seconds/size),unit);
 }
}
function refresh(){
 const now=Date.now();
 for(const t of document.querySelectorAll('time[datetime]'))t.textContent=age(now-Date.parse(t.dateTime));
}
refresh();
setInterval(refresh,60000);
document.addEventListener('visibilitychange',refresh);
</script>"""
    with tempfile.TemporaryDirectory(dir=folder) as tmp:
        new=Path(tmp)/target.name
        new.write_text(page+'</html>',encoding='utf8')
        new.replace(target)
    return records

# Read-only subset of QLabExchange.workspace/inventory. Never instantiate archive classes.
def decode_workspace(data):
    import plistlib
    outer = plistlib.loads(data)
    objects = outer['$objects']
    root = objects[outer['$top']['root'].data]
    slots = {objects[k.data]:objects[v.data] for k,v in zip(root['NS.keys'],root['NS.objects'])}

    def scalar(value):
        return value.get('NS.string') if isinstance(value,dict) else value

    major = int(scalar(slots['QLabShortVersionString']).split('.')[0])
    if major not in (3,4,5):
        raise ValueError('Versão incompatível')
    identity = scalar(slots['uniqueID'])
    if not identity:
        raise ValueError('Workspace sem identidade')
    inner = plistlib.loads(slots['cueLists']['NS.data'])
    pool = inner['$objects']
    seen = set()

    def field(c,key):
        value = c.get(key)
        if isinstance(value,plistlib.UID):
            value = pool[value.data] if value.data else None
        return scalar(value)

    def children(parent):
        out = []
        for ref in pool[parent['cues'].data]['NS.objects']:
            obj = pool[ref.data]
            uid = field(obj,'uniqueID')
            if uid is None or str(uid) in seen:
                raise ValueError('ID de cue ausente ou duplicado')
            seen.add(str(uid))
            kind = pool[obj['$class'].data]['$classname']
            cue = {'uniqueID':str(uid),'type':kind[:-3] if kind.endswith('Cue') else kind}
            for key in ('number','name','armed','groupMode','continueMode','preWait','postWait','colorName','flagged'):
                value = field(obj,key)
                if isinstance(value,(bool,int,float,str)):
                    cue[key] = value
            target = obj.get('cueTarget')
            if target and target.data:
                cue['targetID'] = str(field(pool[target.data],'uniqueID'))
            if not cue.get('targetID') and field(obj,'cueTargetUniqueID'):
                cue['targetID'] = str(field(obj,'cueTargetUniqueID'))
            def linked(record,key):
                ref=record.get(key)
                if isinstance(ref,plistlib.UID) and ref.data and isinstance(pool[ref.data],dict):
                    return pool[ref.data]
                return {}
            alias=linked(obj,'fileTarget')
            path=field(alias,'lastKnownPath') or field(alias,'relativePath')
            if isinstance(path,str) and path:
                cue['fileName']=Path(path).name
            color=linked(obj,'color')
            rgb=linked(color,'NSColor') or color
            components=rgb.get('NSComponents') or rgb.get('NSRGB')
            if isinstance(components,bytes) and cue.get('colorName')!='none':
                try:
                    parts=components.rstrip(b'\0').split()
                    if len(parts)>=3:
                        cue['rgb']='#'+''.join('%02x'%round(255*max(0,min(1,float(x)))) for x in parts[:3])
                except (ValueError,OverflowError):
                    pass
            duration=field(obj,'duration')
            if field(obj,'infiniteLoop'):
                cue['infinite']=True
            elif isinstance(duration,(int,float)) and duration>=0:
                cue['duration']=duration
            elif kind in ('AudioCue','VideoCue') and not linked(obj,'slices').get('NS.objects'):
                start,end,rate,count=(field(obj,k) for k in ('startTime','endTime','rate','playCount'))
                if all(isinstance(n,(int,float)) for n in (start,end,rate,count)) and end>=start>=0 and rate>0 and count>0:
                    cue['estimatedDuration']=(end-start)*count/rate
            if 'cues' in obj:
                cue['cues'] = children(obj)
            out.append(cue)
        return out

    return str(identity), major, children(pool[inner['$top']['root'].data])


def saved_versions(project, ws, start, end):
    """Use only saves observed by the end of this session. Times are file mtimes."""
    import unicodedata
    def norm(name):
        return unicodedata.normalize('NFC',name).casefold()
    candidates = [project]
    stem = norm(project.stem)
    try:
        for folder in project.parent.iterdir():
            if norm(folder.name) not in ('backups',stem+' backups') or folder.is_symlink():
                continue
            try:
                for f in folder.iterdir():
                    if norm(f.name).startswith(stem) and f.suffix.lower() in (
                            '.cues','.qlab4','.qlab5','.cuesbackup','.qlab4backup','.qlab5backup'):
                        candidates.append(f)
            except OSError:
                continue
    except OSError:
        pass
    files = []
    for f in candidates:
        try:
            if not f.is_symlink() and f.is_file():
                st = f.stat()
                stamp = st.st_mtime_ns//1000000
                if stamp<=end and st.st_size<=128*1024*1024:
                    files.append((stamp,f))
        except OSError:
            continue
    versions = []
    for stamp,f in sorted(files,reverse=True):
        try:
            data = f.read_bytes()
            if f.stat().st_mtime_ns//1000000!=stamp:
                continue
            identity,major,tree = decode_workspace(data)
            if identity.casefold()!=ws.casefold():
                continue
            json.dumps(tree,allow_nan=False)
        except Exception as exc:
            print('Workspace ignorado:',f.name,type(exc).__name__,file=sys.stderr)
            continue
        versions.append(dict(at=max(0,stamp-start),saved=stamp,backup=f!=project,major=major,tree=tree))
        if stamp<=start:
            break
    result = []
    for version in reversed(versions):
        if not result or result[-1]['tree']!=version['tree']:
            result.append(version)
    return result


def session_versions(db,project,ws):
    def millis(order):
        utc,elapsed = db.execute('SELECT utc,elapsed_ms FROM events ORDER BY seq '+order+' LIMIT 1').fetchone()
        return round(datetime.datetime.fromisoformat(utc).timestamp()*1000),elapsed
    first,offset = millis('ASC')
    last,_ = millis('DESC')
    return saved_versions(project,ws,first-offset,last)


def write_outputs(db,output,flags,source,state,versions=None):
    save_db,save_json = flags
    note,revision=session_notes.read(db)
    ws=(db.execute('SELECT workspace FROM events ORDER BY seq LIMIT 1').fetchone() or ('',))[0]
    title=''
    destination=db.execute("SELECT 1 FROM sqlite_master WHERE name='destination'").fetchone()
    if destination:
        project=db.execute('SELECT project FROM destination LIMIT 1').fetchone()
        if project and project[0]:
            title=Path(project[0]).stem
    if not title:
        start=db.execute("SELECT details FROM events WHERE event='session_start' LIMIT 1").fetchone()
        if start and start[0]:
            try:
                title=str(json.loads(start[0]).get('title') or '')
            except (ValueError,AttributeError):
                pass
    ids=marker_ids(ws) if state=='complete' and db.execute("SELECT 1 FROM events WHERE event='marker' LIMIT 1").fetchone() else set()
    extra=timing.annotations(db,ids)
    rows = db.execute('SELECT * FROM events ORDER BY seq')
    keys = [x[0] for x in rows.description]
    before,after = resource('Web', 'report.html').read_text().split('__EVENTS__')
    before=before.replace('<!--GENERAL-->',general_link()).replace('<!--HISTORY-->',history_link(ws,title or output.stem))
    with tempfile.TemporaryDirectory(dir=output.parent) as work:
        base = Path(work)/output.name
        with ExitStack() as files:
            csv_file = files.enter_context(base.with_suffix('.csv').open('w',encoding='utf-8-sig',newline=''))
            html = files.enter_context(base.with_suffix('.html').open('w',encoding='utf8'))
            lines = files.enter_context(base.with_suffix('.jsonl').open('w',encoding='utf8')) if save_json else None
            writer = csv.writer(csv_file)
            timing.timing_csv(db,writer,state=='incomplete')
            csv_file.flush()
            summary = json.dumps(base.with_suffix('.csv').read_text(encoding='utf8')).replace('<',r'\u003c')
            start_ms, end_ms = timing.boundaries(db)
            last_ms = db.execute('SELECT max(elapsed_ms) FROM events').fetchone()[0] or 0
            total = timing.duration((end_ms if end_ms is not None else last_ms)-(start_ms or 0))
            label = 'Show' if start_ms is not None else 'Session'
            before = before.replace('<!--DURATION-->',label+' · '+total)
            notice = {'preview':'Partial preview · Recording in progress',
                      'incomplete':'Session interrupted · Recovered through the last saved event',
                      'complete':''}[state]
            html.write(before.replace('<!--SUMMARY-->',summary).replace('<!--CONFIG-->',json.dumps(dict(sqlite=save_db,jsonl=save_json,versions=versions or [],sessionNote=note,noteRevision=revision,recording=source.stem)).replace('<',r'\u003c')).replace('<!--SESSION_STATUS-->', '<p class="bad">'+notice+'</p>' if notice else '')+'[')
            failure_count=0
            for i,row in enumerate(rows):
                record=dict(zip(keys,row),armed='',inferred_from='')
                record.update(extra.get(record['seq'],{}))
                failure_count+=bool(FAILURE_EVENT.fullmatch(record.get('event') or ''))
                data = json.dumps(record,ensure_ascii=False)
                if lines:
                    lines.write(data+'\n')
                html.write((',' if i else '')+data.replace('<',r'\u003c'))
            html.write(']'+after+f'<!--failures:{failure_count}-->')
        if save_db and output.resolve()!=source.resolve():
            with closing(sqlite3.connect(base)) as copy:
                db.backup(copy)
                copy.execute('PRAGMA journal_mode=DELETE')
        for item in Path(work).iterdir():
            if item.suffix in {".html",".csv",".sqlite",".jsonl"}:
                item.replace(output.parent/item.name)

    try:
        records=history_page(output.parent,ws,title)
        if records is not None and (destination or source.parent.name=="Recordings"):
            update_catalog(output.parent,ws,title,records)
    except (OSError,sqlite3.Error) as exc:
        print('Falha ao atualizar histórico:',exc,file=sys.stderr)

def discover():
    with socket.create_connection(('127.0.0.1',53000),3) as sock:
        sock.sendall(message('/workspaces'))
        stream = Stream()
        while True:
            for path,args in stream.feed(sock.recv(65536)):
                if path=='/reply/workspaces':
                    return json.loads(args[0]).get('data') or []

def mirror_event(log, packet):
    try:
        path, args = decode(packet)
        if not path.startswith('/') or any(word in path.lower() for word in ('connect','passcode','password','token')):
            return
        log.add('mirror',path,details=args)
    except (ValueError,IndexError, struct.error):
        log.add('mirror','unsupported',details=len(packet))

class Inputs:
    def __init__(self, mirror, midi):
        self.mirror = mirror
        self.midi = midi
        self.buffer = b''
        self.terminal = sys.stdin if sys.stdin.isatty() else None

    def poll(self, log, sock=None, timeout=0.25):
        if hasattr(log,"session"):
            if log.project_lookup and log.project_lookup.done():
                if log.project_lookup.result():
                    log.db.execute('UPDATE destination SET project=?',(str(log.project_lookup.result()),))
                log.project_lookup = None
            log.session.poll(log)
        writable = []
        if log.writer:
            log.writer.flush()
            if log.writer.pending:
                writable.append(log.writer.sock)
        streams = [x for x in (sock,self.mirror,self.midi,self.terminal) if x is not None]
        markers = getattr(getattr(log, 'session', None), 'markers', None)
        if markers is not None:
            streams.append(markers)
        readable,can_write,_ = select.select(streams,writable,[],timeout)
        if markers in readable:
            log.session.receive_markers(log)
        if can_write:
            log.writer.flush()
        if self.terminal in readable:
            note = self.terminal.readline()
            if not note:
                self.terminal = None
            elif note.strip():
                log.add('operator','note',details=note.strip())
        if self.mirror in readable:
            mirror_event(log,self.mirror.recv(65535))
        if self.midi in readable:
            chunk = os.read(self.midi.fileno(),65536)
            if not chunk:
                self.midi = None
                log.add('MIDI','offline')
            else:
                lines = (self.buffer+chunk).split(b'\n')
                self.buffer = lines.pop()
                for line in lines:
                    item = json.loads(line)
                    log.add('MIDI',item.get('event','error' if 'error' in item else 'packet'),details=item)
        return sock in readable

def record_v4_changes(previous, active, log, queries):
    """Infer boundaries only between two valid snapshots of the same connection."""
    if previous is None:
        return
    before, after = ({c['uniqueID']: c for c in rows if c.get('uniqueID')}
                     for rows in (previous, active))
    for rows, other, event in ((before, after, 'cue/stop'), (after, before, 'cue/start')):
        for uid, cue in rows.items():
            if uid in other:
                continue
            fields = (cue.get('number') or '', cue.get('name') or '', uid, cue.get('type') or '')
            log.add('QLab', event, fields, {'estimated': True, 'source': 'runningOrPausedCues'})
            if event == 'cue/start':
                queries.start(fields, log)


class Queries:
    """Per-connection scheduler. Never catch up missed polls in a burst."""
    HEARTBEAT = 5
    SNAPSHOT = 0.25 if QLAB_MAJOR == 4 else 10
    TIMEOUT = 15
    MEDIA_INTERVAL = 0.5
    CACHE_TTL = 30
    MAX_PENDING = 128

    def __init__(self):
        self.heartbeat = self.snapshot = self.lookup = 0
        self.waiting = {}
        self.inflight = {}
        self.cache = {}
        self.skipped = 0
        self.arm_due=0
        self.arm_queue={}
        self.arm_sent={}

    def sample(self,args):
        if len(args)<3 or not re.fullmatch('[a-zA-Z0-9-]{1,100}',str(args[2])):
            return
        uid=str(args[2])
        if uid in self.arm_sent and now()-self.arm_sent[uid]>2:
            del self.arm_sent[uid]
        if len(self.arm_queue)<32 and uid not in self.arm_sent:
            self.arm_queue[uid]=now()

    def start(self, args, log):
        if len(args)<4 or str(args[3]).lower() not in ('audio','video','midi file'):
            return
        uid = str(args[2])
        if not re.fullmatch('[a-zA-Z0-9-]{1,100}',uid):
            return
        identity = tuple(args[:4])
        entry = self.cache.get(uid)
        if entry and entry[0]>now() and entry[1]==identity:
            log.add('logger','media_cached',identity,entry[2])
            return
        self.cache.pop(uid,None)
        if uid in self.inflight and self.inflight[uid][1]==identity:
            return
        if uid not in self.waiting and len(self.waiting)>=self.MAX_PENDING:
            self.skipped += 1
            return
        self.waiting[uid] = identity

    def received(self,uid,data):
        pending = self.inflight.pop(uid,None)
        if pending and uid not in self.waiting and data:
            if len(self.cache)>=512:
                self.cache.pop(next(iter(self.cache)))
            self.cache[uid] = (now()+self.CACHE_TTL,pending[1],data)

    def poll(self,t,send,log,healthy):
        if t>=self.heartbeat:
            send('/thump')
            self.heartbeat = t+self.HEARTBEAT
        if not healthy:
            return
        if self.arm_queue and t>=self.arm_due:
            for uid in list(self.arm_sent):
                if t-self.arm_sent[uid]>2:
                    del self.arm_sent[uid]
            while self.arm_queue and len(self.arm_sent)<2:
                uid=next(iter(self.arm_queue))
                if t-self.arm_queue.pop(uid)<=.5:
                    send('/cue_id/'+uid+'/armed')
                    self.arm_sent[uid]=t
                    self.arm_due=t+.25
                    break
        if t>=self.snapshot:
            send('/runningOrPausedCues')
            self.snapshot = t+self.SNAPSHOT
        if t<self.lookup:
            return
        if self.skipped:
            log.add('logger','media_skipped',details=self.skipped)
            self.skipped = 0
        for uid,(sent,_) in list(self.inflight.items()):
            if t-sent>=5:
                del self.inflight[uid]
                log.add('logger','media_timeout',('','',uid))
        if self.waiting and len(self.inflight)<2:
            uid = next(iter(self.waiting))
            if uid not in self.inflight:
                send('/cue_id/'+uid+'/fileTarget')
                self.inflight[uid] = (t,self.waiting.pop(uid))
                self.lookup = t+self.MEDIA_INTERVAL


def monitor(log, password, inputs, duration=0):
    root = '/workspace/'+log.ws
    end = now()+duration if duration else float('inf')
    with socket.create_connection(('127.0.0.1',53000),3) as sock:
        def send(path,*args):
            sock.sendall(message(root+path,*args))
        send('/connect',*([password] if password else []))
        stream = Stream()
        ready = confirmed = False
        last = tick = now()
        queries = Queries()
        log.queries = queries
        previous = None
        while now()<end:
            t = now()
            if t-last>queries.TIMEOUT:
                raise TimeoutError('No response from QLab')
            if ready:
                queries.poll(t,send,log,t-last<queries.HEARTBEAT+1)
            if not inputs.poll(log,sock):
                continue
            for path,args in stream.feed(sock.recv(65536)):
                if QLAB_MAJOR == 5 and path.startswith(EVENT):
                    kind = path[len(EVENT):]
                    if kind.endswith(('/number','/name','/uniqueID','/type')):
                        continue
                    log.add('QLab',kind,args,args[4:] or None)
                    if kind in ('go','auditionGo','cue/start'):
                        queries.sample(args)
                    if kind=='cue/start':
                        queries.start(args,log)
                    continue
                if not path.startswith('/reply/'):
                    log.add('OSC',path,details=args)
                    continue
                reply = json.loads(args[0])
                if reply.get('workspace_id',log.ws)!=log.ws:
                    raise ValueError('Workspace divergente')
                addr = reply.get('address',path[6:])
                data = reply.get('data')
                if addr.endswith('/connect'):
                    if data=='badpass' or reply.get('status') in ('denied','badpass'):
                        raise PermissionError('Check OSC View permission')
                    if reply.get('status')!='ok' or not str(data).startswith('ok'):
                        raise ConnectionError('Workspace unavailable')
                    if QLAB_MAJOR == 5:
                        send('/listen')
                    ready = True
                    confirmed = False
                    last = tick = now()
                    log.add('logger','listen_requested' if QLAB_MAJOR == 5 else 'snapshot_monitor')
                elif reply.get('status')!='ok':
                    if addr.endswith('/fileTarget'):
                        queries.inflight.pop(addr.split('/')[-2],None)
                    log.add('logger','query_failed',details=addr)
                    if QLAB_MAJOR == 4 and addr.endswith('/runningOrPausedCues'):
                        raise ConnectionError('QLab 4 snapshot unavailable')
                    if addr.endswith('/listen'):
                        raise PermissionError('Subscription rejected')
                elif addr.endswith('/armed'):
                    uid=addr.split('/')[-2]
                    sent=queries.arm_sent.pop(uid,None)
                    if sent is not None and now()-sent<=.5 and data in (0,1):
                        log.add('logger','armed_sample',('','',uid),bool(data))
                elif addr.endswith('/thump') and data=='thump':
                    if not confirmed:
                        confirmed = True
                        log.outage = False
                        log.add('logger','connected')
                    last = now()
                    if last-tick>=10:
                        log.add('logger','heartbeat')
                        tick = last
                elif addr.endswith('/fileTarget'):
                    uid = addr.split('/')[-2]
                    queries.received(uid,data)
                    log.add('QLab','media_target',('','',uid),data)
                elif addr.endswith('/runningOrPausedCues') and isinstance(data,list):
                    active = [{k:c[k] for k in ('uniqueID','number','name','type','isPaused','isRunning') if k in c} for c in data]
                    active.sort(key=lambda c:str(c.get('uniqueID','')))
                    if previous!=active:
                        if QLAB_MAJOR == 4:
                            record_v4_changes(previous, active, log, queries)
                        log.add('QLab','active_snapshot',details=active)
                        previous = active

def main():
    os.umask(0o077)
    p = argparse.ArgumentParser()
    p.add_argument('--workspace')
    p.add_argument('--lock-fd', type=int, help=argparse.SUPPRESS)
    p.add_argument('--passcode',action='store_true')
    p.add_argument('--midi',type=int,metavar='INDEX')
    p.add_argument('--mirror',type=int,metavar='UDP_PORT')
    p.add_argument('--folder',type=Path)
    p.add_argument('--export',type=Path)
    p.add_argument('--workspace-file',type=Path,help='Project salvo para --export')
    p.add_argument('--seconds',type=float,default=0)
    args = p.parse_args()
    if args.workspace_file and not args.export:
        p.error('--workspace-file requer --export')
    if args.export:
        print(export(args.export,workspace_file=args.workspace_file))
        return
    ws = args.workspace
    title = ''
    if not ws:
        spaces = discover()
        if not spaces:
            sys.exit('Abra o workspace ou use --workspace UUID com --passcode.')
        for i,w in enumerate(spaces,1):
            print(i,w['displayName'],w['uniqueID'])
        pick = input('Número do workspace: ')
        if not pick.isdigit() or not 1<=int(pick)<=len(spaces):
            sys.exit('Seleção inválida.')
        chosen = spaces[int(pick)-1]
        ws,title = chosen['uniqueID'],chosen['displayName']
    if not re.fullmatch('[a-zA-Z0-9-]+',ws):
        sys.exit('ID inválido')
    password = getpass.getpass('OSC View: ') if args.passcode else ''
    mirror = None
    if args.mirror:
        mirror = socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
        mirror.bind(('127.0.0.1',args.mirror))
    from control import Session
    session = Session(ws)
    if args.lock_fd is not None:
        session.lock.close()
        session.lock = os.fdopen(args.lock_fd, 'a')
    if not session.acquire():
        sys.exit('Gravação já iniciada neste workspace')
    log = Log(session.folder / 'Recordings',ws)
    log.db.execute('CREATE TABLE destination(workspace TEXT,project TEXT,custom TEXT)')
    log.db.execute('INSERT INTO destination VALUES(?,?,?)',(ws,'',str(args.folder.resolve()) if args.folder else ''))
    observer = recovery.watch(log.path)
    log.add('logger','session_start',details=dict(title=title,host=socket.gethostname(),mirror=args.mirror))
    log.async_writer(observer,session.lock)
    log.outage = False
    session.attach(log)
    log.session = session
    # Keep OSC intake responsive while macOS resolves the document path.
    executor = concurrent.futures.ThreadPoolExecutor(max_workers=1)
    lookup = None if args.folder else executor.submit(project_path,ws)
    log.project_lookup = lookup
    deadline = now()+args.seconds if args.seconds else None
    midi = None
    clean_exit = False
    print('Digite uma nota e pressione Enter. Ctrl+C para finalizar e exportar.')
    try:
        if args.midi is not None:
            midi = subprocess.Popen(['/usr/bin/swift',str(resource('Native', 'midi.swift')),str(args.midi)],stdout=subprocess.PIPE)
        inputs = Inputs(mirror,midi.stdout if midi else None)
        while True:
            try:
                remaining = deadline-now() if deadline else 0
                if deadline and remaining<=0:
                    break
                monitor(log,password,inputs,remaining)
                break
            except PermissionError:
                log.add('logger','permission_denied')
                raise
            except (EOFError, OSError, ValueError, struct.error, IndexError) as e:
                if not log.outage:
                    log.add('logger','gap',details=str(e))
                    log.outage = True
                if deadline:
                    raise
                retry = now()+3
                while now()<retry:
                    inputs.poll(log)
        clean_exit = True
    except KeyboardInterrupt:
        clean_exit = True
    finally:
        session.close_markers(log)
        if midi:
            midi.terminate()
            midi.wait()
        executor.shutdown(wait=True)
        if lookup and lookup.result():
            log.db.execute('UPDATE destination SET project=?',(str(lookup.result()),))
        if clean_exit:
            queries = getattr(log,'queries',None)
            if queries and (queries.skipped or queries.waiting or queries.inflight):
                log.add('logger','media_pending',details=dict(
                    skipped=queries.skipped,queued=len(queries.waiting),sent=len(queries.inflight)))
            log.add('logger','session_end')
        log.drain()
        log.db.close()
        if mirror:
            mirror.close()
        try:
            recovery.background_priority()
            print(recovery.finish(log.path))
        finally:
            if observer is not None:
                observer.stdin.close()

if __name__=='__main__':
    main()
