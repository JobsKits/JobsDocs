const one=s=>document.querySelector(s)
const all=s=>Array.from(document.querySelectorAll(s))
const desktop=matchMedia('(min-width:851px)')
const system=matchMedia('(prefers-color-scheme:dark)')
const side=one('#side')
const menus=all('[data-case]')
const headings=all('article h2,article h3')
const chapters=all('.chapter')
const themeOptions=all('[data-choice]')
let theme=document.documentElement.dataset.theme||'auto'
function setTheme(){
  document.documentElement.dataset.theme=theme==='auto'?(system.matches?'dark':'light'):theme
  themeOptions.forEach(b=>b.setAttribute('aria-pressed',b.dataset.choice===theme))
}
system.addEventListener('change',setTheme)
setTheme()
themeOptions.forEach(b=>b.onclick=()=>{
  theme=b.dataset.choice
  try{localStorage.setItem('bazel.theme',theme)}catch{}
  setTheme()
  one('#appearance').close()
})
one('#theme').onclick=()=>one('#appearance').showModal()
all('[data-close]').forEach(b=>b.onclick=()=>b.closest('dialog').close())
all('dialog').forEach(d=>d.addEventListener('click',e=>{
  if(e.target!==d)return
  const r=d.getBoundingClientRect()
  if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)d.close()
}))

// 每个按钮独立与原始输入相比，避免前一次的操作影响本次推理。
const samples={
  first:['author body preview','小林：我到站了','没有旧结果。先处理署名和正文，再拼成通知。'],
  edit:['body preview','小林：我在东门','正文变了，署名没变。只需重做正文和拼接。'],
  name:['author preview','小周：我到站了','只换了发件人。沿用正文，重新生成署名和通知。'],
  newline:['body','小林：我到站了','行尾从 LF 换成 CRLF。去掉行尾后内容相同，跳过拼接。'],
  same:['','小林：我到站了','输入和规则都没变，三步都可以复用。']
}
function play(key){
  const [list,output,hint]=samples[key]
  const ran=new Set(list.split(' ').filter(Boolean))
  menus.forEach(b=>b.setAttribute('aria-pressed',key===b.dataset.case))
  const svg=one('.model')
  svg.classList.remove('play')
  for(const id of ['author','body','preview']){
    const active=ran.has(id)
    one('#'+id).classList.toggle('used',!active)
    one('#'+id+' .state').textContent=({author:'署名',body:'正文',preview:'拼接'})[id]+(active?' · 执行':' · 复用')
  }
  for(const [edge,task] of [['a','author'],['b','body']]){
    one('#path-'+edge).classList.toggle('used',!(ran.has(task)&&ran.has('preview')))
  }
  const label=document.createElement('strong')
  label.textContent=output+'　 · 　执行 '+ran.size+' / 3 步'
  one('#result').replaceChildren(label,hint)
  void svg.getBoundingClientRect()
  svg.classList.add('play')
}
menus.forEach(b=>b.onclick=()=>play(b.dataset.case))
play('edit')

all('[data-zip]').forEach(a=>{
  a.href=one('#zip').href
  a.download='lab.zip'
})
if(location.pathname.includes('/jobs-html/docs/')){
  all('a.im').forEach(a=>a.setAttribute('href',a.getAttribute('href').replace('../IM.md/','../IM/')))
}
all('.codebar button').forEach(button=>button.onclick=async()=>{
  const code=button.closest('.snippet').querySelector('code')
  let ok=false
  try{
    await navigator.clipboard.writeText(code.textContent.trimEnd())
    ok=true
  }catch{
    const range=document.createRange()
    range.selectNodeContents(code)
    window.getSelection().removeAllRanges()
    window.getSelection().addRange(range)
    try{ok=document.execCommand('copy')}catch{}
  }
  button.textContent=ok?'已复制':'已选中，请手动复制'
  setTimeout(()=>button.textContent='复制',2200)
})
all('figure button').forEach(b=>b.onclick=()=>{
  // 使用同一份 SVG，避免重复的 marker ID 串到原图。
  const svg=b.querySelector('svg')
  const zoom=one('#zoom')
  const box=one('.diagram')
  const {width,height}=svg.viewBox.baseVal
  box.append(svg)
  zoom.showModal()
  svg.style.width=Math.max(width*1.65,box.clientWidth-32)+'px'
  svg.style.minWidth=height>width?'400px':'820px'
  zoom.onclose=()=>{
    svg.style.removeProperty('width')
    svg.style.removeProperty('min-width')
    b.append(svg)
  }
})

