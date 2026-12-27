import fs from 'node:fs'
import {join,dirname} from 'node:path'
import {fileURLToPath} from 'node:url'
import {execFileSync} from 'node:child_process'
import {tmpdir} from 'node:os'
import {chromium} from 'playwright-core'
import MarkdownIt from 'markdown-it'
import {load} from 'cheerio'

export const root=join(dirname(fileURLToPath(import.meta.url)),'..')
const read=p=>fs.readFileSync(join(root,p),'utf8')
export const labFiles=['.bazelversion','.gitignore','BUILD.bazel','MODULE.bazel','MODULE.bazel.lock','preview.bzl','expected.txt','sender.txt','message.txt']
export function browser(){
  const executablePath=[process.env.CHROME_PATH,'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome','/usr/bin/chromium','/usr/bin/google-chrome'].find(p=>p&&fs.existsSync(p))
  if(!executablePath)throw Error('请设置 CHROME_PATH 指向 Chrome 或 Chromium。')
  return chromium.launch({executablePath,headless:true})
}

// 只打包实验源码。开发者运行过 Bazel 后，当前目录可能有指向缓存的链接。
function archive(){
  const temp=fs.mkdtempSync(join(tmpdir(),'bazel-guide-'))
  fs.mkdirSync(join(temp,'lab'))
  try {
    for(const f of labFiles){
      const path='lab/'+f
      if(!fs.lstatSync(join(root,path)).isFile())throw Error('不是普通文件 '+f)
      fs.copyFileSync(join(root,path),join(temp,path))
      fs.chmodSync(join(temp,path),0o644)
      fs.utimesSync(join(temp,path),1704067200,1704067200)
    }
    return execFileSync('zip',['-q','-X','-',...labFiles.map(n=>'lab/'+n)],{cwd:temp,env:{...process.env,TZ:'UTC'}})
  } finally {
    fs.rmSync(temp,{recursive:true,force:true})
  }
}

async function figures($){
  const b=await browser()
  try{
    const p=await b.newPage()
    await p.addScriptTag({path:join(root,'.web/node_modules/mermaid/dist/mermaid.min.js')})
    await p.evaluate(()=>mermaid.initialize({startOnLoad:false,securityLevel:'strict',theme:'base',themeVariables:{fontFamily:'sans-serif',fontSize:'16px',primaryColor:'#dcf6ee',primaryTextColor:'#123f37',primaryBorderColor:'#289a7d',lineColor:'#45736a',edgeLabelBackground:'#ffffff'},flowchart:{htmlLabels:false}}))
    const titles=['从两份文本到预览和测试','构建的三个阶段','Telegram 的 App 目标与工程生成目标']
    for(const [i,el] of $('code.language-mermaid').toArray().entries()){
      const svg=await p.evaluate(async ([i,text])=>(await mermaid.render('chart'+i,text)).svg,[i,$(el).text()])
      const figure=$('<figure><button type="button"></button><figcaption></figcaption></figure>')
      figure.find('button').attr('aria-label','放大图解 '+titles[i]).html(svg)
      figure.find('figcaption').text(titles[i]+' · 点图放大')
      $(el).parent().replaceWith(figure)
    }
  }finally{await b.close()}
}

async function build(){
  const source=read('Bazel.md')
  const doc=source.slice(source.indexOf('## 一、')).split('<a id="🔚"')[0].replace(/ <a href="#前言".+$/gm,'')
  const $=load(new MarkdownIt({html:true}).render(doc),{},false)
  const sections=[]
  $('h2,h3').each((i,el)=>{
    const h=$(el),id=h.find('span').attr('id'),title=h.find('span').text()
    if(!id||!title)throw Error(h.text())
    h.attr('id',id).empty().text(title)
    if(h.is('h2')){
      const num=String(sections.length+1).padStart(2,'0')
      sections.push({id,title,num,subs:[]})
      h.attr('data-chapter','第 '+num+' 章')
    }else sections.at(-1).subs.push({id,title})
  })
  const shorts=['在 Xcode 之外','从 Blaze 到 Bazel','第一次构建','读懂 BUILD','动手改一条消息','查询依赖和动作','规则与缓存','Telegram iOS 工程','知名 App 案例','迁移决策','排错与速查']
  if(shorts.length!==sections.length)throw Error('请核对章节与侧栏')
  const toc=sections.map(({id,num,subs},i)=>`<div class="chapter"><a href="#${id}"><span>${num}</span>${shorts[i]}</a><div class="subs">${subs.map(s=>`<a href="#${s.id}">${s.title}</a>`).join('')}</div></div>`).join('')
  $('a').each((_,el)=>{
    const a=$(el),url=a.attr('href')
    if(url.startsWith('https://'))a.attr({target:'_blank',rel:'noopener noreferrer'})
    else if(url.startsWith('./index.html'))a.attr('href',url.slice(12)||'#home')
    else if(url.startsWith('../IM.md/'))a.addClass('im')
    else if(!url.startsWith('#'))throw Error('链接 '+url)
  })
  $('table').wrap('<div class="table-wrap" tabindex="0"></div>')
  await figures($)
  $('pre').each((_,el)=>{
    const pre=$(el),lang=pre.children().attr('class')?.replace('language-','')
    const tools=$('<div class="codebar"><span></span><button type="button">复制</button></div>')
    tools.children('span').text(({sh:'终端',starlark:'BUILD.bazel',text:'目录结构',diff:'测试输出'})[lang]||lang)
    pre.wrap('<div class="snippet"></div>').before(tools)
  })
  $('#install').before('<div id="download"><div><strong>通知预览实验</strong><small>Bazel 9.2.0 · 含构建规则、输入和测试</small></div><a class="primary" href="#download" data-zip>下载 lab.zip ↓</a></div>')
  const data={
    style:read('.web/style.css'),toc,article:$.html(),script:read('.web/reader.js'),
    md:Buffer.from(source).toString('base64'),zip:archive().toString('base64'),
    license:read('.web/node_modules/mermaid/LICENSE').replaceAll('--','–')
  }
  const result=read('.web/template.html.in').replace(/@@(\w+)@@/g,(_,key)=>{
    if(!data[key])throw Error(key)
    return data[key]
  })
  const page=load(result),ids=new Set()
  page('[id]').each((_,el)=>{
    const id=page(el).attr('id')
    if(ids.has(id))throw Error('重复 ID '+id)
    ids.add(id)
  })
  page('a[href^="#"]').each((_,el)=>{
    if(!ids.has(decodeURIComponent(page(el).attr('href').slice(1))))throw Error('找不到 '+page(el).attr('href'))
  })
  fs.writeFileSync(join(root,'index.html'),result)
  console.log('生成',sections.length,'章',page('h3').length,'节',page('figure').length,'图',page('.snippet').length,'个代码块')
}
if(process.argv[1]===fileURLToPath(import.meta.url))await build()
