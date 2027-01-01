import {number} from './source.mjs'
const esc = s => s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
const lens = '<svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="10.5" cy="10.5" r="7.4"/><path d="m16 16 5 5"/></svg>'
const visual = `<div id="model" aria-label="区块链模型">
  <svg aria-hidden="true" class="scene-fallback" viewBox="0 0 480 300">
    <defs><g id="block" stroke="#008878" stroke-width="1.5" stroke-linejoin="round">
    <path d="M0-72 65-36 0 0-65-36Z" fill="#caffed"/><path d="M0 0 65-36V35L0 72Z" fill="#44c2ac"/>
    <path d="M0 0-65-36V35L0 72Z" fill="#9ee7d8"/><path d="M0-72V0L65 35M0 0-65 35" fill="none" stroke-dasharray="3 4"/></g></defs>
    <path d="M90 200 240 140 390 80" stroke="#13a891" stroke-width="5"/>
    <use href="#block" x="90" y="200"/><use href="#block" x="240" y="140"/><use href="#block" x="390" y="80"/>
  </svg><span class="drag">↔　拖动旋转</span></div>`

function hero(){
  return `<div class="cover"><div class="wide opener">
    <div class="lead"><p class="kicker">技术笔记 <i></i> 2026.12</p>
    <h1>区块链<span>学习手册</span></h1>
    <p>从一笔交易出发，读懂钱包、共识和链上资产，<br>再看 AI 如何改变支付、算力与安全。</p>
    <div class="actions"><a class="primary" href="#start">开始阅读 <b>↓</b></a><a href="#modules">浏览专题 <b>→</b></a></div></div>
    ${visual}</div></div>`
}
export function page(doc,docs){
  const {i,title,content,toc}=doc
  const groups = {0:'导读',1:'技术基础',4:'钱包与应用',9:'趋势与安全'}
  const chapterList = docs.map(item=>`${groups[item.i]?'<h3>'+groups[item.i]+'</h3>':''}
    <a href="${item.url}" ${item.i===i?'aria-current="page"':''}><em>${item.i?number(item.i):'00'}</em>${item.i?esc(item.title):'区块链总览'}</a>`).join('')
  const outline = toc.filter(h=>h.level===2).map(h=>`<a href="#${h.id}">${esc(h.text)}</a>`).join('')
  const prev=docs[i-1],next=docs[i+1]
  const time=Math.max(1,Math.round(content.replace(/<[^>]*>/g,'').replace(/\s/g,'').length/420))
  return `<!doctype html>
<html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>${i?esc(title):'区块链学习手册'} · JobsDocs</title><meta name="color-scheme" content="light dark">
<link rel="icon" href="mark.svg"><link rel="stylesheet" href="reader.css">
<script defer src="search.js"></script><script defer src="reader.js"></script>
${i?'':'<script defer src="visual.js"></script>'}</head><body>
<a class="skip" href="#start">跳转到正文</a>
<header><div class="wide bar">
  <a class="brand" href="../index.html"><img width="32" height="32" src="mark.svg" alt="">JobsDocs</a>
  <span class="divider">/</span><a class="book" href="index.html">区块链</a>
  <div class="spacer"></div><a class="ai" href="09.html">AI 与区块链</a>
  <button id="search" aria-label="搜索全书">${lens}<span>搜索全书</span><kbd>⌘ K</kbd></button>
  <button id="menu" aria-label="打开目录">目录</button>
</div><div id="meter"></div></header>
${i?'':hero()}
<div class="wide layout" id="start">
  <aside class="chapters"><nav aria-label="专题目录">${chapterList}</nav></aside>
  <main>
    <div class="meta">${i?'专题 '+number(i):'总览　 /　 2026.12.20 修订'}　 /　 约 ${time} 分钟</div>
    ${i?'<h1>'+esc(title)+'</h1>':''}
    <article>${content}</article>
    <div id="bottom" class="pager">${prev?`<a href="${prev.url}">← ${esc(prev.title)}</a>`:''}
    <a href="${next?.url||'index.html'}">${next?esc(next.title):'回到总览'} →</a></div>
    <footer>JobsDocs　·　区块链学习手册<a href="#start">回到篇首 ↑</a></footer>
  </main>
  <aside class="outline"><nav aria-label="本篇目录"><h3>本篇目录</h3>${outline}</nav></aside>
</div>
<dialog id="finder" aria-label="搜索全书"><form method="dialog">${lens}<input id="query" type="search" autocomplete="off" placeholder="搜索概念、协议和案例" aria-label="搜索内容"><button>关闭</button></form><div id="results" aria-live="polite"></div></dialog>
<dialog id="drawer" aria-label="阅读目录"><form method="dialog"><strong>阅读目录</strong><button>关闭</button></form><nav class="outline">${outline}</nav><nav class="chapters">${chapterList}</nav></dialog>
</body></html>`
}
