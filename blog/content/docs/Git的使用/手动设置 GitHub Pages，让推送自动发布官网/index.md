---
title: "手动设置 GitHub Pages，让推送自动发布官网"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 1150
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、找到要设置的仓库 - 二、已有工作流时，手动开启一次 - 2.1、先确认权限和公开范围 - 2.2、设置发布来源 - 2.3、第一次主动发布 - 三、新仓库没有工作流时，先发布一个最小页面 - 3.1、准备一个可以直接打开的首页 - 3.2、在仓库根目录增加工作流 - 四、只想发布现成静态文件时，也可选择"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、找到要设置的仓库](#repository)
- [二、已有工作流时，手动开启一次](#setup)
  - [2.1、先确认权限和公开范围](#access)
  - [2.2、设置发布来源](#select-source)
  - [2.3、第一次主动发布](#first-run)
- [三、新仓库没有工作流时，先发布一个最小页面](#starter)
  - [3.1、准备一个可以直接打开的首页](#html)
  - [3.2、在仓库根目录增加工作流](#workflow)
- [四、只想发布现成静态文件时，也可选择分支模式](#branch)
- [五、确认上线的是本次提交](#verify)
- [六、按现象排查](#diagnose)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：113（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[**GitHub Pages**](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages) 托管静态网页，适合官网、文档和作品集。它可以分发网页里的脚本，无法替你持续运行后端服务、数据库或本机安装器。

## 一、<span id="repository">找到要设置的仓库</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先看网页左上角的 `所有者 / 仓库名`。打开 **Code**，检查默认分支的 `.github/workflows/`。如果有工作流使用 `actions/deploy-pages`，先读它的发布条件和上传目录，通常无需再建一份。两个工作流向同一站点发布时，后完成的一次可能把前一次的内容盖掉。

下面两个仓库的工作流都叫 **Website · GitHub Pages**，配置文件均为 `.github/workflows/website-pages.yml`。每次推送到 `main` 后，工作流会用 `.github/Pages/Build.mjs` 从这次提交中导出允许公开的文件。本地目录的层数与线上网址的层数没有对应关系。

| 想发布的站点 | 去哪个仓库点 Settings | 源文件从哪里取 | 使用默认域名时的预期地址 |
| --- | --- | --- | --- |
| Mac 环境工具官网 | [JobsMacEnvVarConfigs 的 Pages 设置](https://github.com/JobsKits/JobsMacEnvVarConfigs/settings/pages) | 该仓库的 `官网/` | `https://jobskits.github.io/JobsMacEnvVarConfigs/` |
| 桌面扩展官网 | [JobsGenesis 的 Pages 设置](https://github.com/JobsKits/JobsGenesis/settings/pages) | 该仓库的 `OS@Extension/官网/` | `https://jobskits.github.io/JobsGenesis/` |

`JobsMacEnvVarConfigs` 有自己的仓库。扩展官网由 `JobsGenesis` 负责，把网页成品放在其站点根目录，网址末尾无需再拼 `OS@Extension/官网/`。自定义域名和真实地址以发布后显示的链接为准。上面的设置页只对有权限的人可见。

想设置其它项目，向浏览器地址栏输入 `https://github.com/OWNER/REPO/settings/pages`，把 `OWNER` 和 `REPO` 换成实际所有者和仓库名。在一个仓库选择发布来源不会替其它仓库开启 Pages。

对于这两个项目，新增图片时还要检查 [**Git**](https://git-scm.com/docs/gitattributes) 属性和发布清单。只有已提交、在 `.gitattributes` 标为 `jobs-pages`、同时列入 `.github/Pages/Build.mjs` 的站点文件才会被选中。两份清单不一致会让构建停止。标记控制的是网页成品，公开仓库里其它已提交文件仍可被查看。下面的最小示例只复制一份首页，无需这套清单。

## 二、<span id="setup">已有工作流时，手动开启一次</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果仓库已有发布工作流，登录 [**GitHub**](https://github.com) 后只需在**这个仓库**打开 **Settings → Pages → Build and deployment → Source → GitHub Actions**。接着手动跑一次发布，在 **Visit site** 检查首页。以后推送到发布分支，工作流会自动更新网站。

### 2.1、<span id="access">先确认权限和公开范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 选择发布来源需要仓库管理员或维护者权限。免费方案支持公开仓库，私有仓库还要查看账号方案和组织策略。具体范围见[发布来源与权限](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)。
- 按任何人都可能看到网页来审查。即使代码仓库私有，站点也可能公开。只上传明确允许公开的 HTML、样式、脚本与图片。不要把仓库根目录、安装脚本、环境变量文件、Token 或日志整包发布。
- 查看 **Settings → Actions → General**，确认组织允许此仓库运行所需的 [**GitHub Actions**](https://docs.github.com/en/actions)。已有环境保护规则时，检查 **Settings → Environments → github-pages** 是否允许发布分支。遇到限制先找维护者核实，保留审批和分支保护。

### 2.2、<span id="select-source">设置发布来源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 打开仓库上方的 **Settings**。窗口较窄时先展开顶部更多菜单。
- 在左侧 **Code, planning, and automation** 分组点 **Pages**。
- 在 **Build and deployment** 下找到 **Source**，选择 **GitHub Actions**。刷新后确认仍显示该选项。
- 看到模板推荐可以直接离开。已有工作流时无需点击 **Configure** 新建模板，也无需选择 `gh-pages` 分支。若仍显示分支和目录选择器，回到 **Source** 核对选项。

### 2.3、<span id="first-run">第一次主动发布</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 从仓库顶部进入 **Actions**。在左侧找到官网工作流，列表标题来自 YAML 第一行的 `name`，可能与文件名不同。
- 点击 **Run workflow**，在 **Branch** 选择发布分支。本文示例选择 `main`，再点弹层内的 **Run workflow**。
- 打开新记录，先看构建或上传步骤，再看部署步骤。若环境要求审批，等待有权限的人确认。两步都成功后，按[网站验收](#verify)打开页面。
- 以后将更改推送或合并到 `main` 即可。只保存本机文件、只提交未推送或推到其它分支，都不会触发本文的自动发布。

手动运行要求有仓库写入权限，且默认分支上已有声明 `workflow_dispatch` 的工作流。只有 `push` 触发器时，按工作流指定的条件推送即可，详见[手动运行工作流](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow)。

## 三、<span id="starter">新仓库没有工作流时，先发布一个最小页面</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下示例适合另一个没有站点的新仓库。已有 `官网/` 或发布工作流的项目请保留原文件，避免覆盖真实网站。

### 3.1、<span id="html">准备一个可以直接打开的首页</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 **Code → Add file → Create new file** 输入 `官网/index.html`。在编辑区粘贴下方内容。用 **Commit changes** 提交，受保护分支按仓库规定通过拉取请求合并。也可以在本地创建同名文件，再用平时的方式提交和推送。

```html
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>我的第一个官网</title>
</head>
<body>
  <h1>官网已上线</h1>
  <p>本次验证标记 PAGES-01</p>
</body>
</html>
```

### 3.2、<span id="workflow">在仓库根目录增加工作流</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先按[设置发布来源](#select-source)选择 **GitHub Actions**。再用同一个新建文件入口创建 `.github/workflows/website-pages.yml`。默认分支若叫 `master`，把下面两处 `main` 同时改成 `master`。完整复制代码块内容，保留空格缩进。

```yaml
name: Publish website to GitHub Pages

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions: {}

concurrency:
  group: pages
  cancel-in-progress: false

jobs:
  build:
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-24.04
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Prepare the public homepage
        shell: bash
        run: |
          set -euo pipefail
          test -d 官网
          test ! -L 官网
          test -f 官网/index.html
          test ! -L 官网/index.html
          test -s 官网/index.html
          mkdir "$RUNNER_TEMP/site"
          cp 官网/index.html "$RUNNER_TEMP/site/index.html"
      - uses: actions/upload-pages-artifact@184611a949513b20f61dfa428290541c8711cfdf # v5.0.1
        with:
          path: ${{ runner.temp }}/site

  deploy:
    needs: build
    runs-on: ubuntu-24.04
    permissions:
      pages: write
      id-token: write
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - name: Deploy
        id: deployment
        uses: actions/deploy-pages@368f82528645a54fb793d4d04e342629a3f51346 # v5.0.1
```

把文件合入发布分支后，先到 **Actions** 查看自动触发的记录。已有同一提交在发布时，无需重复点手动运行。

- `build` 只能读取仓库。它在全新目录只放一个非空的 `index.html`，首页缺失或路径是符号链接时停止。真正的多文件网站要把审核过的资源一并放入成品目录，保持相对路径。需要编译的项目先按项目说明构建，再上传其静态输出。
- `deploy` 等上一项成功后取得成品。只有这个任务需要 `pages: write` 和 `id-token: write`。无需粘贴个人令牌，也无需开放仓库内容写权限。参见[自定义发布工作流](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)。
- 工作流把外部步骤固定在具体提交。更新版本时核对官方发布记录和对应完整提交号，分别见 [checkout](https://github.com/actions/checkout/releases/tag/v7.0.1)、[upload-pages-artifact](https://github.com/actions/upload-pages-artifact/releases/tag/v5.0.1) 和 [deploy-pages](https://github.com/actions/deploy-pages/releases/tag/v5.0.1)。

## 四、<span id="branch">只想发布现成静态文件时，也可选择分支模式</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

适合已经把全部公开内容放在独立发布分支根目录或 `docs/` 的仓库。对已有自动部署流程的站点，先核实原发布配置和恢复方法再切换。

- 确认分支已存在，首页位于所选目录的第一层。普通代码仓库优先选择专门的 `docs/`，避免公开整个源码树。
- 打开 **Settings → Pages → Build and deployment → Source**，选择 **Deploy from a branch**。
- 在 **Branch** 中选择实际分支和 `/docs` 或 `/(root)`，点击 **Save**。之后往选定分支推送站点文件，查看部署记录。
- 分支模式的目录选择器只支持根目录或 `/docs`。若想直接从 `官网/` 或更深目录取文件，用[工作流模式](#setup)。官方给出了[两种发布来源的适用条件](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)。

## 五、<span id="verify">确认上线的是本次提交</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 打开 **Actions** 对照分支、提交号和部署任务结果。单看推送成功或上传成功，仍无法确认网页已更新。
- 点击部署任务提供的网址，或到 **Settings → Pages → Visit site** 打开实际站点。普通项目常见网址为 `https://OWNER.github.io/REPO/`。账号或组织主页仓库 `OWNER.github.io` 通常直接使用域名根路径。见[站点类型](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages)。
- 在无痕窗口打开首页，核对标题、样式、脚本和图片。使用最小示例时，应看到 `PAGES-01`。想确认自动更新，可以把它改为 `PAGES-02`，合入发布分支后等待自动部署，无需再改设置。
- 首次刷新可能仍看到旧页面。[官方建站说明](https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site)建议给推送后的变化留出最多约十分钟的生效时间。

## 六、<span id="diagnose">按现象排查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 现象 | 优先检查 |
| --- | --- |
| 看不到 Settings 或 Pages | 确认打开了正确仓库，查看顶部折叠菜单、仓库角色、账号方案及组织策略。 |
| 没有 Run workflow 按钮 | 核对默认分支上的文件、手动触发器及写入权限。先点左侧某个工作流再找按钮。 |
| 已推送却没有新记录 | 检查推送目标仓库与分支、工作流路径、`on.push` 的分支或文件过滤条件、Actions 是否启用。 |
| 部署显示 Skipped | 核对实际分支和上游构建。示例只准许 `main`，手动选择其它分支也会跳过。 |
| 部署等待审批或报 403 | 检查 `github-pages` 环境保护、分支限制、组织策略、发布来源以及部署任务的两项写权限。 |
| 首页 404 | 先用 **Visit site** 排除地址错误，核对上传包顶层有小写 `index.html`。若多包了一层 `site/`，改为直接上传它的内容。见[官方 404 排查](https://docs.github.com/en/pages/getting-started-with-github-pages/troubleshooting-404-errors-for-github-pages-sites)。 |
| 文字可见，样式、脚本或图片 404 | 确认资源确实被上传。项目站点首页用 `./assets/app.css` 可保留仓库前缀，`/assets/app.css` 会指向域名根目录。构建工具的公开基路径也要匹配实际站点地址。 |
| 新版页面有问题 | 在发布分支通过正常审核还原引入问题的提交，再让工作流重新部署。若文件含凭据，立即撤销并轮换凭据，再按仓库安全流程处理历史和已公开产物。 |

[返回设置步骤](#select-source) · [核对上线结果](#verify) · [GitHub Pages 官方手册](https://docs.github.com/en/pages)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
