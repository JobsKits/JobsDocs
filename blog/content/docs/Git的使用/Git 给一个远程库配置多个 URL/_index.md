---
title: "Git 给一个远程库配置多个 URL"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 370
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、先判断三个仓库是否应该保持一致 - 二、给 origin 追加两个地址 - 2.1、先看本地已有配置 - 2.2、用多条 URL 同时推送 - 2.3、固定读取地址，单独列出推送目标 - 三、确认推送范围与结果 - 四、调整主库、移除地址和排查分叉 - 4.1、从哪里读取，怎样换顺序 - 4.2、只移除一"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、先判断三个仓库是否应该保持一致](#jobs-toc-heading-2)
- [二、给 origin 追加两个地址](#jobs-toc-heading-3)
  - [2.1、先看本地已有配置](#inspect-origin)
  - [2.2、用多条 URL 同时推送](#multiple-urls)
  - [2.3、固定读取地址，单独列出推送目标](#push-urls)
- [三、确认推送范围与结果](#jobs-toc-heading-7)
- [四、调整主库、移除地址和排查分叉](#jobs-toc-heading-8)
  - [4.1、从哪里读取，怎样换顺序](#jobs-toc-heading-9)
  - [4.2、只移除一个副本](#jobs-toc-heading-10)
  - [4.3、两边有独立提交，为什么换顺序仍会失败](#jobs-toc-heading-11)
- [五、原始资料与命令参考](#jobs-toc-heading-12)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：78（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 想让同一分支同时发布到三个地址，可以给 `origin` 配置多个推送地址。执行 `git fetch origin` 时，Git 仍只从第一个普通地址取回数据。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、先判断三个仓库是否应该保持一致 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

原文的场景是把同一份代码同时托管到 [**GitHub**](https://github.com) 和开源中国的 Git@OSC（现为 [**Gitee**](https://gitee.com/)）。`origin` 只是本地为远程仓库起的名字。一个名字可以对应多个地址，也可以为不同仓库分别起名。

| 需求 | 配置方式 | 日常操作 |
| --- | --- | --- |
| 从 A 取回，向 A、B、C 发布同一分支 | 在 `origin` 下配置三个 `url`，不另设 `pushurl` | `git fetch origin` 读 A，`git push origin main` 推向三处 |
| 保持 A 为读取地址，单独管理同一项目的发布地址 | 保留一个 `url`，逐个列出所有 `pushurl` | 推送只使用显式列出的目标。A 也要接收更新时，把 A 一并列入 |
| 各仓库允许独立提交，或需要分别查看分支进度 | 分别命名为 `origin`、`origin2` 等 | 按名字分别抓取、比较和推送 |

**先核实仓库归属、访问权限和可见性。** 给私有项目加上公开地址后，一次推送就可能把该分支可达的提交历史一并公开。使用同一远程名的三个地址应指向同一项目的受控副本。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、给 origin 追加两个地址 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### 2.1、<span id="inspect-origin">先看本地已有配置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在项目目录里执行以下命令。`git remote -v` 会按“远程名、地址、用途”列出结果。若还没有 `origin`，直接看下一节的新建方式。

```shell
git remote -v
git branch --show-current
```

已有 `origin` 时，再检查实际读取地址、全部推送地址和配置来源。第一条命令显示默认读取的地址，第二条列出全部推送目标。最后一条命令没有输出通常表示未单独设置 `pushurl`。

```shell
git remote get-url origin
git remote get-url --push --all origin
git config --show-origin --get-all remote.origin.url
git config --show-origin --get-all remote.origin.pushurl
```

### 2.2、<span id="multiple-urls">用多条 URL 同时推送</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下文的三个示例地址要换成自己的仓库地址。两种配置方式任选一种。本节假设没有显式的 `pushurl`。

```shell
primary='https://a.example.com/team/demo.git'
second='https://b.example.com/team/demo.git'
third='https://c.example.com/team/demo.git'
```

第一次建立远程关联时，用 `git remote add <名称> <地址>`。若克隆时已经创建了指向主库的 `origin`，跳过这一步。

```shell
git remote add origin "$primary"
```

每执行一次 `set-url --add` 就追加一个地址。已存在的地址不要重复添加。

```shell
git remote set-url --add origin "$second"
git remote set-url --add origin "$third"
git remote -v
```

预期看到一条抓取记录和三条推送记录。

```text
origin  https://a.example.com/team/demo.git (fetch)
origin  https://a.example.com/team/demo.git (push)
origin  https://b.example.com/team/demo.git (push)
origin  https://c.example.com/team/demo.git (push)
```

![左侧是同一 origin 下的三条 url，右侧是 git remote -v 输出的一条 fetch 和三条 push](./assets/01-远程地址与配置对照.jpg)

图中左侧的 `fetch = +refs/heads/*:refs/remotes/origin/*` 描述远端分支到本地远程跟踪分支的映射。右侧标为 `(fetch)` 的地址由第一条 `url` 决定。图中即使把 `fetch` 这一行挪到三条 `url` 之后，读取地址也不会变。

### 2.3、<span id="push-urls">固定读取地址，单独列出推送目标</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果从只有一条 `url` 的 `origin` 开始，也可以用下面的配置。沿用上节的三个变量，先把主库列入推送目标，再加另外两个副本。

```shell
git remote set-url --add --push origin "$primary"
git remote set-url --add --push origin "$second"
git remote set-url --add --push origin "$third"
git remote get-url --push --all origin
```

**一旦配置了 `pushurl`，Git 就只向这份列表推送。** 如果只写了 B 和 C，下一次推送会跳过 A。详见 [git-push 的远程地址规则](https://git-scm.com/docs/git-push#_remotes)。

## <span id="jobs-toc-heading-7" data-jobs-toc="v2">三、确认推送范围与结果 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

下例以本地已有的 `main` 为例。先预演，逐项看清输出中的目标地址和分支。预演会连接目标仓库，不会写入远程引用，也无法保证正式推送一定通过服务端检查。

```shell
git push --dry-run origin main
```

确认这些仓库都应收到这条分支及其历史后，再执行正式推送。

```shell
git push origin main
```

原文用的 `git push origin master` 适用于本地分支叫 `master` 的情况。单独运行 `git push` 时，目标和分支还受上游关系、`branch.<name>.pushRemote`、`remote.pushDefault`、`remote.<name>.push` 和 `push.default` 等设置影响，不能直接当作前一条命令的简写。

要确认三处都已更新，逐个查询 `refs/heads/main`，再与本地分支的提交 ID 比对。仅看 `origin/main` 无法证明全部副本都已同步。

```shell
git rev-parse refs/heads/main
git ls-remote "$primary" refs/heads/main
git ls-remote "$second" refs/heads/main
git ls-remote "$third" refs/heads/main
```

若某处没有输出，先检查命令是否报错、该分支是否存在以及当前账号是否有权查看。**多地址推送没有跨仓库回滚保证**，某处拒绝更新时，之前已成功的目标可能已经前进。

## <span id="jobs-toc-heading-8" data-jobs-toc="v2">四、调整主库、移除地址和排查分叉 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">4.1、从哪里读取，怎样换顺序 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`git pull origin main` 先从 `origin` 的第一条普通 `url` 抓取 `main`，再按拉取策略整合到当前分支。省略远程名和分支时要看当前分支的上游配置。多个地址不会让一次拉取自动合并三份历史，也不提供抓取失败后的自动切换。

普通工作树的本仓配置通常在隐藏的 `.git/config`。可用原文中的 `git config -e`，或用 `git config --local --edit` 明确编辑本仓配置。采用[多条 URL 的写法](#multiple-urls)时，相关片段如下。

```ini
[remote "origin"]
    url = https://a.example.com/team/demo.git
    fetch = +refs/heads/*:refs/remotes/origin/*
    url = https://b.example.com/team/demo.git
    url = https://c.example.com/team/demo.git
```

当三条地址都来自这个配置段时，把 B 的整行 `url` 移到 A 之前即可改从 B 读取。也可以直接编辑该段增减地址。保留原有的分支映射和其他设置，保存后重新执行 `git remote -v`。如果采用[单列推送目标的写法](#push-urls)，只需用 `git remote set-url origin "$second"` 替换唯一的读取地址，显式推送列表保持不变。

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">4.2、只移除一个副本 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

先在[第 2.1 节的输出](#inspect-origin)里确认键名、配置来源与原始值。下面两条命令分别适用于两种写法，**仅执行对应的一条**。它们会移除本仓该键下所有与 C 完全相同的值。

```shell
# 第 2.2 节，移除一条普通地址
git config --local --fixed-value --unset-all remote.origin.url "$third"

# 第 2.3 节，移除一条显式推送地址
git config --local --fixed-value --unset-all remote.origin.pushurl "$third"
```

保留至少一个有效的普通地址。删除最后一条显式 `pushurl` 后，推送会重新使用普通 `url` 列表。再次用 `git remote get-url --push --all origin` 核对，尤其要留意以前配置过的地址。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">4.3、两边有独立提交，为什么换顺序仍会失败 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

原文评论里有读者遇到两个仓库内容不同，拉取一边后，向另一边推送仍被拒绝的情况。改变地址顺序只能选定读取来源。要知道哪边多出了哪些提交，给 B 单独取名，保留两套远程跟踪分支。

```shell
git remote add origin2 "$second"
git fetch origin
git fetch origin2
git log --left-right --oneline origin/main...origin2/main
```

这里假设 `origin` 从 A 读取、`origin2` 尚未创建，并且两边都有 `main`。输出中 `<` 表示仅 A 有的提交，`>` 表示仅 B 有的提交。确认历史差异并按项目规则整合后，再向目标仓库推送。不要用强推掩盖分叉。

若决定长期分开管理，先从 `origin` 的发布列表移除 B，再分别使用 `git push origin main` 和 `git push origin2 main`。这也方便处理两边不同的权限、审核与发布节奏。

## <span id="jobs-toc-heading-12" data-jobs-toc="v2">五、原始资料与命令参考 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 南宫木java 在 [**CSDN**](https://blog.csdn.net/u012022003/article/details/53734730) 发布的《git 给远程库添加多个 url 地址》，发布时间为 2016 年 12 月 19 日。文中另署 [shede333 的开源中国主页](https://my.oschina.net/shede333) 和 [新浪博客](https://blog.sina.com.cn/u/1509658847)。
- 截图中的历史地址依次为 [swioslibary](https://git.oschina.net/shede333/swioslibary.git)、[swscrollbar](https://git.oschina.net/shede333/swscrollbar.git)、[CoreAnimationTestSW](https://github.com/shede333/CoreAnimationTestSW.git)。三者的仓库名各不相同，仅供核对旧图，不能据此认定它们是同一项目的副本。
- 原文延伸阅读包括 [将项目同时托管到 GitHub 和 Git@OSC](https://my.oschina.net/GIIoOS/blog/404555) 和 [IDEA/Git 设置多个 push 远程仓库](https://my.oschina.net/fdblog/blog/221196)。历史站点可能已迁移。
- 官方手册收录了 [远程地址的增删与查询](https://git-scm.com/docs/git-remote)、[推送目标与分支选择](https://git-scm.com/docs/git-push)、[拉取与整合](https://git-scm.com/docs/git-pull) 和 [配置项的取值与精确匹配](https://git-scm.com/docs/git-config)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
