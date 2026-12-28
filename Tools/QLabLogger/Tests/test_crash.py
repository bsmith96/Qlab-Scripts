"""Run child processes with a temporary HOME and simulated OSC transport."""
import csv,json,fcntl
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest

CHILD = '''
import logger, recovery, sys, time
real_watch = recovery.watch
def watch(path):
    proc = real_watch(path)
    print('watcher',proc.pid,flush=True)
    return proc
recovery.watch = watch
def simulate(log, password, inputs, duration):
    for i in range(100):
        log.add('QLab','cue/start',(str(i),'Cena','id','Audio'))
    if mode=='gap' and not log.outage:
        raise EOFError('simulated loss')
    if mode=='blackout':
        for _ in range(200):
            if log.db.execute("SELECT count(*) FROM events WHERE event='cue/start'").fetchone()[0]==100:
                break
            time.sleep(.01)
        else:
            raise AssertionError("Missing commits")
        print('writer', log.writer.proc.pid,flush=True)
    print('ready',flush=True)
    if mode=='normal':
        return
    time.sleep(20)
logger.monitor=simulate
mode=sys.argv[1]
sys.argv=['logger.py','--workspace',mode,'--folder',str(logger.Path.home()/'export')]
logger.main()
'''

class CrashTests(unittest.TestCase):
    def setUp(self):
        temp=tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root=Path(temp.name)
        self.folder=self.root/'export'

    def start(self,mode):
        proc=subprocess.Popen([sys.executable,'-B','-c',CHILD,mode],
            env=dict(os.environ,HOME=str(self.root)),cwd=Path(__file__).resolve().parents[1]/"Engine",
            stdout=subprocess.PIPE,text=True)
        self.addCleanup(proc.stdout.close)
        self.addCleanup(self.stop,proc)
        self.path=Path(proc.stdout.readline().strip())
        self.assertTrue(self.path.exists())
        self.watcher=int(proc.stdout.readline().split()[1])
        for line in proc.stdout:
            if line.startswith('writer '):
                self.writer=int(line.split()[1])
            if line.strip()=='ready':
                return proc
        self.fail('recorder failed')

    def stop(self,proc):
        if proc.poll() is None:
            proc.kill()
        proc.wait(timeout=5)
        # The separate writer retains the lock while draining the local channel.
        if hasattr(self,'path'):
            lock=self.path.parent.parent/'lock'
            with lock.open('a') as f:
                for _ in range(150):
                    try:
                        fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
                        break
                    except BlockingIOError:
                        time.sleep(.02)

    def wait_for(self,path):
        for _ in range(150):
            if path.exists():
                return
            time.sleep(.04)
        self.fail(str(path))

    def verify(self,path,count):
        html=self.folder/(path.stem+'.recuperado.html')
        self.wait_for(html)
        self.wait_for(html.with_suffix('.csv'))
        self.assertIn('Session interrupted',html.read_text())
        with html.with_suffix('.csv').open(encoding='utf-8-sig') as f:
            rows=list(csv.DictReader(f))
        self.assertEqual(rows[-1]['Event'],'NO STOP')
        timeline=json.loads(html.read_text().split('id="data" type="application/json">')[1].split('</script>')[0])
        self.assertEqual(sum(x['event']=='cue/start' for x in timeline),count)
        self.assertNotIn('session_end',[x['event'] for x in timeline])
        self.assertTrue(path.exists())

    def test_killed(self):
        proc=self.start('crash')
        self.stop(proc)
        self.verify(self.path,100)

    def test_restart_after_both_lost(self):
        proc=self.start('power')
        old=self.path
        os.kill(self.watcher,9)
        self.stop(proc)
        self.assertTrue(old.with_suffix('.pending').exists())
        proc=self.start('power')
        self.verify(old,100)
        self.stop(proc)
        self.verify(self.path,100)

    def test_connection_loss(self):
        proc=self.start('gap')
        self.wait_for(self.folder/(self.path.stem+'.preview.html'))
        self.assertIsNone(proc.poll())
        self.stop(proc)
        self.verify(self.path,200)

    def test_all_processes_lost_after_commit(self):
        proc=self.start('blackout')
        old=self.path
        os.kill(self.watcher,9)
        os.kill(self.writer,9)
        self.stop(proc)
        proc=self.start('blackout')
        self.verify(old,100)
        self.stop(proc)
        self.verify(self.path,100)

    def test_stop(self):
        proc=self.start('normal')
        self.assertEqual(proc.wait(timeout=5),0)
        self.assertFalse(self.path.with_suffix('.pending').exists())
        self.assertNotIn('Session interrupted',(self.folder/self.path.with_suffix('.html').name).read_text())
