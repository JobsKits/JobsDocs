---
title: "【MacOS】交易所演练.command"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 20
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、先运行三段演示 - 二、把现货交易拆开跑 - 2.1、从上次读到的事件继续 - 三、用流动性池练习兑换 - 四、参数、文件和故障定位 --- ## 🔥 前言 > 当前总行数：75（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 在 MacOS 上双击交易所演练脚本，看完提示后只按回车。你会"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、先运行三段演示](#quickstart)
- [二、把现货交易拆开跑](#cex)
  - [2.1、从上次读到的事件继续](#events)
- [三、用流动性池练习兑换](#dex)
- [四、参数、文件和故障定位](#limits)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：75（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

在 [**MacOS**](https://www.apple.com/macos/) 上双击[交易所演练脚本](../../../jobs-html/docs/区块链交易所/官网/index.html#downloads)，看完提示后只按回车。你会看到 `alice` 挂出 3 个 `DEMO`，`bob` 只买走 2 个。想知道剩下的 1 个去哪了，先看成交后的冻结余额，再看撤单后的可用余额。

本脚本只用虚构资产。它不连接钱包、区块链节点或 JobsIM，不需要密钥、充值和网络。交易所的前置条件和第三期接入准备见[上级教程](../)。

## 一、<span id="quickstart">先运行三段演示</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

需要系统的 [**zsh**](https://www.zsh.org/) 和带 `sqlite3` 模块的 [**Python**](https://www.python.org) 3.9 或更高版本。脚本会测试内存数据库能否读写，缺依赖时停止，不安装或升级软件。

从当前说明所在文件夹打开终端，粘贴下面的命令。后面的例子都在同一个终端里使用 `lab` 数组。另开窗口后，需要再次执行第一行。

```shell
lab=(/bin/zsh "./【MacOS】交易所演练.command" --batch)
"${lab[@]}" check
"${lab[@]}" demo
"${lab[@]}" deposit-demo
"${lab[@]}" dex-demo
"${lab[@]}" test
```

| 子命令 | 关注什么 |
| --- | --- |
| `check` | 查看实际选中的解释器、[**SQLite**](https://sqlite.org/) 版本及内存读写结果 |
| `demo` | 看卖单部分成交、买家收回差价、卖家撤单，最后两人合计 5 DEMO 和 1000 POINT |
| `deposit-demo` | 在模拟网络上先看到区块 A 中的转入，链重组后从区块 B 重新计数。达到示例设定的 3 次确认后才入账，再收到相同事件，余额仍为 7 DEMO。这个阈值只用于演练 |
| `dex-demo` | 同一笔兑换先因最低到账量过高而失败，再以合适的下限完成 |
| `test` | 自动检查成交顺序、资金不足、自成交回滚、重复提交、充值防重、连续报价和错误账本等情况 |

以上命令不创建练习库。`--batch` 必须放在第一个参数位置，用于明确要求脚本不等按键就执行子命令。去掉它时需在终端按一次空回车，输入其他文字或空格后仍会等待。`Ctrl+C` 或输入结束会停止确认。`--help` 可直接查看命令清单。

## 二、<span id="cex">把现货交易拆开跑</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`init` 创建独立练习库，`--lab class1` 选中这次练习。后续所有操作都要带上同一个名字。再次执行 `init` 会显示已有余额。想从头来，把数组里的 `class1` 换成从未用过的名字，再执行 `init`。

```shell
cex=("${lab[@]}" --lab class1)
"${cex[@]}" init
"${cex[@]}" place alice sell 100 3 sell-1
"${cex[@]}" book
"${cex[@]}" place bob buy 105 2 buy-1
"${cex[@]}" balances
"${cex[@]}" trades
"${cex[@]}" cancel alice sell-1
"${cex[@]}" book
"${cex[@]}" ledger
"${cex[@]}" audit
```

- `place 用户 方向 单价 数量 订单号` 只接受 `alice` 或 `bob`，方向为 `buy` 或 `sell`，价格单位是每个 DEMO 多少 POINT。买家冻结最高愿付金额，卖家冻结待售数量。`book` 显示仍可成交的挂单。
- 新买单先找最低卖价，新卖单先找最高买价。同价按先后顺序排队，成交采用原挂单的报价。新单若会与自己成交，本次下单整体回滚。
- `balances` 分开显示可用和冻结余额。`trades` 记录了真实发生在本轮模拟中的成交。这个例子里，`bob` 先冻结 210 POINT，实际支付 200，退回 10。`alice` 剩余 1 DEMO 仍在挂单中。
- `cancel 用户 订单号` 仅撤销该用户订单的未成交部分。撤单后 `alice` 可用 3 DEMO、200 POINT，`bob` 可用 2 DEMO、800 POINT，双方冻结都为 0。现货示例手续费为零。
- `ledger` 逐行列出资产从哪里转到哪里，`.hold` 表示冻结。`audit` 用订单和成交反推余额，再按流水重算余额并检查中途透支。它会比对事件种类、关联编号和次数。每笔流水的用途、引用和通知顺序还要单独核查。核对失败时保留练习文件，后续下单也会被拒绝。

### 2.1、<span id="events">从上次读到的事件继续</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
"${cex[@]}" events 0
"${cex[@]}" events 2
```

全新练习按上面的操作会产生四条事件，依次是两次受理、一次成交、一次撤单。`events 2` 只输出后两条，每行一个 JSON 对象。已经读到末尾时，标准输出为空，退出码仍为 `0`。

```jsonl
{"version":1,"lab":"class1","event_id":3,"type":"trade.executed","trade_id":1,"maker_order_id":"sell-1","taker_order_id":"buy-1"}
{"version":1,"lab":"class1","event_id":4,"type":"order.cancelled","order_id":"sell-1"}
```

事件序号只在本练习中递增。处理成功后才记下最后的 `event_id`，重读时按练习名和序号去重。脚本只把事件写到本机，不会将消息推给任何人。正式系统还须验证身份、通知权限和来源，不能凭一条消息改余额。

## 三、<span id="dex">用流动性池练习兑换</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

池里的 1000 DEMO 和 100000 POINT 由示例预置。个人起点是 100 DEMO，没有 POINT。只能从 DEMO 换到 POINT。下面与现货练习同名，两套余额各自独立。

```shell
dex=("${lab[@]}" --lab class1)
"${dex[@]}" dex-init
"${dex[@]}" pool
"${dex[@]}" quote 2
"${dex[@]}" quote 10
```

`quote` 只报价。用 10 DEMO 试算时，按 0.3% 的手续费，把 `100000 × 10 × 997` 除以 `1000 × 1000 + 10 × 997`，向下取整得到 987 POINT。池子收到全部 10 DEMO，手续费留在池中。

**先试一次预期失败。** `swap 输入量 最低到账量 兑换编号` 会按当前储备重新计算。下面要求至少 988 POINT，实际只能给出 987，退出码为 `1`。单独执行这条命令，随后用 `pool` 核对储备未变。

```shell
"${dex[@]}" swap 10 988 too-high
```

**再看一次成功兑换。**

```shell
"${dex[@]}" pool
"${dex[@]}" swap 10 980 swap-1
"${dex[@]}" receipts
"${dex[@]}" pool
"${dex[@]}" quote 10
```

- `receipts` 显示成功的模拟回执。池子现在有 1010 DEMO、99013 POINT，个人剩 90 DEMO、987 POINT。
- 再报 10 DEMO 只能得到 967 POINT。若沿用最低 980 并换一个新编号，这次会被拒绝。若完整重发 `swap 10 980 swap-1`，脚本只返回前一笔回执。
- 这里演示的是本机整数计算。没有合约部署、网络费、签名或链上交易哈希。

## 四、<span id="limits">参数、文件和故障定位</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 项目 | 规则 |
| --- | --- |
| 价格、数量、最低到账量 | `1` 到 `1000000` 的十进制整数，不写小数、正负号或前导零 |
| 订单号和兑换编号 | 在各自练习中唯一，使用 1 至 32 个英文字母、数字、`-` 或 `_`，首位须为字母或数字。已经成功的请求换参数后必须换编号 |
| `events` 的游标 | `0` 到 `9223372036854775807` 的整数。`0` 表示从头读取 |
| `--lab` | 放在子命令前，默认 `default`。格式同订单号，其中字母必须小写，例如 `class1`。演示、测试和环境检查不接受这个选项 |
| 练习文件 | 脚本旁 `.lab/练习名.sqlite3` 存现货，`.lab/练习名.dex.sqlite3` 存兑换。结构版本均为 `1`，只在 `init` 或 `dex-init` 时创建，不覆盖陌生库 |
| 日志 | 每次执行后在系统临时目录保留独立的 `交易所演练.log.` 前缀纯文本文件。实际路径和自述写到标准错误，命令结果写到标准输出 |
| 退出码 | `0` 表示成功，`1` 通常是余额、价格限制或文件检查失败，`2` 表示命令用法错误或缺少交互终端，`130` 表示用户中断 |
| 终端显示 | 能读取并恢复当前会话配色时临时使用黑底白字。禁色环境或无法读取时保留原样。若终端异常中止，可在原会话核对启动时给出的 `restore.sh` 路径，确需覆盖当前颜色时再运行并输入大写 `YES` |

如果中断发生在写入之后，先查 `trades`、`ledger` 或 `receipts`，再用原编号和原参数重试。不要靠换编号猜测上一笔是否成功。请在个人可写的目录运行，只打开自己的练习文件。脚本没有用户认证或私钥保管能力，输入一律用虚构值。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
