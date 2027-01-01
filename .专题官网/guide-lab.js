import { tint } from './code.js'

const $ = (selector) => document.querySelector(selector)
const actions = [
  'trio-start',
  'trio-algorithm',
  'trio-window',
  'trio-menu',
  'trio-settings',
  'trio-files',
  'trio-save',
]

export function guideLab({ examples, topics, name, color }) {
  let index = 0,
    draw,
    text
  const mac = name === 'macOS'
  const root = document.documentElement
  root.style.setProperty('--topic', color)
  document.addEventListener(
    'toggle',
    (e) => {
      if (e.target.matches('article details[open]')) {
        e.target.querySelectorAll('pre code').forEach(tint)
      }
    },
    true,
  )
  $('#kicker').textContent = 'JobsDocs  /  ' + name
  $('#tools').innerHTML =
    '<div><div class="choices"></div><p class="explain"></p><a class="chapter-link"></a></div>' +
    '<div class="snippet"><div class="codebar"><span></span><button data-copy data-t="copy"></button></div>' +
    '<pre tabindex="0"><code></code></pre></div>'
  const selector = document.createElement('select')
  const groups = new Map()
  if (mac) {
    for (const id of actions) {
      const snippets = []
      let el = document.getElementById(id).nextElementSibling
      while (el && !el.matches('h2,h3')) {
        if (el.matches('details')) snippets.push(el)
        el = el.nextElementSibling
      }
      groups.set(id, snippets)
      selector.add(new Option('', id))
    }
    selector.onchange = () => choose(index)
    $('#tools .choices').before(selector)
  }
  const buttons = examples.map(({ label }, n) => {
    const b = document.createElement('button')
    b.textContent = label
    b.onclick = () => choose(n)
    $('#tools .choices').append(b)
    return b
  })
  for (const topic of topics) {
    if (topic.name === name) continue
    const link = document.createElement('a')
    link.href = topic.href
    link.textContent = topic.name
    $('#shortcuts').append(link)
  }
  const go = $('#tools .chapter-link')
  $('#tools .explain').lang = 'zh-Hans'
  function choose(next) {
    index = (next + examples.length) % examples.length
    const example = examples[index]
    const detail = groups.get(selector.value)?.[index]
    buttons.forEach((b, n) => b.setAttribute('aria-pressed', index === n))
    $('#stageLabel').textContent = buttons[index].textContent
    $('#formula').textContent = example.api
    $('#tools .explain').textContent = detail
      ? detail.querySelector('summary').textContent.split('｜').at(-1)
      : example.note
    $('#tools .codebar span').textContent = detail
      ? buttons[index].textContent + ' · ' + selector.selectedOptions[0].text
      : example.file
    const code = $('#tools code')
    code.textContent = detail ? detail.querySelector('pre code').textContent : example.code
    delete code.dataset.tinted
    tint(code)
    $('#tools pre').scrollTop = 0
    go.textContent = text.chapter + ' →'
    go.href = '#' + (selector.value || example.id)
    draw?.(index)
  }
  const model = $('.model')
  $('#back').onclick = () => choose(index - 1)
  $('#forward').onclick = () => choose(index + 1)
  model.onclick = () => choose(index + 1)
  model.onkeydown = (e) => {
    if (['ArrowLeft', 'ArrowRight'].includes(e.key)) {
      e.preventDefault()
      choose(index + (e.key === 'ArrowLeft' ? -1 : 1))
    }
  }
  let x
  model.ontouchstart = (e) => {
    x = e.touches[0].clientX
  }
  model.ontouchend = (e) => {
    const dx = e.changedTouches[0].clientX - x
    if (Math.abs(dx) > 42) {
      e.preventDefault()
      choose(index + (dx > 0 ? -1 : 1))
    }
  }
  return {
    localize(t) {
      text = t
      buttons.forEach((b, i) => (b.textContent = t.labels[i]))
      if (mac) {
        selector.setAttribute('aria-label', t.lab)
        t.actions.forEach((item, i) => (selector.options[i].text = item))
      }
      choose(index)
    },
    shortcutsFor() {},
    openTask() {
      return false
    },
    expand(doc, id) {
      const set = groups.get(id)
      if (!set) return
      selector.value = id
      choose(index)
      set[index].open = true
    },
    setDraw(fn) {
      draw = fn
      draw(index)
    },
  }
}
