import {execFileSync} from 'node:child_process'
import {readFileSync, mkdtempSync, rmSync, realpathSync, lstatSync, readdirSync} from 'node:fs'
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

export function filteredNotes() {
  const files = readdirSync(notes).filter(n => /^\d{2}-.+\.md$/.test(n)).sort()
  if (!files.length || files.some((n,i) => !n.startsWith(number(i+1) + '-'))) {
    throw Error('找不到专题或专题编号不连续')
  }
  const temporary = mkdtempSync(join(tmpdir(), 'jobs-pages-index-'))
  const env = {...process.env, GIT_INDEX_FILE:join(temporary, 'index'), GIT_OBJECT_DIRECTORY:temporary}
  const git = (...args) => execFileSync('git', args, {cwd:repo, env, encoding:'utf8'})
  try {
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
    // 临时索引使用真实 clean 过滤器，绝不读取用户暂存区来猜测本次内容。
    git('-c', 'filter.jobs-markdown-toc.clean=node .jobs-markdown-toc/MarkdownToc.mjs clean',
        '-c', 'filter.jobs-markdown-toc.required=true', 'add', '--', ...paths)
    return names.map((name,i) => {
      const source = read(join(notes,name))
      const cached = git('show', ':' + paths[i])
      if (!checkMarkdown(cached) || cached !== cleanMarkdown(source) ||
          smudgeMarkdown(cached) !== smudgeMarkdown(source)) throw Error('目录过滤器校验未通过 '+name)
      return {name, i, url:i ? number(i)+'.html' : 'index.html', md:smudgeMarkdown(cached)}
    })
  } finally {
    rmSync(temporary,{recursive:true,force:true})
  }
}
