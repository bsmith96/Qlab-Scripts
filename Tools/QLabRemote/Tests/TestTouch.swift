import Cocoa
import WebKit
let app=NSApplication.shared
let config=WKWebViewConfiguration()
config.websiteDataStore = .nonPersistent()
let view=WKWebView(frame:NSRect(x:0,y:0,width:390,height:844),configuration:config)
let html=try String(contentsOfFile:"Web/index.html",encoding:.utf8)
let fixture=try String(contentsOfFile:"Tests/TestLayout.swift",encoding:.utf8)
let mock=fixture.components(separatedBy:"let mock=\"\"\"")[1].components(separatedBy:"\"\"\"")[0].replacingOccurrences(of:"window.errors=[]",with:"Object.defineProperty(navigator,'maxTouchPoints',{value:5});sessionStorage.setItem('remoteRole','control');window.errors=[]")
view.loadHTMLString(html.replacingOccurrences(of:"<script>",with:mock+"<script>"),baseURL:URL(string:"http://127.0.0.1:58955/show"))
let sizes=[(390,844),(844,390),(768,1024),(1024,768),(360,800),(800,360),(600,900),(1180,820)]
let probe="""
(()=>{
 const box=id=>$(id).getBoundingClientRect(), check=(v,msg)=>{if(!v)errors.push(msg)}
 touchLayout()
 check(location.pathname==='/control/show','profile path '+location.pathname)
 for(const small of [false,true]){
 compact(small)
 state.role='control';state.readOnly=false;setLock(true)
 const go=box('go'),panic=box('panic'),rows=box('rows')
 if(small&&phoneTouch()&&innerHeight>=510)check(go.top===box('previous').top,'compact row')
 check(go.height>=44&&go.bottom<=innerHeight+1&&go.right<=innerWidth+1,'GO')
 check(panic.height>=44&&(panic.right<=go.left||panic.bottom<=go.top),'PANIC')
 check(rows.height>54&&rows.width>260&&$('rows').scrollHeight>rows.height,'list')
 check(box('lists').height>=44&&box('gear').right<=innerWidth,'top')
 check(document.body.scrollWidth<=innerWidth+1,'page overflow')
 check(box('tools').right<=innerWidth&&box('tools').bottom<=innerHeight&&$('tools').parentElement.id==='sidebar','tools')
 check(box('gear').bottom<=rows.top&&box('lists').bottom<=rows.top+50,'header')
 const overlap=(a,b)=>a.width*b.width>0&&a.left<b.right&&a.right>b.left&&a.top<b.bottom&&a.bottom>b.top
 const buttons=['previous','next','undo','panic','go','tools','activity','mode','lock','gear','lists','follow']
 for(let i=0;i<buttons.length;i++)for(let j=0;j<i;j++){
 const a=$(buttons[i]),b=$(buttons[j]);if(!a.contains(b)&&!b.contains(a))check(!overlap(box(a.id),box(b.id)),a.id+' over '+b.id)
 }
 check(box('peaks').height>12,'wave')
 const main=document.querySelector('main'),nav=document.querySelector('nav')
 main.hidden=nav.hidden=$('dock').hidden=$('mobileBar').hidden=true
 $('timing').hidden=false
 clocks(Array.from({length:20},(_,i)=>({id:'t'+i,num:i,name:'Music',elapsed:i,duration:60})))
 const cards=[...$('timers').children]
 check(cards.length>=2&&cards.at(-1).classList.contains('more'),'overflow')
 cards.at(-1).click()
 check($('moreTimers').open&&$('moreTimers').querySelector('p').textContent.length>0,'extra clocks')
 $('moreTimers').close()
 check(cards[0].offsetTop===cards[1].offsetTop,'stack')
 check(cards.every(c=>c.scrollHeight<=c.clientHeight+2&&c.getBoundingClientRect().bottom<=innerHeight),'clocks clipped '+cards[0].scrollHeight+'/'+cards[0].clientHeight)
 $('timing').hidden=true;$('notes').hidden=false
 const oldSize=size;size=70;slot=1
 $('adjacent').dataset.current=''
 drawNotes({notes:[null,{name:'Demo',text:'Demo text '.repeat(24)},null]})
 check(parseFloat($('notesBody').style.fontSize)<=26&&$('notesBody').scrollWidth<=$('notesBody').clientWidth+1,'notes')
 size=oldSize
 $('notes').hidden=true;main.hidden=nav.hidden=$('dock').hidden=false;touchLayout()
 
 if(narrowTouch()){
 setSheet(2);check(box('go').top===go.top,'GO moved');setSheet(1)
 }
 state.readOnly=true;controls()
 check(!box('go').height&&!box('seek').height&&box('follow').height>=44,'monitor')
 state.readOnly=false;controls()
 }
 return [innerWidth,innerHeight,...['rows','activity','tools','peaks','go'].map(id=>[id,...['x','y','width','height'].map(k=>Math.round(box(id)[k]))]),errors]
})()
"""
func run(_ i:Int){
 if i==sizes.count {print("Touch layout OK");exit(0)}
 let (w,h)=sizes[i]
 view.setFrameSize(NSSize(width:w,height:h))
 DispatchQueue.main.asyncAfter(deadline:.now()+0.65){
  view.evaluateJavaScript("JSON.stringify("+probe+")"){v,e in
   print(v ?? "nil",e ?? "")
   guard e==nil,let s=v as? String,s.hasSuffix(",[]]") else{exit(1)}
   run(i+1)
  }
 }
}
run(0)
app.run()
