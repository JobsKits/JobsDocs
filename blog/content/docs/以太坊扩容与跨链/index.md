---
title: "以太坊扩容与跨链"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 900
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、六层模型中的分工 - 二、以太坊如何执行合约 - 2.1、用一笔转账算清 Gas - 2.2、从执行分片到数据可用性 - 三、主网与二层网络怎样扩容 - 3.1、主网进度与测试计划 - 四、零知识证明可以证明哪些事 - 五、侧链和跨链桥的信任条件 - 5.1、双向锚定如何运作 - 5.2、谁能确认源链操作"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、六层模型中的分工](#chain-layers)
- [二、以太坊如何执行合约](#evm)
  - [2.1、用一笔转账算清 Gas](#gas)
  - [2.2、从执行分片到数据可用性](#jobs-toc-heading-5)
- [三、主网与二层网络怎样扩容](#scaling)
  - [3.1、主网进度与测试计划](#jobs-toc-heading-7)
- [四、零知识证明可以证明哪些事](#jobs-toc-heading-8)
- [五、侧链和跨链桥的信任条件](#bridges)
  - [5.1、双向锚定如何运作](#jobs-toc-heading-10)
  - [5.2、谁能确认源链操作，谁能在目标链放款](#jobs-toc-heading-11)
- [六、交易排序、MEV 与退出权](#mev)
- [七、协议路线与扩容资料](#jobs-toc-heading-13)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：69（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 06 · 共 10 篇

同一笔转账，钱包可能已经显示成功，跨链桥却仍在等待。沿着执行、数据发布和结算三个环节，看看时间差和费用从哪里来。

## 一、<span id="chain-layers">六层模型中的分工</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 从一笔交易出发，可以逐层检查谁执行、谁验证、谁保存数据。

| 层次 | 它回答的问题 | 常见实现 |
| --- | --- | --- |
| 密码学层 | 谁授权了操作、数据是否被篡改 | 哈希、数字签名、Merkle Tree、承诺、零知识证明 |
| 数据可用性层 | 验证者能否取得重建状态所需的数据 | L1 区块数据、Blob、专用 DA 网络 |
| 共识层 | 节点如何同意区块顺序与最终性 | PoW、PoS、BFT 类协议 |
| 执行层 | 一笔交易怎样改变状态 | UTXO、EVM、WASM、并行执行环境 |
| 结算层 | 欺诈或争议最终在哪里裁决 | L1 验证、欺诈证明、有效性证明 |
| 应用层 | 用户实际使用什么 | 钱包、DEX、借贷、稳定币、NFT、身份和供应链应用 |

同一笔交易可以由不同网络分别负责执行、数据发布与结算。要判断它的安全性，就要逐层核对这些职责落在谁手里。

## 二、<span id="evm">以太坊如何执行合约</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**以太坊**](https://ethereum.org/zh/)让不同应用在同一个执行环境中共享状态，可以把发行资产、交易和借贷等逻辑组合进一次调用。开发者可以用 [**Solidity**](https://soliditylang.org/) 编写智能合约，构建去中心化应用（DApp），包括开放金融、NFT 和 DAO。节点按同一套以太坊虚拟机（EVM）规则执行交易，再通过权益证明协调对区块历史的选择。

公开状态便于独立复核，也会暴露交易关系。前端、远程节点、预言机与升级权限仍可能由少数主体控制。

### 2.1、<span id="gas">用一笔转账算清 Gas</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

计算和写入存储都会占用网络资源。Gas 上限限定本次执行能消耗的资源，避免合约无限执行。[**Gas 与手续费**](https://ethereum.org/developers/docs/gas/)要分开。Gas 是计算工作量的单位，普通交易的执行费等于实际用量乘以有效单价。基础费被销毁，优先费归区块的费用接收方。

例如，普通 ETH 转账用了 21,000 Gas。假设基础费为 10 gwei，优先费为 1 gwei，这笔转账的执行费就是 **21,000 × (10 + 1) = 231,000 gwei = 0.000231 ETH**。

已上链但执行失败的交易仍可能支付费用。代付只改变谁承担成本。Blob 交易及不同 L2 还要单看数据费用。

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">2.2、从执行分片到数据可用性 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

旧版“以太坊 2.0”材料常把网络画成多条各自执行合约的分片链，由主链协调每个分片的验证者、状态和跨分片消息。这套设想可以帮助理解并行执行和跨分片通信的难点。

今天读主网资料，要区分**谁执行合约、谁发布数据、谁验证结果**。Blob 为批次数据提供空间，PeerDAS 用采样检查可用性，Rollup 另行处理执行与证明。三者的分工参见[主网和二层扩容](#scaling)。

## 三、<span id="scaling">主网与二层网络怎样扩容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

过去讲 Rollup 时，常把主网（L1）画成只管结算的底座。对照以太坊基金会的[**2026 年协议重点**](https://blog.ethereum.org/2026/02/18/protocol-priorities-update-2026)和[**3 月的 L1、L2 分工讨论**](https://blog.ethereum.org/2026/03/23/l1-l2-ethereum)，主网也在扩大直接执行交易的能力。二层网络（L2）除降低费用外，还可以提供专用执行环境、隐私和不同排序规则。这是发展方向，具体能力要逐个项目核验。

```mermaid
flowchart TB
    U[用户与钱包] --> E[L1 直接执行交易]
    E --> F[L1 共识与最终性]
    U --> L2[L2 排序和执行]
    L2 --> D[批量数据发布到 L1]
    L2 --> S[向 L1 提交状态承诺]
    S --> V[有效性证明或争议处理]
    D --> F
    V --> F
```

以 L2 收款为例，排序器返回成功、批次数据可查、状态承诺通过验证、资金可走原生桥退出，可能发生在四个不同时间。收小额查询费和放行大额提现时，先分别写明业务愿意等到哪个阶段。

- Optimistic Rollup 默认接受结果，在挑战期内依赖欺诈证明纠错。
- ZK / Validity Rollup 提交有效性证明，让 L1 验证计算正确性。
- 侧链用自己的验证者和共识，安全边界不同，不能因为“连接以太坊”就等同继承以太坊安全性。
- Validium 把数据放到链下，可降低成本，但增加数据不可用的信任假设。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">3.1、主网进度与测试计划 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- **已启用。** [**EIP-4844**](https://eips.ethereum.org/EIPS/eip-4844) 引入 Blob 数据空间，适合发布批次数据，有保存期限。需要多年后重放账目的团队要另做归档。[**Fusaka**](https://ethereum.org/roadmap/fusaka/) 于 2025-12-03 在主网上线，PeerDAS 让节点通过采样检查数据可用性。
- **测试与计划。** [**Glamsterdam 路线页**](https://ethereum.org/roadmap/glamsterdam/)记录了 2026-10-06 的 Sepolia 测试网升级。页面列出的主网日期 **2027-01-26 仍为暂定**。测试网的 Gas 上限不能用于估算主网生产容量。

## <span id="jobs-toc-heading-8" data-jobs-toc="v2">四、零知识证明可以证明哪些事 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

证明者可以让验证者相信某个命题成立，同时保留部分输入的隐私。

- **扩容**。把大量链下计算压缩为可快速验证的证明。
- **隐私**。只披露是否满足条件，保留身份或具体数值。
- **可验证计算**。证明某段程序按既定规则执行。

零知识系统仍需关注可信设置、证明系统漏洞、约束电路是否正确、数据可用性和生成证明的成本。使用了 ZK 并不自动意味着整个应用匿名、安全或合规。

把证明用在 AI 服务中时，可对照[付款隐私与推理验证](./09-AI与区块链.md#ai-proofs)逐项检查证明覆盖了哪些输入与输出。

## 五、<span id="bridges">侧链和跨链桥的信任条件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

侧链可以分担交易处理，也可以试验主链难以直接引入的功能。跨链解决的是不同账本之间的互操作问题。公证、中继、分布式密钥管理与哈希锁定分别用于不同的设计。

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">5.1、双向锚定如何运作 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

以 BTC 映射资产为例。用户把 BTC 锁在主链，侧链根据已验证的锁定记录释放对应资产。返回时，侧链先锁定或销毁映射资产，主链再按证明释放 BTC。实际能否按 1∶1 兑回，取决于单一托管人、联盟或验证协议是否可靠，退出通道是否可用。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">5.2、谁能确认源链操作，谁能在目标链放款 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 有的桥验证源链记录后在目标链铸造资产，也有流动性提供者先行兑付。两种做法承担的风险不同。

| 桥模型 | 主要信任对象 | 典型风险 |
| --- | --- | --- |
| 多签 / 联盟桥 | 签名人集合 | 密钥泄露、成员串谋 |
| 轻客户端桥 | 对方链共识与验证代码 | 实现漏洞、验证成本 |
| 乐观验证桥 | 观察者和挑战窗口 | 无人挑战、延迟 |
| ZK 验证桥 | 证明系统和验证合约 | 电路、实现或升级权漏洞 |
| 流动性网络 | 流动性提供者和结算机制 | 流动性枯竭、定价与对手方风险 |

因此判断桥的安全性不能只看 TVL 或品牌，还要看验证模型、管理员权限、合约升级延迟、资产托管位置和发生故障时谁能暂停或恢复。

## 六、<span id="mev">交易排序、MEV 与退出权</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

MEV 是区块生产者、排序者或相关参与者通过改变交易顺序、插入或排除交易获得的额外价值。它会表现为套利、清算，也可能表现为抢跑和三明治攻击。

很多 L2 目前使用单一或少量 Sequencer 提供快速确认。这提升了体验，却带来排序审查、停机和抢先交易风险。除了每秒能处理多少交易，还要核对以下问题。

- 谁决定交易顺序？
- 用户能否绕过 Sequencer 直接向 L1 提交？
- 状态根或证明多久提交一次？
- 升级密钥由谁控制，有没有延迟和退出窗口？
- 数据不可用或排序器停机时，用户怎样取回资产？

## <span id="jobs-toc-heading-13" data-jobs-toc="v2">七、协议路线与扩容资料 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [**Ethereum Roadmap**](https://ethereum.org/roadmap/)
- [**Ethereum Scaling 文档**](https://ethereum.org/developers/docs/scaling/)

---

[← 数字资产与稳定币](./05-数字资产与稳定币.md)　·　[区块链总览](./区块链.md#modules)　·　[DeFi 与交易平台 →](./07-DeFi与交易平台.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
