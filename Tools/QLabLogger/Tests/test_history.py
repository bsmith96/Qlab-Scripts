import unittest,tempfile
from pathlib import Path
from logger import Log
from timing import history_memos

class HistoryTests(unittest.TestCase):
    def test_lifecycle(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            def session(ws):
                log=Log(folder,ws)
                self.addCleanup(log.db.close)
                log.add('logger','session_start')
                return log
            old=session('W')
            old.add('logger','session_end')
            session('OTHER')
            broken=session('W')
            live=session('W')
            live.add('logger','connected')
            before=list(history_memos(folder,'W',live.path))
            self.assertEqual(len(before),3)
            self.assertIn('INTERRUPTED',before[1])
            self.assertIn(' · ON',before[2])
            live.add('operator','marker',details='Cena')
            live.add('logger','session_end')
            after=list(history_memos(folder,'W'))
            self.assertEqual([m.splitlines()[-1] for m in before],[m.splitlines()[-1] for m in after])
            self.assertIn('MARK Cena',after[2])
            self.assertNotIn(' · ON',after[2])
