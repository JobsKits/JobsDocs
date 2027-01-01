---
title: "【WindowsOS】交易所演练.ps1"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 30
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、先检查电脑，再运行演示 - 1.1、找到正确的文件夹 - 1.2、检查能否读写练习数据 - 1.3、看三种演示和自测 - 二、中心化交易所练习，挂单、部分成交和撤单 - 2.1、让卖家先开价 - 2.2、让买家只买 2 个 - 2.3、撤销剩余部分，检查两边的账 - 三、去中心化交易所练习，报价和兑换 -"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、先检查电脑，再运行演示](#win-start)
  - [1.1、找到正确的文件夹](#win-prepare)
  - [1.2、检查能否读写练习数据](#win-check)
  - [1.3、看三种演示和自测](#win-demo)
- [二、中心化交易所练习，挂单、部分成交和撤单](#win-cex)
  - [2.1、让卖家先开价](#win-sell)
  - [2.2、让买家只买 2 个](#win-fill)
  - [2.3、撤销剩余部分，检查两边的账](#win-audit)
- [三、去中心化交易所练习，报价和兑换](#win-dex)
  - [3.1、先看储备和报价](#win-quote)
  - [3.2、主动试一次失败](#win-reject)
  - [3.3、降低最低要求，成功后用原编号重试](#win-swap)
- [四、保存进度与排查问题](#win-trouble)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：83（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在自己的电脑上体验订单簿撮合和资金池兑换。想先看一遍成交与撤单，完整解压后双击[启动器](../../../jobs-html/docs/区块链交易所/官网/index.html#downloads)，读完提示后只按回车。

`DEMO` 和 `POINT` 全是练习数字。脚本不联网、不安装软件，不连接交易平台、银行、钱包、区块链或 JobsIM。请勿输入证件、真实账户、密钥或助记词。[上级教程](../)解释两种模式、经营前提及 JobsIM 第三期选型。

## 一、<span id="win-start">先检查电脑，再运行演示</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 1.1、<span id="win-prepare">找到正确的文件夹</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 先将整个压缩包解压到自己有写入权限的本地目录。打开 `【WindowsOS】交易所演练.ps1` 文件夹，应能同时看到 `README.md`、`【WindowsOS】交易所演练.cmd` 和[同名脚本](../../../jobs-html/docs/区块链交易所/官网/index.html#downloads)。`.cmd` 负责启动，`.ps1` 负责检查环境和运行实验。两个文件要放在一起，保留原名。
- 需要 [**Windows PowerShell 5.1**](https://learn.microsoft.com/powershell/scripting/windows-powershell/overview) 和可用的 [**Python**](https://www.python.org) 3.9 或更高版本，后者须包含 [**sqlite3**](https://docs.python.org/3/library/sqlite3.html)。无需单独安装数据库服务或第三方包。还没有解释器时，请从[官方 Windows 下载页](https://www.python.org/downloads/windows/)选择仍受支持且兼容本机的稳定版，按安装说明完成后重新打开终端。
- **本页所有命令都从这个子文件夹运行**。在文件资源管理器上方的地址栏键入 `powershell`，按回车。确认看到以 `PS` 开头的终端提示符。若用的是外层教程，先回到外层目录，按那篇的路径设置操作。

### 1.2、<span id="win-check">检查能否读写练习数据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在同一个窗口按顺序复制代码块。`$Lab` 记住启动器路径，`&` 表示运行它。`--batch` 放在第一个参数位置，表示你已查看用途，直接执行这次命令。关闭窗口后，再次练习时需重新给 `$Lab` 赋值。

```powershell
$Lab = '.\【WindowsOS】交易所演练.cmd'
Test-Path -LiteralPath $Lab -PathType Leaf
& $Lab --batch check
$LASTEXITCODE
```

应依次看到 `True`、解释器和 [**SQLite**](https://sqlite.org/) 的版本、内存数据库读写正常、退出码 `0`。若看到 `False`，请核对所在目录和解压内容。脚本检测到缺少依赖时会退出，先按[故障处理](#win-trouble)检查。

### 1.3、<span id="win-demo">看三种演示和自测</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```powershell
& $Lab --batch demo
& $Lab --batch dex-demo
& $Lab --batch deposit-demo
& $Lab --batch test
```

| 命令 | 你应看到的结果 |
| --- | --- |
| `demo` | 卖家挂出 3 个，买家只买 2 个。卖家收 200 个 `POINT`，撤单后余下的 1 个 `DEMO` 解冻 |
| `dex-demo` | 用 10 个 `DEMO` 试换 `POINT`。要求至少收到 988 个时拒绝，最低要求改为 980 个后收到 987 个 |
| `deposit-demo` | 演示区块 A 被 B 替换后重新计算确认进度，达到示例设定的 3 次确认后记账。重复投递不再加钱，`alice` 从 5 个变成 7 个 `DEMO`。这里的 3 次只用于教学 |
| `test` | 检查订单顺序、冻结、撤单、余额不够、重复请求、充值重组和兑换保护等情况。失败先查对应日志 |

这些命令使用内存，结束后不保留交易进度。要一步步操作并在下次继续，按下面的章节建库。一般交互可按 `Ctrl+C` 中止，想查看所有可用命令可执行 `& $Lab --help`。

## 二、<span id="win-cex">中心化交易所练习，挂单、部分成交和撤单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="win-sell">让卖家先开价</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先执行[环境检查](#win-check)中的路径设置。`$Lesson` 保存本轮练习名，请用没用过的名称。再次执行 `init` 会保留旧账。想接着上次练习，就使用上次的名称。

```powershell
$Lesson = 'class1'
& $Lab --batch --lab $Lesson init
& $Lab --batch --lab $Lesson balances
& $Lab --batch --lab $Lesson place alice sell 100 3 sell-1
& $Lab --batch --lab $Lesson book
& $Lab --batch --lab $Lesson balances
```

- 新账本里，`alice` 有 5 个 `DEMO`，`bob` 有 1,000 个 `POINT`。`place` 后依次填用户、买卖方向、限价、数量、订单号。只用 `alice` 和 `bob`，`sell` 表示卖，`buy` 表示买。
- 卖家每个最低要 100，挂出 3 个。`book` 显示未成交的订单，`balances` 显示卖家还有 2 个可用、3 个冻结。冻结的 3 个还归卖家，但不能再卖一次。

### 2.2、<span id="win-fill">让买家只买 2 个</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```powershell
& $Lab --batch --lab $Lesson place bob buy 105 2 buy-1
& $Lab --batch --lab $Lesson trades
& $Lab --batch --lab $Lesson balances
& $Lab --batch --lab $Lesson book
```

买家愿意每个最多付 105，先冻结 `105 × 2 = 210` 个 `POINT`。按先到的卖单单价 100 成交，卖家收到 200，买家取回差价 10。买家现在有 2 个 `DEMO` 和 800 个 `POINT`。卖家还有 1 个 `DEMO` 挂着。实验不收平台手续费。

买方优先找低价卖单，卖方优先找高价买单。同价按先后顺序。若一笔新订单会导致自己和自己成交，脚本会撤销这次请求产生的变动。

### 2.3、<span id="win-audit">撤销剩余部分，检查两边的账</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```powershell
& $Lab --batch --lab $Lesson cancel alice sell-1
& $Lab --batch --lab $Lesson book
& $Lab --batch --lab $Lesson balances
& $Lab --batch --lab $Lesson ledger
& $Lab --batch --lab $Lesson audit
& $Lab --batch --lab $Lesson events 0
& $Lab --batch --lab $Lesson events 3
```

- `cancel` 只撤掉没成交的 1 个。订单簿清空，双方冻结归零，卖家有 3 个 `DEMO` 和 200 个 `POINT`。已经成交的 2 个仍归买家。
- `ledger` 逐笔列出资金从哪来到哪去。`.hold` 表示冻结。`audit` 从订单和成交推算余额，再核对流水、冻结和事件。新练习应显示两笔订单、一笔成交，两人合计 5 个 `DEMO`、1,000 个 `POINT`。逐笔用途和先后顺序仍要结合原始流水查看。
- `events 0` 从头查看订单事件。两次受理、一次成交、一次撤单共四行 JSON。`events 3` 只读编号大于 3 的事件，此时只剩撤单。记住最后处理完的编号，就能模拟断线后续读。

## 三、<span id="win-dex">去中心化交易所练习，报价和兑换</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="win-quote">先看储备和报价</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

资金池和订单簿使用各自的文件，可沿用同一练习名。下面从未兑换过的池子开始，只模拟 `DEMO` 换 `POINT`。

```powershell
$Lesson = 'class1'
& $Lab --batch --lab $Lesson dex-init
& $Lab --batch --lab $Lesson pool
& $Lab --batch --lab $Lesson quote 2
& $Lab --batch --lab $Lesson quote 10
```

池中有 1,000 个 `DEMO` 和 100,000 个 `POINT`，个人有 100 个 `DEMO`。按本例 0.3% 费率和整数取整规则，输入 2 个预估得到 199 个 `POINT`，输入 10 个预估得到 987 个。`quote` 仅试算，不扣款也不锁价。

### 3.2、<span id="win-reject">主动试一次失败</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`swap` 后依次写输入量、最低到手量和兑换编号。请单独运行下面两行。因为 987 低于要求的 988，应显示拒绝提示，退出码为 `1`。这是本次练习的预期结果。

```powershell
& $Lab --batch --lab $Lesson swap 10 988 too-high
$LASTEXITCODE
```

### 3.3、<span id="win-swap">降低最低要求，成功后用原编号重试</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```powershell
& $Lab --batch --lab $Lesson pool
& $Lab --batch --lab $Lesson swap 10 980 swap-1
& $Lab --batch --lab $Lesson receipts
& $Lab --batch --lab $Lesson pool
& $Lab --batch --lab $Lesson quote 10
& $Lab --batch --lab $Lesson swap 10 980 swap-1
& $Lab --batch --lab $Lesson receipts
```

- 第一次查池子应与期初相同。把最低要求改为 980 后，实际到手 987。个人剩 90 个 `DEMO`，池中有 1,010 个 `DEMO` 和 99,013 个 `POINT`。
- 再询价时，同样 10 个只能换到 967 个。再次发送相同的 `swap-1` 和原参数时，脚本只返回原回执，`receipts` 应仍只有一笔成功记录。
- 此处验证的是本机算术和状态变化。真实交易涉及钱包授权、签名、网络费和链上确认，本练习未连接上述服务。

## 四、<span id="win-trouble">保存进度与排查问题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 项目 | 规则和处理方法 |
| --- | --- |
| 文件和权限 | 练习数据位于脚本同目录下，`.lab\class1.sqlite3` 存订单簿，`.lab\class1.dex.sqlite3` 存资金池。只在 `init` 或 `dex-init` 建立。使用本机个人可写目录，避开压缩包、网络盘、目录联接、符号链接及带多个硬链接的文件 |
| 换一轮练习 | 用 `$Lesson = 'class2'` 选新名称，再执行对应的 `init` 或 `dex-init`。已使用的名称会接续旧进度。未传 `--lab` 时默认名为 `default` |
| 参数 | `--batch` 在首位，`--lab` 和练习名放在子命令前。检查、演示与自测不带 `--lab`。单价、数量、最低到手量是 `1` 到 `1000000` 的十进制正整数，不加正负号、小数点或前导零 |
| 编号 | 练习名、订单号和兑换编号长度为 1 至 32，首位是英文字母或数字，之后可含 `-`、`_`。练习名只能用小写字母、数字和上述符号，避开 `con`、`nul`、`com1` 等设备名。`events` 后的编号从 `0` 到 `9223372036854775807` |
| 启动器找不到 | 先运行 `Get-Location` 核对当前目录。重新打开本页所在的子文件夹并执行路径设置，确认两个同名文件都在 |
| 缺少解释器 | 确认可用的 `py -3`、`python.exe` 或 `python3.exe` 指向已安装且包含 `sqlite3` 的解释器。安装后新开终端并再跑 `check` |
| 执行受阻 | 启动器仅在运行同名脚本的新进程指定 `RemoteSigned`，不改用户或系统配置。下载文件可能需要受信任签名。用 `Get-ExecutionPolicy -List` 查看各层策略，若受组织限制，请联系管理员采用获准的分发方式。参阅[执行策略与优先级](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1) |
| 日志和退出码 | 终端会提示本轮 UTF-8 日志在系统临时目录中的具体位置，文件名以 `交易所演练.log.` 开头。命令后立即查看 `$LASTEXITCODE`，`0` 表示成功。非零时先读提示并核对参数、余额、最低到手量和目录写入权限 |
| 突然中断 | 先查 `trades`、`ledger` 或 `receipts`。用原编号和原参数重试已成功的下单或兑换，不会重复成交。仅在明确发起另一笔交易时才换新编号 |

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
