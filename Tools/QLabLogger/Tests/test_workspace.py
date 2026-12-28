import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from logger import Log, export, saved_versions


class WorkspaceTests(unittest.TestCase):
    def setUp(self):
        folder=tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.project=Path(folder.name)/'Show.qlab5'
        self.backups=self.project.parent/'Show backups'
        self.backups.mkdir()

    def save(self,path,ms,content):
        path.write_bytes(content)
        os.utime(path,ns=(ms*1000000,ms*1000000))

    def test_cutoff(self):
        self.save(self.project,500,b'future')
        for ms,text in [(60,b'first'),(70,b'foreign'),(80,b'bad'),(200,b'next'),(210,b'next')]:
            self.save(self.backups/f'Show {ms}.qlab5backup',ms,text)
        def decode(data):
            if data==b'bad':
                raise ValueError
            return ('Y' if data==b'foreign' else 'X',5,[data.decode()])
        with patch('logger.decode_workspace',side_effect=decode):
            versions=saved_versions(self.project,'X',100,300)
        self.assertEqual([(r['at'],r['tree']) for r in versions],[(0,['first']),(100,['next'])])

    def test_offline(self):
        log=Log(self.project.parent,'X')
        self.addCleanup(log.db.close)
        log.add('logger','session_start')
        log.add('logger','session_end')
        with patch('logger.session_versions',return_value=[dict(at=0,tree=['</script>'])]) as capture:
            export(log.path,preview=True,workspace_file=self.project)
            capture.assert_not_called()
            html=export(log.path,workspace_file=self.project).read_text()
            capture.assert_called_once()
            cfg=json.loads(html.split('id="cfg">')[1].split('</script>')[0])
            self.assertEqual(cfg['versions'][0]['tree'],['</script>'])

    def test_formats_and_order(self):
        import plistlib
        from logger import decode_workspace
        U=plistlib.UID
        def pack(objects):
            return plistlib.dumps({'$top':{'root':U(1)},'$objects':objects},fmt=plistlib.FMT_BINARY)
        inner=pack(['$null',{'cues':U(2)},{'NS.objects':[U(3)]},
                    {'uniqueID':U(4),'$class':U(5),'cues':U(6),'groupMode':U(12)},'0',{'$classname':'GroupCue'},
                    {'NS.objects':[U(8),U(7)]},
                    {'uniqueID':U(9),'$class':U(11),'armed':False},
                    {'uniqueID':U(10),'$class':U(11),'cueTarget':U(7)},
                    'A','B',{'$classname':'StartCue'},6])
        for major in (3,4,5):
            data=pack(['$null',{'NS.keys':[U(2),U(3),U(4)],'NS.objects':[U(5),U(6),U(7)]},
                       'uniqueID','QLabShortVersionString','cueLists',{'NS.string':'X'},
                       str(major)+'.0',{'NS.data':inner}])
            ws,version,tree=decode_workspace(data)
            self.assertEqual((ws,version),('X',major))
            self.assertEqual(tree[0]['groupMode'],6)
            cues=tree[0]['cues']
            self.assertEqual([c['uniqueID'] for c in cues],['B','A'])
            self.assertEqual(cues[0]['targetID'],'A')
            self.assertFalse(cues[1]['armed'])
