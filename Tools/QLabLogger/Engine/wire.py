"""OSC over SLIP/TCP, QLab 5."""
import json
import struct

def string(value):
    data = value.encode()
    return data + bytes(4 - len(data) % 4)

def message(path, *args):
    tags = ''.join('i' if isinstance(a,int) else 's' for a in args)
    raw = string(path) + string(','+tags) + b''.join(
        struct.pack('>i',a) if isinstance(a,int) else string(a) for a in args)
    return b'\xc0' + raw.replace(b'\xdb', b'\xdb\xdd').replace(b'\xc0', b'\xdb\xdc') + b'\xc0'

def decode(raw):
    pos = 0
    def read():
        nonlocal pos
        end = raw.index(0,pos)
        value = raw[pos:end].decode()
        pos = (end+4) & ~3
        return value
    path, tags = read(), read()
    values = []
    for tag in tags[1:]:
        if tag == 's':
            values.append(read())
        elif tag in 'ifdh':
            fmt = '>'+('q' if tag=='h' else tag)
            values.append(struct.unpack_from(fmt,raw,pos)[0])
            pos += struct.calcsize(fmt)
        elif tag in 'TFN':
            values.append({'T':True,'F':False,'N':None}[tag])
        else:
            raise ValueError('OSC type '+tag)
    return path, values

class Stream:
    pending = b''
    def feed(self,chunk):
        if not chunk:
            raise EOFError('Conexão encerrada')
        frames = (self.pending+chunk).split(b'\xc0')
        self.pending = frames.pop()
        if len(self.pending)>8000000:
            raise ValueError('OSC frame too large')
        for frame in frames:
            if frame:
                yield decode(frame.replace(b'\xdb\xdc',b'\xc0').replace(b'\xdb\xdd',b'\xdb'))
