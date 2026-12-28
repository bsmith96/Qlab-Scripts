"""Teste isolado com duas sessões simuladas, sem abrir sockets."""
from pathlib import Path
import types,sys,runpy
class Done(BaseException):pass
commands=iter(['','spaces/A','spaces/B','locktouch','cues/b','locktouch','cues/b','undo','pads/u','pads/u'])
events=[]
screen={}
class Mock:
    def bind(self,*args):pass
    def recv(self,*args):
        try:return ('/ipad/'+next(commands)).encode()
        except StopIteration:raise Done
def ask(path,*args):
    if path=='/workspaces':return dict(data=[dict(uniqueID=k,displayName=k) for k in 'AB'])
    events.append((path,args))
def cue(k,t,name):
    return dict(uniqueID=k,type=t,listName=name,name=name,number='',armed=True,colorName='green',cues=[])
def read(path):
    if path=='/cueLists':
        return [dict(cue('L','Cue List','List'),cues=[cue('a','Audio','One'),cue('b','Audio','Two')]),dict(cue('C','Cart','Cart'),cues=[cue('u','Script','Undo Go')])]
    return {'playheadID':'a','notes':'note','cartColumns':8,'cartPosition':[3,8]}.get(path.split('/')[-1],[])
if __name__=='__main__':
    import socket,select
    socket.socket=lambda *args:Mock()
    select.select=lambda *args:([True],[],[])
    sys.modules['remoto']=types.SimpleNamespace(ask=ask,read=read,prefix='',run=None)
    sys.modules['carregar']=types.SimpleNamespace(osc=lambda k,v:screen.update({k:v}))
    try:runpy.run_path(str(Path(__file__).resolve().parents[1]/'Engine/ponte.py'))
    except Done:pass
    assert screen['/ipad/workspace']=='B'
    assert events==[('/workspace/B/cue_id/L/playheadID',('b',)),('/workspace/B/cue_id/u/start',()),('/workspace/B/cue_id/u/start',())],events
    print('OK')
