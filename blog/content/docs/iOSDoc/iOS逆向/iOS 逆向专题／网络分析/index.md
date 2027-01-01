---
title: "iOS 逆向专题/网络分析"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1070
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、网络分析从哪一层开始 - 1.1、按观察层次比较工具 - 1.2、按问题选工具 - 二、HTTPS 代理与测试 CA - 2.1、正常 HTTPS - 2.2、调试代理的工作方式 - 三、用 Charles 调试 HTTP(S) 请求 - 3.1、适合新手的观察顺序 - 3.2、常见能力 - 四、用 mi"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、网络分析从哪一层开始](#network-analysis)
  - [1.1、按观察层次比较工具](#observation-layers)
  - [1.2、按问题选工具](#tool-choice)
- [二、HTTPS 代理与测试 CA](#test-ca)
  - [2.1、正常 HTTPS](#direct-https)
  - [2.2、调试代理的工作方式](#proxy-tls)
- [三、用 Charles 调试 HTTP(S) 请求](#charles)
  - [3.1、适合新手的观察顺序](#charles-steps)
  - [3.2、常见能力](#charles-features)
- [四、用 mitmproxy 重复验证网络行为](#mitmproxy)
  - [4.1、三个前端](#mitmproxy-frontends)
  - [4.2、用固定响应验证自有接口](#mock-api)
- [五、用 Wireshark 分析 Socket 与传输层](#wireshark)
  - [5.1、数据包与显示过滤器](#packet-filters)
  - [5.2、TCP 问题的观察顺序](#tcp-sequence)
  - [5.3、自定义 Socket](#socket-framing)
- [六、HTTPS 请求不可见时的排查顺序](#https-diagnostics)
  - [6.1、检查代理、证书固定与协议](#proxy-checks)
- [七、网络证据与复现记录](#network-report)
  - [7.1、最小记录字段](#report-fields)
  - [7.2、用同一个请求标识核对三份记录](#request-example)
  - [7.3、网络实验验收](#network-checklist)
- [八、iOS 逆向工程入门与授权范围](#reverse-intro)
  - [8.1、允许且有价值的研究场景](#authorized-scenarios)
  - [8.2、不应进入的场景](#excluded-scenarios)
  - [8.3、每次开始前的五个问题](#scope-check)
- [九、研究目标与验证方法](#research-goals)
  - [9.1、从问题确定交付物](#deliverables)
  - [9.2、从样本到结论](#evidence)
  - [9.3、基础层：先知道程序如何变成 App](#compilation)
  - [9.4、静态分析层：不运行程序也能看什么](#static-analysis)
  - [9.5、动态分析层：程序运行后再验证](#dynamic-analysis)
  - [9.6、报告层：把“猜测”变成“结论”](#findings)
- [十、核心术语](#terms)
  - [10.1、IPA、App Bundle 与可执行文件](#app-bundle)
  - [10.2、静态分析与动态分析](#static-dynamic)
  - [10.3、反汇编与反编译](#disassembly)
  - [10.4、符号、地址与偏移](#symbols)
  - [10.5、ARM64、寄存器和调用约定](#arm64)
  - [10.6、Objective-C Runtime](#objc-runtime)
  - [10.7、Swift Runtime 与名称修饰](#swift-runtime)
  - [10.8、dyld、动态库与加载](#dyld)
  - [10.9、代码签名、Entitlements 与沙盒](#signing)
  - [10.10、Hook、注入与越狱](#instrumentation)
- [十一、Mach-O 文件结构与应用启动](#mach-o)
  - [11.1、一句话理解](#macho-definition)
  - [11.2、Mach-O 的主要层次](#macho-layout)
  - [11.3、Mach Header 与构建信息](#mach-header)
  - [11.4、Load Commands 与装载规则](#load-commands)
  - [11.5、Segment 与 Section](#segments)
  - [11.6、从点按图标到执行应用代码](#app-start)
  - [11.7、为什么 iOS 开发者应该学 Mach-O](#macho-use-cases)
- [十二、工具选择与专题索引](#tools)
  - [12.1、最小入门工具栈](#starter-tools)
  - [12.2、系统自带与 Apple 工具](#apple-tools)
  - [12.3、静态分析工具](#static-tools)
  - [12.4、动态调试与插桩工具](#dynamic-tools)
  - [12.5、网络观测与工具选择](#network-tools)
  - [12.6、历史工具与容易混淆的名字](#historical-tools)
  - [12.7、专题文档索引](#topic-index)
- [十三、ReverseLab 合规实验](#reverse-lab)
  - [13.1、实验目标](#lab-goals)
  - [13.2、第 0 步：记录实验边界](#lab-scope)
  - [13.3、第 1 步：找到 App 与主可执行文件](#lab-binary)
  - [13.4、第 2 步：读取 Mach-O 身份与构建信息](#lab-headers)
  - [13.5、第 3 步：查看动态库依赖与 RPath](#lab-dependencies)
  - [13.6、第 4 步：查看符号、字符串与 Swift 名字](#lab-symbols)
  - [13.7、第 5 步：查看签名与 Entitlements](#lab-signature)
  - [13.8、第 6 步：核对 dSYM](#lab-dsym)
  - [13.9、第 7 步：用 Hopper 或 Ghidra 做静态阅读](#lab-xref)
  - [13.10、第 8 步：用 LLDB 验证静态结论](#lab-lldb)
  - [13.11、第 9 步：用 Instruments 验证运行表现](#lab-network)
  - [13.12、第 10 步：可选的 Frida 只读观测](#lab-observation)
  - [13.13、第 11 步：比较 Debug 与 Release](#lab-comparison)
  - [13.14、第 12 步：形成可审计报告](#lab-report)
- [十四、从源码定位到二进制](#source-to-binary)
  - [14.1、你熟悉的源码，在逆向里会变成什么](#source-mapping)
  - [14.2、常见 ARM64 指令速查](#arm64-instructions)
  - [14.3、读一个陌生函数的七步法](#function-reading)
- [十五、推荐学习路线](#study-path)
  - [15.1、第一阶段：一周内建立全景](#study-overview)
  - [15.2、第二阶段：两到四周建立静态能力](#study-static)
  - [15.3、第三阶段：建立动态验证能力](#study-dynamic)
  - [15.4、第四阶段：按工作目标选方向](#study-directions)
- [十六、常见误区](#mistakes)
  - [16.1、“看到伪代码就等于拿到源码”](#pseudocode-limits)
  - [16.2、“搜到字符串就证明执行了某功能”](#string-evidence)
  - [16.3、“逆向就是越狱 + Hook”](#jailbreak-myth)
  - [16.4、“所有地址都固定”](#aslr-myth)
  - [16.5、“工具输出一定正确”](#tool-confidence)
  - [16.6、“会改返回值就是会逆向”](#behavior-evidence)
- [十七、实验验收](#outcomes)
- [十八、官方资料与继续阅读](#references)
  - [18.1、网络调试与协议分析](#network-references)
  - [18.2、二进制、调试与移动安全](#binary-references)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <a id="前言">前言</a>

> 当前总行数：536（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 用自有测试 App 的一次请求，串起网络排障、二进制阅读和运行时验证。网络实验仅限自有服务及明确授权的测试流量。

排查请求时，先[按现象选工具](#network-analysis)，再用[请求记录](#network-report)核对结果。初次接触逆向工程，可以从[研究目标与授权范围](#reverse-intro)读起，按 [ReverseLab 实验步骤](#reverse-lab)练习。

## 一、<a id="network-analysis">网络分析从哪一层开始</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先写下待验证的问题。检查请求字段要看 HTTP 消息，判断握手进度要看 TLS 元数据，定位丢包或重传要看传输层。每一种记录都只说明它所在层次发生的事。

### 1.1、<a id="observation-layers">按观察层次比较工具</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 工具 | 主要层次 | 能直接看到 | 典型用途 |
| --- | --- | --- | --- |
| [**Charles**](https://www.charlesproxy.com/) | HTTP(S) 代理 | 解密后的请求、响应、Header、Body | 手工调试移动端 API、弱网与 Map Local |
| [**mitmproxy**](https://mitmproxy.org/) | HTTP(S) / WebSocket / 可脚本代理 | Flow、内容、重放与 [**Python**](https://www.python.org) 扩展 | 自动化回归、批量过滤、可复现实验 |
| [**Wireshark**](https://www.wireshark.org/) | 数据包与协议解析 | IP、TCP、UDP、TLS、DNS、QUIC 等 Packet | Socket 故障、握手、重传、时序与协议层定位 |

Wireshark 能捕获 TLS 数据包，但没有会话密钥时通常看不到 HTTPS Body；HTTP 代理若被 App 接受并信任测试 CA，则更适合观察应用层内容。

### 1.2、<a id="tool-choice">按问题选工具</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 问题 | 首选 |
| --- | --- |
| 某个 JSON 字段是否发错 | Charles / mitmproxy |
| 自动替换测试环境响应 | mitmproxy 脚本或 Charles Map Local |
| DNS 是否解析、TCP 是否重传 | Wireshark |
| TLS 在哪一步失败 | Wireshark + App 日志 |
| WebSocket 消息内容 | Charles / mitmproxy，视协议支持 |
| 自定义二进制 Socket | Wireshark + 自定义 dissector / 日志 |

从应用侧观察耗时和流量，可先用 Instruments 的 Network 工具。需要查看自有测试接口的 HTTP 消息时，也可以选用 [**Proxyman**](https://proxyman.com/)。

---

## 二、<a id="test-ca">HTTPS 代理与测试 CA</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<a id="direct-https">正常 HTTPS</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

客户端与服务器直接建立 TLS 会话时，转发流量的代理只能看到加密数据和部分连接信息。

### 2.2、<a id="proxy-tls">调试代理的工作方式</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在明确授权的测试设备上，客户端信任代理生成的测试 CA；代理分别与客户端、真实服务器建立 TLS 会话，从而在中间显示应用层数据。[**mitmproxy 官方机制说明**](https://docs.mitmproxy.org/stable/concepts/how-mitmproxy-works/) 对这个过程有完整解释。

```mermaid
sequenceDiagram
    participant APP as 自有测试 App
    participant P as Charles / mitmproxy
    participant API as 自有测试 API
    APP->>P: TLS 会话 A（信任测试 CA）
    P->>API: TLS 会话 B（验证真实服务器）
    API-->>P: 返回测试响应
    P-->>APP: 转发测试响应
```

代理主机可以读取测试会话的内容。开始前请确认[实验范围](#scope-check)，记录设备原有的代理和信任设置。

- 仅在专用测试设备上安装测试 CA，使用独立测试账号。
- 实验结束后恢复原代理配置，移除本次添加的描述文件、测试证书和信任设置。
- 不在同一次会话中访问网银、生产后台或私人账号。
- 不导出、分享包含 Token、Cookie、手机号或真实业务数据的会话文件。

---

## 三、<a id="charles">用 Charles 调试 HTTP(S) 请求</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<a id="charles-steps">适合新手的观察顺序</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 先记录原有设置，确认 Mac 与专用测试设备可以互通。
- 只给自有测试 App / 测试域名配置代理。
- 测试服务支持 HTTP 时先验证连通性。需要查看 HTTPS 内容时，按官方指引在测试设备上配置测试 CA。
- 按 Host、Path、状态码和时间筛选。
- 对比 App 日志中的 Request ID 与代理 Flow。
- 导出前进行脱敏。

### 3.2、<a id="charles-features">常见能力</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Breakpoint：暂停并在授权测试中修改请求或响应。
- Map Local / Map Remote：把自有接口映射到本地或另一测试地址。
- Throttling：模拟带宽和延迟，但不能完全替代真实弱网。
- Repeat / Compose：重放测试请求，注意幂等性和生产风险。

---

## 四、<a id="mitmproxy">用 mitmproxy 重复验证网络行为</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<a id="mitmproxy-frontends">三个前端</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `mitmproxy`：终端交互界面。
- `mitmweb`：Web 界面。
- `mitmdump`：适合非交互和自动化输出。

[**mitmproxy 官方文档**](https://docs.mitmproxy.org/stable/) 说明其支持 HTTP/1、HTTP/2、WebSocket 以及多种捕获模式；具体协议限制会随版本变化，执行前应阅读当前文档。

### 4.2、<a id="mock-api">用固定响应验证自有接口</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在本机启动一个只返回固定假数据的测试 API，让 Debug App 请求它。代理只记录脱敏后的 URL、状态码、耗时和非敏感 Request ID。先人工验证，再把过滤与断言写成 [**Python**](https://www.python.org) Addon。

不要把生产凭据写入脚本，也不要通过关闭服务端证书验证来“解决”测试证书问题。

---

## 五、<a id="wireshark">用 Wireshark 分析 Socket 与传输层</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<a id="packet-filters">数据包与显示过滤器</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

常见过滤器：

```text
dns
tcp
udp
tls
quic
ip.addr == 192.0.2.10
tcp.stream eq 3
```

示例 IP `192.0.2.10` 属于文档保留地址。实验时替换为自有测试主机，流编号按本次记录选取。显示过滤器只改变可见结果，采集前需单独限定授权范围。

### 5.2、<a id="tcp-sequence">TCP 问题的观察顺序</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- DNS 是否得到预期地址。
- 三次握手是否完成。
- TLS ClientHello / ServerHello 是否出现。
- 是否有重传、RST、Zero Window 或明显延迟。
- 连接是正常关闭还是异常中断。
- 最后再与 App 层超时、重试和错误码对齐。

### 5.3、<a id="socket-framing">自定义 Socket</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果协议有固定帧头、长度、序列号和校验字段，先写协议说明，再按字节边界解释 Packet。TCP 是字节流，一次 `send` 不保证对应一次 `receive`；抓到多个 Segment 或粘包不能直接判定服务端发错。

---

## 六、<a id="https-diagnostics">HTTPS 请求不可见时的排查顺序</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<a id="proxy-checks">检查代理、证书固定与协议</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

可能原因：

- App 未走系统代理。
- 测试 CA 没有被正确安装或信任。
- App 对自有服务启用了证书或公钥固定。
- 流量实际使用 QUIC、VPN、Network Extension 或自定义协议。
- 请求来自另一个进程或 Extension。

对自有 App，正确做法是使用专门 Debug 配置、测试证书和可审计开关；不要在第三方 App 上绕过固定，也不要把“关闭证书校验”带进 Release。

---

## 七、<a id="network-report">网络证据与复现记录</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<a id="report-fields">最小记录字段</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 字段 | 内容 |
| --- | --- |
| 授权范围 | App、账号、域名、设备 |
| 工具与版本 | Charles / mitmproxy / Wireshark |
| 捕获层次 | HTTP、TLS 元数据、TCP、UDP、QUIC |
| 触发时间 | 带时区的时间戳 |
| 关联 ID | Request ID、Trace ID、TCP Stream |
| 敏感信息 | 已脱敏字段与处理方式 |
| 结论 | 事实、推断、待服务端验证 |

### 7.2、<a id="request-example">用同一个请求标识核对三份记录</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 [ReverseLab](#reverse-lab) 的 Debug 版本中，只触发一次访问自建测试服务的操作。让 App 和测试服务记录同一个虚构的 Request ID，再对照代理中的请求。以下是示例数据。

| 观察位置 | 记录 | 能确认的事实 |
| --- | --- | --- |
| App 日志 | `lab-01`，发起 `GET /demo` | 客户端进入了请求逻辑。 |
| 代理会话 | `lab-01`，收到 HTTP 200 和 `{"items":[]}` | 代理看到了响应，列表为空。 |
| 测试服务日志 | `lab-01`，命中空列表样例 | 测试服务按预设返回了空数据。 |

如果页面一直显示加载中，接着核对客户端是否收到回调、是否成功解析空数组、是否更新了页面状态。仅凭代理里的 HTTP 200，无法确认这三步。只有传输层记录时，先按时间和连接定位，再用应用日志核实请求归属。

### 7.3、<a id="network-checklist">网络实验验收</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

你应能按协议层选择工具，解释 HTTPS 代理为何需要测试 CA，使用 Wireshark 分析 Socket 连接，并在不绕过第三方安全措施的前提下完成自有 App 的可复现网络实验。

---

## 八、<a id="reverse-intro">iOS 逆向工程入门与授权范围</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本文面向已经会用 [**Xcode**](https://developer.apple.com/xcode)、<u>[**Swift**](https://www.swift.org/)</u> 或 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的 iOS 开发者。

缺少完整源码、调试信息或设计文档时，可以从二进制、运行状态、日志和系统行为理解软件。开始前需核对目标归属、书面授权、所在地法律、软件协议、知识产权、隐私数据与访问控制。本文不提供法律意见，实验限于自己编写的 App、许可范围内的公开教学样本或书面授权目标。使用模拟器也要遵守相同范围。

### 8.1、<a id="authorized-scenarios">允许且有价值的研究场景</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 分析自己开发但已经丢失部分源码或文档的 App。
- 对自己或已书面授权的 App 做安全审计、隐私检查和渗透测试。
- 定位 Release 包、线上包与 Debug 包行为不一致的问题。
- 分析崩溃、卡死、启动耗时、动态库加载和 ABI 兼容问题。
- 验证自家 App 是否泄漏密钥、接口地址、调试开关或敏感日志。
- 分析恶意样本的可观察行为，为检测、告警和应急响应提供证据。
- 在允许的范围内研究文件格式、协议兼容、无障碍、数据迁移或系统互操作。
- 学习编译器、链接器、运行时、操作系统和 ARM64 指令如何协作。

### 8.2、<a id="excluded-scenarios">不应进入的场景</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 破解付费、订阅、会员、许可证、广告计费或数字版权保护。
- 绕过登录、设备绑定、服务端授权、反作弊或访问控制。
- 窃取账号、Token、Cookie、密钥、通讯录、定位、照片或其它隐私数据。
- 对第三方 App 注入、篡改、重签名、二次分发或隐藏行为。
- 为真实目标编写免杀、持久化、提权、窃密或数据外传方案。
- 未经授权截获第三方通信，或绕过证书校验、证书绑定等安全机制。

### 8.3、<a id="scope-check">每次开始前的五个问题</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 目标 App 是我自己的吗？如果不是，是否有明确的书面授权？
- 授权是否写清设备、Bundle ID、版本、账号、接口、时间窗口和允许动作？
- 实验会不会接触真实用户数据或第三方服务？
- 是否涉及绕过付费、登录、DRM、代码签名或其它访问控制？
- 失败时是否有回滚方式，并且能保留完整日志和操作记录？

目标归属或授权不明确，或操作涉及绕过访问控制时，先停止实验并重新确认范围。

本文中的命令只读取自己构建的 App 信息，不执行重签名、注入修改、认证绕过、证书固定绕过或第三方 App 解密。若工作对象变成第三方 App、真实用户数据或生产服务，应先取得清晰的书面授权，并由合规或法律人员确认范围。

---

## 九、<a id="research-goals">研究目标与验证方法</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 9.1、<a id="deliverables">从问题确定交付物</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 动机 | 想回答的问题 | 最终产物 |
| --- | --- | --- |
| 程序理解 | 这个二进制有哪些模块、类、函数和依赖？ | 模块图、调用链、关键符号表 |
| 故障定位 | 为什么只在 Release、真机或特定系统版本出错？ | 根因、复现条件、栈与指令证据 |
| 安全审计 | 密钥、权限、日志、网络和本地数据是否安全？ | 风险清单、证据、修复建议 |
| 恶意样本分析 | 样本加载了什么、访问了什么、留下什么痕迹？ | 行为时间线、IOC、检测建议 |
| 兼容与迁移 | 老程序使用了什么格式、协议或 ABI？ | 兼容说明、迁移映射、边界条件 |
| 性能与体积 | 启动慢在哪里，二进制为什么变大？ | 加载链、符号/段体积、优化建议 |
| 技术学习 | <u>[**Swift**](https://www.swift.org/)</u>/OC 最终如何变成 ARM64 并运行？ | 可复现实验记录、知识图谱 |

### 9.2、<a id="evidence">从样本到结论</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以 [ReverseLab](#reverse-lab) 为例，从观察到报告依次经过以下步骤。

```mermaid
flowchart LR
    A["明确授权与问题"] --> B["取得自己构建的样本"]
    B --> C["识别包与 Mach-O"]
    C --> D["静态分析"]
    D --> E["提出行为假设"]
    E --> F["动态调试或观测"]
    F --> G["交叉验证"]
    G --> H["形成报告与修复建议"]
```

例如，在二进制里找到 `/demo` 只能说明存在这个字符串。要确认一次点击触发了请求，还要对照运行时调用栈与[网络记录](#request-example)。

### 9.3、<a id="compilation">基础层：先知道程序如何变成 App</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 编译：把 <u>[**Swift**](https://www.swift.org/)</u> / Objective-C / C / C++ 转换成目标代码。
- 链接：把目标文件和依赖组合成可加载的 Mach-O。
- 装载：`dyld` 按 Mach-O 的说明把代码和数据映射进进程。
- 运行时：Objective-C Runtime、<u>[**Swift**](https://www.swift.org/)</u> Runtime 和系统框架共同支撑对象、方法、泛型、协议等语义。
- 系统保护：代码签名、Entitlements、沙盒、ASLR 和权限模型限制程序能做什么。

### 9.4、<a id="static-analysis">静态分析层：不运行程序也能看什么</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- App Bundle、`Info.plist`、资源、Framework、Extension 和主可执行文件。
- Mach-O Header、Load Commands、Segments、Sections、依赖库、符号和字符串。
- 反汇编、反编译、控制流图、交叉引用和调用关系。
- Objective-C 类/协议/Selector 元数据，以及能保留下来的 <u>[**Swift**](https://www.swift.org/)</u> 类型信息。

### 9.5、<a id="dynamic-analysis">动态分析层：程序运行后再验证</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 断点、单步、调用栈、寄存器、内存和已加载镜像。
- Objective-C 消息派发和 <u>[**Swift**](https://www.swift.org/)</u> 函数执行路径。
- 文件、Keychain、网络、数据库、日志和系统 API 行为。
- 用 Instruments 观察耗时、内存、线程、分配和卡顿。
- 在自有可调试 App 中用 Frida 做动态观测；不用于绕过第三方保护。

### 9.6、<a id="findings">报告层：把“猜测”变成“结论”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 每个结论记录样本哈希、版本、架构、设备和系统版本。
- 区分静态证据、动态证据、推断和未验证项。
- 记录函数地址时，同时记录镜像基址和 ASLR Slide。
- 给出对开发团队可执行的修复方案，而不是只贴工具截图。

---

## 十、<a id="terms">核心术语</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<a id="app-bundle">IPA、App Bundle 与可执行文件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `IPA`：本质上是特定目录结构的 ZIP 分发包，通常包含 `Payload/某应用.app`。它是“运输箱”，不是程序本身。
- `.app`：App Bundle，是一个目录，里面有可执行文件、`Info.plist`、资源、Framework、PlugIns 和签名信息。
- 主可执行文件：`.app` 中真正被系统加载的 Mach-O。文件名通常由 `Info.plist` 的 `CFBundleExecutable` 指定。
- Framework / dylib：可复用代码模块，内部通常也包含 Mach-O。
- dSYM：保存调试符号的独立产物，UUID 必须与二进制匹配才能正确符号化。

### 10.2、<a id="static-dynamic">静态分析与动态分析</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 静态分析：不运行目标，只查看文件结构、元数据、字符串、符号、汇编和伪代码。优点是安全、可重复；缺点是看不到真实运行值和动态分支。
- 动态分析：让程序运行，再观察调用、参数、返回值、内存和系统行为。优点是能验证真实路径；缺点是容易受环境、权限和时序影响。
- 正确姿势：静态分析提出假设，动态分析验证假设，两者不是二选一。

### 10.3、<a id="disassembly">反汇编与反编译</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 反汇编（Disassembly）：把机器码翻译成 ARM64 汇编指令，较接近 CPU 真正执行的内容。
- 反编译（Decompilation）：根据机器码推测出 C 风格伪代码，方便阅读，但不是原始源码。
- 伪代码中的变量名、类型、循环和 `if` 结构都可能是工具推断；不能把它当作源码事实。

### 10.4、<a id="symbols">符号、地址与偏移</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 符号（Symbol）：给函数或全局变量使用的名字，例如 `main`、某个 C 函数或经过编码的 <u>[**Swift**](https://www.swift.org/)</u> 名字。
- 符号化（Symbolication）：把地址还原为函数名、文件名和行号。
- 偏移（Offset）：相对某个基准位置的距离。逆向报告里必须说清是文件偏移、虚拟地址还是相对镜像基址的偏移。
- ASLR Slide：系统每次加载镜像时随机增加的地址偏移，用于提高攻击难度。因此运行时地址不一定等于工具里看到的静态地址。

### 10.5、<a id="arm64">ARM64、寄存器和调用约定</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- ARM64 / AArch64：现代 iPhone、iPad 和 Apple Silicon 使用的 64 位 ARM 指令集架构。
- 寄存器：CPU 内部的高速小存储单元。常见的 `x0`～`x7` 经常承载前几个参数，`x0` 通常也承载返回值。
- `sp`：栈指针；`fp`（通常是 `x29`）：帧指针；`lr`（`x30`）：链接寄存器，常保存返回地址；`pc`：当前指令位置。
- 调用约定：规定参数、返回值、栈和寄存器如何配合。理解它，才能在没有源码时判断函数输入和输出。
- PAC：Pointer Authentication Code，指针认证。新设备可用它保护返回地址和部分指针；看到带认证语义的指令时，不要把它误判成普通业务逻辑。

### 10.6、<a id="objc-runtime">Objective-C Runtime</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Class：类对象，保存类的结构和方法等信息。
- Selector（`SEL`）：方法名的运行时标识，例如 `viewDidLoad` 或 `tableView:didSelectRowAtIndexPath:`。
- IMP：方法真正对应的函数实现地址。
- 消息派发：`[obj doSomething]` 在底层不是简单的静态函数调用，而是根据对象和 Selector 查找 IMP 并执行，核心概念常与 `objc_msgSend` 联系在一起。
- 逆向友好性：Objective-C 为动态派发保留了较多类名、方法名和协议元数据，因此通常比纯 C/C++ 更容易恢复结构。

### 10.7、<u>[**Swift**](https://www.swift.org/)</u> <a id="swift-runtime">Runtime 与名称修饰</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 名称修饰（Name Mangling）：编译器把模块、类型、泛型、参数和返回值编码进符号名，所以 <u>[**Swift**](https://www.swift.org/)</u> 符号看起来很长。
- Demangle：把修饰后的符号名还原成更适合人读的形式，可使用 `swift-demangle`。
- <u>[**Swift**](https://www.swift.org/)</u> Metadata：运行时为类型、协议一致性、泛型等语义保留的数据。
- 优化影响：Release 优化可能内联、特化、删除或合并函数，使源码结构与最终机器码差异很大。
- `@objc` / `dynamic`：会影响方法是否进入 Objective-C Runtime 派发路径，也会影响能否通过 Selector 观察。

### 10.8、<a id="dyld">dyld、动态库与加载</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `dyld`：Apple 平台的动态链接器。它读取 Mach-O 的加载信息，把主程序和依赖库映射到内存，并完成符号绑定、重定位和初始化。
- 动态库：程序运行时依赖的共享代码，例如系统 Framework 或 App 内嵌 Framework。
- RPath：动态库搜索路径规则，常见于 `@rpath`、`@loader_path` 和 `@executable_path`。
- Bind / Rebase / Chained Fixups：让二进制内部的引用在实际加载地址下指向正确函数或数据的机制。

### 10.9、<a id="signing">代码签名、Entitlements 与沙盒</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 代码签名：证明代码来源并检测签名后是否被修改。iOS 会拒绝运行缺失或无效签名的 App。
- Entitlements：写入代码签名的键值权限声明，例如 Keychain Group、Push、App Group 等。它不是普通配置备注，而是系统授权的一部分。
- Provisioning Profile：把开发者、App、设备、有效期和允许申请的能力关联起来。
- 沙盒：限制 App 默认只能访问自己的容器和明确获准的系统资源。
- 三者关系：Provisioning Profile 决定“最多允许申请什么”，App 签名里的 Entitlements 表示“实际申请什么”，沙盒和系统服务在运行时执行限制。

### 10.10、<a id="instrumentation">Hook、注入与越狱</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Hook：在运行时观察、替换或包裹某个函数/方法。它是双用途能力；本篇只讨论对自有 App 的只读观测。
- 注入：让额外代码进入目标进程。iOS 的签名、沙盒和调试权限会严格限制它。
- 越狱：修改设备安全边界以获得正常系统不提供的权限。它会扩大攻击面、破坏实验可信度，并带来设备和数据风险。
- 初学路线不需要越狱。模拟器、自己签名的 Debug App、LLDB 和 Instruments 已经足够学习大多数基本概念。

---

## 十一、<a id="mach-o">Mach-O 文件结构与应用启动</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 11.1、<a id="macho-definition">一句话理解</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`Mach-O` 是 Apple 平台用于组织机器码、数据、依赖、符号和加载说明的二进制文件格式。

可以把它类比成一栋楼的“建筑总图纸 + 房间布局 + 设备清单”：

- ARM64 指令是房间里真正工作的机器。
- Segment / Section 是楼层和房间。
- Load Commands 是告诉系统如何建楼、把哪些设备接进来的施工说明。
- 符号和导出信息是房间名与索引。
- 代码签名是封条。
- `dyld` 是按图纸把整栋楼装载起来的施工队。

所以，Mach-O 不是汇编语言；它是装载和组织汇编指令及其它数据的容器格式。

### 11.2、<a id="macho-layout">Mach-O 的主要层次</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart TD
    A["Fat / Universal 容器（可选）"] --> B["ARM64 Mach-O Slice"]
    B --> C["Mach Header"]
    B --> D["Load Commands"]
    B --> E["Segments"]
    E --> F["Sections"]
    B --> G["Link Edit 信息"]
    G --> H["符号、导出、绑定、重定位、代码签名等"]
```

### 11.3、<a id="mach-header">Mach Header 与构建信息</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Header 位于 Slice 开头，常见信息包括：

- Magic：识别 Mach-O 类型、位数和字节序。
- CPU Type / Subtype：例如 ARM64。
- File Type：可执行文件、动态库、Bundle、目标文件等。
- `ncmds`：Load Commands 数量。
- `sizeofcmds`：全部 Load Commands 的总大小。
- Flags：与链接、装载和命名空间有关的标志。

### 11.4、<a id="load-commands">Load Commands 与装载规则</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Load Command 告诉系统“这个文件应该怎样进入进程”。常见概念包括：

- `LC_SEGMENT_64`：描述 64 位 Segment 及其 Section。
- `LC_LOAD_DYLIB`：声明需要加载的动态库。
- `LC_RPATH`：声明 `@rpath` 搜索路径。
- `LC_MAIN`：给出主入口相关信息。
- `LC_UUID`：二进制 UUID，用于和 dSYM、崩溃日志匹配。
- `LC_BUILD_VERSION`：目标平台、最低系统和 SDK 等构建信息。
- `LC_CODE_SIGNATURE`：指出代码签名数据的位置。

### 11.5、<a id="segments">Segment 与 Section</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Segment：面向虚拟内存映射的大区域，描述权限和地址范围。
- Section：Segment 内更具体的数据分类。
- 一个 Segment 可以包含多个 Section；二者不是同义词。

常见区域：

| 区域 | 大致内容 | 初学者关注点 |
| --- | --- | --- |
| `__TEXT` | 只读代码和常量 | 机器指令、C 字符串、只读数据 |
| `__text` | 通常位于 `__TEXT` | 真正的函数机器码 |
| `__cstring` | C 字符串 | 日志、提示词、URL 等线索，但不能单独证明行为 |
| `__DATA` | 可读写数据 | 全局变量、运行时结构引用 |
| `__DATA_CONST` | 初始化后偏只读的数据 | 函数指针、常量化运行时数据等 |
| `__objc_*` | Objective-C 元数据 | 类、方法、Selector、协议线索 |
| `__swift5_*` | <u>[**Swift**](https://www.swift.org/)</u> 相关元数据 | 类型、协议、反射等线索，具体布局会随工具链演进 |
| `__LINKEDIT` | 链接编辑数据 | 符号、导出、绑定、重定位、签名等 |

### 11.6、<a id="app-start">从点按图标到执行应用代码</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
sequenceDiagram
    participant OS as iOS
    participant CS as 签名与权限检查
    participant DYLD as dyld
    participant MO as Mach-O
    participant RT as ObjC/Swift Runtime
    participant APP as App 代码
    OS->>CS: 校验签名、配置与权限
    CS-->>OS: 允许创建进程
    OS->>DYLD: 请求装载主可执行文件
    DYLD->>MO: 读取 Header 与 Load Commands
    DYLD->>DYLD: 映射 Segment、装载依赖、完成绑定
    DYLD->>RT: 执行初始化并建立运行时结构
    RT->>APP: 进入程序入口和应用生命周期
```

### 11.7、<a id="macho-use-cases">为什么 iOS 开发者应该学 Mach-O</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 看懂启动时动态库为什么找不到。
- 理解 dSYM UUID 为什么必须与崩溃二进制一致。
- 判断某个 Framework 是否包含正确架构和平台 Slice。
- 理解 App 体积主要落在哪些代码或数据区域。
- 理解为什么 Release 优化后断点、函数和源码行对应不上。
- 理解代码签名、Entitlements、dyld、ASLR 和 Runtime 各自处在哪一层。

---

## 十二、<a id="tools">工具选择与专题索引</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 12.1、<a id="starter-tools">最小入门工具栈</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

初学者先使用下面五件套，不需要一上来安装大量工具：

- [**Xcode**](https://developer.apple.com/xcode)：构建自己的 Debug / Release 样本，管理 dSYM，在可视化界面中使用 LLDB。
- Terminal + [**Xcode**](https://developer.apple.com/xcode) Command Line Tools：查看包、Mach-O、符号、签名和 Entitlements。
- LLDB：动态断点、调用栈、寄存器、镜像和反汇编。
- Hopper 或 Ghidra 二选一：建立静态分析的函数、伪代码和交叉引用视角。
- Instruments：验证耗时、内存、线程和系统调用表现。

### 12.2、<a id="apple-tools">系统自带与 Apple 工具</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 工具 | 主要用途 | 初学阶段 |
| --- | --- | --- |
| `file` | 判断文件类型和架构 | 必学 |
| `plutil` | 读取和转换 `plist` | 必学 |
| `xcrun vtool` | 查看 Mach-O 构建平台与版本信息 | 必学 |
| `xcrun otool` | 查看 Header、Load Commands、依赖库等 | 必学 |
| `xcrun nm` | 查看符号 | 必学 |
| `strings` | 提取可打印字符串线索 | 必学 |
| `codesign` | 检查签名和 Entitlements | 必学，只读使用 |
| `xcrun dwarfdump` | 查看 Mach-O / dSYM UUID 和 DWARF 信息 | 必学 |
| `xcrun swift-demangle` | 还原 <u>[**Swift**](https://www.swift.org/)</u> 修饰符号名 | 必学 <u>[**Swift**](https://www.swift.org/)</u> |
| `xcrun llvm-objdump` | 查看 Mach-O、反汇编、依赖、导出和 dyld 信息 | 进阶 |
| `size` | 粗看代码和数据体积 | 进阶 |
| `dyld_info` | 查看 dyld 相关绑定、导出等信息 | 进阶 |
| [**LLDB**](https://lldb.llvm.org/) | 动态调试器 | 必学 |
| Instruments | 性能、内存、线程和运行行为分析 | 必学 |
| Console / `log` | 查看统一日志 | 必学 |

提示：Apple 工具链中的部分经典工具正在向 LLVM 实现演进，同一个名字在不同 [**Xcode**](https://developer.apple.com/xcode) 版本下可能对应不同实现。遇到参数差异时先执行 `xcrun <工具> --help` 或查看 `man`，不要机械照搬旧博客。

### 12.3、<a id="static-tools">静态分析工具</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 工具 | 特点 | 适合谁 |
| --- | --- | --- |
| [**Hopper**](https://www.hopperapp.com/) | 原生 [**MacOS**](https://www.apple.com/macos/) 界面，面向 [**MacOS**](https://www.apple.com/macos/)/iOS，提供反汇编、伪代码和控制流图 | 想快速进入 iOS 二进制阅读的开发者 |
| [**Ghidra**](https://github.com/NationalSecurityAgency/ghidra) | 免费开源、跨平台、功能完整，可扩展和脚本化 | 想系统学习且接受较陡界面的开发者 |
| [**IDA**](https://hex-rays.com/ida-pro) | 商业级交互式反汇编/反编译生态，支持 ARM/ARM64 | 专业安全研究、预算充足的团队 |
| `llvm-objdump` | 命令行、适合验证和自动化，可直接查看反汇编及 Mach-O 信息 | 喜欢终端和可复现记录的开发者 |

选择建议：

- 只想先学会看：Hopper。
- 想免费且深入：Ghidra。
- 已在专业团队、插件和协作流程明确：IDA。
- 无论选择哪个 GUI 工具，都要用系统命令交叉验证，不要完全相信伪代码。

### 12.4、<a id="dynamic-tools">动态调试与插桩工具</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 工具 | 能做什么 | 安全边界 |
| --- | --- | --- |
| LLDB | 断点、单步、调用栈、寄存器、内存、表达式、反汇编 | 优先用于自己通过 [**Xcode**](https://developer.apple.com/xcode) 启动的 App |
| Instruments | Time Profiler、Allocations、Leaks、Network 等观测 | 优先非侵入验证 |
| [**Frida**](https://frida.re/) | 运行时枚举、追踪和脚本化动态插桩 | 只对自有/授权且可调试目标使用，不做绕过和篡改 |
| `os_log` / Console | 观察统一日志和子系统事件 | 避免记录真实敏感数据 |

Frida 不是入门第一步。先学会 LLDB、调用约定和 Runtime，再用 Frida 对自己的 Lab App 做只读函数追踪，否则容易“会跑脚本但不懂证据”。

### 12.5、<a id="network-tools">网络观测与工具选择</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先用 Instruments 观察应用侧的耗时，再按[请求内容、握手或传输问题](#tool-choice)选择代理或抓包工具。Debug 环境只连接自建测试服务，按需配置[专用测试证书](#test-ca)。遇到证书固定时按[授权边界](#https-diagnostics)处理。

### 12.6、<a id="historical-tools">历史工具与容易混淆的名字</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `class-dump`：历史上常用于恢复 Objective-C 声明；对现代 <u>[**Swift**](https://www.swift.org/)</u>、优化二进制和新元数据并不万能，可把它当辅助线索，而不是唯一答案。
- `Cycript`：历史上常见的运行时交互工具。现代学习路线优先 LLDB 和 Frida，不建议从过时教程起步。
- `Theos`、Tweak、重签名工具：与越狱插件、注入和修改链条联系紧密，不属于本文的合规入门路线。
- “脱壳”：常指处理加密保护后的可执行内容。不要把获取或处理第三方 App 二进制当作学习起点；直接使用自己构建的 Lab App。

### 12.7、<a id="topic-index">专题文档索引</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 网络分析链接跳到本文第一章。其余链接按仓库目录定位，在博客中可按专题名称搜索。

| 专题 | 覆盖工具与能力 | 文档 |
| --- | --- | --- |
| 静态分析 | IDA Pro、Hopper Disassembler、Mach-O、交叉引用、伪代码 | [《静态分析》](../../../静态分析.md/静态分析.md) |
| 动态分析 | LLDB、Cycript、Frida、ASLR、调用栈、只读追踪 | [《动态分析》](../动态分析.md/动态分析.md) |
| 网络分析 | Charles、mitmproxy、Wireshark、HTTPS、TLS、Socket | [网络分析与工具选择](#network-analysis) |
| 注入工具 | cyinject、yololib、insert_dylib、optool、install_name_tool | [《注入工具》](../注入工具.md/注入工具.md) |
| 砸壳工具 | CrackXI、dumpdecrypted、FairPlay、现代替代实验 | [《砸壳工具》](../砸壳工具.md/砸壳工具.md) |
| Hook 工具 | MobileSubstrate、fishhook、HookZz、Dobby、Substitute | [《Hook 工具》](../Hook工具.md/Hook工具.md) |
| 签名与命令行 | 签名、脱壳、class-dump、`ssh`、`ps`、`ls` 与 Mach-O 命令 | [《签名、脱壳、class-dump 与常用命令行工具》](../签名、脱壳、class-dump与常用命令行工具.md/签名、脱壳、class-dump与常用命令行工具.md) |

推荐顺序：静态分析 → LLDB 动态验证 → 网络分层 → 签名与命令行；注入、砸壳和 Hook 放在掌握 Mach-O、dyld、Runtime 与授权边界之后。

---

## 十三、<a id="reverse-lab">ReverseLab 合规实验</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 13.1、<a id="lab-goals">实验目标</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

创建一个名为 `ReverseLab` 的自有 Demo，包含：

- 一个 <u>[**Swift**](https://www.swift.org/)</u> 页面和一个 `@objc` 可见的 Objective-C 风格方法。
- 一个按钮触发本地计算并更新 Label。
- 一个请求自建测试服务的 `URLSession` 方法。
- 一个 Debug 日志点和一个可控错误分支。
- Debug 与 Release 两种构建，用来比较优化和符号差异。

实验最终要回答：

- 主二进制在哪里，是什么架构？
- 它依赖哪些动态库？
- 能看到哪些 Objective-C / <u>[**Swift**](https://www.swift.org/)</u> 符号和字符串？
- 签名和 Entitlements 声明了什么？
- 静态工具看到的函数，能否用 LLDB 在运行时命中？
- Debug 与 Release 的函数、符号、伪代码和调用栈有什么差异？

### 13.2、<a id="lab-scope">第 0 步：记录实验边界</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在笔记开头写清：

```text
目标：ReverseLab（本人源码与签名）
Bundle ID：com.example.ReverseLab
环境：iOS Simulator / 自有测试设备
数据：仅使用虚构测试数据
网络：仅访问本地或自建测试服务
禁止动作：不分析第三方 App，不绕过签名/登录/证书固定，不接触真实用户数据
```

### 13.3、<a id="lab-binary">第 1 步：找到 App 与主可执行文件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

从 [**Xcode**](https://developer.apple.com/xcode) 的构建产物定位 `ReverseLab.app`，然后设置路径：

```shell
APP_PATH="/请替换为实际路径/ReverseLab.app"
INFO_PLIST="$APP_PATH/Info.plist"
EXECUTABLE_NAME="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$INFO_PLIST")"
BINARY_PATH="$APP_PATH/$EXECUTABLE_NAME"

plutil -p "$INFO_PLIST"
file "$BINARY_PATH"
```

你应该先确认 `BINARY_PATH` 确实属于自己的构建产物，再执行后续命令。

### 13.4、<a id="lab-headers">第 2 步：读取 Mach-O 身份与构建信息</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
xcrun vtool -show-build "$BINARY_PATH"
xcrun otool -hv "$BINARY_PATH"
xcrun otool -l "$BINARY_PATH" | less
```

观察重点：

- CPU 类型是不是预期的 `arm64` 或模拟器架构。
- File Type 是不是可执行文件。
- 是否存在 `LC_UUID`、`LC_BUILD_VERSION`、`LC_MAIN` 和 `LC_CODE_SIGNATURE`。
- Segment 的虚拟内存权限是否符合代码只读、数据可写等预期。

### 13.5、<a id="lab-dependencies">第 3 步：查看动态库依赖与 RPath</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
xcrun otool -L "$BINARY_PATH"
xcrun llvm-objdump --macho --dylibs-used --rpaths "$BINARY_PATH"
```

把每个非系统依赖追溯到 [**Xcode**](https://developer.apple.com/xcode) Target、SPM、[**CocoaPods**](https://cocoapods.org/) 或手工嵌入来源。重点检查：

- App 内嵌 Framework 是否出现在 Bundle 中。
- `@rpath` 是否能在实际加载路径下解析。
- Debug 专用库是否错误进入 Release 包。

### 13.6、<a id="lab-symbols">第 4 步：查看符号、字符串与</a> <u>[**Swift**](https://www.swift.org/)</u> 名字 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
xcrun nm -nm "$BINARY_PATH" | less
strings -a "$BINARY_PATH" | less
```

如果遇到 <u>[**Swift**](https://www.swift.org/)</u> 修饰符号，把实际符号复制给：

```shell
xcrun swift-demangle '请替换为实际的Swift修饰符号'
```

注意：

- 找到某个 URL 或字符串，只能说明它存在于样本中，不能直接证明它一定被执行或请求。
- 找不到函数名，也不代表功能不存在；它可能被裁剪、内联、特化、剥离符号或动态构造。
- 字符串搜索是线索入口，不是结论终点。

### 13.7、<a id="lab-signature">第 5 步：查看签名与 Entitlements</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
codesign --display --verbose=4 "$APP_PATH"
codesign --display --entitlements - --xml "$APP_PATH" \
  | plutil -convert xml1 -o - -
```

只做读取和核对：

- Identifier、TeamIdentifier 和签名类型是否与构建配置一致。
- `get-task-allow` 在 Debug 与 Release 中是否符合预期。
- Keychain Group、App Group、Push 等能力是否确实需要。
- 不要把“重新签名第三方 App”当作签名学习实验。

### 13.8、<a id="lab-dsym">第 6 步：核对 dSYM</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
DSYM_PATH="/请替换为实际路径/ReverseLab.app.dSYM"

xcrun dwarfdump --uuid "$BINARY_PATH"
xcrun dwarfdump --uuid "$DSYM_PATH"
```

两边 UUID 必须对应。UUID 不匹配时，即使文件名看起来一样，也不能正确还原崩溃地址。

### 13.9、<a id="lab-xref">第 7 步：用 Hopper 或 Ghidra 做静态阅读</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 导入自己的 `BINARY_PATH`。
- 确认工具识别为 Mach-O 和正确架构。
- 从自己提前写好的唯一字符串开始搜索。
- 查看该字符串的交叉引用（Xref）。
- 从引用点进入函数，观察控制流图和伪代码。
- 给已确认函数重命名，例如 `handleLabButton`，并在备注中标注证据。
- 找到上游调用者和下游系统 API，画出最短调用链。

不要急着从 `main` 一路读完整个程序。更高效的方法是“业务锚点 → 交叉引用 → 局部调用链 → 动态验证”。

### 13.10、<a id="lab-lldb">第 8 步：用 LLDB 验证静态结论</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

从 [**Xcode**](https://developer.apple.com/xcode) 启动自己的 App，在 LLDB 中练习：

```text
help
breakpoint set --name objc_exception_throw
breakpoint set --selector viewDidLoad
breakpoint list
image list -o -f
thread backtrace
frame variable
register read
disassemble --frame
```

每条命令的含义：

- `breakpoint set`：建立逻辑断点。
- `image list -o -f`：查看已加载 Mach-O 镜像及其加载偏移，可帮助理解 ASLR。
- `thread backtrace`：查看当前线程调用栈。
- `frame variable`：查看当前栈帧能恢复出的变量。
- `register read`：查看寄存器。
- `disassemble --frame`：反汇编当前栈帧附近代码。

对某个已知自有函数，可以继续使用：

```text
image lookup --name 你的函数名
disassemble --name 你的函数名
```

先用源码断点与符号断点理解对应关系，再尝试读纯地址。不要一开始就沉迷修改寄存器、返回值或内存。

### 13.11、<a id="lab-network">第 9 步：用 Instruments 验证运行表现</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Time Profiler：确认你认为的关键函数是否真的消耗时间。
- Allocations / Leaks：观察对象和内存生命周期。
- Points of Interest：在自有代码中插入 Signpost，建立业务动作与性能样本的对应关系。
- Network：确认测试请求的时间线与体积。

这一步的目标是把二进制结论重新连接到真实用户动作，而不是只分析静态结构。

选择第 1 步定位的 Debug App，在 Network 时间线上找到 `URLSession` 请求。按[同一请求的三份记录](#request-example)核对触发动作、代理响应和测试服务日志，将能确认的事实写入[实验报告](#lab-report)。

### 13.12、<a id="lab-observation">第 10 步：可选的 Frida 只读观测</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

满足以下条件再进入：

- 目标是自己的 Debug App。
- 设备/模拟器和测试账号均归自己控制。
- 已理解要观察的函数和数据类型。
- 脚本只记录调用，不改变参数、返回值、认证或控制流。

最小烟雾测试可以只确认设备和自有进程可见：

```shell
frida-ps -Uai
```

后续仅对 `ReverseLab` 中专门编写的无敏感测试函数做追踪。Frida 官方 iOS 文档同时讨论越狱与非越狱模式，但这不意味着越狱是本实验的要求；优先选择可调试的自有 App。

### 13.13、<a id="lab-comparison">第 11 步：比较 Debug 与 Release</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 对两份产物重复第 1～9 步中允许执行的检查。若 Release 签名不允许调试，记录限制并保留静态对照，不更改签名或调试权限。

| 观察项 | Debug | Release | 原因假设 | 动态验证 |
| --- | --- | --- | --- | --- |
| 符号数量 |  |  | 剥离、优化 |  |
| 函数边界 |  |  | 内联、特化 |  |
| 字符串 |  |  | 常量合并、裁剪 |  |
| 调用栈 |  |  | 优化改变栈帧 |  |
| `get-task-allow` |  |  | 签名配置 |  |
| 性能 |  |  | 编译优化 |  |

### 13.14、<a id="lab-report">第 12 步：形成可审计报告</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

建议报告结构：

```text
1. 问题与授权范围
2. 样本信息：版本、Bundle ID、哈希、架构、UUID
3. 环境：macOS、Xcode、iOS、设备/模拟器、工具版本
4. 静态证据：文件、Load Command、符号、字符串、Xref
5. 动态证据：断点、栈、寄存器、日志、Instruments
6. 已确认结论
7. 推断与未验证项
8. 风险等级和影响
9. 修复建议
10. 复测方法
```

---

## 十四、<a id="source-to-binary">从源码定位到二进制</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 14.1、<a id="source-mapping">你熟悉的源码，在逆向里会变成什么</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 源码世界 | 二进制世界 |
| --- | --- |
| <u>[**Swift**](https://www.swift.org/)</u> 函数 | 修饰符号、函数边界、ARM64 指令，或者被内联后不再独立存在 |
| Objective-C 方法 | 类名、Selector、方法列表、IMP 与 `objc_msgSend` 路径 |
| `if / guard / switch` | 条件比较、条件跳转、跳转表或编译器优化后的控制流 |
| 协议 / 泛型 | Runtime Metadata、Witness Table、特化函数等 |
| Framework 依赖 | `LC_LOAD_DYLIB`、RPath、导入符号和 dyld 绑定信息 |
| Build Settings | Mach-O 构建版本、签名、Entitlements、链接选项和段布局 |
| 崩溃栈 | 镜像 UUID、加载地址、ASLR Slide、指令地址和 dSYM |

### 14.2、<a id="arm64-instructions">常见 ARM64 指令速查</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 指令家族 | 人话理解 |
| --- | --- |
| `mov` | 在寄存器之间搬值，或构造常量的一部分 |
| `ldr / str` | 从内存读取 / 写回内存 |
| `add / sub` | 加减，也经常用于算地址和调整栈 |
| `cmp` | 比较两个值，本质上影响条件标志 |
| `b` | 无条件跳转 |
| `b.eq / b.ne` 等 | 根据比较结果跳转，常对应 `if` |
| `bl` | 调用函数，并保存返回位置 |
| `ret` | 从函数返回 |
| `adrp + add/ldr` | 常见的全局地址或常量地址构造组合 |

不要逐条翻译汇编。先找函数调用、条件分支、数据来源和返回值，恢复“数据如何流动”。

### 14.3、<a id="function-reading">读一个陌生函数的七步法</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 它从哪里被调用？
- 输入参数可能是什么类型？
- 它调用了哪些已知系统 API 或 Runtime 函数？
- 有哪些字符串、类名、Selector 或常量作为锚点？
- 哪些条件决定不同分支？
- 返回值或副作用是什么？
- 能否在自有 App 中用断点和日志验证？

---

## 十五、<a id="study-path">推荐学习路线</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 15.1、<a id="study-overview">第一阶段：一周内建立全景</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 搞清 `IPA → .app → Mach-O → dyld → Runtime → App 生命周期`。
- 掌握 `file`、`plutil`、`vtool`、`otool`、`nm`、`strings`、`codesign`。
- 用自己的 Debug App 完成一次完整检查并写报告。

### 15.2、<a id="study-static">第二阶段：两到四周建立静态能力</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 学会 Hopper 或 Ghidra 的函数列表、Xref、控制流图、重命名和注释。
- 熟悉 ARM64 的参数、返回值、栈、常见跳转和函数调用。
- 比较 <u>[**Swift**](https://www.swift.org/)</u>、Objective-C、Debug、Release 四组样本。

### 15.3、<a id="study-dynamic">第三阶段：建立动态验证能力</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 熟练使用 LLDB 的断点、镜像、调用栈、寄存器和反汇编。
- 使用 Instruments 连接业务动作与性能、内存、线程证据。
- 只在自有可调试 App 中练习 Frida 的只读追踪。

### 15.4、<a id="study-directions">第四阶段：按工作目标选方向</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- App 安全：学习 [**OWASP MASTG**](https://mas.owasp.org/MASTG/)、安全存储、认证、网络和隐私测试。
- 崩溃与性能：深入 dSYM、DWARF、符号化、MetricKit、Instruments 和 dyld 加载。
- 恶意样本防御：在隔离、无真实数据、受控网络环境中研究行为、IOC 和检测规则。
- 编译器与运行时：深入 LLVM、SIL、ABI、Objective-C Runtime、<u>[**Swift**](https://www.swift.org/)</u> Metadata 和 ARM64。

---

## 十六、<a id="mistakes">常见误区</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 16.1、<a id="pseudocode-limits">“看到伪代码就等于拿到源码”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

错误。反编译器恢复的是一种便于阅读的推测表达，原变量名、注释、泛型语义和源码结构通常已经丢失或改变。

### 16.2、<a id="string-evidence">“搜到字符串就证明执行了某功能”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

错误。字符串可能来自未执行分支、第三方库、测试代码、资源或编译器生成内容。必须通过 Xref、调用链和动态行为交叉验证。

### 16.3、<a id="jailbreak-myth">“逆向就是越狱 + Hook”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

错误。Mach-O、符号化、LLDB、Instruments、崩溃分析和静态审计都可以在正常开发环境中完成。越狱只是某些特殊研究环境的系统改动，不是逆向的定义。

### 16.4、<a id="aslr-myth">“所有地址都固定”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

错误。ASLR 会改变加载地址；报告地址时需要同时记录镜像、静态偏移、加载基址或 Slide。

### 16.5、<a id="tool-confidence">“工具输出一定正确”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

错误。不同工具会对函数边界、类型和伪代码做不同推断。重要结论至少用两类证据验证。

### 16.6、<a id="behavior-evidence">“会改返回值就是会逆向”</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

错误。修改只是动作，理解才是能力。真正专业的逆向报告能解释数据来源、控制流、系统边界、证据强度和修复路径。

---

## 十七、<a id="outcomes">实验验收</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 [ReverseLab 的报告](#lab-report)逐项核对实验成果。

- 快速判断一个 Apple 平台二进制是什么、为哪个架构和平台构建。
- 从 App Bundle 找到主程序、Framework、Extension、资源和签名关系。
- 读懂常见 Mach-O Header、Load Commands、Segments 和 Sections。
- 通过符号、字符串、元数据和 Xref 建立局部调用链。
- 使用 LLDB 与 Instruments 验证运行时行为。
- 用同一笔请求的日志和[网络记录](#network-report)说明请求在哪一层完成，哪些环节仍待验证。
- 解释 Objective-C 动态派发、<u>[**Swift**](https://www.swift.org/)</u> 名称修饰、dyld 装载和 ASLR。
- 区分已确认事实、工具推断和待验证假设。
- 为开发团队交付可复现的证据、风险说明和修复建议。
- 始终在自有、授权、隔离、可审计的环境中工作。

---

## 十八、<a id="references">官方资料与继续阅读</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 18.1、<a id="network-references">网络调试与协议分析</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [**Charles Documentation**](https://www.charlesproxy.com/documentation/)
- [**mitmproxy Documentation**](https://docs.mitmproxy.org/stable/)
- [**Wireshark User's Guide**](https://www.wireshark.org/docs/wsug_html_chunked/)
- [**Apple：Preventing Insecure Network Connections**](https://developer.apple.com/documentation/security/preventing-insecure-network-connections)

### 18.2、<a id="binary-references">二进制、调试与移动安全</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [**Apple：Mach-O Overview**](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/CodeFootprint/Articles/MachOOverview.html)：Mach-O 文件结构和代码/数据组织概览。
- [**Apple：Mach-O Runtime Interfaces**](https://developer.apple.com/documentation/kernel/mach-o)：Mach-O 与 dyld 相关结构入口。
- [**Apple：Entitlements**](https://developer.apple.com/documentation/bundleresources/entitlements)：Entitlements 的定义与签名关系。
- [**Apple：TN3125 - Provisioning Profiles**](https://developer.apple.com/documentation/technotes/tn3125-inside-code-signing-provisioning-profiles)：Provisioning Profile 与 Entitlements 的关系。
- [**LLVM：llvm-objdump**](https://llvm.org/docs/CommandGuide/llvm-objdump.html)：对象文件、Mach-O 和反汇编命令说明。
- [**LLDB 官方教程**](https://lldb.llvm.org/use/tutorial.html)：断点、进程、线程、栈帧和调试命令。
- [**Frida iOS 官方文档**](https://frida.re/docs/ios/)：iOS 动态插桩模式和要求；仅在自有/授权目标中使用。
- [**Ghidra 官方仓库**](https://github.com/NationalSecurityAgency/ghidra)：开源软件逆向工程框架及文档入口。
- [**Hopper 官方网站**](https://www.hopperapp.com/)：[**MacOS**](https://www.apple.com/macos/)/iOS 方向的静态分析工具。
- [**Hex-Rays：IDA 官方文档**](https://docs.hex-rays.com/user-guide/disassembler/supported-processors)：IDA 及 ARM/ARM64 支持说明。
- [**OWASP MASTG**](https://mas.owasp.org/MASTG/)：移动应用安全测试与逆向分析参考框架。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
