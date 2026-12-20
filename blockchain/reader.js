const q = selector => document.querySelector(selector)
const matches = selector => [...document.querySelectorAll(selector)]
const finder=q('#finder'),drawer=q('#drawer'),input=q('#query'),results=q('#results')
function search() {
  const query=input.value.trim().toLowerCase()
  const records=(window.jobsSections||[]).map(([url,book,title,body])=>{
    const at=body.toLowerCase().indexOf(query)
    const score=!query ? (url.endsWith('#start') ? 1 : 0) :
      title.toLowerCase().includes(query) ? 5 : at!==-1 ? 3 : book.toLowerCase().includes(query) ? 1 : 0
    return {url,book,title,body,score,at}
  }).filter(row=>row.score).sort((a,b)=>b.score-a.score)
  results.replaceChildren()
  if(!records.length){
    const p=document.createElement('p')
    p.textContent='没有找到匹配内容。试试“钱包”“运价”或“Gas”。'
    results.append(p)
  }
  for(const {url,book,title,body,at} of records.slice(0,32)){
    const a=document.createElement('a')
    a.href=url
    const label=document.createElement('small'),heading=document.createElement('strong')
    label.textContent=title===book?'篇首':book
    heading.textContent=title
    a.append(label,heading)
    if(query && at>=0){
      const snippet=document.createElement('span')
      const start=Math.max(0,at-29)
      snippet.textContent=(start?'…':'')+body.slice(start,start+83)+(body.length>start+83?'…':'')
      a.append(snippet)
    }
    results.append(a)
  }
}
function openFinder(){
  drawer.close()
  search()
  finder.showModal()
  input.focus()
  input.select()
}
q('#search').onclick=openFinder
q('#menu').onclick=()=>drawer.showModal()
input.oninput=search
input.onkeydown=e=>{
  if(e.key==='Enter'&&!e.isComposing){e.preventDefault();results.querySelector('a')?.click()}
}
for (const panel of [drawer,finder]) {
  panel.addEventListener('click',e=>{
    if(e.target.closest('a')||e.target===panel)panel.close()
  })
}
document.addEventListener('keydown',e=>{
  if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='k'){
    e.preventDefault()
    openFinder()
  }
})
const anchors=matches('article h2[id]'),outline=matches('.outline a')
function progress(){
  const {scrollTop,scrollHeight,clientHeight}=document.documentElement
  q('#meter').style.transform='scaleX('+Math.min(1,scrollTop/Math.max(scrollHeight-clientHeight,1))+')'
  const current=anchors.filter(el=>el.getBoundingClientRect().top<125).at(-1)||anchors[0]
  for(const a of outline) a.classList.toggle('current',a.hash==='#'+current.id)
}
window.addEventListener('scroll',progress,{passive:true})
window.addEventListener('resize',progress)
progress()
for(const sample of matches('.sample')){
  const button=document.createElement('button')
  button.textContent='复制'
  button.onclick=async()=>{
    try{
      await navigator.clipboard.writeText(sample.querySelector('code').textContent)
      button.textContent='已复制'
    }catch{
      const range=document.createRange()
      range.selectNodeContents(sample.querySelector('code'))
      getSelection().removeAllRanges()
      getSelection().addRange(range)
      button.textContent='已选中，请手动复制'
    }
    setTimeout(()=>button.textContent='复制',2400)
  }
  sample.prepend(button)
}
const graphs=matches('pre.mermaid')
if(graphs.length){
  const media=matchMedia('(prefers-color-scheme: dark)')
  const source=graphs.map(g=>g.textContent.trim())
  const script=document.createElement('script')
  script.src='mermaid.min.js'
  window.mermaid={startOnLoad:false}
  script.onload=()=>{
    let count=0
    async function draw(){
      const version=++count
      mermaid.initialize({startOnLoad:false,securityLevel:'strict',theme:media.matches?'dark':'neutral',
        fontFamily:'system-ui, sans-serif',flowchart:{htmlLabels:false}})
      for(const [i,el] of graphs.entries()){
        try{
          const {svg}=await mermaid.render('g'+version+'x'+i,source[i])
          if(version!==count)return
          el.innerHTML=svg
        }catch{el.textContent=source[i]}
      }
      progress()
    }
    media.addEventListener('change',draw)
    draw()
  }
  document.head.append(script)
}
