---
title: "区块链交易所"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 10
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、从一次成交看懂交易所 - 1.1、先认清谁控制资产 - 1.2、再看谁定价 - 二、准备电脑和练习环境 - 2.1、第一次需要准备什么 - 2.2、先跑不留练习库的演示 - 2.3、给分步实验起个名字 - 三、亲手挂单、成交和撤单 - 3.1、开账，确认谁有什么 - 3.2、卖家挂出 3 个 - 3.3、"
bookCollapseSection: false
---


![项目类型 本机实验](https://img.shields.io/badge/实验-离线模拟-146C5E) ![模式 CEX 与 DEX](https://img.shields.io/badge/模式-CEX%20%2B%20DEX-27549B)

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从一次成交看懂交易所](#start)
  - [1.1、先认清谁控制资产](#models)
  - [1.2、再看谁定价](#pricing)
- [二、准备电脑和练习环境](#prerequisites)
  - [2.1、第一次需要准备什么](#preflight)
  - [2.2、先跑不留练习库的演示](#check)
  - [2.3、给分步实验起个名字](#lab-name)
- [三、亲手挂单、成交和撤单](#walkthrough)
  - [3.1、开账，确认谁有什么](#open-book)
  - [3.2、卖家挂出 3 个](#sell)
  - [3.3、买家只要 2 个，最多每个付 105](#buy)
  - [3.4、只撤掉还没成交的部分](#cancel)
- [四、用资金池模拟兑换](#dex-lab)
  - [4.1、读取资金池，先看报价](#quote)
  - [4.2、故意要求至少收到 988 个](#min-out)
  - [4.3、按 980 的底线兑换，再回查](#swap)
- [五、核对账本与处理失败](#accounting)
  - [5.1、亲手把账算平](#reconcile)
  - [5.2、试一次“按了两遍”](#retry)
- [六、立项前要查清的事](#launch)
  - [6.1、在哪经营，谁能使用](#market)
  - [6.2、需要找谁，拿到什么才能继续](#resources)
- [七、搭建交易系统](#architecture)
  - [7.1、订单簿从本机到服务端](#cex-build)
  - [7.2、资金池从本机到测试网络](#dex-build)
- [八、接入区块链充提](#settlement)
  - [8.1、为什么交易出现了，余额还没加](#deposit)
  - [8.2、提币如何避免重复付款](#withdraw)
- [九、JobsIM 接入中心化交易所的方案](#jobsim-cex)
  - [9.1、先划清现有范围](#im-scope)
  - [9.2、适用目标与代价](#cex-thesis)
  - [9.3、第一版只做本人订单通知](#cex-flow)
- [十、JobsIM 接入去中心化交易所的方案](#jobsim-dex)
  - [10.1、适用目标与代价](#dex-thesis)
  - [10.2、从模拟报价过渡到测试钱包](#dex-flow)
- [十一、JobsIM 第三期怎么选](#jobsim)
  - [11.1、让两边都卖出 2 个](#equal-input)
  - [11.2、按同一组问题比较](#selection)
  - [11.3、怎么验证自己的判断](#evidence)
- [十二、从演练走到验收](#acceptance)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：276（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

用两种虚构资产练习交易，再判断 JobsIM 第三期适合接入哪些功能。[打开交互官网](./官网/html-index-html/) · [直接准备环境](#prerequisites) · [看选型结论](#jobsim)

## 一、<span id="start">从一次成交看懂交易所</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设你手上有 2 个 `DEMO`，希望换成 `POINT`。**谁能动用这 2 个？谁给你报价？出错后，凭什么认定交易完成了？**

| 你想做的事 | 从哪里开始 | 能看到什么 |
| --- | --- | --- |
| 看平台怎样替买卖双方成交 | [订单簿实验](#walkthrough) · `demo` | 挂单、冻结、部分成交、退差价、撤单 |
| 看合约怎样用资金池报价 | [资金池实验](#dex-lab) · `dex-demo` | 按储备计算、设最低到手量、拒绝差价过大的兑换 |
| 分清平台余额和链上到账 | [充提演练](#settlement) · `deposit-demo` | 模拟确认与记账，理解为什么不能见到交易就加余额 |
| 检查结果、学习重试 | [账本与回执](#accounting) · `audit`、`events`、`receipts`、`test` | 手工复算、重复请求、事件回看与自测 |
| 评估一家交易所需要什么 | [经营条件](#launch) · [工程搭建顺序](#architecture) | 从运营主体、许可、人员、资金到系统验收 |
| 给 JobsIM 做选择 | [中心化方案](#jobsim-cex) · [去中心化方案](#jobsim-dex) · [对照实验](#jobsim) | 按相同目标、成本、风险和证据决定下一步 |

**这里仅做本机练习。** `DEMO` 和 `POINT` 都是不能充值、兑现或转出的数字。没有接入交易所、节点、银行或 JobsIM，无需提供手机号、证件、钱包地址、助记词或密钥。运营地区尚未选定，真实业务先看[准入条件](#launch)。

### 1.1、<span id="models">先认清谁控制资产</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **中心化交易所（CEX）**。以常见托管型平台为例，用户先把资产交给平台或其托管机构。平台检查余额、接受指令、安排成交，成交后更新内部账户。用户想把资产转到自己的钱包，还要另走提币流程。查成交先看平台成交单和账本。
- **去中心化交易所（DEX）**。以用户自行管理钱包、通过链上合约兑换为例，用户确认交易，合约按规则执行。完成后按网络、交易回执和实际资产变化核对。用户承担保管凭据和审查授权的责任，合约、网页、节点服务也各有风险。

### 1.2、<span id="pricing">再看谁定价</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**订单簿**把买家最高愿付价与卖家最低接受价排成两队。只有双方价格能对上且有足够数量，才有可能全部成交。**自动做市商**（AMM）按资金池里两种资产的数量和公式报价。先提供这两种资产的人称为流动性提供者（LP）。

本教程选了两种常见搭配。订单簿也可用在去中心化网络，例如 [**dYdX 的订单机制**](https://docs.dydx.xyz/concepts/trading/orders)。集中运营的服务也能直接向用户报价。判断一个产品时，托管权、定价机制、交易执行与最终结算要分别核对。更多例子见[交易平台类型](../defi-与交易平台/)。

## 二、<span id="prerequisites">准备电脑和练习环境</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="preflight">第一次需要准备什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

两种系统任选其一。只看官网时用浏览器打开 `官网/index.html`。想运行脚本，先将整个演练包解压到个人可写的本地目录。双击入口会演示一次订单簿撮合，想自己挂单或体验资金池，请继续看第 2.2 节。

| 系统 | 运行环境 | 双击这个文件 | 分平台操作说明 |
| --- | --- | --- | --- |
| [**MacOS**](https://www.apple.com/macos/) | 终端和 `/bin/zsh` | [交易所演练.command](../../jobs-html/docs/区块链交易所/官网/index.html#downloads) | [MacOS 手册](./macos交易所演练.command/) |
| [**WindowsOS**](https://www.microsoft.com/windows) | [**Windows PowerShell 5.1**](https://learn.microsoft.com/powershell/scripting/windows-powershell/overview) | [交易所演练.cmd](../../jobs-html/docs/区块链交易所/官网/index.html#downloads)，与同名 `.ps1` 保持在一起 | [WindowsOS 手册](./windowsos交易所演练.ps1/) |

- 两端都需要 [**Python**](https://www.python.org) 3.9 或更高版本，需能导入 [**sqlite3**](https://docs.python.org/3/library/sqlite3.html)。建议选仍受维护且支持本机系统的版本。缺失时从官方的 [MacOS 安装页](https://www.python.org/downloads/macos/)或 [WindowsOS 安装页](https://www.python.org/downloads/windows/)选择适配的稳定版，安装后重新打开终端。无需配置独立数据库服务。
- 双击前请核验来源。阅读自述后，只按回车继续，`Ctrl + C` 可中止。脚本只写本机练习数据和系统临时日志，不自动安装软件。已经准备好解释器后可以断网操作。

### 2.2、<span id="check">先跑不留练习库的演示</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**本篇命令从外层 `区块链交易所` 文件夹运行**，在这里能同时看见两个平台的子文件夹。选择自己的平台，先执行 `check`。检查通过后再运行演示与自测。`--batch` 表示直接执行，不等待回车。若某一步报错，先看终端提示及本轮日志，处理完再继续。

**WindowsOS**　用文件资源管理器打开外层文件夹，在地址栏输入 `powershell` 后按回车。在刚打开的窗口里执行下面两行，确认能看到解释器与数据库版本。

```powershell
$LAB = '.\【WindowsOS】交易所演练.ps1\【WindowsOS】交易所演练.cmd'
& $LAB --batch check
```

```powershell
& $LAB --batch demo
& $LAB --batch dex-demo
& $LAB --batch test
```

**MacOS**　在访达中找到外层文件夹。在终端输入 `cd` 和一个空格，把该文件夹拖入终端，按回车。先复制这一段。

```shell
LAB="./【MacOS】交易所演练.command/【MacOS】交易所演练.command"
/bin/zsh "$LAB" \
  --batch check
```

检查通过后，依次看两种演示，再运行自动测试。

```shell
/bin/zsh "$LAB" \
  --batch demo
/bin/zsh "$LAB" \
  --batch dex-demo
/bin/zsh "$LAB" \
  --batch test
```

`demo` 的结果中，买家得 2 个 `DEMO`，卖家得 200 个 `POINT`。`dex-demo` 中，10 个 `DEMO` 换出 987 个 `POINT`。两次输入量、机制和费用都不同，先不要据此比较优劣。[同额对照](#jobsim)会说明怎样比。

### 2.3、<span id="lab-name">给分步实验起个名字</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下文用 `lesson1` 保存进度。**只复制本机对应的函数**，随后两端都可以直接执行第三至五章以 `jobs_exchange_lesson` 开头的命令。这个临时函数替你补齐脚本位置和练习名。关闭终端后函数消失，练习数据保留。重新进入时再执行上面的脚本路径设置和下面的函数定义。

**WindowsOS**

```powershell
$EXCHANGE_LESSON = 'lesson1'
function jobs_exchange_lesson {
    & $LAB --batch --lab $EXCHANGE_LESSON @args
}
```

**MacOS**

```shell
EXCHANGE_LESSON="lesson1"
jobs_exchange_lesson() {
  /bin/zsh "$LAB" \
    --batch \
    --lab "$EXCHANGE_LESSON" \
    "$@"
}
```

- 想继续上次练习，保持同一个名称。两种实验的练习库各自独立，同一名称下可以分别初始化。
- 想从头练，WindowsOS 执行 `$EXCHANGE_LESSON = 'lesson2'`，MacOS 执行 `EXCHANGE_LESSON="lesson2"`，再运行对应的初始化命令。每次换一个没用过的名称，保留之前的结果。
- 文件保存在各自脚本旁的 `.lab/`，两个平台不自动同步进度。临时日志位置由终端显示。请勿把练习库当作正式财务凭证。完整命令和参数限制见 [MacOS 手册](./macos交易所演练.command/)与 [WindowsOS 手册](./windowsos交易所演练.ps1/)。

## 三、<span id="walkthrough">亲手挂单、成交和撤单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="open-book">开账，确认谁有什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson init
jobs_exchange_lesson balances
jobs_exchange_lesson book
```

新练习中，`alice` 有 5 个 `DEMO`，`bob` 有 1,000 个 `POINT`，还没有挂单。交易对写作 `DEMO/POINT`，左边是买卖的东西，右边是计价单位。单价 100 表示 1 个 `DEMO` 值 100 个 `POINT`。

### 3.2、<span id="sell">卖家挂出 3 个</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson place alice sell 100 3 sell-1
jobs_exchange_lesson book
jobs_exchange_lesson balances
```

`place` 后面依次是用户、买卖方向、限价、数量、订单号。`alice` 希望每个至少卖 100。平台先为她留出 3 个，防止同一份资产被重复卖出。这叫**冻结**。她还有 2 个可用，此时没有收到任何货款。

### 3.3、<span id="buy">买家只要 2 个，最多每个付 105</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson place bob buy 105 2 buy-1
jobs_exchange_lesson trades
jobs_exchange_lesson balances
jobs_exchange_lesson book
```

- 先冻结买方最高可能付出的 `105 × 2 = 210` 个 `POINT`。
- 卖方要价 100，买方最高出价 105，两边可以成交。实验按先挂出的价格 100 成交。卖方收到 `100 × 2 = 200` 个 `POINT`，买方拿到 2 个 `DEMO`，余下 10 个 `POINT` 退回买方可用余额。
- 卖单还剩 `3 − 2 = 1` 个，仍在订单簿上。这叫**部分成交**。本例不收平台手续费。

多笔订单同时等待时，买家先匹配更低的卖价，卖家先匹配更高的买价。同价按受理顺序。可对照[订单簿的价格与时间优先规则](https://docs.cdp.coinbase.com/exchange/concepts/matching-engine)，具体平台的手续费、自成交防护和订单类型可能不同。

### 3.4、<span id="cancel">只撤掉还没成交的部分</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson cancel alice sell-1
jobs_exchange_lesson book
jobs_exchange_lesson balances
jobs_exchange_lesson trades
```

订单簿现在应为空。已经成交的 2 个仍归买家，只有剩下的 1 个解冻。以下每格按「可用 / 冻结」列数。

| 时点 | alice 的 DEMO | alice 的 POINT | bob 的 DEMO | bob 的 POINT |
| --- | --- | --- | --- | --- |
| 初始化 | 5 / 0 | 0 / 0 | 0 / 0 | 1,000 / 0 |
| 卖单挂出 | 2 / 3 | 0 / 0 | 0 / 0 | 1,000 / 0 |
| 成交 2 个 | 2 / 1 | 200 / 0 | 2 / 0 | 800 / 0 |
| 撤去余单 | 3 / 0 | 200 / 0 | 2 / 0 | 800 / 0 |

## 四、<span id="dex-lab">用资金池模拟兑换</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<span id="quote">读取资金池，先看报价</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson dex-init
jobs_exchange_lesson pool
jobs_exchange_lesson quote 10
```

这次你有 100 个 `DEMO`，池中已有 1,000 个 `DEMO` 和 100,000 个 `POINT`。假设你要给池子 10 个 `DEMO`。报价只计算，资产没有移动。这里的程序在本机模拟一种恒定乘积做市规则，没有运行链、智能合约或钱包。

初始池子里两种资产的比例是 1 比 100。若按这个比例直接乘，你会期待换到 1,000 个 `POINT`。不过，兑换会改变池中两种资产的比例，这会影响本次交易的平均价格。**从相同的初始状态出发**，一次换 2 个能拿到 199，平均每个 99.5。一次换 10 个能拿到 987，平均每个 98.7。换得的总量增加了，平均每个换得更少。除了这种**价格影响**，本例的结果还包含 0.3% 的交易费和整数向下取整。

```text
本例计价输入 = 10 × (1 − 0.003) = 9.97 DEMO
预期输出 = 100000 × 9.97 ÷ (1000 + 9.97) ≈ 987.158 POINT
整数计算 = 向下取整(100000 × 10 × 997 ÷ (1000 × 1000 + 10 × 997)) = 987 POINT
```

这里先扣费算报价，整个输入仍留在池内。公式适合本例这类池，其他机制的费率、价格区间和取整规则可能不同。参见 [**Uniswap 的资金池说明**](https://developers.uniswap.org/docs/get-started/concepts/how-uniswap-works)。

### 4.2、<span id="min-out">故意要求至少收到 988 个</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先单独运行这一条，预期会报错。`swap` 后面依次是输入数量、最低可接受的输出数量、请求编号。

```shell
jobs_exchange_lesson swap 10 988 too-high
```

此时程序应报告“低于最低到账量”，退出码为 `1`。再查池子，报价 987 低于底线 988，用户和池子都应保持原值。这个例子故意设置了不可能满足的底线，并没有模拟其他人插队。

```shell
jobs_exchange_lesson pool
```

**滑点**描述报价与实际成交结果之间的变化。例如报价时可得 987，等到执行时池子已变，只能得到 979。如果你要求至少 980，交易应拒绝。这个最低值仅保护到手数量，无法保证初始报价合理，也不能替你限制网络费。参见[报价与最低输出](https://developers.uniswap.org/docs/protocols/v2/concepts/pricing)。

### 4.3、<span id="swap">按 980 的底线兑换，再回查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson swap 10 980 swap-1
jobs_exchange_lesson receipts
jobs_exchange_lesson pool
jobs_exchange_lesson quote 10
```

- 第一次兑换实际得到 987 个。980 是最低要求，成交按当前公式计算。用户剩 90 个 `DEMO`，池里变为 1,010 个 `DEMO` 和 99,013 个 `POINT`。
- 池子两种储备相乘，兑换前是 `100000000`，兑换后是 `100003130`。交易费留在池中，输出又向下取整，本例乘积略有增加。
- 再问一次同样数量的报价，这次只能得到 967 个。用同一编号和相同参数重试成功请求，只返回原回执。不要把自动换编号当作超时恢复策略。

**谁承担资金池的风险？** 提供流动性的人要先拿出两种资产。当两者的相对价格变化时，池中资产组合会跟着改变，退出时可能比单纯持有原资产更不划算。手续费未必补得上。参见[流动性提供者的收益与风险](https://developers.uniswap.org/docs/protocols/v2/concepts/understanding-returns)。本实验省略增减流动性、份额、网络费和真实签名。

## 五、<span id="accounting">核对账本与处理失败</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="reconcile">亲手把账算平</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
jobs_exchange_lesson ledger
jobs_exchange_lesson audit
jobs_exchange_lesson events 0
jobs_exchange_lesson events 3
jobs_exchange_lesson receipts
```

- **订单簿**。逐条看 `ledger` 的转出方和转入方。把冻结也算进去，两人应合计 5 个 `DEMO` 和 1,000 个 `POINT`。冻结和解冻只在本人名下挪动，不能再记成收入或支出。`audit` 按订单和成交反推余额，核对流水和事件。新练习按第三章跑完应有两笔订单、一笔成交。
- **资金池**。`receipts` 回看已成功兑换的记录。按第四章的例子，`1010 + 90 = 1100` 个 `DEMO`，`99013 + 987 = 100000` 个 `POINT`。账户加池子，逐种资产都和期初相同。两套模拟账互相独立，不要加在一起。
- **通知**。`events 0` 从头读取订单事件，屏幕上依次能看到两次受理、一次成交和一次撤单。`events 3` 只读取编号大于 3 的事件，适合练习断线后从上次处理完的位置继续。这里没有向任何人发送消息。

### 5.2、<span id="retry">试一次“按了两遍”</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在前两章的练习完成后，再运行下面的命令。它们使用原编号和原参数。

```shell
jobs_exchange_lesson place bob buy 105 2 buy-1
jobs_exchange_lesson cancel alice sell-1
jobs_exchange_lesson swap 10 980 swap-1
jobs_exchange_lesson audit
jobs_exchange_lesson receipts
```

应仍只有一笔成交、一次撤单、一次兑换。重复收到相同请求只产生一次业务效果，这叫**幂等**。脚本按练习库识别编号，真实系统还要区分机构、用户和操作类型，校验权限与请求内容。

| 看到什么 | 先检查什么 | 怎样继续 |
| --- | --- | --- |
| 找不到脚本或函数 | 是否在教程目录、是否新开了终端 | 重新执行[检查段](#check)和[函数定义](#lab-name) |
| 余额和例子不同 | `EXCHANGE_LESSON` 是否用过，是否选错练习库 | 先查余额、订单和回执。重练换个新名称 |
| 没有成交 | `book` 里有没有愿意按这个价格成交的对手 | 观察挂单，不反复提交新单 |
| 订单号或兑换编号冲突 | 同一编号是否改了价格、数量或最低到手量 | 先查原记录，明确要做新交易才换新号 |
| 突然中断或收到超时 | 已提交的动作可能已经生效 | 按原编号查结果，确认处理状态。真实业务遇到未知结果先暂停重复操作 |

## 六、<span id="launch">立项前要查清的事</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<span id="market">在哪经营，谁能使用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先写一张业务清单，分别列出**运营主体和实际控制人、办公和开发地点、拟服务地区、推广渠道、用户类别、资产及网络、谁托管、谁定价、谁执行、谁收费、谁承担损失**。把 JobsIM 内的行情、外链、推荐、通知、撮合、兑换和收费逐项列出。让对应地区的合规律师评估每项服务是否允许、是否需要许可和应如何限制。地区未确定时，保留本机教学模式。以下两个地区仅用于说明规则如何影响产品，资料核对日期为 2026 年 12 月 28 日，正式立项前须重新确认。

- **中国内地**。银发〔2026〕42 号明确禁止境内开展虚拟货币兑换、相关交易信息中介和定价等业务，并对互联网企业提供经营场所、商业展示、营销、导流等作出规定。对该市场不要开放相应交易或导流入口，境外运营安排也须审查跨境限制。见[八部门通知第一、七、十八项](https://www.csrc.gov.cn/csrc/c100028/c7614318/content.shtml)。
- **中国香港**。在香港经营或积极向香港投资者推广服务的中央虚拟资产交易平台，须按适用制度取得牌照并受监管。申请、获批和获准开展某项具体服务是不同阶段。见[香港证监会的发牌范围与手册](https://www.sfc.hk/TC/Welcome-to-the-Fintech-Contact-Point/Virtual-assets/Virtual-asset-trading-platforms-operators)。这段介绍不能用来推断所有 DEX 前端的法律地位。
- **其他地区和跨境业务**。分别评估实际控制、撮合、代客转移、托管、界面收费与推广。即使采用智能合约，仍需核查实际运营者承担的义务。[**FATF 虚拟资产风险指引**](https://www.fatf-gafi.org/en/publications/Fatfrecommendations/Guidance-rba-virtual-assets-2021.html)可帮助识别服务提供者、反洗钱和转账信息传递要求，具体义务以当地生效法规及主管机构意见为准。

### 6.2、<span id="resources">需要找谁，拿到什么才能继续</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下按拟经营业务列准备项。只使用现有服务时，也要核验合作方承担的职责与自身剩余责任。无法取得所需许可、人员、资金和风险保障时，停止对应业务的上线准备。

| 负责人 | 两条路线都要交付 | 托管型 CEX 另查 | 非托管 DEX 另查 |
| --- | --- | --- | --- |
| 法务、合规、隐私 | 业务准入意见、许可范围、地区和客户限制、数据流向、保存和删除期限、投诉与退出流程 | 经纪、撮合、保管、法币通道是否分别获准 | 前端运营、协议治理、路由选择、推荐与收费如何定性 |
| 合规运营 | 适用的客户身份核验、受益人识别、制裁筛查、交易监测、可疑活动报告、申诉与记录保存 | 充提双方信息传递与高风险资金复核 | 钱包风险与合法访问条件。地址公开也要限制个人资料关联 |
| 财务、审计 | 实缴与持续资本要求、运营预算、税务、账目、损失准备和停业预案 | 客户资产隔离、托管及银行对账、可提现资金缺口、赔付安排 | 谁承担网络费、资金池出资与损失、协议费用归属和财务核对 |
| 银行、支付和托管合作方 | 核验机构主体、授权范围、真实合同、结算周期、暂停条件和联系人 | 涉法币才接合适的银行及持牌渠道。托管人提供独立对账单和异常处理 | 仅钱包兑换也要核实是否存在代收付、代签、跨链托管或隐藏中介 |
| 市场与风险团队 | 资产审查、上架和下架规则、价格参考、流动性压力测试、异常告警 | 做市商合同、盘口深度、自成交与操纵监测、暂停交易及撤单规则 | 池子深度、极端报价、流动性撤出、代币限制、合约变更与交易排序风险 |
| 工程、安全、值班与客服 | 权限分离、独立安全评估、修复复测、备份恢复、告警升级、用户通知和故障值守 | 账户接管、账本差错、提现审核与紧急停提演练 | 钱包兼容、错误签名提示、恶意页面、节点分歧、合约漏洞和授权撤销指引 |

先做预算表。一次性费用列法律评估、系统开发与采购、独立审计和测试。每月费用列人力、服务商、节点、监控、客服、对账和合规。另列受限制资本、流动性占用和应急准备。每项写报价来源、币种、周期和退出成本。**客户资产不能计入可支配运营预算。** 未定地区和业务量前，不设通用牌照费用或最低预算。

## 七、<span id="architecture">搭建交易系统</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<span id="cex-build">订单簿从本机到服务端</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按这个顺序做一套独立测试服务。第一版可以把受理、撮合和记账放在同一个进程里，先证明同一笔交易的数据一致，再决定是否需要拆分。

```mermaid
flowchart TD
    A["订单与请求号"] --> B{"交易检查通过？"}
    B -->|否| C["拒绝并记录原因"]
    B -->|是| D["冻结并撮合"]
    D --> E["登记成交、剩余挂单和资金流水"]
    E --> F{"事务已提交？"}
    F -->|否| G["回滚并查原单"]
    F -->|是| H["更新可查询状态"]
    H --> I["异步发送脱敏通知"]
    I -->|失败| J["只重试通知"]
```

- **确定交易规则**。列出交易对、计价精度、最小数量、价格步长、费率与扣费币种、时间优先级、部分成交和撤单规则。先支持限价单，暂缓杠杆、借贷和衍生品。金额使用最小单位整数或精确小数，统一舍入和溢出检查。
- **建账户、订单和账本**。练习中读 `orders`、`trades`、`ledger`、`events` 四张表。服务端另外区分机构、用户、可用、冻结、费用、外部清算与待核款。每笔变动保留来源、去向、币种、金额和原业务编号。更正时追加对应的抵销记录，保留原始历史。
- **确定写入顺序**。为每个交易对分配稳定顺序。多交易对共享余额时仍须并发保护。下单、冻结、撮合结果、分录和待发送事件一起提交。事务失败整批撤销，超时按原请求查状态。数据库可评估 [**PostgreSQL**](https://www.postgresql.org/) 的[事务机制](https://www.postgresql.org/docs/current/tutorial-transactions.html)。
- **把行情和通知分开**。行情向获准用户提供汇总档位和序列号。断线或缺号时先拉完整快照再续接。私有成交通知只发给有权查看的本人。交易写入与待发通知同一事务保存，提交后再投递，消费者按事件号去重。可参考 [**AWS 事务发件箱模式**](https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html)。
- **做独立对账**。按资产核对订单未成交量与冻结、成交与分录、客户应付余额与托管资产、银行流水及在途款。对不上的项目要能追到责任人和原始单据，隔离有争议的资金并暂停相关出款。单看平台内部总数相等，无法证明外部资产足够。

### 7.2、<span id="dex-build">资金池从本机到测试网络</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先决定接入一个现有协议，还是自行部署合约。前者仍要审查合约、路由与网页授权，后者还要设计和验证池子、增减流动性、费用归属、权限治理与异常停用。单人学习宜先做本机报价与模拟回执。

- **确定范围**。只选一个测试网络、一对无价值测试资产和一个明确版本的协议。记录网络编号、资产合约地址、精度、资金池及路由合约地址、允许调用的方法、升级和暂停权限。测试账户与正式账户完全分开。[**以太坊网络说明**](https://ethereum.org/en/developers/docs/networks/)介绍了不同网络的用途。
- **先验证只读数据**。在同一区块读取储备和费率，用协议提供的报价器计算，并与同规则的本地公式交叉核对。展示报价区块、到手量、最低输出、有效期、网络费和价格影响。过期、深度不足、节点分歧或无法估费时停止确认。
- **再做测试钱包确认**。连接只表明钱包可交互。若需要代币授权，单独展示谁可以花哪种资产、最多多少、如何撤销。兑换时再确认链、接收人、输入、最低输出、合约、费用和截止条件。任一关键字段变化就作废旧确认。详见 [**ERC-20 授权规范**](https://eips.ethereum.org/EIPS/eip-20)与[交易授权原则](https://cheatsheetseries.owasp.org/cheatsheets/Transaction_Authorization_Cheat_Sheet.html)。
- **最后查链**。测试签名和广播后按网络与原交易标识追踪，核对交易结果、接收地址和实际到账量。即使交易执行失败，也可能已消耗网络费。记录区块变化和替换交易，处理[交易排序风险](https://ethereum.org/en/developers/docs/mev/)。
- **若自建协议**。先在隔离开发链部署经审查的测试版本，使用测试资产建立池子。验证首次出资、份额计算、按比例增减、兑换、最小到账保护、费用提取权限及退出。对输入精度边界、异常代币、极端比例和权限变更做独立复核。验证源代码与实际部署的合约一致，再考虑公开测试。现有练习只覆盖兑换计算与回执。

## 八、<span id="settlement">接入区块链充提</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<span id="deposit">为什么交易出现了，余额还没加</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按[第 2.2 节](#check)设置好脚本路径，选择对应系统运行一次独立的模拟充值。即使前面没有建库也能做这个练习。

**WindowsOS**

```powershell
& $LAB --batch deposit-demo
```

**MacOS**

```shell
/bin/zsh "$LAB" \
  --batch deposit-demo
```

`alice` 原有 5 个 `DEMO`，现在模拟收到 2 个。先在区块 A 看到交易，随后网络改认另一条区块历史，原区块 A 被替换。这叫**链重组**。交易又出现在区块 B，确认进度从头计算。演示在 B 达到 3 次确认时加一次余额，重复收到同一事件时仍只有 7 个。**3 次只为演示，不能照搬到真实网络。**

托管型平台需要为每个网络和资产具体制定入账规则。记录网络、资产合约或原生币标识、地址与附加识别码、精度、金额、交易标识、对应输出或事件、区块高度及区块哈希。核实交易成功、资产受支持、地址归属、事件有效和确认条件，再让账本入账一次。

同一交易可以包含多笔转移。只用交易哈希会漏记，重组时直接按新区块再记可能多记。按链定义事件身份，另存所在区块与有效状态，遇到重组重新核对原事件。已入账后发现冲突，暂停相关可提现额度并人工复核，保留更正记录。可查[以太坊节点接口](https://ethereum.org/en/developers/docs/apis/json-rpc/)与[最终性说明](https://ethereum.org/en/developers/docs/consensus-mechanisms/pos/)。

### 8.2、<span id="withdraw">提币如何避免重复付款</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 托管型平台先核对本人权限、网络、资产、收款地址、附加识别码、金额、费用、限额和风险审核。冻结对应金额，给每次申请唯一编号。签名区与普通业务服务隔离，签名权限、备份恢复与紧急停用要经过独立检查。可参考 [**NIST 密钥管理建议**](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final)。
- 分开记录申请、审核、签名、广播、确认、失败和结果未知。广播超时先查原申请、签名服务、交易标识和链上状态。确认没有支付前，不自动解除冻结或另发一笔。对替换交易保留前后关联，按最终结果结算费用并对账。
- 用户直接通过自持钱包在同一网络兑换时，资产通常直接回到指定钱包，无需虚构平台充值和提币步骤。跨链桥、代保管和法币兑换各有额外风险，本教程不纳入实验。具体链上字段见[交易结构](https://ethereum.org/en/developers/docs/transactions/)。

## 九、<span id="jobsim-cex">JobsIM 接入中心化交易所的方案</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 9.1、<span id="im-scope">先划清现有范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

JobsIM 的基础版、标准版、进阶版按顺序继承。现有 `JobsIM@1` 和 `JobsIM@2` 分别对应基础版和标准版。第三期指规划中的进阶版，**交易所属于拟新增的独立专项**。以下接口、页面和验收路径都是建议，当前教程只在本机输出模拟数据。

| 可复查的 JobsIM 资料 | 对接入的影响 |
| --- | --- |
| `JobsIM@2/需求/IM需求明细表.md/IM需求明细表.md` 的 `edition-profiles`、`payments-wallet-scope`、`WEB3-09` | III-05 规划钱包收付款与钱包身份。交易所另做论证和准入评审。基础聊天继续独立工作 |
| `需求/IM后端架构表.md/IM后端架构表.md` 和 `需求/JobsIM数据库设计.md/JobsIM数据库设计.md` | `ledger-service` 规划内部转账及账单，`web3-service` 规划钱包与链上操作。交易所订单、交易账户及资金账应独立管理 |
| `需求/IM功能验收表.md/IM功能验收表.md` 的 `FE-090`、`FE-091`、`FE-093`、`BE-029`、`T-14`、`T-17`、`T-27` | 分别核验账单、钱包授权、链状态、失败恢复和关闭外部服务后的基础能力。还要增加交易所专属验收 |

### 9.2、<span id="cex-thesis">适用目标与代价</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果用户最在意限价挂单、部分成交、主动撤单、可查询历史和找客服核单，具备这些能力的托管型平台值得优先验证。它把撮合和内部结算放在平台内，可以减少逐次钱包签名的操作。代价是用户必须信任平台的保管能力、可用性、账户冻结和提款流程。

对 JobsIM，优先评估**经核验合规的外部平台只读接入**。自建托管、撮合、做市及充提体系意味着长期承担另一整套资金运营责任。若没有可用合作方、用户不愿开户，或业务要求任何人都不能代管其资产，这条路径就不合适。接入外部平台同样要评估本方是否构成推广、转介或其他受规管行为。

### 9.3、<span id="cex-flow">第一版只做本人订单通知</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
sequenceDiagram
    participant X as 模拟交易服务
    participant A as 独立通知适配器
    participant I as JobsIM
    participant U as 本人设备
    X->>A: 已提交的订单状态事件
    A->>A: 校验来源、去重、检查绑定和授权
    A->>I: 本人可见的提醒与不透明引用
    I-->>U: 订单状态有变化
    U->>A: 重新鉴权并请求详情
    A->>X: 按本人权限查询原订单
    X-->>A: 最新成交或撤单结果
    A-->>U: 可见字段及更新时间
```

在分步实验的 `lesson1` 中执行 `jobs_exchange_lesson events 0`，找到第三条事件。它的实际数据结构如下。

```json
{"version":1,"lab":"lesson1","event_id":3,"type":"trade.executed","trade_id":1,"maker_order_id":"sell-1","taker_order_id":"buy-1"}
```

这行是两方参与的内部记录，不能直接放进聊天。下一步可以给测试适配器准备以下合同。

- **绑定与撤销**。用户在独立页面主动授权查询本人订单。服务端保管受限凭据，限定机构、授权范围与有效期。解除绑定、切换账户或撤销权限后，立即失效并清理相关设备缓存。聊天登录凭据不能用来交易。
- **读状态**。建议接口 `GET /v1/me/exchange/orders/{ref}`。服务端按当前用户和授权解析短期引用，只返回本人订单的状态、已成交量、剩余量和更新时间。禁止返回交易对手订单号或凭据。转发、截屏或猜到引用的人不能据此查单。参见 [**OWASP 逐次鉴权建议**](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html)。
- **处理通知**。教学数据以 `lab + event_id` 去重。正式服务增加来源机构、环境和用户隔离，先验来源再查权威状态。记录去重结果和处理位置后恢复消费。乱序时按订单版本核对，缺号时回查。通知失败只补发提醒，绝不再下单。
- **限制入口**。不向群聊或锁屏推送金额，不在聊天中接受“买入”“卖出”指令。若未来评审允许下单，另建交易确认页，重新核验资产、方向、限价、数量及费用。写入权限和提现权限分别审批。

**反例测试**。让 `alice` 把提醒转给 `bob`，后者不能查看她的订单。再把同一事件投递两次，最后先发撤单、后发迟到的成交消息。页面应只展示一次有效提醒，详情保留已成交数量和余单撤销结果。以上测试需要适配器建成后执行。

## 十、<span id="jobsim-dex">JobsIM 接入去中心化交易所的方案</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<span id="dex-thesis">适用目标与代价</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果用户已有自持钱包，希望自己决定每次授权、只偶尔兑换，并能接受链上确认及网络费，优先评估**外部钱包加经审查的现有协议**。资金可以直接结算到钱包，JobsIM 可减少代管资产的职责，用户也能独立核验结果。

代价在于用户必须辨认网络、资产、授权对象与费用。钱包跳转失败、错误授权、网络拥塞、交易排序、合约漏洞和流动性不足都会影响结果。若目标用户没有钱包、要求每次即时撤销、无法承受失败费用，或希望客服找回误转资产，这条路线需要重新评估。

### 10.2、<span id="dex-flow">从模拟报价过渡到测试钱包</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart TD
    A["独立练习页"] --> B["确认网络、报价与最低输出"]
    B --> C{"用户确认且条件仍有效？"}
    C -->|否| D["取消或重新报价"]
    C -->|是| E["测试钱包确认"]
    E -->|拒绝| D
    E -->|已提交| F["关联原请求"]
    F --> G{"链上结果"}
    G -->|未知或重组| H["回查原交易"]
    H --> G
    G -->|失败| I["说明失败与费用"]
    G -->|确认成功| J["显示实收金额"]
```

- **先做只读报价**。建议使用 `GET /v1/demo/quotes` 返回模拟网络、资产标识、精度、输入、预计输出、最低输出、费率和有效期。当前 CLI 只提供数值演示。后续对接真实协议时补齐报价区块、路由地址、接收人、网络费估算、独立价格检查和交易模拟。
- **连接和签名分开**。外部钱包负责签名，JobsIM 不收集私钥和助记词。应用重启、从后台返回、切换钱包或更换网络后重新读账户与链，旧报价失效。对钱包事件可参考 [**EIP-1193**](https://eips.ethereum.org/EIPS/eip-1193)。同意连接钱包、授权某种资产、签署一次兑换分别展示，任何一步都可在提交前拒绝。
- **只保存必要的状态**。按用户、网络、原请求和交易标识核对。`web3.wallet_bindings`、`web3.chain_operations` 是已有设计中可评估的关联点。报价、签名内容和协议版本另行定义，不能直接套用内部转账的到期退款逻辑。钱包地址与 IM 账号默认不公开关联。
- **处理不确定性**。回到应用时如只知道钱包已打开，就显示“等待核对”。已有交易标识时按原交易查询回执，核实执行结果、代币合约、接收地址和实际到手量。用户拒签、授权成功但兑换未提交、执行失败、被替换和重组分别处理。关闭入口不能撤销已经生效的链上授权，应提供核对与撤销授权的指引。

**反例测试**。报价后切换到另一条网络，应要求重新报价。授权已完成但后续兑换被拒绝时，应显示仍存在的授权。广播后断开网络再重启，应回查原交易，不能弹出第二笔付款。当前本机练习可验证最低到账限制和重复请求，钱包与链上行为要另行测试。

## 十一、<span id="jobsim">JobsIM 第三期怎么选</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 11.1、<span id="equal-input">让两边都卖出 2 个</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用未使用过的 `compare1`，分别给订单簿和资金池相同的起始参考价 100。让 `bob` 先挂出愿意每个付 100 的买单，再让 `alice` 卖出 2 个。池子一侧也卖 2 个，最低收 199。请先完成[函数定义](#lab-name)，再按平台选择一行切换练习名。

**WindowsOS**

```powershell
$EXCHANGE_LESSON = 'compare1'
```

**MacOS**

```shell
EXCHANGE_LESSON="compare1"
```

**两端共用**

```shell
jobs_exchange_lesson init
jobs_exchange_lesson place bob buy 100 2 bid-1
jobs_exchange_lesson place alice sell 100 2 ask-1
jobs_exchange_lesson trades
jobs_exchange_lesson audit
jobs_exchange_lesson dex-init
jobs_exchange_lesson quote 2
jobs_exchange_lesson swap 2 199 swap-2
jobs_exchange_lesson receipts
```

实验结果是订单簿到手 200，资金池到手 199。两者相差 `(200 − 199) ÷ 200 = 0.5%`。差异来自本例的零平台费、足量买单、池子规模、0.3% 池费和整数取整。若订单簿没有买家，按 100 挂出的单可能一直等不到成交。若用户最低要求是 200，本例池子也无法满足。

**这组数字只说明机制，不能据此给平台排名。** 真正比较时统一资产、交易方向、数量、参考时刻和起止地点。例如都要求“从自己的钱包出发，最后收到自己钱包里”。CEX 计入充提、平台交易及必要的网络费用，DEX 计入所需授权、兑换、网络费用及失败成本。池费或交易费已计入到手量时不能重复扣除。不同币种费用按同一时点参考价换算。另列未成交和等待时间。

### 11.2、<span id="selection">按同一组问题比较</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 对比项 | 托管型 CEX 加订单簿 | 自持钱包加 DEX 资金池 |
| --- | --- | --- |
| 新手操作 | 开户、验证和入金较重，之后可按价格挂单 | 已有钱包时可直接请求报价，新用户先学网络、授权与费用 |
| 可控条件 | 限价限制每单位价格，可能只成交一部分 | 最低到手量限制本次结果，条件不满足可失败 |
| 成交等待 | 有足够对手时站内处理，提币需额外等待 | 报价快慢与最终结算分开，受网络拥塞及确认规则影响 |
| 主要风险 | 托管机构、账户接管、挤兑、账本错误、无法及时提取 | 钱包安全、错误授权、合约和前端、交易排序、池深变化 |
| 事后核查 | 订单、分录、托管对账单及提币记录 | 钱包请求、链上回执、实际资产转移及剩余授权 |
| JobsIM 接入点 | 本人订单通知、授权查询和客服核单 | 报价、外部钱包确认与链上状态核验 |
| 退出能力 | 解除绑定、撤余单、依规则申请提取，保留争议渠道 | 断开连接、核查已授额度、处理未确认交易，已完成交换通常不能撤回 |
| 经营责任 | 取决于自营、经纪或对接范围，重点审查托管与客户负债 | 取决于实际控制与服务内容，重点审查前端、合约治理、推荐与收费 |

### 11.3、<span id="evidence">怎么验证自己的判断</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先筛掉法律不允许、责任无人承担、权限隔离不成立或资金无法核对的路线。剩下的用同一批代表用户、同一任务、接近的时段做两轮模拟，交换体验顺序。分别记录有钱包经验和首次使用的人，避免把熟练度当成产品优势。

| 记录项 | 怎样算 | 决策用途 |
| --- | --- | --- |
| 独立完成率 | 无人协助完成并能正确说出结果的人数 ÷ 尝试人数 | 判断开户、钱包和授权流程的学习成本 |
| 结果正确性 | 对照原账或回执，统计重复记账、越权、误报成功次数 | 任何一次都先修复并重测，不用速度抵消资金错误 |
| 到手量与失败率 | 同一目标下记录净到手量、未成交量和失败费用，分别报告主动取消与系统失败 | 按常用小额、日常金额和压力金额拆开 |
| 等待与恢复 | 从确认到可核验结果分别记录中位数、较慢的第 95 百分位及超时占比 | 样本少时直接列每次耗时。超时单继续跟踪，不能只统计成功订单 |
| 运维负担 | 每百次任务的人工核单数、故障恢复时间、月固定支出与单次变动成本 | 自营与采购分别算，计入客服、审计、节点、待命及合约维护 |

**建议先交付可关闭的独立模拟入口，暂不选实盘路线。** 第一轮只评估“用户能看懂订单变化吗”和“用户能辨认钱包将付出什么吗”。若用户主要需要限价、撤单和客服，优先验证合规合作方的只读 CEX 接入。若主要需要自行保管且能核对授权，优先验证 DEX 测试钱包。若只需要聊天里的收付款提醒，先验证已有钱包专项，暂缓交易所功能。两条路线都不合格时，保持关闭。

## 十二、<span id="acceptance">从演练走到验收</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 每一步都要有可复查的结果。后续阶段是实施计划，不能用本机脚本跑通替代正式验收。

| 阶段 | 做什么 | 怎样才算完成 |
| --- | --- | --- |
| 本机教学 | 运行两种演示、手工分步、重复请求、模拟充值、同额对照 | 两种结果均能独立复算，最低到手保护生效，重复动作不多记 |
| 独立模拟服务 | 定义带版本的请求、状态、错误和事件示例。用隔离测试身份复现断线、拒绝、重复和乱序 | 测试可重复，能按原编号恢复，无越权读写，无半笔账 |
| JobsIM 第三期候选 | 先更新需求、前后端边界、数据设计及专项验收。按设备、用户、环境和地区控制开关 | 关闭后不创建交易账户、不连接钱包，已有未决记录有合规收尾入口，基础聊天不依赖外部服务 |
| 受控测试环境 | CEX 使用有授权的合作方沙箱。DEX 使用专用测试钱包与无价值测试资产 | 分别核对登录切换、拒签、回调重复、升级、应用重启、链重组和服务商停机。记录各端实测和未测范围 |
| 上线评审 | 逐项复核[准入与资源](#resources)、安全评估、容量、备份恢复、事故响应、客户资产保护及退出计划 | 经营与服务地区、许可范围及双方责任有书面确认，故障演练和复测通过。条件缺失时保持模拟模式 |

进入真实项目开发后，为两条路线单独记录版本、测试环境、输入、预期、实际结果和未解决问题。按启用范围覆盖移动端、桌面端、网页和管理端。任何入口停用都要能查询未决事项，保留必要审计记录。先证明聊天可以独立运行，再讨论增加交易能力。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
