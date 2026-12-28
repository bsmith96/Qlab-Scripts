"""QLab 5 live patch control, status and optional two-host coordination."""
import concurrent.futures as futures
import json
import math
import re
import socket
import struct
import sys
import time


def osc(host, path, *args, fire=False):
    def pad(data):
        return data + bytes(4 - len(data) % 4)
    types = b','
    payload = b''
    for value in args:
        if isinstance(value, bool):
            types += b'T' if value else b'F'
        elif isinstance(value, float):
            types += b'f'
            payload += struct.pack('>f', value)
        elif isinstance(value, int):
            types += b'i'
            payload += struct.pack('>i', value)
        else:
            types += b's'
            payload += pad(value.encode())
    msg = pad(path.encode()) + pad(types) + payload
    frame = msg.replace(b'\xdb', b'\xdb\xdd').replace(b'\xc0', b'\xdb\xdc')
    with socket.create_connection((host, 53000), 1.2) as sock:
        sock.sendall(b'\xc0' + frame + b'\xc0')
        if fire:
            return
        data = bytearray()
        while b'\xc0' not in data:
            chunk = sock.recv(65536)
            if not chunk or len(data) > 16000000:
                raise ValueError('Resposta OSC incompleta')
            data.extend(chunk.lstrip(b'\xc0') if not data else chunk)
    raw = bytes(data).split(b'\xc0')[0].replace(b'\xdb\xdc', b'\xc0').replace(b'\xdb\xdd', b'\xdb')
    reply = json.loads(raw[raw.index(b'{'):].rstrip(b'\0'))
    if reply.get('status') != 'ok':
        raise ValueError('OSC sem acesso ou indisponível • ' + path.split('/')[-1])
    return reply.get('data')


def uid(value):
    if not re.fullmatch('[A-Za-z0-9_-]+', value):
        raise ValueError('ID inválido')
    return value


def walk(items):
    for item in items:
        yield item
        yield from walk(item.get('cues', []))


def channels(lists, read):
    memos = [c for group in lists if group.get('name') == 'Script Files'
             for c in group.get('cues', []) if c['type'] == 'Memo' and c.get('name') == 'Output channel count']
    if len(memos) != 1:
        raise ValueError('Confira Script Files / Output channel count')
    n = int(str(read('/cue_id/' + uid(memos[0]['uniqueID']) + '/notes')).strip())
    if not 1 <= n <= 1024:
        raise ValueError('Contagem de canais inválida')
    return n


def db(value):
    if str(value).lower() in ('-inf', '-infinity'):
        return -120.0
    v = float(str(value).replace(',', '.'))
    if not math.isfinite(v):
        raise ValueError('Valor inválido')
    return v


def patch_path(patch):
    return '/settings/audio/patchID/' + uid(patch['uniqueID'])


def describe(p, read, n):
    base = patch_path(p) + '/level/0/0'
    live = db(read(base + '/live'))
    try:
        saved = f'{db(read(base)):.1f} dB'
    except (OSError, ValueError, TypeError):
        saved = 'indisponível'
    count = len(p['routing'])
    return (f"{p['name']} • LIVE {live:.1f} dB • salvo {saved}"
            f" • saídas roteadas {count}/{n}" + (' ⚠ conferir' if count != n else '') +
            f" • mute {p.get('muteChannels', [])} • solo {p.get('soloChannels', [])}")


def local(action, workspace, *args, remote=False):
    if action in ('import','export'):
        return marker_csv(action, workspace, *args)
    prefix = '/workspace/' + uid(workspace)
    def read(path):
        try:
            return osc('127.0.0.1', prefix + path)
        except TimeoutError:
            return osc('127.0.0.1', prefix + path)
    patches = read('/settings/audio/patchList')
    if not patches:
        raise ValueError('Nenhum patch encontrado')
    if action == 'patches':
        wanted = args[0].strip().casefold() if args else ''
        if wanted:
            exact = [p for p in patches if p['name'].strip().casefold() == wanted]
            patches = exact or [p for p in patches if p['name'].casefold().startswith(wanted+' - ')]
            if len(patches) != 1:
                raise ValueError('Patch ausente ou ambíguo. Confira PATCH_NAME.')
        return '\n'.join(p['uniqueID'] + '\t' + p['name'].replace('\n',' ') for p in patches)
    if action == 'status':
        try:
            n = channels(read('/cueLists'), read)
        except (ValueError, TypeError, OSError) as e:
            n = '?'
            warning = str(e)
        return '\n'.join(([warning] if n == '?' else []) + [describe(p, read, n) for p in patches])
    patch, = [p for p in patches if p['uniqueID'] == args[0]]
    path = patch_path(patch) + '/level/0/0/live'
    old = db(read(path))
    if action == 'read':
        return str(round(old*1000000))
    if action != 'write' or abs(old-int(args[1])/1000000) > .001:
        raise ValueError('Nível mudou. Leia novamente.')
    new = db(args[2])
    maximum=12 if remote else 0
    if not -120 <= new <= maximum:
        raise ValueError(f'Faixa permitida de −120 a {maximum} dB')
    osc('127.0.0.1', prefix + path, float(new), fire=True)
    time.sleep(.08)
    actual = db(read(path))
    if abs(actual-new) > .05:
        raise ValueError(f'Confira o patch. Retorno {actual:g} dB')
    return f'{old:.1f} → {actual:.1f} dB LIVE'


OUTPUTS = ('midi', 'msc', 'sysex', 'networkExternal', 'timecode', 'dmx')


