---
title: "区块与共识"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 850
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、交易怎样进入账本 - 1.1、谁可以验证，谁可以改规则 - 1.2、区块链借用了哪些早期技术 - 二、节点怎样选出共同承认的历史 - 2.1、工作量证明与挖矿 - 2.2、权益证明与最终性 - 三、怎样防止同一笔钱被花两次 - 3.1、未花费输出与账户余额 - 3.2、区块时间戳与文件存证 - 四、比特币"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、交易怎样进入账本](#chain-basics)
  - [1.1、谁可以验证，谁可以改规则](#jobs-toc-heading-3)
  - [1.2、区块链借用了哪些早期技术](#jobs-toc-heading-4)
- [二、节点怎样选出共同承认的历史](#jobs-toc-heading-5)
  - [2.1、工作量证明与挖矿](#jobs-toc-heading-6)
  - [2.2、权益证明与最终性](#jobs-toc-heading-7)
- [三、怎样防止同一笔钱被花两次](#jobs-toc-heading-8)
  - [3.1、未花费输出与账户余额](#jobs-toc-heading-9)
  - [3.2、区块时间戳与文件存证](#jobs-toc-heading-10)
- [四、比特币减半与矿工收入](#halving)
  - [4.1、从矿机到矿场](#jobs-toc-heading-12)
- [五、区块容量、支付通道与节点软件](#jobs-toc-heading-13)
  - [5.1、协议规则和软件版本](#jobs-toc-heading-14)
- [六、延伸阅读](#jobs-toc-heading-15)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：88（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 01 · 共 10 篇

同一笔钱出现在两笔待确认交易里，谁能决定哪一笔有效？沿着比特币的交易输出和以太坊的账户状态，看看节点怎样验证、选链和确认。

## 一、<span id="chain-basics">交易怎样进入账本</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

区块链把一批交易组成区块，用上一块的哈希把区块连起来。各节点按相同规则验证区块，按共识协议选择承认的历史。中本聪在 2008 年的[**比特币白皮书**](https://bitcoin.org/bitcoin.pdf)中把这些技术组合成点对点电子现金系统。

> 从钱包里看到一串交易哈希，到收款人可以使用余额，中间有四个时刻。

| 阶段 | 观察到什么 | 仍可能发生什么 |
| --- | --- | --- |
| 广播 | 节点收到交易，可以计算交易哈希 | 交易可能被替换、被丢弃或长期未打包 |
| 收录与执行 | 区块包含交易，以太坊回执能显示执行状态 | 调用可能回滚并消耗手续费，刚收录的区块也可能被重组 |
| 确认与最终性 | 比特币获得后续区块确认，以太坊可查询最终确定的检查点 | 不同链的安全假设和等待条件不同，不能统一套用固定秒数 |
| 业务入账 | 收款平台完成网络、资产、金额、风险及订单匹配 | 平台仍可能因错链、漏填标识、风控或对账差异暂停入账 |

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、谁可以验证，谁可以改规则 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- **按参与权限分类。** 公有链通常开放验证，联盟链由多个机构按约定协作，私有链由特定主体控制准入。谁能升级、排序、暂停和退出，要另查权限。
- **按规则兼容性看分叉。** [**软分叉**](https://developer.bitcoin.org/devguide/block_chain.html)收紧有效性规则，旧节点仍可接受遵循新规则的区块。硬分叉可能产生旧规则不接受的区块。最终是否形成两条长期并存的链，还取决于参与者的选择。
- **按节点职责看同步。** 全节点独立验证，轻客户端和托管钱包可能依赖别人的节点。节点重连后能补齐哪些数据，取决于同步模式和历史数据是否仍可取得。

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">1.2、区块链借用了哪些早期技术 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

1976 年，迪菲和赫尔曼发表《密码学的新方向》。随后出现了 RSA、哈希树、拜占庭将军问题和椭圆曲线密码学。它们分别涉及密钥、数据完整性和分布式系统怎样达成一致。

20 世纪 90 年代出现了智能合约和用工作量证明抑制垃圾邮件的思路。1999 至 2001 年间，Napster、eDonkey2000、BitTorrent 等探索了对等网络，SHA-2 系列也在这一时期问世。

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">二、节点怎样选出共同承认的历史 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

节点先检查签名、余额或未花费输出，再执行规则。比特币要求输入满足相应输出的锁定条件。以太坊节点按虚拟机规则执行合约，更新代币余额、借贷仓位或组织投票结果。哈希让节点能发现改动，签名用来核对授权，公开地址仍可能关联到现实身份。

若部分参与者失联，或向不同的人发送矛盾信息，其余节点怎样达成一致？这就是拜占庭将军问题关心的情形。容错门槛取决于故障模型、投票权和网络条件。

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.1、工作量证明与挖矿 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在比特币的工作量证明（PoW）机制下，矿工尝试构造符合难度要求的候选区块，平均约十分钟产生一个区块。全节点先验证，再选择累计工作量最大的有效分支。多数算力会增大重组和审查风险，但不能伪造他人的签名或让全节点接受违规增发。

把矿工想象成同时争取下一页记账机会的人。各人可能挑选不同交易，找到合格区块后迅速广播。若两个区块几乎同时出现，各节点可能短暂看到不同的链头，后续累计工作量决定哪个有效分支被保留。

奖励来自被采纳区块的[区块补贴和交易费](#halving)。单独挖矿收入波动大，矿池按各自规则分配收益。评估集中度要看有效算力、矿池控制与独立验证，不能只数矿机台数。矿场的另一项选择见[电力和 AI 算力](./09-AI与区块链.md#ai-compute)。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">2.2、权益证明与最终性 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**以太坊**](https://ethereum.org/developers/docs/consensus-mechanisms/pos/)采用权益证明（PoS），按协议选出提议者和参与证明的验证者。检查点最终确定涉及至少三分之二的活跃质押权重对相应检查点链接投票。质押权重、验证者数量和代币总供应量是三个不同的量。运行普通全节点也能验证区块，无需成为出块者。

## <span id="jobs-toc-heading-8" data-jobs-toc="v2">三、怎样防止同一笔钱被花两次 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

假设 Alice 构造两笔交易，都想花掉同一笔钱，一笔给 Bob，一笔给自己。两人可能先后看见不同的待确认交易。比特币节点检查引用的输出是否仍未花费，同一条有效历史只能接受其中一笔。以太坊的普通账户交易则通过账户序号（nonce）、余额和执行规则约束支付。

两笔分别签名、各花一笔钱来买同一份报告，链上可能完全合法。这属于[业务重复扣款](./09-AI与区块链.md#agent-budget)，需要订单去重。

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">3.1、未花费输出与账户余额 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在比特币中，尚未被花费的交易输出称为 **UTXO**（Unspent Transaction Output）。比特币钱包把可支配的未花费交易输出加总显示成余额。假设花掉一笔 0.8 BTC 的输出，给对方 0.5 BTC，找零 0.2999 BTC，差额 0.0001 BTC 是手续费。原来那笔 0.8 BTC 的输出已花费，并产生两个新输出。

<details>
<summary>展开查看交易输入、输出与找零的早期示意图</summary>

普通输入用上一笔交易的 TXID 和输出序号定位一个输出。它也可以引用同一区块中排在前面的交易。
每个区块的首笔 Coinbase 交易有一个特殊输入，不消费普通输出，用来领取允许的补贴和手续费。

下图只展示输入输出的连接关系，省略了区块间隔、奖励成熟期和费用等条件。

```text
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│Block #1     │     │Block #2     │     │Block #3     │     │Block #4     │
│┌──┬────┬───┐│     │┌──┬────┬───┐│     │┌──┬────┬───┐│     │┌──┬────┬───┐│
││CB│50.0│OUT├┼──┐  ││CB│50.0│OUT├┼──┐  ││CB│50.0│OUT├┼──┐  ││CB│50.0│OUT││
│└──┴────┴───┘│  │  │└──┴────┴───┘│  │  │└──┴────┴───┘│  │  │└──┴────┴───┘│
│             │  │  │┌──┬────┬───┐│  │  │┌──┬────┬───┐│  │  │┌──┬────┬───┐│
│             │  │  ││  │8.70│OUT├┼──┼──>│IN│    │   ││  └──>│IN│25.0│OUT││
│             │  └──>│IN├────┼───┤│  │  │├──┤58.7│OUT││     │├──┼────┼───┤│
│             │     ││  │41.3│OUT├┼─┐└──>│IN│    │   ││  ┌──>│IN│66.3│OUT││
│             │     │└──┴────┴───┘│ │   │└──┴────┴───┘│  │  │└──┴────┴───┘│
└─────────────┘     └─────────────┘ │   └─────────────┘  │  └─────────────┘
                                    └────────────────────┘
```

</details>

- [**比特币交易结构**](https://developer.bitcoin.org/reference/transactions.html)里，输出可以有不同锁定条件。钱包按自己能识别的脚本汇总，并区分待确认、锁定、可花费等状态。恢复时可以重扫相关区块或借助索引服务，后者会引入隐私和信任成本。
- 以太坊维护账户状态。原生 ETH 余额属于账户状态，ERC-20 余额通常在各自代币合约中维护。查一个地址的 ETH 余额不能得出它持有的全部资产。
- 公开记录能帮助追踪资金路径。一次找零、归集或合约路由都可能产生多个输出或事件，单靠地址相邻关系无法认定真实交易双方。

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">3.2、区块时间戳与文件存证 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

文件留在链下，将摘要写入交易。日后可重新计算摘要并核对收录区块。区块时间受协议约束，能提供时间线索，不能精确证明文件创作时刻或作者。进一步见[内容溯源](./09-AI与区块链.md#ai-proofs)。

## 四、<span id="halving">比特币减半与矿工收入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> [**比特币减半**](https://bitcoin.org/en/halving)改变的是每个区块允许新发行的 BTC 上限。区块高度从 0 算起，每 210,000 个区块补贴减半一次，目标平均出块间隔约十分钟，日历上大约四年一次。

| 起始高度 | 每块补贴 | 对应时期 |
| ---: | ---: | --- |
| 0 | 50 BTC | 2009 年创世阶段 |
| 210,000 | 25 BTC | 2012 年第一次减半 |
| 420,000 | 12.5 BTC | 2016 年 |
| 630,000 | 6.25 BTC | 2020 年 |
| 840,000 | 3.125 BTC | 2024 年 |
| 1,050,000 | 1.5625 BTC | 按高度触发，具体日期取决于出块进度 |

忽略最小单位取整时，总补贴上限可用等比数列估算，`210,000 × 50 × (1 + 1/2 + 1/4 + …) = 21,000,000 BTC`。实际按整数聪向下取整，允许发行的总量略低于该值。可流通量还受遗失密钥等因素影响。

若某块收取 0.25 BTC 交易费，在补贴为 3.125 BTC 的阶段，矿工最多可领取 3.375 BTC。交易费不会随补贴一同减半。再扣掉电费、设备折旧、托管与矿池费用，才接近经营结果。参见[矿场面临的 AI 用电竞争](./09-AI与区块链.md#ai-compute)。

### <span id="jobs-toc-heading-12" data-jobs-toc="v2">4.1、从矿机到矿场 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

比特大陆（Bitmain）成立于 2013 年，旗下的 Antminer 是专用矿机。旧资料也提到其海外业务、数据处理服务，以及联合创始人吴忌寒对 Bitcoin ABC 和比特币现金（BCH）生态的支持。研究矿场转型时，要分开估算专用矿机、电力和机房的价值。

## <span id="jobs-toc-heading-13" data-jobs-toc="v2">五、区块容量、支付通道与节点软件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- **区块容量。** 早期围绕 1 MB 上限的争论涉及吞吐量、带宽和普通用户独立验证的成本。[**隔离见证 BIP-141**](https://github.com/bitcoin/bips/blob/master/bip-0141.mediawiki)对见证数据采用不同权重，区块上限为 400 万权重单位。见证仍须验证。
- **链下支付通道。** [**闪电网络**](https://docs.lightning.engineering/the-lightning-network/payment-channels/lifecycle-of-a-payment-channel)通过链上交易锁定资金，通道双方在链下更新签名状态，平时无需把每次支付广播给全网。可以协商关闭，也可以依据已有承诺交易按规则单方关闭。它没有另一条负责记录每次支付的侧链。
- **实际取舍。** 多跳支付需要沿途有足够的通道流动性。开关通道仍占用链上空间，强制关闭还可能需要等待。

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">5.1、协议规则和软件版本 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**Bitcoin**](https://bitcoin.org/zh_CN/) 基础层的共识规则、节点的交易中继策略、钱包功能和链下支付网络各自演进。节点运营者可以从[**版本生命周期**](https://bitcoincore.org/en/lifecycle/)核对维护状态。

- 从 [**Bitcoin Core 31.0**](https://bitcoincore.org/en/2026/04/19/release-31.0/) 到 [**32.1**](https://bitcoincore.org/en/2026/10/27/release-32.1/)，钱包集成有了值得回归测试的变化。[**32.1 发布说明**](https://bitcoincore.org/en/releases/32.1/)记录了 `createpsbt` 等接口默认生成第 2 版部分签名交易（PSBT）。接离线签名器前，先测它能否读取、核对找零和回传签名。该格式变化不涉及 BTC 供应上限。
- Taproot、Schnorr 签名与脚本树属于 Bitcoin 基础协议能力。多签聚合、钱包策略和上层资产协议是否使用它们，是另一个实现层问题。
- Lightning Network 是链下支付通道网络，最终结算依赖 Bitcoin，但它有自己的节点、流动性、路由、在线性和通道管理风险。
- Taproot Assets、Ordinals / Inscriptions、Runes 等属于在 Bitcoin 之上解释或承载资产与数据的协议 / 生态实践。它们不是新的 BTC，也不会修改 2,100 万的 BTC 供应上限。
- Bitcoin L2、侧链和托管式“BTC 收益产品”安全模型差异很大。看到“由 Bitcoin 保护”时，继续追问资产由谁托管、退出交易是否预签、故障时能否单方面回到 L1，以及是否存在联盟、多签或跨链桥。

学习 Bitcoin 时应同时区分：共识规则、Bitcoin Core 实现、钱包策略、P2P 中继、Lightning / 侧链等上层系统和交易平台托管。把所有名称都写成“Bitcoin 链的新功能”会混淆安全边界。

## <span id="jobs-toc-heading-15" data-jobs-toc="v2">六、延伸阅读 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [**Bitcoin Core 生命周期**](https://bitcoincore.org/en/lifecycle/)
- [**Bitcoin Core 支持的 BIP**](https://github.com/bitcoin/bitcoin/blob/master/doc/bips.md)

<details>
<summary>早期教程、浏览器与工具资料</summary>

- [**Youtube/coinlife2835**](https://www.youtube.com/@coinlife2835/videos)
- [**廖雪峰的官方网站/区块链教程**](https://www.liaoxuefeng.com/wiki/1207298049439968)
- [**wiki.bsatoshi.com**](https://wiki.bsatoshi.com/)
- [**【干货分享】你真的会用区块链浏览器吗**](https://www.youtube.com/watch?v=b0AAclrwRWA)
- [**TokenPocket**](https://help.tokenpocket.pro/cn/security-knowledge/protective-measures/about-approve)
- [**NFT**](https://zh.wikipedia.org/wiki/NFT)
- [**CoinMarketCap**](https://zh.wikipedia.org/wiki/CoinMarketCap)
- [**CoinMarketCap 是什么？八大功能教学全收录**](https://chainee.io/what-is-coinmarketcap/)

</details>

---

[区块链总览](./区块链.md#modules)　·　[密码学与哈希 →](./02-密码学与哈希.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
