import json,os,shutil,subprocess,tempfile,time,unittest,urllib.request
from pathlib import Path

class Access(unittest.TestCase):
    def test_throttle_and_roles(self):
        from access import Access
        auth=Access(dict(controlMode='fixed',control='Áudio',monitorMode='fixed',monitor='Leitura'))
        grants={'show':dict(mode='edit',token='new')}
        data=dict(role='control',password='Leitura')
        for i in range(6):
            self.assertIn('Incorrect',auth.login(data,'A',grants)['error'])
        data['password']='Áudio'
        self.assertIn('minute',auth.login(data,'A',grants)['error'])
        self.assertIn('token',auth.login(data,'B',grants))
        self.assertIn('error',auth.login(dict(data,link='old'),'B',grants))

    def test_direct_and_scoped_reload(self):
        from access import Access,PAGES
        auth=Access(dict(controlMode='off',monitorMode='off'))
        grants={p:dict(mode='view',token=p) for p in ('notes','time')}
        def login(**d):return auth.login(d,'ip',grants)
        self.assertEqual(login(role='control')['pages'],list(PAGES))
        self.assertEqual(login(role='monitor')['pages'],['notes','time'])
        token=login(role='monitor',page='notes',link='notes')['token']
        reload=dict(role='monitor',page='notes',resume=token,scoped=True)
        self.assertEqual(login(**reload)['pages'],['notes'])
        del grants['notes']
        self.assertIn('error',login(**reload))

    def test_workspace_sessions(self):
        from access import Access,PAGES
        auth=Access(dict(controlMode='fixed',control='C',monitorMode='fixed',monitor='M'))
        grants={'show':dict(mode='edit',token='regular',guest='invite'),'notes':dict(mode='view',token='notes')}
        def login(**d):return auth.login(d,'ip',grants)
        control=login(password='C')
        monitor=login(password='M')
        self.assertEqual(control['pages'],list(PAGES))
        self.assertEqual(monitor['pages'],['show','notes'])
        self.assertEqual(auth.resolve(monitor['token'],'show',grants)['mode'],'view')
        self.assertIn('error',login(role='guest',link='regular'))
        guest=login(role='guest',link='invite')
        self.assertEqual(guest['pages'],['show'])
        rights=auth.resolve(guest['token'],'show',grants)
        self.assertFalse(rights['full'])
        self.assertEqual(rights['mode'],'edit')
        for token in (guest['token'],monitor['token']):
            with self.assertRaises(PermissionError):auth.resolve(token,'volume',grants)
        del grants['show']
        with self.assertRaises(PermissionError):auth.resolve(guest['token'],'show',grants)
        self.assertEqual(login(password='M')['page'],'notes')
        self.assertTrue(auth.resolve(control['token'],'show',grants)['full'])

    def test_monitor_without_show(self):
        from access import Access
        grants={'notes':dict(mode='view',token='N'),'volume':dict(mode='edit',token='V')}
        for mode in ('off','fixed'):
            auth=Access(dict(monitorMode=mode,monitor='M'))
            data=dict(role='monitor',page='show')
            if mode=='fixed':
                self.assertTrue(auth.login(data,'ip',grants)['required'])
                data['password']='M'
            result=auth.login(data,'ip',grants)
            self.assertEqual(result['page'],'notes')
            self.assertEqual(result['pages'],['notes','volume'])
            self.assertEqual(auth.resolve(result['token'],'volume',grants)['mode'],'view')
            with self.assertRaises(PermissionError):auth.resolve(result['token'],'show',grants)

    def test_resume_profile(self):
        from access import Access
        prefs=dict(monitorMode='fixed',monitor='M',controlMode='fixed',control='C')
        auth=Access(prefs)
        grants={'notes':dict(mode='view',token='N'),'time':dict(mode='view',token='T')}
        for role,password in [('monitor','M'),('control','C')]:
            data=dict(role=role,page='notes',switch=True)
            token=auth.login(dict(data,password=password),'ip',grants)['token']
            data['resume']=token
            self.assertEqual(auth.login(data,'ip',grants)['token'],token)
            self.assertTrue(Access(prefs).login(data,'ip',grants)['required'])
            other='monitor' if role=='control' else 'control'
            self.assertTrue(auth.login(dict(data,role=other),'ip',grants)['required'])
        data=dict(role='monitor',page='notes',link='N')
        data['resume']=auth.login(dict(data,password='M'),'ip',grants)['token']
        self.assertEqual(auth.login(data,'ip',grants)['pages'],['notes'])
        self.assertTrue(auth.login(dict(data,link=''),'ip',grants)['required'])
        del grants['notes']
        self.assertIn('error',auth.login(data,'ip',grants))

    def test_monitor_link_with_password(self):
        from access import Access
        auth=Access(dict(monitorMode='fixed',monitor='M',controlMode='fixed',control='C'))
        grants={'show':dict(mode='edit',token='S'),'notes':dict(mode='view',token='N')}
        def login(**data):return auth.login(data,'ip',grants)
        for page,link in [('show','S'),('notes','N')]:
            result=login(role='monitor',page=page,link=link)
            self.assertEqual(result['pages'],[page])
            rights=auth.resolve(result['token'],page,grants)
            self.assertEqual(rights['mode'],'view')
            self.assertFalse(rights['full'])
            other='notes' if page=='show' else 'show'
            with self.assertRaises(PermissionError):auth.resolve(result['token'],other,grants)
            self.assertIn('error',login(role='monitor',page=other,link=link))
            self.assertTrue(login(role='monitor',page=page)['required'])
        self.assertTrue(login(role='control',page='show',link='S')['required'])
        grants['notes']['token']='new'
        self.assertIn('error',login(role='monitor',page='notes',link='N'))
        with self.assertRaises(PermissionError):auth.resolve(result['token'],'notes',grants)

    def test_show_dropdown(self):
        from access import Access
        auth=Access({})
        grants={'notes':dict(mode='view',token='N')}
        previous=None
        for mode in ('view','edit','off'):
            if mode=='off':del grants['show']
            else:
                grants['show']=dict(mode='view' if mode=='view' else 'edit',token=mode,
                                    guest='invite-'+mode)
            if previous:
                with self.assertRaises(PermissionError):auth.resolve(previous,'show',grants)
                self.assertIn('error',auth.login(data,'ip',grants))
            if mode=='off':break
            data=dict(role='monitor' if mode=='view' else 'guest',page='show',
                      link=mode if mode=='view' else 'invite-'+mode)
            previous=auth.login(data,'ip',grants)['token']
            rights=auth.resolve(previous,'show',grants)
            self.assertEqual(rights['pages'],['show'])
            self.assertFalse(rights['full'])
            self.assertEqual(rights['mode'],grants['show']['mode'])
            with self.assertRaises(PermissionError):auth.resolve(previous,'notes',grants)

    def test_direct_links(self):
        from access import Access
        auth=Access(dict(monitorMode='off',controlMode='fixed',control='C'))
        grants={'notes':dict(mode='view',token='N'),'volume':dict(mode='edit',token='V')}
        def login(**data):return auth.login(data,'ip',grants)
        notes=login(role='monitor',page='notes',link='N')
        self.assertEqual(notes['page'],'notes')
        self.assertEqual(notes['pages'],['notes'])
        self.assertEqual(auth.resolve(notes['token'],'notes',grants)['mode'],'view')
        self.assertTrue(login(role='control',page='volume',link='V')['required'])
        grants['notes']['token']='new'
        self.assertIn('error',login(role='monitor',page='notes',link='N'))
        with self.assertRaises(PermissionError):auth.resolve(notes['token'],'notes',grants)

    def test_modes(self):
        with tempfile.TemporaryDirectory(dir='/tmp') as tmp:
            base=Path(tmp)/'Tools/Remote'
            base.mkdir(parents=True)
            scripts=base.parent/'Shared'
            scripts.mkdir()
            shutil.copy(Path(__file__).resolve().parents[2]/'Shared/ShowControl.py',scripts)
            for name in ['remote','engine.py','remoto.py','meters.py','access.py','login.html','index.html']:
                name=Path('Web' if name.endswith('.html') else 'Engine' if name.endswith('.py') else '.')/name
                (base/name).parent.mkdir(exist_ok=True)
                dest=base/name
                shutil.copy(Path(__file__).resolve().parents[1]/name,dest)
            (base/'Engine/consulta.py').write_text("def ask(path):return dict(data=[dict(uniqueID='test')])")
            def cli(*args):
                return subprocess.check_output([str(base/'remote'),*args,'--no-open'],env=dict(os.environ,HOME=tmp),text=True)
            for port in ('0','65536','abc'):
                with self.assertRaises(subprocess.CalledProcessError):cli('config','--port',port)
            config=json.loads(cli('config','--host','127.0.0.1','--port','59795','--backup-port','59001'))
            self.assertEqual(config['backup_port'],59001)
            root=Path(tmp)/'Library/Application Support/QLab Remote'
            codes=root/'active-access.json'
            try:
                for mode in ['fixed','auto','off']:
                    (root/'access.json').write_text(json.dumps(dict(controlMode=mode,monitorMode=mode,control='Test-Control',monitor='Test-Monitor')))
                    pair=[]
                    for _ in range(2):
                        cli('restart')
                        url=json.loads((root/'session.json').read_text())['url']
                        base_url=url
                        self.assertNotIn('#',url)
                        self.assertIn(':59795/',base_url)
                        def post(path,**data):
                            req=urllib.request.Request(base_url+path,json.dumps(data).encode(),{'X-Remote':'login'})
                            with urllib.request.urlopen(req,timeout=3) as response:return json.load(response)
                        for invalid in ('login/monitor','unknown','login/notes/extra'):
                            with urllib.request.urlopen(base_url+invalid) as response:
                                self.assertEqual(response.url,base_url+'login')
                        from test_engine import network
                        network(root,page='show',mode='off',epoch=network(root)['epoch'])
                        from access import PAGES
                        result=post('login',role='control')
                        if mode=='off':self.assertEqual(result['pages'],list(PAGES))
                        else:self.assertTrue(result['required'])
                        network(root,page='show',mode='edit',epoch=network(root)['epoch'])
                        for role,code in json.loads(codes.read_text()).items():
                            with urllib.request.urlopen(base_url+role) as response:self.assertIn(b'QLab Remote',response.read())
                            if code:
                                self.assertIn('error',post('login',role=role,password='wrong'))
                                self.assertIn('token',post('login',role=role,password=code))
                            else:self.assertIn('token',post('login',role=role))
                        pair.append(json.loads(codes.read_text()))
                        self.assertEqual(codes.stat().st_mode & 0o777,0o600)
                        self.assertEqual(cli('health').count('HTTP median'),1)
                        for value in pair[-1].values():
                            if value:self.assertNotIn(value,(root/'engine.log').read_text())
                    for key in ('control','monitor'):
                        if mode=='auto':self.assertNotEqual(pair[0][key],pair[1][key])
                        else:self.assertEqual(pair[0][key],pair[1][key])
                        if mode=='off':self.assertEqual(pair[0][key],'')
                        if mode=='fixed':self.assertEqual(pair[0][key],'Test-'+key.title())
            finally:cli('stop')
            self.assertFalse(codes.exists())
if __name__=='__main__':unittest.main()
