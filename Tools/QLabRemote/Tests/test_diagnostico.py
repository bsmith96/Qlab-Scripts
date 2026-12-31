import json
import socket
import unittest
from unittest.mock import Mock, patch

from diagnostico import END, Session, diagnose, pad


class DiagnosticTests(unittest.TestCase):
    def run_profile(self, version, **options):
        calls = []
        report = {}
        media = dict(type='Audio', uniqueID='private-media', name='private-name')
        group = dict(type='Group', uniqueID='private-group', cues=[media])
        listing = dict(type='Cue List', uniqueID='private-list', cues=[group])

        def query(path, secret):
            calls.append(path)
            data = {'/version': version, '/workspaces': [dict(uniqueID='private-ws')],
                    '/workspace/private-ws/cueLists': [listing]}.get(path, 'private-value')
            if path.endswith('/notes'):
                raise socket.timeout
            return dict(status='ok', data=data)

        diagnose(query, report, **options)
        self.assertNotIn('private', json.dumps(report))
        return calls, report

    def test_profiles(self):
        for major in (3, 4, 5):
            with self.subTest(major=major):
                calls, report = self.run_profile(str(major) + '.2.1')
                self.assertEqual(report['sem_amostra'], ['cart'])
                self.assertEqual(report['consultas']['cue/notes']['estado'], 'sem resposta')
                self.assertIn('midia/fileTarget', report['consultas'])
                for suffix, enabled in [('/patchList', major == 5), ('/surfaces', major == 4),
                                        ('/stages', major == 5), ('/shallow', major >= 4)]:
                    self.assertEqual(any(p.endswith(suffix) for p in calls), enabled)
                self.assertFalse(any(p.endswith(('/go', '/start', '/stop', '/loadActionAt',
                                                '/pause', '/resume', '/next')) for p in calls))

    def test_unknown_and_invalid_selection(self):
        self.assertEqual(self.run_profile('6.0')[0], ['/version'])
        self.assertEqual(self.run_profile('4.7', index=0)[0], ['/version', '/workspaces'])

    @patch('diagnostico.getpass.getpass', return_value='private-pass')
    def test_denied(self, prompt):
        calls, _ = self.run_profile('3.2', password=True)
        self.assertTrue(calls[-1].endswith('/connect'))

    def test_slip_fragmentation_and_unrelated_replies(self):
        conn = Mock()
        frame = END + pad('/reply/version') + pad(',s') + pad('{"status":"ok","data":"3.2.15"}') + END
        conn.recv.side_effect = [END + pad('/update') + END + frame[:8], frame[8:]]
        self.assertEqual(Session(conn).query('/version')['data'], '3.2.15')
        conn.sendall.assert_called_once_with(END + pad('/version') + pad(',') + END)
