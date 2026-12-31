import json, os, sqlite3, tempfile, unittest
from pathlib import Path
from unittest.mock import patch, MagicMock
from logger import Log, Inputs, monitor, mirror_event, export, EVENT
from wire import Stream, message

class Tests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.log = Log(Path(self.tmp.name),'W')
        self.addCleanup(self.log.db.close)

    def events(self):
        return [x[0] for x in self.log.db.execute('select event from events order by seq')]

    def test_stream(self):
        packet = message('/go','á🎬')+message('/next')
        for i in range(1,len(packet)):
            s=Stream()
            self.assertEqual(list(s.feed(packet[:i]))+list(s.feed(packet[i:])),[('/go',['á🎬']),('/next',[])])

    def test_session(self):
        def reply(path,data):
            return message('/reply/workspace/W/'+path,json.dumps(dict(status='ok',data=data)))
        cue = ('42','Áudio','ID','Audio')
        frames = [reply('connect','ok:view'),reply('thump','thump'),reply('runningOrPausedCues',[]),
                  message(EVENT+'go',*cue),message(EVENT+'go/number','42'),message(EVENT+'cue/start',*cue),
                  reply('cue_id/ID/armed',False),reply('cue_id/ID/fileTarget','arquivo.wav'),message(EVENT+'cue/stop',*cue),message(EVENT+'panicAll')]
        sock = MagicMock()
        sock.recv.side_effect = frames+[b'']
        with patch('logger.socket.create_connection') as conn,patch.object(Inputs,'poll',return_value=True):
            conn.return_value.__enter__.return_value=sock
            with self.assertRaises(EOFError):
                monitor(self.log,'',Inputs(None,None))
        self.assertEqual(self.events(),['listen_requested','connected','active_snapshot','go','cue/start','armed_sample','media_target','cue/stop','panicAll'])
        sent = [list(Stream().feed(c.args[0]))[0][0] for c in sock.sendall.call_args_list]
        self.assertEqual(sent, ['/workspace/W/connect','/workspace/W/listen',
                                '/workspace/W/thump','/workspace/W/runningOrPausedCues',
                                '/workspace/W/cue_id/ID/armed','/workspace/W/cue_id/ID/fileTarget'])

    def test_qlab4_polling(self):
        cue = dict(number='42', name='Áudio', uniqueID='ID', type='Audio')
        def reply(path, data):
            return message('/reply/workspace/W/'+path, json.dumps(dict(status='ok',data=data)))
        sock = MagicMock()
        sock.recv.side_effect = [reply('connect','ok'),reply('thump','thump')] + [
            reply('runningOrPausedCues', rows) for rows in ([],[cue],[cue],[])] + [b'']
        with patch('logger.QLAB_MAJOR',4), patch('logger.socket.create_connection') as conn, patch.object(Inputs,'poll',return_value=True):
            conn.return_value.__enter__.return_value=sock
            with self.assertRaises(EOFError):
                monitor(self.log,'',Inputs(None,None))
        sent = [list(Stream().feed(c.args[0]))[0][0] for c in sock.sendall.call_args_list]
        self.assertNotIn('/workspace/W/listen', sent)
        self.assertEqual(self.events().count('cue/start'),1)
        self.assertEqual(self.events().count('cue/stop'),1)

    def test_recovery(self):
        self.log.add('operator','note',('=1+2','í'),'</script><script>')
        self.log.add('operator','marker',details='=1+2')
        result = export(self.log.path,flags=(False,True))
        path = result
        self.assertIn("Session interrupted",path.read_text())
        self.assertIn("'=1+2",path.with_suffix('.csv').read_text())
        self.assertNotIn('</script><script>',path.with_suffix('.html').read_text())
        self.assertEqual(json.loads(path.with_suffix('.jsonl').read_text().splitlines()[0])['name'],'í')

    def test_mirror(self):
        for path in ('/connect','/go'):
            mirror_event(self.log,message(path)[1:-1])
        self.assertEqual(self.events(),['/go'])
        self.assertEqual(self.log.db.execute('select source from events').fetchone()[0],'mirror')

    def test_midi(self):
        r,w=os.pipe()
        with os.fdopen(r,'rb') as midi,os.fdopen(w,'wb') as writer:
            inputs=Inputs(None,midi)
            inputs.terminal=None
            writer.write(b'{"bytes":[144,60,90]}\n')
            writer.flush()
            inputs.poll(self.log)
            self.assertEqual(self.events(),['packet'])

class AnnotationTests(unittest.TestCase):
    def test_marker_and_state(self):
        import timing
        with tempfile.TemporaryDirectory() as temp:
            log=Log(Path(temp),'W')
            try:
                log.add('QLab','cue/start',('LOG.10','A','uid','Script'))
                log.add('operator','marker',details='Cena 09')
                log.add('QLab','go',('11','B','b','Audio'))
                log.add('logger','armed_sample',('','','b'),False)
                log.add('QLab','cue/start',('LOG.11','x','x','Script'))
                log.add('QLab','cue/start',('LOG.12','y','y','Script'))
                log.add('operator','marker',details='Ambiguous')
                data=timing.annotations(log.db,{'uid','x','y'})
                self.assertEqual(data[2]['number'],'LOG.10')
                self.assertEqual(data[3]['armed'],'N')
                self.assertNotIn(7,data)
            finally:
                log.db.close()
