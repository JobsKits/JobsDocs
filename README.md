# `JobsDocs`

![Format Markdown](https://img.shields.io/badge/format-Markdown-0369a1) ![Collection Developer Notes](https://img.shields.io/badge/collection-Developer%20Notes-0369a1)

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、目录定位](#jobs-toc-heading-2)
  - [1.1、学习专题](#jobs-toc-heading-3)
  - [1.2、其他专题与工具](#jobs-toc-heading-4)
- [二、Blog 预览与发布](#jobs-toc-heading-5)
  - [2.1、先记结论](#jobs-toc-heading-6)
  - [2.2、本地同步与预览](#jobs-toc-heading-7)
  - [2.3、自动发布与手动发布](#jobs-toc-heading-8)
  - [2.4、GitHub Actions 运行边界](#jobs-toc-heading-9)
  - [2.5、官网与 GitHub Pages](#jobs-toc-heading-10)
- [三、维护规则](#jobs-toc-heading-11)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 <font id=前言>前言</font></span><!-- jobs-toc:heading-end -->

> 当前总行数：70（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[**JobsDocs 官网**](https://jobskits.github.io/JobsDocs/portal/) · [本地打开官网](./.官网/index.html) · [技术博客](https://jobskits.github.io/JobsDocs/) · [区块链学习手册](https://jobskits.github.io/JobsDocs/blockchain/)

这里用于长期收集、整理和沉淀 Jobs 日常技术文档。文档优先服务复用：能快速定位主题、能直接复制命令、能看清风险边界。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、目录定位 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、学习专题 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在[本地官网](./.官网/index.html#articles)点「学习专题」可筛选下列七站，也可直接双击对应的 `官网/index.html`。按 `⌘ K` 或 `Ctrl K` 搜全文，点击代码标题展开示例。

| 专题官网 | Markdown | 适合从这里开始 |
| --- | --- | --- |
| [macOS 桌面原生开发](./MacOSDoc/官网/index.html) | [原稿](./MacOSDoc/MacOS相关经验.md/MacOS相关经验.md) | 双窗口、菜单与文件读写，逐项对照 OC、Swift 和 SwiftUI |
| [Objective-C](./iOSDoc/OCDoc/OC相关经验/官网/index.html) | [原稿](./iOSDoc/OCDoc/OC相关经验/OC相关经验.md) | 从 C 指针到对象、Block 与运行时 |
| [Swift](./iOSDoc/SwiftDoc/Swift相关经验/官网/index.html) | [原稿](./iOSDoc/SwiftDoc/Swift相关经验/Swift相关经验.md) | 语言特性、并发与工程问答 |
| [SwiftUI](./iOSDoc/SwiftUIDoc/SwiftUI相关经验/官网/index.html) | [原稿](./iOSDoc/SwiftUIDoc/SwiftUI相关经验/SwiftUI相关经验.md) | 状态归属、布局与 UIKit 互操作 |
| [React Native](./ReactNativeDoc/官网/index.html) | [原稿](./ReactNativeDoc/ReactNative相关经验.md) | 从 iOS 开发过渡到 TypeScript 和跨平台列表 |
| [Python](./PythonDoc/官网/index.html) | [原稿](./PythonDoc/Python相关经验与面试手册.md/Python相关经验与面试手册.md) | 脚本、依赖管理与面试手册 |
| [SEO](./SeoDoc/官网/index.html) | [原稿](./SeoDoc/SeoDoc.md) | 术语、检索原理与站点内容 |

[macOS 三种写法对照](./MacOSDoc/官网/index.html#trio) · [双窗口实验](./MacOSDoc/MacOS相关经验.md/MacOS相关经验.md#first-window) · [逐行去重](./MacOSDoc/MacOS相关经验.md/MacOS相关经验.md#line-lab) · [React Native 原笔记](./ReactNativeDoc/ReactNative.md)

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">1.2、其他专题与工具 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [区块链交易所搭建指南](./区块链交易所/README.md) · [本机演练官网](./区块链交易所/官网/index.html) · [MacOS 演练](./区块链交易所/【MacOS】交易所演练.command/README.md) · [WindowsOS 演练](./区块链交易所/【WindowsOS】交易所演练.ps1/README.md) · [JobsIM 第三期选型](./区块链交易所/README.md#jobsim)
- [**FFmpeg**](https://ffmpeg.org) [交互手册](./FFmpeg/官网/index.html) · [9.0 Lei 原稿](<./FFmpeg/FFmpeg 9.0 Lei 架构、核心源码函数与面试手册.md>) · [8.1.2 原稿](<./FFmpeg/FFmpeg 8.1.2 架构、核心源码函数与面试手册.md>)
- [子网掩码图解与计算器](./子网掩码图文教程/官网/index.html) · [图文原稿](./子网掩码图文教程/子网掩码图解教程.md)
- [**CMake**](https://cmake.org/) [从两个文件到测试和打包](./CMake（构建系统）.md/CMake（构建系统）.md)
- [Bazel 实战手册](./Bazel/Bazel.md) · [Bazel 交互学习站](./Bazel/index.html) · [配套构建实验](./Bazel/lab/BUILD.bazel)
- [IM 面试手册](./IM/IM.md) · [Telegram iOS 源码精读](./IM/telegram/telegram.md) · [IM学习研讨](./IM/index.html) · [Mac 下载脚本](./IM/telegram/【MacOS】Telegram%20源代码下载.command/【MacOS】Telegram%20源代码下载.command) · [Windows 脚本目录](./IM/telegram/【WindowsOS】Telegram%20源代码下载/) · [源码文件索引](./IM/telegram/telegram.md#tg-files) · [Mac 使用说明](./IM/telegram/【MacOS】Telegram%20源代码下载.command/README.md) · [Windows 使用说明](./IM/telegram/【WindowsOS】Telegram%20源代码下载/README.md)。选好客户端后在同一目录准备工程入口。
- [iOS](./iOSDoc/) 收录 Xcode、构建问题和工程化资料。
- [Git 的使用](./Git的使用/README.md)：Git 日常与进阶、子模块、GitHub SSH、GitHub Actions，以及无法 Commit / Fetch / Pull / Push 的故障诊断与恢复。
- [手动设置 GitHub Pages](./Git的使用/Github.workflow/手动设置GitHub%20Pages.md)，包含选择仓库、开启自动发布、最小工作流与上线检查。
- `blog`：博客源码、文档同步脚本、本地预览入口和 [**Hugo**](https://gohugo.io) 配置。同步时跳过 [**Graphify**](https://github.com/safishamsi/graphify) 的 `.graphify-out/` 和旧目录 `graphify-out/`，图谱、报告和缓存只保留在本机，两个目录均由 `.gitignore` 排除。
- `.github/workflows/deploy-blog.yml`：[**GitHub Actions**](https://docs.github.com/actions) 博客发布工作流。
- 其它专题目录：按主题继续沉淀，不混放临时文件。

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">二、Blog 预览与发布 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.1、先记结论 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- `./blog/install.command` 是博客文件的统一生成入口：默认双击时同步文档并启动本地预览；传入 `--ci` 时无交互完成一次正式构建后退出。
- 正式站点由 [**Cloudflare Pages**](https://pages.cloudflare.com/) 托管，项目名为 `jobsdocs`，线上地址为 `https://jobsdocs.ccwu.cc/`。
- `./.github/workflows/deploy-blog.yml` 会在 `main` 收到推送后运行 `./blog/install.command --ci`，再把生成的 `./blog` 文件提交回 `main`；Cloudflare Pages Git 集成负责发布这个生成提交。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">2.2、本地同步与预览 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 可以双击 `./blog/install.command`，也可以在终端执行：

  ```shell
  cd blog
  ./install.command
  ```

- 脚本运行后会先展示说明并等待回车；随后执行 `./blog/sync_docs.sh`，再运行 `hugo server -D --disableFastRender`。
- 执行前需要确保本机已经安装 Hugo；可以通过 `hugo version` 检查。
- 本地预览流程会重新生成 `./blog/content/docs`、`./blog/public`及部分站点运行文件。预览结束后先检查 `git status`，确认生成差异符合预期再提交。
- `.html`／`.htm` 文件和 Markdown 一样拥有左侧目录入口，没有 README 的目录也能发布 HTML。打开后，HTML 在右侧正文区域的小窗内显示或运行，左侧导航保留；小窗提供重新运行和独立窗口入口，并允许原网页使用全屏。
- 普通专题目录同时包含 `README.md` 和 HTML 时，README 顶部也会嵌入这些小窗；`[游戏入口](./几猫国产3A大作_V1.html)` 这样的相对链接指向对应小窗。其它普通 README 仍按原规则排除。
- HTML 原样复制到 `./blog/static/jobs-html/docs/` 对应目录，随同复制 `assets/` 及浏览器保存网页生成的同名 `_files/` 资源，后者的辅助 iframe 不另列为文档。每次同步重建这份专用副本目录，原 HTML、其它静态资源和自动发布流程保留。不自动收集其它散放的同级 JS／CSS；达到 25 MiB 的 HTML 及 `_files/` 内资源不发布，PDF 仍排除。
- 首页音乐控制台始终显示播放／暂停按钮，也可使用原生音频控件。手动暂停、音量和静音会被记住；移动鼠标、切换文档和刷新都不会解除手动暂停，只有主动播放才恢复。
- 停止本地预览：回到运行脚本的终端，按 `Control + C`。
- 本地预览日志位于系统临时目录中的 `install.log`。

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">2.3、自动发布与手动发布 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 自动发布：提交源码并推送到远端 `main` 分支，`Deploy Blog` 工作流会同步文档、生成 Hugo 站点，并由 `github-actions[bot]` 把变化提交回 `main`。

  ```shell
  git push origin main
  ```

- 手动发布：打开 GitHub 仓库的 `Actions` → `Deploy Blog` → `Run workflow`，确认选择 `main` 后运行。
- 发布流程：

  ```mermaid
  flowchart LR
      A["推送 main 或手动运行"] --> B["install.command --ci"]
      B --> C["生成 blog/content 与 blog/public"]
      C --> D["机器人提交生成文件到 main"]
      D --> E["Cloudflare Pages Git 集成发布"]
  ```

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">2.4、GitHub Actions 运行边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 工作流使用 GitHub 自动提供的 `GITHUB_TOKEN` 写回本仓库，不需要 Cloudflare API Token、账户 ID 或其它 Repository secrets。
- 机器人提交使用仓库自身的 `GITHUB_TOKEN` 推送，不会再次触发同一个 GitHub Actions 工作流，因此不会递归提交。
- Cloudflare Pages 继续保持 Git 自动生产部署；机器人生成提交进入 `main` 后，由 Cloudflare 完成正式发布。
- 如果 `Commit generated files` 报 `403` 或分支保护错误，需要检查仓库 `Settings` → `Actions` → `General` 中的 Workflow permissions，以及 `main` 的分支规则是否允许 GitHub Actions 写入。
- 打开 `https://jobsdocs.ccwu.cc/jobs-git-version.js`，可以核对线上短提交号是否已更新。

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">2.5、官网与 GitHub Pages <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [**GitHub Pages**](https://pages.github.com/) 从 `gh-pages` 根目录提供博客、官网和专题。博客顶栏可直接进入官网。双击本地 `.官网/index.html` 可查看导航，阅读线上文章需联网。
- 在仓库根目录使用 [**Node.js**](https://nodejs.org/) 22.12 或更高版本。先按[发布说明](./区块链/.web/使用说明.txt)准备依赖和 [**GitHub CLI**](https://cli.github.com/)，再运行以下命令。第一条只预检，第二条将官网和博客顶部入口发布到 `gh-pages`，保留其他已上线内容。

  ```shell
  npm --prefix "区块链/.web" run deploy -- --portal-only
  npm --prefix "区块链/.web" run deploy -- --portal-only --publish
  ```

- 发布器在临时索引校验本页的 [**Git**](https://git-scm.com/) 目录过滤结果，仅从标有 `jobs-pages` 的官网文件中提取允许的静态资源。操作不改用户暂存区，推送 `main` 仍走原博客流程。

## <span id="jobs-toc-heading-11" data-jobs-toc="v2">三、维护规则 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 目录名以 `.md` 结尾时，只管理一篇 Markdown 正文和它自己的附件，附件通常放入 `assets/`。合集、分类、独立工具或包含官网的目录去掉这个后缀。改目录名时保留正文文件名，同步文内路径、官网、博客和目录过滤器清单。

- 新增文档优先写清楚问题背景、适用版本、操作步骤和验证方式。
- 更新上表七篇原稿、FFmpeg、子网掩码或交易所资料后，按[专题官网维护说明](./.专题官网/使用说明.txt)重新生成单页，再验证博客内嵌入口。各页“资料与下载”中可查数据保存位置和依赖版本。
- 第三方原文资料尽量保留原貌；Jobs 自己的补充说明单独成段，避免混淆来源。
- 命令、路径、文件名使用反引号；第三方工具第一次出现时优先补官方链接。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
