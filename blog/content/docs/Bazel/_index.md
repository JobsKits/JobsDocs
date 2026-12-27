---
title: "Bazel"
date: 2026-12-27T03:20:00+0800
draft: false
weight: 1290
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、Xcode 已经能编译，Bazel 多做了什么 - 1.1、先分清三个入口 - 1.2、加一个 Swift 文件，谁说了算 - 1.3、为什么你做了很多 App 才第一次遇到 - 二、从 Google 的 Blaze 到今天的 Bazel - 2.1、从写一串命令到声明结果 - 2.2、为什么网上的教程有"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、Xcode 已经能编译，Bazel 多做了什么](#why)
  - [1.1、先分清三个入口](#entrance)
  - [1.2、加一个 Swift 文件，谁说了算](#membership)
  - [1.3、为什么你做了很多 App 才第一次遇到](#tradeoff)
- [二、从 Google 的 Blaze 到今天的 Bazel](#history)
  - [2.1、从写一串命令到声明结果](#blaze)
  - [2.2、为什么网上的教程有两套写法](#versions)
- [三、第一次构建出一条通知](#start)
  - [3.1、准备一个能重复试的目录](#install)
  - [3.2、先看结果，再拆命令](#first-build)
  - [3.3、只留哪些文件能把它再做出来](#inventory)
- [四、打开 BUILD，读懂依赖图](#read)
  - [4.1、看懂 //Telegram:Telegram](#label)
  - [4.2、亲手拆一条规则](#rule)
  - [4.3、谁等谁，谁能同时做](#graph)
- [五、改一句话，观察哪几步重做](#experiment)
  - [5.1、先猜一次，再看终端](#predict)
  - [5.2、让构建成功，让测试故意失败](#tests)
  - [5.3、自己写一个隐藏正文的通知目标](#create)
- [六、不用翻遍仓库，问 Bazel 三个问题](#query)
  - [6.1、改这个文件，会牵动谁](#deps)
  - [6.2、目标、配置、实际命令差在哪儿](#analysis)
  - [6.3、按下回车以后，错误在哪一步](#stages)
  - [6.4、Lyft 的扩展瘦身，为什么查一条路径还不够](#lyft-paths)
- [七、规则、工具链和缓存怎么配合](#inside)
  - [7.1、BUILD 和 .bzl 是谁调用谁](#starlark)
  - [7.2、加第三方库，版本和可见性在哪里管](#modules)
  - [7.3、同事编过，我就不用编了吗](#cache)
  - [7.4、换到空目录，为什么三步都能省](#shared-cache)
- [八、沿着 Telegram 找回 .xcodeproj](#telegram)
  - [8.1、用刚学的标签读真实源码](#trace)
  - [8.2、为什么不直接敲 bazel build](#generate)
  - [8.3、第二天打开工程，改代码要重新生成吗](#day)
  - [8.4、Telegram 声明了通知扩展，这次就一定会打进去吗](#telegram-extension)
- [九、哪些知名 App 真的用过 Bazel](#apps)
  - [9.1、今日头条、抖音、企业微信、个人微信和手机 QQ](#china)
  - [9.2、同样是 iOS，为什么有人迁入，有人改回去](#world)
  - [9.3、LINE iOS 的 CI 快了，为什么还换回 Xcode](#line-ios)
  - [9.4、换成今天的 Bazel，哪些判断还成立](#line-today)
  - [9.5、抖音的 JoJo 怎样接手 CocoaPods 工程](#douyin-jojo)
  - [9.6、今日头条切换 Scheme，为什么代码高亮没跟着变](#toutiao-index)
  - [9.7、企业微信、个人微信和手机 QQ 各解决了哪一层问题](#tencent-boundaries)
  - [9.8、Spotify 怎样边发版边换构建系统](#spotify-release)
- [十、自己的 App 值得迁移吗](#adopt)
  - [10.1、先量你每天真正等在哪儿](#measure)
  - [10.2、如果真的想试，先迁一个小目标](#pilot)
- [十一、排错与日常速查](#trouble)
  - [11.1、先故意拼错，再读第一条错误](#fail)
  - [11.2、关掉文档前，试着回答三道题](#commands)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：392（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

你从 [**Telegram iOS**](https://github.com/TelegramMessenger/Telegram-iOS) 拉下几万份文件，双击却找不到主工程。明明创建一个空 App 时，Xcode 立刻就给了你 `.xcodeproj`。这支团队为什么还要让每个接手的人多走一步？

先做个小实验。把通知里的「小林：我到站了」改成「小林：我在东门」，生成署名的那一步还需要再做吗？能用终端证明自己的猜测，再去读 Telegram 的构建文件，里面那些冒号和双斜杠就有了具体含义。

[打开交互演示](../../jobs-html/docs/Bazel/index.html) · [下载配套实验](../../jobs-html/docs/Bazel/index.html#download) · [查看 App 案例](#apps) · [回到 Telegram iOS 专题](../../jobs-html/docs/IM/index.html#tg-project)

## 一、<span id="why">Xcode 已经能编译，Bazel 多做了什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 1.1、<span id="entrance">先分清三个入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**[Bazel](https://bazel.build/about/intro) 是一套构建和测试工具。** 你告诉它要哪个结果，每个结果需要哪些输入、遵守什么规则。它沿着依赖找到要做的工作，判断哪些能复用、哪些能并行，最后调用编译器等工具完成任务。

| 你要做的事 | 普通 iOS 工程常见做法 | Telegram iOS 这份源码 |
| --- | --- | --- |
| 打开编辑器看代码、下断点 | 双击工程或工作区 | 先生成 `Telegram/Telegram.xcodeproj`，以后也能双击 |
| 改某个模块要编哪些文件 | 在 Xcode 看目标成员、同步文件夹和编译阶段 | 找对应的 `BUILD` 或 `BUILD.bazel`，看源文件列表和依赖 |
| 找进程从哪一句开始跑 | UIKit 工程常见 `main.m`，Swift 项目也可能是 `@main` | [main.m](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/Telegram-iOS/main.m) 仍调用 `UIApplicationMain` |

你习惯把前两件事放在同一份工程里。这个仓库把它们拆开了。上游在 [忽略规则](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/.gitignore) 中排除了生成的工程。**下载下来的是生成工程所需的定义。** Finder 打开隐藏文件也变不出尚未生成的主工程。其他使用 Bazel 的项目完全可以采用不同的编辑方式。

### 1.2、<span id="membership">加一个 Swift 文件，谁说了算</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设你给聊天模块新增 `UnreadBadge.swift`，自己电脑能编译，同事拉下来却报「找不到类型」。你会先看文件有没有提交，再查 Target Membership。换到使用 Bazel 的工程，前一个问题照旧，后一个问题换个地方找答案。

- 找到负责聊天模块的 `swift_library`。它描述一组要编成 Swift 库的源文件。若 `srcs` 逐项列文件名，就把新文件加进去。若用了 `glob` 按模式取文件，确认新文件落在匹配范围且没被排除。
- 如果新文件引用别的模块，检查 `deps` 里是否声明了依赖。能在编辑器跳进某个类，和构建时能导入它，是两件事。
- 先构建这个库，再构建使用它的 App。遇到文件列表或索引没有刷新，再按团队流程重新生成工程。只改生成出来的 `project.pbxproj`，下次生成可能丢失。

**这一步换来了什么？** 模块的作者可以在模块旁边维护依赖。开发机、持续集成服务器（CI）和工程生成器都能从这些定义出发。做代码审查时，新增了哪些依赖也能直接看到。两台机器仍须对齐 SDK、构建参数和工具链。

### 1.3、<span id="tradeoff">为什么你做了很多 App 才第一次遇到</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

普通 [**Xcode**](https://developer.apple.com/xcode/) 项目本来就支持增量编译、并行和命令行构建。一个人维护两个 Target，最慢的一步如果是等模拟器启动，引入 Bazel 对这段等待几乎没有帮助。

想象 80 个开发者每天都在编译同一个没改过的音视频库。即便每人第二次都很快，第一遍还是会做很多次。把输入和工具固定下来，配置共享缓存，有机会让后来的人直接拿到前面那次的结果。另一方面，若所有代码都塞在一个超大的编译动作里，改一处就牵动整个动作，换工具也不会自动把模块拆好。

| 工具 | 常回答的问题 | 和 Bazel 一起出现时 |
| --- | --- | --- |
| Xcode、Scheme | 在哪个设备上，用哪个配置运行、调试哪个程序 | 能继续用编辑器、断点和模拟器 |
| Swift 编译器、Clang、链接器 | 怎样把源代码变成可执行程序 | 仍然由这些工具干具体工作 |
| CocoaPods、Swift Package Manager | 从哪儿取包，怎样描述和集成库 | 职责有重叠，团队可以做桥接。SwiftPM 本身也能构建和测试 |
| [rules_xcodeproj](https://github.com/MobileNativeFoundation/rules_xcodeproj) | 怎样把 Bazel 目标呈现给 Xcode | 按选定的顶层目标生成工程，具体构建模式由项目配置 |
| Bazel | 为得到某个结果，哪些任务真正需要做 | 组织依赖、执行动作、缓存结果、运行测试 |

## 二、<span id="history">从 Google 的 Blaze 到今天的 Bazel</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="blaze">从写一串命令到声明结果</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

你可以写一个脚本，按顺序生成图片、编译库、链接 App。后来图片只在一款 App 里使用，另一个 App 不需要。再后来两款 App 共用一个库，每个脚本又各编了一次。为了跳过没变的工作，脚本开始记时间、分支和执行顺序。容易踩的坑是漏写一个判断，改了文件却拿到了旧包。

Google 在大型代码库里也要解决这类问题。[Blaze](https://bazel.build/about/faq) 是 Google 内部的构建系统，Bazel 源自它。思路是让各个模块描述自己的输入和产物，再由工具计算本轮需要执行的任务。这类工具叫[基于产物的构建系统](https://bazel.build/basics/artifact-based-builds)。构建图中的节点可以是库、生成文件、测试或应用。

### 2.2、<span id="versions">为什么网上的教程有两套写法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 时间 | 当时的变化 | 今天读代码怎么用 |
| --- | --- | --- |
| 2015 年 | Google 将 Bazel 开源。可读[团队回顾](https://blog.bazel.build/2019/10/17/bazel-reaches-10-milestone.html) | 公开项目能使用这种构建方式，Google 内部的服务器和缓存并不会随安装包一起出现 |
| 2019 年 10 月 | [Bazel 1.0 发布](https://blog.bazel.build/2019/10/17/bazel-reaches-10-milestone.html) | 团队开始给版本兼容性更明确的承诺，接手老项目先看版本 |
| 5 到 7 代 | [Bzlmod 从实验走向默认开启](https://blog.bazel.build/2024/12/09/bazel-8-release.html) | 外部依赖逐步改写在 `MODULE.bazel`，过渡期可以看到新旧文件同时存在 |
| 2024 年 12 月 | [Bazel 8](https://blog.bazel.build/2024/12/09/bazel-8-release.html) 默认关闭旧的 WORKSPACE 依赖机制 | 复制旧教程里的仓库声明前，先看项目怎样取依赖 |
| 2026 年 1 月 | [Bazel 9](https://blog.bazel.build/2026/01/20/bazel-9.html) 移除旧机制 | 新练习用 `MODULE.bazel`。旧仓库按锁定版本跑或按[迁移指南](https://bazel.build/external/migration)处理，单纯改文件名不够 |

**一眼辨别版本。** 有 `.bazelversion` 就先读它。没有就看 README、项目自带的启动器、CI 配置。Telegram 这版把版本放在 [versions.json](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/versions.json)。别因为机器上恰好有某个版本，就把它当成所有仓库的标准。

## 三、<span id="start">第一次构建出一条通知</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="install">准备一个能重复试的目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

实验用 macOS、Bazel 9.2.0 和几份文本文件。它不需要 Telegram 账号，也不用生成 iOS 工程。没有电脑时先看[网页演示](../../jobs-html/docs/Bazel/index.html#demo)，有电脑再用下面的命令核对。

- **拿到文件。** 仓库里直接复制本篇同级的 `lab` 文件夹到空目录，或从[网页下载实验包](../../jobs-html/docs/Bazel/index.html#download)并解压。进入这份副本的 `lab`，后面会改动其中的两份样例文本。Mac 上可在终端输入 `cd ` 后拖入文件夹再回车。
- **确认位置。** 执行下面三行。找不到 `BUILD.bazel` 时，先看是不是还在解压后的外层目录。`.bazelversion` 是隐藏文件，Finder 中按 `⌘⇧.` 可以显示。

```sh
pwd
ls -a
cat .bazelversion
```

- **选择工具。** 已经装好 9.2.0 的读者可以直接用它。换仓库频繁时推荐 [Bazelisk](https://bazel.build/install/bazelisk)，它会按项目选取 Bazel 版本。先查现有命令，避免覆盖已有工具。直接使用 Bazel 二进制时，它不会根据这个文件自动切换自己的版本。首次可能联网下载程序和内置规则所需的依赖。

```sh
command -v bazel
command -v bazelisk
```

在使用 [Homebrew](https://brew.sh/) 的 Mac 上，两者都没有时可以执行下面的安装命令。它会安装 [bazelisk 软件包](https://formulae.brew.sh/formula/bazelisk)。若机器只提供 `bazelisk` 命令，后文命令开头的 `bazel` 都可换成 `bazelisk`。

```sh
brew install bazelisk
```

在 `lab` 里确认版本。输出应包含 `9.2.0`。已经安装 `bazel` 却版本不对时，先用 `type -a bazel` 看实际命令，再看 `USE_BAZEL_VERSION` 是否覆盖了文件选择。

```sh
bazel --version
```

> 本文用 macOS 终端验证。示例规则调用了 Unix 的 `tr`、`cat`、`printf`，测试时还会调用 `diff`。Windows 读者可以在 WSL 的 Linux 环境中尝试，原生 PowerShell 不能照抄这些命令。构建陌生工程可能执行仓库里的程序，先审阅规则。

### 3.2、<span id="first-build">先看结果，再拆命令</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```sh
bazel build --subcommands //:preview
cat bazel-bin/preview.txt
```

终端最后一行应是 **小林：我到站了**。先把句子里的冒号当成拼接好的标点。不要去编辑 `bazel-bin/preview.txt`，它是下一轮构建可能覆盖的产物。

| 命令片段 | 这次的意思 |
| --- | --- |
| `bazel` | 启动或联系构建服务。第一次启动可能比第二次久 |
| `build` | 生成指定的结果，完成后停下 |
| `--subcommands` | 列出子命令，方便认出目标。遇到共享缓存，还要看执行摘要，见[两份输出目录的对照实验](#shared-cache) |
| `//:preview` | 选根包里的 `preview` 目标。冒号前面没有目录名，因为 `BUILD.bazel` 就在实验根目录 |
| `bazel-bin` | 一般是指向当前配置输出目录的便捷链接。想查真实位置用 `bazel info bazel-bin` |

**没有成功就先停在这里。** 若显示 `no such target`，看目标拼写。若显示 `Error downloading`，先看失败的 URL 和证书提示。连工具都没取到时，改通知文字没有用。[到排错表逐项核对](#trouble)。

### 3.3、<span id="inventory">只留哪些文件能把它再做出来</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```text
lab/
├── .bazelversion          告诉 Bazelisk 选择 9.2.0
├── .gitignore             跳过构建产生的便捷链接
├── MODULE.bazel           声明当前模块
├── MODULE.bazel.lock      记录外部依赖解析信息
├── BUILD.bazel            定义实验目标
├── preview.bzl           定义运行与测试规则
├── expected.txt          用于对比的原始通知
├── sender.txt             小林
└── message.txt            我到站了
```

这是生成通知要认的几份文件。`MODULE.bazel` 里的 `module(name = "im_preview")` 给本模块起名。锁文件由工具管理，和应用运行时的配置无关。`bazel-bin`、`bazel-out` 等运行后出现的链接无需当作源码搬走。

## 四、<span id="read">打开 BUILD，读懂依赖图</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<span id="label">看懂 //Telegram:Telegram</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[标签（Label）](https://bazel.build/concepts/labels) 是目标的地址。按 `@仓库名//包路径:目标名` 来拆。主仓库里常省略仓库名。`//` 从该仓库根目录起算，冒号右边找 `name`。目标可以描述一个库，也可以直接代表某个文件。

| 看到的写法 | 去哪儿查 |
| --- | --- |
| `//:preview` | 根目录的构建文件里找 `name = "preview"` |
| `:body` | 在当前包找 `body`。实验只有根包，等价于 `//:body` |
| `//Telegram:Telegram` | 前半个 Telegram 是目录，后半个是该包里的目标。同名只是选择 |
| `//Telegram:Telegram_xcodeproj` | 同一个包的另一个目标，生成供 Xcode 打开的工程 |
| `@rules_swift//swift:swift.bzl` | 在当前仓库可见的外部仓库 `rules_swift` 中找 `swift` 包里的规则文件。仓库别名以具体项目为准 |

**什么叫包？** 目录里有 `BUILD` 或 `BUILD.bazel`，就形成一个[包边界](https://bazel.build/concepts/build-ref)。它包含下级目录中的文件，遇到另一个包就停。若在 `Chat/Views` 下新增一份构建文件，原来 `Chat` 包里的 `glob(["**/*.swift"])` 可能突然少收一批文件。先核对边界，再查缓存。

### 4.2、<span id="rule">亲手拆一条规则</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

打开 `lab/BUILD.bazel`。先只看负责处理正文的这一段。`genrule` 是 Bazel 自带的[通用规则](https://bazel.build/versions/9.2.0/reference/be/general#genrule)，适合这里的小型文件变换。

```starlark
genrule(
    name = "body",
    srcs = ["message.txt"],
    outs = ["body.txt"],
    cmd = "tr -d '\\r\\n' < '$<' > '$@'",
)
```

- `name` 给这项工作取名。输入 `bazel build //:body`，就只要正文这份结果。
- `srcs` 声明读取的文件，`outs` 声明必须交付的文件。输出名 `body.txt` 和目标名 `body` 可以不同。
- `cmd` 里，Bazel 会先把 `$<` 换成唯一输入路径，把 `$@` 换成唯一输出路径，再交给 Shell 执行。`tr` 在这里删除所有回车和换行，所以实验限定一行文字。多行聊天消息不能照搬。
- 另一个目标 `preview` 有两个输入，用 `$(location :author)` 和 `$(location :body)` 分别定位。写死桌面的绝对路径，换一台机器就会出问题。

### 4.3、<span id="graph">谁等谁，谁能同时做</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart LR
  S["sender.txt"] --> A["author<br/>处理署名"]
  M["message.txt"] --> B["body<br/>处理正文"]
  A --> P["preview<br/>拼成通知"]
  B --> P
  P --> R["show<br/>打印结果"]
  P --> T["preview_test<br/>比较结果"]
  E["expected.txt"] --> T
```

**这张图的箭头沿数据流向。** 读 `deps` 时从想要的结果反过来问「它需要谁」。只请求 `preview` 时，右侧的展示程序和测试都不必执行。`author` 和 `body` 互相不依赖，谁先结束都对。拼接需要等两份输入可用。

在 Swift 规则里，你常看到 `deps = [":ChatCore"]`，表示依赖一个库。在这个文件变换里，上一条规则生成的文本被当作 `srcs` 读入，两者都能构成依赖。具体允许哪些属性，由规则定义。

## 五、<span id="experiment">改一句话，观察哪几步重做</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="predict">先猜一次，再看终端</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

接着第三章已经成功构建的目录往下走。保留同一份缓存、相同配置，以下命令只改练习副本。每轮观察 `SUBCOMMAND` 附近的目标名，特别留心一个字都没改时会发生什么。

```sh
bazel build --subcommands //:preview
touch message.txt
bazel build --subcommands //:preview
```

第二条命令只改时间戳。接着换一种行尾。`printf` 把行尾从 Unix 的 LF 换成 CRLF，读起来还是同一句话。

```sh
printf '我到站了\r\n' > message.txt
bazel build --subcommands //:preview
cat bazel-bin/preview.txt
```

现在真的改一句，再让署名也变一次。

```sh
printf '我在东门\n' > message.txt
bazel build --subcommands //:preview
cat bazel-bin/preview.txt
printf '小周\n' > sender.txt
bazel build --subcommands //:preview
cat bazel-bin/preview.txt
```

| 操作 | 本次执行的通用规则 | 最后读到的文字 |
| --- | --- | --- |
| 首次构建，尚无可复用结果 | `author`、`body`、`preview` | 小林：我到站了 |
| 直接再跑，或只改时间戳 | 无 | 小林：我到站了 |
| LF 改成 CRLF | `body` | 小林：我到站了 |
| 正文改成「我在东门」 | `body`、`preview` | 小林：我在东门 |
| 接上一步，把小林改成小周 | `author`、`preview` | 小周：我在东门 |

以上是 macOS 上 Bazel 9.2.0 的实测，统计范围只有图中的三条 `genrule`。Bazel 还会列出内部工作，日志里的 `total actions` 未必等于这张表。已配置共享缓存或者以前做过同样修改，也可能需要执行更少的命令。

**最值得停一下的是换行符。** 源文件字节变了，所以 `body` 重做。`tr` 去掉行尾后，`body.txt` 和上次逐字节相同，`preview` 收到的输入没变，能继续用以前的结果。查到某个目标可能受影响，不代表它一定会执行。

这就是 [Skyframe 的变更剪枝（change pruning）](https://bazel.build/versions/9.4.0/reference/skyframe)能省下的工作。用 Bazel 9.4.0 在独立副本复测，[反向依赖查询](#deps)列出了 `preview`。只改行尾时仍然只执行 `body`，改成「我在东门」才连同 `preview` 一起执行。读[大型 App 的重编报告](#line-ios)时，也要把图上能走到的目标和这次真正执行的动作分开看。

### 5.2、<span id="tests">让构建成功，让测试故意失败</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先把署名还原，保留改过的正文。运行下面三行。最后一行预期会失败。

```sh
printf '小林\n' > sender.txt
bazel run //:show
bazel test --test_output=errors //:preview_test
```

`run` 会先构建可执行目标并运行它。`show` 打印「小林：我在东门」。`test` 启动测试程序，用 `diff` 将预览与 `expected.txt` 对比。前面一个减号表示期待的旧行，加号表示实际拿到的新行。

```diff
-小林：我到站了
+小林：我在东门
```

这正好区分了两种「成功」。生成器按要求拼出了新文字，但验收样例期望原来的句子。确认这次只想做练习，就还原输入并强制重跑测试。

```sh
printf '我到站了\n' > message.txt
bazel test --nocache_test_results --test_output=errors //:preview_test
bazel run //:show
```

看到 `PASSED` 和「小林：我到站了」就回到了初始内容。`--nocache_test_results` 让测试真的执行，已有的编译或生成结果仍可复用。把 `run` 用在单纯生成文本的 `//:preview` 上会遇到目标不可执行的问题。

### 5.3、<span id="create">自己写一个隐藏正文的通知目标</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

产品又提了一个需求。锁屏通知只能显示「小林 发来一条消息」。你可以先拼好完整通知，再把正文截掉。这样一来，哪怕用户看不见正文，每次修改正文也可能要重做这一步。更直接的写法是只读取署名。

另复制一份原始 `lab`，在这份副本的 `BUILD.bazel` 末尾追加下列规则。保留第一份目录，后面的查询仍然在原实验里做。

```starlark
genrule(
    name = "brief",
    srcs = [":author"],
    outs = ["brief.txt"],
    cmd = """cat "$<" > "$@"
             printf ' 发来一条消息\\n' >> "$@" """,
)
```

```sh
bazel build //:brief
cat bazel-bin/brief.txt
bazel query --noimplicit_deps 'deps(//:brief)'
```

应该得到「小林 发来一条消息」。依赖结果只有 `brief`、`author` 和 `sender.txt`。你刚给一个新功能划出了最小输入范围。换回原来的实验目录，再读下一章。

## 六、<span id="query">不用翻遍仓库，问 Bazel 三个问题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<span id="deps">改这个文件，会牵动谁</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```sh
bazel query --noimplicit_deps 'deps(//:preview)'
bazel query --noimplicit_deps 'rdeps(deps(//:preview), //:message.txt)'
bazel query --noimplicit_deps 'rdeps(//:all, //:message.txt)'
```

- 第一行往上游找，返回 `preview` 自己、`author`、`body` 和两份输入。`--noimplicit_deps` 隐去隐式依赖，让第一眼看到的图更简单。
- 第二行把搜索范围限定在生成预览所需的目标里，反向找谁依赖正文。你会看到 `message.txt`、`body` 和 `preview`，看不到 `author`。
- 第三行的范围扩大到根包所有规则及其依赖，多了 `show` 和 `preview_test`。`//:all` 只选根包规则，`//...` 会递归匹配整个仓库，第一次读大工程应尽量缩小范围。

想知道为什么一个扩展拉进了聊天模块，可以问 [somepath](https://bazel.build/query/guide)。在实验里先把两端换成确实存在的两个目标，看看中间经过了谁。

```sh
bazel query --noimplicit_deps 'somepath(//:show, //:message.txt)'
```

从展示程序沿依赖走，应经过 `preview`、`body` 到达 `message.txt`。引号留着，避免 zsh 先解释括号。要验证删掉这条依赖能否彻底断开两端，接着做 [Lyft 的多路径实验](#lyft-paths)。

### 6.2、<span id="analysis">目标、配置、实际命令差在哪儿</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```sh
bazel cquery --output=files //:preview
bazel aquery 'mnemonic("Genrule", deps(//:preview))'
```

| 你想问 | 该查什么 | 这条命令能证明什么 |
| --- | --- | --- |
| 规则里写了哪些依赖 | [query](https://bazel.build/query/guide) | 看声明的关系。`select` 按条件选项时，可能包含多条候选分支 |
| 这次选中了哪一份 | [cquery](https://bazel.build/query/cquery) | 在给定配置下查目标。上例列出产物路径，这台 Mac 上以 `darwin_arm64-fastbuild/bin/preview.txt` 结尾 |
| 需要安排哪些具体动作 | [aquery](https://bazel.build/query/aquery) | 看分析出来的输入、命令、输出。上例筛出三条 Genrule，列出顺序没有执行先后含义 |
| 这次到底执行了哪些 | `build --subcommands`、执行摘要和[执行日志](https://bazel.build/versions/9.4.0/remote/cache-remote) | 用目标名定位命令，再区分本机执行、远程执行和缓存命中。[命中磁盘缓存时也可能列出子命令](#shared-cache) |

转到 iOS，模拟器和真机即使都是 arm64，也有不同 SDK、目标平台和签名条件。要解释 Xcode 里的一次失败，先对齐它那次构建的参数。默认配置下的 `cquery` 不能代替指定模拟器配置的查询。

### 6.3、<span id="stages">按下回车以后，错误在哪一步</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart TD
  L["加载 BUILD 和 .bzl<br/>找目标和声明的依赖"] --> A["分析配置与规则<br/>确定工具、输入和输出"]
  A --> E["执行阶段<br/>按依赖检查每个动作"]
  E --> Q{"有可复用的结果吗"}
  Q -->|有| H["使用已有结果"]
  Q -->|无| R["运行工具并记录结果"]
  H --> D["向后续动作提供产物"]
  R --> D
```

[构建阶段](https://bazel.build/extending/concepts)是定位问题的顺序。找不到包，先看目录。找不到能编 iOS 的工具链，先看分析阶段。Swift 报类型错误，说明至少已经走到了调用编译器的环节。真实构建里多个目标的工作可能交错，最后一行 `Build did NOT complete successfully` 通常没有前面第一条具体错误有用。

### 6.4、<span id="lyft-paths">Lyft 的扩展瘦身，为什么查一条路径还不够</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Apple 地图里查看车费报价，为什么要把 Lyft 主 App 的界面库也装进扩展？[Lyft 工程团队在 2024 年的复盘](https://eng.lyft.com/integrating-extensions-into-large-scale-ios-apps-8f15dc5f3be9)里给出了排查过程。他们先从扩展的依赖中筛出 `swift_library` 目标，再用 `allpaths` 查扩展到体积最大的界面库之间的所有路径，发现有六个上游依赖会引入这个库。只切断其中一处，其他路径仍能把同一个库带回来。

**在通知实验里复现这个问题。** 假设锁屏只需要署名，有人却把消息原文和完整预览都列进了输入。取一份干净的 `lab` 副本，在 `BUILD.bazel` 末尾追加这一条 [filegroup](https://bazel.build/versions/9.4.0/reference/be/general#filegroup)。它给一组文件起名，方便查询，不会生成真的 iOS 扩展。

```starlark
filegroup(
    name = "lock_inputs",
    srcs = ["message.txt", ":preview"],
)
```

在副本根目录运行。第一条按规则类型筛选，第二条只找一条路，第三条把所有路径经过的节点和边输出为图文本，不需要安装画图工具。

```sh
bazel query \
  --noimplicit_deps \
  'kind("genrule rule", deps(//:lock_inputs))'
bazel query \
  --noimplicit_deps \
  'somepath(//:lock_inputs, //:message.txt)'
bazel query \
  --noimplicit_deps \
  --output=graph \
  'allpaths(//:lock_inputs, //:message.txt)'
```

在两个独立的实验副本里，Bazel 9.2.0 和 9.4.0 的第一条查询都列出了 `author`、`body`、`preview`。其中 `author` 只负责署名，根本不读正文。要找引入正文的原因，就得指定路径的两端。两次 `somepath` 都返回了直接依赖，但[查询语言只保证返回任意一条路径](https://bazel.build/versions/9.4.0/query/language#somepath-allpaths)。`allpaths` 才会给出所有路径合在一起的子图。

| 逐次替换 `lock_inputs` 的 `srcs` | 重跑最后一条命令，看谁还依赖正文 |
| --- | --- |
| `["message.txt", ":preview"]` | 有一条直接依赖，还有一条经 `preview`、`body` 抵达正文 |
| `[":preview"]` | 直接依赖消失，完整预览仍要读正文 |
| `[":author"]` | 图里没有节点和边。此时构建 `bazel build //:lock_inputs` 仍能拿到署名 |

**图上少了依赖，安装包能小多少？** Lyft 逐项改变扩展依赖，用自己的 CI 工具比较压缩包与解包后的大小，最终把取报价的必要逻辑放进一个很小的独立模块。团队报告扩展二进制从 45 MB 降到 15 MB，代价是两处报价逻辑要保持一致。项目里有条件依赖时，先用[实际配置的 cquery](#analysis)复核路径，再量同一发布配置下的产物。节点数换算不出字节数。

**原文有一处开关含义写反了。** 按 [Apple 的扩展开发指南](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/ExtensionScenarios.html)，`APPLICATION_EXTENSION_API_ONLY=YES` 要求只用扩展允许的 API。开启这项检查本身不会让框架失去被扩展链接的资格。在 [rules_apple 5.5.0 的 ios_framework](https://github.com/bazelbuild/rules_apple/blob/5.5.0/doc/rules-ios.md#ios_framework-extension_safe) 中把 `extension_safe` 设为真时，会在编译和链接时传入 `-application-extension`。遇到链接警告，先查依赖库是否按扩展要求构建、是否调用受限 API。

## 七、<span id="inside">规则、工具链和缓存怎么配合</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<span id="starlark">BUILD 和 .bzl 是谁调用谁</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`BUILD.bazel` 写「这里要生成一个通知预览」，`preview.bzl` 写「怎样提供可运行的展示程序和测试程序」。两者都使用 [Starlark](https://bazel.build/rules/language)，语法看起来像 Python，但不能拿 `python3 BUILD.bazel` 运行。

在实验里顺着这四处往下读，比背 API 更容易。

- `load(":preview.bzl", "preview_test", "show_preview")` 从当前包导入两个名字。`show_preview(name = "show", src = ":preview")` 用规则声明一个目标。
- 在 `preview.bzl` 底部找到 `show_preview = rule(...)`。`implementation` 指到 `_show_impl`。参数 `ctx` 是当前目标的上下文，`ctx.file.src` 指向一个输入文件。
- `_program` 先声明文件，再用 `ctx.actions.write` 注册写出可执行文件的动作。`DefaultInfo` 告诉 Bazel 要启动哪个文件。`runfiles` 让程序运行时能以 `actual.txt` 找到预览结果，换目录也能读。
- 测试还拿到 `expected.txt`。它运行 `diff -u`，比较结果决定通过与否。这里用了系统 Shell 工具方便教学，跨机器严格复用时要把工具版本和执行环境也管起来。

[宏](https://bazel.build/extending/macros)适合把经常一起声明的几个目标写成一种调用方式。[规则](https://bazel.build/extending/rules)负责分析目标、提供信息和注册动作。只想批量创建很多份同类测试，先考虑宏。真要引入一种新工具，再看自定义规则。

### 7.2、<span id="modules">加第三方库，版本和可见性在哪里管</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在大工程里常有三道关。第一道是项目能否取得外部仓库，第二道是规则有没有引用对方目标，第三道是对方是否允许这条依赖。

| 位置 | 要核对的内容 |
| --- | --- |
| [MODULE.bazel](https://bazel.build/external/module) | `bazel_dep` 声明直接模块依赖。依赖图解析后选中的版本可能不同。项目也可用扩展或覆盖规则接入本地仓库 |
| [MODULE.bazel.lock](https://bazel.build/external/lockfile) | 记录注册表文件摘要、扩展求值等信息。通常随源码管理，方便别人复现。不要靠手改锁文件试版本 |
| `BUILD.bazel` | `load` 导入规则，`deps` 等属性里引用具体目标。能下载仓库，和某个库是否链接进 App 是两个问题 |
| [visibility](https://bazel.build/concepts/visibility) | 决定哪些包可以依赖目标。先问是不是该依赖公开接口，别一碰报错就把所有内部库设成公开 |
| [.bazelrc](https://bazel.build/run/bazelrc) | 命令默认选项和命名配置。`--config=sim` 只有项目真的定义了这组配置才有意义 |

**两个库要同一个模块的不同版本，谁来选？** 假设一个要求 `D 1.0`，另一个要求 `D 1.1`。在版本兼容、没有覆盖规则和其他更高要求时，[Bzlmod 的最小版本选择](https://bazel.build/versions/9.4.0/external/module)会选 `1.1`，即使仓库里已经有 `1.2`。这是外部模块的解析。回到源码，若聊天只调用排版库，排版库才调用字体库，聊天目标只需声明对排版库的[直接依赖](https://bazel.build/versions/9.4.0/concepts/dependencies)。等聊天也直接调用字体库时，再给它补上这条边。

想查外部模块，执行 [`bazel mod graph`](https://bazel.build/versions/9.2.0/external/mod-command)。这个实验没有声明外部模块，默认只看见根模块 `im_preview`。加上 `--include_builtin` 就能看到 `bazel_tools` 等内置依赖。这也解释了为什么小工程会有锁文件，首次运行仍可能联网。查询后工具可能自动向锁文件补充记录。

想解释为什么同一行命令在同事电脑上选项不同，用 `bazel build --announce_rc //:preview` 查有哪些配置生效。看日志前先区分仓库配置、用户配置和环境变量，不要把带有私人路径或凭据的整份输出公开粘贴。

### 7.3、<span id="cache">同事编过，我就不用编了吗</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先想想同一行 Swift 在不同 SDK 下可能得到什么。即使文件名和内容一样，编译器版本、参数、架构或导入模块变了，原来的结果也可能不能用。Bazel 按动作声明的输入、命令、环境和执行条件等来判断能否复用。没有声明的外部状态是风险。

- **本地增量**。同一台机器再次构建，能省掉没变的工作。示例里的署名就是最小的一步。
- **[远程缓存](https://bazel.build/remote/caching)**。团队安排共享服务，命中时取回动作结果和对应文件。结果索引记录去哪找文件，内容存储按摘要保存文件。要管理读写权限，评估源码、产物和日志的保密要求。
- **[远程执行](https://bazel.build/remote/rbe)**。把需要执行的任务交给合适的工作机。需要配置执行平台、工具链和调度服务。iOS 编译还得有适合的 Apple 环境。
- **[沙箱](https://bazel.build/docs/sandboxing)**。尽量让动作只看见声明的输入，帮助发现漏写依赖。它的隔离能力受系统和执行方式影响，不能当作安全运行未知代码的保证。

如果一个脚本偷偷读取开发者桌面上的配置，自己打包正常，CI 打出来却是另一个主题。应先把配置声明成输入，固定生成工具，移除写死的绝对路径。扩大共享缓存前，先确保同样的输入能稳定得到相同的结果。

### 7.4、<span id="shared-cache">换到空目录，为什么三步都能省</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[LINE iOS 的复盘](#line-ios)提了一个问题。跟踪输入、隔离动作都要花时间，为什么团队反而可能更快？**只有能判断两次工作是否等价，才敢跳过第二次。** 让 A 和 B 从各自空的输出目录出发，共用一份[磁盘缓存](https://bazel.build/versions/9.4.0/remote/caching#disk-cache)。再在 B 里改一句没人编过的正文。

在**刚解压的 `lab` 的上一级目录**运行整段。它把实验复制到临时目录，忽略本机的 Bazel 配置，首次可能下载依赖。确认 `bazel` 命令可用。用 Bazelisk 时，副本默认选 9.2.0。想对照 9.4.0，可在下面的 `set -e` 后加一行 `export USE_BAZEL_VERSION=9.4.0`，只在括号内生效。

```sh
(
  set -e
  trial="$(mktemp -d)"
  cp -R lab "$trial/lab"
  cd "$trial/lab"
  bazel --version

  jobs_build_preview() {
    bazel --batch \
      --ignore_all_rc_files \
      --output_user_root="$trial/user" \
      --output_base="$trial/$1" \
      build //:preview \
      --disk_cache="$trial/shared" \
      --subcommands
    cat bazel-bin/preview.txt
  }

  jobs_build_preview A
  jobs_build_preview B
  printf '我在东门\n' > message.txt
  jobs_build_preview B
)
```

| 构建与执行摘要 | 三条 `genrule` 做了什么 |
| --- | --- |
| A 首次构建，`3 darwin-sandbox` | 处理署名、处理正文、拼接，三步都在本机执行 |
| B 首次构建，`3 disk cache hit` | 三步都从共享目录取回，输出仍是「小林：我到站了」 |
| B 改正文后，`1 action cache hit`、`2 darwin-sandbox` | 署名沿用，正文和拼接重新执行，得到「小林：我在东门」 |

在同一台 Apple 芯片 Mac 上，Bazel 9.2.0 和 9.4.0 都得到上表结果。**第二次也打印了三条 `SUBCOMMAND`，但三条规则都命中了磁盘缓存。** 这解释了为什么要对照执行摘要。这里验证的是相同动作能否复用。真把缓存放到另一台机器上，还要算上传、下载和等待时间，不能拿这组数字预测 CI 会快多少。

## 八、<span id="telegram">沿着 Telegram 找回 .xcodeproj</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<span id="trace">用刚学的标签读真实源码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下只对应 Telegram iOS 13.5 的 [4334a025cfdf](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f)。没有下载也能点开下面的行号。先把这条路径走通，不用读完两千多行配置。

- **找版本。** [versions.json](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/versions.json) 约定 Xcode 27.1 和 Bazel 9.2.0。再看 [MODULE.bazel](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/MODULE.bazel#L223-L260)，有些规则来自仓库里的本地目录。只安装系统 Bazel 不能补齐这些文件。
- **找源文件。** [Telegram/BUILD 第 373 行附近](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L373-L386)，`objc_library` 定义 `Main`，纳入 `main.m`。`swift_library` 定义 `Lib`，纳入 `Application.swift`。和通知里的两路输入一样，先把各自的职责认出来。
- **找 App。** 在同一文件搜 [ios_application](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2033-L2093)，名字为 `Telegram` 的目标在 `deps` 里引用 `:Main` 和 `:Lib`，还有框架、资源和签名等设置。
- **找工程。** 再看 [xcodeproj](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2096-L2105)，目标叫 `Telegram_xcodeproj`，选择 `:Telegram` 等顶层目标。生成器据此知道要向 Xcode 展示哪些内容。

```mermaid
flowchart TD
  M["main.m"] --> O["Main · Objective-C 库"]
  S["Application.swift"] --> L["Lib · Swift 库"]
  O --> A["//Telegram:Telegram"]
  L --> A
  F["框架和资源等"] --> A
  A -->|作为顶层目标| P["//Telegram:Telegram_xcodeproj"]
  P -->|运行生成器| X["Telegram/Telegram.xcodeproj"]
  A -->|按平台编译和打包| B["Telegram.app"]
```

图里上半部分只挑出几条依赖，下面两条路径描述两种用途。**生成工程不要求先得到一个签完名的 App。** 生成成功也不能证明将来能装机。

### 8.2、<span id="generate">为什么不直接敲 bazel build</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 [ProjectGeneration.py](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/ProjectGeneration.py#L12-L53) 找 `run`，会看到工具如何拼出工程生成目标，以及怎样写入 `xcodeproj.bazelrc`。下面把长命令的核心部分抽出来辨认。真正执行时还要带上游准备的配置和参数。

| 你在日志中看到的核心片段 | 它要求做什么 |
| --- | --- |
| `Make.py … generateProject …` | 项目提供的入口，组织配置、工具路径和生成步骤 |
| `bazel run //Telegram:Telegram_xcodeproj` | 构建并运行工程生成器，得到供 Xcode 使用的工程 |
| `bazel build //Telegram:Telegram` | 请求构建应用目标，实际产物受平台、打包和签名设置影响 |
| Xcode 中的 `⌘R` | 用选中的 Scheme 和运行目的地构建并尝试启动。这个工程的 `Generate Bazel Dependencies` 阶段还会调用 Bazel |

**自己操作时按这个顺序。** [找官方仓库和提交](../../jobs-html/docs/IM/index.html#tg-download) → [核对工具并生成工程](../../jobs-html/docs/IM/index.html#tg-build) → [按该版本的模拟器配置运行](../../jobs-html/docs/IM/index.html#tg-simulator)。上游工具可能关闭正在运行的 Xcode，直接调用前先保存工作。配套 Mac 脚本对这一版做了保留已有窗口的处理。

模拟器这次使用 Xcode 27.3，和版本文件不同。跳过版本比对只代表继续尝试，不代表所有 SDK 都兼容。再把下面三个阶段分开，就不容易在出错时从头重装。

- Xcode 能搜到 `ChatController.swift`，说明工程和文件引用有进展。
- 模拟器出现 `Start Messaging`，说明这个构建已经能启动。真机还要解决[签名和能力配置](../../jobs-html/docs/IM/index.html#tg-device)。
- 点登录出现 `API_ID_INVALID`，先按[应用凭据排查](../../jobs-html/docs/IM/index.html#tg-login)。换构建工具不会给应用补发有效的 API 身份。

### 8.3、<span id="day">第二天打开工程，改代码要重新生成吗</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

修改一个已纳入目标的 Swift 方法，通常先直接在 Xcode 编译。新增、移动文件或者修改依赖时，先看 `BUILD` 里的列表、匹配模式和包边界，再根据生成器同步方式刷新工程。切换了大版本分支、移动整个仓库或更新工具链，就重新核对配置里生成的路径。遇到老工程还指向搬家前的位置，优先按当前目录重新生成。

**可以做一次只读核对。** 在 Telegram 源码根目录运行以下命令，不用登录、签名或触发构建。换提交后行号会变，这几个名字比记行号更实用。

```sh
cat versions.json
grep -nE '^[[:space:]]*name = "(Main|Lib|Telegram|Telegram_xcodeproj)"' Telegram/BUILD
grep -n 'UIApplicationMain' Telegram/Telegram-iOS/main.m
grep -n '_xcodeproj' build-system/Make/ProjectGeneration.py
```

### 8.4、<span id="telegram-extension">Telegram 声明了通知扩展，这次就一定会打进去吗</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

打开 [Telegram iOS 当前主分支的 BUILD](https://github.com/TelegramMessenger/Telegram-iOS/blob/master/Telegram/BUILD) 可以看上游的写法。为了让你能逐行核对，下面仍按 [8.1 节](#trace)的固定提交追一遍。先猜一下，能搜到 `NotificationServiceExtensionLib`，是否足以证明某个安装包里有通知服务扩展？

- **先看 App 选择了什么。** [主目标的 extensions 属性](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2071-L2081)用了 `select`。[disableExtensions 开关](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L76-L99)默认关闭，普通分支列出分享、通知等扩展。若构建参数把 `disableExtensions` 设为真，这个属性就选空列表。
- **再看扩展怎样找到库。** [版本后缀](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L173)为 `v1`，所以实际目标叫 `//Telegram:NotificationServiceExtensionv1`。[扩展的 deps](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L1759-L1781)指向另一个包里的 [NotificationServiceExtensionLib](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/NotificationService/BUILD#L5-L34)，在那里才能看到源码范围和它依赖的库。
- **最后看产物。** `query` 能看到候选依赖。要问这次选中了哪个分支，用与打包一致的配置跑 `cquery`。要回答实际交付了什么，再打开同一次构建生成的 `.app/PlugIns/`，按扩展的 `Info.plist` 核对标识。只看生成工程的文件树无法回答最后一个问题。

这里核对的是源码。拿自己的扩展做[路径排查](#lyft-paths)时，起点选扩展目标。若从主 App 出发，找到的一条路径可能只供主界面使用。

## 九、<span id="apps">哪些知名 App 真的用过 Bazel</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 9.1、<span id="china">今日头条、抖音、企业微信、个人微信和手机 QQ</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**今日头条、抖音、企业微信都有 iOS 团队自己的记录。** 个人微信和手机 QQ 的 iOS 主工程还缺少直接证据。读这些文章时，先看作者负责哪款产品、哪个端，再看当时迁移到了哪一步。

| 产品 | 资料能确认什么 | 可以带回自己工程的问题 |
| --- | --- | --- |
| 今日头条 iOS | [头条团队](https://developer.volcengine.com/articles/7599494361223299091)用 Bazel 构建，先后用 Tulsi 和 `rules_xcodeproj` 生成工程 | [切换 Scheme 后，为什么高亮还停在旧代码上？](#toutiao-index) |
| 抖音 iOS | [舒彪的技术分享](https://developer.volcengine.com/articles/7599494325920170027)介绍了以 Bazel 为核心的内部构建系统 JoJo | [怎样让现有 CocoaPods 工程接入？](#douyin-jojo) |
| 企业微信 iOS | [2022 年团队复盘](https://cloud.tencent.com/developer/article/2193450)明确写到已完成 Bazel 工程迁移，部分模块完成组件化 | [知道两个库有依赖，怎样定位到具体哪行代码？](#tencent-boundaries) |
| 个人微信 iOS | [后端仓库回顾](https://cloud.tencent.com/developer/article/1881386)记录了 Bazel 迁移。[iOS 编译优化](https://cloud.tencent.com/developer/article/1564372)谈的是客户端编译开销。**iOS 主工程未核实** | [怎样识别一个头文件带来的重复工作？](#tencent-boundaries) |
| 手机 QQ iOS | [手机 QQ 架构复盘](https://developer.cloud.tencent.com/article/2418076)记录了业务解耦和独立编译。**iOS 主工程未核实** | [怎样防止底层模块反过来依赖业务？](#tencent-boundaries) |

这些记录只对应分享时的工程。企业微信与个人微信是两款产品，抖音 iOS 的做法也不能直接推到 TikTok 或 Android。

### 9.2、<span id="world">同样是 iOS，为什么有人迁入，有人改回去</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 项目 | 公开证据 | 建议带着什么问题去读 |
| --- | --- | --- |
| Telegram iOS | [固定版本的主工程规则](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2033-L2110) | [App 目标和工程生成器各在哪里？](#trace) [这次打包会带上通知扩展吗？](#telegram-extension) |
| Spotify iOS | [2023 年迁移复盘](https://engineering.atspotify.com/2023/10/switching-build-systems-seamlessly)记录了从 CI、本地开发到正式发版的切换 | [怎样证明新构建的安装包可以发给用户？](#spotify-release) |
| Lyft iOS | [2024 年扩展工程实践](https://eng.lyft.com/integrating-extensions-into-large-scale-ios-apps-8f15dc5f3be9)用 Bazel 分析依赖 | [为什么删掉一条依赖，扩展还是很大？](#lyft-paths) 用 `allpaths` 找出其他路径 |
| LINE iOS | [2020 年采用经历](https://engineering.linecorp.com/en/blog/improving-build-performance-line-ios-bazel/)及[2023 年日文复盘](https://engineering.linecorp.com/ja/blog/line-bazel) | [CI 已经提速，为什么还要换回去？](#line-ios) 再看[放到今天，哪些判断仍然成立](#line-today) |

**面试里怎么说更准确？** 可以说「我在 Telegram iOS 的构建文件里确认了应用目标和生成器的关系，也在独立工程里验证了增量构建。头条和抖音的做法我读过团队复盘。至于微信和 QQ 主工程，我还没找到能直接证明的材料。」这样别人追问，你能马上打开文件或跑一条命令。

### 9.3、<span id="line-ios">LINE iOS 的 CI 快了，为什么还换回 Xcode</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

LINE iOS 有 200 多万行代码、200 多个模块。团队在 2020 年把 CI 和本地调试都迁到 Bazel，2022 年夏决定把默认构建切回 Xcode 原生构建系统（`xcodebuild`）。Jung Giuk 在 2023 年 8 月 29 日发表于 LINE Engineering 的[日文原文《LINEはなぜBazelを使わないことにしたのか？》](https://engineering.linecorp.com/ja/blog/line-bazel)中复盘了这次取舍。

**一次提速，能省掉谁的等待？** 作者报告迁移后构建速度约为原来的两倍。CI 切分支、从空目录重新构建时，别的机器往往已经编过相同的库。共享缓存让测试包更早交给 QA，提交代码的人也能更快拿到检查结果。轮到你在本机改一行代码，旧库本来就在，刚改的那部分又很可能没人编过。不能据此推算你每次按 `⌘R` 都能少等一半时间。

为了单看本地增量，团队**关闭远程缓存，保留本地构建结果**，对两套系统分别测了三种改动，每种重复数次取平均值。

| LINE 的改动 | 在自己的工程里值得追问 |
| --- | --- |
| 主模块只改一行 | 从保存到再次命中断点，哪一步占时最长？ |
| 跨两个模块编辑四个文件，并删除一个文件 | 哪些模块重新编译了？被删文件是否还留在工程索引里？ |
| 切换分支，引入大批变更 | 有多少旧产物还能用？重新生成工程和索引花了多久？ |

原文的结果是两者整体接近，小改动时 `xcodebuild` 更快。构建报告还显示，在他们的配置下，Bazel 重编了更多模块，涉及间接依赖。回看[换行符实验](#predict)就能明白为什么要查执行记录。只读依赖图，推不出下一次编译要花多久。

**另一些等待根本没进构建计时器。** 当时团队要把各模块的索引合到 Xcode 里，路径对不上时，项目能编过，编辑器却可能标红或跳不到定义。为 Bazel 目标改过的 LLDB 配置，还可能让原生目标的断点失效。遇到新工具链需要临时补丁时，两套入口都得有人维护。团队最终优先保住日常编辑和调试体验，另找办法复用构建产物。

### 9.4、<span id="line-today">换成今天的 Bazel，哪些判断还成立</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

截至 2026 年 12 月 27 日，[官方发布表](https://bazel.build/release)把 [9.4.0](https://github.com/bazelbuild/bazel/releases/tag/9.4.0) 列为 Bazel 9 的最新长期支持版。下表按这个版本和各规则库的独立文档复核。原文末尾也提到了 `rules_xcodeproj` 带来的改善。**升级 Bazel、升级 Apple 规则、升级工程生成器是三件事。**

| 原文谈到的问题 | 今天如何判断 |
| --- | --- |
| 外部库的间接依赖要手工维护 | **旧机制已变。** [Bazel 9 移除了旧的 WORKSPACE 机制](https://blog.bazel.build/2026/01/20/bazel-9.html)。Bzlmod 会解析模块依赖图并选择版本。源码实际用到哪些目标，仍要在 [BUILD 中声明直接依赖](#modules)，无需逐项抄下整棵依赖树。 |
| CI 提速，本地小改却未必快 | **区分场景仍然有用。** 官方也建议[分开统计全新构建与增量构建](https://bazel.build/advanced/performance/build-performance-breakdown)。[共享缓存实验](#shared-cache)能验证复用条件。两套工具在你的 App 上谁快，要用相同改动重测。 |
| 混编和导入二进制库要自己打补丁 | **已有现成规则。** [rules_swift 4.5.0](https://github.com/bazelbuild/rules_swift/blob/4.5.0/doc/rules.md#mixed_language_library) 的 `mixed_language_library` 把 Clang 和 Swift 两个目标配成混编库。[rules_apple 5.5.0](https://github.com/bazelbuild/rules_apple/blob/5.5.0/doc/rules-apple.md#apple_dynamic_xcframework_import) 提供 XCFramework 导入规则。试点时拿自己的混编模块和二进制依赖验证。 |
| 补全、跳转和断点曾经失灵 | **有支持，体验要实测。** [rules_xcodeproj 4.1.0](https://github.com/MobileNativeFoundation/rules_xcodeproj/blob/4.1.0/README.md#features) 明确支持索引和调试。先在目标模块跳到定义，再让断点停在那里，用 LLDB 的 `po` 查看一个已知对象。 |
| 可以调试，能否照旧归档发布 | **区分两个入口。** [rules_apple 的 xcarchive 规则](https://github.com/bazelbuild/rules_apple/blob/5.5.0/doc/rules-xcarchive.md#xcarchive) 可以把应用重新打成 `.xcarchive`。[工程生成器的 FAQ](https://github.com/MobileNativeFoundation/rules_xcodeproj/blob/4.1.0/docs/faq.md#does-the-archive-action-work) 仍不保证在生成的工程里点 Archive 能得到正确归档。 |
| 共享缓存出问题难查、难清 | **排查有工具，运维仍要做。** 遇到[缓存未命中](https://bazel.build/versions/9.4.0/remote/cache-local)，可以比对两次执行日志。若命中却拿到错误结果，要另查漏报的输入、工具版本和写入来源。[远端清理](https://bazel.build/versions/9.4.0/remote/caching)取决于后端，按摘要存放的文件很难按某一次构建精准删除。 |

以 [9.4.0 的一项优化](https://github.com/bazelbuild/bazel/releases/tag/9.4.0)为例，同时启用磁盘和远程缓存、磁盘缓存为空时，Bazel 减少了不必要的远端上传。若你关掉远程缓存来测本地改一行，这项优化就解释不了耗时差异。本手册复测了通知实验，未复现 LINE 的私有工程，也未把表内规则版本放进同一个 iOS 工程联合验证。决定是否切换默认入口，接着看[如何做对照试验](#measure)。

### 9.5、<span id="douyin-jojo">抖音的 JoJo 怎样接手 CocoaPods 工程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[2022 年的字节跳动技术沙龙](https://www.bagevent.com/event/7999230)里，[抖音工程师舒彪介绍的 JoJo](https://developer.volcengine.com/articles/7599494325920170027)可以直接接手标准 [**CocoaPods**](https://cocoapods.org/) 工程。当时抖音走的就是这条路。今日头条则把业务放在一个大仓库，第三方库和基础库仍由 CocoaPods 管理。只看仓库里有没有 `Podfile`，判断不了最后是谁调用编译器。

**谁来翻译工程？** JoJo 为不同的工程组织方式写了适配规则，把静态库、动态库和它们的依赖关系转成统一的描述，再交给构建系统处理。这里有字节团队自己维护的工具。只装 Bazel 并在原工程里执行 `bazel build`，它不会自动读懂 `Podfile`。

**第一次编译，拿什么查缓存？** 上一次编译留下的 `.d` 文件可以告诉你当时读过哪些文件。新机器上连第一次编译都没做过，等编译完成再查缓存就晚了。JoJo 为此做了快速依赖扫描，先找出输入，再查有没有可复用的结果。未命中时，才需要决定在哪里执行。网络慢时，它还会结合本机 CPU 和集群负载减少或暂停远程任务。

今天 [Bazel 9.4 的动态执行](https://bazel.build/versions/9.4.0/remote/dynamic)允许同一个动作在本地和远端竞速，采用先完成的一方的结果。它要求有能执行任务的远端服务，只有共享缓存还不够。文中按网速调整调度的策略属于 JoJo。试点时选一个既有编译宏又带资源包的 Pod，先比对两边的编译参数和包内资源，再分别在快网、慢网下记录缓存命中、传输和执行时间。这样才能分清是复用帮了忙，还是下载比重编还慢。

### 9.6、<span id="toutiao-index">今日头条切换 Scheme，为什么代码高亮没跟着变</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[头条 iOS 团队的工程优化复盘](https://developer.volcengine.com/articles/7599494361223299091)里，**47 秒、22 秒和 16 秒量的是 首次打开 Xcode 工程的耗时（冷启动）**，依次对应 Tulsi、原版 `rules_xcodeproj` 和团队改过的版本。测试机是 M1 Pro、32 GB 内存，使用 `rules_xcodeproj` 1.4.0 的 Build with Bazel 模式。这组数字不能用来估算生成工程、编译或启动 App 的时间。

同一份 `public.m` 分别编进 App A 和 App B，两个 App 用不同的宏。简化 Xcode 工程里的目标依赖后，编辑器看得见这份文件，却难以推断该用哪一套参数。于是从 B 切回 A，亮着的还是 `IS_APP_B` 那段代码。构建一次，Bazel 按完整依赖生成的索引让高亮恢复正常。一动键盘，编辑器又按自己的设置计算索引，错误重现。

团队把生成工程里的源码引用归到相应的 App 目标下，让 Xcode 知道文件属于哪个 App。各库的编译选项仍有差别，团队又让自研的 BitSky 服务通过 [aquery](https://bazel.build/versions/9.4.0/query/aquery) 取得每份文件的编译参数，交给索引服务。Bazel 侧的库边界依然保留。代价是 Xcode 打开 Build Phases 页面更慢，还要维护这套服务。

**拿新版生成器怎么验？** [Tulsi 已归档](https://github.com/bazelbuild/tulsi)，原文使用的生成器版本也早于[本次核对的版本](#line-today)。选一个被两个 App 共用、宏值不同的文件，按 A → B → A 切换 Scheme。每次都在构建前、构建后、再编辑一行后检查高亮和跳转。出错时，用相同配置的 `aquery` 对照编译动作里的 `-D` 参数。如果编译参数正确，只有编辑后高亮错了，就有理由先查编辑索引。

### 9.7、<span id="tencent-boundaries">企业微信、个人微信和手机 QQ 各解决了哪一层问题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设消息预览库意外依赖了登录页面。你查到了两个目标之间的路径，下一步该改哪儿？腾讯的几篇复盘分别提供了四种排查和迁移方法。

**企业微信 iOS，定位到代码行。** [组件化复盘](https://cloud.tencent.com/developer/article/2193450)把两个问题分开查。这个组件用了外部哪些符号？外面又有哪些地方在用它？编译器的 `.d` 可以追到头文件，链接错误能暴露缺失的符号。团队用 Clang 的 LibTooling 和 ASTMatcher 分析语法树，把定义、引用各自的文件和行列号配起来。拿上面的例子说，`allpaths` 能找到中间的账户库，语法树能进一步指出是哪个方法创建了登录页。若预览只需要用户名，可以改为由调用方传入，再复查依赖路径和登录前后的预览结果。

**个人微信 iOS，查重复解析的成本。** [微信终端团队 2020 年的案例](https://cloud.tencent.com/developer/article/1564372)用 `-ftime-trace` 统计各编译单元处理头文件的次数和耗时。一个模型把 WCDB 查询相关的声明写进公共头文件，连只读用户名的调用方也得处理数据库头文件。文章给出的一种拆法是把数据库相关声明移进 `XXModel+WCDB.h`，只让需要它的文件导入。复测既看头文件被处理了几次，也看从开始到结束实际等了多久。并行任务的耗时直接相加会重复计算同一段时间。

**手机 QQ，避免依赖长回来。** [手机 QQ 团队在 2024 年的复盘中](https://developer.cloud.tencent.com/article/2418076)介绍了如何按层约束依赖方向，同层业务通过接口和路由通信，并在合入时检查边界。频道、小世界等业务可以独立编译运行。把这个思路用到自己的 Bazel 工程，可以用 [visibility](https://bazel.build/versions/9.4.0/concepts/visibility) 限制哪些包能直接依赖登录页实现，再用 [allpaths](#lyft-paths) 检查预览库能否经其他库间接到达它。后一项是本手册的应用示例，原文没有确认手机 QQ iOS 主工程使用 Bazel。

**微信后端，给迁移留退路。** [2021 年后端团队的仓库回顾第 3.1 节](https://cloud.tencent.com/developer/article/1881386)讲了 2017 年从 Blade 切到 Bazel 时的文件名冲突。两种工具都要读 `BUILD`。他们让旧工具优先读 `BUILD_OF_BLADE`，再用 `blade2bazel` 保存旧描述并生成新的 `BUILD`。每日构建暴露转换遗漏，开发者短期维护两份文件，按仓库逐个切换。在自己的试点里，可以跨模块移动一个源文件，确认新旧入口都能识别变化，再试着只切换构建入口恢复旧流程。

### 9.8、<span id="spotify-release">Spotify 怎样边发版边换构建系统</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[Spotify iOS 团队的 2023 年复盘](https://engineering.atspotify.com/2023/10/switching-build-systems-seamlessly)里，已有的 Ruby DSL 和 YAML 描述了模块、源码和资源。团队用它们生成了两千多份 `BUILD.bazel`，只手写了约 30 到 50 份。开发者仍在熟悉的地方改模块配置，新旧构建系统就能并行工作。对照[微信后端的双份配置](#tencent-boundaries)，这一步省掉的是每次改动都要手工同步的成本。

| 团队量的是什么 | 复盘中的变化 | 为什么变快 |
| --- | --- | --- |
| 一项包含 800 多个测试目标的 CI 配置 | 超过 45 分钟降至不足 10 分钟 | 远程缓存复用产物，远程执行分摊重任务 |
| 提交改动到收到合并前 CI 反馈 | 约 80 分钟降至 20 分钟 | 还做了模块隔离，结合查询和 `bazel-diff` 选出受影响的测试，减少实际工作量 |

**先让最慢的 CI 任务跑起来，再让开发者自愿试用，最后才换发版入口。** 试点期间，本地与 CI 用不同的构建系统，故障很难在本机重现。Spotify 逐步扩大本地使用范围，2023 年 5 月决定停用旧的本地构建系统。[LINE](#line-ios) 在同一个决策点更看重日常编辑和调试的损耗。比较这两家时，除了算 CI 省下几分钟，也要记录一次失败需要多久才能在本机重现。

**发版前怎样发现少打了一个文件？** Spotify 每小时用两套系统各出一份优化过的发布包。先对文件清单，再比图片等资源、`Info.plist` 和 JSON 的内容，最后核对二进制里的符号。员工设备先试约两周，再逐步开放给外部测试者。切换后又保留了几轮旧构建，必要时还能发紧急修复版。

换成[通知扩展](#telegram-extension)，可以故意在试验分支漏掉一份本地化资源。即便编译成功，包对比也应该报出少了哪个文件。补回资源后，再在设备上确认通知会显示对应语言的文案。若差异工具没报警，或旧入口已经无法生成可用的修复包，先补上这两项再切发版流程。

## 十、<span id="adopt">自己的 App 值得迁移吗</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<span id="measure">先量你每天真正等在哪儿</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把一次 `⌘R` 分开计时。编译、链接、拷贝资源、安装和启动各用了多久？如果时间主要花在启动后的网络请求，改构建系统答错了题。还要把「分支刚切完第一次编」和「只改了一个方法」分开记录。

| 用例 | 保持一致的条件 | 要看什么 |
| --- | --- | --- |
| 新同事首次打开 | 同一台机器、同一提交、版本和网络 | 下载、生成、索引到首次断点的总时间 |
| 改一处页面文字 | 相同配置，已有可用结果 | 重跑动作、编译到可交互耗时 |
| 改底层公共接口 | 同样的接口修改和测试范围 | 受影响目标数、最慢的串行依赖链 |
| CI 重跑同一提交 | 区分本地结果、空缓存和预热过的共享缓存 | 等待、下载、上传、执行时间和机器成本 |

对每种情况多做几轮，记下典型耗时和最慢的几次。再记一笔编辑器里断点失效、补全卡顿、更新规则的时间。不要用迁移前的首次构建和迁移后的第二次构建比速度。

**照着 [LINE 的三种改动](#line-ios)再多做一轮。** 先让两套系统各自构建好同一份基线，关掉远程缓存，分别应用相同的改动。然后恢复基线，按团队日常方式开启共享缓存，重复测试。每次都从相同状态出发，避免上一轮刚写入的结果干扰下一轮。把 CI 从提交到拿到测试包的时间，和本地从保存到命中断点的时间分开记。前者明显缩短、后者反而变长时，可以先保留 CI 试点，暂缓切换全员默认入口。

### 10.2、<span id="pilot">如果真的想试，先迁一个小目标</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 选一个依赖少、输出可验证的模块，例如消息预览格式化。保留原有 Xcode 构建作为对照，在单独分支做试验。
- 固定编译器、SDK 和规则版本，列出输入、资源及测试。先让新旧路径跑同一批样例。验证同事换目录也能构建，测一遍故意失败的测试。
- 再试一个真实的开发闭环。加文件、接依赖、改资源、调试断点、跑模拟器，记录哪些步骤需要重新生成工程。有多个 App 共用源码时，加测[切换 Scheme 后再编辑](#toutiao-index)。切回原生入口再试一次相同的断点，检查两套调试配置是否互相干扰。
- 两套构建长期并行时，先确定文件列表和依赖由哪一份配置维护。若原工程负责维护，可参考 [Spotify 的做法](#spotify-release)生成 `BUILD`，用一次跨模块移文件的改动检查两边是否同步。还要明确升级工具链后由谁修规则、查缓存、验证归档。
- 暂时只让 CI 旁路验证。若收益来自远程缓存，再单独评估命中率、传输成本和写权限。扩大范围前，确认同事能在本地重现 CI 失败，且新旧入口对同一提交产出的[扩展](#telegram-extension)、资源、配置和符号差异都能解释。

**一个判断。** 如果你当前只有几个 Target，团队用 Xcode 开发流畅，先处理不必要的脚本、重复拷贝和过大的模块。若很多模块跨语言共享、构建频繁、多人重复做相同工作，又有工程师维护工具链，才值得安排上面的对照试验。

## 十一、<span id="trouble">排错与日常速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 11.1、<span id="fail">先故意拼错，再读第一条错误</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 `lab` 根目录试一次。第一行里的字母顺序故意写错，随后两行用来定位和恢复。

```sh
bazel build //:preveiw
bazel query //:all
bazel build //:preview
```

本次第一行给出 `no such target` 并提示 `preview`。Bazel 已经找到了根包，接下来要改的是目标名。清除缓存没法帮你拼对单词。

| 看到的现象 | 优先做的检查 |
| --- | --- |
| 命令找不到或版本不对 | `type -a bazel`，回到有 `.bazelversion` 的位置重新检查 |
| 不在工作区、`no such package` | 检查当前目录、`MODULE.bazel` 和对应包的 `BUILD`。路径大小写也要一致 |
| `not visible` | 看依赖方包名和目标的 `visibility`，问维护者是否有公开接口 |
| 找不到工具链 | 核对执行平台、目标平台、SDK 和版本。Mac 上可用 `xcode-select -p` 与 `xcrun --sdk iphonesimulator --show-sdk-path` 只读核对 |
| 下载失败 | 区分下载 Bazel 本体、解析模块、取仓库源码三个阶段。检查具体域名与证书，保留校验 |
| `BUILD` 里有文件，编辑器搜不到 | 用 `query` 确认实际目标，核对工程生成时选择的顶层目标，必要时重新生成 |
| 每次都很慢 | 先看子命令、配置差异、输入和[时间线](https://bazel.build/advanced/performance/json-trace-profile)，确认是否多次写入变化的时间戳或路径 |

### 11.2、<span id="commands">关掉文档前，试着回答三道题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**想知道缓存在哪，先查这些路径。** `workspace` 是当前工作区，`output_base` 对应该工作区的输出基础目录。`bazel clean` 会丢失本地构建产物，影响下一轮时间，排错时先保留现场。`shutdown` 用来停掉对应的构建服务，也无需每次执行。

```sh
bazel info workspace
bazel info output_base
bazel info bazel-bin
```

- **只改 `expected.txt`，需要重新拼通知吗？** 不需要。它属于测试的输入。用 `bazel query --noimplicit_deps 'rdeps(//:all, //:expected.txt)'` 核对。
- **看到三个 Genrule，就能说执行了三次命令吗？** `aquery` 给出动作图，`--subcommands` 能列出命令。再看执行摘要里有几个缓存命中，试着解释[为什么 B 第一次构建也能全部命中](#shared-cache)。
- **删除一份生成的 Xcode 工程，App 的启动代码还在吗？** 在本例中，`main.m` 和描述它的 `BUILD` 仍在源码仓库。只存在于生成工程里的手工改动可能丢失。理解这点即可，不必真的删工程。

需要核对开关时，先用本机 `bazel help build`，再查[命令参考](https://bazel.build/reference/command-line-reference)。遇到新名词可以查[官方术语表](https://bazel.build/reference/glossary)，回到实验用一个具体文件解释它。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
