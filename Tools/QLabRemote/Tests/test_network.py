import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
import engine
from access import Access

class Network(unittest.TestCase):
    def test_private_interface(self):
        values=['interface: en1','lo0 en0 en1','192.168.0.69']
        with patch.object(engine.subprocess,'run',side_effect=lambda *a,**k:SimpleNamespace(stdout=values.pop(0))):
            self.assertEqual(engine.lan_address(),'192.168.0.69')

    def test_no_private_interface(self):
        values=['interface: utun0','lo0 utun0 en0','169.254.1.2']
        with patch.object(engine.subprocess,'run',side_effect=lambda *a,**k:SimpleNamespace(stdout=values.pop(0))):
            self.assertEqual(engine.lan_address(),'127.0.0.1')

    def test_open_only_on_start(self):
        with tempfile.TemporaryDirectory() as folder,patch.object(engine,'state',Path(folder)/'session.json'),patch.object(engine,'stop'),patch.object(engine,'active',return_value=True),patch.object(engine.subprocess,'run') as run:
            url='http://127.0.0.1:8795/'
            engine.state.write_text(json.dumps(dict(url=url)))
            engine.launch(SimpleNamespace(action='restart',no_open=False))
            run.assert_not_called()
            engine.launch(SimpleNamespace(action='start',no_open=False))
            run.assert_called_once_with(['/usr/bin/open',url+'login'],check=True)

    def test_password_prompt(self):
        for control,monitor in [('off','off'),('auto','off'),('off','auto'),('auto','auto')]:
            auth=Access(dict(controlMode=control,monitorMode=monitor))
            result=auth.login({},'ip',{})
            self.assertEqual(result['required'],control!='off' or monitor!='off')
