---
title: "钱包与授权"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 150
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、谁保管密钥，谁能批准支出 - 1.1、收款地址与代币合约地址 - 1.2、自己验证、远端查询与平台托管 - 1.3、冷钱包、暖钱包与热钱包 - 1.4、观察钱包与浏览器插件 - 二、一份备份怎样管理多个地址 - 2.1、普通派生、硬化派生与观察权限 - 2.2、地址监控和找零 - 三、助记词、私钥与恢复范"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、谁保管密钥，谁能批准支出](#wallets)
  - [1.1、收款地址与代币合约地址](#jobs-toc-heading-3)
  - [1.2、自己验证、远端查询与平台托管](#jobs-toc-heading-4)
  - [1.3、冷钱包、暖钱包与热钱包](#jobs-toc-heading-5)
  - [1.4、观察钱包与浏览器插件](#jobs-toc-heading-6)
- [二、一份备份怎样管理多个地址](#hd-wallet)
  - [2.1、普通派生、硬化派生与观察权限](#jobs-toc-heading-8)
  - [2.2、地址监控和找零](#jobs-toc-heading-9)
- [三、助记词、私钥与恢复范围](#jobs-toc-heading-10)
  - [3.1、如何识别备份格式](#jobs-toc-heading-11)
  - [3.2、恢复后为什么看不到余额](#jobs-toc-heading-12)
- [四、BIP 钱包规范分别约定了什么](#jobs-toc-heading-13)
- [五、多签、门限签名与可编程账户](#smart-accounts)
  - [5.1、签名人能否独立审批](#jobs-toc-heading-15)
  - [5.2、钱包可以把哪些限制写进账户规则](#jobs-toc-heading-16)
- [六、代币与 NFT 授权](#token-approval)
- [七、延伸阅读](#jobs-toc-heading-18)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：152（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 04 · 共 10 篇

知道一个公开地址就能查账，发起支出还需要相应权限。把查账、恢复、签名和授权分开，就能看清一款钱包实际交给你哪些权力。

## 一、<span id="wallets">谁保管密钥，谁能批准支出</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先分开三个维度。谁保管密钥，谁验证链上状态，谁能批准支出？同一套钱包可以用硬件签名、经第三方节点查余额，再由多签合约验证。若要给 AI 开权限，先明确它只能观察、能拟单，还是能在限定条件下执行，参见[代理权限检查](./09-AI与区块链.md#agent-permissions)。

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、收款地址与代币合约地址 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

收款地址用于指定链上的接收目标，可能对应密钥、脚本或合约。知道一个公开地址可以查询相关记录。花费权限则取决于签名、脚本或账户规则。

合约地址用来定位代币的管理逻辑。在以太坊上接收 ERC-20 代币时，代币合约地址用于识别资产，收款地址用于指定余额归属。两者都是地址，作用完全不同。

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">1.2、自己验证、远端查询与平台托管 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- **全节点**。连接自有全节点的钱包可独立验证交易和区块。全节点可以在验证后修剪历史数据，参与验证本身没有普遍的自动奖励。
- **简化支付验证（SPV）**。传统 SPV 钱包用区块头和交易包含证明检查交易，依赖的安全假设与全节点不同。许多移动钱包直接查询远端服务，两者也要区分。网页登录无需也不应向网站提交原始私钥。
- **平台托管**。交易所可为用户分配充值地址，签名密钥由平台控制。用户能否提现还取决于平台账本和审批机制。

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">1.3、冷钱包、暖钱包与热钱包 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**冷钱包**](https://bitcoin.org/en/secure-your-wallet)强调密钥生成与签名环境隔离。联网端构造未签名交易，离线端独立核对收款地址、金额、费用及授权范围，签名后只把已签交易交回联网端广播。

硬件设备、纸质备份和完全离线签名是不同的保护手段。备份泄露、设备丢失、恶意授权或在看不懂的消息上签字仍会造成损失。不要为了日常付款把冷端助记词导入联网钱包。

“暖钱包”是一些托管服务对中间层的称呼。可能要求人工介入、延时或分级审批。要看密钥是否隔离、网络能否直接触发签名和每笔的额度上限。

热钱包在联网环境中可发起签名。软件应隔离密钥并校验调用权限。适合高频操作的账户可单设小额预算，避免把长期储备交给自动化程序。

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">1.4、观察钱包与浏览器插件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

观察钱包仅需地址、脚本描述或相应的扩展公钥。它可查余额和历史，也可准备未签名交易，签名交给独立设备完成。把私钥或助记词导入观察端会破坏原有的隔离。

浏览器插件钱包可以管理账户、发起转账和合约调用，也可以连接硬件签名器。看到插件界面还需核对它把密钥存在哪里，链上状态由哪个节点提供。

## 二、<span id="hd-wallet">一份备份怎样管理多个地址</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

比特币钱包把可支配的[未花费交易输出](./01-区块与共识.md#chain-basics)汇总成余额。这些输出可能分属许多地址。为不同收款使用不同地址，可以减少公开复用造成的关联。

分层确定性钱包（HD Wallet）从种子生成包含密钥与链码的扩展密钥，再按约定的路径派生子密钥。备份时要区分整棵树的恢复材料与某个子地址的单把私钥。把观察权限交给第三方也有隐私成本，对方可能关联一批收款地址。

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">2.1、普通派生、硬化派生与观察权限 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**BIP-32**](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki) 区分普通与硬化派生。普通索引范围是 0 到 2³¹ − 1。路径中的 `44'` 表示硬化索引。只有扩展公钥时，不能跨过硬化层级继续派生。

扩展私钥（`xprv`）可以派生普通和硬化分支。扩展公钥（`xpub`）只可继续派生普通子公钥。观察钱包能据此生成收款地址和查账，无法直接批准转账。

<details>
<summary>展开查看密钥树、观察分支与路径示例</summary>

从根节点开始，每个分支都有自己的索引。

```text
root
│
├─────────────┬─────────────┐
│             │             │
▼             ▼             ▼
k0            k1            k2 ...
│             │             │
├──┬──┐       ├──┬──┐       ├──┬──┐
│  │  │       │  │  │       │  │  │
▼  ▼  ▼       ▼  ▼  ▼       ▼  ▼  ▼
k0 k1 k2 ...  k0 k1 k2 ...  k0 k1 k2 ...
```

下面的普通派生分支可以单独交给观察钱包。

```text
xprv ────────> xpub
  │              │
  │              │
  │              │
  ▼              ▼
xprv-0 ──────> xpub-0

xpub
│
├───────┬───────┐
│       │       │
▼       ▼       ▼
xpub-0  xpub-1  xpub-2  ...
```

约定根节点写作 `m`。例如，`m/0/2` 先取索引 0，再从该分支取索引 2。

```text
m
│
├──────────────────────┐
│                      │
▼                      ▼
m/0                    m/1 ...
│                      │
├─────┬─────┐          ├─────┬─────┐
│     │     │          │     │     │
▼     ▼     ▼          ▼     ▼     ▼
m/0/0 m/0/1 m/0/2 ...  m/1/0 m/1/1 m/1/2 ...
```

</details>

备份根扩展私钥的同时要保护所有子账户的隐私。根备份泄露时，按整个钱包受影响处理。观察钱包只分发完成任务所需账户的扩展公钥，不向外部工具提供子私钥或助记词。

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">2.2、地址监控和找零 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

钱包通常只监控自己已使用的地址和一段尚未使用的地址。以 BIP-44 为例，外部收款路径形如 `m/44'/0'/0'/0/x`，实际扫描范围取决于钱包的地址发现策略，还要单独关注找零分支。

节点或索引器发现相关输出时记录它，后续输入引用并花费该输出时再扣除。

<details>
<summary>扩展阅读 · 布隆过滤器怎样预筛选记录</summary>

哈希表用于精确查询。内存有限并且可以接受预筛选误报时，可使用 Burton Howard Bloom 于 1970 年提出的布隆过滤器。把元素映射到位数组的多个位置并置位。

如果有相应位未设置，说明元素不在已正确插入的集合中。若相关位都设置了，仍可能误报，需要查原始数据。
标准布隆过滤器添加容易、删除困难，需根据预计元素总量和可接受的误报率选择大小。
类似方法还可用于垃圾邮件过滤与缓存查询。

</details>

## <span id="jobs-toc-heading-10" data-jobs-toc="v2">三、助记词、私钥与恢复范围 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **以下示例仅用于辨认格式。任何在文章、截图或对话中出现的密钥和助记词都应视为公开，切勿存入资产。**

- 普通单签钱包会从密钥对应的公钥和脚本规则得到收款地址，私钥用于签名。
- 单个私钥只能恢复相应的权限。多签、合约账户、托管平台和带找零地址的 HD 钱包都要按各自的恢复机制处理。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">3.1、如何识别备份格式 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

比特币私钥可以用 256 位二进制数表示。旧版主网钱包导出的 WIF 字符串常以 `5`、`K` 或 `L` 开头。使用 [**Base58**](https://zh.wikipedia.org/wiki/Base58) 编码时避开了容易混淆的 `0`、`O`、`I`、`l`，也省去了 `+`、`/`，便于人工录入和整串选择。

常见的 HD 钱包把随机熵和校验信息编码成助记词。恢复时，钱包根据助记词和可选口令生成种子，再按派生路径得到相应密钥。签名由密钥完成。

<details>
<summary>仅供辨认格式 · 公开示例，切勿使用</summary>

下面分别是旧笔记中的单个密钥和十二个词的排版示例。

```text
KwYHFL7WfhJPkfQkp1LsUwHvy1Pd9KynuxjjVDMZvRSV5D9VJq3v
```

```text
1、health   2、fine       3、profit       4、below
5、crowd    6、wish       7、task         8、gown
9、mind     10、surge     11、apple       12、max
```

</details>

### <span id="jobs-toc-heading-12" data-jobs-toc="v2">3.2、恢复后为什么看不到余额 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 一组助记词可以派生许多账户。泄露一组助记词可能影响多个网络和账户，远超泄露单一子地址的范围。
- 要恢复到原账户，须核对钱包标准、词序、附加口令、路径、脚本类型与账户索引。附加口令不同可能打开另一组有效但余额为空的账户。
- 如果提示词组无效，在可信离线环境按原始备份复核词序和词表。不要把真实词组提交给网页、聊天机器人、客服或在线修复工具。参见[**钱包防骗说明**](https://ethereum.org/security/scams/)。

- [**英文词库**](https://github.com/bitcoin/bips/blob/master/bip-0039/english.txt)
- [**简体中文词库**](https://github.com/bitcoin/bips/blob/master/bip-0039/chinese_simplified.txt)

- 单签密钥及全部备份遗失，且没有恢复机制时，相应资产往往无法再动用，链上供应量不会因此自动减少。
- 两条链即使采用相同签名算法，也要检查地址派生、实际控制人、合约部署和托管策略。同一私钥在多个网络复用会扩大泄露影响。具体处理见[错链 FAQ](./10-交易排查与安全.md#misdirected)。

## <span id="jobs-toc-heading-13" data-jobs-toc="v2">四、BIP 钱包规范分别约定了什么 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

比特币改进提案（BIP）用来讨论互操作标准、设计指南和协作流程。早期的 BIP-1 和 BIP-2 记录了提案流程的演变。标准类提案可以涉及交易验证，信息类提供说明，流程类讨论协作方式。

[**BIP 仓库**](https://github.com/bitcoin/bips)用于公开提案、评审和记录状态。提案获得编号、实现进入某个客户端、网络按新规则运行，是三个不同的里程碑。钱包规范还需核对各个钱包实际支持的版本。

> 恢复同一个钱包时，通常要同时核对助记词、密钥树和路径约定。

| 提案 | 主要用途 |
| --- | --- |
| BIP-11 | 多重签名输出 |
| [**BIP-32**](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki#extended-keys) | 规定扩展密钥和层级派生 |
| [**BIP-39**](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki) | 定义助记词与种子的转换 |
| [**BIP-44**](https://github.com/bitcoin/bips/blob/master/bip-0044.mediawiki) | 基于 BIP-32 和 BIP-43 定义多币种、多账户的路径层级 |
| BIP-152 | 致密区块中继，与备份格式分属不同领域 |

实现示例见 [**Bytom 的签名账户代码**](https://github.com/Bytom/bytom/blob/master/blockchain/signers/signers.go)。

## 五、<span id="smart-accounts">多签、门限签名与可编程账户</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">5.1、签名人能否独立审批 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

单签通常只要一把密钥即可批准。多签按预先约定的门限执行，例如 2/3 表示三位签名人中至少两位批准。以太坊等网络可以用智能合约执行这类策略，便于角色分离，并容忍个别人临时离线。

安全多方计算（MPC）允许多方按指定协议共同计算，限制各方能看到的输入。在门限签名钱包中，各参与方各自持有份额，满足门限时协作生成签名。链上可能只看到一个普通签名，无法仅凭这条记录确认背后有几人审批。

与合约多签比较，先问清份额由谁控制、丢一份能否恢复、服务商停运如何迁移，以及能否绕过审批。若多个份额都受同一个后台管理员控制，形式上拆分了密钥，实际控制权仍可能集中。

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">5.2、钱包可以把哪些限制写进账户规则 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

传统外部账户（EOA）通常靠一把私钥签署交易。直接发起普通交易还需要处理原生 Gas 费。可编程账户把下列策略放进可验证的账户逻辑，具体支持范围取决于钱包实现。

- 多签、社交恢复和限额。
- Passkey、硬件密钥和多因素验证。
- 批量操作与一次确认完成多步交易。
- 第三方代付 Gas，或使用指定代币支付手续费。
- Session Key，只给某个游戏或应用有限权限和有限期限。

| 机制 | 实际改变 | 授权后要检查什么 |
| --- | --- | --- |
| [**ERC-4337**](https://eips.ethereum.org/EIPS/eip-4337) | 用户提交 `UserOperation`，打包者 Bundler 将操作交给 EntryPoint 合约，可由 Paymaster 赞助费用 | 谁验证操作、谁代付、赞助何时失效、恢复人与升级权归谁 |
| [**EIP-7702**](https://eips.ethereum.org/EIPS/eip-7702) | 外部账户可以把执行逻辑委托给指定代码，委托跨交易保留，可以替换或清除 | 委托指向哪个实现、实现能做什么、能否升级、如何清除 |

两者可以组合。**即便后续执行回滚，已经处理的 7702 委托也可能仍在。** 点击一次“授权助手支付”后，应从链上检查实际委托。期限、额度与会话密钥要由钱包逻辑实现。[**清除账户委托**](https://ethereum.org/guides/how-to-check-and-remove-eip-7702-delegation/)后还得另查代币合约里的授权额度。

## 六、<span id="token-approval">代币与 NFT 授权</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**连接钱包、签名登录、给合约划款额度是三种不同操作。** 普通转账可以直接发出。若去中心化交易所需要从用户账户转入代币，才可能需要预先取得相应权限。

| 签署的内容 | 生效范围 |
| --- | --- |
| [**ERC-20**](https://eips.ethereum.org/EIPS/eip-20) 的 `approve(spender, amount)` | 指定代币合约中的可用额度。受权方可在约定范围内调用 `transferFrom` |
| [**ERC-721**](https://eips.ethereum.org/EIPS/eip-721) 的 `approve` | 指定的一枚非同质化代币（NFT） |
| ERC-721 或 [**ERC-1155**](https://eips.ethereum.org/EIPS/eip-1155) 的 `setApprovalForAll` | 该持有人在**这个合约内**的全部相关代币，范围可能包含将来收到的资产 |
| [**ERC-2612 Permit**](https://eips.ethereum.org/EIPS/eip-2612) | 签名可由他人提交来设置额度。提交截止时间限制签名何时可用，已设置的额度未必随之到期 |

断开网站连接后，链上授权仍可能存在。核对网络、代币合约、受权方和剩余额度，同时检查是否还留有可提交的签名。给 AI 的单次采购预算如果只写在提示词里，却给了执行合约无限额度，实际风险要按后者计算。

NFT 可以指向画作、音乐、视频或游戏物品。链上持有人、文件存储者、著作权人和能否用于模型训练是四个独立问题，参见[内容来源与许可](./09-AI与区块链.md#ai-proofs)。

可用[**授权查询工具**](https://revoke.cash/zh)辅助核对。撤销前先确认网络与受权方，撤销后再查一次实际额度。

## <span id="jobs-toc-heading-18" data-jobs-toc="v2">七、延伸阅读 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<details>
<summary>钱包、提案与开发资料</summary>

- [**investglass/热与暖与冷：哪个加密货币钱包适合我？**](https://www.investglass.com/zh/hot-vs-warm-vs-cold-which-crypto-wallet-is-right-for-me/)
- [**欧易官网**](https://www.okx.com/cn)
- [**IMToken官网**](https://token.im/)
- [**欧易官网/新手学院**](https://www.okx.com/cn/learn)
- [**权益证明**](https://zh.wikipedia.org/wiki/權益證明)
- [**小科普：助记词和私钥到底是什么?**](https://www.odaily.news/post/5140472)
- [**阿里云/开发者社区/Bytom BIP-32协议和BIP-44协议**](https://developer.aliyun.com/article/690942)
- [**bip协议是什么**](https://wiki.bsatoshi.com/part-ii/protocol_bip)
- [**巴比特/比特币Taproot升级终于要来了！一文了解它的过去、现在与未来**](https://www.8btc.com/article/6702629)

</details>

<details>
<summary>多方计算与钱包服务的早期对比</summary>

- [**MPC 钱包即服务 - Safeheron**](https://www.safeheron.com/zh-CN/mpc-wallet)
- [**钱包2.0时代：MPC钱包 vs 智能合约钱包**](https://www.binance.com/zh-CN/news/top/7248497)
- [**知乎/一文读懂MPC和智能合约钱包**](https://zhuanlan.zhihu.com/p/584460842)
- [**Foresight News/详解MPC 和智能合约钱包的优缺点与面临的挑战**](https://foresightnews.pro/article/detail/19288)
- [**如何比较MPC 钱包提供商: 5大方面 - Qredo**](https://www.qredo.com/zh-cn/blog/comparing-mpc-solutions)
- [**YouTube/MPC钱包原理和实战**](https://www.youtube.com/watch?v=Da9dhEK3vg0)
- [**Web3入口革命：為何MPC錢包比Metamask 等傳統錢包更安全**](https://www.blocktempo.com/why-mpc-wallet-safer-and-more-suitable-for-novices-than-traditional-wallets/)

</details>

---

[← 数字签名与证书](./03-数字签名与证书.md)　·　[区块链总览](./区块链.md#modules)　·　[数字资产与稳定币 →](./05-数字资产与稳定币.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
