"""Deterministic scheduling and real writer tests. No live QLab required."""
from pathlib import Path
import json
import tempfile
import unittest
from unittest.mock import MagicMock, patch
from logger import Log, Queries
from recovery import background_priority


class Scheduling(unittest.TestCase):
    def test_idle_minute(self):
        q, sent = Queries(), []
        for k in range(240):
            q.poll(k/4,sent.append,None,True)
        self.assertEqual(sent.count('/thump'),12)
        self.assertEqual(sent.count('/runningOrPausedCues'),6)
        q.poll(120,sent.append,None,False)
        self.assertEqual(sent[18:],['/thump'])

    def test_fifty_cues(self):
        q,log = Queries(), MagicMock()
        for i in range(50):
            for _ in range(2):
                q.start([str(i),'Test',str(i),'Audio'],log)
        media = []
        for k in range(100):
            def send(path):
                if path.endswith('fileTarget'):
                    media.append((k,path))
            q.poll(k/4,send,log,True)
            for uid in list(q.inflight):
                q.received(uid,'test.wav')
        self.assertEqual([t for t,_ in media],list(range(0,100,2)))
        self.assertEqual(len(set(p for _,p in media)),50)
        self.assertFalse(q.waiting)

    def test_reuse_and_expiry(self):
        q,log = Queries(),MagicMock()
        cue = ['1','Name','a','Audio']
        with patch('logger.now',return_value=0):
            q.start(cue,log)
            q.poll(0,lambda p:None,log,True)
            q.received('a','demo.wav')
            q.start(cue,log)
            log.add.assert_called_once_with('logger','media_cached',tuple(cue),'demo.wav')
            self.assertFalse(q.waiting)
        with patch('logger.now',return_value=31):
            q.start(cue,log)
            self.assertIn('a',q.waiting)

    def test_backlog_limit(self):
        q,log = Queries(),MagicMock()
        for i in range(200):
            q.start(['','Name',str(i),'Audio'],log)
        self.assertEqual(len(q.waiting),128)
        q.poll(0,lambda p:None,log,True)
        log.add.assert_called_once_with('logger','media_skipped',details=72)
        for t in [1,2,3,4]:
            q.poll(t,lambda p:None,log,True)
        self.assertEqual(len(q.inflight),2)

    def test_background_priority_optional(self):
        with patch('os.nice',side_effect=PermissionError):
            background_priority()


class WriterTest(unittest.TestCase):
    def test_burst(self):
        with tempfile.TemporaryDirectory() as tmp:
            log=Log(Path(tmp),'workspace')
            log.async_writer(None,None)
            for i in range(10000):
                log.add('QLab','cue/start',(str(i),'Cena','ID','Audio'))
            log.add('logger','session_end')
            log.drain()
            rows=log.db.execute('select number from events where source="QLab" order by seq').fetchall()
            self.assertEqual([int(x[0]) for x in rows],list(range(10000)))
            stats=json.loads(log.db.execute("select details from events where event='session_end'").fetchone()[0])
            self.assertEqual(stats['dropped'],0)
            self.assertGreater(max(stats['peak_queue_ms'],stats['startup_queue_ms']),0)
            log.db.close()

    def test_congestion_visible(self):
        with tempfile.TemporaryDirectory() as tmp:
            log=Log(Path(tmp),'workspace')
            log.async_writer(None,None)
            w=log.writer
            with patch.object(w,'sock') as blocked:
                blocked.send.side_effect=BlockingIOError()
                w.limit=1
                log.add('QLab','go')
                log.add('QLab','cue/start')
            log.add('logger','session_end')
            log.drain()
            rows=log.db.execute("select event from events order by seq").fetchall()
            self.assertEqual(rows,[('go',),('overflow',),('session_end',)])
            log.db.close()
