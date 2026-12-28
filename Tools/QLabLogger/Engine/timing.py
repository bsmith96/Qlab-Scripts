"""Timing of the show, individual marks and critical incidents."""
import datetime as dt
import json

def duration(ms):
    ms=max(0,int(ms))
    return f'{ms//3600000:02}:{ms//60000%60:02}:{ms//1000%60:02}.{ms%1000:03}'

def text(raw):
    try:
        value=json.loads(raw)
        return value if isinstance(value,str) else raw
    except (TypeError,ValueError):
        return raw or ''

def safe(value):
    return "'"+value if isinstance(value,str) and value.lstrip().startswith(('=','+','-','@')) else value

def boundaries(db):
    start=end=None
    for ms,label in db.execute("SELECT elapsed_ms,details FROM events WHERE source='operator' AND event='marker' ORDER BY seq"):
        name=text(label).strip().upper()
        if name=='SHOW START' and start is None:
            start=ms
        if name=='SHOW END' and start is not None:
            end=ms
            break
    return start,end

def annotations(db,marker_ids=()):
    candidates=[]
    pending={}
    extra={}
    for seq,ms,event,num,name,uid,kind,raw in db.execute("SELECT seq,elapsed_ms,event,number,name,cue_id,type,details FROM events WHERE event IN ('cue/start','marker','go','auditionGo','armed_sample','gap','overflow') ORDER BY seq"):
        if event in ('gap','overflow'):
            candidates.clear()
            pending.clear()
        if event=='cue/start' and kind=='Script' and uid in marker_ids:
            candidates=[row for row in candidates if ms-row[0]<=1500]
            candidates.append((ms,seq,num,name,uid))
        if event=='marker':
            recent=[row for row in candidates if ms-row[0]<=1500]
            if len(recent)==1 and not uid:
                _,origin,no,title,ident=recent[0]
                extra[seq]=dict(number=no,name=title,cue_id=ident,type='Script',inferred_from=origin)
            candidates.clear()
        if uid and event in ('cue/start','go','auditionGo'):
            pending.setdefault(uid,[]).append((seq,ms))
        if event=='armed_sample':
            for key,t in pending.pop(uid,[]):
                if 0<=ms-t<=1000 and raw in ('true','false'):
                    extra.setdefault(key,{})['armed']='Y' if raw=='true' else 'N'
    return extra

def timing_csv(db,writer,incomplete):
    writer.writerow(['Local time','Event','Cue / MARK','Show time','Δ previous','Δ MARK','Scene duration'])
    start,end=boundaries(db)
    previous=last_mark=None
    pairs={}
    gap=False
    def emit(utc,ms,kind,label,mark=False):
        nonlocal previous,last_mark
        local=dt.datetime.fromisoformat(utc).astimezone().strftime('%H:%M:%S.%f')[:-3]
        split=duration(ms-previous) if previous is not None else ''
        delta=duration(ms-last_mark) if mark and last_mark is not None else ''
        lap=''
        if mark:
            last_mark=ms
            if label.endswith(' START'):
                pairs[label[:-6]]=ms
            elif label.endswith(' END') and label[:-4] in pairs:
                lap=duration(ms-pairs.pop(label[:-4]))
        elapsed=duration(min(ms,end if end is not None else ms)-(start or 0)) if ms>=(start or 0) else ''
        writer.writerow([local,kind,safe(label),elapsed,split,delta,lap])
        previous=ms
    last=None
    for utc,ms,source,event,number,name,details in db.execute('SELECT utc,elapsed_ms,source,event,number,name,details FROM events ORDER BY seq'):
        last=utc,ms
        label=text(details) or ' '.join(filter(None,[number,name]))
        if source=='operator' and event in ('marker','note'):
            emit(utc,ms,'MARK' if event=='marker' else 'NOTE',label,event=='marker')
        elif source=='QLab' and event.lower() in ('panic','panicall','hardstopall','stopall'):
            emit(utc,ms,event.upper(),label)
        elif source=='logger' and event in ('gap','overflow','permission_denied','session_start','session_end'):
            if event=='gap':
                gap=True
            emit(utc,ms,{'gap':'GAP','overflow':'LOSS','permission_denied':'ACCESS DENIED','session_start':'LOG START','session_end':'LOG END'}[event],label if event not in ('session_start','session_end') else '')
        elif source=='logger' and event=='connected' and gap:
            emit(utc,ms,'RECONNECTED','')
            gap=False
        elif source=='MIDI' and event in ('offline','error'):
            emit(utc,ms,'MIDI OFFLINE',label)
    if last and incomplete:
        emit(*last,'NO STOP','Last available record')

def status_line(db,idle,clock=None):
    last=db.execute("SELECT utc,elapsed_ms,event FROM events WHERE source='logger' AND event IN ('heartbeat','connected','session_start','gap','permission_denied','session_end') ORDER BY seq DESC LIMIT 1").fetchone()
    if not last:
        return 'MISSING · No connection'
    utc,ms,kind=last
    age=((clock or dt.datetime.now(dt.timezone.utc))-dt.datetime.fromisoformat(utc)).total_seconds()
    start,end=boundaries(db)
    if idle or kind=='session_end':
        state='OFF' if kind=='session_end' else 'MISSING · Interrupted'
        ms=db.execute('SELECT max(elapsed_ms) FROM events').fetchone()[0]
    elif kind not in ('heartbeat','connected') or age>21 or age<0:
        return 'MISSING · No confirmed connection'
    else:
        state='ON'
        ms+=round(age*1000)
    return f"{state} · {'Show' if start is not None else 'Session'} {duration((end if end is not None else ms)-(start or 0))}"+(' · ended' if end is not None else '')

