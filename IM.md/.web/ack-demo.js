import {createAckScene} from './ack-scene.js'

// Each stop describes one observation. The sender learns the result later than the service.
const steps = [
  ['先在手机上显示气泡', '你点了发送。手机在本地保存「我到站了」，给这次发送取名 C7。', 3100],
  ['把 C7 发给消息服务', '消息带着 C7 发出。此时手机还不知道服务器是否已经保存。', 2700],
  ['服务器保存了消息', '服务器给这条消息编号 M81，并记下 C7 对应 M81。以后重试可以查到原结果。', 3800],
  ['回执在路上丢了', '服务器发回「已接受」，但你的手机刚好断网。转圈表示结果未知，消息可能已经发出。', 4300],
  ['对方收到「我到站了」', '服务器把 M81 投递到对方手机。你这边没有收到确认，原气泡仍在转圈。', 3500],
  ['对方回复「好」', '对方把回复发给服务器。你的手机还没连上，暂时看不到这条回复。', 3000],
  ['重连，补拉错过的变化', '你的手机重新鉴权，带着上次的同步进度 40，请求这之后发生的变化。', 3300],
  ['「好」先到，原气泡还在转', '回复可能在说别的事。手机需要找到 C7 对应的正式编号，才能确认这次发送。', 4800],
  ['找到 C7 对应的 M81', '手机更新主键为 17 的原记录，移出待发队列。绿色勾表示服务器已接受，不能推断已读。', 4200],
  ['回执迟到，气泡仍只有一个', '即使又收到一次确认，C7 仍指向原记录。「我到站了」只显示一次。', 3300]
]

const icons = {
  back: 'M6 5v14M19 5 9 12l10 7Z',
  next: 'M18 5v14M5 5l10 7-10 7Z',
  play: 'M6 4l13 8-13 8Z',
  pause: 'M8 5v14M16 5v14',
  replay: 'M3 5v6h6M3 11a9 9 0 1 1 2 7'
}
const icon = name => `<svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"><path d="${icons[name]}"/></svg>`

