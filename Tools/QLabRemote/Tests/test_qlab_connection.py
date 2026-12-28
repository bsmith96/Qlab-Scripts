import unittest
from unittest.mock import patch
from consulta import ask


class ConnectionMessages(unittest.TestCase):
    @patch('consulta.socket.create_connection', side_effect=ConnectionRefusedError(61, 'Connection refused'))
    def test_qlab_closed(self, connect):
        with self.assertRaises(ConnectionRefusedError) as caught:
            ask('/workspaces')
        message = str(caught.exception)
        self.assertIn('Open QLab and a workspace', message)
        self.assertIn('53000', message)
        self.assertNotIn('Errno', message)

    @patch('consulta.socket.create_connection', side_effect=TimeoutError())
    def test_timeout(self, connect):
        with self.assertRaisesRegex(TimeoutError, 'QLab did not respond'):
            ask('/workspaces')
