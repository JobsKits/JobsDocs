import {installLab} from "./lab.js"
import {installAckDemo} from './ack-demo.js'
import {flight} from './scene.js'
import {installCases,installRetry,groupReference} from './workshop.js'
const $=s=>document.querySelector(s)
const all=s=>[...document.querySelectorAll(s)]
const make=(tag,text,href)=>{
  const el=document.createElement(tag)
  el.textContent=text
  if(href)el.href='#'+href
  return el
}
const read=key=>{try{return localStorage.getItem(key)}catch{return null}}
const save=(k,v)=>{try{localStorage.setItem(k,v)}catch{}}
const steps=[
  ['ChatController','输入框把文本交给发送流程。此时对方还看不到消息。','tg-entry'],
  ['Postbox · .Unsent','先写入待发记录，列表就能显示本地气泡。飞行模式下也可以观察这一步。','tg-identities'],
  ['PendingMessageManager','待发集合变化后，发送管理器接手。离开聊天页面，任务仍能继续。','tg-outbox'],
  ['messages.sendMessage','客户端把同一次发送的随机编号交给云端。快速确认还不能证明发送成功。','tg-quick-ack'],
  ['applyUpdateMessage','正式结果带回服务器编号。历史尚未补齐时，可以先清除待发标记，延迟换号。','tg-deferred'],
  ['updateReadHistoryOutbox','普通私聊里，对方推进了已读位置。双勾说明读状态已更新，不能判断哪台设备读的。','tg-read']
]
let stage=0,move=()=>{}
function showStage(n){
  stage=n
  const [symbol,text,slug]=steps[n]
  $('#symbol').textContent=symbol
  $('#lesson').textContent=text
  $('#deep').href='#'+slug
  $('#prev').disabled=n===0
  $('#next').disabled=n===steps.length-1
  all('.rail button').forEach((el,i)=>el.setAttribute('aria-pressed',i===n))
  move(n)
}
all('.rail button').forEach((el,i)=>el.onclick=()=>showStage(i))
$('#next').onclick=()=>showStage(stage+1)
$('#prev').onclick=()=>showStage(stage-1)
showStage(0)

function modes(open){
  $('#modes').inert=!open
  $('#mode').setAttribute('aria-expanded',open)
  all('#modes button').forEach(el=>el.setAttribute('aria-pressed',el.dataset.value===document.documentElement.dataset.mode))
}
$('#mode').onclick=()=>modes($('#modes').inert)
all('#modes button').forEach(el=>el.onclick=()=>{
  document.documentElement.dataset.mode=el.dataset.value
  save('imMode',el.dataset.value)
  modes(false)
  $('#mode').focus()
})
document.addEventListener('pointerdown',e=>{if(!e.target.closest('.modeBox'))modes(false)})
function font(n){
  const v=Math.max(15,Math.min(n||17,22))
  document.documentElement.style.setProperty('--fs',v+'px')
  $('#shrink').disabled=v<=15
  $('#enlarge').disabled=v>=22
  return v
}
let size=font(Number(read('im-size')))
for(const [btn,d] of [['#shrink',-1],['#enlarge',1]]) $(btn).onclick=()=>save('im-size',size=font(size+d))

