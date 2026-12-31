// Convert an operator's recording and associate the shortcut used in that take.
import {scripts} from '../src/catalog.js'
import {spawnSync} from 'node:child_process'
import {existsSync,mkdirSync,writeFileSync,renameSync,mkdtempSync,rmSync} from 'node:fs'
import {resolve} from 'node:path'
const [slug,input,shortcut,recall]=process.argv.slice(2)
if(!slug){
 for(const s of scripts)console.log(s.slug+'\t'+s.title)
 process.exit(0)
}
const script=scripts.find(s=>s.slug===slug)
if(!script||!input||!shortcut||!existsSync(input)){
 console.error('node tools/demo.mjs Add-Cue "/path/to/recording.mov" "7" "Add Cue - Fade Out"')
 process.exit(1)
}
const target='public/demos/'+slug
mkdirSync('public/demos',{recursive:true})
if(existsSync(target+'.gif'))throw Error('GIF already exists: '+target+'.gif')
const tmp=mkdtempSync('public/demos/.convert-')
try{
 const filter='fps=12,scale=min(960\\,iw):-2:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer'
 const result=spawnSync('ffmpeg',['-loglevel','error','-nostdin','-i',resolve(input),'-an','-filter_complex',filter,'-loop','0',tmp+'/out.gif'],{stdio:'inherit'})
 if(result.error||result.status!==0)throw result.error||Error('FFmpeg failed')
 writeFileSync(target+'.json',JSON.stringify({shortcut,recall:recall||script.title},null,2)+'\n',{flag:'wx'})
 renameSync(tmp+'/out.gif',target+'.gif')
}finally{rmSync(tmp,{recursive:true,force:true})}
