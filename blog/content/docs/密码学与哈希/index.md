---
title: "密码学与哈希"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 870
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、先分清加密、签名和密钥协商 - 1.1、共享密钥和公私钥对 - 二、哈希与文件指纹 - 2.1、怎样核对下载的文件 - 2.2、同一摘要能唯一确定文件吗 - 2.3、怎样阅读早期算法资料 - 三、交易怎样关联到区块头 - 3.1、用四笔交易读懂 Merkle 树 - 3.2、区块哈希与前一区块 - 四、公"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、先分清加密、签名和密钥协商](#crypto-basics)
  - [1.1、共享密钥和公私钥对](#jobs-toc-heading-3)
- [二、哈希与文件指纹](#hash)
  - [2.1、怎样核对下载的文件](#jobs-toc-heading-5)
  - [2.2、同一摘要能唯一确定文件吗](#jobs-toc-heading-6)
  - [2.3、怎样阅读早期算法资料](#jobs-toc-heading-7)
- [三、交易怎样关联到区块头](#merkle-tree)
  - [3.1、用四笔交易读懂 Merkle 树](#jobs-toc-heading-9)
  - [3.2、区块哈希与前一区块](#jobs-toc-heading-10)
- [四、公钥密码的历史示例](#jobs-toc-heading-11)
  - [4.1、从数字游戏到 RSA](#jobs-toc-heading-12)
  - [4.2、椭圆曲线与密钥协商](#jobs-toc-heading-13)
  - [4.3、背包密码、ElGamal 与 Rabin](#jobs-toc-heading-14)
- [五、后量子标准与钱包迁移](#crypto-migration)
- [六、早期资料与延伸阅读](#jobs-toc-heading-16)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：269（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 02 · 共 10 篇

这部分保留早期学习资料和示意算例，便于理解术语。涉及钱包授权时，优先看[签名如何验证](./03-数字签名与证书.md#verify-signatures)与[账户权限](./04-钱包与授权.md#smart-accounts)。示例参数不用于生产系统。

## 一、<span id="crypto-basics">先分清加密、签名和密钥协商</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**先分清要保密、要验明签名，还是要协商密钥。** 公钥可以公开，私钥必须由持有者保护。钱包公开签名交易后，观察者通常能读到转账信息。需要保密的聊天记录和身份证明应另行保护。

- 加密场景由发送方用接收方的公钥保护信息，接收方用对应私钥解密。
- 签名场景由发送方用自己的私钥签名，接收方用发送方的公钥验签。两种场景中的密钥归属正好不同。
- 密钥协商让两端建立共享秘密。具体密钥能做什么，由算法和协议规定。

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、共享密钥和公私钥对 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

**通信双方共享秘密密钥。** 现代应用常用带认证的对称加密保护大批量数据。它的优势是效率高，工程难点在于安全分发、隔离和轮换密钥。DES、3DES 只作为历史例子。

公钥与私钥承担不同职责。对照[签名验证流程](./03-数字签名与证书.md#verify-signatures)，可以看到接收者需要的是绑定正确的公钥和原始消息。

<details>
<summary>早期笔记 · 数论术语和历史资料</summary>

质数是大于 1、只有 1 和自身两个正因数的整数。
大于 1 的整数都可以表示为质数的乘积。这里仅作传统教材的术语背景。

下面是早期教材常举的几类数学背景，现代标准另见[密码迁移](#crypto-migration)。

- 大素数分解问题类
- 离散对数问题类
- 椭圆曲线类。有时也把椭圆曲线类归为离散对数类

- [**哥德巴赫猜想**](https://baike.baidu.com/item/%E5%93%A5%E5%BE%B7%E5%B7%B4%E8%B5%AB%E7%8C%9C%E6%83%B3/72364)讨论大于 2 的偶数能否都写成两个素数之和。

- 陈景润在 1966 年证明了“1+2”，即任一充分大的偶数都可以表示成二个素数的和，或是一个素数和一个半素数的和。

- 早期教材归纳了四个研究方向。

| 研究途径 | 描述 |
| --- | :--- |
| **殆素数方向（a + b 问题）** | 殆素数是素因子个数不多的正整数。<br>若不能证明某偶数是两个素数之和，但可以证明其是两个殆素数之和，则为哥德巴赫猜想的近似形式，即“N = A + B”，其中 A 和 B 的素因子个数不超过 a 和 b。<br>例如：<br>1920年 布朗 → 9+9<br>1924年 拉特马赫 → 7+7<br>1932年 埃斯特曼 → 6+6<br>1937年 蕾西 → 5+7、4+9、3+15、2+366<br>1938年 布赫夕太勃 → 5+5<br>1940年 布赫夕太勃 → 4+4<br>1956年 王元 → 3+4，后续 3+3、2+3<br>1948年 瑞尼 → 1+c<br>1962年 潘承洞、巴尔巴恩 → 1+5，王元 → 1+4<br>1965年 布赫夕太勃、小维诺格拉多夫、朋比利 → 1+3<br>1966年 陈景润 → 1+2 |
| **例外集合法** | 定义 E(x)：小于 x 的所有哥德巴赫猜想“失败”的偶数个数。<br>目标：证明 E(x) = 1（即除了 2 都成立）<br>若能证明 E(x)/x → 0，则称“例外集合为零密度”，意味着几乎所有偶数都满足哥德巴赫猜想。<br>该思路由维诺格拉多夫三素数定理启发，1938年开始有成果。<br>华罗庚于1938年已完成概率意义下的严密证明。 |
| **小变量三素数定理** | 假如能证明“任一奇数为三个素数之和”中有一个素数非常小，则间接证明偶数为两个素数之和。<br>1959年 潘承洞 → 证明 θ = 1/4 成立（小素数不超过 N 的 1/4 次方）<br>1995年 展涛推进到 θ = 7/120，但仍未达 θ = 0（有界）。 |
| **哥德巴赫问题（几乎哥德巴赫）** | 林尼克 1953 年提出。<br>“存在某个固定 k，使任一大偶数为两个素数 + k 个 2 的幂之和。”<br>虽然不是完全的哥德巴赫猜想，但逼近度由 k 决定：k 越小越接近猜想。<br>1999年 廖明哲、王天泽等首次定出可接受的 k=54000<br>后续：李红泽、王天泽 → k=2000。Heath-Brown & Puchta → k=13（最优） |

</details>

## 二、<span id="hash">哈希与文件指纹</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把一份文件交给指定的哈希函数，可以得到一个摘要。同一份文件用同一种算法计算，结果一致。修改一个字节通常就会明显改变摘要。这个特性适合文件校验、索引、去重和数字签名。摘要本身不隐藏原文中的敏感信息。

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">2.1、怎样核对下载的文件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

先从可信的发布页取得算法名和预期摘要，再对下载的原文件计算摘要。结果不一致时，检查文件版本、下载完整性和来源。若两份摘要来自同一处不可信的页面，还要另行验证发布者签名。

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.2、同一摘要能唯一确定文件吗 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

不同输入可能产生相同的摘要，这称为碰撞。固定长度的摘要只有有限个可能值。选择算法与保存格式时，需要考虑使用场景、标准要求和存储成本。不能用文件指纹单独证明内容的作者或创作时间。

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">2.3、怎样阅读早期算法资料 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 查看旧系统的算法标识时，先分清版本与具体用途。

| 名称 | 在历史资料中的位置 |
| --- | --- |
| MD4、MD5 | 早期文件校验资料中常见，不用于新的数字签名设计 |
| SHA-0、SHA-1 | 早期散列标准及其后续版本，旧版通信协议资料中常见 |
| SHA-2 | 包括 SHA-224、SHA-256、SHA-384、SHA-512、SHA-512/224 和 SHA-512/256 |
| SHA-3 | 2015 年发布的另一系列散列标准 |

<details>
<summary>展开查看原笔记中的 SHA 函数对比图</summary>

![SHA函数对比](./assets/SHA函数对比.jpg)

</details>

## 三、<span id="merkle-tree">交易怎样关联到区块头</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">3.1、用四笔交易读懂 Merkle 树 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

以比特币为例，区块头中的 Merkle 根汇总了交易标识。验证者可以用一条分支核对某项记录是否包含在给定树中，减少传输量。验证区块本身和确认它属于哪条链，还需要其他检查。

假设区块里有四笔交易。用 `dhash` 表示这里的双重哈希，先计算叶子节点。

```text
a1 = dhash(tx1)
a2 = dhash(tx2)
a3 = dhash(tx3)
a4 = dhash(tx4)
```

依次把相邻两个摘要拼接后再计算摘要，得到 `b1` 和 `b2`。

```text
       ┌───────────────┐               ┌───────────────┐
       │b1=dhash(a1+a2)│               │b2=dhash(a3+a4)│
       └───────────────┘               └───────────────┘
               ▲                               ▲
       ┌───────┴───────┐               ┌───────┴───────┐
       │               │               │               │
┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│a1=dhash(tx1)│ │a2=dhash(tx2)│ │a3=dhash(tx3)│ │a4=dhash(tx4)│
└─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘
```

将 `b1` 和 `b2` 拼接后计算根摘要，就得到了要和区块头核对的值。

```text
                     ┌───────────────────┐
                     │merkle=dhash(b1+b2)│
                     └───────────────────┘
                               ▲
               ┌───────────────┴───────────────┐
               │                               │
       ┌───────────────┐               ┌───────────────┐
       │b1=dhash(a1+a2)│               │b2=dhash(a3+a4)│
       └───────────────┘               └───────────────┘
               ▲                               ▲
       ┌───────┴───────┐               ┌───────┴───────┐
       │               │               │               │
┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│a1=dhash(tx1)│ │a2=dhash(tx2)│ │a3=dhash(tx3)│ │a4=dhash(tx4)│
└─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘
```

<details>
<summary>如果只有三笔或五笔交易呢？</summary>

在这里使用的比特币树形规则中，如果某一层剩下奇数个节点且尚未得到根，就复制末尾节点进行配对。三笔交易时，复制 `a3`。

```text
                     ┌───────────────────┐
                     │merkle=dhash(b1+b2)│
                     └───────────────────┘
                               ▲
               ┌───────────────┴───────────────┐
               │                               │
       ┌───────────────┐               ┌───────────────┐
       │b1=dhash(a1+a2)│               │b2=dhash(a3+a3)│
       └───────────────┘               └───────────────┘
               ▲                               ▲
       ┌───────┴───────┐               ┌───────┴───────┐
       │               │               │               │
┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌ ─ ─ ─ ─ ─ ─ ┐
│a1=dhash(tx1)│ │a2=dhash(tx2)│ │a3=dhash(tx3)│
└─────────────┘ └─────────────┘ └─────────────┘ └ ─ ─ ─ ─ ─ ─ ┘
```

五笔交易时，先复制 `a5` 得到 `b3`，到上一层还需复制 `b3`。

```text
                  ┌─────────┐
                  │ merkle  │
                  └─────────┘
                       ▲
           ┌───────────┴───────────┐
           │                       │
         ┌───┐                   ┌───┐
         │c1 │                   │c2 │
         └───┘                   └───┘
           ▲                       ▲
     ┌─────┴─────┐           ┌─────┴─────┐
     │           │           │           │
   ┌───┐       ┌───┐       ┌───┐       ┌ ─ ┐
   │b1 │       │b2 │       │b3 │        b3
   └───┘       └───┘       └───┘       └ ─ ┘
     ▲           ▲           ▲
  ┌──┴──┐     ┌──┴──┐     ┌──┴──┐
  │     │     │     │     │     │
┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌ ─ ┐
│a1 │ │a2 │ │a3 │ │a4 │ │a5 │  a5
└───┘ └───┘ └───┘ └───┘ └───┘ └ ─ ┘
```

</details>

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">3.2、区块哈希与前一区块 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

交易内容或排列发生变化后，原来的根通常就无法通过核对。区块标识来自对区块头计算的哈希。每个区块头还包含指向前一区块的 `Prev Hash`，创世区块的该字段为全零。沿这些引用就能回溯历史。完整过程见[区块与共识](./01-区块与共识.md#chain-basics)。

## <span id="jobs-toc-heading-11" data-jobs-toc="v2">四、公钥密码的历史示例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 下列历史资料涉及公钥加密、密钥协商和签名等不同用途，供理解概念。 示例参数只为说明记号，不能用于生产系统。

### <span id="jobs-toc-heading-12" data-jobs-toc="v2">4.1、从数字游戏到 RSA <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<details>
<summary>早期算例 · 三位数游戏</summary>

看一个小时候经常在《趣味数学》这类书里的一个数学小魔术。

让对方任意想一个3位数，
并把这个数和91相乘，
然后告诉我积的最后三位数，
我就可以猜出对方想的是什么数字啦！

比如。
对方想的是123，那么对方就计算出123 ∗ 91等于11193，并把结果的末三位193告诉我。

看起来，这么做似乎损失了不少信息，让我没法反推出原来的数。不过，我仍然有办法：只需要把对方告诉我的结果再乘以11，乘积的末三位就是对方刚开始想的数了。

可以验证一下，193 ∗ 11 = 2123，末三位正是对方所想的秘密数字！

其实道理很简单，91乘以11等于1001，而任何一个三位数乘以1001后，末三位显然都不变（例如123乘以1001就等于123123）。

知道原理后，我们可以构造一个定义域和值域更大的加密解密系统。
比方说，任意一个数乘以400000001后，末8位都不变，而400000001 = 19801 ∗ 20201，于是你来乘以19801，我来乘以20201，又一个加密解密不对称的系统就构造好了。甚至可以构造得更大一些：4000000000000000000000000000001 = 1199481995446957 ∗ 3334772856269093，这样我们就成功构造了一个30位的加密系统。

这是一件非常酷的事情，任何人都可以按照我公布的方法加密一个数，但是只有我才知道怎么把所得的密文变回去。其安全性就建立在算乘积非常容易，但是要把4000000000000000000000000000001分解成后面两个数相乘，在没有计算机的时代几乎不可能成功！但如果仅仅按照上面的思路，如果对方知道原理，知道我要构造出带很多0的数，根据19801和8位算法这2个条件非常容易穷举出400000001这个目标值。要解决这个问题，真实世界就不是使用乘法了，比如RSA算法使用的是指数和取模运算，但本质上就是上面这套思想。

</details>

<details>
<summary>早期算例 · RSA 的记号与收发过程</summary>

假设有两个人，Alice 和 Bob，他们想要进行加密通信。他们可以使用非对称加密算法来保护他们的通信内容。
首先，Alice 需要生成一对公钥和私钥。她可以使用 RSA 算法来生成这对密钥。RSA 算法是一种非对称加密算法，它基于两个大质数的乘积难以分解的数学原理。
Alice 生成公钥和私钥的过程如下。
随机选择两个大质数 p 和 q 。
计算它们的乘积 n = p ∗ q。
计算欧拉函数 φ(n) = (p-1) ∗ (q-1)。
随机选择一个整数 e，使得 1 < e < φ(n)，且 e 与 φ(n) 互质。
计算e关于φ(n)的模反元素d，即满足ed ≡ 1 (mod φ(n))的整数d。
公钥为(n, e)，私钥为(n, d)。
现在，Alice 已经生成了公钥和私钥。她将公钥发送给 Bob ，以便 Bob 可以使用它来加密他的消息。
Bob 想要向Alice发送一条消息m。他可以使用 Alice 的公钥来加密这条消息。加密的过程如下。
将消息 m 转换为一个整数 M。
计算 C ≡ M^e (mod n)。
C 就是加密后的密文。
Bob 将密文C发送给 Alice。 Alice 可以使用她的私钥来解密这个密文。
解密的过程如下。
计算 M ≡ C^d (mod n)。
M 就是解密后的明文。
将 M 转换回原始的消息 m。
这样，Alice 和 Bob 就可以安全地进行加密通信了。由于只有 Alice 拥有私钥，所以只有她能够解密 Bob 发送的消息。这就保证了通信的机密性。

</details>

### <span id="jobs-toc-heading-13" data-jobs-toc="v2">4.2、椭圆曲线与密钥协商 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

椭圆曲线密码学（ECC）常见于数字签名和密钥协商。读实现资料时，要区分所用协议、密钥表示、签名格式以及设备的存储和带宽要求。

Diffie–Hellman（DH）让通信双方协商共享秘密。实际使用还要把协商过程与双方身份绑定，并由协议处理重放等风险。参见[证书与 TLS 握手](./03-数字签名与证书.md#verify-signatures)。

<details>
<summary>早期笔记 · DH 密钥协商示例</summary>

- 一种确保共享密钥 KEY 安全穿越不安全网络的方法。
- 它是 OAKLEY 的一个组成部分。
- 由 Whitfield Diffie 与 Martin Hellman 在1976年提出。
- 简而言之：可以如下定义离散对数：首先定义一个素数p的原根，为其各次幂产生从1 到 p-1 的所有整数根，也就是说，如果 a 是素数 p 的一个原根，那么数值 a mod p,a2 mod p,...,ap-1 mod p 是各不相同的整数，并且以某种排列方式组成了从1到 p-1 的所有整数。对于一个整数 b 和素数 p 的一个原根 a ，可以找到惟一的指数 i，使得 b = a^i mod p 其中0 ≤ i ≤ (p-1)指数i称为b的以a为基数的模p的离散对数或者指数。
- 基于原根的定义及性质，可以定义Diffie-Hellman密钥交换算法。该算法描述如下。
  - 有两个全局公开的参数，一个素数q和一个整数a，a是q的一个原根。
  - 假设用户A和B希望交换一个密钥，用户A选择一个作为私有密钥的随机数 XA(XA<q)，并计算公开密钥 YA = a^XA mod q。A对XA的值保密存放而使YA能被B公开获得。类似地，用户B选择一个私有的随机数XB<q，并计算公开密钥YB=a^XB mod q。B对XB的值保密存放而使YB能被A公开获得。
  - 用户A产生共享秘密密钥的计算方式是K = (YB)^XA mod q.同样，用户B产生共享秘密密钥的计算是K = (YA)^XB mod q。这两个计算产生相同的结果： K = (YB)^XA mod q = (a^XB mod q)^XA mod q = (a^XB)^XA mod q （根据取模运算规则得到） = a^(XBXA) mod q = (a^XA)^XB mod q = (a^XA mod q)^XB mod q = (YA)^XB mod q 因此相当于双方已经交换了一个相同的秘密密钥。
  - 因为XA和XB是保密的，一个敌对方可以利用的参数只有 q , a , YA 和 YB 。因而敌对方被迫取离散对数来确定密钥。例如，要获取用户B的秘密密钥，敌对方必须先计算 XB = inda , q(YB) 然后再使用用户B采用的同样方法计算其秘密密钥K。Diffie-Hellman 密钥交换算法的安全性依赖于这样一个事实:虽然计算以一个素数为模的指数相对容易，但计算离散对数却很困难。对于大的素数，计算出离散对数几乎是不可能的。
- 下面给出例子：密钥交换基于素数 q = 97 和 97 的一个原根 a = 5。A 和 B 分别选择私有密钥 XA = 36 和 XB = 58。每人计算其公开密钥 YA = 5^36 = 50 mod 97 YB = 5^58 = 44 mod 97 在他们相互获取了公开密钥之后，各自通过计算得到双方共享的秘密密钥如下:K = (YB)^XA mod 97 = 44^36 = 75 mod 97 K = (YA)^XB mod 97 = 50^58 = 75 mod 97 从|50,44|出发，攻击者要计算出75很不容易。
- 优势。
  - 仅当需要时才生成密钥，减小了将密钥存储很长一段时间而致使遭受攻击的机会。
  - 除对全局参数的约定外，密钥交换不需要事先存在的基础结构。
- 劣势。
  - 没有提供双方身份的任何信息。
  - 它是计算密集性的，因此容易遭受阻塞性攻击，即对手请求大量的密钥。受攻击者花费了相对多的计算资源来求解无用的幂系数而不是在做真正的工作。

</details>

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">4.3、背包密码、ElGamal 与 Rabin <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

背包密码保留为历史示例。公钥加密与消息签名的密钥用途见[加密、签名和密钥协商](#crypto-basics)。

<details>
<summary>早期笔记 · 背包加密示例</summary>

由 Ralph Merkle 和 Martin Hellman 在1978年提出

背包加密算法的加密过程如下。
选择一个超递增背包作为私钥，即满足 w1 < w2 < … < wn，且对于任意的 i，都有 wi = w1 + w2 + … + wi-1。
将明文转换为一个01序列，即将明文中的每个字符转换为其对应的二进制数，并将二进制数的每一位作为01序列的一个元素。
将01序列与超递增背包进行加密，即将01序列中的每个元素与超递增背包中的每个元素相乘，然后将它们的和作为密文。

背包加密算法的解密过程如下。
使用私钥中的逆元素计算出一个新的背包，即将私钥中的每个元素乘以其逆元素。
将密文进行解密，即将密文与新的背包进行点积运算，得到一个01序列。
将01序列转换为明文，即将01序列中的每8个元素组成一个字节，然后将字节转换为对应的字符。

背包加密算法的安全性基于超递增背包的困难性问题，即在已知超递增背包的情况下，求解其逆元素的问题是一个NP完全问题。

</details>

- [**维基百科/ElGamal加密算法**](https://zh.wikipedia.org/wiki/ElGamal%E5%8A%A0%E5%AF%86%E7%AE%97%E6%B3%95)
- [**RSA衍生算法—RABIN算法**](https://co5mos.github.io/2018/09/14/rsa-rabin/)
- [**CSDN/Rabin加密算法**](https://blog.csdn.net/qq_43698421/article/details/107452334)
- [**简书/RSA 衍生算法——Rabin 算法**](https://www.jianshu.com/p/c18ee34058ed)
- [**夏冰软件/简述Rabin加密算法**](https://www.jiamisoft.com/blog/28727-rabin.html)

## 五、<span id="crypto-migration">后量子标准与钱包迁移</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**NIST**](https://www.nist.gov/news-events/news/2024/08/announcing-approval-three-federal-information-processing-standards-fips) 在 2024 年发布首批三项后量子密码标准 `FIPS 203 / 204 / 205`。区块链目前大量依赖 ECDSA、Schnorr 等经典公钥算法，长期确实需要密码敏捷性和迁移方案。

评估迁移计划时，需要逐项核对以下条件。

- 哪些公钥已经在链上暴露。
- 新签名的公钥、签名和验证成本是否适合区块空间。
- 老地址怎样迁移，长期不动的资产由谁处理。
- 硬件钱包、合约账户、节点和交易所是否同时支持。
- 协议升级期间如何避免两套密码系统造成新的攻击面。

协议治理、钱包实现和老用户迁移需要协同安排。标准进度见 [**NIST Post-Quantum Cryptography**](https://csrc.nist.gov/projects/post-quantum-cryptography/)。

<details>
<summary>补充阅读 · 量子计算的硬件条件</summary>

经典计算机用比特表示信息。量子计算则要在读写过程中维持量子态，控制噪声和退相干。不同器件对实验环境的要求差别很大。

| 技术路线 | 需要关注的条件 |
| --- | --- |
| 超导量子比特 | 低温环境与微波控制 |
| 离子阱 | 真空环境、激光操控与读出 |
| 光量子比特 | 单光子、光路与探测器 |
| 拓扑量子比特 | 研究中的拓扑态与噪声控制 |

比较设备时，还要分别检查相干时间、读写保真度和纠错开销。

</details>

## <span id="jobs-toc-heading-16" data-jobs-toc="v2">六、早期资料与延伸阅读 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<details>
<summary>公钥、私钥与数字证书</summary>

- [**CSDN/公钥/私钥/数字签名/数字证书及 RSA加解密数学原理**](https://blog.csdn.net/wteruiycbqqvwt/article/details/106121134)
- [**稀土掘金/关于公钥与私钥的理解**](https://juejin.cn/post/6978872809388769287)
- [**博客园/公钥与私钥**](https://www.cnblogs.com/igoodful/p/9646095.html)
- [**RSA 算法介绍与演示**](https://www.quchao.net/RSA.html)
- [**知乎/理解公钥和私钥**](https://zhuanlan.zhihu.com/p/113522792)
- [**阿里云/什么是公钥和私钥？**](https://help.aliyun.com/document_detail/42216.html)
- [**理解公钥与私钥**](https://songlee24.github.io/2015/05/03/public-key-and-private-key/)
- [**华为云/公钥、私钥、数字证书的关系是什么？**](https://support.huaweicloud.com/intl/zh-cn/ccm_faq/ccm_01_0122.html)
- [**知乎/密码学浅谈（1）：非对称加密与 RSA 算法**](https://zhuanlan.zhihu.com/p/543705396)
- [**小菜学编程/非对称加密算法简介及编程实践**](https://fasionchan.com/network/cryptography/asymmetric-encryption/)
- [**稀土掘金/RSA 数学原理**](https://juejin.cn/post/6844903729397760013)
- [**腾讯云/开发者社区/公钥可以解密吗?**](https://cloud.tencent.com/developer/article/1415048)
- [**进入币圈必学干货！名词解释100条！**](https://zhuanlan.zhihu.com/p/465671414)

</details>

<details>
<summary>数论、椭圆曲线与密钥协商</summary>

- [**维基百科/哥德巴赫猜想**](https://zh.wikipedia.org/wiki/%E5%93%A5%E5%BE%B7%E5%B7%B4%E8%B5%AB%E7%8C%9C%E6%83%B3)
- [**维基百科/后量子密码学**](https://zh.wikipedia.org/wiki/%E5%90%8E%E9%87%8F%E5%AD%90%E5%AF%86%E7%A0%81%E5%AD%A6)
- [**百度百科/哥德巴赫猜想**](https://baike.baidu.com/item/%E5%93%A5%E5%BE%B7%E5%B7%B4%E8%B5%AB%E7%8C%9C%E6%83%B3/72364)
- [**陈景润研究的“1+1”是什么，他又是如何证明“1+2”的**](https://www.sohu.com/a/470304343_121116754)
- [**CSDN/ssh用私钥生成公钥**](https://blog.csdn.net/lxfHaHaHa/article/details/86619714)
- [**知乎/图文彻底搞懂非对称加密（公钥密钥）**](https://zhuanlan.zhihu.com/p/436455172)
- [**维基百科/椭圆函数**](https://zh.wikipedia.org/wiki/%E6%A9%A2%E5%9C%93%E5%87%BD%E6%95%B8)
- [**百度百科/椭圆函数**](https://baike.baidu.com/item/%E6%A4%AD%E5%9C%86%E5%87%BD%E6%95%B0/7529829)

</details>

<details>
<summary>哈希与文件完整性</summary>

- [**华为云/什么是Hash哈希算法**](https://www.huaweicloud.com/zhishi/bcs9.html)
- [**廖雪峰的官方网站/Hash哈希算法**](https://www.liaoxuefeng.com/wiki/1252599548343744/1304227729113121)
- [**MBA智库百科/Hash哈希算法**](https://wiki.mbalib.com/wiki/%E5%93%88%E5%B8%8C%E7%AE%97%E6%B3%95)
- [**CSDN/什么是hash？什么是Hash哈希碰撞？怎么处理Hash哈希碰撞？**](https://blog.csdn.net/YOUYOU0710/article/details/108761052)
- [**阮一峰的网络日志/Hash哈希碰撞与生日攻击**](https://www.ruanyifeng.com/blog/2018/09/hash-collision-and-birthday-attack.html)
- [**百度百科/彩虹表**](https://baike.baidu.com/item/%E5%BD%A9%E8%99%B9%E8%A1%A8/689313)
- [**简书/安全防护 — Hash算法与碰撞**](https://www.jianshu.com/p/9e9832006108)
- [**简书/iOS逆向一：数字签名&苹果应用双重签名原理&应用重签名**](https://www.jianshu.com/p/120abb45dfea)
- [**百度百科/SHA家族-密码散列函数家族**](https://baike.baidu.com/item/SHA%E5%AE%B6%E6%97%8F/9849595)
- [**维基百科/MD4**](https://zh.wikipedia.org/wiki/MD4)
- [**维基百科/MD5**](https://zh.wikipedia.org/wiki/MD5)

</details>

<details>
<summary>量子计算与硬件资料</summary>

- [**百度百科 / 量子计算**](https://baike.baidu.com/item/%E9%87%8F%E5%AD%90%E8%AE%A1%E7%AE%97/11035661)
- [**一种量子计算机（专利）**](https://patents.google.com/patent/CN106529681A/zh)
- [**维基百科 / 量子计算机**](https://zh.wikipedia.org/zh-my/%E9%87%8F%E5%AD%90%E8%AE%A1%E7%AE%97%E6%9C%BA)
- [**百度百科 / 量子计算机**](https://baike.baidu.com/item/%E9%87%8F%E5%AD%90%E8%AE%A1%E7%AE%97%E6%9C%BA/363335#3_1)
- [**微软官网 / 量子计算中的量子比特**](https://learn.microsoft.com/zh-cn/azure/quantum/concepts-the-qubit)

</details>

---

[← 区块与共识](./01-区块与共识.md)　·　[区块链总览](./区块链.md#modules)　·　[数字签名与证书 →](./03-数字签名与证书.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
