"""Local Show Logger control. No PID signalling or network control port."""
import argparse
import fcntl
import os
import re
import socket
import sqlite3
import subprocess
import sys
import time
from pathlib import Path

STATE = Path.home() / 'Library/Application Support/QLab Show Logger/Sessions'

class Session:
    def __init__(self, ws):
        if not re.fullmatch('[A-Za-z0-9-]{1,100}', ws):
            raise ValueError('Invalid workspace identifier')
        self.folder = STATE / ws
        self.folder.mkdir(parents=True, exist_ok=True, mode=0o700)
        self.latest = self.folder / 'latest'
        self.lock = (self.folder / 'lock').open('a')

    def acquire(self):
        try:
            fcntl.flock(self.lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return False
        return True

    def attach(self, log):
        log.db.execute('CREATE TABLE commands(id INTEGER PRIMARY KEY, action TEXT, label TEXT)')
        # Bind before publishing readiness and starting the lookup thread.
        # Relative names fit Darwin's sun_path even for long home directories.
        self.inbox = self.folder / 'Markers'
        self.inbox.mkdir(mode=0o700, exist_ok=True)
        self.endpoint = self.inbox / 'in'
        self.endpoint.unlink(missing_ok=True)
        self.markers = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
        self.markers.setblocking(False)
        previous = os.open('.', os.O_RDONLY)
        try:
            os.chdir(self.inbox)
            self.markers.bind('in')
        finally:
            os.fchdir(previous)
            os.close(previous)
        temp = self.folder / 'starting'
        temp.write_text(str(log.path.resolve()))
        temp.replace(self.latest)
        self.next_check = 0

    def receive_markers(self, log, limit=64):
        for _ in range(limit):
            try:
                label = self.markers.recv(65536)
            except BlockingIOError:
                break
            log.add('operator','marker',details=label.decode('utf-8', 'replace'))

    def close_markers(self, log):
        try:
            self.endpoint.unlink(missing_ok=True)
            self.inbox.rmdir()
        except OSError:
            pass  # A stale endpoint is also removed at next startup.
        try:
            self.receive_markers(log, 1024)
        finally:
            self.markers.close()

    def poll(self, log):
        if time.monotonic()<self.next_check:
            return
        self.next_check = time.monotonic()+0.1
        for key,action,label in log.db.execute('SELECT * FROM commands ORDER BY id').fetchall():
            if action=='stop':
                raise KeyboardInterrupt
            log.add('operator','marker',details=label)
            log.db.execute('DELETE FROM commands WHERE id=?',(key,))

def command(ws, action, label=''):
    session = Session(ws)
    try:
        return dispatch(session, ws, action, label)
    finally:
        session.lock.close()

def dispatch(session, ws, action, label):
    idle = session.acquire()
    if action=='start':
        if not idle:
            return 'Gravação já iniciada'
        previous = session.latest.read_text() if session.latest.exists() else ''
        with (session.folder/'diagnostics.log').open('ab') as err:
            proc = subprocess.Popen([sys.executable,'-B',str(Path(__file__).with_name('logger.py')),
                '--workspace',ws,'--lock-fd',str(session.lock.fileno())],pass_fds=(session.lock.fileno(),),
                start_new_session=True,stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=err)
        for _ in range(60):
            if proc.poll() is not None:
                raise RuntimeError('Não iniciou. Consulte '+str(session.folder/'diagnostics.log'))
            if session.latest.exists() and session.latest.read_text()!=previous:
                return 'Gravador iniciado'
            time.sleep(0.05)
        raise RuntimeError('Abertura pendente. Confira Status.')
    if action=='history':
        from timing import history_memos
        active=Path(session.latest.read_text()) if not idle and session.latest.exists() else None
        return '\n\n'.join(history_memos(session.folder/'Recordings',ws,active))
    if action in ('memo','archived'):
        from timing import memo_text
        pending=session.folder/'Pending'
        pending.mkdir(exist_ok=True,mode=0o700)
        if action=='archived':
            if not re.fullmatch(r'[A-Za-z0-9-]+',label):
                raise ValueError('Identificador inválido')
            (pending/label).unlink(missing_ok=True)
            return ''
        if not session.latest.exists():
            return ''
        path=Path(session.latest.read_text())
        if label=='stop' or (label=='report' and idle):
            (pending/path.stem).touch()
        if label=='report' and not idle:
            return ''
        for key in sorted(pending.iterdir()):
            record=path.parent/(key.name+'.sqlite')
            if not record.is_file():
                continue
            for _ in range(51):
                result=memo_text(record)
                if result:
                    return result
                if idle or record!=path or label!='stop':
                    break
                time.sleep(.1)
        return ''
    if action=='status':
        from timing import status_line
        from contextlib import closing
        if not session.latest.exists():
            return 'MISSING · Sem sessão'
        try:
            path=Path(session.latest.read_text())
            with closing(sqlite3.connect(path.as_uri()+'?mode=ro',uri=True,timeout=.5)) as db:
                return status_line(db,idle)
        except (OSError,sqlite3.Error,ValueError):
            return 'MISSING · Banco indisponível'
    if idle and action!='report':
        if action=='marker':
            return ''
        return 'Gravador desligado'
    if not session.latest.exists():
        return 'Nenhuma sessão disponível'
    path = Path(session.latest.read_text())
    if action=='report':
        from logger import export
        return str(export(path,preview=not idle))
    db = sqlite3.connect(path.as_uri()+'?mode=rw',uri=True,timeout=2)
    try:
        db.execute('BEGIN IMMEDIATE')
        if db.execute('SELECT 1 FROM commands WHERE action="stop"').fetchone():
            return 'Finalizando sessão'
        if action not in ('marker','stop'):
            raise ValueError(action)
        db.execute('INSERT INTO commands(action,label) VALUES(?,?)',(action,label))
        db.commit()
        if action=='stop' and label=='prompt':
            import json
            settings=STATE.parent/'exports.json'
            try:
                enabled=json.loads(settings.read_text()).get('ASK_FOR_NOTES',True) is True
            except FileNotFoundError:
                enabled=True
            except (OSError,ValueError,AttributeError):
                enabled=False
            if enabled:
                return 'qlabshowlogger://note/'+ws+'/'+path.stem
        return 'Encerramento solicitado' if action=='stop' else 'Marcador enviado'
    finally:
        db.close()

if __name__=='__main__':
    os.umask(0o077)
    parser=argparse.ArgumentParser()
    parser.add_argument('workspace')
    parser.add_argument('action', choices=['start','stop','marker','status','report','memo','archived','history'])
    parser.add_argument('label', nargs='?',default='')
    args=parser.parse_args()
    print(command(args.workspace,args.action,args.label))
