import sys, tempfile, unittest
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'Shared'))
import ShowControl as sc


class Control(unittest.TestCase):
    def test_markers(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'cuts.csv'
            sc.marker_csv('export',p,'ms,playCount\n500,-1\n1200,2\n')
            self.assertEqual(sc.marker_csv('import',p),'500\t-1\n1200\t2')
            with self.assertRaises(FileExistsError):sc.marker_csv('export',p,'x')
            for invalid in ['500,1\n400,1','0,2','1,0','1,1\n1,1','']:
                p.write_text('ms,playCount\n'+invalid)
                with self.assertRaises(ValueError):sc.marker_csv('import',p)

    def test_volume(self):
        writes=[]
        def osc(h,path,*args,**kw):
            if path.endswith('patchList'):return [dict(uniqueID='A')]
            if args:writes.append(args[0])
            return writes[-1] if writes else -2.5
        with patch.object(sc,'osc',osc):
            self.assertEqual(sc.local('read','W','A'),'-2500000')
            for old,new in [('-2500000','1'),('0','-5'),('-2500000','NaN')]:
                with self.assertRaises(ValueError):sc.local('write','W','A',old,new)
            self.assertFalse(writes)
            sc.local('write','W','A','-2500000','-4,5')
            self.assertEqual(writes,[-4.5])

    def test_divergence(self):
        def node(t):
            return dict(channels=6,head='H',order=['H'],active=['Q'],paused=[],times={'Q':t})
        with patch.object(sc,'snapshot',lambda h,w,l:node(3 if h=='A' else 4)),patch.object(sc,'osc') as osc:
            with self.assertRaises(ValueError):sc.dual_go(['A','B'],'w','l','H')
            osc.assert_not_called()

    def test_switch(self):
        self.assertRaises(ValueError,sc.pair,['A','A'],'w','l')
        events=[]
        quiet={'mute':True,'osc':False}
        profile={'mute':False,'osc':True}
        def write(h,data):events.append((h,data))
        with patch.object(sc,'gates',return_value=quiet),patch.object(sc,'set_states',write),patch.object(sc,'states',return_value=quiet) as check:
            sc.switch(['A','B'],'w',1,[profile,profile])
            self.assertEqual(events,[('A',quiet),('B',profile)])
            events.clear()
            check.return_value=profile
            with self.assertRaises(ValueError):sc.switch(['A','B'],'w',1,[profile,profile])
            self.assertEqual(events,[('A',quiet)])

    def test_memo(self):
        listing=[dict(name='Script Files',cues=[dict(type='Memo',name='Output channel count',uniqueID='n')])]
        self.assertEqual(sc.channels(listing,lambda p:'8'),8)
        with self.assertRaises(ValueError):sc.channels(listing*2,lambda p:'6')
