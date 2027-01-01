import { scene, illustrate } from './scene.js'
import { labs } from './labs.js'
import { guideLab } from './guide-lab.js'
import { viewer } from './viewer.js'

const $ = (q) => document.querySelector(q),
  $$ = (q) => Array.from(document.querySelectorAll(q))
const root = document.documentElement
const { books, ui, kind, zip, guide } = JSON.parse($('#data').textContent)
const languages = {
  zh: '🇨🇳 简体中文',
  zhHant: '🇨🇳 繁體中文',
  bo: '🇨🇳 བོད་ཡིག',
  en: '🇺🇸 English',
  ja: '🇯🇵 日本語',
  fr: '🇫🇷 Français',
  es: '🇪🇸 Español',
  de: '🇩🇪 Deutsch',
  ru: '🇷🇺 Русский',
  ko: '🇰🇷 한국어',
}
const modes = ['system', 'light', 'dark'],
  locales = ['system', ...Object.keys(languages)]
const system = matchMedia('(prefers-color-scheme: dark)')
const pref = (key) => 'JobsKits.site.' + key
function stored(key, list) {
  try {
    const value = localStorage.getItem(pref(key))
    if (list.includes(value)) return value
  } catch {}
  return 'system'
}
const prefs = { theme: stored('theme', modes), language: stored('language', locales) }
function language() {
  if (prefs.language !== 'system') return prefs.language
  for (const name of navigator.languages || [navigator.language]) {
    if (/^zh(-|$)/i.test(name)) return /Hant|TW|HK|MO/i.test(name) ? 'zhHant' : 'zh'
    const lang = name.split('-')[0].toLowerCase()
    if (languages[lang]) return lang
  }
  return 'en'
}
function esc(s) {
  return s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;')
}
function download(data, name) {
  const blob = new Blob([Uint8Array.from(atob(data), (c) => c.charCodeAt(0))])
  const a = document.createElement('a')
  a.href = URL.createObjectURL(blob)
  a.download = name
  a.click()
  setTimeout(() => URL.revokeObjectURL(a.href), 10000)
}
const getPackage = () => download(zip, 'JobsExchangeLab.zip')
const lab = guide ? guideLab(guide) : labs(kind, getPackage)
const docs = $$('article')
const sections = $$('main section')
const byId = (id) => document.getElementById(id)
let book = books[0],
  chapter = book.chapters[1],
  t,
  opened
