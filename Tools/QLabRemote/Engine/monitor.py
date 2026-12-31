"""Read timing metadata away from the transport request thread."""
import threading,time
import subprocess,json,shutil,tempfile,array,math
from pathlib import Path
from urllib.parse import urlsplit,unquote
from collections import OrderedDict
import hashlib,sqlite3,base64
from contextlib import closing

decoder=Path(__file__).resolve().parent.parent/'QLab Remote.app/Contents/Helpers/Waveform'
decoding=threading.Lock()
pending={}
memory=OrderedDict()
wave_lock=threading.Lock()
wave_dir=Path.home()/'Library/Caches/QLab Remote'
max_columns=51200
disk_limit=1024

def disk_peaks(signature,peaks=None):
    key=hashlib.sha256(json.dumps(signature).encode()).digest()
    try:
        wave_dir.mkdir(mode=0o700,parents=True,exist_ok=True)
        with closing(sqlite3.connect(wave_dir/'waveforms-v1.sqlite',timeout=.1)) as db, db:
            db.execute('CREATE TABLE IF NOT EXISTS waves (id BLOB PRIMARY KEY, used INTEGER, peaks BLOB)')
            now=time.time_ns()
            if peaks is None:
                row=db.execute('SELECT peaks FROM waves WHERE id=?',(key,)).fetchone()
                if row is None:return None
                values=row[0]
                if not isinstance(values,bytes) or not 0<len(values)<=max_columns:return None
                db.execute('UPDATE waves SET used=? WHERE id=?',(now,key))
                return values
            db.execute('INSERT OR REPLACE INTO waves VALUES (?,?,?)',(key,now,peaks))
            db.execute('DELETE FROM waves WHERE id IN (SELECT id FROM waves ORDER BY used DESC LIMIT -1 OFFSET ?)',(disk_limit,))
    except (OSError,sqlite3.Error,OverflowError):
        # An unavailable cache must never prevent playback or rendering.
        return None

def decode(path,stamp,start,end):
    try:
        result=subprocess.run([str(decoder),path,str(start),str(end)],capture_output=True,timeout=120,check=True)
        return json.loads(result.stdout)
    except (OSError,ValueError,subprocess.SubprocessError):
        # Some containers and codecs cannot be opened by AVFoundation.
        ffmpeg=shutil.which('ffmpeg')
        if not ffmpeg:raise
        args=[ffmpeg,'-nostdin','-v','error','-protocol_whitelist','file','-ss',str(start),'-i',path]
        if end>start:args+=['-t',str(end-start)]
        args+=['-map','0:a:0','-ac','2','-ar','8000','-f','s16le','pipe:1']
        with tempfile.TemporaryFile() as pcm:
            subprocess.run(args,stdout=pcm,stderr=subprocess.DEVNULL,timeout=120,check=True)
            frames=pcm.tell()//4
            if not frames:raise ValueError('No audio')
            pcm.seek(0)
            peaks=[]
            columns=min(frames,max_columns)
            for i in range(columns):
                count=(i+1)*frames//columns-i*frames//columns
                samples=array.array('h',pcm.read(count*4))
                peaks.append(max(map(abs,samples),default=0)/32768)
            return peaks

def optional_time(read,key):
    try:
        value=float(read(key))
        return value if math.isfinite(value) and value>0 else 0
    except (ValueError,TypeError,OSError,KeyError):return 0

def audio_loop(read,path,duration):
    """Return the period of whole-cue repeats, in playback seconds."""
    try:
        infinite=read(path+'/infiniteLoop') in (True,1)
        count=1 if infinite else int(read(path+'/playCount'))
        if not infinite and count<=1:return {}
        period=optional_time(read,path+'/currentDuration') if not duration else float(duration)
        if not infinite or not (0<period<1e9):
            span=float(read(path+'/endTime'))-float(read(path+'/startTime'))
            period=span/float(read(path+'/rate'))
        if 0<period<1e9:
            return dict(loopPeriod=period,loopCount=None if infinite else count)
    except (ValueError,OSError,TypeError,KeyError,ZeroDivisionError,OverflowError):
        pass
    return {}

