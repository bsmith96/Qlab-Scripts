"""Bounded local stream. A receiver crash closes the stream after queued bytes."""
import json
import os
import socket
import sqlite3
import subprocess
import sys
import time
from pathlib import Path

INSERT = 'INSERT INTO events VALUES(NULL,?,?,?,?,?,?,?,?,?,?)'
MAX_BATCH = 64
MAX_FRAME = 8 * 1024 * 1024


class Writer:
    def __init__(self, path, observer, lock):
        self.sock, peer = socket.socketpair()
        self.dropped = 0
        self.peak_bytes = 0
        self.pending = bytearray()
        self.limit = 2 * 1024 * 1024
        self.sock.setblocking(False)
        try:
            self.sock.setsockopt(socket.SOL_SOCKET, socket.SO_SNDBUF, 262144)
        except OSError:
            pass  # The default local socket buffer also works.
        watch_fd = observer.stdin.fileno() if observer else -1
        # Retain the session lock and observer channel through the final commit.
        keep = [peer.fileno()]
        if lock is not None:
            keep.append(lock.fileno())
        if watch_fd >= 0:
            keep.append(watch_fd)
        with peer:
            self.proc = subprocess.Popen(
                [sys.executable, '-B', str(Path(__file__).resolve()), str(path),
                 str(peer.fileno()), str(watch_fd)], pass_fds=keep,
                stdin=subprocess.DEVNULL, start_new_session=True)

    def flush(self):
        if self.proc.poll() is not None:
            raise RuntimeError('SQLite writer stopped unexpectedly')
        if self.pending:
            try:
                sent = self.sock.send(self.pending)
                del self.pending[:sent]
            except BlockingIOError:
                pass
            except OSError as exc:
                raise RuntimeError("SQLite writer disconnected") from exc

    def send(self, row, critical=False):
        payload = (json.dumps([time.clock_gettime_ns(time.CLOCK_MONOTONIC), self.dropped, row],
                              ensure_ascii=False)+'\n').encode()
        if len(payload)>MAX_FRAME:
            self.dropped += 1
            return
        if self.pending:
            self.flush()
        if self.pending and len(self.pending)+len(payload)>self.limit:
            if not critical:
                self.dropped += 1
                return
            self.barrier()
        if not self.pending:
            try:
                sent = self.sock.send(payload)
            except BlockingIOError:
                sent = 0
            self.pending.extend(payload[sent:])
        else:
            self.pending.extend(payload)
        self.peak_bytes = max(self.peak_bytes,len(self.pending))
        self.dropped = 0

    def barrier(self):
        self.sock.settimeout(10)
        try:
            self.sock.sendall(self.pending)
            self.pending.clear()
        finally:
            self.sock.setblocking(False)

    def finish(self):
        try:
            self.barrier()
        finally:
            self.sock.close()
        if self.proc.wait(timeout=15):
            raise RuntimeError('SQLite writer failed. Check diagnostics.log')


def commit(db, packets, watch_fd, stats, ready_at):
    rows = []
    notify = False
    for sent, dropped, row in packets:
        latency = max(0,(time.clock_gettime_ns(time.CLOCK_MONOTONIC)-sent)/1e6)
        key = 'startup_queue_ms' if sent < ready_at else 'peak_queue_ms'
        stats[key] = max(stats[key],round(latency,3))
        if dropped:
            stats['dropped'] += dropped
            rows.append((*row[:3],'logger','overflow','','','','',json.dumps({'lost':dropped})))
        if row[3]=='logger':
            if row[4] in ('heartbeat','session_end'):
                row[-1] = json.dumps({**json.loads(row[-1] or '{}'), **stats})
            if row[4]=='gap' and watch_fd>=0:
                notify = True
        rows.append(row)
    start = time.clock_gettime_ns(time.CLOCK_MONOTONIC)
    with db:
        db.executemany(INSERT,rows)
    stats['peak_commit_ms'] = max(stats['peak_commit_ms'],round((time.clock_gettime_ns(time.CLOCK_MONOTONIC)-start)/1e6,3))
    if notify:
        try:
            os.set_blocking(watch_fd,False)
            os.write(watch_fd,b'gap\n')
        except OSError:
            pass


def run(path,fd,watch_fd):
    db = sqlite3.connect(path.as_uri()+'?mode=rw',uri=True)
    db.execute('PRAGMA synchronous=FULL')
    ready_at = time.clock_gettime_ns(time.CLOCK_MONOTONIC)
    stats = dict(startup_queue_ms=0,peak_queue_ms=0,peak_commit_ms=0,dropped=0)
    pending = b''
    try:
        with socket.socket(fileno=fd) as sock:
            while True:
                block = sock.recv(65536)
                if not block:
                    if pending:
                        print('Incomplete final event after disconnect',file=sys.stderr)
                    return
                frames = (pending+block).split(b'\n')
                pending = frames.pop()
                if len(pending)>MAX_FRAME:
                    raise ValueError('Oversized event')
                for i in range(0,len(frames),MAX_BATCH):
                    commit(db,map(json.loads,frames[i:i+MAX_BATCH]),watch_fd,stats,ready_at)
    finally:
        db.close()


if __name__=='__main__':
    run(Path(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]))