export function installAckDemo() {
  const figure = document.querySelector('#intro-ack')?.closest('section')?.querySelector('figure')
  if (!figure) return
  const panel = document.createElement('div')
  panel.className = 'ack'
  panel.setAttribute('role', 'group')
  panel.setAttribute('aria-label', '图 1，消息回执丢失演示')
  panel.innerHTML = `
    <div class="ack-head">
      <strong>图 1　回执丢失</strong>
      <div class="ack-switch">
        <button type="button" aria-pressed="true">动态演示</button>
        <button type="button" aria-pressed="false">时序图</button>
      </div>
    </div>
    <div class="ack-demo">
      <div class="ack-stage">
        <canvas aria-hidden="true"></canvas>
        <div class="ack-labels">
          ${['你的手机','消息服务','对方手机'].map(name=>`<div>${name}<span></span></div>`).join('')}
        </div>
      </div>
      <div class="ack-copy" aria-live="polite" aria-atomic="true">
        <div><span class="ack-index"></span><strong></strong></div>
        <div class="ack-caption"></div>
      </div>
      <div class="ack-controls">
        <button type="button" class="ack-prev" title="上一步" aria-label="上一步">${icon('back')}</button>
        <button type="button" class="ack-play"></button>
        <button type="button" class="ack-next" title="下一步" aria-label="下一步">${icon('next')}</button>
        <div class="ack-steps" role="group" aria-label="跳到指定步骤">
          ${steps.map(([title],i)=>`<button type="button" title="${i+1}　${title}" aria-label="第 ${i+1} 步，${title}"></button>`).join('')}
        </div>
        <button type="button" class="ack-replay" title="从头播放" aria-label="从头播放">${icon('replay')}</button>
      </div>
    </div>`
  figure.before(panel)
  panel.append(figure)
  figure.hidden = true

  const find = sel => panel.querySelector(sel)
  const [animate, diagram] = panel.querySelectorAll('.ack-switch button')
  const demo = find('.ack-demo')
  const canvas = find('canvas')
  const labels = [...panel.querySelectorAll('.ack-labels span')]
  const stops = [...panel.querySelectorAll('.ack-steps button')]
  const play = find('.ack-play'), prev = find('.ack-prev'), next = find('.ack-next')
  const reduced = matchMedia('(prefers-reduced-motion: reduce)')
  const last = steps.length - 1
  let scene, index = 0, elapsed = 0, frame = 0, clock = 0
  let visible = false, playing = !reduced.matches, previousAction, currentStep = -1
  const finished = () => index === last && elapsed >= steps[last][2]

  function refresh() {
    if (currentStep !== index) {
      const [title, explanation] = steps[index]
      panel.dataset.step = index + 1
      find('.ack-index').textContent = String(index+1).padStart(2,'0')+' / '+steps.length
      find('.ack-copy strong').textContent = title
      find('.ack-caption').textContent = explanation
      prev.disabled = index === 0
      next.disabled = index === last
      stops.forEach((stop, i) => {
        stop.classList.toggle('done', i < index)
        if (i === index) stop.setAttribute('aria-current','step')
        else stop.removeAttribute('aria-current')
      })
      currentStep = index
    }
    const action = playing ? 'pause' : finished() ? 'replay' : 'play'
    if (previousAction !== action) {
      play.innerHTML = icon(action) + ({pause:'暂停',replay:'重播',play:'播放'})[action]
      previousAction = action
    }
  }

  // Leave a short hold after each flight so its result is readable before the next leg.
  function draw() {
    // Narrow screens can expose the illustration before the controls enter the viewport.
    if (document.hidden || demo.hidden || !canvas.clientWidth) return
    if (scene === undefined) {
      try { scene = createAckScene(canvas) } catch { scene = null }
      panel.dataset.render = scene ? 'three' : 'text'
    }
    const p = reduced.matches || !scene ? 1 : Math.min(1, elapsed / (steps[index][2] * .62))
    const phase = index + p
    const states = [
      phase >= 8.78 ? 'M81 已接受' : phase >= 3.5 ? 'C7 待确认' : index ? 'C7 发送中' : 'C7 待发送',
      phase >= 2.35 ? 'C7 → M81' : '等待保存',
      phase >= 5.22 ? '已回复「好」' : phase >= 4.68 ? '收到 M81' : '等待接收'
    ]
    labels.forEach((label, i) => {
      if (label.textContent !== states[i]) label.textContent = states[i]
    })
    scene?.render(index, p)
  }
  function tick(time) {
    if (clock) elapsed += Math.min(250, time - clock)
    clock = time
    if (elapsed >= steps[index][2]) {
      if (index === last) playing = false
      else { index++; elapsed = 0 }
      refresh()
    }
    draw()
    frame = playing ? requestAnimationFrame(tick) : 0
  }
  function schedule() {
    cancelAnimationFrame(frame)
    frame = clock = 0
    refresh()
    if (document.hidden || demo.hidden) return
    draw()
    if (playing && visible) frame = requestAnimationFrame(tick)
  }
  function seek(i, start = false) {
    index = i
    elapsed = start ? 0 : steps[i][2]
    playing = start
    schedule()
  }
  play.onclick = () => {
    if (finished()) return seek(0, true)
    playing = !playing
    schedule()
  }
  prev.onclick = () => seek(index-1)
  next.onclick = () => seek(index+1)
  find('.ack-replay').onclick = () => seek(0, true)
  stops.forEach((stop, i) => { stop.onclick = () => seek(i) })
  function switchView(showDiagram) {
    figure.hidden = !showDiagram
    demo.hidden = showDiagram
    animate.setAttribute('aria-pressed', !showDiagram)
    diagram.setAttribute('aria-pressed', showDiagram)
    schedule()
  }
  diagram.onclick = () => switchView(true)
  animate.onclick = () => switchView(false)
  new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting && entry.intersectionRatio >= .5
    schedule()
  }, {threshold:[0,.5]}).observe(demo)
  new ResizeObserver(draw).observe(canvas)
  document.addEventListener('visibilitychange', schedule)
  reduced.addEventListener('change', () => {
    if (reduced.matches) playing = false
    schedule()
  })
  addEventListener('pagehide', () => {
    cancelAnimationFrame(frame)
    scene?.dispose()
    scene = undefined
  })
  addEventListener('pageshow', schedule)
  refresh()
}
