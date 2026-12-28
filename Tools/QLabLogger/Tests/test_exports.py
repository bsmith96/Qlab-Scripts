import json
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from logger import Log, export, options

class ExportTests(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.base=Path(tmp.name)
        for name,value in [('ROOT',self.base/'fallback'),('SETTINGS',self.base/'config.json')]:
            p=patch('logger.'+name,value)
            p.start()
            self.addCleanup(p.stop)
        self.project=self.base/'Projeto ação.qlab5'
        self.project.touch()
        self.log=Log(self.base/'private','W')
        self.addCleanup(self.log.db.close)
        self.log.db.execute('CREATE TABLE destination(workspace TEXT,project TEXT,custom TEXT)')
        self.log.db.execute('INSERT INTO destination VALUES(?,?,?)',('W','',''))
        self.log.add('QLab','cue/start',('1','Ação','id','Audio'))

    def test_formats(self):
        self.assertEqual(options(),(False,False))
        for db,j in [(False,False),(True,False),(False,True),(True,True)]:
            (self.base/'config.json').write_text(json.dumps(dict(EXPORT_SQLITE=db,EXPORT_JSONL=j)))
            project=self.base/str((db,j))/'Demo.qlab5'
            project.parent.mkdir()
            project.touch()
            with patch('logger.project_path',return_value=project):
                result=export(self.log.path)
            self.assertEqual(result.parent,project.parent/'Show Logs')
            expected={'.csv','.html'}
            if db: expected.add('.sqlite')
            if j: expected.add('.jsonl')
            self.assertEqual({p.suffix for p in result.parent.iterdir()},expected)
            if db:
                with sqlite3.connect(result.with_suffix('.sqlite')) as copy:
                    self.assertEqual(copy.execute('SELECT name FROM events').fetchone()[0],'Ação')

    def test_closed_or_unsaved(self):
        with patch('logger.project_path',return_value=None):
            self.assertEqual(export(self.log.path).parent,self.base/'fallback')
            self.log.db.execute('UPDATE destination SET project=?',(str(self.project),))
            self.assertEqual(export(self.log.path).parent,self.base/'Show Logs')
            self.project.unlink()
            self.assertEqual(export(self.log.path).parent,self.base/'fallback')

    def test_unwritable(self):
        (self.base/'Show Logs').touch()
        with patch('logger.project_path',return_value=self.project):
            self.assertEqual(export(self.log.path).parent,self.base/'fallback')

class HistoryTests(unittest.TestCase):
    def test_history(self):
        from logger import history_page,history_link
        with tempfile.TemporaryDirectory() as tmp:
            folder=Path(tmp)
            for name,ws,hour in [('ação #1','AAA',1),('novo','AAA',2),('outro','BBB',3)]:
                data=json.dumps([dict(workspace=ws,utc=f'2026-12-20T0{hour}:00:00+00:00')])
                (folder/(name+'.html')).write_text('<script id="data" type="application/json">'+data+'</script>')
            history_page(folder,'AAA')
            index=folder/'historico-AAA.html'
            self.assertIn(index.name,history_link('AAA'))
            page=index.read_text()
            self.assertNotIn('outro.html',page)
            self.assertLess(page.index('novo.html'),page.index('a%C3%A7%C3%A3o%20%231.html'))
            (folder/'novo.html').unlink()
            history_page(folder,'AAA')
            self.assertNotIn('novo.html',index.read_text())