def show_times(db, fallback_ms=None):
    first=db.execute("SELECT utc,elapsed_ms FROM events WHERE source='logger' AND event='session_start' ORDER BY seq LIMIT 1").fetchone()
    last=db.execute("SELECT elapsed_ms FROM events WHERE source='logger' AND event='session_end' ORDER BY seq DESC LIMIT 1").fetchone()
    if not last and fallback_ms is not None:
        last=(fallback_ms,)
    if not first or not last:
        return None
    start,end=boundaries(db)
    stamp=first[0]
    marks=[]
    for utc,ms,raw in db.execute("SELECT utc,elapsed_ms,details FROM events WHERE source='operator' AND event='marker' ORDER BY seq"):
        label=' '.join(text(raw).split())
        if start is not None and ms<start:
            continue
        if label.upper()=='SHOW START' and start is not None:
            stamp=utc
        elif label.upper()=='SHOW END' and end is not None:
            break
        else:
            marks.append((ms,label))
    date=dt.datetime.fromisoformat(stamp).astimezone().strftime('%y/%m/%d')
    origin=start if start is not None else 0
    total=(end if end is not None else last[0])-origin
    mode='Session' if start is None else ('Show' if end is not None else 'Show until STOP')
    rows=[]
    opened={}
    previous=origin
    counts={}
    for ms,label in marks:
        delta=ms-previous
        previous=ms
        if label.upper().endswith(' START'):
            opened[label[:-6].casefold()]=ms
            continue
        if label.upper().endswith(' END'):
            label=label[:-4]
            begin=opened.pop(label.casefold(),None)
            length=ms-begin if begin is not None else None
            kind='Cena'
        else:
            length=delta
            kind='MARK'
        key=(kind,label.casefold())
        counts[key]=counts.get(key,0)+1
        rows.append((key+(counts[key],),label,length,delta))
    return date,total,mode,rows,list(opened)

def memo_text(path):
    import sqlite3
    from contextlib import closing
    def read(p):
        with closing(sqlite3.connect(p.as_uri()+'?mode=ro',uri=True,timeout=.25)) as db:
            return show_times(db)
    current=read(path)
    if not current:
        return ''
    date,total,mode,rows,unfinished=current
    baseline={}
    reference='no reference'
    for old in sorted(path.parent.glob('*.sqlite'),reverse=True):
        if old.name>=path.name:
            continue
        try:
            prior=read(old)
        except (sqlite3.Error,ValueError):
            continue
        if prior and prior[3] and prior[2]==mode:
            reference=prior[0]
            baseline={key:value for key,_,value,_ in prior[3]}
            break
    return render_memo(path,current,baseline,reference)

def render_memo(path,current,baseline,reference,suffix=''):
    date,total,mode,rows,unfinished=current
    lines=[f'{date} - {duration(((total+999)//1000)*1000)[:-4]}{suffix}',f'{mode} · Δ vs. previous run ({reference})']
    for key,label,value,delta in rows:
        old=baseline.get(key)
        diff='—'
        if old is not None and value is not None:
            diff=('+' if value>old else '−' if value<old else '')+duration(abs(value-old))
        lap=duration(value) if value is not None else 'missing START'
        lines.append(f'{key[0]} {label} · {lap} · Δ {diff} · since previous MARK {duration(delta)}')
    lines.extend(f'{name} · missing END' for name in unfinished)
    if not rows and not unfinished:
        lines.append('No scene markers')
    lines.append('[Show Logger '+path.stem+']')
    return '\n'.join(lines)

def history_memos(folder,ws,active=None):
    import sqlite3
    from contextlib import closing
    previous={}
    for path in sorted(folder.glob('*.sqlite')):
        try:
            with closing(sqlite3.connect(path.as_uri()+'?mode=ro',uri=True,timeout=.25)) as db:
                db.execute('BEGIN')
                last=db.execute('SELECT workspace,event,elapsed_ms FROM events ORDER BY seq DESC LIMIT 1').fetchone()
                if not last or last[0]!=ws:
                    continue
                suffix=''
                elapsed=last[2]
                if last[1]!='session_end':
                    suffix=' · INTERRUPTED'
                    if path==active:
                        health=db.execute("SELECT utc,event,elapsed_ms FROM events WHERE source='logger' AND event IN ('heartbeat','connected','gap','permission_denied','session_start') ORDER BY seq DESC LIMIT 1").fetchone()
                        if not health:
                            continue
                        age=(dt.datetime.now(dt.timezone.utc)-dt.datetime.fromisoformat(health[0])).total_seconds()
                        if health[1] in ('heartbeat','connected') and 0<=age<=21:
                            suffix=' · ON'
                            elapsed=max(elapsed,health[2]+round(age*1000))
                        else:
                            suffix=' · MISSING'
                current=show_times(db,elapsed)
                if not current:
                    continue
                mode=current[2]
                compare='Show' if suffix and mode=='Show until STOP' else mode
                reference,baseline=previous.get(compare,('no reference',{}))
                if suffix and mode=='Show until STOP':
                    current=(*current[:2],'Show',*current[3:])
                yield render_memo(path,current,baseline,reference,suffix)
                if not suffix and current[3]:
                    previous[mode]=(current[0],{key:value for key,_,value,_ in current[3]})
        except (sqlite3.Error,ValueError,OSError) as exc:
            import sys
            print(path.name,exc,file=sys.stderr)
