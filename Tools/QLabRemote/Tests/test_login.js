const assert=require('node:assert/strict')
const vm=require('node:vm')
const source=require('node:fs').readFileSync('Web/login.html','utf8').split('<script>')[1].split('</script>')[0]

async function visit(pathname,reply,store=new Map(),hash=''){
 const el={hidden:true,parentNode:{hidden:true},focus(){},querySelector:()=>el,append(){},replaceChildren(){}}
 let request,target
 await vm.runInNewContext(source,{
  window:{},document:{querySelector:()=>el,createElement:()=>({})},
  location:{pathname,hash,replace:url=>target=url},history:{replaceState(){}},
  sessionStorage:{getItem:k=>store.get(k),setItem:(k,v)=>store.set(k,v),removeItem:k=>store.delete(k)},
  fetch:async(url,opts)=>{request=JSON.parse(opts.body);return {json:async()=>reply}}
 })
 return {request,target,el}
}
async function run(){
 const store=new Map()
 for(const role of ['monitor','control']){
  const locked=await visit('/'+role,{required:true})
  assert.equal(locked.target,undefined)
  assert.equal(locked.el.parentNode.hidden,false)
  const response={role,token:role+'Session',pages:['show','notes'],page:'show'}
  const open=await visit('/'+role,response,store)
  assert.equal(open.request.role,role)
  assert.equal(open.request.resume,undefined)
  assert.equal(open.target,'/show')
  const reload=await visit('/'+role+'/notes',{...response,page:'notes'},store)
  assert.equal(reload.request.resume,response.token)
  assert.equal(reload.request.page,'notes')
  assert.equal(reload.target,'/notes')
 }
 const invite={role:'monitor',token:'single',pages:['notes'],page:'notes'}
 const link=await visit('/monitor/notes',invite,store,'#invitation')
 assert.equal(link.request.link,'invitation')
 const again=await visit('/monitor/notes',invite,store)
 assert.equal(again.request.scoped,true)
 assert.equal(again.request.resume,'single')
 assert.equal(store.get('remote.profile.monitor'),'monitorSession')
 const login=await visit('/login',{openRoles:['monitor','control']},store)
 assert.equal(login.request.role,'auto')
 assert.equal(login.target,undefined)
 console.log('Login routes OK')
}
run().catch(e=>{console.error(e);process.exitCode=1})