def active_ids(items):
    values=[]
    for item in items or []:
        value=item.get('uniqueID') if isinstance(item,dict) else item
        if not isinstance(value,str) or not value:
            raise ValueError('O QLab retornou uma cue ativa sem identificador. Confira as cues em execução ou pausadas.')
        values.append(uid(value))
    return sorted(values)

def snapshot(host, workspace, listing):
    prefix = '/workspace/' + uid(workspace)
    def read(path):
        return osc(host, prefix + path)
    lists = read('/cueLists')
    n = channels(lists, read)
    group, = [g for g in lists if g['uniqueID'] == listing]
    head = read('/cue_id/' + uid(listing) + '/playheadID')
    active = active_ids(read('/runningOrPausedCues/uniqueIDs'))
    patches = read('/settings/audio/patchList')
    paused = [i for i in active if read('/cue_id/'+uid(i)+'/isPaused')]
    times = {i:float(read('/cue_id/'+uid(i)+'/actionElapsed')) for i in active}
    return dict(head=head, active=active, paused=paused, times=times, channels=n,
                order=[c['uniqueID'] for c in walk(group['cues'])],
                patches=[describe(p, read, n) for p in patches],
                stages=len(read('/settings/video/stages')),
                outputs={k:osc(host, '/overrides/'+k+'OutputEnabled') for k in OUTPUTS})


def pair(hosts, workspace, listing):
    if len(hosts) != 2 or hosts[0] == hosts[1]:
        raise ValueError('Configure dois Macs diferentes')
    with futures.ThreadPoolExecutor(2) as pool:
        a,b = pool.map(lambda h:snapshot(h,workspace,listing), hosts)
    checks = {k:a[k] == b[k] for k in ('channels','order','head','active','paused')}
    drift = max((abs(a['times'][i]-b['times'][i]) for i in a['active']),default=0) if checks['active'] else None
    checks['position'] = drift is not None and drift <= .25
    for node in (a,b):
        node.pop('order')
    return dict(a=a,b=b,checks=checks,drift=drift)


def marker_csv(op, path, *args):
    import csv
    from pathlib import Path
    if op == 'export':
        with Path(path).open('x', encoding='utf8') as out:
            out.write(args[0])
        return ''
    with Path(path).open(encoding='utf-8-sig',newline='') as stream:
        reader = csv.reader(stream)
        if next(reader,None) != ['ms','playCount']:
            raise ValueError('Cabeçalho obrigatório: ms,playCount')
        rows = []
        prior = 0
        for ms,count in reader:
            ms,count = int(ms),int(count)
            if not prior < ms or (count < 1 and count != -1) or len(rows)>=2000:
                raise ValueError('Confira ordem, limite de 2000 e repetições')
            prior=ms
            rows.append(f'{ms}\t{count}')
        if not rows:
            raise ValueError('CSV vazio')
        return '\n'.join(rows)


def gates(host, workspace):
    if [w['uniqueID'] for w in osc(host, '/workspaces')] != [workspace]:
        raise ValueError('Para usar Overrides abra somente a workspace do show em cada Mac')
    base = '/workspace/'+uid(workspace)
    patches = osc(host, base+'/settings/audio/patchList')
    if not patches:
        raise ValueError('Sem patch')
    desired = channels(osc(host,base+'/cueLists'),lambda path:osc(host,base+path))
    paths = {}
    for p in patches:
        if len(p['routing']) != desired:
            raise ValueError('Confira todas as saídas do patch e o Memo antes de comutar')
        for i in range(1,desired+1):
            paths[base+patch_path(p)+'/mute/'+str(i)] = True
    for k in OUTPUTS:
        paths['/overrides/'+k+'OutputEnabled'] = False
    return paths


def states(host, paths):
    values = {p:osc(host,p) for p in paths}
    if any(type(x) is not bool for x in values.values()):
        raise ValueError('Estado de saída desconhecido')
    return values


def set_states(host, requested):
    for p,v in requested.items():
        osc(host,p,v,fire=True)
    time.sleep(.12)
    if states(host,requested) != requested:
        raise ValueError('Sem confirmação das saídas de '+host)


def switch(hosts, workspace, desired, baseline):
    # Close first, read back, then restore only the approved outputs.
    quiet = [gates(h,workspace) for h in hosts]
    if any(set(q)!=set(b) for q,b in zip(quiet,baseline)):
        raise ValueError('A lista de patches mudou. Revise a configuração.')
    other = 1-desired
    set_states(hosts[other], quiet[other])
    if states(hosts[other],quiet[other]) != quiet[other]:
        raise ValueError('Outra máquina ainda ativa')
    try:
        set_states(hosts[desired], baseline[desired])
        if states(hosts[other],quiet[other]) != quiet[other]:
            raise ValueError('Outra máquina reativada')
    except Exception:
        set_states(hosts[desired], quiet[desired])
        raise


def dual_go(hosts, workspace, listing, head):
    result = pair(hosts, workspace, listing)
    if not all(result['checks'].values()) or not head or head != result['a']['head']:
        raise ValueError('GO bloqueado por divergência')
    addr='/workspace/'+uid(workspace)+'/cue_id/'+uid(listing)+'/go'
    with futures.ThreadPoolExecutor(2) as pool:
        list(pool.map(lambda h:osc(h,addr,fire=True),hosts))


if __name__ == '__main__':
    try:
        print(local(*sys.argv[1:]))
    except Exception as exc:
        sys.exit(str(exc) or 'Falha OSC')
