import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { basename, join } from 'node:path'
import { pathToFileURL } from 'node:url'
import { launch, base } from './build.mjs'
import { guides } from './guides.mjs'

const root = join(base, '..')
const url = (g) => pathToFileURL(join(root, g.dir, '官网/index.html')).href
const selected = process.argv.slice(2)
for (const key of selected) assert(Object.hasOwn(guides, key), '未知专题 ' + key)

async function layout(p) {
  const [width, page] = await p.evaluate(() => [innerWidth, document.documentElement.scrollWidth])
  assert(page <= width, '页面横向溢出 ' + page + ' > ' + width)
  assert.equal(await p.locator('article:visible').count(), 1)
}

async function follow(p, link, input) {
  const id = await link.evaluate((a) => decodeURIComponent(a.hash.slice(1)))
  assert(id, '跳转链接缺少锚点')
  if (input) await input.press('Enter')
  else await link.click()
  await p.waitForFunction((id) => {
    const heading = document.getElementById(id)
    if (decodeURIComponent(location.hash.slice(1)) !== id || !heading?.offsetHeight) return false
    const top = heading.getBoundingClientRect().top
    return top >= document.querySelector('header').offsetHeight - 1 && top < innerHeight
  }, id)
  const active = await p.locator('article:visible').getAttribute('data-chapter')
  assert.equal(await p.locator('#toc > [aria-current="page"]').getAttribute('href'), '#' + active)
  await layout(p)
}

async function examples(p, key) {
  const buttons = p.locator('#tools .choices button')
  assert.equal(await buttons.count(), 3)
  assert(await p.locator('.model canvas').isVisible())
  await p.click('#forward')
  assert.equal(await buttons.nth(1).getAttribute('aria-pressed'), 'true')
  await p.click('#back')
  assert.equal(await buttons.first().getAttribute('aria-pressed'), 'true')
  const snippets = new Set()
  for (let i = 0; i < 3; i++) {
    await buttons.nth(i).click()
    assert.equal(await p.textContent('#stageLabel'), await buttons.nth(i).textContent())
    const code = (await p.textContent('#tools .snippet code')).trim()
    assert(code)
    snippets.add(code)
    assert(
      await p
        .locator('#tools a')
        .evaluate((a) => !!document.getElementById(decodeURIComponent(a.hash.slice(1)))),
    )
  }
  assert.equal(snippets.size, 3)
  if (key === 'mac') {
    // 对比菜单实际展示的代码与正文，防止缺失实现时悄悄退回短示例。
    const failures = await p.evaluate(() => {
      const select = document.querySelector('#tools select')
      const missing = []
      for (const { value } of select.options) {
        select.value = value
        select.dispatchEvent(new Event('change'))
        const expected = []
        let node = document.getElementById(value).nextElementSibling
        while (node && !node.matches('h2,h3')) {
          if (node.matches('details')) expected.push(node.querySelector('pre code')?.textContent)
          node = node.nextElementSibling
        }
        document.querySelectorAll('#tools .choices button').forEach((button, i) => {
          button.click()
          if (!expected[i] || document.querySelector('#tools code').textContent !== expected[i])
            missing.push(value + ' ' + button.textContent)
        })
      }
      return missing
    })
    assert.deepEqual(failures, [])
  }
  await follow(p, p.locator('#tools a'))
  if (key === 'mac') assert(await p.locator('article:visible details[open] pre').first().isVisible())
}

async function search(p) {
  const term = (await p.locator('article h2').nth(1).textContent()).trim()
  await p.click('#find')
  const input = p.locator('#finder input')
  await input.fill('JobsDocs-no-match-97712')
  assert.equal(await p.locator('#hits a').count(), 0)
  await p.click('#hits button')
  assert.equal(await input.inputValue(), '')
  await input.fill(term)
  const first = p.locator('#hits a').first()
  assert(await first.locator('mark').count())
  await follow(p, first, input)
  assert(!(await p.locator('#finder').isVisible()))
}

async function mobile(p) {
  await p.setViewportSize({ width: 360, height: 740 })
  await layout(p)
  await p.click('#hamburger')
  await p.click('#nav [href="#guide"]')
  await p.click('#tocToggle')
  const chapter = await p.locator('article:has(pre)').first().getAttribute('data-chapter')
  await follow(p, p.locator('#toc > a[href="#' + chapter + '"]'))
  assert.equal(await p.getAttribute('#tocToggle', 'aria-expanded'), 'false')
  const details = p.locator('article:visible details:has(pre)').first()
  const summary = details.locator(':scope > summary')
  if (await details.evaluate((node) => node.open)) await summary.click()
  await summary.click()
  assert(await details.locator('pre').first().isVisible())
  await layout(p)
  await summary.click()
  assert(!(await details.locator('pre').first().isVisible()))
}

