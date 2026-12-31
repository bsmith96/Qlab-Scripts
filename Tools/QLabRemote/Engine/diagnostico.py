"""Diagnóstico local do Remote. Python 3.8+, sem dependências externas."""
import argparse
import datetime
import getpass
import json
import platform
import re
import socket
import time
from pathlib import Path

END = b'\xc0'
FIELDS = 'uniqueID displayName listName name number type cues colorName flagged armed'.split()


def pad(value):
    raw = value.encode()
    if b'\0' in raw:
        raise ValueError
    return raw + bytes(4 - len(raw) % 4)


class Session:
    def __init__(self, connection):
        self.conn = connection
        self.buffer = b''

    def query(self, path, secret=None):
        packet = pad(path) + (pad(',') if secret is None else pad(',s') + pad(secret))
        self.conn.sendall(END + packet.replace(b'\xdb', b'\xdb\xdd').replace(END, b'\xdb\xdc') + END)
        deadline = time.monotonic() + 3
        while True:
            self.buffer = self.buffer.lstrip(END)
            if END in self.buffer:
                packet, self.buffer = self.buffer.split(END, 1)
                packet = packet.replace(b'\xdb\xdc', END).replace(b'\xdb\xdd', b'\xdb')
                if packet.split(b'\0', 1)[0] != b'/reply' + path.encode():
                    continue
                return json.loads(packet[packet.index(b'{'):].rstrip(b'\0'))
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                raise socket.timeout
            self.conn.settimeout(remaining)
            chunk = self.conn.recv(65536)
            if not chunk or len(self.buffer) > 16000000:
                raise EOFError
            self.buffer += chunk


def shape(value):
    result = {'tipo': type(value).__name__}
    if isinstance(value, list):
        result['quantidade'] = len(value)
        value = next((item for item in value if isinstance(item, dict)), None)
    if isinstance(value, dict):
        result['campos'] = {k: type(value[k]).__name__ for k in FIELDS if k in value}
    return result


def identifier(item):
    uid = item.get('uniqueID') if isinstance(item, dict) else None
    return uid if isinstance(uid, str) and re.fullmatch('[a-zA-Z0-9_-]+', uid) else None


def walk(items):
    for item in items:
        if isinstance(item, dict):
            yield item
            if isinstance(item.get('cues'), list):
                yield from walk(item['cues'])


def diagnose(query, report, index=None, password=False):
    rows = report['consultas'] = {}

    def read(label, path=None, secret=None):
        row = rows[label] = {'estado': 'interrompida'}
        start = time.monotonic()
        try:
            reply = query(path or label, secret)
            if not isinstance(reply, dict) or 'status' not in reply:
                raise ValueError
            data = reply.get('data')
            if reply['status'] != 'ok' or (secret is not None and data != 'ok'):
                row['estado'] = 'recusada'
                return None
            row.update(shape(data), estado='ok')
            return data
        except socket.timeout:
            row['estado'] = 'sem resposta'
        except ValueError:
            row['estado'] = 'resposta inválida'
        finally:
            row['ms'] = round((time.monotonic() - start) * 1000, 1)

    version = str(read('/version'))
    if not re.fullmatch(r'[345](?:\.\d+){0,3}', version):
        return 'Versão desconhecida ou sem resposta.'
    report['qlab'] = version
    major = int(version[0])
    spaces = read('/workspaces')
    if not isinstance(spaces, list) or not spaces:
        return 'Verifique se há um workspace aberto e acessível.'
    if index is None and len(spaces) > 1:
        for i, ws in enumerate(spaces, 1):
            print(i, repr(ws.get('displayName', '')))
        index = int(input('Número do workspace para consultar: '))
    if index is None:
        index = 1
    if not 1 <= index <= len(spaces) or not identifier(spaces[index - 1]):
        return 'Workspace inválido.'
    root = '/workspace/' + identifier(spaces[index - 1])
    if password and read('/connect', root + '/connect', getpass.getpass('Senha OSC: ')) != 'ok':
        return 'Conexão recusada. Confira a senha OSC.'
    lists = read('/cueLists', root + '/cueLists')
    if not isinstance(lists, list):
        return 'Sem acesso às listas. Confira as permissões OSC e a opção --senha.'
    paths = ['/showMode', '/selectedCues', '/runningOrPausedCues', '/cue/playhead/uniqueID']
    if major >= 4:
        paths.append('/runningOrPausedCues/shallow')
    if major == 4:
        paths.append('/settings/video/surfaces')
    if major == 5:
        paths.extend(['/settings/video/stages', '/settings/audio/patchList'])
    for path in paths:
        read(path, root + path)

    def sample(role, items, kinds, fields):
        item = next((c for c in items if identifier(c) and c.get('type') in kinds), None)
        if not item:
            report.setdefault('sem_amostra', []).append(role)
            return
        report.setdefault('amostras', {})[role] = shape(item)
        for key in fields.split():
            read(role + '/' + key, root + '/cue_id/' + identifier(item) + '/' + key)

    sample('lista', lists, ('Cue List',), 'playheadID' if major == 5 else 'playheadId')
    sample('cart', lists, ('Cart', 'Cue Cart'), 'cartRows cartColumns')
    sample('cue', walk(lists), ('Audio', 'Video', 'Wait', 'Memo', 'Group', 'Fade', 'Script', 'Start'),
           'notes preWait duration postWait continueMode isBroken isRunning isPaused actionElapsed')
    sample('midia', walk(lists), ('Audio', 'Video'), 'fileTarget startTime endTime currentDuration')
    return 'Coleta concluída.'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--senha', action='store_true', help='Solicitar senha OSC sem exibi-la')
    parser.add_argument('--workspace', type=int, help='Posição do workspace a partir de 1')
    parser.add_argument('--saida', type=Path, default=Path.home() / 'QLab Remote Diagnostics')
    args = parser.parse_args()
    stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    report = {'macOS': platform.mac_ver()[0], 'data': stamp}
    try:
        with socket.create_connection(('127.0.0.1', 53000), 3) as conn:
            result = diagnose(Session(conn).query, report, args.workspace, args.senha)
    except (OSError, EOFError):
        result = 'Falha de conexão. Confira o QLab e o OSC TCP na porta 53000.'
    except ValueError:
        result = 'Seleção ou resposta inválida.'
    report['resultado'] = result
    args.saida.mkdir(parents=True, exist_ok=True)
    target = args.saida / ('QLab-' + report.get('qlab', 'OSC') + '-' + stamp + '.json')
    target.write_text(json.dumps(report, indent=2, ensure_ascii=False) + '\n', encoding='utf8')
    print(result, report.get('qlab', ''))
    for path, row in report.get('consultas', {}).items():
        print(path, row['estado'], row.get('tipo', ''))
    print('Sem amostra:', ', '.join(report.get('sem_amostra', [])) or '—')
    print(target)
    return int(result != 'Coleta concluída.')


if __name__ == '__main__':
    raise SystemExit(main())