// Keep real anchors for copied links, browser history and offline use.
const pages=[],catalog=[],entries=new Map()
const telegramBook=make('details','')
telegramBook.append(make('summary','Telegram 专题'))
let page,book,section
const tidy=h=>h.textContent.trim().replace(/^[一二三四五六七八九十0-9.]+、/,'')
for(const note of all('.note')){
  const isReport=note.dataset.book==='1'
  const isWindows=note.dataset.book==='3'
  const isScript=note.dataset.book==='2'||isWindows
  for(const node of [...note.children]){
    const h=node.matches('h2,h3,h4,h5,h6')
    if(node.matches('h2')){
      section=node.id
      if(section==='telegram'||section==='report'){
        book=telegramBook
        if(!book.isConnected)$('#toc').append(book)
      }else if((!isReport&&!isScript)||section==='shell'||section==='windows'){
        book=make('details','')
        book.append(make('summary',tidy(node)))
        $('#toc').append(book)
      }
    }
    // 专题按操作分节。保留原来的章节锚点，旧书签仍能到达同一段。
    const top=node.matches((isReport&&section!=='tg-source')||isScript?'h2':'h2,h3')
    if(top){
      const isTG=book===telegramBook
      const label=tidy(node),id=node.id
      const anchor=make('a',['report','start','shell','windows'].includes(id)?'导读':node.matches('h2')&&!isReport&&!isScript?'从这里开始':label,id)
      book.append(anchor)
      page={book,anchor,label,id,section,isTG,isScript,isWindows,el:make('section','')}
      pages.push(page)
      note.append(page.el)
    }
    page.el.append(node)
    if(h){
      const item={page,node,title:tidy(node),body:''}
      entries.set(node.id,item)
      catalog.push(item)
    }else if(!node.matches('figure')&&!(section==='tg-files'&&node.matches('.scroller'))){
      catalog.at(-1).body+=' '+node.textContent.replace(/\s+/g,' ')
    }
  }
}
// A chapter with no lead paragraph opens its first actual lesson.
for(const [i,p] of pages.entries()){
  if(p.el.children.length===1&&pages[i+1]?.section===p.section){
    const next=pages[i+1]
    next.el.prepend(...p.el.children)
    entries.get(p.id).page=next
    p.el.remove()
    p.anchor.remove()
  }
}
// 合并两份 Markdown 的目录，沿用原锚点，翻页顺序与侧栏保持一致。
const topicPages=pages.filter(p=>p.isTG&&p.el.isConnected)
const setup=topicPages.filter(p=>p.section==='tg-source')
const scriptGuide=entries.get('intro-download').page
setup.splice(setup.indexOf(entries.get('tg-download').page)+1,0,scriptGuide)
const study=topicPages.filter(p=>!setup.includes(p))
const shortTitles={
  'tg-source':'专题首页','intro-download':'脚本下载与各端入口',
  'tg-project':'Bazel 是什么，为什么用它',
  report:'源码导读','tg-files':'31 个源码文件索引'
}
for(const [label,items] of [['下载与运行',setup],['iOS 源码精读',study]]){
  const heading=make('strong',label)
  heading.className='topic-heading'
  telegramBook.append(heading)
  for(const p of items){
    if(shortTitles[p.id])p.anchor.textContent=shortTitles[p.id]
    telegramBook.append(p.anchor)
  }
}
const visible=all('#toc a').map(a=>entries.get(a.hash.slice(1)).page)
visible.forEach((p,i)=>p.index=i)
const lessons=visible.filter(p=>p.section==='tg-source')
const contents=lessons[0].el.querySelector('ol')
contents.className='tutorial-index'
for(const link of contents.querySelectorAll('a')){
  const item=link.closest('li')
  const detail=make('span',item.textContent.slice(link.textContent.length).trim())
  item.replaceChildren(link)
  link.append(detail)
}
for(const part of lessons.slice(1)){
  const shortcuts=make('div','')
  shortcuts.className='tutorial-steps'
  shortcuts.setAttribute('role','group')
  shortcuts.setAttribute('aria-label','Telegram 专题步骤')
  for(const [id,label] of [['tg-source','专题首页'],['tg-download','下载'],['tg-project','Bazel'],['tg-build','生成工程'],['tg-log','查报错'],['tg-simulator','模拟器'],['tg-device','真机'],['tg-login','登录']]){
    const a=make('a',label,id)
    if(part.id===id)a.setAttribute('aria-current','step')
    shortcuts.append(a)
  }
  part.el.prepend(shortcuts)
}
// Derive searchable rows from the report so the offline reader needs no source tree.
const files=entries.get('tg-files').page
const lookup=make('button','搜索文件名或函数')
lookup.className='file-lookup'
lookup.onclick=()=>{field.value='';$('.search').click()}
entries.get('tg-files').node.after(lookup)
for(const node of files.el.querySelectorAll('tbody tr')){
  const [file,description,keyword]=node.cells
  const name=file.querySelector('a code'),symbol=keyword.querySelector('code')
  const title=name.textContent
  const path=decodeURIComponent(name.closest('a').pathname).split('/blob/')[1].split('/').slice(1).join('/')
  const body=[path,description.textContent,symbol.textContent].join(' · ')
  node.id='tg-file-'+title.toLowerCase().replace(/[^a-z0-9]+/g,'-')
  if(entries.has(node.id))throw Error('重复的文件定位 '+title)
  const item={node,page:files,title,body,path,symbol:symbol.textContent}
  entries.set(node.id,item)
  catalog.push(item)
  // Break long names at path boundaries without inserting characters into copied text.
  for(const code of node.querySelectorAll('code')){
    const parts=code.textContent.split(/(?<=[/+])|(?=[.(])/)
    code.replaceChildren(parts[0])
    for(const part of parts.slice(1))code.append(document.createElement('wbr'),part)
  }
  for(const [text,label] of [[name,'复制文件名'],[symbol,'复制搜索词']]){
    const copy=make('button',label)
    copy.setAttribute('aria-label',label+' '+text.textContent)
    copy.className='source-copy'
    let timer
    copy.onclick=async()=>{
      try{
        await navigator.clipboard.writeText(text.textContent)
        copy.textContent='已复制'
      }catch{
        const selection=getSelection()
        selection.selectAllChildren(text)
        copy.textContent='已选中，请手动复制'
      }
      clearTimeout(timer)
      timer=setTimeout(()=>copy.textContent=label,2000)
    }
    text.closest('td').append(copy)
  }
}
installCases(entries)
for(const p of visible){
  const group=p.el.querySelectorAll(':scope > h4')
  if(['basics','protocols'].includes(p.section)&&group.length>=2){
    groupReference(p.el)
    continue
  }
  if(group.length<3||!p.el.querySelector('h3'))continue
  const sub=make('div','')
  sub.className='menuLinks'
  for(const heading of group)sub.append(make('a',tidy(heading),heading.id))
  p.el.querySelector('h3').after(sub)
}
installLab()
installAckDemo()
installRetry()
const practice=make('button','先遮住答案')
practice.className='dive'
practice.hidden=true
const sheet=$('article')
sheet.before(practice)
function setPractice(on){
  practice.setAttribute('aria-pressed',on)
  practice.textContent=on?'显示全部答案':'先遮住答案'
  sheet.classList.toggle('quiz',on)
  for(const item of all('.hint'))item.remove()
  if(!on)return
  const el=sheet.querySelector('.note section:not([hidden])')
  const headings=el.querySelectorAll(':scope > h4,:scope > h3[id^=intro-q-],:scope > h3[id^=tg-q-]')
  for(const heading of headings){
    const hint=make('button','查看答案')
    hint.className='hint'
    hint.onclick=()=>{
      const reveal=hint.textContent==='查看答案'
      hint.textContent=reveal?'收起答案':'查看答案'
      for(let node=hint.nextElementSibling;node&&!node.matches('h2,h3,h4');node=node.nextElementSibling)node.classList.toggle('show',reveal)
    }
    heading.after(hint)
  }
}
practice.onclick=()=>setPractice(!sheet.classList.contains('quiz'))
const aside=$('aside'),shade=$('#shade')
function menu(open){
  aside.classList.toggle('shown',open)
  shade.hidden=!open
  if(open)$('#close').focus()
}
all('.outline').forEach(el=>el.onclick=()=>menu(true))
shade.onclick=$('#close').onclick=()=>menu(false)
matchMedia('(max-width:900px)').addEventListener('change',()=>menu(false))
let current
function progress(){
  const rect=$('.sheet').getBoundingClientRect()
  const pc=rect.top>125?0:Math.min(1,Math.max(0,(125-rect.top)/Math.max(1,rect.height-innerHeight+125)))
  $('#progress').style.width=pc*100+'%'
}
addEventListener('scroll',progress,{passive:true})
function go(){
  menu(false)
  const hash=decodeURIComponentSafe(location.hash.slice(1))
  const record=entries.get(hash)||entries.get('start')
  const p=record.page
  current=p
  for(const row of visible){
    row.el.hidden=row!==p
    row.anchor.classList.toggle('active',row===p)
    if(row===p)row.anchor.setAttribute('aria-current','page')
    else row.anchor.removeAttribute('aria-current')
  }
  all('#toc details').forEach(el=>el.open=el===p.book)
  aside.scrollTop=Math.max(0,p.anchor.offsetTop-aside.clientHeight/2)
  $('#crumb').textContent=p.id==='start'?'iOS 开发 · 学习路线':(p.isWindows?'Windows 脚本':p.isScript?'Mac 脚本':p.isTG?'Telegram 专题':p.section==='cases'?'故障研讨':'IM 手册')+'　/　'+(shortTitles[p.id]||p.label)
  practice.hidden=!['faq','tg-faq'].includes(p.section)||['sql-review','sql-answer'].includes(p.id)
  for(const node of all('article .show'))node.classList.remove('show')
  setPractice(!practice.hidden&&sheet.classList.contains('quiz'))
  for (const [id,inc] of [['#back',-1],['#forward',1]]){
    const item=visible[p.index+inc],a=$(id)
    a.hidden=!item
    if(!item) continue
    a.textContent=inc<0?'← '+item.label:item.label+' →'
    a.href='#'+item.id
  }
  all('nav a').forEach(a=>a.classList.toggle('current',a.hash==='#'+(p.isTG?'tg-source':p.section)))
  if(entries.has(hash)){
    save('im-last',hash)
    document.title=record.title+' · IM学习研讨'
    const fold=record.node.closest('details.reference')
    if(fold)fold.open=true
    const dest=record.node.matches('h2')||record.node.id===p.id?$('.reader'):record.node
    dest.scrollIntoView({block:'start'})
  } else {
    document.title='IM学习研讨 · iOS 聊天开发与 Telegram 源码'
    scrollTo(0,0)
  }
  const old=entries.get(read('im-last'))
  $('.resume').hidden=!old||old.page===p
  if(old){
    $('.resume').href='#'+old.node.id
    $('.resume').textContent='继续阅读 · '+old.title
  }
  progress()
}
function decodeURIComponentSafe(hash){try{return decodeURIComponent(hash)}catch{return ''}}
addEventListener('hashchange',go)
document.addEventListener('click',e=>{
  const a=e.target.closest('a[href^="#"]')
  if(!a||e.metaKey||e.ctrlKey||e.shiftKey)return
  $('#finder').close()
  if(a.hash===location.hash){e.preventDefault();go()}
})
const field=$('#finder input')
function results(){
  const q=field.value.trim().toLowerCase(),out=$('#matches')
  out.replaceChildren()
  const rank=item=>{
    const title=item.title.toLowerCase()
    if(item.path){
      if(title===q||item.path.toLowerCase()===q)return 5
      if(title.replace(/\.[^.]+$/,'')===q||item.symbol.toLowerCase()===q)return 4
      if(q.includes('.')&&title.includes(q))return 3
    }
    return title.includes(q)&&!item.path?2:0
  }
  const list=q?catalog.filter(item=>(item.title+' '+item.body).toLowerCase().includes(q))
    .sort((a,b)=>rank(b)-rank(a))
    :['tg-files','intro-ack','tg-map','tg-deferred','sql-sql','intro-q-lab'].map(k=>entries.get(k)).filter(Boolean)
  if(!list.length)out.append(make('p','没有匹配项，试试「游标」「气泡」或 Postbox。'))
  for(const {title,body,page,node} of list){
    const a=make('a','',''+node.id)
    const start=Math.max(0,body.toLowerCase().indexOf(q)-22)
    a.append(make('b',title),make('small',(page.isWindows?'Windows':page.isScript?'Mac':page.isTG?'Telegram':'IM')+' · '+(start?'…':'')+body.slice(start,start+93)))
    out.append(a)
  }
}
field.oninput=results
field.onkeydown=e=>{
  if(e.key==='Enter'||e.key==='ArrowDown'){
    e.preventDefault()
    const first=$('#matches a')
    if(e.key==='Enter')first?.click()
    else first?.focus()
  }
}
$('.search').onclick=()=>{
  menu(false)
  results()
  $('#finder').showModal()
  field.select()
}
document.addEventListener('keydown',e=>{
  if((e.metaKey||e.ctrlKey)&&e.key.toLowerCase()==='k'){
    e.preventDefault()
    $('#viewer').close()
    $('.search').click()
  }
  if(e.key==='Escape'){modes(false);menu(false)}
})
for(const el of all('figure button,button.screenshot')){
  el.onclick=()=>{
    const visual=el.querySelector('svg,img').cloneNode(true)
    if(visual.matches('svg'))visual.style.width=Math.max(780,visual.viewBox.baseVal.width*1.25)+'px'
    $('#viewer div').replaceChildren(visual)
    $('#viewer').showModal()
    $('#viewer div').scrollTo(0,0)
  }
}
for(const modal of all('dialog'))modal.onclick=e=>{if(e.target===modal)modal.close()}
go()
try{move=flight($('canvas'))}catch(e){ console.warn(e.message) }
