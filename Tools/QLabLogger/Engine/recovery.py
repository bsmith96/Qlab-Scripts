"""One sleeping observer per recorder. No polling or QLab transport commands."""
import fcntl
import os
from pathlib import Path
import subprocess
import sys
import traceback


def background_priority():
    try:
        os.nice(5)
    except OSError:
        pass  # Priority hints must never block crash recovery.


def watch(path):
    # Create this before recording, including when the observer cannot start.
    path.with_suffix('.pending').touch()
    try:
        with (path.parent.parent / 'diagnostics.log').open('ab') as errors:
            return subprocess.Popen([sys.executable, '-B', str(Path(__file__).resolve()), str(path)],
                                    stdin=subprocess.PIPE, stdout=errors, stderr=errors,
                                    start_new_session=True, close_fds=True)
    except OSError:
        traceback.print_exc()
        return None


def finish(path):
    from logger import export
    result = export(path)
    path.with_suffix('.pending').unlink(missing_ok=True)
    return result


def recover(pending):
    # Two observers can overlap during a rapid restart.
    try:
        with pending.open('rb') as handle:
            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
            if not pending.exists():
                return
            path = pending.with_suffix('.sqlite')
            if not path.is_file():
                return
            print('Recuperado', finish(path), flush=True)
    except BlockingIOError:
        return
    except Exception:
        traceback.print_exc()


def observe(path):
    from logger import export
    try:
        for pending in path.parent.glob('*.pending'):
            if pending != path.with_suffix('.pending'):
                recover(pending)
        for line in sys.stdin.buffer:
            if line == b'gap\n':
                try:
                    print('Prévia', export(path, preview=True), flush=True)
                except Exception:
                    traceback.print_exc()
    finally:
        # EOF also occurs on SIGKILL. A normal Stop has removed the marker.
        pending = path.with_suffix('.pending')
        if pending.exists():
            recover(pending)


if __name__ == '__main__':
    os.umask(0o077)
    background_priority()
    observe(Path(sys.argv[1]))
