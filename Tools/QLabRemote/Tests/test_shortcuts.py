"""Exercise Show without accessing the running workspace."""
import importlib.util, os, unittest
from pathlib import Path
from unittest.mock import patch
import monitor

class Shortcuts(unittest.TestCase):
    def setUp(self):
        spec=importlib.util.spec_from_file_location('isolated_remote',Path(__file__).resolve().parents[1]/'Engine/remoto.py')
        r=self.remote=importlib.util.module_from_spec(spec)
        with patch.dict(os.environ,QLAB_WORKSPACE='W',QLAB_BACKUP=''),patch('consulta.ask',return_value={'data':[dict(uniqueID='W',displayName='Mock')]}):
            spec.loader.exec_module(r)
        cue=dict(type='Fade',uniqueID='Q',number='1',listName='Demo')
        self.values={'/cueLists':[dict(type='Cue List',uniqueID='L',listName='Main',cues=[cue])],
                     '/selectedCues':[cue],'/cue_id/L/playheadID':'Q','/runningOrPausedCues/shallow':[], '/showMode':False}
        r.read=self.values.__getitem__
        r.ask=lambda *a:self.fail('Unexpected OSC request')
        self.commands=[]
        def send(host,path,*args,fire):
            self.commands.append(path)
            if args:self.values[path.removeprefix('/workspace/W')]=args[0]
        for mock in [patch.object(r.sc,'osc',send),patch.object(monitor,'enrich',return_value={})]:
            mock.start()
            self.addCleanup(mock.stop)

    def run_action(self,action,**extra):
        self.remote.deadline=0
        return self.remote.run(dict(tab='show',head='Q',list='L',action=action,**extra))

    def test_edit_scope(self):
        r=self.remote
        edits={'volume':dict(tab='volume',level=-12),'projection':dict(tab='projection',meshEdit=['S','R',0])}
        for page in edits:
            r.configure(dict(page=page,mode='edit'),persist=False)
        for page,request in edits.items():
            data=dict(page=page,role='guest',link=r.grants[page]['guest'])
            token=r.auth.login(data,'test',r.grants)['token']
            rights=r.permit(token,request,False)
            self.assertEqual(rights['mode'],'edit')
            self.assertFalse(rights['full'])
            other=next(x for x in edits if x!=page)
            for forbidden in [edits[other],dict(edits[other],tab=page),dict(tab='show',action='go'),dict(tab='messages')]:
                with self.assertRaises(PermissionError):r.permit(token,forbidden,False)

    def test_transport(self):
        for action,path in dict(preview='/cue_id/Q/preview',auditionGo='/cue_id/L/auditionGo',
                auditionPreview='/cue_id/Q/auditionPreview',panicSelected='/cue_id/Q/panic',
                togglePause='/cue_id/Q/togglePause',pauseAll='/pause',resumeAll='/resume').items():
            self.run_action(action,selection=['Q'])
            self.assertEqual(self.commands.pop(),'/workspace/W'+path)
        with self.assertRaises(ValueError):self.run_action('panicSelected',selection=['other'])
        self.assertFalse(self.commands)

    def test_fields(self):
        self.values['/cue_id/Q/targetMode']=0
        for field,value in dict(number='3',name='Nome',notes='uma\nnota',target='2',preWait=1,duration=3,
                                postWait=2,continueMode=1,flagged=True,targetMode=1).items():
            key='cueTargetNumber' if field=='target' else field
            self.values['/cue_id/Q/'+key]='' if isinstance(value,str) else 0
            data=self.run_action('edit',target='Q',field=field)
            self.run_action('edit',target='Q',field=field,targetField=data['targetField'],previous=data['value'],value=value)
            self.assertEqual(self.commands.pop(),'/workspace/W/cue_id/Q/'+key)
        self.values['/showMode']=True
        with self.assertRaises(ValueError):self.run_action('edit',target='Q',field='name')

