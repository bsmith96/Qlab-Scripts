from pathlib import Path
from unittest.mock import patch
import unittest,sys,runpy,types
remote=Path(__file__).resolve().parents[1]/'QLabRemote'/'Engine'
sys.path.insert(0,str(remote.parents[1]/'Shared'))
import ShowControl as sc

class Views(unittest.TestCase):
    def test_active_ids(self):
        self.assertEqual(sc.active_ids([dict(uniqueID='B'),dict(uniqueID='A'),'C']),['A','B','C'])
        with self.assertRaisesRegex(ValueError,'sem identificador'):sc.active_ids([{}])

    def test_follow_read_only(self):
        lists=[dict(uniqueID=i,listName=i,type='Cue List',cues=[
            dict(uniqueID='Q'+i,listName='Cue',number=i,type='Audio')]) for i in 'AB']
        starts=[]
        selection=[dict(uniqueID="QA")]
        lists.append(dict(uniqueID='C',listName='Scripts',type='Cart',cues=[
            dict(uniqueID='S',listName='Set Level',number='',type='Script',armed=True)]))
        lists[-1]['cues'].append(dict(uniqueID='U',listName='Undo Go',number='',type='Script',armed=True))
        def ask(path,*args):
            self.assertFalse(args)
            if path.endswith('/start'):
                starts.append(path)
                return
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            values={'/cue_id/C/cartColumns':8,'/cue_id/C/cartRows':9,'/cue_id/S/cartPosition':[2,5],
                    '/cue_id/U/cartPosition':[1,2],'/cueLists':lists,'/cue/playhead/uniqueID':'QB','/cue_id/A/playheadID':'QA',
                    '/cue_id/B/playheadID':'QB','/runningOrPausedCues/shallow':[],
                    '/selectedCues':selection,'/settings/video/stages':[]}
            return dict(status='ok',data=values[path.removeprefix('/workspace/W')])
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask),
                        monitor=types.SimpleNamespace(enrich=lambda *a:{})):
            run=runpy.run_path(str(remote/'remoto.py'))['run']
            self.assertEqual(run(dict(tab='show',list='A',follow=False))['list'],'A')
            result=run(dict(tab='show',list='A',follow=True))
            self.assertEqual((result['list'],result['head'],result['selected']),('B','QB',['QA']))

            run.__globals__['prepare_script']=lambda cue:None
            self.assertEqual(run(dict(tab='show',list='B',followSelection=True,follow=True))['list'],'A')
            selection[0]['uniqueID']='S'
            cart=run(dict(tab='show',list='B',followSelection=True))
            self.assertEqual(cart['list'],'C')
            selection.clear()
            self.assertEqual(run(dict(tab='show',list='C',followSelection=True))['list'],'C')
            selection.append(dict(uniqueID='QA'))
            self.assertTrue(cart['cart'])
            self.assertEqual((cart['columns'],cart['cartRows']),(8,9))
            self.assertEqual(cart['rows'][0]['pos'],[2,5])
            self.assertIn(['C','Cart · Scripts'],cart['lists'])
            self.assertIsNone(cart['head'])
            self.assertFalse(starts)
            out=run(dict(tab='show',list='C',action='startCart',target='S'))
            self.assertEqual(starts,['/workspace/W/cue_id/S/start'])
            self.assertEqual(out['selected'],['QA'])

            self.assertEqual(result['undo']['id'],'U')
            run.__globals__['deadline']=0
            run(dict(tab='show',list='A',action='undo',undo='U',head='QA'))
            self.assertEqual(starts[-1],'/workspace/W/cue_id/U/start')
            lists[-1]['cues'][-1]['armed']=False
            self.assertIsNone(run(dict(tab='show',list='A'))['undo'])

    def test_output_and_crosspoint(self):
        levels={(0,1):0,(1,1):-10}
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            if path.endswith('patchList'):return dict(status='ok',data=[dict(name='P',uniqueID='P',routing=[1,2],cueOutputChannels=1)])
            pair=tuple(map(int,path.split('/')[-3:-1]))
            return dict(status='ok' if pair in levels else 'error',data=levels.get(pair))
        def send(host,path,value,fire):levels[tuple(map(int,path.split('/')[-3:-1]))]=value
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)),patch.object(sc,'osc',side_effect=send),patch.object(sc,'local',return_value='0'):
            run=runpy.run_path(str(remote/'remoto.py'))['run']
            d=dict(tab='volume',channel=[1,1],level=-6,previous=-10)
            s=run(d)
            self.assertEqual(s['routes'],[-6,None])
            self.assertEqual(s['outputs'],[0,None])
            with self.assertRaises(ValueError):run(d)
            with self.assertRaises(ValueError):run(dict(d,channel=[0,2]))
            self.assertEqual(run(dict(d,channel=[0,1],previous=0))['outputs'],[-6,None])

    def test_remote_main_headroom(self):
        def osc(host,path,*args,**kw):
            if path.endswith('patchList'):return [dict(uniqueID='P')]
            if args:values.append(args[0])
            return values[-1]
        values=[0]
        with patch.object(sc,'osc',side_effect=osc):
            with self.assertRaises(ValueError):sc.local('write','W','P',0,12)
            sc.local('write','W','P',0,12,remote=True)
            with self.assertRaises(ValueError):sc.local('write','W','P',12000000,12.1,remote=True)
            self.assertEqual(values,[0,12])

    def test_cue_edit(self):
        values={'/workspace/W/showMode':False,'/workspace/W/cue_id/Q/preWait':2}
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            return dict(status='ok',data=values[path])
        def send(host,path,value,fire):values[path]=value
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)),patch.object(sc,'osc',side_effect=send):
            app=runpy.run_path(str(remote/'remoto.py'))
            edit=app['edit_cue']
            rows=[dict(id='Q')]
            d=dict(target='Q',field='preWait',previous=2,value=3.5)
            self.assertEqual(edit(d,rows)['value'],3.5)
            with self.assertRaises(ValueError):edit(d,rows)
            with self.assertRaises(ValueError):edit(dict(d,field='start'),rows)
            values['/workspace/W/showMode']=True
            with self.assertRaises(ValueError):edit(dict(d,previous=3.5),rows)
            app['grants']['show']=dict(token='guest',mode='edit')
            with self.assertRaises(PermissionError):app['permit']('guest',dict(action='edit',tab='show'),False)

    def test_local_script_dialogs(self):
        page=(remote.parent/'Web/index.html').read_text()
        self.assertNotIn("tab:'messages'",page)
        self.assertNotIn("id=question",page)
        self.assertNotIn("canReply",page)
        self.assertFalse(hasattr(sc,'inbox'))
        self.assertFalse(hasattr(sc,'publish'))

    def test_volume(self):
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            self.assertEqual(path,'/workspace/W/settings/audio/patchList')
            return dict(status='ok',data=[dict(uniqueID='X',name='Other'),dict(uniqueID='P',name='OUT 1-2 - Speaker')])
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)),patch.object(sc,'local',return_value='-6000000') as local:
            run=runpy.run_path(str(remote/'remoto.py'))['run']
            self.assertEqual(run(dict(tab='volume'))['patch'],'P')
            local.assert_called_once_with('read','W','P')
            with self.assertRaises(ValueError):run(dict(tab='volume',patch='missing'))
            run(dict(tab='volume',patch='X',previous=0,level=12))
            local.assert_any_call('write','W','X',0,12,remote=True)

    def test_mesh(self):
        path='/workspace/W/settings/video/stageID/ST/regionID/R/subregionIndex/0/controlPointIndex/3'
        xy=[5,9]
        def ask(p,*args):
            if p=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            self.assertEqual(p,path)
            if args:xy[:]=args
            return dict(status='ok',data=xy[:])
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)):
            run=runpy.run_path(str(remote/'remoto.py'))['run']
            d=dict(tab='projection',point=['ST','R',0,3],ids=True)
            self.assertEqual(run(d)['value'],[5,9])
            with self.assertRaises(ValueError):run(dict(d,old=[7,9],xy=[6,9]))
            self.assertEqual(run(dict(d,old=[5,9],xy=[6,9]))['value'],[6,9])