async function portal(p) {
  await p.goto(pathToFileURL(join(root, '.官网/index.html')).href + '#articles')
  await p.locator('[data-category="guides"]').click()
  const rows = p.locator('#list .row:visible')
  const links = await rows.evaluateAll((nodes) => nodes.map((node) => node.href))
  assert.deepEqual(links.sort(), Object.values(guides).map(url).sort())
  await p.locator('.search input').fill('macOS')
  assert.equal(await rows.count(), 1)
  assert.equal(await rows.first().evaluate((node) => node.href), url(guides.mac))
  console.log('本地官网分类、搜索和七个入口通过')
}

async function inspectGuide(p, g) {
  const checks = await p.evaluate(() => {
    const d = JSON.parse(document.querySelector('#data').textContent)
    const bad = []
    for (const [lang, t] of Object.entries(d.ui)) {
      if (!t.title || !t.intro || !t.lab || t.labels?.length !== 3) bad.push(lang)
      if (d.kind === 'mac' && t.actions?.length !== 7) bad.push(lang)
    }
    return [bad, d.guide.files.map((f) => f.name)]
  })
  assert.deepEqual(checks[0], [])
  for (const name of checks[1]) {
    const download = p.waitForEvent('download')
    await p.locator('#files button').filter({ hasText: name }).click()
    const item = await download
    assert.equal(item.suggestedFilename(), name)
    const path = name.endsWith('.md') ? join(root, g.dir, name) : join(root, g.dir, g.file, '../assets', name)
    assert(readFileSync(path).equals(readFileSync(await item.path())))
  }
  const language = async (n) => {
    await p.click('#language')
    await p.locator('#prefs button').nth(n).click()
  }
  await language(4)
  assert.equal(await p.getAttribute('html', 'lang'), 'en')
  assert.notEqual(await p.textContent('h1'), g.title)
  await language(0)
  assert.equal(await p.textContent('h1'), g.title)
}

async function verify(p, key, g) {
  const errors = []
  p.setDefaultTimeout(5000)
  p.on('pageerror', (e) => errors.push(e.message))
  p.on('request', (r) => {
    if (/^https?:/.test(r.url())) errors.push(r.url())
  })
  await p.goto(url(g), { waitUntil: 'domcontentloaded', timeout: 30000 })
  assert.equal(await p.textContent('h1'), g.title)
  const chapters = await p.locator('article').count()
  assert(chapters > 1)
  assert.equal(await p.locator('#toc > a').count(), chapters)
  assert.equal(await p.locator('article pre:not(details pre), article details[open]:has(pre)').count(), 0)
  const links = await p.locator('#shortcuts a').evaluateAll((items) => items.map((a) => a.href))
  assert.deepEqual(
    links.sort(),
    Object.values(guides)
      .filter((other) => other !== g)
      .map(url)
      .sort(),
  )
  const broken = await p
    .locator('a[href^="#"]')
    .evaluateAll((items) =>
      items.map((a) => decodeURIComponent(a.hash.slice(1))).filter((id) => !document.getElementById(id)),
    )
  assert.deepEqual(broken, [])
  await layout(p)
  for (const [i, mode] of [
    [2, 'dark'],
    [1, 'light'],
    [0, 'dark'],
  ]) {
    if (!i) await p.emulateMedia({ colorScheme: 'dark' })
    await p.click('#theme')
    await p.locator('#prefs button').nth(i).click()
    assert.equal(await p.getAttribute('html', 'data-mode'), mode)
  }
  await p.emulateMedia({ colorScheme: 'light' })
  await p.waitForSelector('html[data-mode="light"]')
  await inspectGuide(p, g)
  await examples(p, key)
  await follow(p, p.locator('#toc > a').last())
  await search(p)
  const waiting = p.waitForEvent('download')
  await p.locator('#files button').first().click()
  const download = await waiting
  assert.equal(download.suggestedFilename(), basename(g.file))
  assert(
    readFileSync(await download.path()).equals(readFileSync(join(root, g.dir, g.file))),
    '下载的原稿与源文件不同',
  )
  await mobile(p)
  assert.deepEqual(errors, [])
  console.log(g.name + ' · ' + chapters + ' 章 · 离线阅读、示例、检索、主题、下载与窄屏通过')
}

const browser = await launch()
try {
  if (!selected.length) {
    const home = await browser.newPage({ offline: true, locale: 'zh-CN' })
    try {
      await portal(home)
    } finally {
      await home.close()
    }
  }
  for (const [key, g] of Object.entries(guides)) {
    if (selected.length && !selected.includes(key)) continue
    const p = await browser.newPage({
      offline: true,
      locale: 'zh-CN',
      viewport: { width: 1280, height: 814 },
    })
    try {
      await verify(p, key, g)
    } catch (cause) {
      throw new Error('验收失败 ' + key + ' · ' + p.url(), { cause })
    } finally {
      await p.close()
    }
  }
} finally {
  await browser.close()
}
