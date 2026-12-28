import json,sqlite3,tempfile,unittest
from contextlib import closing
from pathlib import Path
from unittest.mock import patch
import control,logger,session_notes as notes

class NoteTests(unittest.TestCase):
    def setUp(self):
        temp=tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root=Path(temp.name).resolve()
        for target,folder in [('session_notes.ROOT',self.root),('control.STATE',self.root/'Sessions'),('logger.ROOT',self.root/'out')]:
            m=patch(target,folder)
            m.start()
            self.addCleanup(m.stop)
        self.session=control.Session('DEMO')
        self.addCleanup(self.session.lock.close)
        self.assertTrue(self.session.acquire())
        self.log=logger.Log(self.session.folder/'Recordings','DEMO')
        self.addCleanup(self.log.db.close)
        self.session.attach(self.log)
        self.addCleanup(self.session.markers.close)
        self.log.add('logger','session_start')
        self.log.db.execute('CREATE TABLE destination(workspace TEXT,project TEXT,custom TEXT)')
        self.log.db.execute('INSERT INTO destination VALUES(?,?,?)',('DEMO','',str(self.root/'out')))
        self.link='qlabshowlogger://note/DEMO/'+self.log.path.stem

    def test_round_trip(self):
        self.assertEqual(control.command('DEMO','stop','prompt'),self.link)
        self.assertNotEqual(control.command('DEMO','stop','prompt'),self.link)
        with self.assertRaises(ValueError):notes.edit(self.link,'early',0)
        self.log.add('logger','session_end')
        path=logger.export(self.log.path,flags=(True,False))
        def config():
            return json.loads(path.read_text().split('id="cfg">')[1].split('</script>')[0])
        self.assertEqual(config()['sessionNote'],'')
        for index in ('historico-DEMO.html','historico-geral.html'):
            self.assertNotIn('class="noteLink"',(path.parent/index).read_text())
        body='Act 1 · ação 🎭\n</script><b>text</b> | "test"'
        notes.edit(self.link,body,0)
        self.assertEqual(notes.edit(self.link),(body,1))
        for index in ('historico-DEMO.html','historico-geral.html'):
            self.assertIn('class="noteLink"',(path.parent/index).read_text())
        self.assertEqual(config()['sessionNote'],body)
        with closing(sqlite3.connect(path.with_suffix('.sqlite'))) as copy:
            self.assertEqual(notes.read(copy),(body,1))
        with self.assertRaises(ValueError):notes.edit(self.link,'overwrite',0)
        self.assertEqual(self.log.db.execute('select count(*) from events').fetchone()[0],2)
        logger.export(self.log.path,flags=(True,False))
        self.assertEqual(config()['sessionNote'],body)
        notes.edit(self.link,'',1)
        self.assertEqual(config()['sessionNote'],'')
        for index in ('historico-DEMO.html','historico-geral.html'):
            self.assertNotIn('class="noteLink"',(path.parent/index).read_text())
        self.assertEqual(notes.edit(self.link),('',2))

    def test_opt_out(self):
        (self.root/'exports.json').write_text('{"ASK_FOR_NOTES":false}')
        self.assertEqual(control.command('DEMO','stop','prompt'),'Encerramento solicitado')

    def test_silent_and_invalid(self):
        self.assertEqual(control.command('DEMO','stop'),'Encerramento solicitado')
        with self.assertRaises(ValueError):notes.edit(self.link+'/../')
        with self.assertRaises(ValueError):notes.edit(self.link.replace('DEMO','other'))
