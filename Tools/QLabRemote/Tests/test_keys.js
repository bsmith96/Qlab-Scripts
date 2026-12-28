const assert=require('node:assert/strict'),vm=require('node:vm')
const html=require('node:fs').readFileSync(__dirname+'/../Web/index.html','utf8')
const code=html.slice(html.indexOf('const lockLabels='),html.indexOf("for(const b of document.querySelectorAll('nav button'))b.onclick"))
let keydown,timer,requests=[]
const elements={editor:{open:false},picker:{open:false},question:{open:false},lockHelp:{open:false},settings:{open:false},lock:{setPointerCapture(){},getBoundingClientRect(){return {left:5,right:45,top:5,bottom:45}},classList:{remove(){},add(){}},blur(){}},lists:{value:'L'},rows:{children:['A','B','C'].map(id=>({dataset:{id}}))},go:{}}
const env={pendingLevels:new Map(),pulse(){},canEdit(){return false},resetSeek(){},panic(){requests.push(['panic'])},document:{addEventListener:(k,f)=>keydown=f},window:{addEventListener(){}},$:id=>elements[id],sessionStorage:{setItem(){}},key:'key',armed:false,busy:false,tab:'show',state:{list:'L',selected:['B'],head:'A'},controls(){},update:(...a)=>requests.push(a),setTimeout:f=>timer=f,clearTimeout(){timer=null}}
vm.runInNewContext(code,env)
function hit(key,repeat=false,shiftKey=false){keydown({key,repeat,shiftKey,target:{closest:()=>false},preventDefault(){}})}
for(const [clientX,clientY] of [[4,10],[45,20],[20,4],[15,45]]){
 elements.lock.onpointerdown({button:0,pointerId:7})
 assert.ok(timer)
 elements.lock.onpointermove({pointerId:7,clientX,clientY})
 assert.equal(timer,null)
 assert.equal(env.armed,false)
}
hit(' ');env.pressLock();env.cancelHold();assert.equal(env.armed,false)
env.pressLock();timer();hit(' ',false,true);assert.equal(requests.length,0)
env.state.undo={id:'U'}
hit(' ',false,true);hit(' ',true,true);assert.equal(requests.length,1);assert.equal(requests.pop()[0],'undo')
hit(' ');hit(' ',true);hit('ArrowDown');hit('ArrowUp');hit('=');hit('-');hit('Escape');elements.settings.open=true;hit('Escape');elements.settings.open=false
env.pressLock();hit(' ')
assert.deepEqual(requests.map(a=>a.filter(Boolean)),[['go'],['move','C'],['move','A'],['next'],['previous'],['panic']])
vm.runInNewContext("blocked.delete('panic')",env)
hit('Escape');assert.equal(requests.length,6)
assert(env.permits('panic'));assert(!env.permits('go'))
vm.runInNewContext("blocked.delete('keys');blocked.delete('playhead')",env)
hit('Escape');hit('ArrowDown');hit('=');hit(' ')
assert.deepEqual(requests.slice(6).map(a=>a.filter(Boolean)),[['panic'],['next']])
env.state.readOnly=true;assert(!env.permits('panic'))
env.state.readOnly=false;env.state.peer=true;assert(!env.permits('next'))
console.log('Atalhos e bloqueio OK')
