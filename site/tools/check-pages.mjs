import {readFileSync,readdirSync,existsSync} from 'node:fs'
const pages=new Map()
for(const file of readdirSync('dist',{recursive:true}).filter(p=>p.endsWith('index.html'))){
 const html=readFileSync('dist/'+file,'utf8')
 pages.set('/Qlab-Scripts/'+file.slice(0,-10),html)
}
const errors=new Set()
for(const [page,html] of pages){
 for(const [,ref] of html.matchAll(/(?:href|src)="([^"]+)"/g)){
  const url=new URL(ref,'https://local'+page)
  if(url.origin!=='https://local')continue
  const path=decodeURIComponent(url.pathname)
  const target=pages.get(path)
  if(!target&&(!path.startsWith('/Qlab-Scripts/')||!existsSync('dist/'+path.slice('/Qlab-Scripts/'.length))))errors.add(page+' → '+path)
  if(target&&url.hash&&!target.includes('id="'+decodeURIComponent(url.hash.slice(1))+'"'))errors.add(page+' → '+path+url.hash)
 }
}
console.log(pages.size+' pages, '+errors.size+' broken links')
for(const error of errors)console.error(error)
if(errors.size)process.exitCode=1
