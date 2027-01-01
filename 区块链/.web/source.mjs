import { siteGit } from './GitHealth.mjs'
import {execFileSync} from 'node:child_process'
import {readFileSync, mkdtempSync, rmSync, realpathSync, lstatSync, readdirSync, mkdirSync, writeFileSync} from 'node:fs'
import {tmpdir} from 'node:os'
import {join, resolve, basename} from 'node:path'
import {fileURLToPath} from 'node:url'
import {checkMarkdown, cleanMarkdown, smudgeMarkdown} from '../../.jobs-markdown-toc/MarkdownToc.mjs'

export const base = fileURLToPath(new URL('.', import.meta.url))
export const notes = resolve(base, '..')
export const repo = resolve(notes, '..')
export const dist = join(base, 'dist')
export const read = file => readFileSync(file, 'utf8')
export const number = i => String(i).padStart(2, '0')

// 临时索引与对象库只用于本轮构建，不接触用户的暂存内容。
function withIndex(run) {
  const temporary = mkdtempSync(join(tmpdir(), 'jobs-pages-index-'))
  const env = {...process.env, GIT_INDEX_FILE:join(temporary, 'index'), GIT_OBJECT_DIRECTORY:temporary}
  const git = (...args) => execFileSync(siteGit(), [
    '-c', 'filter.jobs-markdown-toc.clean=node .jobs-markdown-toc/MarkdownToc.mjs clean',
    '-c', 'filter.jobs-markdown-toc.required=true', ...args
  ], {cwd:repo, env, encoding:'utf8', maxBuffer:16 * 1024 ** 2})
  try {
    return run(git)
  } finally {
    rmSync(temporary,{recursive:true,force:true})
  }
}

export const portalFiles = ['index.html', 'site.css', 'app.js', 'content.js', 'Scene.runtime.js', 'Vendor/LICENSE']

function filteredPortal() {
  const paths = portalFiles.map(name => '.官网/' + name)
  for (const dir of ['.官网', '.官网/Vendor']) {
    if (!lstatSync(join(repo,dir)).isDirectory()) throw Error('官网目录不能是链接 ' + dir)
  }
  const inputs = ['.gitattributes', 'README.md', ...paths]
  for (const file of inputs) {
    if (!lstatSync(join(repo,file)).isFile()) throw Error('只允许发布普通文件 ' + file)
  }
  return withIndex(git => {
    git('add', '--', ...inputs)
    const attrs = git('check-attr', '--cached', '-z', 'jobs-pages', '--', ...paths).split('\0')
    const staged = git('ls-files', '--stage', '-z', '--', '.官网').split('\0').filter(Boolean)
    const blobs = new Map(staged.map(item => {
      const match = item.match(/^100(?:644|755) ([a-f0-9]{40,64}) 0\t(.+)$/u)
      if (!match || !paths.includes(match[2])) throw Error('未授权的官网条目 ' + item)
      return [match[2], match[1]]
    }))
    // README 同步核验真实 clean/smudge 往返；不随静态页面上传。
    const readme = git('show', ':README.md')
    const source = read(join(repo,'README.md'))
    if (!checkMarkdown(readme) || readme !== cleanMarkdown(source) ||
        smudgeMarkdown(readme) !== smudgeMarkdown(source) ||
        !readme.includes('https://jobskits.github.io/JobsDocs/portal/')) {
      throw Error('请检查 README.md 的目录过滤器和官网链接')
    }
    return new Map(paths.map((path,i) => {
      if (attrs[i*3] !== path || attrs[i*3+2] !== 'set' || !blobs.has(path)) {
        throw Error('缺少官网发布属性或索引条目 ' + path)
      }
      const content = git('cat-file', 'blob', blobs.get(path))
      if (!content.trim() || content.includes('\0') || content.includes('\uFFFD')) throw Error('官网资源为空或编码异常 ' + path)
      return [portalFiles[i], content]
    }))
  })
}

export function portalData(text) {
  const match = text.match(/^window\.site\s*=\s*(\{[\s\S]*\});\s*$/)
  if (!match) throw Error('官网数据应为 window.site 的 JSON 赋值')
  const site = JSON.parse(match[1])
  if (site.repo !== 'JobsDocs' || site.kind !== 'docs') throw Error('官网数据归属不匹配')
  return site
}