const searchData=headings.map(h=>{
  let s=h.nextElementSibling
  let body=''
  while(s&&!s.matches('h2,h3')){
    if(!s.matches('figure'))body+=' '+s.textContent.trim()
    s=s.nextElementSibling
  }
  return {id:h.id,title:h.textContent,body:body.replace(/\s+/g,' ')}
})
function matchText(){
  const q=one('#term').value.trim().toLowerCase()
  const results=one('#matches')
  results.replaceChildren()
  const scores=searchData.map(row=>({...row,pos:row.body.toLowerCase().indexOf(q),hit:row.title.toLowerCase().includes(q)}))
    .filter(row=>q?row.hit||row.pos>=0:one('#'+row.id).matches('h2'))
    .sort((a,b)=>Number(b.hit)-Number(a.hit))
  for(const item of scores){
    const a=document.createElement('a')
    a.href='#'+item.id
    a.textContent=item.title
    if(q&&item.pos>=0){
      const small=document.createElement('small')
      small.textContent=(item.pos>23?'…':'')+item.body.slice(Math.max(0,item.pos-22),item.pos+58)
      a.append(small)
    }
    a.onclick=()=>one('#find').close()
    results.append(a)
  }
  if(!scores.length)results.textContent='没有匹配结果，试试「依赖」或「Telegram」。'
}
function openFind(){
  if(one('dialog[open]'))return
  setMenu(false)
  matchText()
  one('#find').showModal()
  one('#term').select()
}
one('#search').onclick=openFind
one('#term').oninput=matchText
one('#term').onkeydown=e=>{
  if(e.key==='Escape'){
    e.preventDefault()
    one('#find').close()
    return
  }
  if(e.key==='Enter')one('#matches a')?.click()
  if(e.key==='ArrowDown')one('#matches a')?.focus()
}
function setMenu(open){
  one('#menu').setAttribute('aria-expanded',open)
  document.body.classList.toggle('open',open)
  one('#shade').hidden=!open
  for(const item of all('header,.hero,article'))item.inert=open
  if(open)one('#closemenu').focus({preventScroll:true})
}
one('#menu').onclick=()=>setMenu(true)
one('#closemenu').onclick=one('#shade').onclick=()=>{setMenu(false);one('#menu').focus()}
side.addEventListener('click',e=>{if(e.target.closest('a'))setMenu(false)})
desktop.addEventListener('change',()=>setMenu(false))
document.addEventListener('keydown',e=>{
  if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='k'){e.preventDefault();openFind()}
  if(e.key==='Escape'&&document.body.classList.contains('open'))one('#closemenu').click()
})
let active=''
function update(){
  const length=document.documentElement.scrollHeight-innerHeight
  one('#progress').style.transform='scaleX('+Math.max(0,Math.min(1,scrollY/length))+')'
  const item=scrollY>=length-2?headings.at(-1):headings.findLast(h=>h.getBoundingClientRect().top<=145)||headings[0]
  if(item.id===active)return
  active=item.id
  const a=one('#toc a[href="#'+active+'"]')
  const chapter=a.closest('.chapter')
  chapters.forEach(c=>c.classList.toggle('current',c===chapter))
  all('#toc a[aria-current]').forEach(el=>el.removeAttribute('aria-current'))
  a.setAttribute('aria-current','location')
  all('.top a').forEach(el=>el.classList.toggle('current',el.hash===chapter.querySelector('a').hash))
  const r=a.getBoundingClientRect(),s=side.getBoundingClientRect()
  if(r.top<s.top+55||r.bottom>s.bottom-25)side.scrollTop+=r.top-s.top-side.clientHeight*.4
}
window.addEventListener('scroll',update,{passive:true})
window.addEventListener('resize',update)
window.addEventListener('load',update)
update()
