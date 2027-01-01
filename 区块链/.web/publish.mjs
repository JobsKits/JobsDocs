import { siteGit } from './GitHealth.mjs'
import {execFileSync} from 'node:child_process'
import {mkdtempSync,rmSync,readdirSync,statSync,mkdirSync,writeFileSync} from 'node:fs'
import {join} from 'node:path'
import {tmpdir} from 'node:os'
import assert from 'node:assert/strict'
import {repo,dist,buildPortal} from './source.mjs'
import {portalHome} from './blog.mjs'
import {verify,verifyPortal} from './verify.mjs'

const publish = process.argv.includes('--publish')
const portalOnly = process.argv.includes('--portal-only')
assert(process.argv.slice(2).every(arg=>['--publish','--portal-only'].includes(arg)),'未知发布参数')
const branch='gh-pages', name='JobsKits/JobsDocs', ref='refs/heads/'+branch
function command(bin,args,cwd=repo,input) {
  return execFileSync(bin,args,{encoding:'utf8',cwd,input,stdio:['pipe','pipe','inherit'],maxBuffer:32*1024*1024}).trim()
}
function api(endpoint,body) {
  return JSON.parse(command('gh',['api','repos/'+name+endpoint,...(body?['-X','POST','--input','-']:[])],
    repo,body?JSON.stringify(body):undefined))
}
const gitExe = siteGit(!publish)
const remote=command(gitExe,['remote','get-url','--push','GitHub'])
assert(['git@github.com:JobsKits/JobsDocs.git','https://github.com/JobsKits/JobsDocs.git'].includes(remote),'发布地址不在预期范围内')
const target=command(gitExe,['ls-remote','--get-url',remote])
assert.equal(target,remote,'请先核对 Git 的 URL 重写')
console.log('GitHub ·',remote,'→',branch,portalOnly?'官网与博客导航':'全站',publish?'发布':'仅预检')
if(!portalOnly){
  await import('./build.mjs')
  verify(dist)
}
const temp=mkdtempSync(join(tmpdir(),'jobs-pages-'))
try {
  const repoDir=join(temp,'git')
  const output=portalOnly ? join(temp,'site') : dist
  if(portalOnly){
    mkdirSync(output)
    buildPortal(output)
  }
  command(gitExe,['init','--quiet','--bare',repoDir],temp)
  const git=(...args)=>command(gitExe,['--git-dir='+repoDir,'--work-tree='+output,...args],output)
  git('remote','add','pages',remote)
  const remoteRef=()=>git('ls-remote','--heads',remote,ref).split(/\s/)[0]
  const previous=remoteRef()
  const site=api('')
  assert(site.full_name===name && site.visibility==='public' && site.permissions.push)
  if(site.has_pages){
    const pages=api('/pages')
    assert(pages.source.branch===branch && pages.source.path==='/' && !pages.cname,'Pages 已指向其它来源')
  }
  if(previous){
    // 上次站点包含图片、视频等大文件。只取提交和树，验证标记后复用本地生成的相同对象。
    git('fetch','--quiet','--depth=1','--filter=blob:none','pages',ref)
    assert.equal(git('rev-parse','FETCH_HEAD'),previous)
    assert.equal(JSON.parse(git('show',previous+':jobs-pages.json')).site,'JobsDocs','分支非本程序管理')
  }
  if(portalOnly){
    assert(previous && site.has_pages,'增量发布需要已部署的博客与专题')
    const home=execFileSync(gitExe,['--git-dir='+repoDir,'show',previous+':index.html'],{cwd:output,encoding:'utf8'})
    writeFileSync(join(output,'index.html'),portalHome(home),{flag:'wx'})
    verifyPortal(output)
    // 复用已发布的树，旧博客的资源与索引保持原有对象。
    git('read-tree',previous)
    git('add','--force','--','index.html','portal')
  } else {
    git('add','--force','--','.')
  }
  // 增量模式的历史对象仍在远端，避免为重写根树而逐个下载旧资源。
  const tree=portalOnly ? git('write-tree','--missing-ok') : git('write-tree')
  const items=git('ls-tree','-r','-z','--name-only',tree).split('\0').filter(Boolean)
  const expected=readdirSync(output,{recursive:true}).filter(p=>statSync(join(output,p)).isFile()).map(p=>p.replaceAll('\\','/'))
  const changes=previous ? git('diff','--name-only','--no-renames','-z',previous,tree).split('\0').filter(Boolean) : items
  if(portalOnly){
    assert(changes.every(path=>expected.includes(path)),'检测到官网与博客入口以外的变化')
    assert.deepEqual(new Set(items.filter(p=>p.startsWith('portal/')||p==='index.html')),new Set(expected))
    for(const path of expected){
      assert.equal(git('rev-parse',tree+':'+path),git('hash-object','--no-filters','--',path),path)
    }
  } else {
    assert.deepEqual(new Set(items),new Set(expected))
  }
  assert(items.includes('.nojekyll')&&items.includes('blockchain/index.html')&&items.includes('portal/index.html'))
  console.log(items.length,'个文件，发布树',tree)
  if(previous)console.log('变化文件数',changes.length,portalOnly ? changes : '')
  if(!publish) console.log('未推送。公开发布使用 npm run deploy -- '+(portalOnly?'--portal-only ':'')+'--publish')
  else {
    let sha=previous
    if(!previous||git('rev-parse',previous+'^{tree}')!==tree){
      const identity=['-c','user.name=JobsKits','-c','user.email='+site.owner.id+'+JobsKits@users.noreply.github.com']
      const title=portalOnly?'更新 JobsDocs 官网和博客导航':'发布 JobsDocs 官网、博客与区块链学习手册'
      sha=git(...identity,'commit-tree',tree,...(previous?['-p',previous]:[]),'-m','[CF-Pages-Skip] '+title)
      assert.equal(remoteRef(),previous,'发布分支发生变化')
      git('push','--no-thin','--porcelain','pages',sha+':'+ref)
    }
    assert.equal(remoteRef(),sha)
    console.log('GitHub Pages 提交',sha)
    // 第一次创建 gh-pages 分支时 GitHub 可能已自动启用站点。
    if(!api('').has_pages){
      assert(site.permissions.admin,'首次启用 GitHub Pages 需要管理员权限')
      try{
        api('/pages',{source:{branch,path:'/'},build_type:'legacy'})
      }catch(error){
        if(!api('').has_pages)throw error
      }
    }
    const active=api('/pages')
    assert(active.source.branch===branch && active.source.path==='/' && !active.cname,'Pages 来源不匹配')
    console.log('分支与站点来源已核对，请检查对应的部署记录和线上内容。',active.html_url)
  }
} finally {rmSync(temp,{recursive:true,force:true})}