// 仅在全站构建时用同一版博客检索结果替换导航，不写回本地官网。
function refreshDirectory(files, articles) {
  const site = portalData(files.get('content.js'))
  const groups = new Map(site.articles.map(row => [row.url, row.group]))
  function group({url,title}) {
    if (groups.has(url)) return groups.get(url)
    const path = decodeURIComponent(url)
    if (/FFmpeg|音视频|直播|视频|3D|Unity/i.test(title)) return 'media'
    if (/运维|邮件|网络|子网|FTP|热点|服务器|SSH|静态网页|科学上网|VPS/i.test(title)) return 'ops'
    if (/Git|CMake|脚本|Python|Java|AI |区块链|Quicktype|Mermaid|SEO|graph/i.test(title) || path.includes('/bazel/')) return 'build'
    return /ios|ReactNative|Swift|\/im\//i.test(path + title) ? 'mobile' : 'other'
  }
  const rank = row => /^(Git的使用|区块链|iOS IM 开发|IM$|Python |MacOS Shell|Windows 脚本|FFmpeg 9|企业 AI|子网掩码)/.test(row.title) ? 0 : 1
  site.articles = articles.map(row => ({...row, group:group(row)})).sort((a,b)=>rank(a)-rank(b))
  site.features = [/^Git的使用$/, /^(?:IM$|iOS IM 开发)/, /^区块链$/].map(pattern => {
    const match = site.articles.find(row => pattern.test(row.title))
    if (!match) throw Error('官网快捷入口缺失 ' + pattern)
    return match.url
  })
  files.set('content.js', 'window.site = ' + JSON.stringify(site,null,2) + ';\n')
  const escape = text => text.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
  const list = site.articles.map(({title,url}) =>
    '<li><a target="_blank" rel="noopener" href="' + escape(url) + '">' + escape(title) + '</a></li>').join('')
  files.set('index.html', files.get('index.html').replace(/<noscript>[\s\S]*?<\/noscript>/,
    () => '<noscript><ul>' + list + '</ul></noscript>'))
}

export function buildPortal(output, articles) {
  const files = filteredPortal()
  if (articles) refreshDirectory(files,articles)
  const dir = join(output, 'portal')
  mkdirSync(dir)
  mkdirSync(join(dir, 'Vendor'))
  for (const [name,content] of files) writeFileSync(join(dir,name), content, {flag:'wx'})
}

export function filteredNotes() {
  const files = readdirSync(notes).filter(n => /^\d{2}-.+\.md$/.test(n)).sort()
  if (!files.length || files.some((n,i) => !n.startsWith(number(i+1) + '-'))) {
    throw Error('找不到专题或专题编号不连续')
  }
  return withIndex(git => {
    const names = [basename(notes), ...files]
    const paths = names.map(n => basename(notes) + '/' + n)
    const manifest = JSON.parse(read(join(repo, '.jobs-markdown-toc/manifest.json')))
    const registered = manifest.files.filter(p => p.startsWith(basename(notes)+'/'))
    if (registered.length !== names.length || paths.some(p => !registered.includes(p))) {
      throw Error('区块链目录与 Git 过滤器清单不一致')
    }
    for (const p of paths) {
      if (lstatSync(join(repo,p)).isSymbolicLink() || realpathSync(join(repo,p)) !== realpathSync(notes)+'/'+basename(p)) throw Error('拒绝读取链接文件')
      if (!git('check-attr', 'filter', '--', p).trim().endsWith(': jobs-markdown-toc')) throw Error('未登记目录过滤器 '+p)
    }
    git('add', '--', ...paths)
    return names.map((name,i) => {
      const source = read(join(notes,name))
      const cached = git('show', ':' + paths[i])
      if (!checkMarkdown(cached) || cached !== cleanMarkdown(source) ||
          smudgeMarkdown(cached) !== smudgeMarkdown(source)) throw Error('目录过滤器校验未通过 '+name)
      return {name, i, url:i ? number(i)+'.html' : 'index.html', md:smudgeMarkdown(cached)}
    })
  })
}
