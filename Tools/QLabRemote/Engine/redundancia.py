"""Operator-only CLI. Use one coordinator, never two competing controllers."""
import argparse
import ipaddress
import json
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'Shared'))
import ShowControl as sc


def main():
    parser=argparse.ArgumentParser(description='QLab 5 • supervised switching')
    parser.add_argument('a',type=ipaddress.IPv4Address)
    parser.add_argument('b',type=ipaddress.IPv4Address)
    parser.add_argument('workspace')
    parser.add_argument('lista')
    parser.add_argument('acao',choices=['status','preparar','A','B','alinhar-B','go','assumir-B-isolado'])
    args=parser.parse_args()
    hosts=[str(args.a),str(args.b)]
    if args.a==args.b or not all(h.is_private and not h.is_unspecified for h in [args.a,args.b]):
        raise ValueError('Use two different local addresses')
    ws,listing=sc.uid(args.workspace),sc.uid(args.lista)
    path=Path.home()/'Library/Application Support/QLab AB'/(ws+'.json')
    def confirm(word):
        if input('Type '+word+' to confirm: ') != word:
            sys.exit('Canceled')
    if args.acao=='assumir-B-isolado':
        # No network check can prove that A is not still playing.
        saved=json.loads(path.read_text())
        if saved['hosts']!=hosts or saved['list']!=listing:
            raise ValueError('Profile mismatch')
        b=saved['states'][1]
        if set(sc.gates(hosts[1],ws))!=set(b):
            raise ValueError('Patch mismatch')
        print('Verify in person that A has stopped and B is on the correct scene. Video is independent.')
        confirm('A ISOLATED')
        sc.set_states(hosts[1],b)
        return
    data=sc.pair(hosts,ws,listing)
    print(json.dumps(data,indent=2,ensure_ascii=False))
    if args.acao=='status':return
    if not data['checks']['order'] or not data['checks']['channels']:
        raise ValueError('List or Memo mismatch')
    if args.acao=='alinhar-B':
        if data['a']['active'] or data['b']['active']:
            raise ValueError('Stop both before alignment')
        head=sc.uid(data['a']['head'])
        addr='/workspace/'+ws+'/cue_id/'+listing+'/playheadID'
        confirm('ALIGN')
        sc.osc(hosts[1],addr,head,fire=True)
        sc.time.sleep(.15)
        if sc.osc(hosts[1],addr)!=head:raise ValueError('Check playhead B')
        return
    if not all(data['checks'].values()):
        raise ValueError('Resolve computer mismatch')
    if args.acao=='preparar':
        if data['a']['active'] or data['b']['active']:
            raise ValueError('Stop both before setup')
        if path.exists():raise ValueError('Profile already exists. Check file '+str(path))
        quiet=[sc.gates(h,ws) for h in hosts]
        values=[sc.states(h,q) for h,q in zip(hosts,quiet)]
        if any(all(v[p] for p in q if '/mute/' in p) for v,q in zip(values,quiet)):
            raise ValueError('Capture both profiles with program outputs available')
        print('Save current mute levels and overrides, mute B and keep A active. Video will not switch.')
        confirm('PREPARE')
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open('x') as f:json.dump(dict(hosts=hosts,list=listing,states=values),f)
        sc.set_states(hosts[1],quiet[1])
        return
    saved=json.loads(path.read_text())
    if saved['hosts']!=hosts or saved['list']!=listing:
        raise ValueError('Profile mismatch')
    if args.acao=='go':
        q=[sc.gates(h,ws) for h in hosts]
        live=[sc.states(h,g) for h,g in zip(hosts,q)]
        if live not in [[saved['states'][0],q[1]],[q[0],saved['states'][1]]]:
            raise ValueError('Check A/B outputs before GO')
        sc.dual_go(hosts,ws,listing,data['a']['head'])
        print('GO sent. Check progress and playback on both.')
        return
    confirm('ACTIVATE '+args.acao)
    if not all(sc.pair(hosts,ws,listing)['checks'].values()):
        raise ValueError('State changed')
    sc.switch(hosts,ws,'AB'.index(args.acao),saved['states'])
    print('OSC outputs verified. Check sound, console and projection.')

if __name__=='__main__':
    try:main()
    except Exception as e:sys.exit('A/B • Check both computers. '+str(e))
