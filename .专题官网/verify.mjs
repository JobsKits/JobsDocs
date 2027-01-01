import assert from 'node:assert/strict'
import fs from 'node:fs'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'
import { unzipSync } from 'three/addons/libs/fflate.module.js'
import { load } from 'cheerio'
import { launch, base, sites } from './build.mjs'

const browser = await launch(),
  errors = []
const url = (path) => pathToFileURL(join(base, '..', path)).href
async function page(path, width = 1280, limited = false) {
  const p = await browser.newPage({
    offline: true,
    locale: 'zh-CN',
    viewport: { width, height: 814 },
    hasTouch: width < 600,
  })
  p.setDefaultTimeout(4200)
  p.on('pageerror', (e) => errors.push(e.message))
  if (limited)
    await p.addInitScript(() => {
      Object.defineProperty(window, 'localStorage', {
        get() {
          throw Error('Unavailable')
        },
      })
      const get = HTMLCanvasElement.prototype.getContext
      HTMLCanvasElement.prototype.getContext = function (name, ...args) {
        return name.startsWith('webgl') ? null : get.call(this, name, ...args)
      }
    })
  await p.goto(url(path))
  return p
}
const settle = (p) =>
  p.evaluate(() => new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(() => done()))))
async function chapter(p, id) {
  await p.evaluate((id) => {
    if (decodeURI(location.hash.slice(1)) === id) document.getElementById(id).scrollIntoView()
    else location.hash = id
  }, id)
  await p.waitForFunction((id) => !!document.getElementById(id)?.offsetHeight, id)
  await settle(p)
  const stats = await p.evaluate((id) => {
    const heading = document.getElementById(id).getBoundingClientRect()
    return [
      heading.y,
      document.querySelector('header').offsetHeight,
      document.documentElement.scrollWidth,
      innerWidth,
    ]
  }, id)
  assert(stats[0] >= stats[1] - 1 && stats[2] <= stats[3], id + ' ' + stats)
}
async function menus(p, kind) {
  const data = await p.evaluate(() => JSON.parse(document.getElementById('data').textContent).ui)
  for (const [i, key] of Object.keys(data).entries()) {
    await p.click('#language')
    assert.equal(await p.locator('#prefs button').count(), 11)
    await p
      .locator('#prefs button')
      .nth(i + 1)
      .click()
    await settle(p)
    assert.equal(await p.textContent('h1'), data[key].title)
    const state = await p.evaluate(() => {
      const theme = document.getElementById('theme').getBoundingClientRect()
      const lang = document.getElementById('language').getBoundingClientRect()
      return (
        document.documentElement.scrollWidth <= innerWidth &&
        theme.y === lang.y &&
        lang.right <= innerWidth &&
        [...document.querySelectorAll('#nav a')].every(
          (a) => a.textContent === document.querySelector(a.hash + ' h2').textContent,
        )
      )
    })
    assert(state, '界面溢出或导航错误 ' + key + ' ' + kind + ' ' + p.viewportSize().width)
  }
  await p.click('#language')
  await p.keyboard.press('Home')
  await p.keyboard.press('Enter')
  assert.equal(await p.textContent('h1'), data.zh.title)
  await p.click('#theme')
  assert.equal(await p.locator('#prefs button').count(), 3)
  await p.keyboard.press('End')
  await p.keyboard.press('Enter')
  assert.equal(await p.getAttribute('html', 'data-mode'), 'dark')
  await p.reload()
  assert.equal(await p.getAttribute('html', 'data-mode'), 'dark')
  await p.click('#theme')
  await p.locator('#prefs button').nth(1).click()
  await p.emulateMedia({ colorScheme: 'dark' })
  assert.equal(await p.getAttribute('html', 'data-mode'), 'light')
  await p.click('#theme')
  await p.locator('#prefs button').first().click()
  assert.equal(await p.getAttribute('html', 'data-mode'), 'dark')
  await p.emulateMedia({ colorScheme: 'light' })
  await p.waitForSelector('html[data-mode=light]')
}
// 只模拟浏览器报告的平台。命令行和 Windows 启动器另行验收。
async function exchangeCommands(p) {
  await p.addInitScript(() => {
    Object.defineProperty(navigator, 'userAgentData', { value: { platform: 'Windows' } })
  })
  await p.reload()
  const selected = (os) => p.getAttribute('[data-platform=' + os + ']', 'aria-pressed')
  const command = () => p.textContent('#command code')
  assert.equal(await selected('win'), 'true')
  assert.match(await command(), /【WindowsOS】交易所演练\.cmd'.*--batch check.*--batch demo/s)
  await p.click('[data-platform=mac]')
  assert.equal(await selected('mac'), 'true')
  await p.click('#language')
  await p.locator('#prefs button').nth(4).click()
  assert.equal(await selected('mac'), 'true')
  await p.click('#language')
  await p.locator('#prefs button').first().click()
  assert.match(await command(), /【MacOS】交易所演练\.command".*--batch check.*--batch demo/s)
  assert.equal(await p.getAttribute('#terminal a', 'href'), '#manual')
  await p.click('[data-task=dex]')
  assert.match(await command(), /--batch dex-demo/)
  await p.locator('[data-platform=win]').press('Enter')
  assert.match(await command(), /【WindowsOS】交易所演练\.cmd'.*--batch dex-demo/s)
  assert.equal(await p.getAttribute('#terminal a', 'href'), '#manual-windows')
  await p.click('#terminal a')
  await p.waitForSelector('#manual-windows')
  await p.click('[data-task=compare]')
  assert.equal(await p.isVisible('#terminal'), false)
  await p.click('[data-task=dex]')
  assert.equal(await selected('win'), 'true')
  await p.click('#command [data-copy]')
  await p.waitForFunction(() => document.querySelector('#command [data-copy]').textContent === '已复制')
}
// 对照原文件检查整个下载包，确保不带入练习库或其他私有文件。
async function exchangePackage(p, site) {
  const d = p.waitForEvent('download')
  await p.click('#tools .download')
  const download = await d
  assert.equal(download.suggestedFilename(), 'JobsExchangeLab.zip')
  const files = unzipSync(fs.readFileSync(await download.path()))
  const mac = '【MacOS】交易所演练.command'
  const win = '【WindowsOS】交易所演练.ps1'
  const expected = [site.dir + '/README.md']
  const cmd = '【WindowsOS】交易所演练.cmd'
  for (const [dir, scripts] of [
    [mac, [mac]],
    [win, [win, cmd]],
  ]) {
    for (const name of ['README.md', '.gitignore', ...scripts]) {
      const item = site.dir + '/' + dir + '/' + name
      expected.push(item)
      assert.deepEqual(Buffer.from(files[item]), fs.readFileSync(join(base, '..', item)))
    }
  }
  assert.deepEqual(Object.keys(files).sort(), expected.sort())
  // 避免跨平台检出或重打包后，双击入口和 PowerShell 5.1 无法按预期解码。
  const windowsFile = (name) => Buffer.from(files[site.dir + '/' + win + '/' + name])
  const launcher = windowsFile(cmd)
  assert(launcher.every((byte) => byte < 128))
  assert.doesNotMatch(launcher.toString(), /(?<!\r)\n|\r(?!\n)/)
  const source = windowsFile(win)
  assert.equal(source.subarray(0, 3).toString('hex'), 'efbbbf')
  assert.match(new TextDecoder('utf-8', { fatal: true }).decode(source), /交易所演练/)
  const intro = Buffer.from(files[site.dir + '/README.md']).toString('utf8')
  assert(!intro.includes('官网/index.html') && !intro.includes('](../区块链/'))
  for (const dir of [mac, win]) assert(intro.includes('](./' + dir + '/README.md)'))
}
async function main(kind, site) {
  const path = site.dir + '/官网/index.html'
  const p = await page(path)
  assert.equal(await p.locator('canvas').isVisible(), true)
  const before = await p.textContent('#formula')
  await p.locator('.model').press('ArrowRight')
  assert.notEqual(before, await p.textContent('#formula'))
  await p.click('#back')
  assert.equal(before, await p.textContent('#formula'))
  assert.equal(await p.locator('article:visible').count(), 1)
  assert.equal(await p.locator('a[href^="http"]:not([target="_blank"][rel~="noopener"])').count(), 0)
  assert(await p.isDisabled('#jump button:first-child'))
  await p.click('#jump button:last-child')
  await settle(p)
  assert(await p.isDisabled('#jump button:last-child'))
  await p.click('#jump button:first-child')
  await menus(p, kind)
  const [ids, links] = await p.evaluate(() => [
    [...document.querySelectorAll('article h2')].map((el) => el.id),
    [...document.querySelectorAll('a[href^="#"]')]
      .map((a) => decodeURI(a.hash.slice(1)))
      .filter((id) => !document.getElementById(id)),
  ])
  assert.deepEqual(links, [])
  for (const id of ids) await chapter(p, id)
  if (kind === 'ff') {
    await chapter(p, 'v9-6')
    await p.locator('#versions button').last().click()
    await p.waitForSelector('#v8-6')
    await p.reload()
    await p.waitForSelector('#v8-6')
    await p.locator('#versions button').first().click()
    await p.waitForSelector('#v9-6')
    assert.equal(ids.length, 36)
  }
  await p.click('#find')
  const q = p.locator('#finder input')
  await q.fill('ø-no-results-0443')
  await p.click('#hits button')
  await q.fill({ ff: 'avcodec_send_packet', ip: 'VLSM', ex: 'JobsIM' }[kind])
  assert((await p.locator('#hits a').count()) > 0)
  await q.press('Enter')
  await p.waitForSelector('#finder', { state: 'hidden' })
  const figures = await p
    .locator('.zoom')
    .evaluateAll((list) => list.map((el) => el.closest('article').dataset.chapter))
  assert.equal(figures.length, { ff: 6, ip: 5, ex: 3 }[kind])
  for (const [i, id] of figures.entries()) {
    await chapter(p, id)
    await p.locator('.zoom').nth(i).click()
    await p.waitForSelector('#viewer[open]')
    await p.keyboard.press('+')
    assert.match(await p.locator('#viewport > *').evaluate((el) => el.style.transform), /1\.25/)
    await p.keyboard.press('0')
    await p.keyboard.press('Escape')
    await p.waitForSelector('#viewer', { state: 'hidden' })
    await settle(p)
  }
  if (kind === 'ex') await exchangeCommands(p)
  await p.setViewportSize({ width: 360, height: 740 })
  await p.evaluate(() => scrollTo(0, 0))
  await menus(p, kind)
  for (const id of ids) await chapter(p, id)
  await p.click('#hamburger')
  await p.click('#nav a[href="#lab"]')
  if (kind === 'ex') {
    await p.click('[data-task=dex]')
    assert.match(await p.textContent('#command code'), /\.cmd'.*--batch dex-demo/s)
    await p.click('[data-platform=mac]')
    assert.match(await p.textContent('#command code'), /\.command".*--batch dex-demo/s)
    await p.click('[data-platform=win]')
    assert.match(await p.textContent('#command code'), /\.cmd'.*--batch dex-demo/s)
    await p.click('[data-task=compare]')
    assert.match(await p.textContent('#answer'), /200 POINT.*199 POINT/)
    await p.locator('#command input').nth(1).press('Home')
    await p.locator('#command input').last().press('ArrowRight')
    assert.match(await p.textContent('#answer'), /0 POINT.*未成交 2 DEMO.*未兑换/)
    await exchangePackage(p, site)
  }
  if (kind === 'ip') {
    for (let i = 0; i <= 32; i++) {
      await p.locator('#prefix').evaluate((el, n) => {
        el.value = n
        el.dispatchEvent(new Event('input', { bubbles: true }))
      }, i)
      const expected = (2 ** (32 - i)).toLocaleString('zh-CN')
      assert((await p.locator('#answer dd').nth(3).textContent()).endsWith(' / ' + expected))
    }
    await p.fill('#local', '256.0.0.2')
    assert.match(await p.textContent('#answer'), /255/)
    await p.fill('#local', '192.168.1.0')
    await p.locator('#prefix').press('ArrowLeft')
    assert.match(await p.textContent('#answer'), /点对点/)
    await p.locator('#prefix').press('ArrowLeft')
    assert.match(await p.textContent('#answer'), /普通子网/)
    const legacy = site.dir + '/子网掩码图解教程.html'
    await p.goto(url(legacy) + '#a3-掩码速查').catch((e) => {
      if (!e.message.includes('ERR_ABORTED')) throw e
    })
    await p.waitForSelector('#a3-掩码速查')
    const old = load(fs.readFileSync(join(base, '..', legacy)))
    const oldIds = old('[id]')
      .toArray()
      .map((el) => old(el).attr('id'))
    assert.deepEqual(
      await p.evaluate(
        (ids) => ids.filter((id) => id !== '子网掩码图解教程' && !document.getElementById(id)),
        oldIds,
      ),
      [],
    )
  }
  if (kind === 'ff') {
    for (const name of ['probe', 'remux', 'audio', 'still', 'scale']) {
      await p.click('[data-task=' + name + ']')
      assert.match(await p.textContent('#command code'), /input\.mp4/)
    }
    await p.click('#command [data-copy]')
    await p.waitForFunction(() => document.querySelector('#command [data-copy]').textContent === '已复制')
  }
  await p.close()
  const fallback = await page(path, 390, true)
  assert(await fallback.isVisible('#fallback'))
  await fallback.tap('#forward')
  assert.notEqual(await fallback.textContent('#formula'), before)
  await fallback.tap('#theme')
  await fallback.locator('#prefs button').last().tap()
  assert.equal(await fallback.getAttribute('html', 'data-mode'), 'dark')
  if (kind === 'ex') {
    await fallback.tap('[data-platform=win]')
    await fallback.tap('[data-task=dex]')
    assert.match(await fallback.textContent('#command code'), /\.cmd'.*--batch dex-demo/s)
    await fallback.tap('#terminal a')
    await fallback.waitForSelector('#manual-windows')
  }
  await fallback.close()
  console.log(
    kind,
    ids.length,
    '个阅读单元，',
    figures.length,
    '张图，桌面、窄屏、主题、十语、交互与回退通过',
  )
}
try {
  for (const [kind, site] of Object.entries(sites)) await main(kind, site)
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