function appearance() {
  root.dataset.mode = prefs.theme === 'system' ? (system.matches ? 'dark' : 'light') : prefs.theme
  if (t) labels()
}
function labels() {
  for (const key of ['theme', 'language']) {
    const label = t[key] + ' · ' + (key === 'theme' ? t[prefs.theme] : languages[prefs.language] || t.system)
    $('#' + key).title = label
    $('#' + key).setAttribute('aria-label', label)
  }
}
const menu = $('#prefs')
function hidePrefs(restore = false) {
  if (!opened) return
  const old = opened
  opened = null
  menu.classList.remove('show')
  menu.inert = true
  old.setAttribute('aria-expanded', 'false')
  if (restore) old.focus()
  setTimeout(() => {
    if (!opened) menu.hidden = true
  }, 180)
}
function place() {
  if (!opened) return
  const rect = opened.getBoundingClientRect()
  menu.style.top = rect.bottom + 'px'
  menu.style.left = Math.max(6, rect.right - menu.offsetWidth) + 'px'
  menu.style.maxHeight = Math.max(70, innerHeight - rect.bottom - 12) + 'px'
}
function choose(button) {
  if (opened === button) return hidePrefs(true)
  hidePrefs()
  nav(false)
  opened = button
  const key = opened.id
  button.setAttribute('aria-expanded', 'true')
  menu.replaceChildren()
  for (const value of key === 'theme' ? modes : locales) {
    const item = document.createElement('button')
    item.textContent = languages[value] || t[value]
    item.setAttribute('aria-pressed', value === prefs[key])
    item.onclick = () => {
      prefs[key] = value
      try {
        localStorage.setItem(pref(key), value)
      } catch {}
      hidePrefs(true)
      if (key === 'theme') appearance()
      else translate()
    }
    menu.append(item)
  }
  menu.hidden = false
  menu.inert = false
  place()
  menu.classList.add('show')
  menu.querySelector('[aria-pressed=true]').focus({ preventScroll: true })
}
function nav(isOpen) {
  $('#nav').classList.toggle('open', isOpen)
  $('#hamburger').setAttribute('aria-expanded', isOpen)
}
$('#hamburger').onclick = () => {
  hidePrefs()
  nav(!$('#nav').classList.contains('open'))
}
for (const id of ['theme', 'language']) $('#' + id).onclick = (e) => choose(e.currentTarget)
menu.onkeydown = (e) => {
  const list = [...menu.children],
    i = list.indexOf(document.activeElement)
  const next = {
    ArrowDown: (i + 1) % list.length,
    ArrowUp: (i - 1 + list.length) % list.length,
    Home: 0,
    End: list.length - 1,
  }[e.key]
  if (next !== undefined) {
    e.preventDefault()
    list[next].focus()
  }
}
document.addEventListener('pointerdown', (e) => {
  if (!e.target.closest('#theme,#language,#prefs')) hidePrefs()
  if (!e.target.closest('#hamburger,#nav')) nav(false)
})
document.addEventListener('focusin', (e) => {
  if (opened && !menu.contains(e.target) && opened !== e.target) hidePrefs()
})
system.addEventListener('change', appearance)
window.addEventListener('languagechange', () => {
  if (prefs.language === 'system') translate()
})
function translate() {
  const lang = language()
  t = ui[lang]
  root.lang = { zh: 'zh-Hans', zhHant: 'zh-Hant' }[lang] || lang
  document.title = t.title + ' · JobsDocs'
  lab.localize(t, book.prefix, lang)
  $$('[data-t]').forEach((el) => (el.textContent = t[el.dataset.t]))
  $$('[data-label]').forEach((el) => {
    el.setAttribute('aria-label', t[el.dataset.label])
    el.title = t[el.dataset.label]
  })
  $$('.zoom').forEach((el) =>
    el.setAttribute('aria-label', t.enlarge + ' ' + (el.firstElementChild.alt || '')),
  )
  labels()
  $('#finder input').placeholder = t.match
  $('#db').textContent = t.db || ''
  $('#files').replaceChildren()
  for (const item of books) {
    const button = document.createElement('button')
    button.textContent = t.download + ' · ' + item.version + ' ↓'
    button.onclick = () => download(item.source, item.file)
    $('#files').append(button)
  }
  for (const { name, data } of guide?.files || []) {
    const button = document.createElement('button')
    const label = guide.examples.find((x) => x.archive === name)?.label
    button.textContent = (label ? label + ' · ' : '') + name + ' ↓'
    button.onclick = () => download(data, name)
    $('#files').append(button)
  }
  if (zip) {
    const button = document.createElement('button')
    button.textContent = t.package + ' ↓'
    button.onclick = getPackage
    button.className = 'download'
    $('#files').append(button)
  }
  if ($('#finder').open) search()
  showChapter()
  measure()
}
const toc = $('#toc')
function showChapter() {
  const i = book.chapters.indexOf(chapter)
  if (guide) $('#begin').href = '#' + book.chapters[1].id
  for (const doc of docs) doc.hidden = doc.dataset.chapter !== chapter.id
  const compact = (s) => esc(s.replace(/^[一二三四五六七八九十]+、/, '').replace(/^第.部分 /, ''))
  toc.innerHTML = book.chapters
    .map((c, n) => {
      const subs =
        c === chapter
          ? '<div class="sub">' +
            c.sub.map((s) => '<a href="#' + s.id + '">' + esc(s.title) + '</a>').join('') +
            '</div>'
          : ''
      return (
        '<a ' +
        (c === chapter ? 'class="active" aria-current="page" ' : '') +
        'href="#' +
        c.id +
        '"><span>' +
        String(n).padStart(2, '0') +
        '</span>' +
        compact(c.title) +
        '</a>' +
        subs
      )
    })
    .join('')
  const active = toc.querySelector('.active')
  if (active && $('aside').clientHeight) $('aside').scrollTop = Math.max(0, active.offsetTop - 55)
  const pager = $('.pager')
  pager.innerHTML =
    (i > 0 ? '<a href="#' + book.chapters[i - 1].id + '">← ' + t.prev + '</a>' : '<span></span>') +
    '<small>' +
    (i + 1) +
    ' / ' +
    book.chapters.length +
    '</small>' +
    (i + 1 < book.chapters.length
      ? '<a href="#' + book.chapters[i + 1].id + '">' + t.next + ' →</a>'
      : '<a href="#downloads">' + t.resources + ' →</a>')
  $('#versions').hidden = books.length < 2
  $$('#versions button').forEach((b, j) => b.setAttribute('aria-pressed', book === books[j]))
  lab.shortcutsFor(book.prefix)
  measure()
}
for (const version of books) {
  const b = document.createElement('button')
  b.textContent = version.version
  b.onclick = () => {
    const i = book.chapters.indexOf(chapter)
    const target = version.chapters[i] || version.chapters[1]
    if (version === book) return
    navigate(target.id)
  }
  $('#versions').append(b)
}
const toggle = $('#tocToggle')
toggle.onclick = () => toggle.setAttribute('aria-expanded', toggle.getAttribute('aria-expanded') !== 'true')
function restoreAnchor() {
  let id
  try {
    id = decodeURIComponent(location.hash.slice(1))
  } catch {
    return
  }
  if (!id) return
  if (id.startsWith('task-') && lab.openTask(id.slice(5))) id = 'lab'
  if (id === '子网掩码图解教程') id = 'home'
  const target = byId(id)
  if (!target) return
  const doc = target.closest('article')
  if (doc && doc.hidden) {
    book = books.find((b) => b.chapters.some((c) => c.id === doc.dataset.chapter))
    chapter = book.chapters.find((c) => c.id === doc.dataset.chapter)
    showChapter()
  }
  if (guide) {
    lab.expand(doc, id)
    if (target.matches('details')) target.open = true
  }
  if (id === 'storage') target.open = true
  toggle.setAttribute('aria-expanded', 'false')
  target.scrollIntoView({ block: 'start', behavior: 'instant' })
  tick()
}
function navigate(id) {
  if (location.hash && location.hash.slice(1) === encodeURI(id)) restoreAnchor()
  else location.hash = id
}
window.addEventListener('hashchange', restoreAnchor)
document.addEventListener('click', (e) => {
  const a = e.target.closest('a')
  if (a?.dataset.asset) {
    e.preventDefault()
    const file = guide.files.find((item) => item.name === a.dataset.asset)
    download(file.data, file.name)
    return
  }
  if (a?.hasAttribute('data-package')) {
    e.preventDefault()
    getPackage()
    return
  }
  if (
    a?.hash &&
    a.getAttribute('href').startsWith('#') &&
    !e.ctrlKey &&
    !e.metaKey &&
    !e.shiftKey &&
    !e.altKey
  ) {
    e.preventDefault()
    nav(false)
    if (a.closest('#toc')) toggle.setAttribute('aria-expanded', 'false')
    if ($('#finder').open) $('#finder').close()
    navigate(decodeURI(a.hash.slice(1)))
  }
  const b = e.target.closest('[data-copy]')
  if (b) copy(b)
})
async function copy(button) {
  const node = button.closest('.snippet').querySelector('code')
  const value = node.textContent
  let ok = false
  try {
    await navigator.clipboard.writeText(value)
    ok = true
  } catch {
    const area = document.createElement('textarea')
    area.value = value
    area.style = 'position:fixed;top:0;opacity:0'
    document.body.append(area)
    area.select()
    try {
      ok = document.execCommand('copy')
    } catch {}
    area.remove()
    button.focus({ preventScroll: true })
    if (!ok) {
      const range = document.createRange()
      range.selectNodeContents(node)
      getSelection().removeAllRanges()
      getSelection().addRange(range)
    }
  }
  button.textContent = ok ? t.copied : t.copyFail
  setTimeout(() => (button.textContent = t.copy), 1700)
}
const finder = $('#finder'),
  input = $('#finder input')
