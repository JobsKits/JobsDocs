export function viewer() {
  const dialog = document.querySelector('#viewer'),
    port = dialog.querySelector('#viewport')
  const [minus, plus, fit] = dialog.querySelectorAll('button')
  const pointers = new Map()
  let scale = 1,
    x = 0,
    y = 0,
    model
  function draw() {
    const maxX = port.clientWidth * (scale - 1),
      maxY = port.clientHeight * (scale - 1)
    x = Math.min(0, Math.max(-maxX, x))
    y = Math.min(0, Math.max(-maxY, y))
    model.style.transform = 'translate(' + x + 'px,' + y + 'px) scale(' + scale + ')'
    minus.disabled = scale === 1
    plus.disabled = scale === 12
  }
  function zoom(ratio, cx = port.clientWidth / 2, cy = port.clientHeight / 2) {
    const value = Math.min(12, Math.max(1, scale * ratio))
    x = cx - ((cx - x) * value) / scale
    y = cy - ((cy - y) * value) / scale
    scale = value
    draw()
  }
  minus.onclick = () => zoom(0.8)
  plus.onclick = () => zoom(1.25)
  fit.onclick = () => zoom(0)
  document.querySelectorAll('.zoom').forEach(
    (button) =>
      (button.onclick = () => {
        model = button.firstElementChild
        const origin = document.createComment('diagram')
        model.replaceWith(origin)
        port.append(model)
        dialog.showModal()
        fit.click()
        port.focus()
        dialog.onclose = () => {
          pointers.clear()
          origin.replaceWith(model)
          model = null
        }
      }),
  )
  addEventListener('resize', () => {
    if (model) draw()
  })
  port.onwheel = (e) => {
    e.preventDefault()
    const rect = port.getBoundingClientRect()
    zoom(Math.exp(-e.deltaY * 0.002), e.clientX - rect.left, e.clientY - rect.top)
  }
  port.onpointerdown = (e) => {
    if (e.button > 1) return
    e.preventDefault()
    port.setPointerCapture(e.pointerId)
    pointers.set(e.pointerId, e)
  }
  port.onpointermove = (e) => {
    const prev = pointers.get(e.pointerId)
    if (!prev) return
    pointers.set(e.pointerId, e)
    const other = [...pointers.values()].find((p) => p !== e)
    const rect = port.getBoundingClientRect()
    if (other) {
      const dist = (p) => Math.hypot(p.clientX - other.clientX, p.clientY - other.clientY)
      x += (e.clientX - prev.clientX) / 2
      y += (e.clientY - prev.clientY) / 2
      zoom(
        dist(e) / Math.max(1, dist(prev)),
        (e.clientX + other.clientX) / 2 - rect.left,
        (e.clientY + other.clientY) / 2 - rect.top,
      )
    } else if (e.buttons === 4)
      zoom(Math.exp((prev.clientY - e.clientY) * 0.012), e.clientX - rect.left, e.clientY - rect.top)
    else {
      x += e.clientX - prev.clientX
      y += e.clientY - prev.clientY
      draw()
    }
  }
  port.onlostpointercapture = port.onpointerup = port.onpointercancel = (e) => pointers.delete(e.pointerId)
  dialog.onkeydown = (e) => {
    if (e.key === '+' || e.key === '=') zoom(1.25)
    else if (e.key === '-') zoom(0.8)
    else if (e.key === '0') zoom(0)
    else if (e.key.startsWith('Arrow')) {
      const [dx, dy] = { Left: [1, 0], Right: [-1, 0], Up: [0, 1], Down: [0, -1] }[e.key.slice(5)]
      x += dx * 50
      y += dy * 50
      draw()
    } else return
    e.preventDefault()
  }
}
