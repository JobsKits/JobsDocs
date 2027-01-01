import { siteGit } from './GitHealth.mjs'
import {articleLinks} from './routes.mjs'
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { lstatSync, mkdirSync, readdirSync, realpathSync, writeFileSync } from 'node:fs'
import { dirname, isAbsolute, join } from 'node:path'

const base = '/JobsDocs/'
const origin = 'https://jobskits.github.io'
const topic = base + 'blockchain/'
const old = 'docs/区块链/'
const route = /docs\/(?:区块链|%E5%8C%BA%E5%9D%97%E9%93%BE)\//gi
const chapters = [
  '区块与共识', '密码学与哈希', '数字签名与证书', '钱包与授权', '数字资产与稳定币',
  '以太坊扩容与跨链', 'DeFi 与交易平台', 'TRON 与代币合约', 'AI 与区块链', '交易排查与安全'
]
const chapterPaths = chapters.map(title => 'docs/' + title.toLowerCase().replaceAll(' ', '-') + '/')
const chapterRoute = new RegExp(chapterPaths.flatMap(path => [path, encodeURI(path)]).join('|'), 'gi')
const digest = (data, encoding = 'hex') => createHash('sha256').update(data).digest(encoding)

function check(ok, reason) {
  if (!ok) throw new Error('Jobs Docs · ' + reason)
}

// 只读取同一棵已提交的 Hugo 产物树，不接触工作区或暂存区。
function snapshot(repo) {
  const git = (args, opts = {}) => execFileSync(siteGit(), args, { cwd: repo, maxBuffer: 32 * 1024 ** 2, ...opts })
  const listing = git(['ls-tree', '-rlz', 'HEAD:blog/public']).toString('utf8').split('\0').filter(Boolean)
  const files = new Map()
  let batch = []
  let total = 0
  function readBatch() {
    if (!batch.length) return
    const data = git(['cat-file', '--batch'], { input: batch.map(x => x.id + '\n').join('') })
    let pos = 0
    for (const { name, id, size } of batch) {
      const end = data.indexOf(10, pos)
      check(end > pos && data.toString('ascii', pos, end) === id + ' blob ' + size, '对象清单不一致')
      pos = end + 1
      check(data[pos + size] === 10, '对象长度不一致')
      files.set(name, data.subarray(pos, pos + size))
      pos += size + 1
    }
    batch = []
    total = 0
  }

  for (const item of listing) {
    const match = item.match(/^100(?:644|755) blob ([a-f0-9]{40,64}) +([0-9]+)\t(.+)$/u)
    check(match, '拒绝符号链接、子模块或异常文件名')
    const [, id, bytes, name] = match
    check(!name.includes('�') && !/[\\\x00-\x1f]/.test(name) && name.split('/').every(p =>
      p && !p.startsWith('.') && !/^cname$/i.test(p)), '拒绝不安全的路径 ' + name)
    // Hugo 将同一份 assets 复制到了每个章节。只发布经正文与插图检查的独立手册。
    if (name.startsWith(old) || chapterPaths.some(path => name.startsWith(path))) continue
    check(!/^(?:blockchain|portal)(?:\/|$)/i.test(name), '主站已占用独立页面路径')
    const size = Number(bytes)
    check(size < 24 * 1024 ** 2, '单个资源超过批量读取上限 ' + name)
    if (total + size > 24 * 1024 ** 2) readBatch()
    batch.push({ name, size, id })
    total += size
  }
  readBatch()
  check(files.has('index.html') && files.has('docs/index.html') && files.has('sitemap.xml'), '主站发布产物缺失')
  return files
}

