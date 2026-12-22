import {existsSync,lstatSync,readdirSync} from 'node:fs'
import {join,relative,resolve} from 'node:path'
import {fileURLToPath} from 'node:url'
import {load} from 'cheerio'
import {dist,read} from './source.mjs'
import assert from 'node:assert/strict'

export function verify(folder){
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
if(resolve(process.argv[1])===fileURLToPath(import.meta.url))verify(dist)