const index = []
let codeNumber = 0
for (const b of books)
  for (const c of b.chapters) {
    const article = byId(c.id).closest('article')
    let record
    for (const el of article.children) {
      if (/^H[2-6]$/.test(el.tagName)) {
        record = { id: el.id, title: el.textContent, txt: '', version: b.version, snippets: [] }
        index.push(record)
      } else if (!el.matches('figure')) {
        const content = el.textContent.trim().replace(/\s+/g, ' ')
        record.txt += ' ' + content
        if (guide && el.matches('details') && el.querySelector('pre')) {
          if (!el.id) el.id = 'example-' + ++codeNumber
          record.snippets.push({ id: el.id, txt: content.toLowerCase() })
        }
      }
    }
  }
function search() {
  const term = input.value.toLowerCase().trim()
  const hits = index.filter((row) =>
    term
      ? (row.title + ' ' + row.txt).toLowerCase().includes(term)
      : book.chapters.some((c) => c.id === row.id),
  )
  const result = $('#hits')
  $('#total').textContent = (term ? t.search : t.contents) + ' · ' + hits.length.toLocaleString(root.lang)
  if (!hits.length) {
    result.innerHTML = '<p>' + t.empty + '</p><button>' + t.clear + ' ↻</button>'
    result.querySelector('button').onclick = () => {
      input.value = ''
      search()
      input.focus()
    }
    return
  }
  function mark(s) {
    const pos = s.toLowerCase().indexOf(term)
    if (!term || pos < 0) return esc(s)
    return (
      esc(s.slice(0, pos)) +
      '<mark>' +
      esc(s.slice(pos, pos + term.length)) +
      '</mark>' +
      esc(s.slice(pos + term.length))
    )
  }
  result.innerHTML = hits
    .map((row) => {
      const pos = Math.max(0, row.txt.toLowerCase().indexOf(term) - 26)
      const snippet = row.txt.slice(pos, pos + 100)
      const code =
        term &&
        !row.title.toLowerCase().includes(term) &&
        row.snippets.find((item) => item.txt.includes(term))
      return (
        '<a href="#' +
        (code?.id || row.id) +
        '"><small>' +
        row.version +
        '</small>' +
        mark(row.title) +
        (term ? '<small>' + mark(snippet) + '</small>' : '') +
        '</a>'
      )
    })
    .join('')
  result.scrollTop = 0
}
input.oninput = search
input.onkeydown = (e) => {
  if (e.key === 'Enter' && !e.isComposing) $('#hits a')?.click()
}
$('#find').onclick = () => {
  hidePrefs()
  search()
  finder.showModal()
  input.select()
}
$$('dialog').forEach((dialog) => {
  dialog.querySelector('.exit').onclick = () => dialog.close()
  dialog.addEventListener('click', (e) => {
    if (e.target === dialog) dialog.close()
  })
})
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    hidePrefs(true)
    nav(false)
  }
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k' && !$('dialog[open]')) {
    e.preventDefault()
    $('#find').click()
  }
})
let head, group
function measure() {
  head = $('header').offsetHeight
  group = $('#guide .heading').offsetHeight
  root.style.setProperty('--head', head + 'px')
  root.style.setProperty('--group', group + 'px')
  place()
  tick()
}
const [up, down] = $$('#jump button')
function tick() {
  const max = root.scrollHeight - innerHeight,
    y = Math.max(0, scrollY)
  $('#jump').hidden = max <= 1
  up.disabled = y < 1
  down.disabled = y >= max - 1
  $('#progress').style.transform = 'scaleX(' + (max > 0 ? Math.min(1, y / max) : 0) + ')'
  const current = sections.findLast((s) => s.getBoundingClientRect().top <= head + 6)
  $$('#nav a').forEach((a) => a.toggleAttribute('aria-current', a.hash === '#' + current?.id))
  const sub = chapter.sub.findLast((s) => byId(s.id).getBoundingClientRect().top <= head + group + 30)
  $$('#toc .sub a').forEach((a) => a.classList.toggle('current', decodeURI(a.hash.slice(1)) === sub?.id))
}
up.onclick = () => scrollTo(0, 0)
down.onclick = () => scrollTo(0, root.scrollHeight)
addEventListener('scroll', tick, { passive: true })
addEventListener('resize', measure)
const observer = new ResizeObserver(measure)
for (const el of [$('header'), $('#guide .heading'), $('body')]) observer.observe(el)
appearance()
translate()
restoreAnchor()
viewer()
let currentStep = 0
const canvas = $('.model canvas'),
  holder = $('#fallback')
function fallback(show = true) {
  holder.hidden = !show
  canvas.hidden = show
  if (show) illustrate(kind, currentStep, holder, guide)
}
const draw = scene(kind, canvas, fallback, guide)
lab.setDraw((step) => {
  currentStep = step
  if (canvas.hidden) illustrate(kind, step, holder, guide)
  else draw(step)
})
