"""Local QLab channel peaks. No PCM crosses the app boundary."""
import json
import socket
import time


class Peaks:
    def __init__(self):
        self.sock = self.path = self.last = None

    def listen(self, root):
        path = root / 'peaks.sock'
        try:
            path.unlink(missing_ok=True)
            sock = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
            sock.bind(str(path))
            path.chmod(0o600)
            sock.setblocking(False)
            self.sock, self.path = sock, path
        except OSError as exc:
            print('Core Audio metering unavailable', exc)

    def close(self):
        if self.sock:
            self.sock.close()
            self.path.unlink(missing_ok=True)

    def read(self, name, routing):
        now = time.time()
        batch = None
        if self.sock:
            for _ in range(64):
                try:
                    frame = json.loads(self.sock.recv(16384))
                    if isinstance(frame, dict) and self.valid(frame, now):
                        # Keep transients between HTTP refreshes.
                        if (batch and batch['patch'] == frame['patch'] and
                                batch['first'] == frame['first'] and
                                len(batch['values']) == len(frame['values'])):
                            batch['values'] = list(map(max, batch['values'], frame['values']))
                        else:
                            batch = frame.copy()
                        self.last = frame
                except OSError:
                    break
                except (ValueError, OverflowError, RecursionError):
                    continue
        f = batch or self.last
        if not f or not self.valid(f, now) or not (name == f['patch'] or name.startswith(f['patch'] + ' - ')):
            return []
        values, first = f['values'], f['first']
        return [values[ch-first] if type(ch) is int and first <= ch < first+len(values)
                else None for ch in routing]

    @staticmethod
    def valid(f, now):
        return (type(f.get('time')) in (float, int) and now-.35 < f['time'] <= now+.05
                and isinstance(f.get('patch'), str) and bool(f['patch'])
                and type(f.get('first')) is int and f['first'] >= 1
                and isinstance(f.get('values'), list) and 0 < len(f['values']) <= 256
                and all(type(x) in (float, int) and 0 <= x <= 1e6 for x in f['values']))
