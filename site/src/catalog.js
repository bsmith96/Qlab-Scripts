import metadata from './scripts.json' with {type:'json'}
import {readdirSync,readFileSync} from 'node:fs'
export const repo='https://github.com/antoniondc/Qlab-Scripts'
export const groups={'Control':'Controle','Cue':'Cues','Files':'Arquivos','SFX Variations':'Variações de efeitos','Tools':'Ferramentas','View':'Visualização'}
const items=new Map()
for(const version of [5,4]){
  const dir='../Scripts/V'+version
  for(const path of readdirSync(dir,{recursive:true}).sort()){
    if(!path.endsWith('.applescript'))continue
    const source=readFileSync(dir+'/'+path,'utf8')
    const prop=key=>source.match(new RegExp('property +SCRIPT_'+key+' *: *"([^"]+)"','i'))?.[1]
    const title=path.split('/').pop().replace('.applescript','')
    const info=metadata[title]
    const category=info?.group||path.split('/')[0]
    const item=items.get(path)||{title,category,guide:title==='Audio Convert'?'Media-Convert':info?.guide||'Scripts',pt:info?.pt,links:[]}
    item.links.push({version,release:prop('VERSION'),dependencies:source.match(/property +DEPENDENCIES *: *"([^"]+)"/i)?.[1],permissions:source.match(/property +REQUIRES_PERMISSIONS *: *"([^"]+)"/i)?.[1],desc:prop('DESCRIPTION')||(title==='Cue Expiration Monitor'?'Monitor the current list position and target for cues with expiration enabled.':title),url:repo+'/blob/master/Scripts/V'+version+'/'+path.split('/').map(encodeURIComponent).join('/')})
    items.set(path,item)
  }
}
const featured=['Marker Tools','Show Selection','Main Volume','Add Cue','Apply Cue Template','Cue Expiration Control']
const order=x=>featured.includes(x.title)?featured.indexOf(x.title):100
export const scripts=[...items.values()].sort((a,b)=>order(a)-order(b)||a.title.localeCompare(b.title))
for(const script of scripts){
 const shared=scripts.filter(other=>other.guide===script.guide).length>1
 script.slug=shared?script.title.replace(/[^a-zA-Z0-9]+/g,'-'):script.guide
}
