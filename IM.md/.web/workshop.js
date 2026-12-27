// Build navigation from the same choices that Markdown readers see.
export function installCases(entries){
  const table=document.querySelector('#cases').closest('section').querySelector('table')
  const rows=[...table.tBodies[0].rows]
  const buttons=document.querySelector('.topics')
  const links=document.querySelector('.examples')
  const targets=new Map()
  function select(index){
    for(const [i,btn] of [...buttons.children].entries())btn.setAttribute('aria-pressed',String(index===i))
    links.replaceChildren(...[...rows[index].querySelectorAll('a')].map(el=>el.cloneNode(true)))
  }
  rows.forEach((row,i)=>{
    const btn=document.createElement('button')
    btn.textContent=row.cells[0].textContent
    btn.onclick=()=>select(i)
    buttons.append(btn)
    for(const a of row.querySelectorAll('a'))targets.set(a.hash.slice(1),i)
  })
  table.className='case-index'
  select(0)
  for(const [id,i] of targets){
    const rec=entries.get(id)
    if(!rec)throw Error('缺少案例 '+id)
    const section=rec.page.el
    if(rec.page.id!==id)continue
    const path=document.createElement('div')
    path.className='case-path'
    const all=document.createElement('a')
    all.href='#cases'
    all.textContent='全部问题'
    path.append(all,'　/　',rows[i].cells[0].textContent)
    rec.node.before(path)
    if(!id.startsWith('case-'))continue
    section.classList.add('case-study')
    const exercise=exercises[id]
    if(exercise)exercise(section)
  }
}

function interactive(section,title){
  const el=document.createElement('div')
  el.className='exercise'
  el.setAttribute('role','group')
  el.setAttribute('aria-label',title)
  el.innerHTML='<strong></strong><div class="trial-buttons"></div><output aria-live="polite"></output><p></p>'
  el.querySelector('strong').textContent=title
  const actions=el.querySelector('.trial-buttons')
  const output=el.querySelector('output'),note=el.querySelector('p')
  const show=(value,hint)=>{
    output.textContent=value
    note.textContent=hint
  }
  const add=(text,onclick)=>{
    const button=document.createElement('button')
    button.textContent=text
    button.onclick=onclick
    actions.append(button)
    return button
  }
  section.querySelector(':scope > details:last-of-type').after(el)
  return {actions,add,show}
}

function unread(section){
  const {add,show}=interactive(section,'自己安排已读通知的顺序')
  let last, naive, received
  function draw(hint){
    const actual=received.filter(n=>n>last).length
    show('每次减一　'+naive+' 条　　 按位置算　'+actual+' 条',
      '手机读到 '+last+'，已收到 '+received.at(-1)+'。'+hint)
  }
  function reset(){
    last=51
    naive=1
    received=[51,52]
    next.disabled=false
    draw('先让 53 到，再连点两次「读到 52」。')
  }
  const next=add('收到 53',()=>{
    next.disabled=true
    received.push(53)
    naive++
    draw('这条还没人读，红点应该保留。')
  })
  for(const position of [52,51])add('读到 '+position,()=>{
    const previous=last
    naive=Math.max(0,naive-1)
    last=Math.max(last,position)
    draw(position>previous?'已读范围向前一步。':position===previous?'同一份通知来了两遍，已读范围没变。':'迟到的旧进度不能让已读位置倒退。')
  })
  add('重来',reset)
  reset()
}

function framing(section){
  const {actions,show}=interactive(section,'把同一段字节流切成两次回调')
  const bytes=Uint8Array.of(3,0xe5,0xa5,0xbd,1,0x41)
  const cut=document.createElement('input')
  cut.type='range'
  cut.min=1
  cut.max=5
  cut.value=2
  cut.setAttribute('aria-label','第一次交给回调的字节数')
  actions.append(cut)
  const hex=b=>Array.from(b,n=>n.toString(16).toUpperCase().padStart(2,'0')).join(' ')
  cut.oninput=()=>{
    const a=bytes.slice(0,cut.valueAsNumber), b=bytes.slice(cut.valueAsNumber)
    const pending=[],read=[]
    function receive(chunk){
      pending.push(...chunk)
      while(pending.length&&pending.length>=pending[0]+1){
        const length=pending.shift()
        read.push(new TextDecoder('utf-8',{fatal:true}).decode(Uint8Array.from(pending.splice(0,length))))
      }
    }
    receive(a)
    const first=read.length?'读出「好」':'还不能读出完整的字'
    const left=pending.length
    receive(b)
    show(hex(a)+'　│　'+hex(b),'第一次'+first+'，留下 '+left+' 个字节。接上第二段后，依次得到「'+read.join('」「')+'」，剩余 '+pending.length+' 个字节。')
  }
  cut.oninput()
}

