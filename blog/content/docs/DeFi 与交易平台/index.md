---
title: "DeFi 与交易平台"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 860
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、交易由谁记账 - 1.1、六种常见形态 - 二、DeFi 如何管理资金和风险 - 2.1、抵押借贷与清算 - 2.2、流动性池怎样报价 - 2.3、收益聚合器的钱从哪里来 - 2.4、保险与互助保障怎样赔付 - 三、从交易到结算的工程拆解 - 3.1、DEX 开发与测试 - 3.2、CEX 内部账本与链上"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、交易由谁记账](#jobs-toc-heading-2)
  - [1.1、六种常见形态](#jobs-toc-heading-3)
- [二、DeFi 如何管理资金和风险](#jobs-toc-heading-4)
  - [2.1、抵押借贷与清算](#jobs-toc-heading-5)
  - [2.2、流动性池怎样报价](#jobs-toc-heading-6)
  - [2.3、收益聚合器的钱从哪里来](#jobs-toc-heading-7)
  - [2.4、保险与互助保障怎样赔付](#jobs-toc-heading-8)
- [三、从交易到结算的工程拆解](#jobs-toc-heading-9)
  - [3.1、DEX 开发与测试](#jobs-toc-heading-10)
  - [3.2、CEX 内部账本与链上钱包](#jobs-toc-heading-11)
    - [3.2.1、账户、钱包与出入金](#jobs-toc-heading-12)
    - [3.2.2、订单、行情与交易界面](#jobs-toc-heading-13)
    - [3.2.3、风控、运营与审计](#jobs-toc-heading-14)
- [四、行情数据与平台沿革](#jobs-toc-heading-15)
  - [4.1、怎样读交易量排名](#jobs-toc-heading-16)
  - [4.2、六个平台的历史案例](#jobs-toc-heading-17)
  - [4.3、早期资料索引](#jobs-toc-heading-18)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：93（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 07 · 共 10 篇

一次兑换可以在平台内部撮合，也可以交给链上合约。沿资金流比较定价、清算、托管和提现，核对每一环由谁记账。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、交易由谁记账 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在中心化交易所（CEX）买入代币，平台通常先更新内部账本。用户提币时，平台才把资产转到指定的链上地址。在去中心化交易所（DEX，Decentralized Exchange）通过资金池换币，用户通常用钱包签名，合约执行兑换并更新链上余额。两边都显示“成交”，能查到的凭证却不同。

比较交易平台时，先拆开三个问题。**谁能动用资产？谁决定成交价格和顺序？最终余额记在哪里？** 托管、撮合、结算可以分开，采购白标软件又是另一项选择。

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、六种常见形态 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 表中品牌用于辨认历史案例。服务范围、经营状态和持牌主体会变化，经营许可、托管、反洗钱要求与用户所在地限制需单独核验，尤其注意[中国内地相关业务禁令](./05-数字资产与稳定币.md#regulation)。

| 形态与案例 | 资金和订单怎样处理 | 常见用途与代价 |
| --- | --- | --- |
| 中心化交易所（CEX）<br>Binance、OKX | 平台托管，内部撮合与记账 | 企业团队能集中优化交易速度和体验，也要承担托管、风控与合规责任 |
| 去中心化交易所（DEX）<br>Uniswap、PancakeSwap | 用户签名，链上结算，报价可来自链下 | 开发者和 DAO 可复核成交，仍要评估合约风险、滑点和访问限制 |
| 混合型交易所（Hybrid）<br>dYdX v3 | 可采用链下集中撮合、链上结算，托管方式另定 | 项目团队要处理撮合与结算之间的状态差异，系统更复杂 |
| 交易聚合器（Aggregator）<br>1inch、Matcha | 通常不托管，收集多方报价，把交易交给相应协议执行 | 钱包和聚合平台可以利用多个池子的流动性，底层成交规则由各协议决定 |
| 场外交易（OTC）<br>Huobi OTC、LocalBitcoins | 双方在场外议价，可引入第三方托管 | 中介机构曾用于大额交易和法币出入金，需防范欺诈和对手方违约 |
| 白标系统（White-label）<br>HollaEx、OpenDAX | 企业采购现成系统，CEX 或 DEX 架构决定托管与撮合方式 | 创业团队可缩短开发周期，定制空间有限，产品容易同质化 |

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">二、DeFi 如何管理资金和风险 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

**去中心化金融**（DeFi，Decentralized Finance）用智能合约执行借贷、兑换、流动性管理、合成资产、保险和预测市场等规则。用户可以从钱包直接交互，仍要核查前端、价格源、底层资产和治理权限。读协议时，沿着资金的去向找出谁保管本金、谁能改规则、谁支付收益、谁承担损失。

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">2.1、抵押借贷与清算 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

抵押借贷合约记录抵押品、债务、利息和清算规则。借款额度通常低于抵押品市值。**借款上限**决定开仓时能借多少，**清算阈值**用来判断已有头寸能否被清算。抵押品价格下降或债务利息累积，都可能提前触发清算。

以[**Aave 健康因子**](https://aave.com/help/borrowing/liquidations)为例。假设只有一种抵押品，清算阈值为 80%，债务为 600 美元，暂时忽略新增利息。

| 抵押品市值 | 健康因子怎么算 | 头寸状态 |
| ---: | --- | --- |
| 1,000 美元 | 1,000 × 0.8 ÷ 600 ≈ 1.33 | 高于 1 |
| 750 美元 | 750 × 0.8 ÷ 600 = 1 | 恰好在边界，少量新增利息就可能使它跌破 1 |
| 700 美元 | 700 × 0.8 ÷ 600 ≈ 0.93 | 低于 1，头寸可被清算 |

**风险提醒。** 在同一区块高度读取抵押余额、债务、价格源和阈值，由程序复算健康因子，再让 AI 解释变化。协议按实际执行时的状态决定能否清算，过期价格和延迟消息都会让提醒失效。

**历史案例。** 早期 MakerDAO 的抵押债仓（CDP，后称 Vault）允许用户抵押资产生成 DAI。DAI 以美元为价格目标，市价仍可能偏离。解锁全部抵押物须结清债务和适用费用。MKR 曾用于治理，不能把“归还 DAI 加 MKR”当成通用还款公式。

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.2、流动性池怎样报价 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

自动做市商（AMM）允许用户与资金池交易。假设池中各有 100 个 A 和 B，采用恒定乘积模型，暂不计手续费。交易者投入 10 个 A，能换回多少 B？

| 计算步骤 | 算式 | 结果 |
| --- | --- | --- |
| 交易前的储备乘积 | 100 × 100 | 10,000 |
| 投入 A 后，池中应保留的 B | 10,000 ÷ (100 + 10) | 约 90.91 个 B |
| 交易者实际收到的 B | 100 − 90.91 | 约 9.09 个 B |

交易量相对池子越大，对价格的影响越明显。流动性提供者还要把手续费收入计入总收益，再与一直持有原来两种资产的结果比较。

智能体代用户换币时，应由独立程序核查代币合约、交易路由、最低到账量和成交期限。链上可查成交结果，报价是否公平还要考虑[排序与 MEV](./06-以太坊扩容与跨链.md#mev)。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">2.3、收益聚合器的钱从哪里来 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

交易聚合器为一笔兑换寻找路径。收益聚合器则按策略把资金分配到借贷、交易等协议。以早期 yEarn Finance 为例，可以把收益分开看。

- **借贷利息**由借款人支付，取决于借款需求和利率。
- **交易手续费**由交易者支付，能分到多少取决于交易量和流动性份额。
- **代币激励**按项目规则发放。把它单列出来，才能判断激励结束后还有多少收入。

一笔存款可能同时经过聚合合约、策略合约和底层资金池。逐层检查谁能调整策略、底层协议出问题时损失怎样传导、资金紧张时能否退出。

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">2.4、保险与互助保障怎样赔付 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

链上保障协议可能承保黑客攻击或智能合约漏洞造成的资产损失。先读承保事件定义、除外责任和等待期，再看由谁判断赔付条件是否成立。部分条件可以由合约自行判断，另一些需要预言机提供数据或第三方裁定。

即使符合条款，实际可赔金额还取决于资金池的偿付能力。提供保障的一方也可能因赔付承担损失。

## <span id="jobs-toc-heading-9" data-jobs-toc="v2">三、从交易到结算的工程拆解 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">3.1、DEX 开发与测试 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

下面沿用早期 Uniswap 的测试场景。不同版本的合约结构与接口有差异，先固定网络和版本，再核对依赖。示例中的数量只用于验证测试网功能。

| 环节 | 工作内容 | 工具与核对点 |
| --- | --- | --- |
| 选择网络 | 复用 EVM 工具链时可选 Ethereum、BSC、Polygon 或 Arbitrum 的测试网络 | 涉及 TRON 时另查虚拟机、地址和工具兼容性 |
| 准备部署账户 | 创建独立测试地址，区分部署者与合约管理员 | [**MetaMask**](https://metamask.io/)、[**Trust Wallet**](https://trustwallet.com/) |
| 获取测试币 | 按网络领取测试 ETH 或 BNB | 核对水龙头支持的网络，旧例见 [**QuickNode**](https://faucet.quicknode.com/) |
| 准备 AMM 合约 | 以 Uniswap v2 为例，核对工厂合约 Factory、路由合约 Router 和包装资产 WETH | 可用 [**Remix**](https://remix.ethereum.org/)、[**Hardhat**](https://hardhat.org/) 或 [**Foundry**](https://getfoundry.sh/)。研究 v3 时按对应版本源码另核接口 |
| 接入交易界面 | 配置网络和本次部署的合约地址 | 参考基于 [**React**](https://react.dev/) 的 [**Uniswap Interface**](https://github.com/Uniswap/interface) |
| 添加初始流动性 | 通过钱包连接测试页面，为新交易对注入两种测试资产 | 旧例用 10 个模拟 USDT 和 0.1 个测试 ETH，初始比例会影响池内报价 |
| 验证交易 | 测试兑换、增加流动性和移除流动性 | 对照页面、钱包余额及链上回执，检查每步资产变化 |
| 部署测试页面 | 配置自定义域名和 HTTPS | [**Vercel**](https://vercel.com/)、[**Netlify**](https://www.netlify.com/) 或自有服务器上的 [**Nginx**](https://nginx.org/) |
| 核对公开地址 | 对照网络、代币合约和 Router 地址 | 官网、[**GitHub**](https://github.com/) 与社区公告（如 [**Telegram**](https://telegram.org/)）中的地址应一致 |
| 评估激励 | 单独模拟代币奖励、流动性激励和空投规则 | 可研究 SushiSwap 早期流动性挖矿逻辑或自设规则，观察补贴结束后的变化 |

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">3.2、CEX 内部账本与链上钱包 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

假设用户把资产充入交易所，随后买入另一种代币，最后提到自己的钱包。**充值**需要核对链上收款，**成交**需要核对内部账户，**提现**需要把已审批的出金指令和链上回执对应起来。只查一个热钱包的余额，无法还原每个用户在平台上的持仓。

#### <span id="jobs-toc-heading-12" data-jobs-toc="v2">3.2.1、账户、钱包与出入金 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 模块 | 主要职责 | 实现示例与检查点 |
| --- | --- | --- |
| 用户系统 | 注册、邮箱或手机登录、身份核验（KYC） | [**Node.js**](https://nodejs.org/)、[**Django**](https://www.djangoproject.com/) 或 [**Laravel**](https://laravel.com/) 配合 JWT，核验服务如 [**Sumsub**](https://sumsub.com/)、[**Jumio**](https://www.jumio.com/) |
| 资产钱包 | 管理地址、充值、提币与签名 | BitGo SDK 或自建多签。BTC、ETH、TRON、BSC 分别适配，冷热分离并限制热钱包余额 |
| 链上监听 | 跟踪充值与提币的链上状态 | EVM 旧例用 [**Web3.js**](https://web3js.readthedocs.io/) 或 [**ethers.js**](https://docs.ethers.org/) 配合 WebSocket。按网络分别解析 ERC-20、BEP-20、TRC-20 等转账事件 |
| 内部账户 | 按用户和资产记录余额与变动，和链上地址分开管理 | [**MySQL**](https://www.mysql.com/) 或 [**PostgreSQL**](https://www.postgresql.org/) 记账，[**Redis**](https://redis.io/) 辅助缓存。金额使用最小单位整数或 BigDecimal 等精确数值类型 |
| 提现审核 | 按规则自动或人工审批，向钱包发送出金指令 | 后台审批与多签配合，冷钱包出金保留人工复核 |

#### <span id="jobs-toc-heading-13" data-jobs-toc="v2">3.2.2、订单、行情与交易界面 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 模块 | 主要职责 | 实现示例与检查点 |
| --- | --- | --- |
| 交易系统 | 接收限价单、市价单与撤单请求，提供历史订单查询 | REST API 处理请求，WebSocket 推送订单状态 |
| 撮合引擎 | 维护订单簿，按规则匹配挂单并生成成交记录 | C++、[**Rust**](https://www.rust-lang.org/)、Go、[**Erlang**](https://www.erlang.org/) 或开源撮合内核（如 MatchingEngine），重点测并发与延迟 |
| 行情系统 | 生成盘口深度、K 线与逐笔成交数据 | 自研行情服务配合 [**TradingView**](https://www.tradingview.com/) 等图表工具，可接入 [**CoinMarketCap**](https://coinmarketcap.com/) 等外部行情 |
| 用户前端 | 展示分区行情、订单、资产和充值入口 | Vue 或 React 构建响应式界面，通过 REST 和 WebSocket 连接服务端 |

#### <span id="jobs-toc-heading-14" data-jobs-toc="v2">3.2.3、风控、运营与审计 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 模块 | 主要职责 | 实现示例与检查点 |
| --- | --- | --- |
| 资金风控 | 执行限额、黑名单和账户冻结，监测合约仓位的清算风险 | Redis、Lua 脚本和异步风控队列，保留人工干预入口 |
| 后台管理 | 管理用户、资产、币种、手续费及运营审核 | Vue Admin、Ant Design Pro，按权限分级处理审核与冻结 |
| 合规与审计 | 保存操作日志和反洗钱记录，追踪资金来源与去向 | 日志系统配合 MongoDB、Elasticsearch，关联内部流水与链上交易 |

## <span id="jobs-toc-heading-15" data-jobs-toc="v2">四、行情数据与平台沿革 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">4.1、怎样读交易量排名 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

**CoinMarketCap**（CMC）提供加密资产价格、市值、比特币市值占比和交易量等市场数据。旧笔记记载，2021 年 1 月该站覆盖 8,192 种加密资产。这是当时的统计快照。

早期 CMC 交易平台榜单分别列出现货、衍生品和去中心化交易所。遇到“单日交易量第一”的说法，先核对统计日期、市场类别和是否过滤虚假成交。交易量排名也无法说明资金托管是否安全。

### <span id="jobs-toc-heading-17" data-jobs-toc="v2">4.2、六个平台的历史案例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 平台 | 沿革 | 容易混淆的地方 |
| --- | --- | --- |
| [**Coinbase**](https://www.coinbase.com/)（比特币基地） | 2012 年成立，2021 年 4 月以 COIN 为代码在纳斯达克直接上市 | [**公司上市披露**](https://investor.coinbase.com/news/news-details/2021/Coinbase-Announces-Effectiveness-of-Registration-Statement-and-Anticipated-Listing-Date-of-its-Class-A-Common-Stock-on-the-Nasdaq-Global-Select-Market/default.aspx)与各地区的业务许可应分别核对 |
| [**Binance**](https://www.binance.com/zh-CN)（币安） | 赵长鹏等人于 2017 年创立，后因监管变化将业务迁出中国内地 | BNB 与 BUSD 发行机制不同。BUSD 曾使用币安品牌，原生发行方 [**Paxos Trust**](https://support.paxos.com/articles/9347469064-busd-overview-and-redemptions) 于 2023-02-21 停止新增发行 |
| [**Kraken**](https://www.kraken.com/) | Jesse Powell、Thanh Luu 等人于 2011 年在美国旧金山创立。Powell 曾就读于加州州立大学萨克拉门托分校 | 2014 年 Kraken 开始[**向彭博终端提供比特币行情**](https://blog.kraken.com/news/kraken-listed-on-bloomberg)。这项合作涉及市场数据，与公司股票上市无关 |
| [**Bitfinex**](https://www.bitfinex.com/) | 由注册于英属维尔京群岛的 iFinex Inc. 持有并运营 | 早期资料提到的香港办公地点与公司注册地是两个概念，须按具体运营主体核对 |
| [**Huobi**](https://www.huobi.com/)（火币） | 清华大学校友李林（Leon Li）于 2013 年在中国创立。Huobi Global 于 2023 年 9 月[**宣布更名为 HTX**](https://square.htx.com/huobi-rebrands-to-htx-at-token2049/) | 火币中国与海外交易平台的业务应分别核对 |
| [**OKX**](https://www.okx.com/cn)（欧易） | 旧品牌为 OKEx | 引用旧榜单时保留当时的品牌名、统计时间与市场口径 |

### <span id="jobs-toc-heading-18" data-jobs-toc="v2">4.3、早期资料索引 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<details>
<summary>展开查看平台沿革和人物资料</summary>

- 交易平台概念见维基百科[**加密货币交易所**](https://zh.m.wikipedia.org/zh-hans/%E5%8A%A0%E5%AF%86%E8%B2%A8%E5%B9%A3%E4%BA%A4%E6%98%93%E6%89%80)。
- 平台沿革可查维基百科的 [**Coinbase**](https://zh.wikipedia.org/wiki/Coinbase)、[**Binance**](https://en.wikipedia.org/wiki/Binance)、[**Kraken**](https://en.wikipedia.org/wiki/Kraken_(company))、[**Bitfinex**](https://zh.wikipedia.org/zh-hans/Bitfinex)、[**Huobi**](https://en.wikipedia.org/wiki/Huobi) 与 [**OKEx / OKX**](https://en.wikipedia.org/wiki/OKX) 条目。
- 人物资料见百度百科[**赵长鹏**](https://baike.baidu.com/item/%E8%B5%B5%E9%95%BF%E9%B9%8F/22378862)和[**李林**](https://baike.baidu.com/item/%E6%9D%8E%E6%9E%97/20480262)条目。

</details>

---

[← 以太坊扩容与跨链](./06-以太坊扩容与跨链.md)　·　[区块链总览](./区块链.md#modules)　·　[TRON 与代币合约 →](./08-TRON与代币合约.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
