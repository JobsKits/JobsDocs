import { compare } from './compare.js'
const $ = (q) => document.querySelector(q)
const recipes = {
  probe: 'ffprobe -v error -show_streams -show_format -of json input.mp4',
  remux: 'ffmpeg -n -i input.mp4 -map 0:v:0 -map "0:a:0?" -c copy output.mkv',
  audio: 'ffmpeg -n -i input.mp4 -map 0:a:0 -c:a aac -b:a 192k audio.m4a',
  still: 'ffmpeg -n -i input.mp4 -frames:v 1 frame.png',
  scale: 'ffmpeg -n -i input.mp4 -vf scale=-2:720 -c:v libx264 -crf 23 -c:a aac output.mp4',
}
const enc = (s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;')
// 官网命令、手册和下载清单共用同一组文件名。
const macScript = '【MacOS】交易所演练.command'
export const labPlatforms = {
  mac: { label: 'macOS', dir: macScript, entry: macScript, manual: 'manual', shell: 'zsh' },
  win: {
    label: 'Windows',
    dir: '【WindowsOS】交易所演练.ps1',
    entry: '【WindowsOS】交易所演练.cmd',
    manual: 'manual-windows',
    shell: 'PowerShell',
  },
}
// 解压后在含总 README 的目录执行，检查失败就不继续。
function labCommand(platform, task) {
  const { dir, entry } = labPlatforms[platform]
  const action = task === 'dex' ? 'dex-demo' : 'demo'
  if (platform === 'win')
    return `$lab = '.\\${dir}\\${entry}'\n& $lab --batch check\nif ($LASTEXITCODE -eq 0) { & $lab --batch ${action} }`
  return `LAB="./${dir}/${entry}"\n/bin/zsh "$LAB" --batch check &&\n/bin/zsh "$LAB" --batch ${action}`
}
function snippet(code, lang, t) {
  const html = enc(code).replace(/(^| )(-[a-zA-Z][\w:-]*|--batch|ffmpeg|ffprobe)(?=\s|$)/gm, '$1<b>$2</b>')
  return (
    '<div class="snippet"><div class="codebar"><span>' +
    lang +
    '</span><button data-copy>' +
    t.copy +
    '</button></div><pre><code>' +
    html +
    '</code></pre></div>'
  )
}
const toIP = (n) => [24, 16, 8, 0].map((shift) => (n >>> shift) & 255).join('.')
function ipv4(s) {
  const parts = s.trim().split('.')
  if (parts.length !== 4 || parts.some((p) => !/^(0|[1-9]\d{0,2})$/.test(p) || Number(p) > 255)) return null
  return parts.reduce((n, p) => n * 256 + Number(p), 0)
}
function compute(t) {
  const output = $('#answer')
  const ip = ipv4($('#local').value),
    other = ipv4($('#peer').value),
    p = Number($('#prefix').value)
  $('#prefixValue').textContent = '/' + p
  $('#local').setAttribute('aria-invalid', ip === null)
  $('#peer').setAttribute('aria-invalid', other === null)
  const invalid = ip === null || other === null
  output.classList.toggle('error', invalid)
  if (invalid) {
    output.textContent = t.invalid
    return
  }
  const size = 2 ** (32 - p),
    mask = 2 ** 32 - size,
    low = Math.floor(ip / size) * size,
    high = low + size - 1
  const ordinary = p <= 30,
    begin = low + Number(ordinary),
    end = high - Number(ordinary)
  const inside = other >= low && other <= high
  const special = ordinary && [ip, other].some((n) => n % size === 0 || n % size === size - 1)
  const f = (n) => n.toLocaleString(document.documentElement.lang)
  const result = [
    [t.networkIP, toIP(low) + '/' + p],
    [t.mask, toIP(mask)],
    [t.broadcast, ordinary ? toIP(high) : '—'],
    [t.usable + ' / ' + t.count, f(end - begin + 1) + ' / ' + f(size)],
    [t.range, toIP(begin) + (p === 32 ? '' : ' – ' + toIP(end))],
  ]
  const octets = ip
    .toString(2)
    .padStart(32, '0')
    .match(/.{8}/g)
    .map((octet, i) => {
      const k = Math.max(0, Math.min(p - i * 8, 8))
      return '<span><em>' + octet.slice(0, k) + '</em><b>' + octet.slice(k) + '</b></span>'
    })
  output.innerHTML =
    '<dl>' +
    result.map(([key, value]) => '<div><dt>' + key + '</dt><dd>' + value + '</dd></div>').join('') +
    '</dl><div class="bits">' +
    octets.join('') +
    '</div><small><span class="net">' +
    t.boundary +
    ' ' +
    p +
    '</span> · <span class="host">' +
    t.hosts +
    ' ' +
    (32 - p) +
    '</span></small><p id="verdict">' +
    (p === 31 ? t.point + ' ' : p === 32 ? t.single + ' ' : '') +
    (inside ? t.same : t.apart) +
    (special ? ' ' + t.special : '') +
    '</p>'
}
export function labs(kind, download) {
  const panel = $('#tools')
  let choice = kind === 'ff' ? 'probe' : 'cex',
    step = kind === 'ff' ? 1 : 0
  const ip = kind === 'ip',
    ff = kind === 'ff',
    ex = kind === 'ex'
  let platform = ex && /^Win/i.test(navigator.userAgentData?.platform || navigator.platform) ? 'win' : 'mac'
  const formulas = ff
    ? ['MP4 → AVPacket', 'AVPacket → AVFrame', 'AVFrame → scale', 'AVFrame → H.264', 'H.264 → MP4']
    : ex
      ? ['3 × 100 POINT', '2 × 100 POINT', '3 − 2 = 1 DEMO', '5 DEMO · 1,000 POINT']
      : ['1 × 32', '2 × 16', '4 × 8', '8 × 4']
  const shortcuts = ip
    ? ['a3-掩码速查', '9-网络边界与广播地址', '第三部分-ipv6-前缀规则', '19-概念练习']
    : ex
      ? ['prerequisites', 'accounting', 'jobsim-cex', 'jobsim-dex']
      : ['3', '6', '7', '14']
  $('#kicker').textContent = ip
    ? 'NETWORKING   /   IPv4 + IPv6'
    : ff
      ? 'MULTIMEDIA   /   9.0 LEI + 8.1.2'
      : 'CEX + DEX   /   JOBSIM III'
  let t,
    lang,
    draw = () => {}
  function stage(n) {
    step = (n + formulas.length) % formulas.length
    $('#stageLabel').textContent = ip ? '/' + (step + 27) : t['stage' + (step + 1)]
    $('#formula').textContent = formulas[step]
    $('.model').title = t.demo + ' · ' + t.switchStep
    draw(step)
  }
  $('#forward').onclick = () => stage(step + 1)
  $('#back').onclick = () => stage(step - 1)
  $('.model').onclick = () => stage(step + 1)
  $('.model').onkeydown = (e) => {
    if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
      e.preventDefault()
      stage(step + (e.key === 'ArrowRight' ? 1 : -1))
    }
  }
  function shortcutsFor(prefix) {
    $('#shortcuts').innerHTML = shortcuts
      .map(
        (id, i) =>
          '<a data-no="0' +
          (i + 1) +
          '" href="#' +
          (ff ? prefix + '-' : '') +
          id +
          '">' +
          t['path' + (i + 1)] +
          '</a>',
      )
      .join('')
    $('#begin').href = '#' + (ip ? '第一部分-ipv4-基础应用' : ff ? prefix + '-1' : 'start')
  }
  function refresh() {
    if (ip) {
      compute(t)
      return
    }
    panel
      .querySelectorAll('[data-task]')
      .forEach((b) => b.setAttribute('aria-pressed', b.dataset.task === choice))
    if (ex) {
      panel.querySelector('.choices+p').hidden = choice === 'compare'
      $('#terminal').hidden = choice === 'compare'
      panel.querySelectorAll('[data-platform]').forEach((b) =>
        b.setAttribute('aria-pressed', b.dataset.platform === platform),
      )
      $('#terminal a').href = '#' + labPlatforms[platform].manual
    }
    if (choice === 'compare') {
      compare($('#command'), lang, t)
      return
    }
    const code = ff ? recipes[choice] : labCommand(platform, choice)
    $('#command').innerHTML =
      snippet(code, ff ? code.split(' ')[0] : labPlatforms[platform].shell, t) +
      '<p class="explain">' +
      t[choice + 'Text'] +
      '</p>' +
      (ff
        ? '<a class="more" href="https://ffmpeg.org/' +
          (choice === 'probe' ? 'ffprobe' : 'ffmpeg') +
          '.html" target="_blank" rel="noopener noreferrer">' +
          t.docs +
          ' ↗</a>'
        : '<a class="more" href="#' +
          (choice === 'dex' ? 'dex-lab' : 'walkthrough') +
          '">' +
          t.chapter +
          ' →</a>')
  }
  function localize(words, prefix, language) {
    lang = language
    t = words
    shortcutsFor(prefix)
    stage(step)
    if (ip) {
      if (!$('#prefix')) {
        panel.innerHTML =
          '<div><div class="form"><label><span data-t="address"></span><input id="local" inputmode="decimal" value="192.168.1.130" autocomplete="off"></label>' +
          '<label><span data-t="peer"></span><input id="peer" inputmode="decimal" value="192.168.1.200" autocomplete="off"></label>' +
          '<label class="slider"><span data-t="prefix"></span><input type="range" min="0" max="32" value="26" id="prefix"><output id="prefixValue" for="prefix"></output></label></div>' +
          '<p data-t="labIntro"></p></div><div id="answer" role="status"></div>'
        panel.oninput = () => compute(t)
      }
    } else {
      const keys = ff ? Object.keys(recipes) : ['cex', 'dex', 'compare']
      panel.innerHTML =
        '<div><div class="choices">' +
        keys.map((k) => '<button data-task="' + k + '">' + t[k] + '</button>').join('') +
        '</div><p>' +
        t.labIntro +
        '</p>' +
        (ex
          ? '<button class="download">' + t.package + ' ↓</button><p class="hint">' + t.risk + '</p>'
          : '') +
        '</div><div>' +
        (ex
          ? '<div id="terminal" class="tabs" role="group" data-label="platform">' +
            Object.entries(labPlatforms)
              .map(([id, os]) => '<button data-platform="' + id + '" aria-controls="command">' + os.label + '</button>')
              .join('') +
            '<a class="more">' + t.scriptHelp + ' →</a></div>'
          : '') +
        '<div id="command" aria-live="polite"></div></div>'
      panel.querySelectorAll('[data-task]').forEach(
        (b) =>
          (b.onclick = () => {
            choice = b.dataset.task
            refresh()
            if (location.hash !== '#task-' + choice) history.replaceState(null, '', '#task-' + choice)
          }),
      )
      if (ex) {
        $('.download').onclick = download
        panel.querySelectorAll('[data-platform]').forEach((button) => {
          button.onclick = () => {
            platform = button.dataset.platform
            refresh()
          }
        })
      }
    }
    refresh()
  }
  function openTask(key) {
    if (![...panel.querySelectorAll('[data-task]')].some((b) => b.dataset.task === key)) return false
    choice = key
    refresh()
    return true
  }
  return {
    localize,
    shortcutsFor,
    openTask,
    setDraw: (fn) => {
      draw = fn
      draw(step)
    },
  }
}
