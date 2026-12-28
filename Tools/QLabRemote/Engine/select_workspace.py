import engine,json,sys,socket
def change(uid):
    if not engine.active():
        engine.save(engine.config,dict(engine.settings(),workspace=uid))
        return
    def post(data):
        with socket.socket(socket.AF_UNIX,socket.SOCK_STREAM) as client:
            client.settimeout(8)
            client.connect(str(engine.root/'rede.sock'))
            client.sendall(json.dumps(dict(data,op='workspace')).encode()+b'\n')
            with client.makefile('rb') as stream:result=json.load(stream)
            if 'error' in result:raise ValueError(result['error'])
            return result
    post(dict(workspace=uid,epoch=post({})['epoch']))
if __name__=='__main__':
    try:change(sys.argv[1])
    except Exception as exc:sys.exit(str(exc))