// 搜索数据和引用它的脚本一并改名，并更新各页面的完整性校验值。
function searchAssets(files) {
  function unique(pattern) {
    const hits = [...files.keys()].filter(name => pattern.test(name))
    check(hits.length === 1, '无法唯一定位 Hugo 搜索文件 ' + pattern)
    return hits[0]
  }
  const dataFile = unique(/^zh-cn\.search-data\.min\.[a-f0-9]+\.json$/)
  const scriptFile = unique(/^zh-cn\.search\.min\.[a-f0-9]+\.js$/)
  const records = JSON.parse(files.get(dataFile))
  const keep = records.filter(row => {
    const path = decodeURIComponent(row.href)
    check(path.startsWith('/docs/'), '搜索索引含未知路由')
    const chapter = chapterPaths.indexOf(path.slice(1))
    if (chapter >= 0) {
      check(row.title === chapters[chapter], '请核对专题搜索条目 ' + path)
      return false
    }
    return !path.startsWith('/' + old) && row.title !== '区块链'
  })
  check(keep.length < records.length && keep.length, '未识别到旧专题或搜索索引为空')
  keep.forEach(row => { row.href = base + row.href.slice(1) })
  keep.push({ id: 'blockchain', href: topic, title: '区块链', section: 'Jobs Docs',
    content: '区块与共识、密码学与哈希、数字签名与证书、钱包与授权、数字资产与稳定币、以太坊扩容与跨链、DeFi 与交易平台、TRON 与代币合约、AI 与区块链、交易排查与安全。' })
  const data = JSON.stringify(keep)
  const nextData = 'zh-cn.search-data.min.' + digest(data) + '.json'
  const source = files.get(scriptFile).toString('utf8')
  check(source.includes('"/' + dataFile + '"'), '搜索脚本与数据文件不匹配')
  const js = source.replace('"/' + dataFile + '"', '"' + base + nextData + '"')
    .replace('e.addEventListener("keyup",s)', 'e.addEventListener("input",s)')
    .replace('s.href=e.item.href,', 's.href=e.item.href,e.item.href==="' + topic + '"&&(s.target="_top"),')
    .replace('if(!e.value)return;', 'if(!e.value||!window.bookSearchIndex)return;')
  const nextScript = 'zh-cn.search.min.' + digest(js) + '.js'
  files.delete(scriptFile)
  files.delete(dataFile)
  files.set(nextData, data)
  files.set(nextScript, js)
  const oldSri = 'sha256-' + digest(source, 'base64')
  const nextSri = 'sha256-' + digest(js, 'base64')
  return {
    patch: html => html.replaceAll(scriptFile, nextScript).replaceAll(oldSri, nextSri),
    articles: keep.map(({title,href}) => ({title, url:origin + href}))
  }
}

const feature = `<a class="jobs-chain-link" href="${topic}" target="_top">
<svg aria-hidden="true" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round">
<path d="m12 2 9 5v10l-9 5-9-5V7zM3 7l9 5 9-5m-9 5v10"/></svg>
<strong>区块链专题</strong><span>从区块共识到 AI 支付</span></a>`

const bannerStyle = `<style>
.jobs-docs-shell{display:flex;flex-direction:column}
.jobs-docs-frame{flex:1;min-height:0}
.jobs-chain-link{display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.58rem 1rem;padding-top:calc(.58rem + env(safe-area-inset-top,0px));background:#143967;color:#fff;font:15px/1.5 system-ui,sans-serif;text-decoration:none}
.jobs-chain-link span{font-size:.9em;color:#d9e9ff}
.jobs-chain-link svg{color:#8ee4eb}
.jobs-chain-link:hover strong,.jobs-chain-link:focus-visible strong{text-decoration:underline;text-underline-offset:.23em}
.jobs-chain-link:focus-visible{outline:2px solid #83daff;outline-offset:-4px}
:root[data-jobs-theme=dark] .jobs-chain-link{background:#192c47}
@media(max-width:21rem){.jobs-chain-link span{display:none}}
</style>`

const links = `<nav class="jobs-pages-links" aria-label="JobsDocs 站点导航">
<a class="jobs-chain-link" href="${base}portal/" target="_top"><strong>JobsDocs 官网</strong></a>
${feature}</nav>`

const linksStyle = `<style id="jobs-pages-links">
.jobs-pages-links{display:flex;justify-content:center;align-items:stretch;flex-wrap:wrap;background:#143967}
:root[data-jobs-theme=dark] .jobs-pages-links{background:#192c47}
.jobs-pages-links a{min-height:44px;box-sizing:border-box;white-space:nowrap}
.jobs-pages-links a+a{border-inline-start:1px solid #ffffff4a}
@media(max-width:34rem){.jobs-pages-links a{padding-inline:.68rem}.jobs-pages-links span{display:none}}
</style>`

// 局部发布沿用已上线的博客页面，保留原搜索资源、内嵌路径和播放器。
export function portalHome(html) {
  if (html.includes(links) && html.includes(linksStyle)) return html
  check(html.includes('<div class=jobs-docs-shell>' + feature) && html.includes('</head>') &&
    !html.includes('jobs-pages-links'), '线上导航结构已改变，请先检查博客首页')
  return html.replace('</head>', linksStyle + '</head>').replace(feature, links)
}

