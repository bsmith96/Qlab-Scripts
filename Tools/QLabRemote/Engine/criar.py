import json
tabs=[]
mint='#52e3b2'
blue='#80c5ff'
amber='#ffc381'
def tab(id,label):
 global widgets
 widgets=[]
 tabs.append(dict(type='tab',id=id,label=label,widgets=widgets,colorBg='#101821',layout='default'))
def widget(id,x,y,w,h,label='',color='#edf4ff',size=17,button=False):
 a=dict(type='button' if button else 'text',id=id,left=f'{x}%',top=f'{y}%',width=f'{w}%',height=f'{h}%',colorText=color,colorWidget='#203144',colorFill=color,css='font-size: %dpx; border-radius: 9px; font-weight: 600;'%size,address='/ipad/'+id)
 if button:a.update(label=label,mode='tap',target=['127.0.0.1:53921'],alphaFillOff=.14)
 else:a.update(value=label,default=label,bypass=True,interaction=False)
 widgets.append(a)
def btn(*a):widget(*a,button=True)
def var(id,script=''):
 widgets.append(dict(type='variable',id=id,address='/ipad/'+id,bypass=True,onValue=script))
def panel(id,x,y,w,h,source):
 widgets.append(dict(type='panel',id=id,left=f'{x}%',top=f'{y}%',width=f'{w}%',height=f'{h}%',scroll=True,contain=False,bypass=True,innerPadding=False,colorBg='#101821',widgets=source))
def dynamic(key,x,y,w,h):
 var(key+'data')
 source="""JS{
 let v=@{KEYdata}
 if(typeof v!=='string'||v[0]!=='~')return []
 const data=JSON.parse(v.slice(1)), kind='KEY'
 let i=$,a=data[i];if(!a)return {}
 let cart=kind==='pads',cue=kind==='cues',read=kind==='live'||!a[0]
 let width=cart?100/a[5]:100
 let title=a[1]
 let item={type:'button',id:kind+'_'+a[0]+'_'+i,
 left:cart?((a[4]-1)*width)+'%':0,top:cart?(a[3]-1)*88:i*54,
 width:width+'%',height:cart?86:52,mode:'tap',click:true,wrap:'soft',
 label:title,value:'',interaction:!read,bypass:read,
 target:['127.0.0.1:53921'],ignoreDefaults:true,address:'/ipad/'+kind+'/'+a[0],
 colorWidget:'#1b2939',colorText:'#f2f6fb',colorFill:a[2],alphaFillOff:cart ? 0.44 : 0.12,
 css:':host {font-size:'+(cart?13:16)+'px;border-radius:7px;} label {line-height:1.18;'+(cart?'':'justify-content:flex-start!important;text-align:left!important;padding-left:14px;')+'}'}
 if(cue){
 item.id='cue_'+a[0]
 item.alphaFillOff='JS_{return @_{head}==="'+a[0]+'"?0.82:0.1}'
 item.colorFill='JS_{return @_{head}==="'+a[0]+'"? "#1767ae":"'+a[2]+'"}'
 }
 return item
}"""
 widgets.append(dict(type='matrix',id=key,left=f'{x}%',top=f'{y}%',width=f'{w}%',height=f'{h}%',layout='default',scroll=True,contain=False,widgetType='button',quantity="JS{let s=@{"+key+"data};return typeof s==='string'&&s[0]==='~'?JSON.parse(s.slice(1)).length:0}",props=source.replace('KEY',key),bypass=True,colorBg='#101821'))
tab('show','SHOW')
var('head',"""if(value && value!=='none' && locals.last!==value){locals.last=value;setTimeout('center',()=>scrollIntoView('cue_'+value,{block:'nearest'}),180)}""")
widget('workspace',1,1,39,9,'QLAB',blue,16)
btn('listprev',41,1,7,9,'‹',blue,29)
widget('listname',48,1,20,9,'CUE LIST',blue,15)
btn('listnext',68,1,7,9,'›',blue,29)
widget('count',76,1,23,9,'ACTIVE',mint,15)
dynamic('cues',1,11,74,65)
widget('notetitle',1,77,74,6,'NOTES',blue,14)
panel('notesArea',1,83,74,16,[dict(type='text',id='notes',address='/ipad/notes',bypass=True,width='100%',top=0,left=0,height='100%',align='left top',wrap='soft',css=':host {font-size:16px;} label {display:block!important;overflow-y:auto!important;white-space:pre-wrap!important;line-height:1.3;padding:8px 14px;touch-action:pan-y;user-select:text;}',interaction=True)])
btn('previous',76,11,23,15,'▲',blue,26)
btn('next',76,27,23,15,'▼',blue,26)
btn('undo',76,44,23,15,'UNDO GO',amber,20)
btn('go',76,61,23,38,'GO',mint,48)
widgets[-1].update(alphaFillOff=.42)
tab('active','ACTIVE CUES')
widget('activeTitle',1,1,98,9,'ACTIVE',mint)
dynamic('live',1,11,98,88)
tab('cart','SCRIPT CART')
btn('cartprev',1,1,9,9,'‹',blue,26)
widget('cartname',11,1,78,9,'SCRIPT CART',amber,16)
btn('cartnext',90,1,9,9,'›',blue,26)
dynamic('pads',1,11,98,88)
tab('projection','PROJECTORS')
widget('stage',2,2,96,9,'VIDEO   /   WAITING',blue)
widget('region',2,12,96,8,'—')
for i,l in enumerate(['TOP LEFT','TOP RIGHT','BOTTOM LEFT','BOTTOM RIGHT']):
 btn('corner'+str(i),2+(i%2)*25,23+(i//2)*28,24,26,l,blue,16)
widget('pos',53,23,45,11,'SELECT A CORNER',mint)
for id,x,y,l in [('up',68,36,'▲'),('left',53,50,'◀'),('right',83,50,'▶'),('down',68,64,'▼'),('step',68,50,'1 / 10 px')]:btn(id,x,y,15,13,l,blue,17)
btn('cycle',2,81,24,17,'NEXT REGION',blue,15)
btn('grid',27,81,24,17,'GRID',blue,17)
btn('edit',53,81,45,17,'LOCK  /  ADJUST',amber,17)
tab('settings','CONFIG')
widget('wsTitle',2,3,58,9,'OPEN WORKSPACES',blue)
dynamic('spaces',2,13,58,83)
widget('touchTitle',62,3,36,9,'LIST TAP',blue)
widget('touchState',62,13,36,12,'—',mint)
btn('locktouch',62,26,36,14,'TOGGLE SELECTION',blue,16)
widget('undoState',62,45,36,12,'SCRIPT CART',amber,14)
widget('help1',62,60,36,10,'Cart  ·  double-tap to run',blue,14)
widget('help2',62,71,36,10,'GO and arrows always available',blue,14)
widget('help3',62,82,36,10,'Shared settings',blue,14)
for t in tabs:
 for a in t['widgets']:
  if a['type']=='button':a.update(ignoreDefaults=True,click=True)
json.dump(dict(createdWith='Open Stage Control',version='1.30.4',type='session',content=dict(type='root',id='root',tabs=tabs,css='font-size: 17px;',colorBg='#101821')),open('QLab-iPad.json','w'),ensure_ascii=False,indent=2)
