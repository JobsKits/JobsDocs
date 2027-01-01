import { readFileSync, realpathSync, existsSync } from 'node:fs'
import { basename, dirname, join, relative, resolve, extname, sep } from 'node:path'
import { load } from 'cheerio'
import MarkdownIt from 'markdown-it'
import sanitize from 'sanitize-html'
import { localizeGuide } from './guide-languages.js'

// 文件是唯一正文来源。示例卡的目标引用原稿锚点或章节名，构建时逐一核对。
export const guides = {
  mac: {
    dir: 'MacOSDoc',
    file: 'MacOS相关经验.md/MacOS相关经验.md',
    title: 'macOS 原生开发',
    name: 'macOS',
    color: '#2359bd',
    intro:
      '用同一款逐行去重工具，学会管理多窗口、菜单和文件权限。切换三种写法，看每个动作由谁接收、状态存在哪里。',
    examples: [
      [
        'Objective-C',
        'AppKit · NSWindow',
        'trio-oc',
        'EditorWindow.m',
        'NSWindow *window = self.window;\n[window center];\n[window makeKeyAndOrderFront:nil];',
        '从窗口控制器开始。留意谁持有控制器，关闭一扇窗后，另一扇窗的原文应该还在。',
      ],
      [
        'Swift',
        'AppKit · NSWindow',
        'trio-swift',
        'EditorWindow.swift',
        'guard let window else {\n    return\n}\nwindow.center()\nwindow.makeKeyAndOrderFront(nil)',
        '沿用 AppKit 的窗口对象和响应链。对照同名的方法，留意 Swift 怎样处理可选值。',
      ],
      [
        'SwiftUI',
        'SwiftUI · WindowGroup',
        'line-lab',
        'LineDeskApp.swift',
        'var body: some Scene {\n    WindowGroup {\n        ContentView()\n    }\n}',
        '让场景创建窗口。先在两扇窗里写不同的原文，再修改共享偏好，检查两份结果。',
      ],
    ],
  },
  oc: {
    dir: 'iOSDoc/OCDoc/OC相关经验',
    file: 'OC相关经验.md',
    title: 'Objective-C 开发笔记',
    name: 'Objective-C',
    color: '#285aa2',
    intro: '从一段内存、一个对象和一次回调入手。沿着示例追踪指针、所有权和生命周期，再回到工程中排查问题。',
    examples: [
      [
        '指针',
        'int *',
        /C 语言指针/,
        'Pointer.c',
        'int n = 3;\nint *p = &n;\n*p += 1;',
        'p 保存 n 的地址。通过 *p 修改的是同一个整数，最后 n 为 4。',
      ],
      [
        '复制',
        'strong / copy',
        /strong 与 copy/,
        'Name.m',
        'NSMutableString *s =\n    [@"Ada" mutableCopy];\nNSString *name = [s copy];\n[s appendString:@"!"];',
        '原字符串变成 Ada!，不可变副本仍是 Ada。用这个例子判断属性应该怎样声明。',
      ],
      [
        '回调',
        'Block',
        /Objective-C \/ C Block/,
        'Counter.m',
        '__block int count = 0;\nvoid (^add)(void) = ^{\n    count += 1;\n};\nadd();',
        'Block 能写回 count。换成对象时，再画一遍持有关系，检查有没有闭环。',
      ],
    ],
  },
  swift: {
    dir: 'iOSDoc/SwiftDoc/Swift相关经验',
    file: 'Swift相关经验.md',
    title: 'Swift 语言与实践',
    name: 'Swift',
    color: '#b23d1b',
    intro: '从值语义和闭包读到并发隔离。先预测几行代码的结果，再查语法、工程案例和面试追问。',
    examples: [
      [
        '值语义',
        'Array',
        '类型',
        'Copy.swift',
        'var a = [1, 2]\nvar b = a\nb.append(3)\nprint(a)',
        '打印 [1, 2]。复制数组后修改 b，a 的元素数量保持不变。',
      ],
      [
        '集合',
        'map',
        '集合',
        'Map.swift',
        'let ids = [2, 4, 6]\nlet labels = ids.map { id in\n    return "Item \\(id)"\n}',
        'map 按原来的顺序产生三个标签。需要丢弃失败项时再看 compactMap。',
      ],
      [
        '并发',
        'actor',
        'Actor',
        'Counter.swift',
        'actor Counter {\n    private var value = 0\n    func add() {\n        value += 1\n    }\n}',
        '计数由 actor 隔离。试着从外部的异步函数调用 add，观察编译器在哪里要求 await。',
      ],
    ],
  },
  ui: {
    dir: 'iOSDoc/SwiftUIDoc/SwiftUI相关经验',
    file: 'SwiftUI相关经验.md',
    title: 'SwiftUI 界面开发',
    name: 'SwiftUI',
    color: '#116b82',
    intro: '把熟悉的 UIKit 交互换成状态驱动的界面。用编辑、取消与保存三个动作，判断谁持有数据、谁负责显示。',
    examples: [
      [
        '本地状态',
        '@State',
        'ui-section-6',
        'Editor.swift',
        '@State private var draft = ""\n\nvar body: some View {\n    TextField("姓名", text: $draft)\n}',
        '输入改变本地草稿。取消时直接丢弃草稿，原始姓名保持不变。',
      ],
      [
        '共享编辑',
        '@Binding',
        'ui-section-6',
        'NameField.swift',
        '@Binding var name: String\n\nvar body: some View {\n    TextField("姓名", text: $name)\n}',
        '子视图通过绑定直接修改上层的值。若需要取消，把绑定指向草稿。',
      ],
      [
        '布局',
        'VStack',
        'ui-section-5',
        'Profile.swift',
        'VStack(alignment: .leading) {\n    Text("Jobs")\n    Text("iOS")\n        .foregroundStyle(.secondary)\n}',
        '两行文字沿起始边对齐。调整外层宽度和系统字号，再检查长文本。',
      ],
    ],
  },
  py: {
    dir: 'PythonDoc',
    file: 'Python相关经验与面试手册.md/Python相关经验与面试手册.md',
    title: 'Python 开发手册',
    name: 'Python',
    color: '#256289',
    intro: '把 iOS 工程中的常见任务写成可重复运行的脚本。由对象与容器开始，逐步处理文件、依赖、并发和测试。',
    examples: [
      [
        '复制',
        'list.copy()',
        'ch03',
        'copy_list.py',
        'a = ["iOS"]\nb = a.copy()\nb.append("Mac")\nprint(a)',
        '输出只有 iOS。把 copy() 换成直接赋值，观察两个名字是否指向同一个列表。',
      ],
      [
        '去重',
        'dict.fromkeys',
        'ch05',
        'unique.py',
        'rows = ["a", "b", "a"]\nunique = list(dict.fromkeys(rows))\nprint(unique)',
        '结果按首次出现顺序保留 a、b。输入元素需要能用作字典键。',
      ],
      [
        '路径',
        'pathlib',
        'ch15',
        'paths.py',
        'from pathlib import Path\n\nroot = Path(__file__).resolve().parent\nprint(root / "data.json")',
        '把代码保存到脚本里。从另一个目录运行时，仍然得到脚本旁的 data.json 路径。',
      ],
    ],
  },
  seo: {
    dir: 'SeoDoc',
    file: 'SeoDoc.md',
    title: 'SEO 学习笔记',
    name: 'SEO',
    color: '#147254',
    intro: '从网页源码看标题、链接和页面内容。按术语、工具与检索流程阅读旧笔记，平台规则以当前官方说明为准。',
    examples: [
      [
        '页面标题',
        '<title>',
        /内容/,
        'index.html',
        '<title>手冲咖啡研磨指南</title>',
        '先说清楚这页解决什么问题。把标题单独拎出来，读者能否区分它和另一篇冲煮指南？',
      ],
      [
        '链接',
        '<a>',
        /原理/,
        'guide.html',
        '<a href="./grind.html">\n  查看研磨粗细对照表\n</a>',
        '说明目标页的内容。检查路径能否直接到达对应页面。',
      ],
      [
        '图片说明',
        'alt',
        /基本概念/,
        'photo.html',
        '<img src="grind.jpg"\n     alt="细、中、粗三种研磨颗粒">',
        '图片加载失败时，替代文字依然说明三组样本的区别。装饰性图片可留空。',
      ],
    ],
  },
  rn: {
    dir: 'ReactNativeDoc',
    file: 'ReactNative相关经验.md',
    title: 'React Native 实战',
    name: 'React Native',
    color: '#145e87',
    intro:
      '从一张出门清单开始，用 TypeScript 管理输入、勾选和筛选。把 iOS 列表经验带过来，再检查两端的实际表现。',
    examples: [
      [
        '数据',
        'TypeScript',
        'rn-model',
        'Item.ts',
        'type Item = {\n  id: string\n  title: string\n  packed: boolean\n}',
        '两条记录可以同名。更新、删除和列表复用都需要稳定的标识。',
      ],
      [
        '更新',
        'map',
        'rn-flow',
        'toggle.ts',
        'const next = items.map(item =>\n  item.id === id\n    ? { ...item, packed: !item.packed }\n    : item\n)',
        '只替换命中标识的对象。保留旧数组，便于定位一次更新的影响范围。',
      ],
      [
        '筛选',
        'filter',
        'rn-flat',
        'filter.ts',
        'const pending = items.filter(\n  item => !item.packed\n)',
        '未完成列表从原数组派生。切回全部时，不需要恢复被过滤掉的记录。',
      ],
    ],
  },
}