export function buildBlog(repo, output, docs) {
  for (const [i,title] of chapters.entries()) {
    check(docs[i+1]?.md.startsWith('# ' + title + '\n'), '请核对专题章节顺序 ' + title)
  }
  const chapterTarget = path => 'blockchain/' + docs[chapterPaths.indexOf(decodeURIComponent(path).toLowerCase()) + 1].url
  check(isAbsolute(repo) && isAbsolute(output), '必须提供绝对路径')
  const out = lstatSync(output)
  check(out.isDirectory() && !out.isSymbolicLink() && !readdirSync(output).length, '输出必须是独立空目录')
  const root = realpathSync(output)
  const files = snapshot(repo)
  const search = searchAssets(files)
  const manifest = JSON.parse(files.get('manifest.json'))
  manifest.start_url = manifest.scope = base
  for (const icon of manifest.icons) icon.src = base + icon.src.replace(/^\//, '')
  files.set('manifest.json', JSON.stringify(manifest))
  const routes = files.get('jobs-container-routes.js').toString('utf8')
  files.set('jobs-container-routes.js', routes.replaceAll('"/docs/', '"' + base + 'docs/'))

  for (const [name, bytes] of files) {
    if (!/\.(?:xml|html)$/.test(name) || name.startsWith('jobs-html/')) continue
    let page = bytes.toString('utf8').replaceAll('https://jobsdocs.ccwu.cc/', origin + base)
    if (name.endsWith('.xml')) {
      // RSS 不保留原始章节摘要。站点地图的十个地址指向独立阅读页。
      page = page.replace(/<item>[\s\S]*?<\/item>/g, item => item.match(chapterRoute) ? '' : item)
        .replace(route, 'blockchain/').replace(chapterRoute, chapterTarget)
    } else {
      page = search.patch(page)
        .replace(/<li><a href=(?:\.\.\/)+docs\/([^/<>]+)\/>[^<>]+<\/a><\/li>/g,
          item => item.match(chapterRoute) ? '' : item)
        .replace(/href=(["']?)(?:\.\.\/|\.\/)*docs\/([^/<>]+)\/\1(?=[\s>])/gi,
          (link,quote,slug) => {
            const path = 'docs/' + slug + '/'
            return path.match(chapterRoute) ? 'href="' + base + chapterTarget(path) + '" target="_top"' : link
          })
        .replace(/href=(["']?)(?:\.\.\/|\.\/)*docs\/(?:区块链|%E5%8C%BA%E5%9D%97%E9%93%BE)\/\1(?=[\s>])/gi,
          'href="' + topic + '" target="_top"')
        .replaceAll('"/icon.png?', '"' + base + 'icon.png?')
      if (name === 'index.html') {
        check(page.includes('<div class=jobs-docs-shell>'), '主页模板已变化')
        page = page.replace('</head>', bannerStyle + '</head>')
          .replace('<div class=jobs-docs-shell>', '$&' + feature)
        page = portalHome(page)
      }
      if (name === '404.html') page = page.replace('<head>', '<head><base href="' + base + '">')
      check(!page.match(route), '页面仍指向旧专题 ' + name)
    }
    check(!page.match(chapterRoute), '页面仍指向旧章节 ' + name)
    files.set(name, page)
  }

  articleLinks(files, repo)
  files.set(old + 'index.html', `<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>区块链 · Jobs Docs</title>
<link rel="canonical" href="${origin + topic}"><meta http-equiv="refresh" content="0;url=${topic}">
</head><body><a target="_top" href="${topic}">打开区块链专题</a></body></html>`)
  files.set(old + 'index.xml', `<?xml version="1.0" encoding="utf-8"?><rss version="2.0"><channel><title>区块链</title><link>${origin + topic}</link><description>区块链专题</description></channel></rss>`)

  // 只创建独占文件。目录逐级验证，避免沿任何符号链接写出站点根目录。
  let size = 0
  for (const [name, bytes] of files) {
    let dir = root
    for (const part of dirname(name).split('/')) {
      if (part === '.') continue
      dir = join(dir, part)
      try { mkdirSync(dir) } catch (err) { if (err.code !== 'EEXIST') throw err }
      check(lstatSync(dir).isDirectory(), '输出目录冲突 ' + name)
    }
    writeFileSync(join(root, name), bytes, { flag: 'wx' })
    size += Buffer.byteLength(bytes)
  }
  return { files: files.size, bytes: size, articles: search.articles }
}

