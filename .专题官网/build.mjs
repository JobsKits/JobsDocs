import { readFileSync, writeFileSync, existsSync, mkdirSync, lstatSync } from 'node:fs'
import { join, basename, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import { load } from 'cheerio'
import { build } from 'esbuild'
import MarkdownIt from 'markdown-it'
import sanitize from 'sanitize-html'
import { zipSync } from 'three/addons/libs/fflate.module.js'
import { chromium } from 'playwright-core'
import { vocabulary } from './text.js'
import { renderGuide, guides, guideData } from './guides.mjs'
import { labPlatforms } from './labs.js'

export const base = dirname(fileURLToPath(import.meta.url))
const read = (name) => readFileSync(join(base, name), 'utf8')
const md = new MarkdownIt({ html: true })
export const sites = {
  ff: {
    dir: 'FFmpeg',
    books: [
      ['v9', 'FFmpeg 9.0 Lei 架构、核心源码函数与面试手册.md', '9.0 Lei'],
      ['v8', 'FFmpeg 8.1.2 架构、核心源码函数与面试手册.md', '8.1.2'],
    ],
  },
  ip: { dir: '子网掩码图文教程', books: [['ip', '子网掩码图解教程.md', 'IPv4 & IPv6']] },
  ex: { dir: '区块链交易所', books: [['ex', 'README.md', 'JobsIM · III']] },
}
export function launch() {
  const executablePath = [
    process.env.CHROME_PATH,
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/chromium',
    '/usr/bin/google-chrome',
  ].find((f) => f && existsSync(f))
  if (!executablePath) throw Error('请将 CHROME_PATH 指向 Chrome 或 Chromium 可执行文件')
  return chromium.launch({
    executablePath,
    headless: true,
    args: ['--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
  })
}
function pack(folder, files) {
  const entries = {}
  for (const name of files) {
    const path = join(folder, name)
    if (!lstatSync(path).isFile()) throw Error(name)
    let bytes = readFileSync(path)
    if (name === 'README.md') {
      bytes = Buffer.from(
        bytes
          .toString('utf8')
          .replace('[打开交互官网](./官网/index.html)', '交互演示请回到下载本包的网页')
          .replace('](../区块链/', '](https://github.com/JobsKits/JobsDocs/blob/main/区块链/')
          .replace(/只看官网时用浏览器打开\s*`官网\/index.html`。/, ''),
      )
    }
    entries[basename(folder) + '/' + name] = [
      bytes,
      { os: 3, attrs: (name.endsWith('.command') ? 0o100755 : 0o100644) << 16 },
    ]
  }
  return Buffer.from(zipSync(entries, { mtime: new Date(2020, 0, 1), level: 9 })).toString('base64')
}
async function diagrams(page, $, prefix) {
  for (const [i, el] of $('code.language-mermaid').toArray().entries()) {
    const svg = await page.evaluate(
      async ([id, src]) => (await mermaid.render(id, src)).svg,
      [prefix + 'chart' + i, $(el).text()],
    )
    const figure = $(
      '<figure><button type="button" class="zoom"></button><details><summary data-t="source"></summary></details></figure>',
    )
    figure.children('button').html(svg)
    // 逐步列出单路径长图，避免把 13 个节点挤成一行。放大时仍显示原图。
    const lines = $(el).text().trim().split('\n')
    if (lines[0] === 'flowchart LR' && lines.length > 8) {
      const edges = lines
        .slice(1)
        .map((line) => line.trim().match(/^([A-Z])(?:\["([^"]+)"\])? --> ([A-Z])\["([^"]+)"\]$/))
      if (edges[0]?.[2] && edges.every((e, j) => e && (!j || e[1] === edges[j - 1][3]))) {
        const flow = $('<ol class="flow"></ol>')
        for (const item of [edges[0][2], ...edges.map((e) => e[4])]) flow.append($('<li></li>').text(item))
        figure.prepend(flow)
        figure.children('button').append('<span data-t="enlarge"></span>')
      }
    }
    $(el).parent().before(figure).appendTo(figure.children('details'))
  }
}
const asData = (buf) => 'data:image/png;base64,' + buf.toString('base64')
async function book(page, folder, [prefix, file, version]) {
  const source = readFileSync(join(folder, file), 'utf8')
  const body = (s) =>
    s
      .slice(s.indexOf('## 🔥'))
      .split('<a id="🔚"')[0]
      .replace(/^> 当前总行数.*$/gm, '')
      .replace(/ <a href="#前言".+$/gm, '')
  let text = body(source)
  if (prefix === 'ex') {
    for (const { dir, manual, label } of Object.values(labPlatforms)) {
      const guide = readFileSync(join(folder, dir, 'README.md'), 'utf8')
      text +=
        '\n\n' +
        body(guide)
          .replace(/^##(#+)? /gm, '###$1 ')
          .replace(/^### 🔥 .*$/m, `## <span id="${manual}">附录 · ${label} 演练脚本使用说明</span>`)
          .replaceAll('](../README.md)', '](#start)')
    }
  }
  const $ = load(
    sanitize(md.render(text), {
      allowedTags: [...sanitize.defaults.allowedTags, 'details', 'summary', 'img', 'sup', 'sub', 'u', 'kbd'],
      allowedAttributes: { a: ['href', 'title'], span: ['id'], code: ['class'], img: ['src', 'alt'] },
      allowedSchemes: ['https', 'http'],
      allowProtocolRelative: false,
    }),
    {},
    false,
  )
  const chapters = []
  // 旧教程的中文锚点已被读者收藏，切换入口后仍须能直达。
  const slug = (s) =>
    s
      .toLowerCase()
      .replace(/[.（）=]/g, '')
      .replace(/[ /]+/g, '-')
      .trim()
  $('h2,h3,h4,h5,h6').each((n, el) => {
    const h = $(el),
      label = h.text().trim()
    const number = label.match(/^\d+(?:\.\d+)+(?=、)/)?.[0]
    let id =
      h.find('[id]').attr('id') ||
      (prefix === 'ip'
        ? slug(label)
        : prefix + '-' + (number?.replaceAll('.', '-') || (h.is('h2') ? chapters.length : 's' + n)))
    if (n === 0) id = prefix + '-intro'
    h.empty()
      .attr('id', id)
      .text(n === 0 ? '前言' : label)
    if (h.is('h2')) chapters.push({ id, title: h.text(), sub: [] })
    else if (h.is('h3')) chapters.at(-1).sub.push({ id, title: label })
  })
  $('a').each((_, el) => {
    const a = $(el),
      url = decodeURI(a.attr('href') || '')
    if (/^https?:\/\//.test(url)) a.attr({ target: '_blank', rel: 'noopener noreferrer' })
    else if (url === '#前言') a.attr('href', '#' + prefix + '-intro')
    else if (url.startsWith('#')) return
    else if (url.startsWith('./官网/index.html')) a.attr('href', url.split('.html')[1] || '#home')
    else if (url.startsWith('../区块链/'))
      a.attr({
        href: 'https://github.com/JobsKits/JobsDocs/blob/main/' + url.slice(3),
        target: '_blank',
        rel: 'noopener noreferrer',
      })
    else if (prefix === 'ex') {
      const platform = Object.values(labPlatforms).find(({ dir }) => url === './' + dir + '/README.md')
      if (platform) a.attr('href', '#' + platform.manual)
      else if (labScripts.has(url)) a.attr({ href: '#downloads', 'data-package': '' })
      else throw Error(url)
    } else throw Error(url)
  })
  $('img').each((_, el) => {
    const img = $(el),
      src = img.attr('src')
    if (!/^(?:\.\/)?assets\/[\w-]+\.png$/.test(src)) throw Error(src)
    const buf = readFileSync(join(folder, src))
    img
      .attr({ src: asData(buf), width: buf.readUInt32BE(16), height: buf.readUInt32BE(20), loading: 'lazy' })
      .wrap('<button type="button" class="zoom"></button>')
  })
  return finishBook(page, $, { prefix, version, file, chapters, source })
}
async function finishBook(page, $, { prefix, version, file, chapters, source }) {
  $('table').wrap('<div class="table-wrap" tabindex="0"></div>')
  await diagrams(page, $, prefix)
  $('pre').each((_, el) => {
    const pre = $(el),
      lang = pre.children().attr('class')?.replace('language-', '') || 'text'
    const bar = $('<div class="codebar"><span></span><button data-copy data-t="copy"></button></div>')
    bar.find('span').text(lang)
    pre.wrap('<div class="snippet"></div>').before(bar)
  })
  for (const item of chapters) {
    const h = $('#' + item.id)
    h.add(h.nextUntil('h2')).wrapAll('<article lang="zh-Hans" data-chapter="' + item.id + '"></article>')
  }
  console.log(
    file,
    chapters.length - 1,
    '章',
    $('h3').length,
    '节',
    $('figure').length,
    '流程图',
    $('img').length,
    '图片',
  )
  return { prefix, version, chapters, html: $.html(), file, source: Buffer.from(source).toString('base64') }
}
async function generate(keys) {
  const browser = await launch()
  try {
    const page = await browser.newPage()
    await page.addScriptTag({ path: join(base, 'node_modules/mermaid/dist/mermaid.min.js') })
    await page.evaluate(() =>
      mermaid.initialize({
        startOnLoad: false,
        securityLevel: 'strict',
        theme: 'base',
        themeVariables: {
          fontFamily: 'sans-serif',
          fontSize: '16px',
          primaryColor: '#e6f8f0',
          primaryTextColor: '#102d28',
          primaryBorderColor: '#229072',
          lineColor: '#395464',
          edgeLabelBackground: '#ffffff',
        },
        flowchart: { htmlLabels: false },
      }),
    )
    const runtime = (
      await build({
        entryPoints: [join(base, 'reader.js')],
        bundle: true,
        minify: true,
        write: false,
        target: 'es2021',
      })
    ).outputFiles[0].text
    const portal = JSON.parse(
      read('../.官网/content.js')
        .replace(/^window\.site = /, '')
        .replace(/;\s*$/, ''),
    )
    for (const kind of keys) {
      const guide = guides[kind]
      const { dir, books } = guide || sites[kind],
        folder = join(base, '..', dir),
        output = join(folder, '官网')
      const docs = []
      const rendering = guide && renderGuide(join(base, '..'), kind)
      if (guide) docs.push(await finishBook(page, rendering.$, { ...rendering, prefix: kind }))
      else for (const b of books) docs.push(await book(page, folder, b))
      const html = docs.map((d) => d.html).join('\n')
      const data = { kind, books: docs.map(({ html, ...rest }) => rest), ui: vocabulary(portal.ui, kind) }
      if (guide) data.guide = guideData(join(base, '..'), kind, data.ui, rendering)
      if (kind === 'ex') data.zip = pack(folder, labFiles)
      const parts = {
        kind,
        html,
        title: data.ui.zh.title,
        desc: data.ui.zh.intro,
        css: read('style.css') + (guide ? read('guides.css') : ''),
        runtime,
        licenses: ['three', 'mermaid']
          .map((p) => read('node_modules/' + p + '/LICENSE'))
          .join('\n')
          .replaceAll('--', '–'),
        data: JSON.stringify(data).replaceAll('<', '\\u003c'),
      }
      const result = read('page.html.in').replace(
        /@@(\w+)@@/g,
        (_, key) =>
          parts[key] ??
          (() => {
            throw Error(key)
          })(),
      )
      const dom = load(result),
        ids = new Set()
      dom('[id]').each((_, el) => {
        const id = dom(el).attr('id')
        if (ids.has(id)) throw Error('重复 ' + id)
        ids.add(id)
      })
      dom('a[href^="#"]').each((_, el) => {
        const id = decodeURIComponent(dom(el).attr('href').slice(1))
        if (!ids.has(id)) throw Error('失效 ' + id)
      })
      mkdirSync(output, { recursive: true })
      writeFileSync(join(output, 'index.html'), result)
    }
  } finally {
    await browser.close()
  }
}
// 只收录指定脚本和说明。练习库、日志、用户文件一律留在原处。
const labFiles = ['README.md']
const labScripts = new Set()
for (const { dir, entry } of Object.values(labPlatforms)) {
  labFiles.push(dir + '/README.md', dir + '/.gitignore')
  for (const script of new Set([dir, entry])) {
    labFiles.push(dir + '/' + script)
    labScripts.add('./' + dir + '/' + script)
    labScripts.add('./' + script)
  }
}
if (process.argv[1] === fileURLToPath(import.meta.url))
  await generate(
    process.argv.length > 2 ? process.argv.slice(2) : [...Object.keys(sites), ...Object.keys(guides)],
  )
