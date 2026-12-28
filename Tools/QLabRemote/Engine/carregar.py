import socket
from pathlib import Path
def pad(s):
    b=s.encode()
    return b+b'\0'*(4-len(b)%4)
def osc(addr,value):
    with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as s:
        s.setsockopt(socket.SOL_SOCKET,socket.SO_SNDBUF,65535)
        s.sendto(pad(addr)+pad(',s')+pad(str(value)),('127.0.0.1',53001))
if __name__=='__main__':
    osc('/SESSION/OPEN',Path(__file__).resolve().with_name('QLab-iPad.json'))
