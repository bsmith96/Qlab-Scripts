"""Run in a private home, with fake QLab and temporary ports."""
from pathlib import Path
import tempfile,subprocess,os,json,urllib.request,unittest,shutil
def network(root,**change):
    import socket
    with socket.socket(socket.AF_UNIX,socket.SOCK_STREAM) as client:
        client.settimeout(3)
        client.connect(str(root/'rede.sock'))
        client.sendall(json.dumps(change).encode()+b'\n')
        with client.makefile('rb') as stream:return json.load(stream)

class Lifecycle(unittest.TestCase):
 def test_controls(self):
    with tempfile.TemporaryDirectory(dir='/tmp') as tmp:
        folder=Path(tmp)/'Tools/Remote'
        folder.mkdir(parents=True)
        (Path(tmp)/'Tools/Shared').mkdir()
        shutil.copy(Path(__file__).resolve().parents[2]/'Shared/ShowControl.py',Path(tmp)/'Tools/Shared')
        for name in ['remote','engine.py','remoto.py','meters.py','monitor.py','access.py','login.html','manager_ab.py','select_workspace.py','index.html']:
            name=Path('Web' if name.endswith('.html') else 'Engine' if name.endswith('.py') else '.')/name
            (folder/name).parent.mkdir(exist_ok=True)
            p=folder/name
            shutil.copy(Path(__file__).resolve().parents[1]/name,p)
            p.write_text(p.read_text().replace('8795','58795'))
        (folder/'Engine/consulta.py').write_text("def ask(path):return dict(status='ok',data=[dict(uniqueID='test',displayName='Test'),dict(uniqueID='second',displayName='Other')] if path=='/workspaces' else [dict(type='Cue List')])")
        def cmd(action):
            return subprocess.check_output([str(folder/'remote'),action,'--no-open'],env=dict(os.environ,HOME=tmp),text=True).strip()
        try:
            subprocess.check_call([str(folder/'remote'),'config','--host','127.0.0.1','--workspace','test'],env=dict(os.environ,HOME=tmp),stdout=subprocess.DEVNULL)
            root=Path(tmp)/'Library/Application Support/QLab Remote'
            (root/'next-access.json').write_text(json.dumps(dict(host='127.0.0.1',port='58795',workspace='test',pages=dict(show='dialogs'))))
            url=cmd('start')
            self.assertEqual(cmd('start'),url)
            base,key=url,'expired-admin-key'
            self.assertNotIn('#',base)
            self.assertFalse((root/'next-access.json').exists())
            with urllib.request.urlopen(base) as r:self.assertTrue(r.url.endswith('/login'))
            self.assertIn('SIMULA',network(root,op='pair',data=json.dumps(dict(op='status')))['message'])
            def post(path,token,**d):
                with urllib.request.urlopen(urllib.request.Request(base+path,json.dumps(d).encode(),{'X-Key':token,'X-Remote':'login'})) as r:return json.load(r)
            codes=json.loads((Path(tmp)/'Library/Application Support/QLab Remote/active-access.json').read_text())
            def login(role,page='show',link=''):
                return post('login','',role=role,page=page,link=link,password=codes[role])['token']
            root=Path(tmp)/'Library/Application Support/QLab Remote'
            def permissions(**data):
                return network(root,epoch=network(root)['epoch'],**data)
            sessions=[login('control'),login('monitor'),login('monitor')]
            logout=urllib.request.Request(base+'logout',json.dumps(dict(tokens=sessions[:2])).encode(),{'X-Remote':'logout'})
            with urllib.request.urlopen(logout) as response:self.assertTrue(json.load(response)['ok'])
            for expired in sessions[:2]:
                with self.assertRaises(urllib.error.HTTPError) as denied:post('',expired,tab='show')
                self.assertEqual(denied.exception.code,403)
                denied.exception.close()
            self.assertEqual(post('login','',role='monitor',resume=sessions[2])['token'],sessions[2])
            self.assertEqual(network(root)['address']+'/',base)
            self.assertEqual((root/'rede.sock').stat().st_mode & 0o777,0o600)
            with self.assertRaises(urllib.error.HTTPError) as web:
                post('permissions',key,page='show',mode='edit')
            self.assertEqual(web.exception.code,403)
            web.exception.close()
            self.assertEqual(network(root)['grants']['show']['mode'],'edit')
            for endpoint in ('config','workspaces',''):
                with self.assertRaises(urllib.error.HTTPError) as denied:post(endpoint,key,tab='show')
                self.assertEqual(denied.exception.code,403)
                denied.exception.close()
            permissions(page='show',mode='off')
            viewer=permissions(page='volume',mode='view')['grants']['volume']['token']
            with self.assertRaises(urllib.error.HTTPError) as direct:post('',viewer,tab='volume')
            direct.exception.close()
            viewer=login('monitor','volume',viewer)
            with self.assertRaises(urllib.error.HTTPError) as denied:post('',viewer,tab='volume',level=0)
            self.assertEqual(denied.exception.code,403)
            denied.exception.close()
            for page,other in [('volume','projection'),('projection','volume')]:
                grant=permissions(page=page,mode='edit')['grants'][page]
                with urllib.request.urlopen(base+'guest/'+page) as response:
                    self.assertIn(b'Shared page',response.read())
                invite=grant['guest']
                result=post('login','',role='guest',page=page,link=invite)
                self.assertEqual(result['pages'],[page])
                self.assertIn('error',post('login','',role='guest',page=other,link=invite))
                self.assertIn('error',post('login','',role='guest',page=page,link=grant['token']))
                for target in (other,'show','messages'):
                    with self.assertRaises(urllib.error.HTTPError) as denied:
                        post('',result['token'],tab=target)
                    self.assertEqual(denied.exception.code,403)
                    denied.exception.close()
                permissions(page=page,mode='view')
                self.assertIn('error',post('login','',role='guest',page=page,link=invite))
                with self.assertRaises(urllib.error.HTTPError) as revoked:post('',result['token'],tab=page)
                revoked.exception.close()
                permissions(page=page,mode='off')
            permissions(page='show',mode='edit')
            monitor=login('monitor')
            for data in [dict(tab='messages',dialogs=True),dict(tab='show',action='panic')]:
                with self.assertRaises(urllib.error.HTTPError) as no:post('',monitor,**data)
                no.exception.close()
            permissions(page='show',mode='edit')
            control=login('control','show',network(root)['grants']['show']['token'])
            for denied_token in (control,monitor):
                with self.assertRaises(urllib.error.HTTPError) as forbidden:post('',denied_token,tab='messages',dialogs=True)
                self.assertEqual(forbidden.exception.code,403)
                forbidden.exception.close()
            permissions(page='show',mode='view')
            guest=login('monitor','show',network(root)['grants']['show']['token'])
            for path,d in [('permissions',{}),('config',{}),('',dict(tab='notes')),('',dict(tab='show',action='panic')),('',dict(tab='show',action='startCart',target='S')),('',dict(tab='show',action='seek')),('',dict(tab='show',point=[]))]:
                with self.assertRaises(urllib.error.HTTPError) as blocked:post(path,guest,**d)
                self.assertEqual(blocked.exception.code,403)
                blocked.exception.close()
            permissions(page='show',mode='off')
            with self.assertRaises(urllib.error.HTTPError) as revoked:post('',guest,tab='show')
            revoked.exception.close()
            permissions(page='notes',mode='view')
            menu=network(root,op='workspace')
            self.assertEqual(len(menu['items']),2)
            subprocess.check_call([str(folder/'remote'),'select','second'],env=dict(os.environ,HOME=tmp))
            switched=network(root,op='workspace')
            self.assertEqual(switched['current'],'second')
            self.assertNotEqual(switched['epoch'],menu['epoch'])
            self.assertIn('error',network(root,page='show',mode='edit',epoch=menu['epoch']))
            initial=permissions()['grants']
            self.assertEqual(initial['show']['mode'],'edit')
            self.assertEqual({k for k,v in initial.items() if v['mode']=='view'},{'notes','time','projection','volume','ab'})
            permissions(page='notes',mode='off')
            permissions(page='volume',mode='edit')
            self.assertNotEqual(network(root)['epoch'],menu['epoch'])
            self.assertEqual(json.loads(cmd('config'))['workspace'],'second')
            self.assertEqual(cmd('restart'),url)
            restored=network(root)['grants']
            self.assertNotIn('notes',restored)
            self.assertEqual(restored['volume']['mode'],'edit')
            self.assertEqual(restored['show']['mode'],'edit')
            self.assertNotEqual(initial['show']['token'],restored['show']['token'])
            for page in restored:permissions(page=page,mode='off')
            cmd('restart')
            self.assertFalse(network(root)['grants'])
        finally:cmd('stop')
        self.assertEqual(cmd('status'),'Stopped')
if __name__=='__main__':unittest.main()