class ProjectionEdits(unittest.TestCase):
    def test_mesh_delta(self):
        points=[dict(outputPoint=dict(x=i,y=10)) for i in range(4)]
        def ask(path,*args):
            if path=='/workspaces':return dict(data=[dict(uniqueID='W',displayName='Demo')])
            if path.endswith('/stages'):
                return dict(status='ok',data=[dict(uniqueID='S',regions=[
                    dict(uniqueID='R',meshSubregions=[dict(controlPoints=points)])])])
            self.assertIn('/regionID/R/subregionIndex/0/controlPointIndex/',path)
            points[int(path.split('/')[-1])]['outputPoint']=dict(zip(('x','y'),args))
        with patch.dict(sys.modules,consulta=types.SimpleNamespace(ask=ask)):
            app=runpy.run_path(str(remote/'remoto.py'))
            request=dict(tab='projection',meshEdit=['S','R',0],vertex=None,delta=[3,-1],old=[[i,10] for i in range(4)])
            moved=app['run'](request)['value']
            self.assertEqual(moved,[[i+3,9] for i in range(4)])
            with self.assertRaises(ValueError):app['run'](request)
            resized=dict(request,old=moved,coordinates=[[0,0],[10,0],[0,10],[10,10]])
            with self.assertRaises(ValueError):app['run'](dict(resized,coordinates=[[0,0]]))
            self.assertEqual(app['run'](resized)['value'],resized['coordinates'])
            app['grants']['projection']=dict(token='view',mode='view')
            with self.assertRaises(PermissionError):app['permit']('view',request,False)