const md = new MarkdownIt({ html: true })
const read = (p) => readFileSync(p).toString('base64')
const site = (root, g) => join(root, g.dir, '官网/index.html')
export function guideData(root, key, ui, book) {
  const g = guides[key]
  for (const [lang, t] of Object.entries(ui)) {
    Object.assign(t, localizeGuide(key, g, lang))
  }
  const examples = g.examples.map(([label, api, target, file, code, note], index) => {
    const id = typeof target === 'string' ? target : book.chapters.find((c) => target.test(c.title))?.id
    if (!id || !book.ids.has(id)) throw Error(key + ' 示例缺少锚点 ' + target)
    const archive =
      key === 'mac' ? ['LineDesk-OC.zip', 'LineDesk-Swift.zip', 'LineDesk.zip'][index] : undefined
    if (archive && !book.files.some((item) => item.name === archive)) throw Error('缺少源码包 ' + archive)
    return { label, api, id, file, code, note, archive }
  })
  const topics = Object.values(guides).map((other) => ({
    name: other.name,
    href: other === g ? '#home' : relative(dirname(site(root, g)), site(root, other)),
  }))
  return { examples, topics, name: g.name, color: g.color, files: book.files }
}

export function renderGuide(root, key) {
  const g = guides[key],
    file = join(root, g.dir, g.file)
  const source = readFileSync(file, 'utf8')
  const body = source
    .slice(source.search(/^## /m))
    .split('<a id="🔚"')[0]
    .replace(/^> 当前总行数.*$/gm, '')
    .replace(/^ *\[打开[^\]]*官网\]\(\.\.?\/官网\/index.html\) *$/gm, '')
    .replace(/ *<a href="#前言".+$/gm, '')
  const $ = load(
    sanitize(md.render(body), {
      allowedTags: [
        ...sanitize.defaults.allowedTags,
        'details',
        'summary',
        'img',
        'sup',
        'sub',
        'u',
        'kbd',
        'del',
        'mark',
        'font',
      ],
      allowedAttributes: {
        a: ['id', 'href', 'title'],
        span: ['id'],
        font: ['id'],
        code: ['class'],
        img: ['src', 'alt'],
        td: ['colspan', 'rowspan'],
        th: ['colspan', 'rowspan'],
      },
      allowedSchemes: ['http', 'https', 'mailto'],
      allowProtocolRelative: false,
    }),
    {},
    false,
  )
  const chapters = [],
    ids = new Set(),
    aliases = new Map([['🔚', 'downloads']]),
    files = []
  $('font').each((_, node) => {
    node.name = 'span'
  })
  $('h2,h3,h4,h5,h6').each((n, node) => {
    const h = $(node),
      title = n ? h.text().trim() : '前言'
    const old = h.find('[id]').attr('id')
    let id = old || key + '-' + (h.is('h2') ? chapters.length : 's' + n)
    if (!n) id = key + '-intro'
    if (['finder', 'tools'].includes(id)) id = key + '-' + id
    if (ids.has(id) || !/^[\p{L}\p{N}_-]+$/u.test(id)) id = key + '-h' + n
    ids.add(id)
    for (const alias of [old, title, title.toLowerCase().replace(/[\s]/g, '-')]) {
      if (alias && !aliases.has(alias)) aliases.set(alias, id)
    }
    h.empty().attr('id', id).text(title)
    if (h.is('h2')) chapters.push({ id, title, sub: [] })
    else if (h.is('h3')) chapters.at(-1).sub.push({ id, title })
  })
  $('[id]').each((_, el) => ids.add($(el).attr('id')))
  const asset = (path) => {
    const filePath = realpathSync(path)
    if (!filePath.startsWith(realpathSync(join(dirname(file), 'assets')) + sep)) throw Error(path)
    return read(filePath)
  }
  $('a[href]').each((_, el) => {
    const a = $(el),
      href = a.attr('href')
    const external = (url) => {
      if (/^GitHub\b/i.test(a.text().trim())) a.addClass('github-mark')
      a.attr({ href: url, target: '_blank', rel: 'noopener noreferrer' })
    }
    if (/^(?:https?:|mailto:)/i.test(href)) return external(href)
    const [path, hash] = href.split('#').map(decodeURIComponent)
    if (!href || href === '#') return a.replaceWith(a.contents())
    if (!path) {
      const dest = aliases.get(hash) || hash
      if (!ids.has(dest) && dest !== 'downloads') throw Error(file + ' 锚点 ' + hash)
      return a.attr('href', '#' + dest)
    }
    const abs = resolve(dirname(file), path)
    if (abs === site(root, g)) return a.attr('href', '#' + (hash || 'home'))
    const other = Object.values(guides).find((t) => join(root, t.dir, t.file) === abs)
    if (other)
      return a.attr('href', relative(dirname(site(root, g)), site(root, other)) + (hash ? '#' + hash : ''))
    if (/\.(zip|txt)$/i.test(path)) {
      const name = basename(abs)
      if (!files.some((x) => x.name === name)) files.push({ name, data: asset(abs) })
      return a.attr({ href: '#downloads', 'data-asset': name })
    }
    if (!existsSync(abs) || !abs.startsWith(root + sep)) throw Error(file + ' 资源 ' + href)
    if (key === 'rn' && basename(abs) === 'ReactNative.md') {
      files.push({ name: 'ReactNative.md', data: read(abs) })
      return a.attr({ href: '#downloads', 'data-asset': 'ReactNative.md' })
    }
    external(
      'https://github.com/JobsKits/JobsDocs/blob/main/' + relative(root, abs) + (hash ? '#' + hash : ''),
    )
  })
  $('img').each((_, node) => {
    const img = $(node),
      src = decodeURIComponent(img.attr('src'))
    const mime = { '.png': 'png', '.jpg': 'jpeg', '.jpeg': 'jpeg', '.gif': 'gif' }[extname(src).toLowerCase()]
    if (!mime) throw Error(src)
    img
      .attr({ src: 'data:image/' + mime + ';base64,' + asset(resolve(dirname(file), src)), loading: 'lazy' })
      .wrap('<button type="button" class="zoom"></button>')
  })
  $('pre').each((_, el) => {
    const pre = $(el)
    if (!pre.children('code').length) pre.html($('<code>').text(pre.text()))
    const code = pre.children('code')
    const language = code.attr('class')?.replace('language-', '') || 'text'
    if (pre.closest('details').length || language === 'mermaid') return
    const summary = $('<summary>').text(language + '  ·  ' + code.text().trim().split('\n')[0].slice(0, 54))
    pre.wrap('<details></details>').before(summary)
  })
  if (chapters.length !== body.match(/^## /gm).length) throw Error(file + ' 章节数不符 ' + chapters.length)
  return { $, source, chapters, ids, files, file: basename(file), version: g.name }
}
