---
title: "数字资产与稳定币"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 830
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、持有人拥有什么权利 - 1.1、市场俗称和风险判断 - 二、比特币与莱特币的发行规则 - 2.1、比特币（BTC） - 2.2、莱特币（LTC） - 三、稳定币的价格与兑付 - 3.1、泰达币（USD₮ 或 USDT）的网络和合约 - 3.2、ERC-20 和 TRC-20 规定了哪些接口 - 3.3、U"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、持有人拥有什么权利](#jobs-toc-heading-2)
  - [1.1、市场俗称和风险判断](#jobs-toc-heading-3)
- [二、比特币与莱特币的发行规则](#jobs-toc-heading-4)
  - [2.1、比特币（BTC）](#jobs-toc-heading-5)
  - [2.2、莱特币（LTC）](#jobs-toc-heading-6)
- [三、稳定币的价格与兑付](#jobs-toc-heading-7)
  - [3.1、泰达币（USD₮ 或 USDT）的网络和合约](#usdt)
  - [3.2、ERC-20 和 TRC-20 规定了哪些接口](#jobs-toc-heading-9)
  - [3.3、USDT 财报审计与储备鉴证](#usdt-reports)
  - [3.4、收到可疑 USDT 怎么办](#jobs-toc-heading-11)
- [四、数字人民币与钱包权益](#jobs-toc-heading-12)
- [五、稳定币、代币化存款与现实世界资产（RWA）](#tokenized-money)
  - [5.1、一笔数字绿色债券认购如何交收](#jobs-toc-heading-14)
  - [5.2、央行调查和跨境结算试验](#jobs-toc-heading-15)
- [六、四地监管进度与适用范围](#regulation)
- [七、早期资料与延伸阅读](#jobs-toc-heading-17)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：118（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 05 · 共 10 篇

账面上同样写着一美元，持有人能向谁要求兑付？按发行人、资金来源和赎回条款，比较原生资产、稳定币、银行存款与代币化证券。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、持有人拥有什么权利 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

钱包里的数字可能代表协议原生资产、对银行的存款债权，也可能代表一份有条件的赎回承诺。读懂余额要先问两件事。**谁记账？谁有义务向持有人兑付，按什么条件兑付？**

```mermaid
flowchart TB
    A[数字货币与数字资产] --> B[央行数字货币]
    A --> C[机构发行的代币]
    A --> D[协议原生资产]
    B --> E[查货币制度与负债主体]
    C --> F[查发行人与赎回条款]
    D --> G[查共识与供应规则]
```

央行数字货币可以采用不同技术。商业银行的代币化存款和私人发行的稳定币即使都按同一种法币计价，持有人可以主张的权利也可能不同。读具体案例时，可以从[数字绿色债券的交收](#tokenized-money)反查资金和证券分别由谁交付。

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、市场俗称和风险判断 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 下面四个词含义有重叠，只能帮助理解早期市场用语，不能据此认定法律性质或风险等级。

| 俗称 | 人们通常指什么 | 应核实的事实 |
| --- | --- | --- |
| 传销币 | 把入门费、层级返利和内部报价包装成“挖矿收益”的项目，早期积分盘中可见 | 收益主要来自新成员缴费还是对外服务？提现是否要求继续发展下线？ |
| 主流币 | 知名度高、用户多的资产，常把 BTC、ETH、LTC 和 USDT 放在一起 | 原生资产要看价格波动、流动性及网络风险，稳定币还要看储备和赎回。知名度无法消除下架、托管损失与杠杆清算风险 |
| 山寨币 | Altcoin 有时泛指比特币以外的加密资产，有时特指复制代码、改少量参数的项目 | 核查真实用途、维护记录、管理权限和流动性。名称与社区规模不足以判断质量 |
| 空气币 | 缺乏可验证用途，价格主要靠宣传维持的项目 | 白皮书、网站、演示代码与社交账号都能低成本生成。对“AI 算力币”应分开核查[实际交付、外部客户付费、代币补贴与团队可出售份额](./09-AI与区块链.md#ai-compute) |

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">二、比特币与莱特币的发行规则 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">2.1、比特币（BTC） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

回看比特币的技术背景，可以从 1992 年兴起的密码朋克（Cypherpunks）社群读起。1997 至 2007 年间，Hashcash、B-money 等方案分别探索了工作量证明和数字货币记账。2008 年发表的[**比特币白皮书**](https://bitcoin.org/bitcoin.pdf)把这些思路用于点对点电子现金系统。

部分旧版 macOS 曾附带白皮书副本。若环境变量 `SYSTEM_DIR` 指向系统目录，可以用原笔记中的命令查看。找不到文件时直接阅读上面的 PDF。

```bash
open $SYSTEM_DIR/Library/Image\ Capture/Devices/VirtualScanner.app/Contents/Resources/simpledoc.pdf
```

**两种常用的哈希组合。** `hash256`（也称 `dhash`）连续计算两次 SHA-256。`hash160` 先计算 SHA-256，再对结果计算 RIPEMD-160。下面的伪代码假定 `standardHash` 返回原始字节，第二次计算直接使用这些字节。

```javascript
function hash256(data) {
    let h1 = standardHash('sha256', data);
    let h2 = standardHash('sha256', h1);
    return h2;
}

function hash160(data) {
    let h1 = standardHash('sha256', data);
    let h2 = standardHash('ripemd160', h1);
    return h2;
}
```

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.2、莱特币（LTC） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

莱特币在比特币基础上调整了出块节奏，面向较频繁的小额支付和转账。市场用“比特金，莱特银”形容两者的互补定位。它们是两条独立网络，在莱特币上支付不会自动替比特币主链处理待确认交易。

| 协议参数 | 比特币 | [**莱特币**](https://litecoin.com/what-is-litecoin) |
| --- | --- | --- |
| 目标平均出块间隔 | 约 10 分钟 | 约 2.5 分钟 |
| 供应上限 | 约 2,100 万枚 | 约 8,400 万枚 |

出块间隔是统计目标。单笔到账还取决于排队时间、交易是否被打包和收款方要求的确认数。早期强调的消费级硬件挖矿便利性也不能用来估算今天的挖矿效率。

莱特币在 2017 年先于比特币启用[**隔离见证（SegWit）**](https://litecoin.com/news/15-years-of-litecoin-15-milestones)。这一案例常被用来解释协议之间的技术借鉴，但每条链仍独立决定采用什么升级。

## <span id="jobs-toc-heading-7" data-jobs-toc="v2">三、稳定币的价格与兑付 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

“锚定一美元”表达价格目标。判断在市场承压时能否兑现，要先看维持价格的机制。

- **法币储备型**依赖发行人持有的储备、流动性管理和赎回渠道。
- **加密资产抵押型**还要看抵押率、价格数据来源和清算能否及时完成。
- **依靠供给调节的设计**要检验买盘消失、市场信心下降时，谁还愿意承接卖压。

具体到一个产品，先查持有人能否直接向发行人赎回，再看谁有权增发、冻结、限制地址或受理赎回。储备要核实金额、期限、流动性以及审计或鉴证的频率和范围。遇到跨链版本，还要确认实际发行人、托管人、跨链桥与退出通道。

### 3.1、<span id="usdt">泰达币（USD₮ 或 USDT）的网络和合约</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

USDT 是 2014 年推出的私人发行美元稳定币。**市场成交价、发行人披露的储备和持有人的赎回权**需要分别查证。赎回条件见[**发行条款**](https://tether.to/en/legal/)，储备信息见[财报和储备鉴证](#usdt-reports)。

同名 USDT 可以记在不同网络的账本上。先核对[**Tether 支持的网络及合约**](https://tether.to/en/supported-protocols/)，再确认接收方是否支持这个网络上的这个合约。第三方托管映射或跨链包装版本会增加额外的兑付环节。

| 网络标签 | 资产识别依据 | 使用边界 |
| --- | --- | --- |
| USDT-ERC20 | [**以太坊合约记录**](https://etherscan.io/address/0xdac17f958d2ee523a2206206994597c13d831ec7) | 还需确认接收平台是否支持以太坊上的该合约 |
| USDT-TRC20 | [**TRON 合约记录**](https://tronscan.org/#/contract/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/code) | 带宽和能量的消耗与平台提现费分开核算 |
| USDT-Omni | [**比特币 Omni 历史记录**](https://omniexplorer.info/asset/31) | 发行人已停止在该网络发行且不再承担赎回义务，仅供查历史 |

> TRON 上的 USDT 合约地址为 `TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t`，用于识别资产。个人收款要另查收款地址。以下早期截图仅用于识别历史界面，不能据此确定当前网络、地址或费用。

![早期 USDT 网络选择界面](./assets/image-20230815021959484.png)

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">3.2、ERC-20 和 TRC-20 规定了哪些接口 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**ERC-20**](https://eips.ethereum.org/EIPS/eip-20) 是以太坊上常用的同质化代币接口标准。ERC 取自 Ethereum Request for Comments，20 是标准编号。以太坊上的 USDT、LINK 和 UNI 都采用这类接口。[**TRC-20**](https://developers.tron.network/docs/trc20-protocol-interface) 在 TRON 虚拟机上提供类似接口，波场上的 USDT 就是一个实例。

| 想做什么 | 常见接口 | 读写边界 |
| --- | --- | --- |
| 查余额与总量 | `balanceOf`、`totalSupply` | 读取指定合约中的账户余额或总供应量 |
| 直接转账 | `transfer` | 调用者转出自己的代币 |
| 授权与代扣 | `approve`、`transferFrom` | 前者设置授权额度，后者由获授权方按额度转移代币 |

统一接口方便钱包和合约集成。具体合约仍可能设转账限制或暂停功能。比较同一时间、同一金额和到账条件下的成本时，以太坊看 Gas 用量与单价，[**TRON 资源模型**](https://developers.tron.network/docs/resource-model)要看带宽、能量和资源不足时的费用。托管平台还会规定提现费、最低额和确认数。仅凭接口名称无法判断哪条路径更快或更便宜。

### 3.3、<span id="usdt-reports">USDT 财报审计与储备鉴证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 以下两份公告都来自发行人。核对[网络和合约](#usdt)后，还要区分报告覆盖的主体、期间和具体项目。

| 证据 | 主体和期间 | 适合回答什么 |
| --- | --- | --- |
| [**2026-08-13 财报审计公告**](https://tether.io/news/tether-completes-the-largest-inaugural-financial-audit-in-history/) | KPMG 美国对 Tether International, S.A. de C.V. 截至 2025-12-31 的年度财务报表出具无保留意见 | 该主体该年度财报是否在重大方面按适用准则公允列报 |
| [**2026-10-30 储备鉴证公告**](https://tether.io/news/tether-generates-1-5-billion-in-q3-net-operating-profit-as-reserve-buffer-doubles-to-almost-8-billion/) | BDO 对截至 2026-09-30 的财务数据及储备报告开展鉴证 | 对应报告日披露了多少资产、负债及储备，报告覆盖哪些项目 |

查[**Tether 透明度页面**](https://tether.to/en/transparency/?tab=usdt)时，分别评估现金、短期国债、回购、贵金属和其他投资的流动性与风险。年度财报审计和时点储备鉴证都无法保证未来市场价格、挤兑时的变现速度或每个持有人的直接赎回资格。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">3.4、收到可疑 USDT 怎么办 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

“黑 U”是市场俗称。区块浏览器标记风险、平台暂停入账、发行人限制转移和司法冻结，分别由不同主体依据不同规则处理。交易量、平台认证、“老商家”身份或地址暂时没有风险标签，都不能替一笔款项的来源作担保。

- 留意项目方失联前后的异常资金流出、短期拉盘、保底承诺和突然提出的代收代付要求。
- 来源不明的低价 USDT 可能涉及欺诈或洗钱，收款账户也可能被冻结。警惕虚假成交截图和索要“解冻费”的人。
- 收到可疑资产后，不替陌生人中转。先查[当地规定](#regulation)，再按 [证据保存与申诉步骤](./10-交易排查与安全.md#suspicious)核实和处理。

## <span id="jobs-toc-heading-12" data-jobs-toc="v2">四、数字人民币与钱包权益 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

数字人民币（e-CNY / Digital RMB）是人民币的数字形态。中国较早开展了零售数字货币试点。识别持有人权利时，要查央行制度、运营机构、钱包类别和实名条件，单看技术架构难以判断。

[**中国银行公告**](https://www.boc.cn/ebanking/bi2/202512/t20251231_25636788.html)明确，自 **2026-01-01** 起，对开立在该行的数字人民币实名钱包余额按该行活期存款挂牌利率计付利息。比较早期数字现金定位与[**存款货币型安排**](https://xxzx.fujian.gov.cn/jjxx/szjj/202601/t20260119_7081899.htm)时，务必保留适用范围，不能把该行公告外推至所有钱包或其他稳定币。

移动支付、条件支付等功能走向日常使用，还要解决下面几类问题。

| 环节 | 需要核对的问题 |
| --- | --- |
| 基础设施与安全 | 硬件、软件和制度如何配套？建设周期、可靠性、网络安全和反欺诈投入由谁承担？ |
| 监管与隐私 | 银行和支付平台如何落实客户身份识别（KYC）与反洗钱要求？谁保存交易数据，保留多久，谁能调取？ |
| 系统协同与成本 | 商户受理、银行清算、第三方支付与数字钱包怎样互通？原有现金和银行卡业务改造后，成本与责任如何分配？ |
| 用户服务与信任 | 官方说明能否让用户找到开立、支付、挂失、恢复和争议处理渠道？持续使用率、商户接受度和差错处理结果如何？ |
| 跨境应用 | 跨境流通机制、国际金融体系中的角色和用户反馈仍需长期观察 |

## 五、<span id="tokenized-money">稳定币、代币化存款与现实世界资产（RWA）</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

国债、基金份额、存款和应收账款都可以用代币记录。判断持有人取得了哪些现实权利，要看登记和托管安排、破产隔离、适用司法辖区与投资者资格。

[**国际清算银行（BIS）2025 年年度经济报告第三章**](https://www.bis.org/publ/arpdf/ar2025e3.htm)从统一账本和货币金融基础设施的角度讨论代币化，也分析了稳定币在货币单一性、弹性和完整性方面的局限。一个实用的检验是，同样标着一元的两种资产，在需要付款时能否按面值互换，出现争议后向谁追索。

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">5.1、一笔数字绿色债券认购如何交收 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**香港金管局 2026-09-29 公告**](https://www.hkma.gov.hk/eng/news-and-media/press-releases/2026/09/20260929-6/)披露，第四批政府数字绿色债券总规模约合 **200 亿港元**。港元部分的一级发行交收在传统方式与代币化央行货币之外，增加了代币化存款选项。整批发行规模不能用来估算实际用代币化存款支付的金额。

| 业务对象 | 它代表什么 | 核对依据 |
| --- | --- | --- |
| 数字绿色债券 | 投资者买到的债权，包括按条款收取本息的权利 | 发行条款、登记及托管安排 |
| 代币化存款 | 可用于支付认购款的银行存款权益 | 开户银行、适用账户和转移限制 |
| 代币化央行货币 | 交收时可选的另一种结算资产 | 合资格参与方及基础设施规则 |
| 交收系统 | 记录证券和款项何时完成交付 | 结算规则与适用法律决定交收何时具备法律终局性 |

**券款对付（DvP）** 的关键是让交券与付款互为条件。举例来说，只有买方能交款、卖方能交券，两边才同时生效。这样可以降低一方已交付而另一方没有交付的本金风险。发行人今后能否付息，仍需独立评估。

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">5.2、央行调查和跨境结算试验 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**BIS 于 2026-12-18 公布的年度调查**](https://www.bis.org/publications/cpmi-brief-14-setting-foundation---results-2025-bis-survey-tokenisation--retail-central-bank-digital)覆盖 104 家央行。其中 82 家在 **2025 年**探索零售央行数字货币、代币化批发央行货币或两者。**79% 是参与探索的比例**，不能据此推断实际发行比例。相关工作正向金融机构间的批发结算扩展。

[**BIS 的 Project Agorá**](https://www.bis.org/project/agora)在共享平台上用代币化商业银行存款和央行准备金试验跨境多币种批发结算。2026 年 7 月，28 家金融机构及央行在受控环境中完成 17 种场景的实值测试，交易合计约 80 万瑞郎等值。参与资格、资金来源和法律安排与公众在开放网络上转移稳定币不同，原型测试也无法证明全球银行已经接通。

## 六、<span id="regulation">四地监管进度与适用范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 核对日期为 2026-12-20。查阅监管消息时，先分清制度生效、受理申请、取得牌照与产品上线，再确认经营主体、客户所在地和实际业务。

| 地区 | 已核实的进度 | 最容易误读的地方 |
| --- | --- | --- |
| 中国内地 | [**八部门银发〔2026〕42 号**](https://www.csrc.gov.cn/csrc/c100028/c7614318/content.shtml)于 2026-02-06 发布施行，[**原银发〔2021〕237 号**](https://www.pbc.gov.cn/tiaofasi/144941/3581332/4348658/index.html)同时废止。境内虚拟货币兑换、交易信息中介和定价、代币发行融资等相关业务一律严格禁止 | 境内现实世界资产代币化及相关中介、信息技术服务原则上禁止。例外须经业务主管部门依法依规同意，并依托特定金融基础设施。未经相关部门依法依规同意，境内外单位和个人不得在境外发行挂钩人民币的稳定币 |
| 中国香港 | [**稳定币发行人制度**](https://www.hkma.gov.hk/eng/key-functions/international-financial-centre/stablecoin-issuers/)于 2025-08-01 生效。[**持牌人名册**](https://www.hkma.gov.hk/eng/regulatory-resources/registers/register-of-licensed-stablecoin-issuers/)列示 Anchorpoint Financial 与汇丰的发牌日期均为 2026-04-10 | [**汇丰 RedCoin**](https://www.about.hsbc.com.hk/news-and-media/hsbc-redcoin-launches-today)于 2026-10-23 宣布在 PayMe 推出。发牌日期、产品上线日期和可用渠道应分开查 |
| 欧盟 | [**MiCA 第 2、143、149 条**](https://eur-lex.europa.eu/eli/reg/2023/1114/oj/eng)规定资产参考代币、电子货币代币相关第 III、IV 编自 2024-06-30 适用，主体条款自 2024-12-30 适用 | 合资格旧服务商过渡最迟至 2026-07-01，成员国可缩短或不采用。构成金融工具的资产另查证券等适用规则 |
| 美国 | [**GENIUS Act**](https://www.congress.gov/bill/119th-congress/senate-bill/1582) 于 2025-07-18 成法。[**美国货币监理署（OCC）最终规则**](https://occ.gov/news-issuances/bulletins/2026/bulletin-2026-50.html)列明法案与该规则于 **2027-01-18** 生效 | OCC 已于 [**2026-12-14 宣布受理申请及豁免请求**](https://www.occ.gov/news-issuances/news-releases/2026/nr-occ-2026-115.html)。受理不代表申请人已获牌，框架针对支付型稳定币 |

[**证监会公告〔2026〕1 号**](https://www.csrc.gov.cn/csrc/c101954/c7614288/content.shtml)另对以境内资产或相关权利的现金流为支持、在境外发行资产支持证券代币作出规定。实际控制基础资产的境内主体应在开展相关业务前向证监会备案，并履行其他适用程序。这项特定规定不能外推为境内普遍放开。

评估具体服务时，列清谁在经营、面向哪些客户、提供什么产品、资金与服务器在哪里、是否托管资产或兑换法币。由 AI 自动执行、把服务器设在境外或使用智能合约，都不能替代对主体和业务的判断。本文仅供技术和制度研究，不构成法律或投资意见。

## <span id="jobs-toc-heading-17" data-jobs-toc="v2">七、早期资料与延伸阅读 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<details>
<summary>展开查看历史术语和资产资料</summary>

以下资料便于追溯术语、早期网络界面和项目历史。核实发行、赎回及监管状态时，优先查阅正文列出的协议、发行人和监管机构文件。

- **项目网站** · [**比特币**](https://bitcoin.org/en/) · [**以太坊**](https://ethereum.org/zh/) · [**泰达币**](https://tether.to/) · [**狗狗币**](https://dogecoin.com/zh-cn/)
- **源码阅读** · [**Bitcoin Core**](https://github.com/bitcoin/bitcoin) · [**比特币源码研读**](https://github.com/chaors/Bitcoin_read)
- **百科索引** · [**比特币**](https://zh.wikipedia.org/wiki/%E6%AF%94%E7%89%B9%E5%B8%81) · [**莱特币**](https://zh.wikipedia.org/wiki/%E8%8E%B1%E7%89%B9%E5%B8%81) · [**泰达币**](https://zh.wikipedia.org/wiki/%E6%B3%B0%E8%BE%BE%E5%B8%81) · [**狗狗币**](https://zh.wikipedia.org/zh-hans/%E7%8B%97%E7%8B%97%E5%B8%81) · [**数字人民币**](https://zh.wikipedia.org/wiki/%E6%95%B0%E5%AD%97%E4%BA%BA%E6%B0%91%E5%B8%81)
- **早期市场用语** · [**传销币、主流币、山寨币和空气币**](https://m.163.com/dy/article/GL5CIF8Q0519UA0G.html?spss=adap_pc)
- **网络标签** · [**比特币入门系列第 23 期**](https://www.youtube.com/watch?v=8spgN7l7GJ0) · [**脚本之家对比 TRC-20 与 ERC-20**](https://m.jb51.net/blockchain/784143.html)
- **异常收款讨论** · [**资产划转个案报道**](https://www.defidaonews.com/media/6804030) · [**知乎关于“黑 U”的讨论**](https://zhuanlan.zhihu.com/p/565664059?utm_id=0)

</details>

---

[← 钱包与授权](./04-钱包与授权.md)　·　[区块链总览](./区块链.md#modules)　·　[以太坊扩容与跨链 →](./06-以太坊扩容与跨链.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
