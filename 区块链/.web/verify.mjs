import {existsSync,lstatSync,readdirSync} from 'node:fs'
import {join,relative,resolve} from 'node:path'
import {fileURLToPath} from 'node:url'
import {load} from 'cheerio'
import {dist,read,portalFiles,portalData} from './source.mjs'
import assert from 'node:assert/strict'

export function verifyPortal(folder) {
  const blog = load(read(join(folder,'index.html')))
  for (const section of ['portal', 'blockchain']) {
    assert.equal(blog('.jobs-pages-links a[href="/JobsDocs/' + section + '/"]').length,1,section)
  }
  const dir = join(folder,'portal')
  const list = readdirSync(dir,{recursive:true}).map(file=>file.replaceAll('\\','/'))
  assert.deepEqual(new Set(list),new Set([...portalFiles,'Vendor']))
  for (const name of portalFiles) {
    const info = lstatSync(join(dir,name))
    assert(info.isFile() && info.size > 0, name)
  }
  const page = load(read(join(dir,'index.html')))
  assert(page('title').text().includes('JobsDocs'), '请核对官网标题')
  page('script[src],link[rel="stylesheet"],img[src]').each((_,el)=>{
    const path = el.attribs.src || el.attribs.href
    if (path.startsWith('data:')) return
    const file = path.split(/[?#]/)[0].replace(/^\.\//,'')
    assert(portalFiles.includes(file), '未随站点发布的资源 ' + path)
  })
  console.log('已核对官网静态资源与博客导航。')
}

function verifyDirectory(folder){
  const searches = readdirSync(folder).filter(file=>/^zh-cn\.search-data\.min\.[a-f0-9]+\.json$/.test(file))
  assert.equal(searches.length,1)
  const index=JSON.parse(read(join(folder,searches[0])))
  const targets=new Map(index.map(({title,href})=>['https://jobskits.github.io'+href,title]))
  const site=portalData(read(join(folder,'portal/content.js')))
  const page=load(read(join(folder,'portal/index.html')), {scriptingEnabled:false})
  const links=page('noscript li a')
  assert.equal(targets.size,index.length)
  assert.equal(site.articles.length,index.length)
  assert.equal(links.length,index.length)
  assert.equal(site.features.length,3)
  assert(site.features.every(url=>targets.has(url)))
  for (const [i,{url,title}] of site.articles.entries()) {
    assert.equal(targets.get(url),title,url)
    targets.delete(url)
    assert.equal(links.eq(i).attr('href'),url)
    assert.equal(links.eq(i).text(),title)
    const path=decodeURIComponent(new URL(url).pathname)
    assert(/^\/JobsDocs\/(?:docs|blockchain)\//.test(path) && !path.includes('..'),path)
    assert(lstatSync(join(folder,path.slice('/JobsDocs/'.length),'index.html')).isFile(),path)
  }
  console.log('已核对官网目录、无脚本目录和博客检索条目',index.length,'项。')
}

export function verify(folder){
  verifyPortal(folder)
  verifyDirectory(folder)
  const metadata=JSON.parse(read(join(folder,'jobs-pages.json')))
  assert.equal(metadata.site,'JobsDocs')
  assert(metadata.articles.length>=11)
  assert(existsSync(join(folder,'.nojekyll')) && !existsSync(join(folder,'CNAME')))
  const all=readdirSync(folder,{recursive:true})
  for (const name of all) {
    assert(!lstatSync(join(folder,name)).isSymbolicLink())
    assert(!/(?:^|\/)(?:node_modules|\.git|CNAME|\.env)(?:\/|$)|\.(?:md|pem|key|p12|map)$/i.test(name),name)
  }
  const dir=join(folder,'blockchain')
  const articles=new Map()
  let pics=0, links=0, diagrams=0
  for(const name of metadata.articles){
    const html=read(join(dir,name))
    const $=load(html)
    assert.equal($('h1').length,1)
    assert.equal($('article h2').length,$('aside.outline a').length)
    assert($('article').text().length>1000 && !$('article').text().includes('[toc]'))
    const ids=$('[id]').map((_,el)=>el.attribs.id).get()
    assert(new Set(ids).size===ids.length,name)
    diagrams+=$('pre.mermaid').length
    $('script[src], img[src], link[href]').each((_,el)=>{
      const file=decodeURIComponent(el.attribs.src||el.attribs.href)
      assert(!file.includes('..')&&existsSync(join(dir,file)),file)
    })
    pics+=$('article img').length
    articles.set(name,$)
  }
  for(const [name,$] of articles){
    $('a[href]').each((_,el)=>{
      const href=decodeURIComponent(el.attribs.href)
      if(/^https?:/.test(href)) return
      const [file,id]=href.split('#')
      assert(!relative(folder,resolve(dir,file||name)).startsWith('..')&&existsSync(join(dir,file||name)),href)
      if(id)assert(articles.get(file||name)?.('[id="'+id+'"]').length===1,name+' → '+href)
      links++
    })
  }
  const rows=JSON.parse(read(join(dir,'search.js')).split('window.jobsSections=')[1])
  assert.equal(rows.length,metadata.sections)
  for(const [url] of rows){
    const [name,id]=url.split('#')
    assert(articles.get(name)?.('[id="'+id+'"]').length===1,url)
  }
  assert(diagrams>=6 && pics>=2)
  assert(read(join(folder,'index.html')).includes('/JobsDocs/blockchain/'))
  assert(!all.some(n=>/038ac96-5|2766356-6|705c56e-8|IMAGE 2024-09-09 23:23:21/.test(n)))
  console.log(`已核对 ${articles.size} 页、${links} 个内链、${rows.length} 条检索记录、${diagrams} 张流程图和 ${pics} 张图片。`)
}
if(process.argv[1] && resolve(process.argv[1])===fileURLToPath(import.meta.url))verify(dist)
