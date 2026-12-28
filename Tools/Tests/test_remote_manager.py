import sys, unittest, runpy, types
from pathlib import Path
from unittest.mock import patch
remote=Path(__file__).resolve().parents[1]/'QLabRemote'/'Engine'
sys.path.insert(0,str(remote))
import manager_ab as ab
import ShowControl as sc

class Offline(unittest.TestCase):
    def test_demo(self):
        with patch.object(sc,'osc',side_effect=AssertionError):
            self.assertIn('SIMULATION',ab.handle(dict(op='status')))
    def test_backup(self):
        data={'/showMode':False,'/runningOrPausedCues/uniqueIDs':[],
        '/settings/audio/patchList':[dict(uniqueID='A',name='Main'),dict(uniqueID='B',name='OUT 1-2 - Speaker',routing=[1,2])],
        '/cueLists':[dict(name='Script Files',cues=[dict(name='Output channel count',type='Memo',uniqueID='M')]),
          dict(name='List',cues=[dict(type='Group',cues=[dict(type=t,uniqueID=t) for t in ('Audio','Video','Fade','Camera')])])],
        '/cue_id/M/notes':'2','/cue_id/Audio/audioOutputPatchID':'A','/cue_id/Video/audioOutputPatchID':'A','/cue_id/Camera/audioOutputPatchID':'ndi-output'}
        read=data.__getitem__
        plan=ab.plan(read,'OUT 1-2')
        self.assertEqual(plan['changes'],dict(Audio='A',Video='A'))
        before=data.copy()
        def write(path,val):
            if '/Video/' in path:raise RuntimeError()
            data[path]=val
        with patch.object(ab.time,'sleep'):
            with self.assertRaises(ValueError):ab.apply(read,write,plan)
            self.assertEqual(data,before)
            ab.apply(read,data.__setitem__,plan)
            self.assertEqual(ab.plan(read,'OUT 1-2')['changes'],{})
            data['/showMode']=True
            with self.assertRaises(ValueError):ab.plan(read,'OUT 1-2')
    def test_lookup(self):
        rows=[dict(name='OUT 1-2 - Speaker',uniqueID='id',routing=[])]
        with patch.object(sc,'osc',return_value=rows):
            self.assertTrue(sc.local('patches','W','OUT 1-2').startswith('id\t'))
            rows.append(dict(name='OUT 1-2 - USB',uniqueID='id2'))
            with self.assertRaises(ValueError):sc.local('patches','W','OUT 1-2')
            with self.assertRaises(ValueError):sc.local('patches','W','OUT 1')
        def read(path):
            if path.endswith('live'):return -6.999876
            raise TimeoutError()
        self.assertIn('LIVE -7.0 dB',sc.describe(rows[0],read,2))
    def test_selection_and_playhead(self):
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            values={'/cueLists':[dict(type='Cue List',uniqueID='L',listName='List',cues=[dict(type='Audio',uniqueID=i,listName=i,number=i) for i in 'AB'])],
             '/cue_id/L/playheadID':'A','/runningOrPausedCues/shallow':[],'/settings/video/stages':[], '/selectedCues':[{'uniqueID':'B'}]}
            return dict(status='ok',data=values[path.removeprefix('/workspace/W')])
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask),monitor=types.SimpleNamespace(enrich=lambda *args:{})),patch.object(sc,'osc') as send,patch.object(sc.time,'sleep'):
            run=runpy.run_path(str(remote/'remoto.py'))['run']
            msg=dict(action='select',tab='show',head='A',list='L',target='B')
            self.assertEqual(run(msg)['selected'],['B'])
            send.assert_called_once_with('127.0.0.1','/workspace/W/select_id/B',fire=True)
            run.__globals__['deadline']=0
            run(dict(msg,action='move'))
            send.assert_called_with('127.0.0.1','/workspace/W/cue_id/L/playheadID','B',fire=True)
            run.__globals__['deadline']=0
            with self.assertRaises(ValueError):run(dict(msg,target='unknown'))
            run.__globals__['peer']='backup'
            with self.assertRaises(ValueError):run(msg)
            self.assertEqual(send.call_count,3)
    def test_panic_seek(self):
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            return dict(status='ok',data={'/selectedCues':[{'uniqueID':'F'}],'/cue_id/F/cueTargetID':'A','/runningOrPausedCues/shallow':[], '/cue_id/A/currentDuration':60,'/cue_id/A/isRunning':False}[path.removeprefix('/workspace/W')])
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)),patch.object(sc,'osc') as send:
            app=runpy.run_path(str(remote/'remoto.py'))
            app['run'](dict(action='panic',tab='show'))
            send.assert_called_once_with('127.0.0.1','/workspace/W/panic',fire=True)
            rows=[dict(type='Audio',id='A'),dict(type='Audio',id='B'),dict(type='Fade',id='F')]
            app['seek_to'](dict(target='A',ratio=.25),rows,'B')
            send.assert_called_with('127.0.0.1','/workspace/W/cue_id/A/loadActionAt',15.,fire=True)
            with self.assertRaises(ValueError):app['seek_to'](dict(target='B',ratio=.25),rows,'A')
            with self.assertRaises(ValueError):app['seek_to'](dict(target='A',ratio=-1),rows,'A')
            self.assertEqual(send.call_count,2)
    def test_notes(self):
        head='B'
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            p=path.removeprefix('/workspace/W')
            values={'/cueLists':[dict(type='Cue List',uniqueID='L',listName='List',cues=[dict(type='Audio',uniqueID=i,listName=i,number=i) for i in 'ABC'])],
             '/cue_id/L/playheadID':head,'/runningOrPausedCues/shallow':[],'/settings/video/stages':[]}
            return dict(status='ok',data=p if p.endswith('notes') else values[p])
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)):
            run=runpy.run_path(str(remote/'remoto.py'))['run']
            self.assertEqual([v['id'] for v in run(dict(tab='notes'))['notes']],list('ABC'))
            head='A'
            self.assertIsNone(run(dict(tab='notes'))['notes'][0])
            head=None
            self.assertEqual(run(dict(tab='notes'))['notes'],[None]*3)
