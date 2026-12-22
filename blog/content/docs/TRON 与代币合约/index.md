---
title: "TRON 与代币合约"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 800
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、TRON 网络与 TRX - 1.1、为什么转 TRX 和转 TRC-20 的费用不同 - 1.2、谁记录资产余额 - 二、TRON 账户与地址 - 2.1、谁能发起操作 - 2.2、同一个地址的两种写法 - 2.3、生成地址和激活账户 - 2.4、合约地址从哪里来 - 三、通证与合约设计 - 3.1、通"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、TRON 网络与 TRX](#jobs-toc-heading-2)
  - [1.1、为什么转 TRX 和转 TRC-20 的费用不同](#jobs-toc-heading-3)
  - [1.2、谁记录资产余额](#jobs-toc-heading-4)
- [二、TRON 账户与地址](#jobs-toc-heading-5)
  - [2.1、谁能发起操作](#jobs-toc-heading-6)
  - [2.2、同一个地址的两种写法](#jobs-toc-heading-7)
  - [2.3、生成地址和激活账户](#jobs-toc-heading-8)
  - [2.4、合约地址从哪里来](#jobs-toc-heading-9)
- [三、通证与合约设计](#jobs-toc-heading-10)
  - [3.1、通证代表什么](#jobs-toc-heading-11)
  - [3.2、从需求到测试](#jobs-toc-heading-12)
- [四、TRC-20 合约部署与验证的历史截图](#jobs-toc-heading-13)
  - [4.1、准备测试账户和合约](#jobs-toc-heading-14)
  - [4.2、编译和部署](#jobs-toc-heading-15)
  - [4.3、录入通证资料](#jobs-toc-heading-16)
  - [4.4、在钱包和浏览器中查看代币](#jobs-toc-heading-17)
  - [4.5、验证公开源码](#jobs-toc-heading-18)
- [五、超级代表的选举与运营](#jobs-toc-heading-19)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：162（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 08 · 共 10 篇

转出 TRX 和转出 TRC-20 代币，看起来只差一个币种，背后调用的规则和消耗的资源却不同。本文保留部署、查询和验证的早期截图，按阶段展开即可查看。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、TRON 网络与 TRX <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**TRON**](https://www.tron.network/trx/)（波场）是网络，TRX（波场币）是它的原生资产。早期 TRX 以 ERC-20 代币的形式发行在以太坊上。TRON 主网于 2018 年 5 月上线，原有代币随后迁移为主网 TRX。

TRON 采用委托权益证明（DPoS），由投票选出的 [**27 名超级代表**](https://developers.tron.network/docs/super-representatives)（Super Representatives，SR）轮流出块。作为对照，比特币采用工作量证明（PoW），以太坊采用权益证明（PoS）。

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、为什么转 TRX 和转 TRC-20 的费用不同 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

转 TRX 通常只需要记录交易。转 TRC-20 代币还要执行合约代码，费用估算需要多看一项计算资源。根据[**资源模型**](https://developers.tron.network/docs/resource-model)，可分开核对这三项。

| 资源 | 计量对象 | 主要来源和用途 |
| --- | --- | --- |
| 带宽（Bandwidth） | 交易占用的字节数 | 免费额度、质押或接受委托。普通 TRX 和 TRC-10 转账都会消耗带宽 |
| 能量（Energy） | 虚拟机执行智能合约的计算量 | 质押或接受委托。调用 TRC-20 合约转账时还要估算能量消耗 |
| 投票权（TRON Power） | 参与网络治理的权重 | 质押 TRX 后获得，用于投票选举超级代表 |

带宽或能量不足时，网络可能燃烧 TRX 来支付费用。估算时要看调用内容、账户可用资源和当前网络参数。账户里预留固定数量的 TRX 无法保证每次交易都成功。

[**Stake 2.0 解除质押**](https://developers.tron.network/docs/unstaking)后，资金要经过等待期才可取回。文档列出的主网等待期为 14 天，旧界面里的三天规则不适用。网络参数可以更改，接入时可查询 `wallet/getchainparameters` 返回的 `getUnfreezeDelayDays`。

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">1.2、谁记录资产余额 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 类别 | 谁管理余额 | 示例 |
| --- | --- | --- |
| 主网币（Mainnet Coin） | 区块链协议直接管理 | 以太坊的 ETH、比特币的 BTC、TRON 的 TRX |
| 代币（Token） | 宿主网络上的代币合约或专用发行机制管理 | TRON 的 TRC-10 由协议支持，TRC-20 通过智能合约实现 |

原笔记列举的主网币包括 [**ETH**](https://ethereum.org/zh/)、[**BTC**](https://bitcoin.org/en/)、[**ATOM**](https://cosmos.network/)、[**EOS**](https://eosnetwork.com/)、[**TRX**](https://tron.network/)、[**CKB**](https://nervos.org/)、[**BCH**](https://bitcoincash.org/)、[**LTC**](https://litecoin.org/)、[**KSM**](https://kusama.network/)、[**DOT**](https://polkadot.network/)、[**FIL**](https://filecoin.io/)、[**XTZ**](https://tezos.com/) 等。

钱包负责读取余额、构造交易和调用签名器。一个钱包可以支持多条链，某一代币也可以有专用钱包。要确认收款平台是否入账，还需查它支持的网络、资产和合约地址。

![主网与代币的关系，以及 USDT 在不同网络上的费用示意](./assets/c52564204f90600293bd1579edbbfe27fc470e25_2_690x388.png)

旧图把主网比作房东、代币比作房客，可以用来理解为什么同名 USDT 在不同网络上的费用不同。图里的 Omni 仅供回顾历史。发行人认可哪些合约、目标平台接受哪些网络，要分别查证，详见[发行网络核对](./05-数字资产与稳定币.md#usdt)。

不同网络可能使用不同的地址格式，也可能都接受同一个 `0x` 字符串。格式检查通过无法保证资产可以跨链到账。

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">二、TRON 账户与地址 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.1、谁能发起操作 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**TRON 账户文档**](https://developers.tron.network/docs/account)用地址标识账户。两类账户都能接收、持有和发送 TRX 或代币，也可以与其他合约交互。

| 账户类型 | 控制方式 | 典型操作 |
| --- | --- | --- |
| 普通账户（外部账户） | 默认由对应私钥签名。设置多签后，签名者与权重必须满足所选权限的门槛 | 个人钱包或托管平台发起转账、部署或调用合约、注册候选人和投票 |
| 合约账户 | 没有对应私钥，由部署的代码和访问规则控制 | 执行代币转账逻辑、维护业务状态、调用其他合约 |

查看一个账户时，TRX、TRC-10 等余额说明它持有什么资产，带宽与能量说明它还能用多少资源，权限配置则决定哪些签名可以授权交易。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">2.2、同一个地址的两种写法 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

TRON 外部账户采用与以太坊相同的 secp256k1 曲线和 ECDSA 签名算法。钱包随机生成 32 字节私钥，写成十六进制是 64 个字符，再由私钥导出公钥。

- **Hex**。对未压缩公钥的 64 字节坐标 `X || Y` 做 Keccak-256 哈希。若公钥以 `04` 开头且长 65 字节，先去掉该前缀。取哈希最后 20 字节，在前面加一个字节 `0x41`，得到 21 字节的 TRON 地址。相同公钥派生的以太坊地址与其后 20 字节一致。
- **Base58Check**。把这 21 字节按 Base58Check 编码，得到以 `T` 开头、长 34 个字符的地址。钱包、交易所与区块浏览器常用这种写法。

下面是 TronWeb 的交互记录。`>` 表示返回值，两次转换都在本地进行，不会转移资产。

```javascript
TronWeb.address.toHex("TNPeeaaFB7K9cmo4uQpcU32zGK8G1NYqeL")
> "418840E6C55B9ADA326D211D818C34A994AECED808"

TronWeb.address.fromHex("418840E6C55B9ADA326D211D818C34A994AECED808")
> "TNPeeaaFB7K9cmo4uQpcU32zGK8G1NYqeL"
```

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">2.3、生成地址和激活账户 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

命令行钱包 `wallet-cli`、TronWeb SDK 和钱包应用都可以在本地生成密钥与地址。网络要等到激活后才会建立对应账户，这时才能通过账户查询接口或区块浏览器查到。

> **以下旧例中的私钥已经公开，切勿向对应地址转入资产。** 真实私钥和助记词不得出现在日志、截图、源代码或 AI 对话中。

<details>
<summary>查看 wallet-cli 和 TronWeb 的离线生成示例，仅供识别输出格式</summary>

命令行钱包使用 `GenerateAddress`。

```text
wallet> GenerateAddress
{
    "address": "TU6JdEDQGPus64LTMksvnxF2cv4FQrXPCa",
    "privateKey": "b1ba1db577a36421924a87026cda27523851c6e88123d0a0a1def9a974376176"
}
```

TronWeb SDK 使用 `createAccount()`。

```text
TronWeb.createAccount()
> address:
{
    base58: "TDpBe64DqirkKWj6HWuR1pWgmnhw2wDacE"
    hex: "412A2B9F7641D0750C1E822D0E49EF765C8106524B"
    privateKey: "427139B43028A492E2705BCC9C64172392B8DB59F3BA1AEDAE41C88924960091"
    publicKey:"0404B604296010A55D40000B798EE8454ECCC1F8900E70B1ADF47C9887625D8BAE3866351A6FA0B5370623268410D33D345F63344121455849C9C28F9389ED9731"
}
```

</details>

常见的激活方式有三种。

- 已激活账户向新地址转入 TRX 或 TRC-10 代币。
- 已激活账户调用 Java-Tron 的 `wallet/createaccount` 接口构造交易，再签名并广播。
- 智能合约向新地址转入 TRX 或 TRC-10 代币，触发账户创建。

不同路径消耗的带宽、能量和额外费用可能不同。以目标网络当前参数为准，旧截图中的费用仅供参考。

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">2.4、合约地址从哪里来 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

通过部署交易创建合约时，TRON 根据交易 ID 和部署者地址计算合约账户地址。它也能写成 Hex 或 Base58Check，所以仅凭地址外观无法区分普通账户和合约账户。

```text
Base58: TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t
Hex: 41A614F803B6FD780986A42C78EC9C7F77E6DED13C
```

## <span id="jobs-toc-heading-10" data-jobs-toc="v2">三、通证与合约设计 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">3.1、通证代表什么 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

通证是记录在链上的凭证。网络共识确定记录顺序，合约或协议定义发行、转移和使用规则，账户持有人在权限范围内通过签名发起操作。通证可以用于支付、交易、价值储存、激励、治理、访问控制和权益登记。价格可能涨跌，链下权利还要看发行条款和法律关系。

| 观察角度 | 判断方法 | 例子 |
| --- | --- | --- |
| 同质通证（Fungible Token） | 同一合约内等量单位通常可互换 | ERC-20、TRC-20 标准下的代币，如 UNI、USDT |
| 非同质通证（NFT） | 在同一合约内用不同编号标识具体对象 | ERC-721、TRC-721 表示的艺术品凭证、游戏道具 |
| 声望或荣誉通证 | 记录信用、贡献或用户行为，未必允许交易 | DAO 的贡献积分和投票权重 |

前两行按能否互换来分，最后一行按用途来分。例如，社区可以用一枚不可转让的 NFT 记录成员荣誉。

### <span id="jobs-toc-heading-12" data-jobs-toc="v2">3.2、从需求到测试 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 环节 | 要回答的问题 |
| --- | --- |
| 目标与供给 | 谁使用、有什么用途、需要哪类资产？初始供应量、发行上限和后续供给机制如何确定？ |
| 团队与职责 | 谁开发、谁独立复核安全、谁管理权限、谁对外说明产品与风险？ |
| 网络选择 | 是自建类似比特币的独立网络，还是用以太坊、EOS、Stellar 等已有平台？在宿主网络发行普通代币可沿用其共识，无需自建挖矿算法 |
| 合约规则 | 确认名称、符号、精度、初始供应、增发、销毁、暂停、升级和管理员交接条件 |
| 验收 | 核对正常转账、越权增发被拒、暂停与恢复、总量守恒关系和管理员交接。AI 生成的合约同样需要独立测试和复核 |

例如，测试管理员交接时，除了验证新管理员能执行允许的操作，还要验证旧管理员失去原权限，并检查其他角色或升级入口是否还能绕过限制。

## <span id="jobs-toc-heading-13" data-jobs-toc="v2">四、TRC-20 合约部署与验证的历史截图 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 中国内地严禁代币发行融资等业务，先查[监管边界](./05-数字资产与稳定币.md#regulation)。部署合约、ICO、私募、空投、上市交易和宣传营销各有适用条件，技术部署不授予业务资格。下文仅用于理解早期工具之间的分工，旧版界面、费用、插件和编译参数均未按现行环境复测。实验仅限隔离测试网络和无价值测试资产，切勿导入真实助记词。

旧稿参考了 [**YouTube 发币教学（2021）**](https://www.youtube.com/watch?v=x2ZRyloHyG8)、[**TRC-20 代币教程**](https://cn.developers.Tron.network/docs/issuing-Trc20-tokens-tutorial)、[**波场转账的能量和带宽**](https://imtoken.fans/t/topic/38625)以及[**提币到钱包的示例**](https://imtoken.fans/t/topic/24171)。对照当前工具时，可查 [**TRON 开发文档**](https://developers.tron.network/docs/issuing-trc20-tokens-tutorial)。

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">4.1、准备测试账户和合约 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

旧例使用 [**TronLink 浏览器插件**](https://chrome.google.com/webstore/detail/Tronlink/ibnejdfjmmkpcnlpebklmnkoeoihofec)。先核对测试网络、部署账户、测试资产与资源预算，旧图中的固定储备金额仅代表当时的示例。

<details>
<summary>查看测试账户与代币参数（2 张图）</summary>

![旧版 TronLink 账户与资源](./assets/737f8d4-_1.png)

在 [**TRC-20 合约模板**](https://github.com/Tron-Developer-Hub/Trc20-Contract-Template/blob/main/Token.sol)的 `Token.sol` 中定义代币名称、符号、精度和发行量。

![Token.sol 中的代币参数](./assets/1bc4813-_1.png)

</details>

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">4.2、编译和部署 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

旧例在 [**TRONSCAN 合约编译器**](https://Tronscan.io/#/contracts/contract-compiler)中连接钱包、上传源码并编译。编译成功后才进入部署环节。部署交易需要签名并消耗资源，提交前要逐项核对网络、账户、构造参数、权限和费用上限，发现不符就取消。

<details>
<summary>查看连接钱包、上传代码与编译结果（5 张图）</summary>

先连接测试钱包，再上传合约源码。

![TRONSCAN 连接钱包](./assets/4c554f2-_1.png)

![上传合约代码](./assets/8122f8f-_1.png)

旧例选用编译器 `0.5.10`。核对编译选项后执行编译，最后一张图显示成功提示。

![旧例选择编译器版本](./assets/2ff3f2a-_1.png)

![编译合约](./assets/332b86d-_1.png)

![编译成功提示](./assets/ec4624c-_1.png)

</details>

<details>
<summary>查看主合约选择、部署签名与合约地址（4 张图）</summary>

此模板的主合约名为 `Token`。同一组源码可能生成多个编译产物，需要确认选中的是要部署的主合约。

![选择 Token 主合约](./assets/d49d23a-_1.png)

![确认部署设置](./assets/e504a86-_1.png)

![钱包请求部署签名](./assets/1a0c08f-_1.png)

部署成功后，记录所在网络与合约地址。后续录入、添加到钱包和源码验证都要用到它们。

![部署成功后返回合约地址](./assets/52fa591-_1.png)

</details>

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">4.3、录入通证资料 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**TRONSCAN 通证录入**](https://Tronscan.org/#/tokens/create/Type)为浏览器补充展示资料。合约已经在部署时创建，录入资料不会再发行一份代币。

<details>
<summary>查看选择通证类型、核对资料与签名（6 张图）</summary>

旧版流程要求使用部署者地址登录，选择 TRC-20 类型并确认。

![选择 TRC-20 通证类型](./assets/5f0ae94-4.png)

填写基本信息、合约信息和社交资料。`*` 表示必填，名称、符号和精度等应与合约一致。

![填写通证资料](./assets/038ac96-5.png)

进入下一步，复核通证信息。

![复核通证信息](./assets/2766356-6.png)

旧版提交页使用 Google 人机验证，显示 `I’m not a robot`。中国内地的网络环境可能影响这一步，旧教程提到的 VPN 仅是当时的访问背景。

![旧版人机验证与提交界面](./assets/134f15d-7.png)

提交后出现确认提示，随后由 TronLink 显示签名请求。核对请求内容与预期一致后，旧例完成签名并收到录入成功提示。

![确认通证信息与钱包签名请求](./assets/705c56e-8.png)

![通证资料录入成功](./assets/3806489-9.png)

</details>

### <span id="jobs-toc-heading-17" data-jobs-toc="v2">4.4、在钱包和浏览器中查看代币 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

TronLink 根据合约地址读取代币信息，TRONSCAN 还需要时间建立索引。旧图里的网络选项和等待时间只对应当时的环境。

<details>
<summary>查看钱包资产列表和浏览器合约主页（2 张图）</summary>

在资产管理页的「添加通证」输入框中填写部署得到的合约地址，核对匹配的代币并打开显示开关。之后可在测试钱包中检查余额和转账功能。

![TronLink 按合约地址添加通证](./assets/796de5d-1597732674429.jpg)

还可以用同一地址在 TRONSCAN 搜索合约主页。

![TRONSCAN 合约主页](./assets/8a6b22d-_1.png)

</details>

### <span id="jobs-toc-heading-18" data-jobs-toc="v2">4.5、验证公开源码 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**TRONSCAN 源码验证**](https://Tronscan.org/#/contracts/verify)用公开源码和指定编译参数重建编译结果，再与实际部署的合约比对。旧例参数仅供读图，其他部署需要使用各自的构建记录。

<details>
<summary>查看编译参数、文件上传与验证结果（3 张图）</summary>

| 字段 | 旧例填写内容 |
| --- | --- |
| 合约地址 | 部署成功时记录的地址 |
| 主合约名称 | `Token` |
| 编译器版本 | `0.5.10` |
| License | `None` |
| 启用优化 / Runs | `yes` / `0` |

![验证页的合约和编译设置](./assets/acce6ae-1.png)

上传合约文件，完成同样的人机验证，再选择「验证并发布」。

![上传合约文件并提交验证](./assets/654121d-2.png)

验证成功后跳转到合约详情页，显示验证结果。

![合约详情页的源码验证标记](./assets/41dcaf8-3.png)

</details>

**浏览器收录、钱包显示、源码匹配和独立审计回答四个不同的问题。** 即使源码匹配，也要核对实际部署地址，审查谁能增发、暂停、修改管理员和升级合约。

## <span id="jobs-toc-heading-19" data-jobs-toc="v2">五、超级代表的选举与运营 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 结合[**超级代表文档**](https://developers.tron.network/docs/super-representatives)和[**奖励计算规则**](https://developers.tron.network/docs/reward-calculation)，区分参选资格、得票排名、实际出块和收益分配。

| 阶段 | 需要做什么 | 怎样核对 |
| --- | --- | --- |
| 搭建节点 | 部署并同步 [**Java-Tron 节点**](https://github.com/tronprotocol/java-tron)，配置出块、签名密钥保护和故障切换 | 检查同步状态与备用节点切换能力 |
| 注册候选人 | 准备账户，按当期网络参数核算费用并提交候选人注册交易 | 查链上注册结果，仅提交宣传资料无法获得候选资格 |
| 争取选票 | 通过社区和媒体说明运营计划，公示佣金和奖励分配比例 | 依据 [**DPoS 机制**](https://developers.tron.network/docs/concensus)在维护周期核对排名，票数门槛随选举变化 |
| 参与出块 | 得票前 27 名轮流出块，持续监测节点掉线、同步延迟与漏块 | 分开记录得票变化和实际出块数，跟踪官方版本并验证兼容性后更新 |
| 管理收益 | 分别核算出块奖励、投票奖励、佣金和投票人所得 | 按协议与公示比例对账，用户燃烧的 TRX 不能全部计作出块者收入 |

---

[← DeFi 与交易平台](./07-DeFi与交易平台.md)　·　[区块链总览](./区块链.md#modules)　·　[AI 与区块链 →](./09-AI与区块链.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
