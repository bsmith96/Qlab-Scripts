from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import logger

class CatalogTests(unittest.TestCase):
    def test_projects_and_previews(self):
        with tempfile.TemporaryDirectory() as tmp, patch('logger.ROOT',Path(tmp)):
            root=Path(tmp)
            for key,title,stamp,file,rank in [('A','Pilar & Co',1,'a.preview.html',2),('B','Teste',2,'b.html',0),('A','Pilar & Co',1,'a.html',0)]:
                folder=root/file[:-5]
                folder.mkdir()
                (folder/file).touch()
                logger.update_catalog(folder,key,title,[(stamp,file,'Session',rank)])
            page=(root/'historico-geral.html').read_text()
            self.assertIn('2 projects · 2 sessions',page)
            self.assertNotIn('a.preview.html',page)
            self.assertLess(page.index('Teste'),page.index('Pilar &amp; Co'))
            self.assertIn((root/'a'/'a.html').resolve().as_uri(),page)
