import unittest
import tempfile
from pathlib import Path
from unittest.mock import patch
from control import Session, command
from logger import Log

class WorkspaceTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.base = Path(tmp.name)
        state = patch('control.STATE',self.base/'state')
        state.start()
        self.addCleanup(state.stop)

    def recorder(self, ws):
        session = Session(ws)
        self.addCleanup(session.lock.close)
        self.assertTrue(session.acquire())
        log = Log(self.base,ws)
        self.addCleanup(log.db.close)
        session.attach(log)
        self.addCleanup(session.markers.close)
        return session,log

    def test_isolation(self):
        a,x = self.recorder('A')
        b,y = self.recorder('B')
        self.assertIn('já iniciada',command('A','start'))
        command('A','stop')
        command('B','marker',"Cena 1 '🇧🇷'")
        with self.assertRaises(KeyboardInterrupt):
            a.poll(x)
        b.poll(y)
        self.assertEqual(x.db.execute('SELECT count(*) FROM events').fetchone()[0],0)
        self.assertEqual(y.db.execute('SELECT event FROM events').fetchone()[0],'marker')
        self.assertTrue(Path(command('B','report')).is_file())
        self.assertFalse(y.path.with_suffix('.html').exists())

    def test_invalid_workspace(self):
        with self.assertRaises(ValueError):
            command('../','start')

    def test_direct_marker(self):
        import subprocess
        from logger import Inputs
        sender = self.base/'marker-send'
        subprocess.run(['/usr/bin/clang',str(Path(__file__).resolve().parents[1]/'Native/marker.c'),
                        '-o',str(sender)],check=True)
        self.assertEqual(command('A','marker'),'')
        session,log = self.recorder('A')
        log.session,log.project_lookup = session,None
        inputs = Inputs(None,None)
        inputs.terminal = None
        def send(label):
            subprocess.run([sender,session.inbox,label],check=True,timeout=2)
        send("Cena 'Grécia' 🎭")
        inputs.poll(log,timeout=.1)
        self.assertEqual(log.db.execute("SELECT event FROM events").fetchall(),[('marker',)])
        send('Final')
        session.close_markers(log)
        send('Idle')
        self.assertEqual(log.db.execute("SELECT count(*) FROM events").fetchone()[0],2)
        self.assertFalse(session.inbox.exists())
