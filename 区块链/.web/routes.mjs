import { siteGit } from './GitHealth.mjs'
import {execFileSync} from 'node:child_process'
import {basename} from 'node:path'

// 在网页层解析原稿中的同仓相对链接。其它工程的文件只保留文字，绝不读出仓库。
export function articleLinks(files, repo) {
  const originals=execFileSync(siteGit(),['ls-tree','-rz','--name-only','HEAD'],{cwd:repo,encoding:'utf8',maxBuffer:16*1024*1024})
    .split('\0').filter(f=>!f.startsWith('blog/') && f.endsWith('.md') && !f.startsWith('.'))
  const compact=s=>s.toLowerCase().replace(/[^\p{L}\d]/gu,'')
  const pages=[...files.keys()].filter(n=>n.startsWith('docs/')&&n.endsWith('/index.html'))
  const aliases={'Github.workflow.md':'github-actions-工作流','mermaid.md':'mermaid-类图输入样例',
    'Shell脚本代码片段.md':'macos-shell-脚本代码片段'}
  const resolved=new Set(),local=new Set()
  function adjust(file,html) {
    if(!file.startsWith('docs/')) return html
    return html.replace(/<a\b([^<>]*?)\bhref=(?:"([^"]*)"|'([^']*)'|([^\s>]+))([^<>]*)>([\s\S]*?)<\/a>/gi,
      (all,before,dq,sq,plain,after,body)=>{
        const href=dq||sq||plain
        if (href && /^(TCP\/IP|iOS侧的入口配置)$/.test(decodeURIComponent(href)) &&
            new RegExp(' id=["]?'+decodeURIComponent(href)+'[" >]').test(html))
          return '<a'+before+'href="#'+href+'"'+after+'>'+body+'</a>'
        if(!href || !href.startsWith('.'))return all
        const url=new URL(href,'https://jobskits.github.io/JobsDocs/'+file)
        const name=decodeURIComponent(url.pathname).replace(/^\/JobsDocs\//,'')
        if(files.has(name)||files.has(name.replace(/\/?$/,'/')+'index.html'))return all
        const leaf=basename(name)
        if(leaf.endsWith('.md') && leaf!=='README.md'){
          const key=compact(aliases[leaf]||leaf.slice(0,-3))
          const matches=key.length<4?[]:pages.filter(p=>compact(p.split('/').at(-2)).includes(key))
          const source=originals.filter(p=>basename(p)===leaf)
          const path=matches.length===1?'/JobsDocs/'+encodeURI(matches[0].slice(0,-10)):
            source.length===1?'https://github.com/JobsKits/JobsDocs/blob/main/'+encodeURI(source[0]):''
          if(path){
            resolved.add(name)
            return '<a'+before+'href="'+path+url.hash.replaceAll('"','%22')+'"'+after+'>'+body+'</a>'
          }
        }
        local.add(name)
        return '<span title="原稿引用的本地文件，未随网页发布">'+body+' <small>（本地资料）</small></span>'
      })
  }
  for(const name of pages)files.set(name,adjust(name,files.get(name).toString('utf8')))
  console.log('正文链接已匹配',resolved.size,'个目标，另有',local.size,'个目标标注为本地资料。')
}
