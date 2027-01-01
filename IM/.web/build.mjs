import {readFileSync, writeFileSync, existsSync, realpathSync, lstatSync} from 'node:fs'
import {join, dirname, basename} from 'node:path'
import {fileURLToPath} from 'node:url'
import MarkdownIt from 'markdown-it'
import sanitize from 'sanitize-html'
import {load} from 'cheerio'
import {build} from 'esbuild'
import {zipSync} from 'three/addons/libs/fflate.module.js'
import {chromium} from 'playwright-core'

export const dir=dirname(fileURLToPath(import.meta.url))
const read=path=>readFileSync(join(dir,path),'utf8')
export async function launch() {
  const executablePath=[process.env.CHROME_PATH,
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome','/usr/bin/chromium','/usr/bin/google-chrome',
    join(process.env.PROGRAMFILES||'','Google','Chrome','Application','chrome.exe')].find(path=>path&&existsSync(path))
  if (!executablePath) throw new Error('请把 CHROME_PATH 指向 Chrome 或 Chromium 可执行文件。')
  return chromium.launch({executablePath,headless:true,args:['--enable-unsafe-swiftshader','--use-angle=swiftshader']})
}
const md=new MarkdownIt({html:true})
export const macName='【MacOS】Telegram 源代码下载.command'
export const macConfigName='【MacOS】Telegram API 配置.command'
export const winName='【WindowsOS】Telegram 源代码下载'
export const winConfigName='【WindowsOS】Telegram API 配置'
const notes=['../IM.md','../telegram/telegram.md','../telegram/'+macName+'/README.md','../telegram/'+winName+'/README.md']
const titles=['<span id="start">IM 面试手册</span>','<span id="report">Telegram iOS 源码分析</span>','<span id="shell">Mac 下载脚本</span>','<span id="windows">Windows 下载脚本</span>']

