import {copyFileSync, mkdirSync, writeFileSync, existsSync, lstatSync, realpathSync, renameSync, mkdtempSync, rmSync} from 'node:fs'
import {join, basename, dirname} from 'node:path'
import MarkdownIt from 'markdown-it'
import sanitize from 'sanitize-html'
import {load} from 'cheerio'
import {build} from 'esbuild'
import {base, notes, repo, dist, read, filteredNotes, number, buildPortal} from './source.mjs'
import {page} from './template.mjs'
import {buildBlog} from './blog.mjs'

const docs = filteredNotes()
const renderer = new MarkdownIt({html:true})
const release = mkdtempSync(join(base,'.preview-'))
const out = join(release,'blockchain')
const write = (name, body) => writeFileSync(join(out,name), body)
const search = []
const omitted = new Set(['038ac96-5.png','2766356-6.png','705c56e-8.png'])
const check = (ok,msg) => { if(!ok) throw Error(msg) }

function format(doc) {
  const {i,md,name} = doc
  const [title] = md.match(/^# [^\n]+/m) || []
  check(title && md.includes('\n[toc]\n'), '标题或目录缺失 '+name)
  doc.title = title.slice(2).trim()
  let content = md.slice(md.indexOf('\n[toc]\n')+7).split(/\n---\s*\n(?=\[|<a id="🔚")/)[0]
    .replace(/^\s*---\s*/,'').replace(/^## 🔥 .+\n+/,'')
    .replace(/^> 当前总行数[：:].*\n+/m,'')
    .replace(/^> \[区块链\].*\n+/m,'')
    .replace(/ <a href="#前言".+$/gm,'')
  if (i===0) content = content.slice(content.indexOf("## 一、"))
  const cleaned = sanitize(renderer.render(content), {
    allowedTags:[...sanitize.defaults.allowedTags,'img','details','summary','span'],
    allowedAttributes:{a:['href'],span:['id'],img:['src','alt'],code:['class'],th:['align'],td:['align']},
    allowedSchemes:['https','http'],allowProtocolRelative:false
  })
  const $ = load(cleaned,{},false)
  // 折叠并不等于保密。在生成正文、索引和复制图片之前排除旧密钥与身份记录。
  const privateBlocks = $('details').filter((_,el)=> /CSR 的 ASN|开发证书的完整输出|公开示例，切勿使用|wallet-cli 和 TronWeb/.test($(el).children('summary').text()))
  check(privateBlocks.length === ({3:2,4:1,8:1}[i] || 0), '请重新检查示例隐私边界 '+name)
  privateBlocks.remove()
  if(i===4) $('blockquote').filter((_,el)=>$(el).text().includes('以下示例仅用于')).text('私钥和助记词一旦公开就不能再用于存放资产。')
  if(i===8) {
    $('blockquote').filter((_,el)=>$(el).text().includes('旧例中的私钥')).text('真实私钥和助记词不得出现在日志、截图、源代码或 AI 对话中。')
    $('summary').each((_,el)=>$(el).text($(el).text().replace('（6 张图）','（3 张图，已略去联系方式）')))
  }
  $('img').each((_,el)=>{
    const path = decodeURIComponent($(el).attr('src'))
    const file = basename(path)
    check(path==='./assets/'+file && /\.(png|jpe?g|webp)$/i.test(file), '图片路径越界 '+name)
    if(omitted.has(file)) { $(el).parent('p').remove();return }
    const from = join(notes,'assets',file)
    check(lstatSync(from).isFile() && dirname(realpathSync(from))===join(realpathSync(notes),'assets'), '非本地图片')
    copyFileSync(from,join(out,'assets',file))
    $(el).attr('loading','lazy')
  })
  $('a').each((_,el)=>{
    const a=$(el),raw=a.attr('href') || ''
    if(/^https?:/.test(raw)) {
      a.attr({target:'_blank',rel:'noreferrer noopener'})
      return
    }
    const [path,frag] = decodeURIComponent(raw).split('#')
    if(path.startsWith('../企业AI Agent从零搭建实施指南.md/')) {
      a.attr('href','https://github.com/JobsKits/JobsDocs/blob/main/'+encodeURI(path.slice(3))+'#ch10')
      return
    }
    const target=path ? docs.find(d=>'./'+d.name===path) : doc
    check(target,'未知文章 '+raw)
    const hash=frag==='前言'?'start':frag==='🔚'?'bottom':frag
    a.attr('href',(path?target.url:'')+(hash?'#'+hash:''))
  })
  doc.toc=[]
  let current='start',titleText=doc.title,body=[]
  function saveSection(){
    search.push([doc.url+'#'+current, doc.title, titleText, body.join(' ').replace(/\s+/g,' ').slice(0,6500)])
    body=[]
  }
  $.root().children().each((_,el)=>{
    const item=$(el)
    if(/^h[234]$/.test(el.name)){
      saveSection()
      const level=Number(el.name[1])
      const id=item.find('span[id]').first().attr('id') || 'section-'+(doc.toc.length+1)
      const parts=item.text().split('、')
      const index=parts.shift()
      const text=parts.join('、').trim()
      check(text && /^[\p{L}\d\-]+$/u.test(id),'标题格式错误 '+name)
      current=id
      titleText=text
      doc.toc.push({level,id,text})
      item.attr('id',id).empty().append('<small></small><span></span>')
      item.find('small').text(level===2?number(doc.toc.filter(h=>h.level===2).length):index)
      item.find('span').text(text)
    } else if(!['details','pre'].includes(el.name)) body.push(item.text())
  })
  saveSection()
  $('table').wrap('<div class="table-wrap" tabindex="0" role="region" aria-label="数据表"></div>')
  $('pre > code.language-mermaid').each((_,el)=>$(el).parent().addClass('mermaid'))
  $('pre:not(.mermaid)').wrap('<div class="sample"></div>')
  check(doc.toc.length>0,'空文章 '+name)
  doc.content=$.html()
  check(!/\bprivateKey\b|[5KL][1-9A-HJ-NP-Za-km-z]{50,51}\b|sha256WithRSAEncryption.{0,50}BIT STRING|\b[A-Fa-f0-9]{64}\b|BEGIN (?:RSA )?PRIVATE KEY/i.test(doc.content),'请复查疑似敏感值 '+name)
}

async function run(){
  const {articles} = buildBlog(repo,release,docs)
  buildPortal(release,articles)
  check(!existsSync(out),'区块链目录冲突')
  mkdirSync(join(out,'assets'),{recursive:true})
  docs.forEach(format)
  for (const doc of docs) write(doc.url, page(doc, docs))
  write('search.js','window.jobsSections='+JSON.stringify(search).replaceAll('<','\\u003c'))
  for(const f of ['reader.css','reader.js','mark.svg'])copyFileSync(join(base,f),join(out,f))
  copyFileSync(join(base,'node_modules/mermaid/dist/mermaid.min.js'),join(out,'mermaid.min.js'))
  write('licenses.txt',['three','mermaid'].map(p=>p+'\n'+read(join(base,'node_modules',p,'LICENSE'))).join('\n'))
  await build({entryPoints:[join(base,'visual.js')],outfile:join(out,'visual.js'),bundle:true,minify:true,format:'iife',target:'es2022',legalComments:'inline'})
  writeFileSync(join(release,'.nojekyll'),'')
  writeFileSync(join(release,'jobs-pages.json'),JSON.stringify({site:'JobsDocs',articles:docs.map(d=>d.url),sections:search.length}))
  const {verify} = await import('./verify.mjs')
  verify(release)
  // 只替换本程序的产物。失败的候选版本不能破坏上一版。
  const previous=release+'-previous'
  if(existsSync(dist)){
    check(!lstatSync(dist).isSymbolicLink()&&JSON.parse(read(join(dist,'jobs-pages.json'))).site==='JobsDocs','dist 并非受管产物')
    renameSync(dist,previous)
  }
  try {renameSync(release,dist)}
  catch(e){if(existsSync(previous))renameSync(previous,dist);throw e}
  if(existsSync(previous)) rmSync(previous,{recursive:true,force:true})
}
try { await run() }
finally {if(existsSync(release)) rmSync(release,{recursive:true,force:true})}

