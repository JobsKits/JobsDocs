import assert from 'node:assert/strict'
import fs from 'node:fs'
import {join} from 'node:path'
import {pathToFileURL} from 'node:url'
import {execFileSync} from 'node:child_process'
import {tmpdir} from 'node:os'
import {browser,root,labFiles} from './build.mjs'
import {load} from 'cheerio'

const url=pathToFileURL(join(root,'index.html')).href
const dir=fs.mkdtempSync(join(tmpdir(),'test-bazel-'))
const errors=[]
const b=await browser()
const textAt=(p,selector)=>p.locator(selector).textContent()
try{
  const ctx=await b.newContext({offline:true,colorScheme:'light',viewport:{width:1420,height:950}})
  const p=await ctx.newPage()
  p.on('pageerror',e=>errors.push(e.message))
  p.on('request',r=>{if(/^https?:/.test(r.url()))errors.push(r.url())})
  p.setDefaultTimeout(5500)
  await p.goto(url)
  const $=load(fs.readFileSync(join(root,'Bazel.md'),'utf8').replace(/```[^]*?```/g,''))
  const ids=$('[id]').toArray().map(el=>el.attribs.id)
  assert.equal(ids.length,new Set(ids).size)
  const siteIds=await p.locator('article h2,article h3').evaluateAll(els=>els.map(x=>x.id))
  assert.deepEqual(siteIds,ids.filter(id=>!['前言','🔚'].includes(id)))
  assert.equal(await p.locator('#toc a').count(),siteIds.length)
  for(const id of siteIds){
    await p.evaluate(id=>{location.hash=id},id)
    await p.waitForFunction(id=>document.querySelector('#toc a[aria-current]')?.hash==='#'+id,id)
    const rect=await p.locator('#'+id).boundingBox()
    assert(rect.y>76&&rect.y<900,id+' '+rect.y)
  }
  console.log('已检查正文、章节锚点、目录高亮和固定导航遮挡')
  for(const [k,actions] of Object.entries({first:'111',same:'000',edit:'011',name:'101',newline:'010'})){
    await p.click('[data-case='+k+']')
    assert.equal(await p.locator('.model .state').evaluateAll(ns=>ns.map(n=>Number(n.textContent.includes('执行'))).join('')),actions)
    assert.equal(await p.locator('.modes [aria-pressed=true]').count(),1)
    assert.match(await textAt(p,'#result'),new RegExp([...actions].filter(x=>x==='1').length+' / 3'))
  }
  for(const [key,path] of [['.actions a[data-zip]','lab.zip'],['#md','Bazel.md']]){
    const [download]=await Promise.all([p.waitForEvent('download'),p.click(key)])
    assert.equal(download.suggestedFilename(),path)
    await download.saveAs(join(dir,path))
  }
  assert.deepEqual(fs.readFileSync(join(dir,'Bazel.md')),fs.readFileSync(join(root,'Bazel.md')))
  const zip=join(dir,'lab.zip')
  assert.deepEqual(execFileSync('unzip',['-Z1',zip],{encoding:'utf8'}).trim().split('\n').sort(),labFiles.map(n=>'lab/'+n).sort())
  execFileSync('unzip',['-q',zip,'-d',dir])
  for(const file of labFiles)assert.deepEqual(fs.readFileSync(join(root,'lab',file)),fs.readFileSync(join(dir,'lab',file)))
  if(process.env.LAB_EXPORT)fs.copyFileSync(zip,process.env.LAB_EXPORT)
  console.log('五次模拟与实测记录一致，下载的手册、ZIP 内的九份文件逐字节一致')
  for(const el of await p.locator('figure button').all()){
    await el.click()
    assert.equal(await p.locator('#zoom[open] svg').count(),1)
    await p.keyboard.press('Escape')
    await el.locator('svg').waitFor()
  }
  await p.click('#theme')
  await p.click('[data-choice=dark]')
  await p.reload()
  assert.equal(await p.getAttribute('html','data-theme'),'dark')
  await p.click('#theme')
  await p.click('[data-choice=auto]')
  assert.equal(await p.getAttribute('html','data-theme'),'light')
  await p.emulateMedia({colorScheme:'dark',reducedMotion:'reduce'})
  await p.waitForSelector('html[data-theme=dark]')
  await p.keyboard.press('Control+k')
  await p.fill('#term','今日头条')
  await p.keyboard.press('Enter')
  await p.waitForURL(url+'#china')
  await p.click('#search')
  await p.fill('#term','no_results_for_this_word')
  assert.match(await textAt(p,'#matches'),/没有匹配/)
  await p.keyboard.press('Escape')
  const copyButton=p.locator('.codebar button').first()
  await copyButton.click()
  await copyButton.filter({hasText:/已复制|已选中/}).waitFor()
  console.log('图解放大还原、搜索、主题偏好、系统变化及复制按钮检查通过')
  for(const width of [320,390,768,850,851,1000,1280,1920]){
    await p.setViewportSize({width,height:740})
    assert(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'溢出 '+width)
    await p.evaluate(()=>{location.hash='home'})
    if(width<=850){
      await p.click('#menu')
      await p.click('#toc a[href="#apps"]')
      await p.waitForURL(url+'#apps')
      assert(!await p.isVisible('#side'))
    }else await p.click('.top a[href="#apps"]')
    await p.waitForFunction(()=>document.querySelector('#toc .current>a').hash==='#apps')
    await p.waitForFunction(()=>document.querySelector('#apps').getBoundingClientRect().top<150)
  }
  const links=await p.locator('a.im').evaluateAll(els=>els.map(el=>el.hash.slice(1)))
  const im=load(fs.readFileSync(join(root,'../IM.md/index.html'),'utf8'))
  const body=im.html()
  for(const link of links)assert(body.includes(link),link)
  assert.deepEqual(errors,[])
  console.log('320 至 1920 像素共 8 档视口、手机目录和 '+links.length+' 个 IM 回链检查通过，无网络请求或页面异常')
}finally{
  await b.close()
  fs.rmSync(dir,{recursive:true,force:true})
}