// 只读明确列出的分发文件，避免把用户的配置、日志和已下载的仓库带进网站。
const winScripts=[winName+'.cmd',winName+'.ps1',winConfigName+'.cmd',winConfigName+'.ps1']
export const winFiles=[...winScripts,'README.md','.gitignore']
// 研读配置允许全零占位，文档或脚本中出现直接填入的凭据时中止，不回显内容。
function checkPublicText(text,file){
  if(/["']?api_hash["']?\s*[:=]\s*["']?(?!0{32})[a-f0-9]{32}(?![a-f0-9])/i.test(text)||
     /["']?api_id["']?\s*[:=]\s*["']?[1-9]\d{4,}(?!\d)/i.test(text)){
    throw Error('文件疑似含有 Telegram 应用凭据，请先检查 '+file)
  }
}
function readAttachment(folder,name){
  const file=join(dir,'../telegram',folder,name)
  const info=lstatSync(file)
  if(!info.isFile()||!info.size||realpathSync(file)!==file)throw Error('附件缺失、为空或使用了符号链接 '+name)
  const contents=readFileSync(file)
  checkPublicText(contents.toString(),name)
  return contents
}
function packWindows(){
  const files=Object.fromEntries(winFiles.map(name=>[name,readAttachment(winName,name)]))
  if(!files[winName+'.ps1'].toString().includes(rev))throw Error('请同步 Windows 和 Mac 固定提交')
  return zipSync(files,{mtime:new Date(2020,0,1),level:9})
}
const embed=code=>'data:application/octet-stream;base64,'+Buffer.from(code).toString('base64')
const command=readAttachment(macName,macName)
const download=embed(command)
const configDownload=embed(readAttachment(macConfigName,macConfigName))
const rev=command.toString().match(/^REVISION="([0-9a-f]{40})"/m)[1]
export const winZip=packWindows()
const winDownload=embed(winZip)
const figures=[]
const ids=new Set()
// 两个脚本各自维护 README，离线页仍在 Mac 手册的 3.6 节展示配置向导。
function mergeApiGuide(text){
  const marker='<!-- telegram-api-guide -->'
  const guide=readAttachment(macConfigName,'README.md').toString()
  const heading='## 一、<span id="shell-api">'
  const start=guide.indexOf(heading)
  const end=guide.indexOf('<a id="🔚"')
  if(start<0||end<=start||text.split(marker).length!==2)throw Error('请核对 Mac API 配置说明的首节、文末锚点和下载器 README 的插入标记')
  const section=guide.slice(start,end).trimEnd().replace(/^## 一、/,'### 3.6、')
  return text.replace(marker,()=>section)
}
function note(file,n){
  let text=read(file)
  checkPublicText(text,file)
  if(!text.includes(rev)) throw new Error('请同步报告与脚本版本')
  if(n===2)text=mergeApiGuide(text)
  text=text.slice(text.indexOf('## 🔥')).split('<a id="🔚"')[0]
    .replace(/^> 当前总行数.*$/gm,'').replace(/ <a href="#前言".+$/gm,'')
    .replace(/^## 🔥 .*$/m,'## '+titles[n])
    .replace(/<font color=["']?red["']?>/gi,'<span class="red">').replace(/<\/font>/gi,'</span>')
  const $=load(sanitize(md.render(text),{
    allowedTags:[...sanitize.defaults.allowedTags,'details','summary','u','span','kbd','br','img'],
    allowedAttributes:{a:['href'],span:['id','class'],code:['class'],img:['src','alt']},
    allowedSchemes:['https','http'],allowProtocolRelative:false
  }),{},false)
  // Windows 两组入口都要和各自的实现文件一起保存。相邻的纯文件链接合并为一个整包入口。
  if(n===3){
    let previous
    $('p').each((_,el)=>{
      const row=$(el)
      const names=row.children('a').map((_,a)=>basename(decodeURI($(a).attr('href')||''))).get()
      if(names.length!==2||![winName,winConfigName].some(name=>names[0]===name+'.cmd'&&names[1]===name+'.ps1'))return
      if(row.clone().children('a').remove().end().text().trim()!=='·')return
      if(previous&&previous.next().is(el))row.remove()
      else previous=row.empty().append($('<a>下载 Windows 完整包（源码下载器和 API 配置向导）</a>').attr('href',winName+'.zip'))
    })
  }
  // Only bundle local screenshots from the article's Images directory.
  $('img').each((_,el)=>{
    const img=$(el),src=img.attr('src')||'',alt=img.attr('alt')||''
    const path=join(dir,dirname(file),src)
    if(!alt||!/^[-a-z0-9]+\.png$/.test(basename(path))||
       dirname(path)!==join(dir,'../telegram/Images')||realpathSync(path)!==join(realpathSync(dirname(path)),basename(path)))
      throw Error('截图路径或说明无效 '+src)
    const data=readFileSync(path)
    if(data.subarray(0,8).toString('hex')!=='89504e470d0a1a0a')throw Error('不是 PNG 截图 '+src)
    img.attr({src:'data:image/png;base64,'+data.toString('base64'),width:data.readUInt32BE(16),height:data.readUInt32BE(20)})
    const button=$('<button type="button" class="screenshot"></button>').attr('aria-label','放大截图 '+alt)
    img.replaceWith(button)
    button.append(img)
  })
  $('h2,h3,h4,h5,h6').each((index,el)=>{
    const h=$(el),span=h.find('[id]').first()
    const id=span.attr('id')||'p'+n+'-'+index
    if(ids.has(id))throw Error('重复锚点 '+id)
    ids.add(id)
    span.removeAttr('id')
    h.attr('id',id)
  })
  $('a').each((_,el)=>{
    const a=$(el),href=decodeURI(a.attr('href')||'')
    if(/^https?:/.test(href))a.attr({target:'_blank',rel:'noopener noreferrer'})
    else if(basename(href)===macName)a.attr({download:macName,href:download})
    else if(basename(href)===macConfigName)a.attr({download:macConfigName,href:configDownload})
    else if(href.endsWith('/'+winName+'/')||basename(href)===winName+'.zip'||winScripts.includes(basename(href)))a.attr({download:winName+'.zip',href:winDownload})
    else if(href.endsWith(macName+'/README.md'))a.attr('href','#shell')
    else if(href.endsWith(macConfigName+'/README.md'))a.attr('href','#shell-api')
    else if(href.endsWith(winName+'/README.md'))a.attr('href','#windows')
    // 独立专题与 IM 同级，离线网站只跳同级网站。Markdown 原文入口保留在文档里。
    else if(href==='../../Bazel/index.html')a.attr({href:'../Bazel/index.html',target:'_blank',rel:'noopener noreferrer'})
    else if(href==='../../Bazel/Bazel.md')a.remove()
    else if(href.includes('index.html')) a.attr('href','#'+(href.split('#')[1]||'home'))
    else if(href.startsWith('#')){if(['#前言','#🔚'].includes(href))a.attr('href',['#start','#report','#shell','#windows'][n])}
    else if(href.includes('.md'))a.attr('href','#'+(href.split('#')[1]||(href.includes('telegram.md')?'report':'start')))
    else throw Error('未处理链接 '+href)
  })
  $('table').wrap('<div class="scroller" tabindex="0"></div>')
  $('code.language-mermaid').each((_,el)=>{
    const i=figures.push($(el).text())-1
    $(el).parent().replaceWith('<figure><button type="button" aria-label="放大图 '+(i+1)+'">@@svg'+i+'@@</button><figcaption>图 '+(i+1)+'　·　点击放大</figcaption></figure>')
  })
  return '<div class="note" data-book="'+n+'">'+$.html()+'</div>'
}
async function generate(){
  let articles=notes.map(note).join('')
  const scripts=await build({absWorkingDir:dir,entryPoints:['reader.js'],bundle:true,format:'iife',write:false,minify:true,legalComments:'inline',target:'es2022'})
  const bundle=scripts.outputFiles[0].text.replaceAll('</script','<\\/script')
  const browser=await launch()
  try{
    const page=await browser.newPage({viewport:{width:1536,height:1100},reducedMotion:'reduce'})
    await page.setContent('<!doctype html><meta charset="utf-8"><style>body{font-family: sans-serif}</style>')
    await page.addScriptTag({path:join(dir,'node_modules/mermaid/dist/mermaid.min.js')})
    await page.evaluate(()=>mermaid.initialize({
      startOnLoad:false,securityLevel:'strict',theme:'base',deterministicIds:true,deterministicIDSeed:'jobsIM',
      fontFamily:'-apple-system, PingFang SC, Microsoft YaHei, sans-serif',
      themeVariables:{primaryColor:'#e4f3ff',primaryTextColor:'#092444',primaryBorderColor:'#3984cc',secondaryColor:'#e2f8f4',tertiaryColor:'#f1f5ff',lineColor:'#326e9e',fontSize:'16px'},
      flowchart:{htmlLabels:false,useMaxWidth:false,curve:'basis'},htmlLabels:false
    }))
    for(const [i,src] of figures.entries()){
      const svg=await page.evaluate(async ([i,src])=>{
        const {svg}=await mermaid.render('imfigure'+i,src)
        const box=document.createElement('div')
        box.innerHTML=svg
        const el=box.firstElementChild
        el.querySelectorAll('script').forEach(e=>e.remove())
        el.removeAttribute('height')
        el.setAttribute('width',Math.ceil(el.viewBox.baseVal.width))
        if (!el.viewBox.baseVal.width || el.querySelector('.error-icon'))throw Error(src)
        return el.outerHTML
      },[i,src])
      articles=articles.replace('@@svg'+i+'@@',()=>svg)
    }
    console.log('Mermaid 图',figures.length,'标题',ids.size)
    const output=poster=>read('template.html.in').replace(/@@(\w+)@@/g,(_,key)=>({styles:read('style.css'),rev,macName,winName,shell:download,winDownload,articles,poster,bundle})[key])
    await page.goto('about:blank')
    const errors=[]
    page.on('pageerror',err=>errors.push(err.message))
    await page.setContent(output(''),{waitUntil:'domcontentloaded',timeout:90000})
    if(errors.length)throw Error(errors.join(', '))
    await page.waitForSelector('canvas[data-ready]',{timeout:60000})
    const poster=await page.evaluate(()=>document.querySelector('canvas').toDataURL('image/webp',.93))
    const missing=await page.evaluate(()=>[...document.querySelectorAll('a[href^="#"]')].map(a=>a.hash.slice(1)).filter(id=>!document.getElementById(decodeURIComponent(id))))
    if(missing.length)throw Error('缺少锚点 '+[...new Set(missing)])
    const credits=['three','world-atlas','topojson-client','mermaid'].map(name=>name+'\n'+read('node_modules/'+name+'/LICENSE')).join('\n')
    const html=output(poster)+'\n<!--\n'+credits.replaceAll('--','—')+'\n-->\n'
    writeFileSync(join(dir,'../index.html'),html)
    console.log('单文件字节',Buffer.byteLength(html))
  }finally{await browser.close()}
}
if(process.argv[1]===fileURLToPath(import.meta.url))await generate()
