// Only the local SequenceSpan decision is modeled. No account or network is involved.
export function installLab(){
  const target=document.getElementById('tg-pts')
  if (!target) return
  const lab=document.createElement('div')
  lab.className='lab'
  lab.innerHTML=`<strong>试算一次更新</strong>
    <div class="fields">
      <label>本地进度<input value="100" type="number" min="0" max="2147483647" required></label>
      <label>收到的 pts<input value="101" type="number" min="0" max="2147483647" required></label>
      <label>pts_count<input value="2" type="number" min="1" max="2147483647" required></label>
    </div>
    <label><input type="checkbox"> 同一批里，之前已出现缺口</label>
    <output aria-live="polite"></output>
    <button>恰好接上</button><button>重复</button><button>缺一条</button><button>部分重叠</button>`
  const [local,end,count,hole]=lab.querySelectorAll('input')
  const recompute=()=>{
    const [l,p,c]=[local,end,count].map(e=>e.valueAsNumber)
    const gap='gap · 暂缓并补差'
    const choice=l>=p?'alreadyApplied · 已处理':!hole.checked&&l===p-c?'apply · 应用本次更新':gap
    const text=l>=p?'本地已经到过 '+p+'。':hole.checked?'此前已出现缺口，先等缺失的更新。':'从 '+p+' − '+c+' = '+(p-c)+' 接续，本地停在 '+l+'。'
    lab.querySelector('output').textContent=lab.querySelector(':invalid')||c>p?
      '请输入非负的 32 位有符号整数，计数需在 1 和收到的 pts 之间。':choice+'。'+text
  }
  lab.addEventListener('input',recompute)
  lab.querySelectorAll('button').forEach((button,i)=>button.onclick=()=>{
    const [p,c]=[[101,1],[100,1],[102,1],[101,2]][i]
    local.value=100
    end.value=p
    count.value=c
    hole.checked=false
    recompute()
  })
  recompute()
  target.nextElementSibling.after(lab)
}
