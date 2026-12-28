import Cocoa
import WebKit
// swift TestLayout.swift • isolated fixtures, no QLab connection
let app=NSApplication.shared
let config=WKWebViewConfiguration();config.websiteDataStore = .nonPersistent()
let view=WKWebView(frame:NSRect(x:0,y:0,width:1200,height:780),configuration:config)
let data=try String(contentsOfFile:"Web/index.html",encoding:.utf8)
let mock="""
<script>
window.errors=[];sessionStorage.setItem('remoteSession','demo');sessionStorage.setItem('remotePages',JSON.stringify(['show','notes','time','projection','volume','ab']))
Object.defineProperty(document,'hidden',{value:false})
window.onerror=e=>errors.push(String(e))
window.addEventListener('unhandledrejection',e=>errors.push(String(e.reason)))
const sample=Array.from({length:80},(_,i)=>({id:'Q'+i,depth:i===1?1:0,group:i===0,type:i?'Audio':'Group',name:'Demo '+i,num:String(i),duration:60,preWait:2,postWait:3,continueMode:1,armed:true}))
window.edits=[];window.calls=[];window.confirm=()=>{errors.push("confirmação inesperada");return false}
window.fetch=async(url,opt)=>{
 const d=JSON.parse(opt.body||'{}');calls.push(d)
 if(d.meshEdit){
  if(d.toggle)return {ok:true,json:async()=>({value:d.enabled})}
  const value=d.coordinates||d.old.map((p,i)=>d.vertex===null||i===d.vertex?p.map((n,k)=>n+d.delta[k]):p)
  window.stages[0].regions[0].meshSubregions[0].controlPoints=value.map(([x,y])=>({outputPoint:{x,y}}))
  return {ok:true,json:async()=>({value})}
 }
 if(d.tab==='messages')throw Error('Unexpected script dialog request')
 if(d.action==='edit'){edits.push(d);return {ok:true,json:async()=>({value:d.value??(d.field==='name'?'Demo':1)})}}
 return {ok:true,json:async()=>({shortcutVersion:1,selected:['Q1'],note:'<b>Texto</b>',wave:{id:'Q1',name:'Demo',elapsed:51,length:60,peaks:[1,120,5]},workspace:'Demo',canEditCues:true,epoch:'demo',head:'Q0',list:'L',items:[['W','Demo']],current:'W',grants:{},stages:window.stages||[],active:[{id:'Q1',name:'Audio',num:'1',elapsed:51,duration:60,paused:true,preWaitElapsed:2,postWaitElapsed:0}],messages:[],lists:[['L','Lista']],rows:sample,outputs:[0,0,null],input:1,inputs:12,routes:[0,-60,null],patch:'P',patches:[['P','OUT 1-2']],level:'-6000000'})}}
</script>
"""
view.loadHTMLString(data.replacingOccurrences(of:"<script>",with:mock+"<script>"),baseURL:URL(string:"http://127.0.0.1:58955/show"))
let tests=[
"""
window.verify=(ok,msg)=>{if(!ok)errors.push(msg)}
window.rect=id=>document.getElementById(id).getBoundingClientRect()
window.checkPageGaps=()=>{
 const main=document.querySelector('main'),bottom=rect('pages').bottom
 const reference=main.getBoundingClientRect().top-bottom
 main.hidden=true
 for(const id of ['notes','timing','projection','volume','ab']){
  $(id).hidden=false
  const gap=rect(id).top-rect('pages').bottom
  verify(Math.abs(gap-reference)<1,id+' margem '+gap+' vs Show '+reference)
  $(id).hidden=true
 }
 main.hidden=false
}
checkPageGaps()
window.checkSettings=()=>{verify(rect('closeSettings').bottom<=rect('settingsBody').top,'Close sobreposto');verify(rect('closeSettings').right<=rect('settings').right,'Close cortado')}
verify($('rows').children.length===80,'lista incompleta '+$('msg').textContent)
verify(document.querySelectorAll('[data-tab]:not([hidden])').length===6,'abas Control')
showPages(['show','notes'])
verify(document.querySelectorAll('[data-tab]:not([hidden])').length===2,'abas Monitor')
showPages(['show','notes','time','projection','volume','ab'])
for(const col of columnHeader.querySelectorAll('.resizeCol')){
 const start=col.offsetWidth
 const handle=col.querySelector('.colHandle')
 const x=col.nextElementSibling.getBoundingClientRect().left
 const y=col.getBoundingClientRect().top+col.offsetHeight/2
 for(const offset of [-4,0,4])verify(document.elementFromPoint(x+offset,y)===handle,'alvo '+col.dataset.width+' '+offset)
 handle.setPointerCapture=()=>{}
 handle.onpointerdown({altKey:true,button:0,clientX:x,preventDefault(){}})
 handle.onpointermove({clientX:x-20});handle.onlostpointercapture()
 verify(Math.abs(start-col.offsetWidth-20)<2,'ajuste '+col.dataset.width)
 const edge=col.nextElementSibling
 const cell=$('rows').firstElementChild.children[col.dataset.width==='number'?2:3]
 verify(Math.abs(edge.getBoundingClientRect().left-cell.getBoundingClientRect().left)<1,'divisória '+col.dataset.width)
 handle.ondblclick({altKey:true})
}
verify(getComputedStyle(columnHeader.children[2]).paddingLeft===getComputedStyle($('rows').firstElementChild.children[2]).paddingLeft,'recuo CUE')
verify($('lists').options[0].text==='Follow QLab Selection','menu seleção')
$('lists').value='@selection'
verify(currentList()==='L','lista resolvida')
pinList()
verify($('lists').value==='L','fixar lista')
verify($('rows').scrollHeight>$('rows').clientHeight,'scroll')
$('rows').querySelector('.fold').click()
verify($('rows').children.length===79,'fechar grupo')
$('rows').querySelector('.fold').click()
verify($('rows').children.length===80,'abrir grupo')
verify($('rows').querySelector('.start').parentElement=== $('rows').children[0].children[2],'moldura fora de CUE')
verify($('rows').children[1].querySelector('.end'),'fim do grupo')
verify($('follow').hidden,'follow administrativo')
$('status').click()
verify(!$('picker')&&!$('settings').open,'sem administração web')
verify(document.querySelectorAll('.counter').length===3,'contadores')
const buttons=document.querySelectorAll('.counter'),cells=$('rows').children[1].children
verify(cells[4].textContent===stamp(51),'decorrido')
buttons[1].click()
verify(cells[4].textContent===stamp(9),'restante')
buttons[1].click()
verify(cells[4].textContent===stamp(51),'volta ao decorrido')
buttons[0].click();buttons[2].click()
verify(cells[3].textContent===stamp(0)&&cells[5].textContent===stamp(0),'esperas')
window.metrics=[rect('rows').height,rect('lists').height,document.querySelector('[data-tab=show]').offsetHeight]
$('plus').click()
verify(JSON.stringify(metrics)===JSON.stringify([rect('rows').height,rect('lists').height,document.querySelector('[data-tab=show]').offsetHeight]),'zoom move layout '+metrics+' '+[rect('rows').height,rect('lists').height,document.querySelector('[data-tab=show]').offsetHeight])
window.anchor=[rect('status').left,document.querySelector('header').getBoundingClientRect().top]
$('compact').click();checkPageGaps()
verify(anchor[0]===rect('status').left&&anchor[1]===document.querySelector('header').getBoundingClientRect().top,'posição compacto')
state.canEditCues=false;state.readOnly=true;controls()
verify(!$('follow').hidden,'follow ausente')
$('rows').children[1].click()
verify(preview==='Q1'&&!follow&&state.head==='Q0','prévia local')
$('follow').click()
verify(!preview&&follow,'retomar')
state.canEditCues=true;state.readOnly=false;controls()
verify(rect('lists').bottom<=rect('standby').top,'lista lateral')
verify($('tools').parentElement.id==='sidebar','barra lateral')
verify($('pages').parentElement.tagName==='HEADER','abas compactas')
const grid=$('rows')
grid.classList.add('cartGrid')
grid.style.gridTemplateColumns='repeat(8,110px)'
grid.style.gridTemplateRows='repeat(10,var(--padHeight,84px))'
verify(grid.children[1].offsetHeight===74,'altura do Cart '+grid.children[1].offsetHeight)
verify(grid.children[1].children[2].offsetHeight>=15,'nome do Cart cortado')
grid.classList.remove('cartGrid')
grid.style.gridTemplateColumns=grid.style.gridTemplateRows=''
verify(getComputedStyle($('peaks')).outlineStyle==='none','contorno waveform')
verify($('showNote').querySelector('b')?.textContent==='Texto','nota')
verify($('peaks').dataset.cue==='Q1','waveform')
verify(rect('peaks').height>10,'compacto sem waveform')
$('waveCard').classList.add('custom')
$('waveCard').style.height='98px'
verify(rect('peaks').height>10,'waveform redimensionada sem altura')
setWaveView(26.9,.5,.5)
verify(waveCanvas.width===Math.round(waveCanvas.clientWidth*devicePixelRatio),'resolução da waveform')
verify(waveCanvas.getContext('2d').getImageData(Math.floor(waveCanvas.width/2),Math.floor(waveCanvas.height/2),1,1).data[3]>0,'waveform vazia no zoom')
$('waveFit').click()
{
 const box=rect('peaks'), x=Math.round(box.left+box.width*.35), before=waveRatio(x)
 waveCanvas.dispatchEvent(new WheelEvent('wheel',{clientX:x,deltaY:-250,cancelable:true}))
 verify(waveView.zoom>1&&!$('waveFit').hidden,'zoom waveform')
 verify(Math.abs(before-waveRatio(x))<.001,'âncora do zoom')
 verify(waveRatio(box.right)<1,'seek ampliado')
 $('waveFit').click()
 verify(waveView.zoom===1&&waveView.left===0,'fit waveform')
}
$('gear').click()
""",
"checkSettings();verify(!$('setupPanel')&&!$('adminMenu'),'sem painel administrativo')",
"checkSettings();$('settings').close();document.querySelector('[data-tab=volume]').click()",
"verify($('db').textContent==='-6.0 dB','Volume');verify($('mixer').children.length===4&&$('mixer').lastElementChild.querySelector('input').disabled,'saídas');paintPeaks([1,0.5,null]);const bars=document.querySelectorAll('.vu');verify(bars.length===3&&bars[0].style.getPropertyValue('--cut')==='0%'&&bars[1].getAttribute('aria-label')==='-6.0 dBFS'&&bars[2].classList.contains('off'),'VU');$('gear').click()",
"checkSettings();$('settings').close();document.querySelector('[data-tab=show]').click()",
"setLock(true);$('editEnable').checked=true;window.hitKey=(key,code='',altKey=false)=>document.body.dispatchEvent(new KeyboardEvent('keydown',{key,code,altKey,bubbles:true,cancelable:true}));hitKey('v')",
"verify(calls.filter(x=>x.action).at(-1)?.action==='preview','preview');hitKey(' ','Space',true)",
"verify(calls.filter(x=>x.action).at(-1)?.action==='auditionGo','auditionGo');hitKey('√','KeyV',true)",
"verify(calls.filter(x=>x.action).at(-1)?.action==='auditionPreview','auditionPreview');hitKey('s')",
"verify(calls.filter(x=>x.action).at(-1)?.action==='panicSelected','panicSelected');hitKey('p')",
"verify(calls.filter(x=>x.action).at(-1)?.action==='togglePause','togglePause');hitKey('[')",
"verify(calls.filter(x=>x.action).at(-1)?.action==='pauseAll','pauseAll');hitKey(']')",
"verify(calls.filter(x=>x.action).at(-1)?.action==='resumeAll','resumeAll');hitKey('n')",
"verify(edits.at(-1)?.field==='number','number');$('editor').close();hitKey('o')",
"verify(edits.at(-1)?.field==='notes','notes');$('editor').close();hitKey('t')",
"verify(edits.at(-1)?.field==='target','target');$('editor').close();hitKey('†', 'KeyT',true)",
"verify(edits.at(-1)?.field==='targetMode','targetMode');$('editor').close();hitKey('f')",
"verify(edits.at(-1)?.field==='flagged','flagged');$('editor').close()",
"setLock(true);$('editEnable').checked=true;window.press=key=>document.body.dispatchEvent(new KeyboardEvent('keydown',{key,bubbles:true}));press('q')",
"verify($('editor').open&&edits.at(-1).field==='name','Q');$('editor').close();press('e')",
"verify($('editor').open&&edits.at(-1).field==='preWait','E');$('editor').close();press('d')",
"verify($('editor').open&&edits.at(-1).field==='duration','D');$('editor').close();press('w')",
"verify($('editor').open&&edits.at(-1).field==='postWait','W');$('editor').close();press('c')",
"verify(edits.at(-1).field==='continueMode'&&edits.at(-1).value===2,'C');document.querySelector('[data-tab=volume]').click()",
"verify(dbText(-120)==='−∞ dB','infinito');window.f=$('mixer').querySelector('input');verify(faderDB(1)===12&&faderPosition(0)===.75&&[-120,-60,-24,-12,-6,0,12].every(d=>Math.abs(faderDB(faderPosition(d))-d)<.001),'curva de ganho');f.value=10000;f.oninput();f.parentElement.dispatchEvent(new MouseEvent('dblclick',{bubbles:true}))",
"verify(calls.filter(x=>x.level!=null).map(x=>x.level).join(',')==='12,0','fila e duplo clique');window.rail=f.parentElement;rail.setPointerCapture=()=>{};rail.onpointerdown({pointerId:1,isPrimary:true,button:0,altKey:true,clientY:100,preventDefault(){}});rail.onpointermove({pointerId:1,clientY:60});rail.onlostpointercapture()",
"verify(calls.filter(x=>x.level!=null).at(-1).level===-5,'Option nudge');document.querySelector('[data-tab=show]').click()",
"state.cart=true;controls();verify($('go').hidden,'GO em Cart');setLock(false);$('rows').children[1].click();verify(!calls.some(x=>x.action==='startCart'),'Cart bloqueado')",
"state.cart=true;setLock(true);$('rows').children[1].click()",
"verify(calls.filter(x=>x.action==='startCart'&&x.target==='Q1').length===1,'Cart direto');verify($('recent').children.length===1,'histórico Cart');$('warning').value=10;paintWaits([{name:'Wait',duration:20,elapsed:12},{name:'Paused',duration:20,elapsed:15,paused:true}],0);verify($('waits').firstChild.classList.contains('ending')&&!$('waits').lastChild.classList.contains('ending'),'alarme Wait');$('warning').value=0;paintWaits([{name:'Wait',duration:20,elapsed:12}],0);verify(!$('waits').querySelector('.ending'),'alarme desligado')",
"const meshPoints=[[592,442],[2255,442],[592,1522],[2255,1522]].map(([x,y])=>({outputPoint:{x,y}}));projection({stages:[{name:'Stage',uniqueID:'S',regions:[{name:'A',uniqueID:'A',controlPoints:[{outputPoint:{x:0,y:0}}],meshSubregions:[{controlPoints:meshPoints},{controlPoints:[[20,30]]}]}]}]});verify($('surface').options.length===2&&$('mesh').querySelectorAll('button').length===4,'sub-regiões');meshPoints.forEach(({outputPoint:p},i)=>{selectPoint(i);verify($('coords').textContent.endsWith(p.x+' / '+p.y),'coordenada '+i)});$('surface').selectedIndex=1;$('surface').onchange();verify($('coords').textContent.endsWith('20 / 30')&&getSurface().sub===1,'segunda região')",
"window.stages=[{name:'Stage',width:1920,height:1080,uniqueID:'S',regions:[{name:'A',uniqueID:'A',controlPoints:[[0,0],[1920,1080]],meshSubregions:[{controlPoints:[[10,10],[900,10],[10,700],[900,700]]}]}]}];document.querySelector('[data-tab=projection]').click()",
"setLock(true);$('surface').selectedIndex=0;$('surface').onchange();$('whole').click();document.body.dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowRight',bubbles:true}))",
"document.body.dispatchEvent(new KeyboardEvent('keyup',{key:'ArrowRight',bubbles:true}));verify(calls.filter(c=>c.meshEdit&&c.vertex===null).length>=2,'repetição '+JSON.stringify([tab,armed,projectBusy,calls.filter(c=>c.meshEdit),$('mapStatus').textContent]));window.countMoves=calls.filter(c=>c.meshEdit).length",
"verify(!motion&&calls.filter(c=>c.meshEdit).length===countMoves,'parar');const pt=$('mesh').querySelector('button');pt.setPointerCapture=()=>{};pt.onpointerdown({button:0,isPrimary:true,currentTarget:pt,pointerId:2,clientX:0,clientY:0,preventDefault(){}});pt.onpointermove({pointerId:2,clientX:10,clientY:4});pt.onlostpointercapture()",
"verify(calls.filter(c=>c.meshEdit).at(-1).vertex===0,'arraste');setLock(false);verify(!beginMotion(null),'bloqueio')",
"const route={uniqueID:'out',naturalSize:{width:3024,height:1964}};window.stages[0].regions[0].route=route;window.stages.push({...stages[0],name:'Teste',uniqueID:'S2'});projection({stages});$('allRoutes').click();verify($('mesh').querySelectorAll('polygon').length===2&&getSurface().frame.w===3024,'output');window.scale0=getSurface().scale;magnify(2);verify(getSurface().scale===2*scale0,'zoom');resetCamera();repaint();setLock(true);$('fitShape').click()",
"verify(JSON.stringify(calls.filter(c=>c.coordinates).at(-1)?.coordinates)==='[[0,0],[3024,0],[0,1964],[3024,1964]]','maximizar');verify([...$('mapLayer').options].slice(0,4).map(o=>o.text).join(',')==='Top,Bottom,1,2'&&$('mapLayer').lastChild.text==='999','camadas');const last=getSurface().points[3];last.outputPoint={x:1200,y:700};$('mesh').querySelectorAll('button')[3].ondblclick({altKey:true})",
"verify(calls.filter(c=>c.meshEdit).at(-1).vertex===3&&JSON.stringify(getSurface().points.map(pairXY))==='[[0,0],[3024,0],[0,1964],[3024,1964]]','restaurar quarto canto')"

]
func test(_ i:Int){
 if i==tests.count {print("Layout OK");exit(0)}
 if i==2 {view.setFrameSize(NSSize(width:768,height:640))}
 if i==4 {view.setFrameSize(NSSize(width:390,height:760))}
 DispatchQueue.main.asyncAfter(deadline:.now()+0.55){
  view.evaluateJavaScript(tests[i]+";errors"){v,e in
   guard e==nil, let errors=v as? [String],errors.isEmpty else {print(i,v ?? "nil",e?.localizedDescription ?? "");exit(1)}
   test(i+1)
  }
 }
}
test(0)
DispatchQueue.main.asyncAfter(deadline:.now()+50){exit(1)}
app.run()