function connection(section){
  const {add,show}=interactive(section,'手动触发连接的回调')
  let active,online,unchecked
  function draw(hint){
    show('直接改状态　'+(unchecked?'在线':'离线')+'　　 核对编号　'+(online?'在线':'离线'),hint)
  }
  const reset=()=>{
    active=11
    online=unchecked=true
    start.disabled=false
    old.disabled=current.disabled=true
    draw('现在用的是 Wi-Fi 连接 11。先连上蜂窝，再让旧回调到达。')
  }
  const start=add('12 认证成功',()=>{
    active=12
    online=unchecked=true
    start.disabled=true
    old.disabled=current.disabled=false
    draw('当前连接换成了 12。此时 11 的关闭回调还没到。')
  })
  function close(id,button){
    button.disabled=true
    unchecked=false
    if(id===active)online=false
    draw(id===active?'12 真的断了，需要重连。':'关闭的是 11。它只能清理自己的资源，不能替 12 宣布断线。')
  }
  const old=add('11 关闭',()=>close(11,old))
  const current=add('12 关闭',()=>close(12,current))
  add('重来',reset)
  reset()
}

const exercises={'case-unread':unread,'case-bytes':framing,'case-socket':connection}

// A single decision at timeout, with both possible server histories.
export function installRetry(){
  const panel=document.querySelector('.ack')
  const lab=document.createElement('div')
  lab.className='retry'
  lab.setAttribute('role','group')
  lab.setAttribute('aria-label','模拟一次发送超时')
  lab.innerHTML=`
    <strong>换你处理这次超时</strong>
    <p>假设后台能认出同一个发送编号，只会保存一次。你还没拿到结果，会选下面哪一种？</p>
    <div class="retry-actions">
      <button>换个编号再发</button><button>用原编号重试</button><button>先查发送结果</button>
    </div>
    <div class="outcomes" aria-live="polite">
      <div><small>请求没到服务器</small><div></div><p></p></div>
      <div><small>已保存，回执丢了</small><div></div><p></p></div>
    </div>
    <label><input type="checkbox">改成后台不检查重复请求</label>
    <output aria-live="polite"></output>`
  let action=-1
  const buttons=[...lab.querySelectorAll('button')]
  const dedup=lab.querySelector('input')
  function render(){
    buttons.forEach((b,i)=>b.setAttribute('aria-pressed',String(i===action)))
    for(const [i,col] of [...lab.querySelectorAll('.outcomes>div')].entries()){
      const messages=col.querySelector('div')
      messages.replaceChildren()
      const stored=i===1
      const resend=action===0||action===1
      const duplicate=stored&&resend&&(action===0||dedup.checked)
      const count=duplicate?2:stored||resend?1:0
      for(let n=0;n<count;n++){
        const bubble=document.createElement('span')
        bubble.textContent='我到站了'
        messages.append(bubble)
      }
      if(!count)messages.textContent='还没有消息'
      col.querySelector('p').textContent=count+' 条'+(duplicate?' · 朋友收到了两遍':action===2&&!stored?' · 这次只查询，未补发':'')
    }
    lab.querySelector('output').textContent=action<0?'上面是处理前的两种可能。手机看到的都是超时。':
      action===2?'查询不会增加消息。能查到就更新原气泡。查不到时先确认旧请求是否还在处理，不能凭一次空结果就断定失败。':
      action===0?'服务器看见两个不同的编号，会当成两次点击。右边就多出了一条。':
      dedup.checked?'编号一样也会多发。只有服务器真的拿这个编号查重，才能挡住第二次写入。':
      '左边这次补上了，右边找回原结果。试试把上面的查重关掉，再看同一个编号还管不管用。'
  }
  buttons.forEach((b,i)=>b.onclick=()=>{action=i;render()})
  dedup.onchange=render
  panel.after(lab)
  render()
}

// The section introduction stays readable; each deep dive keeps its original URL.
export function groupReference(section){
  const headings=[...section.querySelectorAll(':scope > h4')]
  if(headings.length<2)return
  for(const h of headings){
    const fold=document.createElement('details')
    fold.className='reference'
    const summary=document.createElement('summary')
    h.before(fold)
    fold.append(summary)
    summary.append(h)
    while(fold.nextElementSibling&&!fold.nextElementSibling.matches('h4'))fold.append(fold.nextElementSibling)
  }
}
