---
title: "数字签名与证书"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 880
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、数字签名怎样验证 - 1.1、开发时把密钥放在哪里 - 二、证书怎样把公钥和身份联系起来 - 2.1、从 HTTP 到 HTTPS 的 TLS 握手 - 三、用 Apple 代码签名理解多层授权 - 3.1、查看证书签名请求 - 3.2、从开发证书核对公钥 - 3.3、检查 iOS 描述文件 - 四、延伸"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、数字签名怎样验证](#verify-signatures)
  - [1.1、开发时把密钥放在哪里](#jobs-toc-heading-3)
- [二、证书怎样把公钥和身份联系起来](#jobs-toc-heading-4)
  - [2.1、从 HTTP 到 HTTPS 的 TLS 握手](#jobs-toc-heading-5)
- [三、用 Apple 代码签名理解多层授权](#jobs-toc-heading-6)
  - [3.1、查看证书签名请求](#jobs-toc-heading-7)
  - [3.2、从开发证书核对公钥](#jobs-toc-heading-8)
  - [3.3、检查 iOS 描述文件](#jobs-toc-heading-9)
- [四、延伸阅读](#jobs-toc-heading-10)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：154（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> [区块链](./区块链.md)　/　专题 03 · 共 10 篇

从一张订单出发，先核对签名覆盖了哪些字段，再看浏览器和手机怎样验证签名者的身份。Apple 开发证书部分保留了历史命令与输出。

## 一、<span id="verify-signatures">数字签名怎样验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设 A 要授权一笔订单，B 要验证这确实是 A 所控制的密钥签出的消息。先约定消息 M 的字段和编码，例如订单号、网络、资产、收款人、金额、有效期和防重放序号。

```mermaid
sequenceDiagram
    participant A as A 的签名器
    participant B as B 的验证服务
    A->>A: 核对实际字段，用 A 的私钥签署 M
    A->>B: 消息 M 与签名
    B->>B: 使用已绑定到 A 的公钥验证 M 与签名
    alt 签名有效且业务条件满足
        B->>B: 原子记录序号与订单，进入执行队列
    else 签名无效、过期或重复
        B->>B: 拒绝新执行，重复请求按订单查询
    end
```

[**数字签名标准**](https://csrc.nist.gov/pubs/fips/186-5/final)关注消息完整性和签名者认证。任何人都能拿 B 的公钥加密一段话发给 B，所以 B 能解密这件事无法证明发件人是 A。验签通过也只覆盖真正签进去的字段，钱包页面上额外展示的商品描述未必在内。

钱包还要确认公钥或合约账户与授权人的绑定关系。使用智能账户时，验证逻辑也可能由合约规定。再看[AI 代理的授权](./09-AI与区块链.md#agent-budget)，就知道为什么签名有效的请求仍可能被拒绝。

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、开发时把密钥放在哪里 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 服务端业务密钥应留在受控签名环境。客户端可以保存公钥或证书，也可以在本机安全硬件中管理自己的私钥。不要把全体用户共用的秘密写进安装包。
- 密钥 ID 用于定位已授权的密钥和版本。服务端仍需验证调用方、用途和权限。把任意密钥 ID 交给客户端选择会扩大权限范围。

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">二、证书怎样把公钥和身份联系起来 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在 Web 公钥基础设施中，证书颁发机构（CA）对包含域名、公钥、有效期等信息的证书签名。浏览器从本地信任根出发验证证书链，同时检查域名和有效期。服务器还需要在握手中证明自己持有对应私钥。

安装额外的根证书会改变信任范围。即使连接通过了验证，也不能据此认定网站展示的代币合约、收款人或投资项目可信。

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">2.1、从 HTTP 到 HTTPS 的 TLS 握手 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

以[**TLS 1.3**](https://www.rfc-editor.org/rfc/rfc8446.html)的常见证书握手为例，双方通过临时密钥协商建立共享秘密，服务器用证书和签名证明身份，随后用派生出的对称密钥保护应用数据。访问付款接口时，TLS 保护传输，订单签名表达授权，两者各有用途。

## <span id="jobs-toc-heading-6" data-jobs-toc="v2">三、用 Apple 代码签名理解多层授权 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**Apple 代码签名和描述文件**](https://developer.apple.com/documentation/technotes/tn3125-inside-code-signing-provisioning-profiles)也适合用来理解多层授权。以开发设备安装为例，系统会检查应用的签名、描述文件及其允许的证书、设备与权限。

开发者签署应用，Apple 签署证书和描述文件。各方签的对象不同。链上多签则按一个账户策略批准同一项操作，例如三名持有人中任意两人批准即可执行。分散保管签名设备、预演一人失联时如何恢复，才有实际意义。

> 以早期 iOS 开发签名为例，可以把这条验证链拆成三份材料。

| 材料 | 谁签名 | 核对什么 |
| --- | --- | --- |
| 申请请求（CSR） | 申请者 | 申请信息、公钥与请求签名 |
| 开发证书和描述文件 | Apple 的相应签发机构 | 开发者身份、可用证书、应用标识和授权范围 |
| 应用程序 | 开发者 | 签名是否有效，权限是否在允许范围内 |

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">3.1、查看证书签名请求 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

CSR（Certificate Signing Request）包含申请者信息、公钥和申请者对请求的签名。私钥留在生成请求的一端。签发方还要按自身策略核对申请资格，再决定是否签发证书。

下面用 `openssl` 查看请求结构。示例末尾的 `sha256WithRSAEncryption` 标识请求所用的签名算法。

```bash
openssl asn1parse -i -in CertificateSigningRequest.certSigningRequest
```

<details>
<summary>展开查看 CSR 的 ASN.1 解析结果</summary>

```text
    0:d=0  hl=4 l= 638 cons: SEQUENCE
    4:d=1  hl=4 l= 358 cons:  SEQUENCE
    8:d=2  hl=2 l=   1 prim:   INTEGER           :00
   11:d=2  hl=2 l=  57 cons:   SEQUENCE
   13:d=3  hl=2 l=  22 cons:    SET
   15:d=4  hl=2 l=  20 cons:     SEQUENCE
   17:d=5  hl=2 l=   9 prim:      OBJECT            :emailAddress
   28:d=5  hl=2 l=   7 prim:      IA5STRING         :xxx.com
   37:d=3  hl=2 l=  18 cons:    SET
   39:d=4  hl=2 l=  16 cons:     SEQUENCE
   41:d=5  hl=2 l=   3 prim:      OBJECT            :commonName
   46:d=5  hl=2 l=   9 prim:      UTF8STRING        :宋XX
   57:d=3  hl=2 l=  11 cons:    SET
   59:d=4  hl=2 l=   9 cons:     SEQUENCE
   61:d=5  hl=2 l=   3 prim:      OBJECT            :countryName
   66:d=5  hl=2 l=   2 prim:      PRINTABLESTRING   :CN
   70:d=2  hl=4 l= 290 cons:   SEQUENCE
   74:d=3  hl=2 l=  13 cons:    SEQUENCE
   76:d=4  hl=2 l=   9 prim:     OBJECT            :rsaEncryption
   87:d=4  hl=2 l=   0 prim:     NULL
   89:d=3  hl=4 l= 271 prim:    BIT STRING
  364:d=2  hl=2 l=   0 cons:   cont [ 0 ]
  366:d=1  hl=2 l=  13 cons:  SEQUENCE
  368:d=2  hl=2 l=   9 prim:   OBJECT            :sha256WithRSAEncryption
  379:d=2  hl=2 l=   0 prim:   NULL
  381:d=1  hl=4 l= 257 prim:  BIT STRING
```

</details>

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">3.2、从开发证书核对公钥 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

开发者通过 Member Center 提交申请，签发方核对开发者账号与公钥后签发证书。以下命令以旧版证书文件为例。

```bash
openssl x509 -inform der -in ios_development.cer -noout -text
```

<details>
<summary>展开查看开发证书的完整输出</summary>

```text
Certificate:
    Data:
        Version: 3 (0x2)
        Serial Number: 8261114673414944075 (0x72a56006b5aa354b)
    Signature Algorithm: sha256WithRSAEncryption
        Issuer: C=US, O=Apple Inc., OU=Apple Worldwide Developer Relations, CN=Apple Worldwide Developer Relations Certification Authority
        Validity
            Not Before: Jun 15 06:59:13 2020 GMT
            Not After : Jun 15 06:59:13 2021 GMT
        Subject: UID=H34NZV9396, CN=iPhone Developer: shen dongqu (J4NH894YDN), OU=X8H9B4P8L2, O=ZhongChu NanJing ZhiHuiWuLiu KeJi CO.LTD, C=CN
        Subject Public Key Info:
            Public Key Algorithm: rsaEncryption
                Public-Key: (2048 bit)
                Modulus:
                    00:cd:58:f1:21:b2:82:95:e6:7a:4c:72:70:9d:06:
                    12:97:ed:a0:5c:d2:43:e0:f8:96:33:34:ef:a2:62:
                    6e:59:fc:e3:b0:08:5b:0b:9c:d6:4b:37:1e:22:46:
                    32:71:67:b4:ca:14:4a:94:a6:4f:46:b7:b6:f8:bd:
                    e6:8e:f9:f6:a5:0a:9a:24:7f:0d:71:d0:c7:c4:19:
                    be:f9:a4:de:42:1f:22:e2:17:ed:3c:13:00:9c:62:
                    d5:ea:6d:86:9d:6c:6c:90:ae:ea:55:24:f0:00:08:
                    ed:17:cd:d3:cf:40:6d:a7:11:22:c3:cc:24:e0:4a:
                    70:9a:36:8b:ea:f4:e0:42:4c:68:28:69:b0:fa:9b:
                    58:59:ae:58:c3:c2:25:2a:07:ac:c2:ad:53:55:f9:
                    3b:fe:ac:7d:9b:cf:e2:15:ff:c9:e7:eb:ec:27:9a:
                    e3:e9:34:47:d3:1f:68:92:28:14:26:68:0c:13:34:
                    53:ce:a3:03:a8:db:af:2b:3e:2f:45:59:73:6b:42:
                    23:f2:db:81:b3:e4:11:56:3f:2a:db:96:5e:a1:83:
                    32:75:b5:c9:be:1f:bb:9f:49:62:af:63:c8:11:f7:
                    a2:ae:a6:25:2e:69:c5:ff:73:6c:20:da:62:de:0a:
                    27:0d:24:af:da:30:37:ad:d1:7f:97:5a:06:4a:23:
                    fa:53
                Exponent: 65537 (0x10001)
        X509v3 extensions:
            X509v3 Basic Constraints: critical
                CA:FALSE
            X509v3 Authority Key Identifier:
                keyid:88:27:17:09:A9:B6:18:60:8B:EC:EB:BA:F6:47:59:C5:52:54:A3:B7

            Authority Information Access:
                OCSP - URI:http://ocsp.apple.com/ocsp03-wwdr01

            X509v3 Certificate Policies:
                Policy: 1.2.840.113635.100.5.1
                  User Notice:
                    Explicit Text: Reliance on this certificate by any party assumes acceptance of the then applicable standard terms and conditions of use, certificate policy and certification practice statements.
                  CPS: http://www.apple.com/certificateauthority/

            X509v3 Extended Key Usage: critical
                Code Signing
            X509v3 Subject Key Identifier:
                5C:FF:A1:74:3A:8C:64:9B:38:35:7A:D4:14:53:6E:05:F2:00:1A:55
            X509v3 Key Usage: critical
                Digital Signature
            1.2.840.113635.100.6.1.2: critical
                ..
    Signature Algorithm: sha256WithRSAEncryption
         79:99:29:82:ed:80:3b:5a:6f:f6:5f:53:d0:7b:79:29:0f:46:
         40:a2:e4:c8:3f:f5:c9:09:0b:7a:ec:f9:be:9e:50:6a:fa:83:
         9e:c0:78:74:77:eb:6d:7b:21:df:ca:36:91:79:9a:71:0e:bb:
         a6:41:fb:0a:71:58:b4:b7:b4:f5:00:a0:bb:ca:60:ef:4d:56:
         82:53:ce:38:8d:55:37:ec:65:b1:13:bd:2d:5c:5c:e9:59:65:
         58:d0:c7:bf:be:84:99:31:77:32:80:a2:57:e1:f4:54:46:7e:
         ad:f2:46:fe:6c:ed:d9:9f:e0:50:b8:91:a1:14:e2:48:dd:2f:
         37:80:02:93:db:93:50:27:07:c7:83:ae:b6:5b:4d:ab:dd:41:
         e4:bd:80:21:30:c1:c4:f8:bf:41:f3:e6:0f:5d:6a:39:56:cd:
         0a:d4:ab:27:d3:0f:ae:97:d1:a1:a4:b3:c7:8a:3b:d8:6a:28:
         49:92:76:6f:4c:06:75:96:73:4d:24:bf:50:65:31:80:73:08:
         dd:87:74:6e:b9:9e:e2:0a:0f:25:37:a5:4e:72:4a:e5:c6:93:
         9a:36:8c:ac:a6:1e:1f:74:58:e7:20:5b:1f:e5:31:6c:96:34:
         d8:50:b9:b3:92:72:1a:57:9a:e6:c3:dc:3c:c2:f9:53:27:90:
         2b:2b:60:39
```

</details>

在输出中，`Subject` 是证书主体，`Subject Public Key Info` 是主体公钥，`Signature Algorithm` 标识签名算法。证书签发者的公钥要沿证书链查找。

钥匙串可以把导入的证书与本机已有的配对私钥关联起来。只有证书无法完成应用签名。导出的 `.p12` 文件可能含有私钥，应按敏感材料管理。

### <span id="jobs-toc-heading-9" data-jobs-toc="v2">3.3、检查 iOS 描述文件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

开发或 Ad Hoc 分发还要核对应用标识、允许签名的证书、设备 UDID 和有效期。推送、App Groups、Keychain Sharing 等能力也要看授权范围。

```bash
security cms -D -I embedded.mobileprovision
```

Apple 签发的描述文件受签名保护。需要变更设备或权限时，应重新取得相应描述文件。旧笔记提到 iTunes 和第三方 UDID 查询页（`http://fir.im/udid`），仅作历史记录，设备配额以具体开发计划为准。

## <span id="jobs-toc-heading-10" data-jobs-toc="v2">四、延伸阅读 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [**维基百科/数字签名**](https://zh.wikipedia.org/wiki/%E6%95%B8%E4%BD%8D%E7%B0%BD%E7%AB%A0)
- [**百度百科/数字签名**](https://baike.baidu.com/item/%E6%95%B0%E5%AD%97%E7%AD%BE%E5%90%8D/212550)
- [**阮一峰的网络日志/数字签名是什么？**](https://www.ruanyifeng.com/blog/2011/08/what_is_a_digital_signature.html)
- [**稀土掘金/iOS签名校验那些事儿**](https://juejin.cn/post/7019129808961404936)
- [**比特币新一代多签名方案MuSig2：提供更好的安全性、效率和隐私功能**](https://www.panewslab.com/zh/articledetails/23q3l9fc.html)
- [**雪球/为什么黎曼定理会与我们的钱包有关系——初识金融安全体系**](https://xueqiu.com/8476758876/114728701)
- [**runoob/HTTP 与 HTTPS 的区别**](https://www.runoob.com/w3cnote/http-vs-https.html)

---

[← 密码学与哈希](./02-密码学与哈希.md)　·　[区块链总览](./区块链.md#modules)　·　[钱包与授权 →](./04-钱包与授权.md)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