def waveform(media):
    source=media['file']
    path=Path(unquote(urlsplit(source).path) if source.startswith('file:') else source)
    if not path.is_absolute() or not path.is_file():return dict(status='error')
    info=path.stat()
    stamp=(3,info.st_dev,info.st_ino,info.st_size,info.st_mtime_ns,info.st_ctime_ns)
    signature=str(path),stamp,float(media['start'] or 0),float(media['end'] or 0)
    clip=str(hash(signature))
    with wave_lock:
        if signature in memory:
            result,when=memory[signature]
            memory.move_to_end(signature)
            if result['status']=='ready' or time.monotonic()-when<30:return result
        if signature in pending or len(pending)>=4:return dict(status='pending')
        pending[signature]=True

    def render():
        result=None
        try:
            peaks=disk_peaks(signature)
            if peaks is None:
                # Cached clips remain available during a long video decode.
                if not decoding.acquire(False):return
                try:
                    peaks=decode(*signature)
                    # Store display heights, keeping the same visual gain curve.
                    scale=max(1,max(peaks))
                    peaks=bytes(round(255*(v/scale)**.62) for v in peaks)
                    disk_peaks(signature,peaks)
                finally:decoding.release()
            result=dict(status='ready',clip=clip,peaks=base64.b64encode(peaks).decode('ascii'))
        except (OSError,ValueError,subprocess.SubprocessError):
            result=dict(status='error')
        finally:
            with wave_lock:
                if result is not None:
                    memory[signature]=result,time.monotonic()
                    if len(memory)>64:memory.popitem(last=False)
                pending.pop(signature,None)
    threading.Thread(target=render,daemon=True).start()
    return dict(status='pending')

loaded={}
cache={}
worker=None

def selected(rows,head,ids):
    by_id={r['id']:r for r in rows}
    return next((by_id[i] for i in ids if i in by_id),by_id.get(head))

def media_for(cue,rows,read):
    if not cue or cue['type'] in ('Audio','Video'):return cue
    if cue['type'] in ('Memo','Group','Script','Wait','Text','Light','Network','MIDI'):return None
    try:
        target=read('/cue_id/'+cue['id']+'/cueTargetID')
        if not target or not isinstance(target,str) or not target.replace('-','').replace('_','').isalnum():return None
        found=next((r for r in rows if r['id']==target),None)
        if found:return found if found['type'] in ('Audio','Video') else None
        path='/cue_id/'+target+'/'
        kind=read(path+'type')
        if kind in ('Audio','Video'):
            return dict(id=target,type=kind,name=read(path+'displayName'),num=read(path+'number'))
    except (OSError,ValueError):return None

def enrich(rows,head,active,read,d):
    global worker
    scope=d.get('scope','')
    def load():
        for row in rows:
            if scope and read.__globals__.get('epoch')!=scope:return
            cid=row['id']
            if time.monotonic()-cache.get((scope,cid),(0,))[0]<30:continue
            try:
                values={k:read('/cue_id/'+cid+'/'+k) for k in ('preWait','duration','postWait','continueMode')}
                try:values['broken']=read('/cue_id/'+cid+'/isBroken') is True
                except (ValueError,OSError):pass
                cache[scope,cid]=(time.monotonic(),values)
            except Exception:continue
            time.sleep(.015)
    if not worker or not worker.is_alive():
        worker=threading.Thread(target=load,daemon=True)
        worker.start()
    for row in rows:row.update(cache.get((scope,row['id']),(0,{}))[1])
    result={}
    for row in active:loaded.pop((scope,row['id']),None)
    focus=selected(rows,head,d.get('selected',[]))
    preview=next((r for r in rows if r['id']==d.get('preview')),None)
    if preview:focus=preview
    if focus and d.get('showNotes'):
        try:result['note']=read('/cue_id/'+focus['id']+'/notes')
        except Exception:result['note']='Notes unavailable'
    if d.get('wave'):
        cue=media_for(focus,rows,read)
        if d.get('wavePin') and (not cue or cue['id']!=d['wavePin']):return result
        if cue and cue['type'] in ('Audio','Video'):
            path='/cue_id/'+cue['id']+'/'
            try:
                media=dict(file=read(path+'fileTarget'),start=optional_time(read,path+'startTime'),end=optional_time(read,path+'endTime'))
                result['wave']=dict(id=cue['id'],preview=bool(preview),name=str(cue.get('num') or '')+'  '+str(cue.get('name') or ''),elapsed=optional_time(read,path+'actionElapsed') or loaded.get((scope,cue['id']),0),
                    length=optional_time(read,path+'currentDuration') or cue.get('duration') or optional_time(read,path+'duration') or max(0,media['end']-media['start']),**waveform(media))
                if result['wave'].get('clip') and result['wave']['clip']==d.get('knownClip'):
                    result['wave'].pop('peaks',None)
            except Exception:result['wave']=dict(status='error')
    return result
