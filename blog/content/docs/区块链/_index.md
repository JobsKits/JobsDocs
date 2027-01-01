---
title: "区块链"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 110
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、花一美元买运价，怎样才算完成订单 - 1.1、先算预算，再签名 - 1.2、从钱包签名到商家入账 - 二、链上账本记录了什么 - 2.1、同一笔钱，两种记法 - 2.2、一笔交易和一张订单怎样对上 - 三、AI 改变了哪些环节 - 3.1、按次支付和钱包权限 - 3.2、成本、算力和可信度 - 四、从支付"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、花一美元买运价，怎样才算完成订单](#%E5%89%8D%E8%A8%80%E6%91%98%E8%A6%81)
  - [1.1、先算预算，再签名](#agent-budget)
  - [1.2、从钱包签名到商家入账](#verify-signatures)
- [二、链上账本记录了什么](#infrastructure)
  - [2.1、同一笔钱，两种记法](#jobs-toc-heading-6)
  - [2.2、一笔交易和一张订单怎样对上](#jobs-toc-heading-7)
- [三、AI 改变了哪些环节](#ai-blockchain)
  - [3.1、按次支付和钱包权限](#industry-evidence)
  - [3.2、成本、算力和可信度](#jobs-toc-heading-10)
- [四、从支付到资产，风险会落在哪里](#jobs-toc-heading-11)
- [五、常见误解速查](#faq)
- [六、按问题查专题](#modules)
- [七、什么时候值得用区块链](#ai-decisions)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：96（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> **2026-12-20 修订**　文中的运价订单和费用均为模拟数据。协议、试点和监管进度以标注日期为准。

从一笔模拟采购看懂钱包、交易和共识，再看 AI 怎样改变支付、算力和安全。遇到具体问题时，可以直接查[十篇专题](#modules)。

## 一、<span id="前言摘要">花一美元买运价，怎样才算完成订单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

你让 AI 助手查询今天上海到新加坡的海运价。它找了三家数据商，每家都收了钱，发来的却全是昨天的报价。三张付款回执都是真的。财务该不该把这一单记成采购成功？

这笔订单至少有三份记录。**授权记录**说明允许花多少钱，**结算记录**说明钱实际到了哪里，**交付记录**说明买到了什么。区块链能让用户和商家核对同一笔付款。要判断运价是否够新，还得看原始响应、报价时间和双方约定。

### 1.1、<span id="agent-budget">先算预算，再签名</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设只允许向三家已核验的数据商各买一次，每份最多 0.30 美元，授权有效期为十分钟，含手续费的总预算为 1 美元。表内金额均为美元。

| 供应商 | 报价 | 费用 | 本次扣款 | 预算余额 |
| --- | ---: | ---: | ---: | ---: |
| 甲 | 0.30 | 0.02 | 0.32 | 0.68 |
| 乙 | 0.30 | 0.02 | 0.32 | 0.36 |
| 丙 | 0.30 | 0.02 | 0.32 | 0.04 |

三份数据一共花了 **0.96 美元**。如果前两笔的费用合计改成 0.12 美元，第三笔发起前就只剩 0.28 美元。丙的报价仍符合单价限制，整单却会超支。这时签名器应该拒绝付款。两家同时报价时，预算系统还得先预留额度，避免它们同时花掉同一份余额。

### 1.2、<span id="verify-signatures">从钱包签名到商家入账</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

拿甲的订单为例。钱包核对网络、资产、收款方、金额和有效期后签名。节点按协议检查交易，收录后才有可查的链上执行结果。商家还要把具体的划转匹配到甲的订单，最后由采购方验收。

```mermaid
flowchart TB
    A("核对授权和预算") -->|通过| B("签名付款，查询结算")
    A -->|超额或过期| C("停止付款")
    B -->|成功| D("匹配订单，验收运价")
    B -->|待定| E("按原单查账，暂停重付")
    B -->|失败| F("核对费用，释放预留")
    D -->|符合约定| G("验收完成")
    D -->|报价过期| H("要求补交或退款")
    classDef step fill:#e8f1fb,stroke:#33659b,color:#123a63
    classDef hold fill:#fff4df,stroke:#ac691e,color:#734008
    classDef done fill:#e1f5eb,stroke:#31865f,color:#185938
    class A,B,D step
    class C,E,F,H hold
    class G done
```

**这笔订单应记为已付款、验收未通过。** 保留三份原始响应和订单条款，分别要求供应商补交或退款。若只有甲的响应超时，先凭原订单号查结算记录，直接再买一次可能产生第二笔合法扣款。

## 二、<span id="infrastructure">链上账本记录了什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<span id="chain-basics">区块链把一批交易放进区块，用前一区块的哈希把历史连起来。</span> 节点独立检查每笔交易是否符合规则，再按共识协议选择承认的历史。可以把它想成一份多人各自保存、按同一套规则复核的账本。

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.1、同一笔钱，两种记法 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

比特币钱包显示的余额，来自它能够支配的一组未花费输出。例如花掉一笔 0.8 BTC 的输出，给对方 0.5 BTC，找回 0.2999 BTC，剩下的 0.0001 BTC 是手续费。原输出已用完，付款和找零各自形成新输出。

以太坊把 ETH 余额记在账户状态里。代币合约另记自己管理的余额。只看地址上的 ETH 数量，就会漏掉这个地址在不同合约里持有的资产。<span id="wallets">钱包负责查询和签名，账本在网络上更新。</span> 因此冷钱包关机时，别人也能给它的地址转账。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">2.2、一笔交易和一张订单怎样对上 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

同一平台内的两次余额变更，可能只写进平台数据库。平台将多笔提现合并广播后，链上又可能只有一笔交易。早期笔记里的汇旺等托管商户案例可以用来理解这种差别。平台能否提现、是否收费、由谁保管密钥，都不能从所用的公链名称推断。

| 看到的东西 | 实际能查到什么 | 还缺什么证据 |
| --- | --- | --- |
| [**Bitcoin**](https://bitcoin.org/zh_CN/) 与 [**Ethereum**](https://ethereum.org/zh/) | 公共区块链及其状态，原生资产分别为 BTC、ETH | 交易平台给用户记的余额及平台负债 |
| [**Tether USD₮**](https://tether.to/en/supported-protocols/) | 指定网络、指定合约里的代币余额 | 发行人储备、赎回资格及收款平台是否支持该网络 |
| 钱包地址与签名 | 特定密钥或账户规则授权了某条消息 | 现实身份、本人是否看懂、对方有没有履约 |
| 区块与交易哈希 | 某笔交易是否被收录、执行结果和确认程度 | 一笔交易可能对应多笔划转，还需核对具体事件与订单 |
| 文件哈希 | 手上文件与被承诺的字节是否一致 | 文件原始来源、版权、事实真伪及今后能否取回原件 |

## 三、<span id="ai-blockchain">AI 改变了哪些环节</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

过去，开发者常在接入接口时选定供应商、申请密钥、谈好月结。现在，助手可能在一次任务里临时找到服务、读懂报价、申请付款。原本留给采购人员的判断时间缩短了。**最值得先做的是让每笔支出都能被限制、核对和追责。**

### 3.1、<span id="industry-evidence">按次支付和钱包权限</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<span id="agent-protocols">以 [**x402**](https://github.com/x402-foundation/x402/blob/main/specs/x402-specification-v2.md) 为例，服务端可在 HTTP 响应里提出支付条件，客户端带付款凭证重试。</span> 接口能自动报价之后，应用仍要负责订单去重、预算、交付验收和争议处理。

<span id="agent-permissions">助手可以提出付款建议，独立程序应核对真正要签的内容。</span> 如果网页把收款地址换掉，程序应当拦截。<span id="token-approval">如果给合约的授权额度没有上限，提示词里的“一美元”就约束不了这份授权。</span> <span id="smart-accounts">可编程账户能按具体实现限制对象、额度和时限。</span> 任务结束，还要核对委托和可继续使用的签名。

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">3.2、成本、算力和可信度 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- <span id="agent-economics">**看业务。**</span> 一次采购可能触发多笔转账，一次结算也可能覆盖许多请求。用去重后的付费客户、复购、退款和扣除推理成本后的收入判断业务规模。
- <span id="ai-compute">**看矿场。**</span> 电力接入、土地和部分机房可能复用。比特币专用矿机不能直接充当大模型训练用的 GPU 集群。还要核算供电稳定性、散热、带宽和改造成本。
- <span id="ai-proofs">**看证明。**</span> 能验证指定模型按给定输入运行，仍然可能得到过期运价。要复核输入来自哪里、何时采集，以及是否获准使用。
- <span id="ai-defense">**看安全。**</span> AI 可以辅助读合约、列测试和筛查异常。涉及升级权限、放款或改收款方时，保留独立复核和紧急暂停机制。

证据和适用范围见[已上线、试点与提案的区别](./09-AI与区块链.md#industry-evidence)。要复算开头的订单，可以跟着[付款时序图与异常分支](./09-AI与区块链.md#agent-budget)逐步查账。

## <span id="jobs-toc-heading-11" data-jobs-toc="v2">四、从支付到资产，风险会落在哪里 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<span id="chain-layers">一笔交易经过钱包、执行网络、结算系统和业务平台。</span> 每一层都可能给出一条“成功”消息。判断能否交货、放款或提现时，先确认消息对应哪一步。

- <span id="halving">**网络奖励。**</span> 比特币减半影响新增区块补贴，交易费另算。矿场还要承担电力、设备和托管成本。
- <span id="scaling">**二层扩容。**</span> 排序器接单、数据发布、状态确认和允许退出可能相隔很久。<span id="bridges">跨链时再问一句，谁确认源链已经锁定资产，谁有权在另一边放款？</span>
- <span id="tokenized-money">**资产兑付。**</span> 同样按美元计价，稳定币、银行存款和代币化债券的债务人、兑付条件和权利顺序各不相同。<span id="usdt">查 USDT 要先认网络和合约。</span> <span id="usdt-reports">读储备报告时还要核对报告日、核验范围与赎回资格。</span>
- <span id="regulation">**经营资格。**</span> 把服务交给 AI 执行后，经营主体、客户所在地和实际业务仍决定适用规则。制度生效、申请受理、取得牌照和产品上线是四个不同时间点。

> 涉及发币、交易平台和支付的旧截图只记录当时的产品形态。下文的订单与算例使用模拟数据。中国内地读者尤其要先核对[**银发〔2026〕42 号**](https://www.csrc.gov.cn/csrc/c100028/c7614318/content.shtml)对业务和技术服务的限制。

## 五、<span id="faq">常见误解速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 遇到“已经成功”“绝对安全”之类的结论，先把它换成可以独立检查的问题。

| 常见说法 | 更准确的判断 |
| --- | --- |
| 以太坊就是交易所 | 以太坊提供可编程账本。交易所可以使用它，也可以在内部撮合与记账 |
| 过半节点同意就能转账 | 节点先检查有效性。不同协议再按累计工作量、质押权重等规则确定历史 |
| 用私钥加密就是签名 | 签名用来核对消息和授权。加密解决保密问题，公开交易通常人人可读 |
| 非对称加密一定更安全 | 两者用途不同。安全通信常同时使用公钥技术和对称加密 |
| 写入区块就永远定案 | 新区块可能被重组。还要核对最终性、合约升级和治理规则 |
| 有了哈希就能取回文件 | 摘要能协助校验。原件仍需保存，并维护可用的访问路径 |
| 跨链就是升级版的侧链 | 侧链独立运行。跨链描述两个系统怎样互认消息，桥有自己的验证和兑付风险 |
| 丢了私钥，发行总量就会减少 | 密钥丢失影响支配能力。增发、冻结、重发和销毁另有规则 |
| 冷钱包里装着币 | 设备隔离的是密钥和签名过程。余额记录在链上 |

<span id="misdirected">转错链或迟迟没有到账时，先保存网络名称、交易标识、收款地址、合约和订单号。</span> 再查[到账与错链处理表](./10-交易排查与安全.md#misdirected)。不要把助记词、私钥或验证码发给声称可以代为找回的人。

## 六、<span id="modules">按问题查专题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 可以按顺序学习，也可以从手上的问题直接进入对应专题。每篇都保留原理、案例或核对方法。

| 篇目 | 可以查到什么 |
| --- | --- |
| [01 · 区块与共识](./01-区块与共识.md) | 看见交易哈希，离真正到账还有几步？ |
| [02 · 密码学与哈希](./02-密码学与哈希.md) | 钱包签名和文件指纹各能证明什么？ |
| [03 · 数字签名与证书](./03-数字签名与证书.md) | 签名有效，为什么服务仍能拒绝请求？ |
| [04 · 钱包与授权](./04-钱包与授权.md) | 换钱包怎么恢复？断开连接还会被扣款吗？ |
| [05 · 数字资产与稳定币](./05-数字资产与稳定币.md) | 怎样核对 USDT、储备报告和四地监管？ |
| [06 · 以太坊扩容与跨链](./06-以太坊扩容与跨链.md) | 二层网络为什么快，退出为什么慢？ |
| [07 · DeFi 与交易平台](./07-DeFi与交易平台.md) | 价格怎样形成？谁在托管，什么会触发清算？ |
| [08 · TRON 与代币合约](./08-TRON与代币合约.md) | 地址、带宽、能量和合约验证怎样对应？ |
| [09 · AI 与区块链](./09-AI与区块链.md) | 代理怎样防止重付？算力和审计发生了什么变化？ |
| [10 · 交易排查与安全](./10-交易排查与安全.md) | 未到账、错链、陌生资产分别先查什么？ |

<span id="crypto-migration">想继续跟踪钱包长期兼容性，可读[密码标准与迁移](./02-密码学与哈希.md#crypto-migration)。</span> 协议发布新标准后，还要看节点、钱包和托管平台如何支持已有账户。

## 七、<span id="ai-decisions">什么时候值得用区块链</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

回到一美元订单。如果同一家公司管理采购、收款、交付和退款，数据库、权限系统和签名日志通常就够了。如果采购方、数据商和支付服务互相独立，又都需要复核同一笔结算，就有理由评估共享账本。运价原文和客户信息可以留在链下，只共享对账必需的记录。

做决定前，试着演练一次**付了钱却没拿到合格数据**。谁能发现，谁负责补交，谁能退款，多久能结清？把这四个问题回答清楚，才知道区块链在产品里具体解决了什么。

<details>
<summary>延伸阅读 · 监管文件、支付规范与原版演示</summary>

- [**FATF Virtual Assets**](https://www.fatf-gafi.org/en/topics/virtual-assets.html)
- [**欧盟 MiCA**](https://eur-lex.europa.eu/EN/legal-content/summary/european-crypto-assets-regulation-mica.html)
- [**中国人民银行等八部门关于进一步防范和处置虚拟货币等相关风险的通知**](https://www.csrc.gov.cn/csrc/c100028/c7614318/content.shtml)
- [**香港金管局持牌稳定币发行人监管指引**](https://www.hkma.gov.hk/media/eng/doc/key-functions/ifc/stablecoin-issuers/Guideline_on_supervision_of_licensed_stablecoin_issuers_eng.pdf)
- [**x402 v2 协议规范**](https://github.com/x402-foundation/x402/blob/main/specs/x402-specification-v2.md)
- [**原版三维地球演示**](https://dragonir.github.io/3d/#/earth)

</details>

---

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
