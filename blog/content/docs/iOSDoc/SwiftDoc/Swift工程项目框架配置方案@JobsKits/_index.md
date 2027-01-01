---
title: "Swift工程项目框架配置方案@JobsKits"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1360
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、一些基本的原则 - 1.1、Swift 优先，但不把语言纯度当成架构目标 - 1.2、播放器与音视频能力按边界选型 - 1.3、写在 import 前面的东西，有什么用？ - 1.3.1、@\\exported import 和 public import，差在谁能直接写出类型名 - 1.3.2、impor"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、一些基本的原则](#%E4%B8%80%E4%BA%9B%E5%9F%BA%E6%9C%AC%E7%9A%84%E5%8E%9F%E5%88%99)
  - [1.1、Swift 优先，但不把语言纯度当成架构目标](#swift-language-choice)
  - [1.2、播放器与音视频能力按边界选型](#swift-player)
  - [1.3、写在 import 前面的东西，有什么用？](#swift-import)
    - [1.3.1、@\_exported import 和 public import，差在谁能直接写出类型名](#swift-import-reexport)
    - [1.3.2、import 能加哪几种访问级别？](#swift-import-access)
    - [1.3.3、@testable import，为什么测试能访问没有写 public 的代码？](#swift-import-testable)
    - [1.3.4、@preconcurrency import，能让音视频对象跨线程安全吗？](#swift-import-concurrency)
    - [1.3.5、import 后面也能加东西，甚至只转导出一个名字](#swift-import-selective)
    - [1.3.6、#if canImport、#if compiler、#if swift 分别在判断什么？](#swift-import-conditions)
    - [1.3.7、读框架源码时还会遇到的导入属性](#swift-import-advanced)
- [二、我对iOS开发的认知](#swift-ios-development)
- [三、我的构架方案](#swift-architecture)
  - [3.1、外部依赖分层](#swift-dependencies)
    - [3.1.1、ObjectBox Swift 集成基线](#swift-objectbox)
  - [3.2、我的封装（重点）](#swift-api)
    - [3.2.0、系统类创建与实例 DSL](#swift-instances)
    - [3.2.1、对UIViewController的封装](#swift-view-controller)
    - [3.2.2、对UIView层的封装格式](#swift-view)
    - [3.2.3、对UIButton按钮的封装](#swift-button)
      - [3.2.3.1、利用分类作用于UIButton](#jobs-toc-heading-22)
      - [3.2.3.2、利用继承作用于JobsButton](#jobs-toc-heading-23)
    - [3.2.4、对UIGestureRecognizer手势的封装](#swift-gestures)
    - [3.2.5、对UITextView的封装（含输入监控过滤）](#swift-text-view)
    - [3.2.6、对UITextField输入框的封装](#swift-text-field)
      - [3.2.6.1、利用分类，对UITextField输入框的封装（含输入监控过滤）](#jobs-toc-heading-27)
      - [3.2.6.2、组合输入控件 ➤ JobsTextField](#jobs-toc-heading-28)
    - [3.2.7、对 UIImageView 的封装（本地资源、网络图片与复用）](#swift-image-view)
    - [3.2.8、对UICollectionView的封装](#swift-collection-view)
    - [3.2.9、对UITableView的封装](#swift-table-view)
    - [3.2.10、对UILabel的封装](#swift-label)
      - [3.2.10.1、动效数字标签（内核基于JobsSwiftTimer）](#jobs-toc-heading-33)
      - [3.2.10.2、单行文字溢出滚动](#jobs-toc-heading-34)
    - [3.2.11、对UIScrollView的封装](#swift-scroll-view)
    - [3.2.12、对UIAlertController的封装](#UIAlertController)
    - [3.2.13、对WebView的封装](#swift-web-view)
    - [3.2.14、带箭头的对话框](#swift-popover)
    - [3.2.15、对计时器的封装JobsSwiftTimer](#swift-timers)
      - [3.2.15.1、倒计时按钮](#jobs-toc-heading-40)
      - [3.2.15.2、跑马灯（实际展现的控件是按钮）](#swift-marquee)
      - [3.2.15.3、轮播图（实际展现的控件是按钮）](#jobs-toc-heading-42)
      - [3.2.15.4、计划任务（内核基于JobsSwiftTimer）](#jobs-toc-heading-43)
      - [3.2.15.5、动态时钟图标（内核基于JobsSwiftTimer）](#jobs-toc-heading-44)
      - [3.2.15.6、红包雨](#jobs-toc-heading-45)
      - [3.2.15.7、网络数据的监听](#jobs-toc-heading-46)
      - [3.2.15.8、旋转的抽奖轮盘](#jobs-toc-heading-47)
    - [3.2.16、进度条](#swift-progress)
      - [3.2.16.1、系统进度条](#jobs-toc-heading-49)
      - [3.2.16.2、自定义进度条（内核基于JobsSwiftTimer）  ➤ JobsProgressBar](#jobs-toc-heading-50)
    - [3.2.17、雪花算法的Swift实践](#swift-snowflake)
    - [3.2.18、对字符串的封装](#swift-strings)
      - [3.2.18.1、多语言化](#jobs-toc-heading-53)
      - [3.2.18.2、通用格式的转换](#jobs-toc-heading-54)
      - [3.2.18.3、字符串加载图片资源](#swift-image-string)
      - [3.2.18.4、字符串打开](#jobs-toc-heading-56)
      - [3.2.18.5、🍡 字符串取色🎨（校验规定格式）](#jobs-toc-heading-57)
      - [3.2.18.6、对全局普通的字符串进行多语言国际化的处理](#%E5%9B%BD%E9%99%85%E5%8C%96)
      - [3.2.18.7、富文本相关](#%E5%AF%8C%E6%96%87%E6%9C%AC)
      - [3.2.18.8、条形码](#jobs-toc-heading-60)
      - [3.2.18.9、二维码](#jobs-toc-heading-61)
      - [3.2.18.10、裁剪](#jobs-toc-heading-62)
    - [3.2.19、对点击事件的封装](#swift-events)
      - [3.2.19.1、封装在UIControl 层的点击事件](#jobs-toc-heading-64)
      - [3.2.19.2、封装在UIButton 层的点击事件](#jobs-toc-heading-65)
      - [3.2.19.3、整数步进控件](#jobs-toc-heading-66)
    - [3.2.20、对弹出框的封装](#swift-dialogs)
    - [3.2.21、安全取Cell](#swift-reusable-cells)
    - [3.2.22、（全局）协议传参（支持不定参数）](#swift-data)
      - [3.2.22.1、正向传参数：byData](#jobs-toc-heading-70)
      - [3.2.22.2、逆向传参数：sendResult ➤ onResult](#jobs-toc-heading-71)
    - [3.2.23、Debug模式下弹窗检测是否释放UIViewController](#swift-deallocation)
    - [3.2.24、统一搜索组件](#swift-search)
    - [3.2.25、收发通知与回到主线程](#swift-notifications)
    - [3.2.26、观察数据变化](#swift-observation)
    - [3.2.27、图形验证码](#swift-captcha)
    - [3.2.28、头像历史](#swift-avatar-history)
    - [3.2.29、滚轮选择器的回调和异步等待](#swift-picker)
    - [3.2.30、列表长按和侧滑](#swift-list-actions)
    - [3.2.31、按功能找其它自建组件](#swift-components)
      - [3.2.31.1、导航、页面与列表](#jobs-toc-heading-81)
      - [3.2.31.2、相册、图像、声音与外设](#jobs-toc-heading-82)
      - [3.2.31.3、基础扩展与系统框架](#jobs-toc-heading-83)
    - [3.2.32、系统来电与 VoIP 推送](#jobs-call-kit)
  - [3.3、Xcode 代码片段安装与速查](#swift-snippets)
  - [3.4、工程脚本与 JobsGenesis](#swift-scripts)
  - [3.5、将组件库 Pod 化](#swift-local-pods)
- [四、网络环境与 BaseURL 架构](#swift-network)
  - [4.1、发起和取消请求](#swift-requests)
  - [4.2、分别传递查询参数和请求体](#swift-query-and-body)
  - [4.3、长连接](#swift-websocket)
  - [4.4、实战案例：启动时选服务，运行中切换 BaseURL](#swift-route-example)
- [五、快速 UI DSL 全配置](#swift-ui-dsl)
  - [5.1、书写约定](#swift-dsl-guidelines)
  - [5.2、UILabel](#swift-dsl-label)
  - [5.3、UIButton](#swift-dsl-button)
  - [5.4、UITextField](#swift-dsl-text-field)
  - [5.5、UITextView](#swift-dsl-text-view)
  - [5.6、UIImageView](#swift-dsl-image-view)
  - [5.7、UITableView](#swift-dsl-table-view)
  - [5.8、UICollectionView](#swift-dsl-collection-view)
- [六、成熟工程总览](#swift-project)
  - [6.1、工程基线](#swift-baseline)
  - [6.2、目录职责](#swift-directories)
  - [6.3、分层关系](#swift-layers)
  - [6.4、权威源与所有权](#swift-ownership)
- [七、启动、根容器与全局 UI](#swift-startup)
  - [7.1、启动链路](#swift-launch)
  - [7.2、根容器](#swift-root)
  - [7.3、BaseVC 与导航](#swift-navigation)
  - [7.4、全局主题](#swift-themes)
  - [7.5、页面标准骨架](#swift-page-template)
- [八、本地 Pod 与依赖治理](#swift-pod-management)
  - [8.1、标准目录](#swift-pod-layout)
  - [8.2、Podspec 职责](#swift-podspec)
  - [8.3、依赖方向](#swift-dependency-direction)
  - [8.4、Podfile 与脚本边界](#swift-podfile)
  - [8.5、修改本地 Pod 后的同步扫描](#swift-pod-changes)
  - [8.6、设备越狱风险信号与业务门禁](#swift-device-gate)
- [九、资源、多语言、隐私与系统扩展](#swift-resources)
  - [9.1、宿主资源](#swift-app-resources)
  - [9.2、Pod 资源](#swift-pod-resources)
  - [9.3、多语言](#swift-localization)
  - [9.4、权限、Entitlements 与 Privacy Manifest](#swift-permissions)
  - [9.5、Widget Extension 与 App Group](#swift-widget)
  - [9.6、AppIcon 与最终资源](#swift-app-icons)
- [十、跨栈能力、工具链与 CI](#swift-tooling)
  - [10.1、网络、数据、日志与崩溃](#swift-network-and-storage)
  - [10.2、Flutter Module](#swift-flutter)
  - [10.3、Unity](#swift-unity)
  - [10.4、本地 Swift Package Manager](#swift-spm)
  - [10.5、依赖图、CodeGraph 与 CI](#swift-ci)
- [十一、新项目落地清单](#swift-checklist)
  - [11.1、先复制骨架，再做减法](#swift-app-skeleton)
  - [11.2、启动与根页面](#swift-app-startup)
  - [11.3、资源与系统能力](#swift-system-capabilities)
  - [11.4、组件与业务](#swift-components-and-business)
  - [11.5、测试与交付](#swift-delivery)
- [十二、验证与持续维护](#swift-verification)
  - [12.1、低副作用静态检查](#swift-static-checks)
  - [12.2、按风险升级验证](#swift-risk-checks)
  - [12.3、文档防漂移](#swift-docs-maintenance)
- [十三、自建 Pod 稳定性与编译门禁](#swift-stability)
  - [13.1、稳定性接口与迁移](#swift-migration)
  - [13.2、编译与回归入口](#swift-build-tests)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <a id="前言">前言</a>

> 当前总行数：3110（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 本文以 [**JobsSwiftBaseConfigDemo**](https://github.com/JobsKits/JobsSwiftBaseConfigDemo) 为样板，说明一个 Jobs <u>[**Swift**](https://www.swift.org/)</u> 项目从宿主、启动、基础 Pod、功能 Pod、资源、扩展到验证工具的完整配置方案。

> **源码版本**　文中的工程链接固定到 [`472e1a41`](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/472e1a41298c4bb956eef8be7ed41d1cc134eb96)，方便逐行对照示例。本文保存在 `JobsDocs`，工程路径均从 `JobsSwiftBaseConfigDemo` 仓库根目录算起。使用其他版本时，请先核对所在分支的实现。

## 一、<a id="一些基本的原则">一些基本的原则</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先从[常用封装对照表](#swift-api)看入口和易错点。想知道文件头的 [`import` 为什么带前缀](#swift-import)，看第 1.3 节。要找具体功能，翻到[自建组件速查](#swift-components)。要在 [**Xcode**](https://developer.apple.com/xcode/) 里展开模板，用[代码片段快捷词](#swift-snippets)。文中的 [**UIKit**](https://developer.apple.com/documentation/uikit) 示例以当前宿主为准，`view`、`tableView` 等属性由所在页面持有。

- 权威源优先级：

  1. `JobsModules/` 下 Jobs 自建 Pod 的当前实现与 `*.podspec`。
  2. 宿主工程源码、`Podfile.deps`、`Podfile`、Xcode target 与 Build Phase。
  3. 对应 Pod 的 `README.md`、本 `SwiftDoc` 和 Xcode CodeSnippets。

- 扫描和修改边界：

  - 可以维护：`JobsSwiftBaseConfigDemo/` 与 `JobsModules/` 下 Jobs 自建、已明确接管的源码和文档。
  - 默认排除：根目录 `Pods/`、`JobsModules/ManualBySwiftPods@Pods/`、`Generated/`、Flutter 生成目录、Unity 导出产物、构建缓存和所有权不明源码。
  - 生成物只由对应流程刷新，不手工改 `Podfile.lock`、Pods 工程、依赖报告或最终构建产物。

### 1.1、<a id="swift-language-choice">Swift 优先，但不把语言纯度当成架构目标</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Jobs 新写的宿主和自建组件优先使用 [**Swift**](https://www.swift.org/)，让类型系统、并发能力、模块化和 Apple 新 API 成为默认路径。
- 依赖选择看维护状态、源码可审计性、许可证、二进制体积、最低系统版本、能力完整度和替换成本，不按“Swift / Objective-C”单一条件决策。
- 对仍有稳定价值的 Objective-C / C / C++ 能力，统一隔离在 `JobsBy3rdTools`、`JobsNetworking` 或明确的功能 Pod 中；业务页面不直接到处散落第三方 API。
- 第三方依赖通过 [**CocoaPods**](https://cocoapods.org/) 或 [**Swift Package Manager**](https://www.swift.org/package-manager/) 固定版本和依赖图。不要因为库较旧就把源码复制进主工程，更不能直接修改根目录 `Pods/` 或手工第三方目录。
- 评估体积时以链接结果、最终 App 包和 `Assets.car` 为证据；“调用旧 API 就一定额外打入旧 framework”不是通用结论。

### 1.2、<a id="swift-player">播放器与音视频能力按边界选型</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 播放器选型至少检查：协议和封装格式、硬解支持、直播 / 点播、缓存、首帧、Seek、倍速、字幕、后台音频、AirPlay、日志、许可证和维护频率。
- 当前工程用 `BMPlayer` 展示播放器能力，用 `HaishinKit` 承接采集编码类能力；业务层仍应通过 Jobs 包装层或独立功能 Pod 接入，避免页面直接绑定某一家实现。
- 自研适合强定制协议、端到端加密、专有缓存或多端统一内核；普通播放场景优先复用成熟内核，把精力放在稳定性、观测和替换边界上。
- 闭源 SDK 不是绝对禁用，但必须记录隐私、合规、符号可见性、二进制架构、离线能力和退出方案。无法审计或无法替换的能力不能下沉成全局基础层。

**多个 App 共用播放器时怎么算成本？** 在 iOS 和 Android 上用同一条直播流对比首帧耗时和断网重连，再用同一段点播视频比较拖动进度条后的恢复时间。再把授权费按应用数和平台拆开，和自研所需的开发、适配、回归成本一起比较。即使第一版选了接入快的厂商 SDK，也把播放、暂停、跳转和错误回调收在适配层。试换第二个内核时，检查业务页面能否原样复用。

### 1.3、<a id="swift-import">写在 `import` 前面的东西，有什么用？</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

只写了 `import JobsByUIKit`，为什么还能直接用另一个 Pod 里的 `jobsByVoidBlock`？把桥接文件里的 `@_exported` 换成 `public`，调用方还能照旧写吗？

先认清三个位置。**上游**定义类型，**当前模块**导入上游，**下游**再导入当前模块。`public` 是访问级别修饰符，回答当前模块能把这个类型用在哪一级的声明里。带 `@` 的是属性。下面这几种分别用来转导出名称、开放测试访问、兼容并发检查。

| 在哪个文件里看到 | 这行代码 | 它解决的问题 |
| --- | --- | --- |
| 自建 Pod 的桥接文件 | `@_exported import JobsSwiftBlock` | 下游只导入当前模块，也能直接写出上游的公开名称。 |
| 宿主单元测试 | `@testable import JobsSwiftBaseConfigDemo` | 测试代码可以访问被测模块的 `internal` 声明。 |
| 日志库的 Swift 包装层 | `public import CocoaLumberjack` | 当前文件的公开接口可以使用日志库的公开类型。 |
| 音视频库的并发迁移代码 | `@preconcurrency import AVFoundation` | 对来自这个模块的部分 `Sendable` 诊断采用兼容处理。 |

#### 1.3.1、<a id="swift-import-reexport">`@_exported import` 和 `public import`，差在谁能直接写出类型名</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftBlock](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBlock@Pods/JobsSwiftBaseBlock.swift) 定义了 `public typealias jobsByVoidBlock = () -> Void`。[JobsSwiftDSL 的桥接文件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDSL@Pods/JobsSwiftBlockBridge.swift) 里只有一行导入。

```swift
@_exported import JobsSwiftBlock  // 闭包类型封装
```

[JobsByUIKit 的桥接文件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/JobsByUIKitDSLBridge.swift) 又用 `@_exported import JobsSwiftDSL` 转导出上一层。所以，下面这段消费端代码只写一个 `import` 就能认出闭包别名。

```swift
import JobsByUIKit  // 控件与事件

let onFinish: jobsByVoidBlock = {
    print("已完成")
}
onFinish()
```

把中间层单独拿出来做个实验。假设新建一个 `CallbackKit` 模块，只有下面这个文件。下游只写 `import CallbackKit`，没有其它导入路径。

```swift
public import JobsSwiftBlock  // 公开函数的返回类型

public func makeCompletion() -> jobsByVoidBlock {
    return {
        print("已完成")
    }
}
```

| 下游怎么写 | 中间层用 `public import` | 中间层换成 `@_exported import` |
| --- | --- | --- |
| `let done = makeCompletion()` | 通过，编译器推断返回类型 | 通过 |
| `let done: jobsByVoidBlock = makeCompletion()` | 找不到 `jobsByVoidBlock` 这个名字 | 通过 |
| 下游再显式 `import JobsSwiftBlock`，手写类型名 | 通过 | 通过 |

**所以只看一个扩展方法能不能点出来，没法判断有没有转导出。** 更可靠的办法是单独建一个下游文件，只导入待验证的模块，直接写上游独有的类型名。`@_exported` 带下划线，属于[编译器的非稳定属性](https://github.com/swiftlang/swift/blob/main/docs/ReferenceGuides/UnderscoredAttributes.md#_exported)。项目将它集中在桥接文件里。新增直接依赖仍要写进 Podspec。

[**CocoaLumberjack**](https://github.com/CocoaLumberjack/CocoaLumberjack) 是两种写法同时出现的例子。按 [Podfile.lock](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile.lock) 中的 `3.10.0` 查看即可。

- [DDLogFlag+DDLogLevel.swift](https://github.com/CocoaLumberjack/CocoaLumberjack/blob/3.10.0/Sources/CocoaLumberjackSwift/DDLogFlag%2BDDLogLevel.swift) 把 `public import CocoaLumberjack` 放在 `#if SWIFT_PACKAGE` 内。公开方法 `DDLogFlag.from(_:)` 的参数和返回值分别用到 `DDLogLevel` 和 `DDLogFlag`。
- [CocoaLumberjack.swift](https://github.com/CocoaLumberjack/CocoaLumberjack/blob/3.10.0/Sources/CocoaLumberjackSwift/CocoaLumberjack.swift) 还写了 `@_exported public import CocoaLumberjack`。属性和访问级别可以同时写，转导出由 `@_exported` 提供。
- 本工程通过 [Podfile.deps](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile.deps) 接入 `CocoaLumberjack/Swift`。[AppDelegate.swift](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/启动入口/AppDelegate.swift) 只是使用日志功能，普通 `import CocoaLumberjack` 就够了。

#### 1.3.2、<a id="swift-import-access">`import` 能加哪几种访问级别？</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**Swift Evolution SE-0409**](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0409-access-level-on-imports.md) 引入了导入访问级别，从 Swift 6.0 编译器开始支持。它限制了当前文件里哪些声明能在**接口签名**中使用上游类型。以只通过这条路径引入的公开类型为例，函数参数、返回值、属性类型和泛型约束都要看这个上限。

| 写法 | 哪些声明的签名可以使用该类型 | 适用场景 |
| --- | --- | --- |
| `public import A` | 可用于 `public` 接口及更低访问级别的声明 | 库的公开接口确实要交付 A 的类型。 |
| `package import A` | 最高到 `package` | 同一 Swift Package 内跨模块共享，包外 API 不暴露该类型。 |
| `internal import A` | 最高到 `internal` | 模块内部使用第三方类型，对外返回自己的模型。 |
| `fileprivate import A` | `fileprivate`、`private` | 只让本文件的私有声明在签名里使用它。 |
| `private import A` | 与 `fileprivate import` 相同 | 在导入语句上，两者的限制相同。 |

- **省略修饰符**。Swift 5 和 Swift 6 语言模式下，普通 `import A` 默认按 `public` 级别检查。启用 `InternalImportsByDefault` 后，默认改为 `internal`。当前[宿主工程](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo.xcodeproj/project.pbxproj) 设置 `SWIFT_VERSION = 5.0`。语言模式和安装的编译器版本要分开看。
- **函数体和签名可以不同**。普通 `public` 函数体里可以使用 `internal import` 带来的类型，公开签名不能把它传出去。`@inlinable` 函数体会交给下游编译，要额外检查引用的可见性。SE-0409 还列出了 `@usableFromInline internal import A`，但提案注明该用法尚未实现。在 Apple Swift `6.4.4` 中照写会报错。
- **访问级别只能限制使用范围**。`private import A` 不会让你读到 A 的私有成员。`open import A` 不是合法语法。同一文件也不能给同一个模块同时写两种冲突的访问级别。

#### 1.3.3、<a id="swift-import-testable">`@testable import`，为什么测试能访问没有写 `public` 的代码？</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[WorldClockCatalog](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Demo@功能列表根目录/WorldClockCatalog.swift) 的声明是 `enum WorldClockCatalog`，默认访问级别为 `internal`。[WorldClockCatalogTests](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemoTests/WorldClockCatalogTests.swift) 在另一个测试 target 中，下面用同样的导入方式写一个最小用例。

```swift
import XCTest
import Foundation
#if canImport(JobsSwiftBaseConfigDemo)
@testable import JobsSwiftBaseConfigDemo  // 被测宿主
#endif

final class CatalogImportTests: XCTestCase {

    @MainActor
    func testCatalogHasEntries() {
        let entries = WorldClockCatalog.entries(at: Date())
        XCTAssertFalse(entries.isEmpty)
    }
}
```

- **被测模块**编译时需要 `ENABLE_TESTABILITY = YES`，对应编译参数 `-enable-testing`。本工程在 Debug 配置中开启了它。出现 `Module … was not compiled for testing` 时，先查被测 target 实际使用的构建配置。
- **测试文件**按需写 `@testable import`。它允许访问 `internal`，`private` 和 `fileprivate` 仍受原有范围限制。只测公开 API 时普通导入即可。详见 [Swift 单元测试的访问级别](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/accesscontrol/#Access-Levels-for-Unit-Test-Targets)。
- `#if canImport` 只判断当前构建环境能否导入模块。若模块缺失，上例的导入会跳过，后面的测试仍需找到 `WorldClockCatalog` 的定义。要让整段测试可选，应把依赖它的测试声明也放进条件分支。

#### 1.3.4、<a id="swift-import-concurrency">`@preconcurrency import`，能让音视频对象跨线程安全吗？</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**不能。** 这是[并发迁移机制 SE-0337](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0337-support-incremental-migration-to-concurrency-checking.md)。在当前文件使用导入模块的类型时，编译器可以放宽部分 `Sendable` 诊断。它不会改变对象的实际并发能力，也不会加锁、切换队列或把方法移到 `MainActor`。

[**HaishinKit**](https://github.com/HaishinKit/HaishinKit.swift) `2.0.9` 的 [AudioPlayer.swift](https://github.com/HaishinKit/HaishinKit.swift/blob/2.0.9/HaishinKit/Sources/HKStream/AudioPlayer.swift) 在首行使用了这个属性，同时仍用 `actor AudioPlayer` 管理播放状态。本工程的 [JobsAudioRecorderEngine](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAudioRecorder@Pods/Core/JobsAudioRecorderEngine.swift) 使用普通 `import AVFoundation`，通过 `jobsAudioOnMain` 管理相关状态的访问。

下面只检查编译器如何处理类型约束，不创建相机，也不申请权限。

```swift
@preconcurrency import AVFoundation

func requireSendable<T: Sendable>(_ type: T.Type) {}

requireSendable(AVCaptureSession.self)
```

保留最后一行，分别用普通导入和带属性的导入编译一次。然后把类型换成 `AVMutableComposition.self`，再做同样的对照。在 Apple Swift `6.4.4`、Swift 6 语言模式、iOS 模拟器 SDK `27.3`、部署目标 `15.6`、完整并发检查下，两组结果不同。

| 传入的类型 | `import AVFoundation` | `@preconcurrency import AVFoundation` |
| --- | --- | --- |
| `AVCaptureSession.self` | 未遵循 `Sendable`，报错 | 此例通过 |
| `AVMutableComposition.self` | SDK 明确标记该遵循在 iOS 不可用，报错 | 仍报错 |

遇到并发诊断，先查对象由谁持有、在哪个隔离域修改、跨域时能否只传不可变数据。确认旧依赖的标注确实影响迁移后，再局部使用这个属性。SDK 或依赖升级后移除它复测。上表是指定工具链的结果，不能用来证明运行时无线程竞争。

#### 1.3.5、<a id="swift-import-selective">`import` 后面也能加东西，甚至只转导出一个名字</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[Swift 导入声明](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/declarations/#Import-Declaration) 还支持按声明种类和名称导入。下面每行都是独立用法。

```swift
import os.lock
import ObjectiveC.runtime
import enum JobsImageTools.JobsImageCacheCleaner  // 图片缓存清理
import typealias JobsSwiftBlock.jobsByVoidBlock   // 无参无返回值闭包
```

- **指定子模块**。[JobsSwiftTimer](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTimer@Pods/JobsSwiftTimer.swift) 用 `import os.lock`，[控制器传值扩展](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIViewController/UIViewController+传值回调.swift) 用 `import ObjectiveC.runtime`。这里的点号分隔模块路径。
- **指定声明**。[按钮图片占位扩展](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIButton/UIButton+呼吸占位效果.swift) 只点名导入 [JobsImageCacheCleaner](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsImageTools@Pods/JobsImageCacheCleaner.swift) 这个枚举，随后调用 `JobsImageCacheCleaner.forceRedownloadImages(in: button)`。可指定的种类有 `typealias`、`struct`、`class`、`enum`、`protocol`、`let`、`var`、`func`。同名函数有多个重载时，`import func` 按名字引入，不能靠参数列表只挑一个重载。
- **只转导出一个别名**。将下例单独放在一个新的桥接模块里。下游只导入该桥接模块，就能直接使用 `jobsByVoidBlock`，同样公开的 `jobsByAnyBlock` 仍然找不到。若下游还导入了 `JobsByUIKit`，整个 `JobsSwiftBlock` 已经由另一条路径可见，实验结果就会不同。

  ```swift
  @_exported import typealias JobsSwiftBlock.jobsByVoidBlock  // 只转导出这一项
  ```

#### 1.3.6、<a id="swift-import-conditions">`#if canImport`、`#if compiler`、`#if swift` 分别在判断什么？</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwift3rdPodsBlock.swift](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBlock@Pods/JobsSwift3rdPodsBlock.swift) 将 [**SnapKit**](https://github.com/SnapKit/SnapKit) 的导入和依赖它的闭包别名放在同一条件内。模块不可用时，这两行一起跳过。

```swift
#if canImport(SnapKit)
import SnapKit  // 约束布局
public typealias jobsByConstraintMakerBlock = (_ make: ConstraintMaker) -> Void
#endif
```

| 写法 | 判断依据 |
| --- | --- |
| `#if canImport(SnapKit)` | 编译器能否找到并导入该模块。条件本身不会执行导入，也不会安装依赖。 |
| `#if SWIFT_PACKAGE` | 当前构建是否定义了 `SWIFT_PACKAGE`。同一份源码走 Swift Package Manager 或 CocoaPods 时，可能走不同分支。 |
| `#if compiler(>=6.0)` | 当前 Swift 编译器的版本。 |
| `#if swift(>=6.0)` | 当前 target 使用的 Swift 语言模式。用 Swift 6 编译器编译 Swift 5 模式代码时，上一行成立，这一行不成立。 |
| `#if os(iOS)`、`#if targetEnvironment(simulator)` | 分别检查编译目标系统和模拟器环境。 |
| `if #available(iOS 17.0, *)` | 在运行时判断系统版本。它写在使用新 API 的地方，不能把 `import` 塞进函数体。 |

条件编译的语法见 [Swift 编译控制语句](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/statements/#Conditional-Compilation-Block)。整理文件头时保留原来的 `#if` 分支、导入属性和访问级别。仅按模块名去重可能改变含义。

#### 1.3.7、<a id="swift-import-advanced">读框架源码时还会遇到的导入属性</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下面用 `A` 代表上游模块。带 `@_` 的写法依赖编译器实现，可能要求特殊构建选项。查阅 [Swift 编译器下划线属性参考](https://github.com/swiftlang/swift/blob/main/docs/ReferenceGuides/UnderscoredAttributes.md) 时，注意区分公开语言特性和工具链专用能力。

| 源码中的写法 | 实际作用和边界 |
| --- | --- |
| `@_spi(Testing) import A` | 访问 A 显式标为 `@_spi(Testing) public` 的接口。组名要匹配，发布物也要提供 SPI 信息。普通 `internal` 成员仍然不可见。 |
| `@_implementationOnly import A` | 旧式的实现依赖隔离，限制 A 的类型进入公开 API 和 ABI。启用库演进时可能收到弃用提示。新代码优先考虑 `internal import A` 或更窄的级别。迁移二进制库时另验依赖加载和分发。 |
| `@_spiOnly import A` | 将依赖的使用限制到 SPI 和实现细节。需要实验选项，单独使用不会取得某个 SPI 组的访问权。 |
| `@_weakLinked import A` | 请求对来自 A 的外部符号使用弱链接。仍需处理符号缺失，编译时也要能找到模块。 |
| `@_documentation(visibility: internal) @_exported import A` | 调整转导出在符号图和生成文档中的可见性。下游代码仍能使用转导出的公开名字。 |
| `@_private(sourceFile: "Feature.swift") import A` | 面向工具的私有导入。要求上游专门启用 `-enable-private-imports` 并匹配源文件。日常单元测试用 `@testable`。 |

以 `@_spi` 为例，上游要主动标出提供给特定使用方的入口。下面是独立演示，分别编译成两个模块。

- 在 `A` 模块声明一项 SPI。

  ```swift
  @_spi(Testing) public func demoDiagnosticLabel() -> String {
      return "演示环境"
  }
  ```

- 在另一个模块选中 `Testing` 组，才能调用上面的函数。改成普通 `import A` 或 `@_spi(Other) import A`，这个名字就不可见。

  ```swift
  @_spi(Testing) import A  // 演示模块的测试接口

  print(demoDiagnosticLabel())
  ```

**回到业务代码**，直接使用模块就写普通 `import`。写公共组件时先看公开签名需不需要依赖类型，再决定是否还要让下游直接使用该模块的名字。测试访问和并发兼容各自在需要它们的文件里处理。

## 二、<a id="swift-ios-development">我对iOS开发的认知</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- iOS 是客户端工程，不只是“画 UI”。完整交付至少包含视图、状态、数据、生命周期、权限、错误恢复、缓存、日志、可测试性和发布配置。
- 数据可以来自网络、数据库、App Group、Keychain、文件缓存和系统框架；轻重由业务决定，不预设“客户端只存轻量数据”。
- 服务端不能信任客户端输入；客户端也不能假设服务端响应永远正确。两侧都要做校验、超时、幂等、降级和可观测性。
- `UIButton` 可以承载图片、主标题、副标题和配置背景，但它有独立的 `UIButton.Configuration` 状态管线；可见背景和圆角不能再当普通 `UIView.layer` 处理。
- 推荐交付公式：

  ```text
  成品 = UI + 状态机 + 数据流 + 生命周期 + 异常与降级 + 日志与测试
  ```

- 用 [**quicktype**](https://github.com/glideapps/quicktype) 从脱敏的成功响应生成模型初稿，再用字段缺失、值为 `null`、日期格式变化和业务失败四类样本试解码。逐项确认必填字段、可选值和兼容策略，避免把错误响应当成空数据。

## 三、<a id="swift-architecture">我的构架方案</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<a id="swift-dependencies">外部依赖分层</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 下面只列代表性的依赖类别。接入范围和 subspec 选择看 [`Podfile`](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile) 与 [`Podfile.deps`](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile.deps)，实际安装版本看 [`Podfile.lock`](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile.lock)。

| 层级 | 代表依赖 | 接入原则 |
| --- | --- | --- |
| UI 与布局 | [**SnapKit**](https://github.com/SnapKit/SnapKit)、[**GKNavigationBarSwift**](https://github.com/QuintGao/GKNavigationBarSwift)、[**JXSegmentedView**](https://github.com/pujiaxin33/JXSegmentedView)、[**SwiftEntryKit**](https://github.com/huri000/SwiftEntryKit) | 页面优先使用 Jobs 二次封装，布局统一走 SnapKit。 |
| 轮播与加载占位 | [**JXBanner**](https://github.com/Coder-TanJX/JXBanner)、[**SkeletonView**](https://github.com/Juanpe/SkeletonView) | 轮播离屏时停止自动翻页。加载结束后撤掉骨架屏，分别显示内容、空态或重试入口。 |
| 网络与接口 | [**Alamofire**](https://github.com/Alamofire/Alamofire)、[**Moya**](https://github.com/Moya/Moya)、[**YTKNetwork**](https://github.com/kanyun-inc/YTKNetwork) | 新请求经 `JobsNetworking` 或功能层适配，`YTKNetwork` 与 `AFNetworking` 留给旧版网络 Demo。 |
| 响应式与异步 | [**RxSwift**](https://github.com/ReactiveX/RxSwift)、[**PromiseKit**](https://github.com/mxcl/PromiseKit) | 按模块选择，不在同一条业务链中无意义混用多套异步模型。 |
| 图片与媒体 | [**Kingfisher**](https://github.com/onevcat/Kingfisher)、[**SDWebImage**](https://github.com/SDWebImage/SDWebImage)、[**lottie-ios**](https://github.com/airbnb/lottie-ios)、[**BMPlayer**](https://github.com/BrikerMan/BMPlayer)、[**HaishinKit**](https://github.com/HaishinKit/HaishinKit.swift) | 资源加载、缓存、占位、取消、复用防串图和播放器生命周期由包装层统一。 |
| 数据与安全 | [**WCDB**](https://github.com/Tencent/wcdb)、[**ObjectBox**](https://github.com/objectbox/objectbox-swift)、[**Cache**](https://github.com/hyperoslo/Cache)、[**KeychainAccess**](https://github.com/kishikawakatsumi/KeychainAccess) | 数据所有权、迁移、线程模型、加密和清理策略由具体模块声明。 |
| 工程工具 | [**CocoaLumberjack**](https://github.com/CocoaLumberjack/CocoaLumberjack)、[**DeviceKit**](https://github.com/devicekit/DeviceKit) | 基础能力只暴露稳定门面，第三方类型不向业务模型扩散。 |

#### 3.1.1、<a id="swift-objectbox">ObjectBox Swift 集成基线</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 本工程通过 Swift SDK 使用 ObjectBox 实体和存储，CRUD Demo 从首页「数据库 → 第三方数据库 → ObjectBox」直达。
- `Podfile.deps` 负责声明 `ObjectBox`，`Podfile.lock` 负责记录实际版本；首次或依赖结构变化后按官方 `Pods/ObjectBox/setup.rb` 结果维护 `[OBX] Update Sourcery Generated Files` 构建阶段。
- App Target 必须保持 `ENABLE_USER_SCRIPT_SANDBOXING = NO`，否则构建阶段无法更新生成文件。
- `Human.swift` 的 `// objectbox: entity` 是代码生成标记；`model-JobsSwiftBaseConfigDemo.json` 和 `Generated/EntityInfo-JobsSwiftBaseConfigDemo.generated.swift` 是稳定实体 ID 的工程基线，实体变更时三者一起复核并提交。
- Demo 代码统一位于 `JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@数据库/Demo@ObjectBox/`；数据库初始化以 `Result` 暴露失败，不用 `try!` 把存储目录或 Store 初始化错误升级为启动崩溃。

- `swiftAppCommon` 管理通用外部依赖，`byJobs` 管理 Jobs 自建 Pod；新依赖先判断归属，再加入对应函数。
- 页面已经有 Jobs 封装时，不直接导入第三方实现。确实需要第三方类型作为公开参数时，由功能 Pod 明确承担耦合。
- `inhibit_all_warnings!` 只隐藏第三方告警，不是忽略 Jobs 自维护源码问题的理由。

### 3.2、<a id="swift-api">我的封装（重点）</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 我要做什么 | 先看哪个实现 | 容易用错的地方 |
| --- | --- | --- |
| 创建并装配控件 | [NSObject+Make](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBlock@Pods/NSObject+Make.swift)、[UIView+DSL](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDSL@Pods/UIKit/iOS.SDK/UIView/UIView+DSL.swift)、[UIView+SnapKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIView/UIView+SnapKit.swift) | 无约束与带约束的 `byAddTo` 分属两层。 |
| 页面跳转与传值 | [进入方向](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIViewController/UIViewController+自定义进入方向.swift)、[传值回调](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIViewController/UIViewController+传值回调.swift) | `byCompletion` 等页面出现，`onResult` 等业务回传。 |
| 观察输入 | [UITextField](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UITextField/UITextField+监听.swift)、[UITextView](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UITextView/UITextView+监听.swift) | 两者均为六参回调，末项分别是实际输入控件。 |
| 加载图片 | [UIImageView 加载与占位](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIImageView/UIImageView+自研骨架屏呼吸占位效果Shimmer.swift) | 加载中占位、失败兜底、复用取消是三个动作。 |
| 列表空态和翻页 | [空态按钮](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIScrollView/UIScrollView+空态数据占位按钮.swift)、[四向刷新](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftRefresher@Pods/UIScrollView+JobsSwiftRefresher.swift) | 闭包代理和手写数据源二选一，哪一侧发起刷新就结束哪一侧。 |
| 给 Cell 喂数据 | [JobsBaseCellConfig](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseDefines@Pods/JobsBaseCellConfig.swift)、[表格 Cell 渲染](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UITableViewCell/UITableViewCell+数据渲染.swift) | `UICollectionViewCell` 默认不渲染这份模型。 |
| 处理任务和计时 | [主线程调度](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseDefines@Pods/JobsBaseMain.swift)、[JobsTimer](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTimer@Pods/JobsSwiftTimer.swift)、[计时器管理](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTimerMgr@Pods/JobsSwiftTimerMgr.swift) | 页面定时刷新、倒计时真值、列表复用分别处理。 |
| 切换外观和语言 | [主题](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseDefines@Pods/JobsTheme.swift)、[重译](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/Jobsl10n@Pods/TRAutoRefresh.swift) | 相同对象的不同属性要分开注册 `slot`。 |

下列片段默认在 iOS 15.6 宿主的页面或其回调里使用。公共导入见[快速 UI DSL](#swift-ui-dsl)。继承 `BaseVC` 或使用 `JobsButton`、`JobsTextField`、`BaseWebView` 时另引入 `JobsInheritance`。`JobsRichText`、`JobsRichRun`、`JobsText` 需 `JobsTextTools`，`.h` / `.w` 需 `JobsScale`，Toast 需 `JobsToast`。代码块里的 `import` 均放到文件顶部。不同示例可以使用同名属性，按场景选用。

#### 3.2.0、<a id="swift-instances">系统类创建与实例 DSL</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 无参对象从 `Type.jobsMake { _ in }` 起链，已有专用工厂的类型优先走专用入口，例如 `UIButton.sys()`、`UIButton.custom()`、`WKWebView.make(configuration:)`。`jobsMake` 的闭包在构造时同步执行，不要在里面再次访问正在初始化的懒属性。
- 带参构造先核实该类型实际提供的重载。当前集合视图沿用宿主的 `UICollectionView(frame:collectionViewLayout:)`，分组表格沿用 `UITableView(frame:style:)`，后续配置从该对象一路点下去。不要自行拼出一个不存在的 `make`。系统控件的创建入口逐步下沉到各自工厂。
- [JobsByUIKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/JobsByUIKitDSLBridge.swift) 转出 `JobsSwiftDSL`，后者通过[桥接文件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDSL@Pods/JobsSwiftBlockBridge.swift)转出 `JobsSwiftBlock`。这两层[转导出](#swift-import-reexport)方便调用方少写导入。自建 Pod 仍要在 Podspec 写清实际依赖。优先使用返回 `Self` 的 `byXxx`，遇到查询值、可选值或 `Void` 时结束当前链。
- `NSObject.jobsMake` 由 `JobsNSObjectMaking where Self: NSObject` 的协议扩展承载，保留配置参数与返回对象的具体类型，避免类扩展动态 `Self` 在旧 Swift 编译器的协议调用方中触发 IRGen 崩溃。调用方写法不变；CI 同时验证回调行为和 arm64 / x86_64 模拟器代码生成。

#### 3.2.1、<a id="swift-view-controller">对`UIViewController`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<img src="./assets/image-20260221233907415.png" alt="image-20260221233907415" style="zoom:50%;" />

- 从目标控制器起链，调用方作为 `byPush` 或 `byPresent` 的参数。先安装回调，再发起跳转。例子用宿主的 [DemoDetailVC](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@安全推页面（高度自定义）/Demo@推出页面/Demo@被Push或者Present的次级页面.swift)，它自己接收 `byData`，返回时调用 `goBack(input)`。
- `byDirection` 只作用于本次 push，默认 `.system`。可选 `.fromTop`、`.fromBottom`、`.fromLeft`、`.fromRight`。自定义方向的时长默认 0.32 秒，兼容重载里的 `animated` 参数不控制这套转场。

  ```swift
  DemoDetailVC().byData("https://www.baidu.com")
      .byDirection(.fromBottom)
      .byCompletion {
          print("详情页已出现")
      }
      .byPush(self)
  ```

- 模态展示从当前已入窗的宿主寻找可展示页面，默认策略 `.ignoreIfBusy`。`byCompletion` 是这次展示的一次性回调。用户确认、返回或取消的结果见[协议传参](#swift-data)。

  ```swift
  DemoDetailVC().byData(3.14)
      .onResult { (result: Any?) in
          print("回来了 \(String(describing: result))")
      }
      .byCompletion {
          print("弹出完成")
      }
      .byPresent(self)
  ```

#### 3.2.2、<a id="swift-view">对`UIView`层的封装格式</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<img src="./assets/image-20260221233840263.png" alt="image-20260221233840263" style="zoom:50%;" />

- 懒加载把创建、静态配置、事件和约束放在同一个属性里。在 `viewDidLoad` 通过 `tvBlue.byVisible(YES)` 首次访问。后续显示、隐藏用 `byVisible`，透明度用 `byAlpha`。不要靠重复添加约束刷新页面。
- 只挂载用 `byAddTo(view)`。需要 [**SnapKit**](https://github.com/SnapKit/SnapKit) 时接 `{ make in … }`，也可以用 `{ child, make in … }` 取到正在挂载的对象。加入 `UIStackView` 的排列子视图用 `byArrangedTo`。父视图为 `nil` 时直接返回，不会延后自动补装。

  ```swift
  private lazy var tvBlue = UITextView.jobsMake { _ in }
      .byAttributedText(JobsRichText.make([
          JobsRichRun(.text("🔗 默认蓝色链接（系统样式）"))
              .font(JobsFont.systemFont(ofSize: 15))
              .color(JobsCor.secondaryLabel),
          JobsRichRun(.text(" Apple 官网"))
              .link("https://www.apple.com"),
          JobsRichRun(.text("\n客服电话 400-123-4567"))
              .font(JobsFont.systemFont(ofSize: 15))
      ]))
      .byEditable(false)
      .bySelectable(true)
      .byDataDetectorTypes([.link, .phoneNumber])
      .byTextContainerInset(.init(top: 8,
                                  left: 10,
                                  bottom: 8,
                                  right: 10))
      .byRoundedBorder(color: JobsCor.systemGray4,
                       width: 1,
                       radius: 8)
      .byAddTo(view) { make in
          make.top.equalToSuperview().offset(12)
          make.left.right.equalToSuperview().inset(16)
          make.height.equalTo(72)
      }
  ```

* 旋转视图。例子里的 `btn` 是页面持有的 `UIButton`，旋转动画和已经绑定的按钮计时器分别暂停、恢复。

  ```swift
  btn.onTap { sender in
      sender.playTapBounce(haptic: .light)
      if sender.jobs_isSpinning {
          sender.bySpinPause()
          sender.timer?.pause()
          JobsToast.show(text: "已暂停旋转与计时".tr)
      } else {
          sender.bySpinStart()
          sender.timer?.resume()
          JobsToast.show(text: "继续旋转与计时".tr)
      }
  }
  ```

* 悬浮视图。下面两种写法二选一。[当前实现](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIView/UIView+悬浮.swift)依据容器安全区计算范围，起点可由 `byInitialOrigin` 或 `byStart` 提供，退出时调用 `btn.unsuspend()`。

  ```swift
  btn.bySuspend { cfg in
      cfg.byContainer(view)
          .byFallbackSize(CGSize(width: 88,
                                 height: 44))
          .byDocking(.nearestEdge)
          .byHapticOnDock(true)
  }
  ```

  ```swift
  btn.suspend(.default.byContainer(view)
      .byFallbackSize(CGSize(width: 88,
                             height: 44))
      .byDocking(.nearestEdge)
      .byHapticOnDock(true))
  ```

* 角标提示@右上角提示文案

  * 展示

    * 右上角自定义文字

      ```swift
      btn.byCornerBadgeText("NEW") { cfg in
                  cfg.byOffset(.init(horizontal: -6,
                                     vertical: 6))
                      .byInset(.init(top: 2,
                                     left: 6,
                                     bottom: 2,
                                     right: 6))
                      .byBackgroundColor(JobsCor.systemRed)
                      .byFont(JobsFont.systemFont(ofSize: 11,
                                                  weight: .bold))
                      .byShadow(color: JobsCor.black.withAlphaComponent(0.25),
                                radius: 2,
                                opacity: 0.6,
                                offset: .init(width: 0,
                                              height: 1))
              }
      ```

    * 右上角小红点

      ```swift
      btn.byCornerDot(diameter: 10,
                      offset: .init(horizontal: -4,
                                    vertical: 4)) // 红点
      ```

  * 关闭

    ```swift
    btn.onTap { sender in
        sender.byToggleSelected()
        if sender.isSelected {
            sender.byCornerDot(diameter: 10,
                               offset: .init(horizontal: -4,
                                             vertical: 4))
        } else {
            sender.removeCornerBadge()
        }
    }
    ```

#### 3.2.3、<a id="swift-button">对`UIButton`按钮的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-22" data-jobs-toc="v2">3.2.3.1、利用分类作用于`UIButton` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

<img src="./assets/image-20260221233801095.png" alt="image-20260221233801095" style="zoom:50%;" />

下面的 `passwordTF` 见输入框章节，初始开启安全输入。每次点按只切一次选中态，密码可见性由这个状态推导。`onTap` 放在一次性配置里，额外行为用 `onTapAppend`。长按的 `onLongPress` 设置主处理，`onLongPressAppend` 在已有处理后执行。具体注册方式见[点按事件](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIButton/UIButton+点按事件.swift)。

```swift
private lazy var exampleButton = UIButton.sys()
    .byTitle("显示".tr)
    .byTitle("隐藏".tr,
             for: .selected)
    .byTitleColor(JobsCor.label)
    .byTitleColor(JobsCor.secondaryLabel,
                  for: .disabled)
    .byTitleFont(JobsFont.systemFont(ofSize: 16,
                                     weight: .medium))
    .bySubTitle("点按查看密码".tr)
    .bySubTitle("点按隐藏密码".tr,
                for: .selected)
    .bySubTitleColor(JobsCor.systemBlue)
    .bySubTitleColor(JobsCor.systemRed,
                     for: .selected)
    .bySubTitleFont(JobsFont.systemFont(ofSize: 12))
    .byTitlePadding(4)
    .byImage("eye.slash".sysImg)
    .byImage("eye".sysImg,
             for: .selected)
    .byImagePlacement(.top,
                      padding: 5)
    .byBackgroundColor(JobsCor.secondarySystemBackground)
    .byContentEdgeInsets(.init(top: 4,
                               left: 8,
                               bottom: 4,
                               right: 8))
    .byTapSound("Sound.wav")
    .onTap { [weak self] sender in
        sender.byToggleSelected()
        self?.passwordTF.bySecureTextEntry(!sender.isSelected)
    }
    .onTapAppend { sender in
        print("当前是否显示密码", sender.isSelected)
    }
    .onLongPress(minimumPressDuration: 0.8) { button, gesture in
        if gesture.state == .began {
            button.byAlpha(0.6)
        } else if [.ended, .cancelled, .failed].contains(gesture.state) {
            button.byAlpha(1)
        }
    }
    .onLongPressAppend(minimumPressDuration: 0.8) { _, gesture in
        if gesture.state == .began {
            print("追加的长按事件")
        }
    }
    .byAddTo(view) { [unowned self] make in
        make.top.equalTo(self.view.safeAreaLayoutGuide.snp.top).offset(40)
        make.left.right.equalToSuperview().inset(24)
        make.height.equalTo(88)
    }
```

另一个常见场景是让按钮的标题、背景和描边由 `UIButton.Configuration` 统一管理。

```swift
private lazy var cardButton = UIButton.sys()
    .byConfiguration { config in
        config.byTitle("查看详情".tr)
            .byBaseForegroundColor(JobsCor.white)
            .byContentInsets(.init(top: 16,
                                   leading: 16,
                                   bottom: 16,
                                   trailing: 16))
            .byCornerStyle(.fixed)
            .byImagePlacement(.trailing)
            .byImagePadding(8)
            .byBackground(UIBackgroundConfiguration.byClear()
                .byBackgroundColor(JobsCor.systemBlue)
                .byCornerRadius(8)
                .byStrokeColor(JobsCor.cyan)
                .byStrokeWidth(0.5))
    }
```

| 需要的效果 | 选用的调用 |
| --- | --- |
| 主副标题富文本 | `byRichTitle`、`byRichSubTitle`，按 [JobsRichRun](#富文本) 分段描述。 |
| 字体渐变 | `byGradientMainTitle(colors:direction:)` 和 `byGradientSubtitle(colors:direction:)` 分开设置。同色用 `byGradientTitlesSame(colors:direction:)`。 |
| 固定显示颜色 | `byLockTitleColor`、`byLockTintColor`、`byLockBackgroundColor`、`byLockBorderColor(_:width:)`。需要选中、禁用态变色时保留按状态设置的入口。 |
| 按状态铺背景图 | `byBackgroundImage(_:for:)`。清掉配置背景用 `byClearConfigurationBackground()`，不要在设置完背景后立即清空。 |
| 图文排列 | `byImagePlacement(_:padding:)` 控制相对位置。旧布局可选 `byImagePlacementLegacy(_:padding:)` 和 `byTitleEdgeInsets`，同一按钮选择一套。 |
| 角标 | `byCornerDot` 与 `byCornerBadgeText` 分别设置红点、文字，`removeCornerBadge()` 清除。 |

* <font color=red>风险提示：`UIButton.Configuration` 会参与标题、背景和状态更新；启用以后，同一项视觉不要再同时依赖旧式 `setTitle`、`backgroundColor` 或只改 `layer.cornerRadius`，统一从 Jobs 的按钮配置管线写入。</font>

* 可视**UI**（向下兼容，且启用`UIButtonConfiguration`）

  * 普通文本配置主副标题（文本内容、文本字体颜色大小）
  * <font color=blue>富文本</font>配置主副标题
  * 设置**背景图**片
  * 设置背景色
  * **前景图**文位置关系（空间位置和距离）
  * 操作Layer层：切角、描边
  * 锁住**tint**
  * [**snapkit**](https://github.com/SnapKit/SnapKit)约束
  * 右上角提示（参考**Objc**库[**PPBadgeView**](https://github.com/jkpang/PPBadgeView)）

* 事件

  * （点按、长按）事件封装 **➤** 绕过<font color=red>**@selector**</font>和**Target**

  * （点按、长按）<font color=blue>**事件追加**</font>

  * 点击播放声音

  * 主副标题的数字动效

    * 小数点后数字的处理（保留多少有效数字、定义小数部分的字体颜色大小）
    * 小数点之前可以选择开启分隔符（国际3位、中国4位）
    * 如果起止金额来自输入框，在点按时读取并校验最新值，再用[主副标题动效配置](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIButton/UIButton+动效数字标题.swift)中的 `byAnimationTitleConfig`、`byAnimationSubTitleConfig` 更新相应的起点、终点和小数位，最后调用 `byStartAnim()`。仅修改按钮标题，下一次动画仍会沿用旧配置。

    ```swift
    private lazy var amountButton = UIButton.sys()
        .byTitle("0")
        .byImage("钱".img)
        .byImagePlacement(.right,
                          padding: 5)
        .byAnimationTitleConfig { config in
            config.byDuration(10)
                .byFps(60)
                .byTitleColor(JobsCor.label)
                .byTitleFont(JobsFont.boldSystemFont(ofSize: 14))
                .byStartValue("0")
                .byEndValue("1000")
                .byShowsDecimals(true)
                .bySeparate(",")
                .byDecimals(2)
                .byTitleDecimalsCor(JobsCor.systemRed)
                .byTitleDecimalsFont(JobsFont.boldSystemFont(ofSize: 12))
        }
        .byEndAnim {
            "动画结束".tr.toast
        }
        .onTap { sender in
            sender.byStartAnim { model in
                print(model.title ?? "",
                      model.subTitle ?? "",
                      model.seconds)
            }
        }

    /// 主标题加上固定前后缀，小数范围按 UTF-16 偏移。
    private lazy var priceButton = UIButton.sys()
        .byTitle("¥0.00 /月")
        .byAnimationTitleConfig { config in
            config.byDuration(2)
                .byFps(60)
                .byStartValue("0")
                .byEndValue("99")
                .byShowsDecimals(true)
                .byDecimals(2)
                .byTitleAttributedBuilder { text, decimalsRange, _ in
                    let number = NSMutableAttributedString(string: "¥\(text)",
                                                           attributes: [.font: JobsFont.boldSystemFont(ofSize: 18),
                                                                        .foregroundColor: JobsCor.systemRed])
                    if let range = decimalsRange {
                        number.byAddAttributes([.font: JobsFont.systemFont(ofSize: 12)],
                                             range: NSRange(location: range.location + 1,
                                                            length: range.length))
                    }
                    return number.byAdd(" /月".rich([.foregroundColor: JobsCor.secondaryLabel]))
                }
        }
        .onTap { sender in
            sender.byStartAnim()
        }

    /// 副标题单独设置起止值和小数位。
    private lazy var memberButton = UIButton.sys()
        .byTitle("会员价格".tr)
        .bySubTitle("99.00")
        .byAnimationSubTitleConfig { config in
            config.byDuration(10)
                .byFps(60)
                .byStartValue("99")
                .byEndValue("199")
                .byShowsDecimals(true)
                .bySeparate(",")
                .byDecimals(2)
                .bySubTitleColor(JobsCor.systemBlue)
                .bySubTitleFont(JobsFont.boldSystemFont(ofSize: 14))
                .bySubTitleDecimalsCor(JobsCor.systemRed)
                .bySubTitleDecimalsFont(JobsFont.boldSystemFont(ofSize: 12))
        }
        .onTap { sender in
            sender.byStartAnim()
        }

    /// 副标题富文本强调秒数。这里只演示数值插值，业务计时见倒计时按钮。
    private lazy var discountButton = UIButton.sys()
        .byTitle("限时折扣".tr)
        .bySubTitle("倒计时 199 秒")
        .byImage("clock".sysImg)
        .byAnimationSubTitleConfig { config in
            config.byDuration(10)
                .byFps(60)
                .byStartValue("199")
                .byEndValue("9")
                .byShowsDecimals(false)
                .bySubTitleAttributedBuilder { text, _, _ in
                    return JobsRichText.make([
                        JobsRichRun(.text("倒计时 ")).color(JobsCor.secondaryLabel),
                        JobsRichRun(.text(text)).font(JobsFont.boldSystemFont(ofSize: 13)),
                        JobsRichRun(.text(" 秒")).color(JobsCor.secondaryLabel)
                    ])
                }
        }
        .onTap { sender in
            sender.byStartAnim()
        }
    ```

##### <span id="jobs-toc-heading-23" data-jobs-toc="v2">3.2.3.2、利用继承作用于`JobsButton` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> [JobsButton](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsInheritance@Pods/JobsButton/JobsButton.swift) 继承 `UIImageView`。背景图交给自身，前景图交给 `byForegroundImageView`。需要独立控制主副标题、图文间距和布局时使用它。事件使用视图手势，和系统按钮的 `onTap` 分开。

```swift
private lazy var btn1: JobsButton = JobsButton()
    .byMode(.imageTopTextBottom)
    .byTitleLabel { lab in
        lab.byText("上图下文")
            .byTextColor(JobsCor.red)
    }
    .bySubTitleLabel { lab in
        lab.byText("image -> title -> subtitle")
            .byTextColor(JobsCor.blue)
    }
    /// 前景图：内部 foregroundImageView（链式不丢 self）
    .byForegroundImageView { iv in
        iv.byContentMode(.scaleAspectFill)
            .byClipsToBounds()
            .jobs_setImage("https://picsum.photos/200?random=111",
                           fallback: "Ani".img,
                           preferredLoader: .kingfisher)
    }
    /// 背景图：JobsButton 自己是 UIImageView
    .byContentMode(.scaleAspectFill)
    .byClipsToBounds()
    .jobs_setImage("https://picsum.photos/600/200?random=11",
                   fallback: "Ani".img,
                   preferredLoader: .kingfisher)
    .byImageTitleSpacing(6)
    .byTitleSubtitleSpacing(2)
    .byContentInsets(.zero)
    .byForegroundImageFixedSize(true)
    .addTapActionAppend { (_: UIView) in
        print("btn1 tap #1")
        "点击了悬浮按钮：上图下文（tap #1）".toast
    }
    .addTapActionAppend { (_: UIView) in
        print("btn1 tap #2 (append)")
        "点击了悬浮按钮：上图下文（tap #2 叠加）".toast
    }
    .addLongPressActionAppend { gr in
        guard gr.state == .began else {
            return
        }
        print("btn1 longPress #1 began")
        "长按了悬浮按钮：上图下文（longPress #1）".toast
    }
    .addLongPressActionAppend { gr in
        guard gr.state == .began else {
            return
        }
        print("btn1 longPress #2 began (append)")
        "长按了悬浮按钮：上图下文（longPress #2 叠加）".toast
    }
    .byBorderColor(JobsCor.cyan)
    .byBorderWidth(0.5)
    .byMasksToBounds(YES)
    .byClipsToBounds(YES)
    .byCornerRadius(8.h)
    .byAddTo(view) { [unowned self] make in
        make.top.equalTo(self.hintLabel.snp.bottom).offset(18)
        make.left.equalToSuperview().offset(horizontalInset)
        make.right.equalToSuperview().inset(horizontalInset)
        make.height.equalTo(itemHeight)
    }
```

#### 3.2.4、<a id="swift-gestures">对`UIGestureRecognizer`手势的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<p align="center">
  <img src="./assets/image-20251206153407706.png" width="45%">
  <img src="./assets/image-20251206153439484.png" width="45%">
</p>

* 绕过<font color=red>**@selector**</font>和**Target**，只关心加载的视图对象，以及响应方法

  一个识别器只装一次。`jobs_addGesture` 返回识别器，可继续配置手势。`jobs_addGestureRetView` 返回原视图，可以继续装配子视图。直接按视图绑定时用 `addTapAction` 等，保留已有处理时选带 `Append` 的重载，解除时用 `removeTapAction()` 等。

  * ```swift
    // MARK: - 点击 Tap
    view.jobs_addGesture(UITapGestureRecognizer.byConfig { gr in
            print("Tap 触发 on: \(String(describing: gr.view))")
        }
        .byTaps(2)                       // 双击
        .byTouches(1)                    // 单指
        .byCancelsTouchesInView(true)
        .byEnabled(true)
        .byName("customTap"))
    ```

  * ```swift
    // MARK: - 长按 LongPress
    view.jobs_addGesture(UILongPressGestureRecognizer.byConfig { gr in
            if gr.state == .began {
                print("长按开始")
            } else if gr.state == .ended {
                print("长按结束")
            }
        }
        .byMinDuration(0.8)              // 最小按压时长
        .byMovement(12)                  // 允许移动距离
        .byTouches(1))                   // 单指
    ```

  * ```swift
    // MARK: - 拖拽 Pan
    view.jobs_addGesture(UIPanGestureRecognizer.byConfig { gr in
            guard let gesture = gr as? UIPanGestureRecognizer else {
                return
            }
            let p = gesture.translation(in: gr.view)
            if gr.state == .changed {
                print("拖拽中: \(p)")
            } else if gr.state == .ended {
                print("拖拽结束")
            }
        }
        .byMinTouches(1)
        .byMaxTouches(2)
        .byCancelsTouchesInView(true))
    ```

  * ```swift
    // MARK: - 轻扫 Swipe（单方向）
    view.jobs_addGesture(UISwipeGestureRecognizer.byConfig { _ in
            print("👉 右滑触发")
        }
        .byDirection(.right)
        .byTouches(1))
    // MARK: - 轻扫 Swipe（多方向）
    let swipeContainer = UIView.jobsMake { _ in }
        .byAddTo(view) { make in
            make.edges.equalToSuperview()
        }
    swipeContainer.jobs_addGesture(UISwipeGestureRecognizer.byConfig { _ in
            print("← 左滑")
        }
        .byDirection(.left))
    swipeContainer.jobs_addGesture(UISwipeGestureRecognizer.byConfig { _ in
            print("→ 右滑")
        }
        .byDirection(.right))
    swipeContainer.jobs_addGesture(UISwipeGestureRecognizer.byConfig { _ in
            print("↑ 上滑")
        }
        .byDirection(.up))
    swipeContainer.jobs_addGesture(UISwipeGestureRecognizer.byConfig { _ in
            print("↓ 下滑")
        }
        .byDirection(.down))
    ```

  * ```swift
    // MARK: - 捏合 Pinch
    view.jobs_addGesture(UIPinchGestureRecognizer.byConfig { _ in }
        .byOnScaleChange { gr, scale in
            if gr.state == .changed {
                print("缩放比例: \(scale)")
            }
        }
        .byScale(1.0))
    ```

  * ```swift
    // MARK: - 旋转 Rotate
    view.jobs_addGesture(UIRotationGestureRecognizer.byConfig { _ in }
        .byOnRotationChange { gr, r in
            if gr.state == .changed {
                print("旋转角度(弧度): \(r)")
            }
        }
        .byRotation(0))
    ```

  * ```swift
    // MARK: - 直接设置手势（已锚定视图）
    UIView.jobsMake { _ in }
        .addTapAction(taps: 1) { gr in
            print("点击 \(String(describing: gr.view))")
        }
        .addLongPressAction { gr in
            if gr.state == .began {
                print("长按开始")
            }
        }
        .addPanAction { gr in
            guard let gesture = gr as? UIPanGestureRecognizer else {
                return
            }
            let p = gesture.translation(in: gr.view)
            print("拖拽中: \(p)")
        }
        .addPinchAction { gr in
            guard let gesture = gr as? UIPinchGestureRecognizer else {
                return
            }
            let scale = gesture.scale
            print("缩放比例：\(scale)")
        }
        .addRotationAction { gr in
            guard let gesture = gr as? UIRotationGestureRecognizer else {
                return
            }
            let rotation = gesture.rotation
            print("旋转角度：\(rotation)")
        }
        .byAddTo(view) { make in
            make.edges.equalToSuperview()
        }
    ```

#### 3.2.5、<a id="swift-text-view">对`UITextView`的封装（含输入监控过滤）</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsTextInputObserver](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseDefines@Pods/JobsBaseObserver.swift) 在代理方法中先判断输入是否允许。`byOnInput(limit:)` 的六个参数依次如下。

| 参数 | 看什么 |
| --- | --- |
| `char` | 本次替换片段。删除、回车及组合输入提交时可能为空。 |
| `value` | 本次判定后的值。允许时是拟提交文本，被拒绝时保留原值。做字数和提交条件判断时用它。 |
| `mode` | `.normal`、`.space`、`.delete` 或 `.return`。单独输入一个空格时，当前 `UITextField` 观察器会拦截，`UITextView` 允许。 |
| `isLimited` | `value.count` 是否已达到有效上限。未设限时返回 `false`。 |
| `text` | 回调时控件已有的文本。普通输入在 `shouldChange` 中回调，系统可能尚未提交这次修改。 |
| `tv` / `field` | 原控件。组合输入时先保留候选文本，提交后再按上限处理。 |

`UITextView` 已设 `byHintLimit` 时优先使用提示上限。要彻底取消限制，先 `byHintLimitOff()`，再 `byOnInputUnlimited()`。

* 输入监控 + 退格监控

  ```swift
  private lazy var tv1: UITextView = UITextView.jobsMake { _ in }
      .byFont(JobsFont.systemFont(ofSize: 16))
      .byKeyboardType(.default)
      .byEditable(true)
      .bySelectable(true)
      .byTextContainerInset(UIEdgeInsets(top: 8,
                                          left: 10,
                                          bottom: 8,
                                          right: 10))
      .byRoundedBorder(color: JobsCor.systemGray4,
                       width: 1,
                       radius: 8)
      .byPlaceHolder("哈哈哈哈".tr)
      .byPlaceHolderCor(JobsCor.systemBlue)
      .byPlaceHolderFont(JobsFont.boldSystemFont(ofSize: 15))
      .byHintLimit(12) { lb in
          lb.byFont(JobsFont.monospacedDigitSystemFont(ofSize: 11,
                                                          weight: .semibold))
              .byTextColor(JobsCor.red)
      }
      .byOnInput(limit: 12) { _, value, mode, isLimited, text, _ in
          print("输入方式", mode,
                "回调时控件字数", text.count,
                "本次判定后字数", value.count,
                "达到上限", isLimited)
      }
      .byBeginEditing { _ in
          print("开始编辑")
      }
      .byEndEditing { value in
          print("最终字数", value.count)
      }
      .byAddTo(contentView) { [unowned self] make in
          make.top.equalTo(contentView.safeAreaLayoutGuide.snp.top).offset(8)
          make.left.equalToSuperview().offset(16)
          make.right.equalToSuperview().offset(-16)
          make.height.equalTo(100)
      }
  ```

* 配合富文本

  ```swift
  private lazy var tvRed = UITextView.jobsMake { _ in }
      .byAttributedText(JobsRichText.make([
          JobsRichRun(.text("🔴 自定义红色链接"))
              .font(JobsFont.systemFont(ofSize: 15))
              .color(JobsCor.secondaryLabel),
          JobsRichRun(.text(" Apple 官网"))
              .link("https://www.apple.com"),
          JobsRichRun(.text("\n客服电话 400-123-4567"))
              .font(JobsFont.systemFont(ofSize: 15))
      ]))
      .byEditable(false)
      .bySelectable(true)
      .byDataDetectorTypes([.link, .phoneNumber])
      .byLinkTextAttributes([.foregroundColor: JobsCor.systemRed,
                             .underlineStyle: NSUnderlineStyle.single.rawValue])
      .byTextContainerInset(.init(top: 8,
                                  left: 10,
                                  bottom: 8,
                                  right: 10))
      .byRoundedBorder(color: JobsCor.systemGray4,
                       width: 1,
                       radius: 8)
      .byAddTo(view) { [unowned self] make in
          make.top.equalTo(self.tvBlue.snp.bottom).offset(12)
          make.left.right.equalToSuperview().inset(16)
          make.height.equalTo(72)
      }
  ```

#### 3.2.6、<a id="swift-text-field">对`UITextField`输入框的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-27" data-jobs-toc="v2">3.2.6.1、利用分类，对`UITextField`输入框的封装（含输入监控过滤） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

先绑定业务代理，再安装输入监听。示例只读输入状态，避免在 `shouldChange` 期间写回控件。邮箱在结束编辑时去掉首尾空白。密码与邮箱的长度是演示值，实际限制由业务决定。

* 密码输入框

  ```swift
  /// 密码输入框
  private lazy var passwordTF: UITextField = UITextField.jobsMake { _ in }
      .byPlaceholder("请输入密码")
      .byFont(JobsFont.systemFont(ofSize: 16))
      .byTextColor(JobsCor.label)
      .byKeyboardType(.default)
      .byReturnKeyType(.done)
      .byClearButtonMode(.whileEditing)
      .byDelegate(self)
      .byLeftView(UIView.jobsMake { _ in }
          .bySize(CGSize(width: 12,
                         height: 1)))
      .byLeftViewMode(.always)
      .bySecureTextEntry(true)
      .byOnInput(limit: 64) { _, _, _, limited, _, _ in
          if limited {
              print("已达到输入长度上限")
          }
      }
      .byBorderColor(JobsCor.cyan)
      .byBorderWidth(0.5)
      .byMasksToBounds(YES)
      .byClipsToBounds(YES)
      .byCornerRadius(8.h)
      .byAddTo(view) { [unowned self] make in
          make.top.equalTo(emailTF.snp.bottom).offset(16)
          make.left.right.height.equalTo(emailTF)
      }
  ```

* 邮箱输入框

  ```swift
  /// 邮箱输入框
  private lazy var emailTF: UITextField = UITextField.jobsMake { _ in }
      .byPlaceholder("请输入邮箱")
      .byFont(JobsFont.systemFont(ofSize: 16))
      .byTextColor(JobsCor.label)
      .byKeyboardType(.emailAddress)
      .byReturnKeyType(.next)
      .byClearButtonMode(.whileEditing)
      .byDelegate(self)
      .byLeftView(UIView.jobsMake { _ in }
          .bySize(CGSize(width: 12,
                         height: 1)))
      .byLeftViewMode(.always)
      .byOnInput(limit: 128) { _, value, _, limited, _, _ in
          print("达到上限", limited,
                "是否含 @", value.contains("@"))
      }
      .byEndEditing { [weak self] value in
          let trimmed = value.byTrimmed
          if trimmed != value {
              self?.emailTF.byText(trimmed)
          }
      }
      .byBorderColor(JobsCor.cyan)
      .byBorderWidth(0.5)
      .byMasksToBounds(YES)
      .byClipsToBounds(YES)
      .byCornerRadius(8.h)
      .byAddTo(view) { [unowned self] make in
          make.left.equalToSuperview().offset(16)
          make.right.equalToSuperview().offset(-16)
          make.height.equalTo(44)
          if view.jobs_hasVisibleTopBar() {
              make.top.equalTo(self.gk_navigationBar.snp.bottom).offset(10)
          } else {
              make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
          }
      }
  ```

##### <span id="jobs-toc-heading-28" data-jobs-toc="v2">3.2.6.2、组合输入控件 ➤ `JobsTextField` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> [JobsTextField](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsInheritance@Pods/UITextField/JobsTextField.swift) 继承 `UIImageView`，内部才是 `UITextField`。输入行为放进 `byTextFieldConfig`，内边距、圆角和外框设置在父视图。`byInsetHorizontal` / `byInsetVertical` 可换成四个方向的独立入口。

```swift
private lazy var titleTF: JobsTextField = JobsTextField().byTextFieldConfig { field in
    field.byPlaceholder("请输入内容（必填）".tr)
        .byPlaceholderFont(.PingFangSC.Regular(14))
        .byPlaceholderColor(JobsCor.placeholderText)
        .byFont(.PingFangSC.Regular(14))
        .byTextColor(JobsCor.label)
        .byKeyboardType(.default)
        .byReturnKeyType(.next)
        .byClearButtonMode(.never)
        .byRightView(UIButton.sys()
            .bySize(CGSize(width: 24,
                           height: 24))
            .byImage("xmark.circle.fill".sysImg)
            .onTap { [weak field] _ in
                field?.byText("")
            })
        .byRightViewMode(.whileEditing)
        .byBeginEditing { [weak self] _ in
            self?.titleTF.byBorderColor(JobsCor.systemBlue)
        }
        .byOnInput(limit: nil) { _, value, _, _, _, _ in
            print("是否可以提交", !value.byTrimmed.isEmpty)
        }
        .byEndEditing { [weak self] _ in
            self?.titleTF.byBorderColor(JobsCor.separator)
        }
}
    .byInsetHorizontal(12)
    .byInsetVertical(14)
    .byBorderColor(JobsCor.separator)
    .byBorderWidth(0.5)
    .byClipsToBounds(true)
    .byCornerRadius(4)
    .byAddTo(view) { make in
        make.left.right.equalToSuperview().inset(16)
        make.centerY.equalToSuperview()
        make.height.equalTo(52)
    }
```

#### 3.2.7、<a id="swift-image-view">对 `UIImageView` 的封装（本地资源、网络图片与复用）</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[图片加载入口](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIImageView/UIImageView+自研骨架屏呼吸占位效果Shimmer.swift) 统一接收本地名或网络地址。`preferredLoader` 默认 `.automatic`，也可以选 `.kingfisher`、`.sdwebimage` 或 `.urlSession`。下面三张图同属一条滚动内容链。

- 默认开启骨架占位并清掉旧图。要先显示指定图片，用 `byImage` 后传 `shimmerConfig: nil`。`fallback` 只在加载失败时使用，`targetSize` 用于指定目标尺寸。
- 新请求会取消当前加载。复用时先 `jobs_cancelImageLoad()`，再重置显示内容。需要强制刷新用 `forceRefresh: true`，淡入时长 `fade` 默认 0.25 秒。
- 图片视图用 `addTapAction`、`addLongPressAction`。只需要取得 `UIImage` 的异步写法见[字符串加载图片](#swift-image-string)。

* `UIImageView`@**字符串本地图**

  ```swift
  private lazy var localImgView = UIImageView.jobsMake { _ in }
      .byImage("Ani".img)
      .byContentMode(.scaleAspectFill)
      .byClipsToBounds()
      .byUserInteractionEnabled(true)
      .addTapAction { (imageView: UIImageView) in
          print("单击图片", imageView)
      }
      .addLongPressAction(minimumPressDuration: 0.8) { gesture in
          if gesture.state == .began {
              "长按开始".tr.toast
          } else if [.ended, .cancelled, .failed].contains(gesture.state) {
              "长按结束".tr.toast
          }
      }
      .byAddTo(scrollView) { [unowned self] make in
          make.top.equalTo(self.scrollView.contentLayoutGuide.snp.top).offset(10)
          make.left.right.equalTo(self.scrollView.frameLayoutGuide).inset(20)
          make.height.equalTo(180)
      }
  ```

* `UIImageView`**字符串网络图**@[**Kingfisher**](https://github.com/onevcat/Kingfisher)

  ```swift
  private lazy var asyncImgView = UIImageView.jobsMake { _ in }
      .byContentMode(.scaleAspectFill)
      .byClipsToBounds()
      .jobs_setImage("https://picsum.photos/600/300",
                     preferredLoader: .kingfisher)
      .byAddTo(scrollView) { [unowned self] make in
          make.top.equalTo(self.localImgView.snp.bottom).offset(20)
          make.left.right.equalTo(self.localImgView)
          make.height.equalTo(180)
      }
  ```

* `UIImageView`**网络图**（失败兜底图）@[**Kingfisher**](https://github.com/onevcat/Kingfisher)

  ```swift
  private lazy var wrapperImgView = UIImageView.jobsMake { _ in }
      .byContentMode(.scaleAspectFill)
      .byClipsToBounds()
      .byImage("Ani".img)
      .jobs_setImage("https://picsum.photos/600/301",
                     fallback: "exclamationmark.triangle".sysImg,
                     shimmerConfig: nil,
                     preferredLoader: .kingfisher,
                     targetSize: CGSize(width: 300,
                                        height: 180))
      .byAddTo(scrollView) { [unowned self] make in
          make.top.equalTo(self.asyncImgView.snp.bottom).offset(20)
          make.left.right.equalTo(self.asyncImgView)
          make.height.equalTo(180)
          make.bottom.equalTo(self.scrollView.contentLayoutGuide.snp.bottom).inset(20)
      }
  ```

#### 3.2.8、<a id="swift-collection-view">对`UICollectionView`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

![image-20251206153328096](./assets/image-20251206153328096.png)

* 这个例子使用[集合视图闭包代理](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UICollectionView/UICollectionView.swift)。`byTarget(self)` 已装好数据源与代理转发，随后绑定条目数、出队、点击。条数和渲染始终读同一个 `items`，首次显示可用 `collectionView.byReloadData()` 评估空态。
* [JobsSwiftRefresher](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftRefresher@Pods/README.md) 的头、尾、左、右独立收尾。先设动画偏好，再安装对应组件。`.inherit` 继承全局偏好，`.disabled` 关闭对应动画插件。左右使用 `bySideRefresh`，位置只接受 `.left` 和 `.right`。下面用本地数据完成刷新，真实请求在成功、失败或取消后都要结束相应状态。

```swift
private var items: [String] = []

private lazy var flowLayout = UICollectionViewFlowLayout.jobsMake { _ in }
    .byScrollDirection(.vertical)
    .byMinimumLineSpacing(10)
    .byMinimumInteritemSpacing(10)
    .bySectionInset(.init(top: 10,
                          left: 12,
                          bottom: 10,
                          right: 12))

private lazy var collectionView: UICollectionView = UICollectionView(frame: .zero,
                                                                    collectionViewLayout: flowLayout)
    .byRegisterCell(UICollectionViewCell.self)
    .byDragInteractionEnabled(false)
    .byContentInsetTop(8)
    .byAlwaysBounceVertical(true)
    .byAlwaysBounceHorizontal(true)
    .byTarget(self)
    .numberOfItemsInSection { [weak self] _, _, _ in
        return self?.items.count ?? 0
    }
    .cellForItemAt { [weak self] _, list, indexPath in
        let cell = list.byDequeueCell(UICollectionViewCell.self,
                                      for: indexPath)
        let label: UILabel
        if let existing = cell.contentView.viewWithTag(1001) as? UILabel {
            label = existing
        } else {
            label = UILabel.jobsMake { _ in }
                .byTag(1001)
                .byTextAlignment(.center)
                .byAddTo(cell.contentView) { make in
                    make.edges.equalToSuperview()
                }
        }
        label.byText(self?.items[indexPath.item])
        return cell
    }
    .didSelectItemAt { _, list, path in
        list.byDeselectItem(path)
        print("点选", path.item)
    }
    .byEmptyButtonProvider { [weak self] in
        return UIButton.sys()
            .byTitle("暂无数据".tr)
            .bySubTitle("点我填充示例数据".tr)
            .byImage("square.grid.2x2".sysImg)
            .byImagePlacement(.top)
            .onTap { [weak self] _ in
                self?.replaceItems()
            }
    }
    .byEmptyButtonLayout { _, make, host in
        make.centerX.equalTo(host)
        make.centerY.equalTo(host).offset(-40)
        make.width.lessThanOrEqualTo(host).multipliedBy(0.9)
    }
    .setHeaderLottie(.custom(.init(animationName: "LottieLogo1")))
    .setFooterLottie(.disabled)
    .setLeftLottie(.custom(.init(animationName: "9squares_AlBoardman")))
    .setRightLottie(.inherit)
    .enableRefreshHaptics(true)
    .setRefreshSound("Sound.wav")
    .byRefreshHeader(component: JobsDefaultHeader(),
                     container: self,
                     trigger: 66) { [weak self] in
        self?.replaceItems()
    }
    .byRefreshFooter(component: JobsDefaultFooter(),
                     container: self,
                     trigger: 66) { [weak self] in
        guard let self else {
            return
        }
        let first = self.items.count + 1
        if first <= 60 {
            self.items += (first...min(first + 11, 60)).map {
                "Item \($0)"
            }
        }
        self.collectionView.byReloadData()
            .switchRefreshFooter(to: self.items.count >= 60 ? .noMoreData : .normal)
    }
    .bySideRefresh(with: JobsDefaultLeftRefresher(),
                   container: self,
                   at: .left,
                   trigger: 70) { [weak self] in
        self?.items.reverse()
        self?.collectionView.byReloadData()
            .switchSideRefresh(.left,
                               to: .normal)
    }
    .bySideRefresh(with: JobsDefaultRightRefresher(),
                   container: self,
                   at: .right,
                   trigger: 70) { [weak self] in
        self?.replaceItems()
        self?.collectionView.switchSideRefresh(.right,
                                               to: .normal)
    }
    .byAddTo(view) { make in
        make.edges.equalToSuperview()
    }

private func replaceItems() {
    items = (1...12).map {
        "Item \($0)"
    }
    collectionView.byReloadData()
        .switchRefreshHeader(to: .normal)
        .switchRefreshFooter(to: .normal)
}
```

**把左右刷新改成翻页。** 上例左侧反转数组，右侧重置数据。实际翻页时，让 `bySideRefresh` 的 `.left` 请求上一页，`.right` 请求下一页。例如当前是第 3 页，从右侧加载第 4 页失败，仍应显示第 3 页，重试也仍请求第 4 页。等请求成功后再替换 `items`、更新页码并调用 `byReloadData()`。成功、失败或取消都要结束发起侧的刷新，左侧用 `switchSideRefresh(.left, to: .normal)`，右侧用 `switchSideRefresh(.right, to: .normal)`。首尾页分别判断是否还有数据。

**改用协议时**，保留布局、注册、空态和刷新。把 `byTarget` 及三个数据源和选择闭包换成 `byDataSource(self)`、`byDelegate(self)`，控制器遵循 `UICollectionViewDataSource` 和 `UICollectionViewDelegateFlowLayout`，再实现下列方法。两种方案不要叠加。

```swift
/// UICollectionViewDataSource
func numberOfSections(in collectionView: UICollectionView) -> Int {
    return 1
}

func collectionView(
    _ collectionView: UICollectionView,
    numberOfItemsInSection section: Int
) -> Int {
    return items.count
}

func collectionView(
    _ collectionView: UICollectionView,
    cellForItemAt indexPath: IndexPath
) -> UICollectionViewCell {
    let cell: UICollectionViewCell = collectionView.byDequeueCell(UICollectionViewCell.self,
                                                                  for: indexPath)
    let label: UILabel
    if let exist = cell.contentView.viewWithTag(1001) as? UILabel {
        label = exist
    } else {
        label = UILabel.jobsMake { _ in }
            .byNumberOfLines(1)
            .byTextAlignment(.center)
            .byFont(JobsFont.systemFont(ofSize: 16,
                                        weight: .medium))
            .byTextColor(JobsCor.label)
            .byTag(1001)
            .byAddTo(cell.contentView) { make in     // ✅ 加到 contentView
                make.edges.equalToSuperview().inset(8)
            }

        /// 背景 & 圆角（只需设一次）
        cell.contentView.byBackgroundColor(JobsCor.secondarySystemBackground)
            .byCornerRadius(10)
            .byMasksToBounds(true)
    }

    label.byText(items[indexPath.item])
    return cell
}
```

```swift
/// UICollectionViewDelegate
func collectionView(
    _ collectionView: UICollectionView,
    didSelectItemAt indexPath: IndexPath
) {
    print("✅ didSelect Item: \(indexPath.item)")
    collectionView.byDeselectItem(indexPath)
}
```

```swift
/// UICollectionViewDelegateFlowLayout
func collectionView(
    _ collectionView: UICollectionView,
    layout collectionViewLayout: UICollectionViewLayout,
    sizeForItemAt indexPath: IndexPath
) -> CGSize {
    /// 计算 2 列卡片宽度（考虑 sectionInset / interItemSpacing）
    guard let layout = collectionViewLayout as? UICollectionViewFlowLayout else {
        return CGSize(width: 100,
                      height: 60)
    }
    let inset = layout.sectionInset
    let spacing = layout.minimumInteritemSpacing
    let columns: CGFloat = 2
    let totalH = inset.left + inset.right + (columns - 1) * spacing
    let w = floor((collectionView.bounds.width - totalH) / columns)
    return CGSize(width: w,
                  height: 64)
}
```

#### 3.2.9、<a id="swift-table-view">对`UITableView`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

* [表格闭包代理](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UITableView/UITableView.swift) 与集合视图一样由 `byTarget` 安装。`byRegisterCell` 和 `byDequeueReusableCell(withType:for:)` 使用同一个类。先更新 `rows`，再 `byReloadData()`，最后复位头部及尾部。
* 这里演示按钮自己提供 `byEmptyLayout`，上一节演示列表的 `byEmptyButtonLayout`。下拉换一批数据，尾部没有下一页时切换到 `.noMoreData`。侧拉和动画配置同上一节，表格的回调操作自身。

```swift
private var rows: [String] = []

private lazy var tableView: UITableView = UITableView(frame: .zero,
                                                     style: .insetGrouped)
    .byRegisterCell(UITableViewCell.self)
    .byNoContentInsetAdjustment()
    .bySeparatorStyle(.singleLine)
    .byNoSectionHeaderTopPadding()
    .byContentInsetTop(8)
    .byExpandVerticalScrollDistance(200)
    .byTableHeaderView(UIView.jobsMake { _ in }
        .byHeight(65)
        .byBackgroundColor(JobsCor.clear))
    .byTarget(self)
    .numberOfRowsInSection { [weak self] _, _, _ in
        return self?.rows.count ?? 0
    }
    .cellForRowAt { [weak self] _, list, path in
        return list.byDequeueReusableCell(withType: UITableViewCell.self,
                                          for: path)
            .byText(self?.rows[path.row])
            .byAccessoryType(.disclosureIndicator)
    }
    .didSelectRowAt { _, list, path in
        list.byDeselectRow(path)
        print("点选", path.row)
    }
    .byEmptyButtonProvider { [weak self] in
        return UIButton.sys()
            .byTitle("暂无数据".tr)
            .bySubTitle("点我填充示例数据".tr)
            .byImage("tray".sysImg)
            .byImagePlacement(.top)
            .onTap { [weak self] _ in
                self?.reloadRows()
            }
            .byEmptyLayout { _, make, host in
                make.center.equalTo(host)
                make.width.lessThanOrEqualTo(host).multipliedBy(0.9)
            }
    }
    .byRefreshHeader(component: JobsDefaultHeader(),
                     container: self,
                     trigger: 66) { [weak self] in
        self?.reloadRows()
    }
    .byRefreshFooter(component: JobsDefaultFooter(),
                     container: self,
                     trigger: 66) { [weak self] in
        self?.tableView.switchRefreshFooter(to: .noMoreData)
    }
    .byAddTo(view) { [unowned self] make in
        if self.view.jobs_hasVisibleTopBar() {
            make.top.equalTo(self.gk_navigationBar.snp.bottom).offset(10)
            make.left.right.bottom.equalToSuperview()
        } else {
            make.edges.equalToSuperview()
        }
    }

private func reloadRows() {
    rows = (1...10).map {
        "Row \($0)"
    }
    tableView.byReloadData()
        .switchRefreshHeader(to: .normal)
        .switchRefreshFooter(to: .normal)
}
```

**改用协议时**，把上例放在 `MenuDemoVC` 中，去掉 `byTarget`、`numberOfRowsInSection`、`cellForRowAt`、`didSelectRowAt`，改用 `byDataSource(self)` 和 `byDelegate(self)`。原播放器菜单里的本地播放、远程播放、视频流和悬浮播放都可以在选中回调按行分发。下面用项目的 `DemoDetailVC` 演示选中后带值进入详情。

```swift
extension MenuDemoVC: UITableViewDataSource,
                      UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return rows.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        return tableView.byDequeueReusableCell(withType: UITableViewCell.self,
                                               for: indexPath)
            .byText(rows[indexPath.row])
            .byAccessoryType(.disclosureIndicator)
    }

    func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        return 64
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.byDeselectRow(indexPath)
        DemoDetailVC().byData(rows[indexPath.row])
            .byPush(self)
    }
}
```

#### 3.2.10、<a id="swift-label">对`UILabel`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 `JobsByUIKit` 的数字动效时先决定显示目标，再配置时间。重复使用同一标签先停止上次动画。下面 `cardView` 是页面上的容器，`cardInset` 为两侧间距。

<img src="./assets/image-20260221234038355.png" alt="image-20260221234038355" style="zoom:50%;" />

##### <span id="jobs-toc-heading-33" data-jobs-toc="v2">3.2.10.1、动效数字标签（内核基于`JobsSwiftTimer`） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
private lazy var valueLabel: UILabel = UILabel.jobsMake { _ in }
    .byTextAlignment(.center)
    .byFont(JobsFont.systemFont(ofSize: 52,
                                weight: .bold))
    .byTextColor(JobsCor.label)
    .byText("0")
    .byNumberOfLines(1)
    /// 配置@数字动效
    .byAnimatedTextNumber(duration: 0.9,
                          minimumInterval: 1.0 / 60.0)
    .byAddTo(cardView) { [unowned self] make in
        make.top.equalToSuperview().offset(24)
        make.left.equalToSuperview().offset(self.cardInset)
        make.right.equalToSuperview().inset(self.cardInset)
    }
```

```swift
valueLabel.byStopAnimatedTextNumber()
    .byAnimatedTextNumber(start: 0,
                          step: nil,
                          duration: 0.9,
                          minimumInterval: 1.0 / 60.0,
                          completion: nil)
    .byStartAnimatedTextNumber("1234.56")
```

##### <span id="jobs-toc-heading-34" data-jobs-toc="v2">3.2.10.2、单行文字溢出滚动 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[JobsSwiftUILabelScrolling](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftUILabelScrolling@Pods/Core/UILabel+Scrolling/UILabel+Scrolling.swift) 直接作用在标签上。`byTextDisplayMode(.scrolling)` 会配置并尝试启动。只调用 `byTextScroll` 时还要 `byStartTextScroll()`。内容未超出单行宽度时保持静止。

```swift
import JobsSwiftUILabelScrolling  // 单行溢出滚动

private lazy var headline = UILabel.jobsMake { _ in }
    .byText("公告内容超出可视宽度才开始滚动".tr)
    .byTextColor(JobsCor.label)
    .byTextDisplayMode(.scrolling,
                       scrollConfiguration: .pingPong(speed: 28))
    .byAddTo(view) { make in
        make.center.equalToSuperview()
        make.width.equalTo(160)
        make.height.equalTo(32)
    }
```

文案、字体或可用宽度改变后调用 `byReloadTextScroll()`。离屏可暂停 `byPauseTextScroll()`，回来后 `byResumeTextScroll()`。复用时用 `byStopTextScroll()` 恢复原始绘制。需要轮播多个可点击元素时看[跑马灯](#swift-marquee)。

#### 3.2.11、<a id="swift-scroll-view">对`UIScrollView`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<img src="./assets/image-20260221234116329.png" alt="image-20260221234116329" style="zoom:50%;" />

竖向滚动时，内容四边连 `contentLayoutGuide`，宽度连 `frameLayoutGuide`。内部第一项连顶，最后一项连底，内容高度才能由约束算出来。横向滚动反过来固定高度。下面的 `bodyView` 可作为表单容器。

```swift
private lazy var scrollView = UIScrollView.jobsMake { _ in }
    .byAlwaysBounceVertical(true)
    .byShowsHorizontalScrollIndicator(false)
    .byKeyboardDismissMode(.onDrag)
    .byAddTo(view) { make in
        make.edges.equalToSuperview()
    }

private lazy var bodyView = UIView.jobsMake { _ in }
    .byAddTo(scrollView) { [unowned self] make in
        make.edges.equalTo(self.scrollView.contentLayoutGuide)
        make.width.equalTo(self.scrollView.frameLayoutGuide)
    }
```

**空态**可以用自定义视图。`byEmptyViewProvider` 接收视图工厂，`byEmptyViewLayout` 负责布局。下面用独立的 `JobsEmptyView`，点按示范重新评估已有数据，网络页面应先发起重试，再在完成回调里重载列表。

```swift
import JobsEmptyView  // 点击重试的占位视图

tableView.byEmptyViewProvider { [weak self] in
    return JobsEmptyView(frame: .zero)
        .byOnTapRetry { [weak self] in
            self?.tableView.byReloadData()
        }
}
    .byReloadData()
```

自动判断依据列表数据源。手动控制可以用 `byReloadEmptyViewManual(isEmpty:)`，恢复自动判断用 `byEmptyAutoDisabled(false)` 与 `byReloadEmptyViewAuto()`。移除自定义提供器用 `byClearEmptyViewProvider()` 或 `byClearEmptyButtonProvider()`。

```swift
private func refreshList() {
    tableView.byEmptyAutoDisabled(false)
        .byReloadData()
        .byReloadEmptyViewAuto()
}
```

#### 3.2.12、<a id="UIAlertController">对`UIAlertController`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 每次操作新建弹框并用 `byPresent(self)` 展示。操作表传入触发按钮 `sender` 作为弹出锚点。重命名示例用动作类型识别确认项，避免依赖翻译后的标题。

* 最简单的 Alert

  ```swift
  UIAlertController.makeAlert("提示".tr,
                              "这是一条简单提示".tr)
      .byAddCancel { _ in
          print("取消")
      }
      .byAddOK { _ in
          print("确认")
      }
      .byPresent(self)
  ```

* 重命名，输入有效时才允许确认

  ```swift
  let renameAlert = UIAlertController.makeAlert("重命名".tr,
                                                "请输入新的名称".tr)
      .byBgImage("唐老鸭".img)
      .byCardBorder(width: 1,
                    color: JobsCor.systemBlue)
      .byAddTextField(placeholder: "新名称".tr,
                      borderWidth: nil,
                      borderColor: nil,
                      cornerRadius: 8) { alert, field, _, _, _ in
          let ok = alert.actions.first { action in
              action.style == .default
          }
          ok?.byEnabled(field.text?.byTrimmedOrNil != nil)
      }
      .byTextFieldOuterBorder(at: 0,
                              width: 1,
                              color: JobsCor.systemBlue,
                              cornerRadius: 10,
                              insets: .init(top: 6,
                                            left: 12,
                                            bottom: 6,
                                            right: 12))
      .byAddCancel { _ in
          print("取消")
      }
      .byAddOK { alert, _ in
          guard let name = alert.textField(at: 0)?.text?.byTrimmedOrNil else {
              return
          }
          print("新名称", name)
      }
      .byTintColor(JobsCor.systemBlue)

  renameAlert.actions.last?.byEnabled(false)
  renameAlert.byPresent(self)
  ```

* 从相机或相册选择

  ```swift
  UIAlertController.makeActionSheet("选择来源", nil)
      .byAddAction(title: "相机") { _ in
          print("camera")
      }
      .byAddAction(title: "相册") { _ in
          print("photos")
      }
      .byAddCancel { _ in
          print("Cancel tapped")
      }
      .byPresent(self,
                 anchor: .view(sender, sender.bounds))
  ```

* 破坏性操作与取消

  ```swift
  UIAlertController.makeActionSheet("操作", nil)
      .byAddDestructive("删除") { _ in
          print("delete")
      }
      .byAddCancel { _ in
          print("Cancel tapped")
      }
      .byPresent(self,
                 anchor: .view(sender, sender.bounds)) // 指定锚点
  ```

#### 3.2.13、<a id="swift-web-view">对`WebView`的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

* [BaseWebView](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsInheritance@Pods/UIWebView/BaseWebView/BaseWebView.swift) 在加载第一个文档前完成数据存储和 `byWebViewConfiguration` 配置。加载中或已有文档时再改创建配置会设置 `lastConfigurationError`。`byURLRewriter` 返回 `nil` 表示不改写，`bySafariFallbackRule` 返回 `false` 表示不外跳。
* [导航和桥接](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsInheritance@Pods/UIWebView/BaseWebView/BaseWebView+ConfigDSL.swift) 分开设置。`byAllowedHosts` 约束访问主机，空数组不限制。`byBridgeAllowedOrigins` 单独列出允许远程桥接的完整来源，包含协议和必要端口。默认只允许本地文件主框架。示例域名需换成业务实际来源。
* `registerMobileAction` 的名字与前端约定一致。下面演示首页、关闭和提示三条消息。登录、安全中心、充值等动作也逐条注册，处理完要回复，不能给任意页面暴露令牌。

  ```swift
  private lazy var web = BaseWebView().byBackgroundColor(JobsCor.clear)
      .byAllowedHosts(["example.com"])
      .byBridgeAllowedOrigins(["https://example.com"])
      .byOpenBlankInPlace(true)
      .byDisableSelectionAndCallout(false)
      .byEphemeralStore()
      .byUserAgentSuffixProvider { _ in
          return nil
      }
      .byURLRewriter { _ in
          return nil
      }
      .bySafariFallbackRule { _ in
          return false
      }
      .byNavBarEnabled(true)
      .byNavBarStyle { style in
          style.byHairlineHidden(false)
              .byBackgroundColor(JobsCor.systemBackground)
              .byTitleAlignmentCenter(true)
      }
      .byNavBarBackButtonProvider {
          return UIButton.sys()
              .byBackgroundColor(JobsCor.clear)
              .byImage("chevron.left".sysImg)
              .byTitle("返回".tr)
              .byTitleFont(JobsFont.systemFont(ofSize: 16,
                                               weight: .medium))
              .byTitleColor(JobsCor.label)
      }
      .byNavBarOnBack { [weak self] in
          self?.goBack(nil)
      }
      .registerMobileAction("navigateToHome") { [weak self] _, reply in
          reply(nil)
          self?.goBack("home")
      }
      .registerMobileAction("closeWebView") { [weak self] _, reply in
          reply(nil)
          self?.goBack(nil)
      }
      .registerMobileAction("showToast") { body, reply in
          if let message = body.stringValue(for: "message") {
              JobsToast.show(text: message)
          }
          reply(nil)
      }
      .byAddTo(view) { make in
          make.edges.equalToSuperview()
      }
      .loadBy("https://example.com")
  ```

* 仅显示网页时使用 `WKWebView.make(configuration:)`。先准备 `WKWebViewConfiguration`，再创建视图，需要脚本时在配置阶段接入 `byUserContentController`。

  如果自有页面需要在文档加载结束时读取标题，先在 `WKUserContentController` 上用 [`byAddUserScript`](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDSL@Pods/WebKit/WKUserContentController.swift) 注册脚本，选择 `.atDocumentEnd`。只处理顶层页面时设 `forMainFrameOnly: true`，再把控制器交给 `byUserContentController`，最后创建网页视图。

  ```swift
  import WebKit

  private lazy var webView = WKWebView.make(configuration: WKWebViewConfiguration.make { config in
      config.byWebsiteDataStore(.nonPersistent())
          .byAllowsInlineMediaPlayback(true)
  })
      .byAddTo(view) { make in
          make.edges.equalToSuperview()
      }
  ```

#### 3.2.14、<a id="swift-popover">带箭头的对话框</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsDialogBox](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsBy3rdTools@Pods/JobsDialogBox.swift) 从触发按钮 `sender` 取得锚点。`byDialogBoxContent` 返回构建器，最后的 `byShowDialogBox(in:)` 才会展示，并返回可选的 `JobsDialogBoxView`。需要主动关闭时保存返回值并调用 `dismiss()`。

```swift
import JobsBy3rdTools  // 箭头对话框

_ = sender.byDialogBoxContent { dialogBoxView in
    UITextView.jobsMake { _ in }
        .byBackgroundColor(JobsCor.clear)
        .byText("昵称修改说明".tr
            .add("\n")
            .add("请勿填写电话号码等联系方式。".tr)
            .add("\n")
            .add("昵称每 30 天可以修改一次。".tr))
        .byTextColor(JobsCor.white)
        .byFont(JobsFont.systemFont(ofSize: 16))
        .byEditable(NO)
        .byAddTo(dialogBoxView) { make in
            make.edges.equalToSuperview()
        }
}
    .byDialogBoxSize(CGSize(width: 260,
                            height: 120))
    .byShownDirection(.bottom)
    .byShowDialogBox(in: view)
```

#### 3.2.15、<a id="swift-timers">对计时器的封装`JobsSwiftTimer`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<img src="./assets/image-20260221234215242.png" alt="image-20260221234215242" style="zoom:50%;" />

* **统一协议**

[协议声明](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTimer@Pods/JobsSwiftTimerProtocol.swift)包含 `requiresMainThreadLifecycle`。下面仅摘录调用方要看的接口，项目直接导入 `JobsSwiftTimer` 即可。

  ```swift
  // MARK: - 统一协议
  public protocol JobsSwiftTimerProtocol: AnyObject {
      /// 计时器当前是否处于运行中
      var isRunning: Bool { get }
      var requiresMainThreadLifecycle: Bool { get }

      /// 启动计时器
      @discardableResult
      func start() -> Self
      /// 暂停计时器
      @discardableResult
      func pause() -> Self
      /// 恢复计时器
      @discardableResult
      func resume() -> Self
      /// 停止并投递一次 tick，随后执行 finish；已停止时不重复投递。
      @discardableResult
      func fireOnce() -> Self
      /// 停止计时器（销毁@无回调）
      @discardableResult
      func stop() -> Self
      /// 注册回调（每 tick 执行一次）
      @discardableResult
      func onTick(_ block: @escaping JobsTimerCallback) -> Self
      /// 注册完成回调（用于一次性定时器或倒计时）
      @discardableResult
      func onFinish(_ block: @escaping JobsTimerCallback) -> Self
  }
  ```

* **使用**

  ```swift
  import JobsSwiftTimer  // 四种计时内核

  private var timer: JobsSwiftTimerProtocol?

  private func startTiming() {
      timer?.stop()
      let config = JobsSwiftTimerConfig(interval: 1,
                                        repeats: true,
                                        queue: .main,
                                        callbackDeliveryPolicy: .coalesceLatest)
      timer = JobsTimer(kind: .gcd,
                        config: config) {
          print("刷新剩余时间")
      }
          .onFinish {
              print("结束")
          }
          .start()
  }

  deinit {
      timer?.stop()
  }
  ```

* **列表多 Timer 与页面生命周期**

  [JobsSwiftTimerMgr](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTimerMgr@Pods/JobsSwiftTimerMgr.swift) 的 `create` 需要非空标识，返回受管句柄，创建后显式 `start()`。默认重名策略是 `.replace`，也可选择 `.keepExisting` 或 `.error`。把页面标识拼入行标识能避免不同页面的同名行相互替换。

  ```swift
  import JobsSwiftTimer     // 计时器协议
  import JobsSwiftTimerMgr  // 标识去重与分组管理

  private let scope = UUID().uuidString
  private var handles: [String: JobsSwiftTimerProtocol] = [:]

  private func bindTimer(rowID: String) throws {
      let key = scope + "." + rowID
      let manager = JobsSwiftTimerMgr.shared
      let timer = try manager.create(kind: .gcd,
                                     identifier: key,
                                     config: .init(interval: 1),
                                     scopeIdentifier: scope) {
          print("刷新行", rowID)
      }
      handles[rowID] = timer
      timer.start()
  }

  private func unbindTimer(rowID: String) {
      guard let handle = handles.removeValue(forKey: rowID) else {
          return
      }
      JobsSwiftTimerMgr.shared.stopAndRemove(identifier: scope + "." + rowID,
                                            expectedTimer: handle)
  }

  deinit {
      JobsSwiftTimerMgr.shared.stopAndRemove(scopeIdentifier: scope)
  }
  ```

  Cell 离屏或复用前，用原模型标识调用 `unbindTimer(rowID:)`。可能异步返回的旧 Cell 应在绑定时保存自己的句柄和 key，再把这对值传给 `stopAndRemove(identifier:expectedTimer:)`，不能临时按 ID 取新句柄。实例不匹配时只停止传入的旧句柄。页面暂停与恢复按作用域进行，手动暂停的 timer 不会因此被重新启动。

  ```swift
  override func viewWillDisappear(_ animated: Bool) {
      super.viewWillDisappear(animated)
      JobsSwiftTimerMgr.shared.pause(scopeIdentifier: scope)
  }

  override func viewWillAppear(_ animated: Bool) {
      super.viewWillAppear(animated)
      JobsSwiftTimerMgr.shared.resume(scopeIdentifier: scope)
  }
  ```

  [宿主列表演示](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@JobsSwiftTimer系列衍生产品/Demo@JobsTimerMgr/Demo@JobsTimerMgr.swift) 中倒计时以模型的结束时刻为准，tick 只触发重新计算。

* **选择计时内核**。`JobsTimerKind` 有 `.gcd`、`.foundation`、`.displayLink`、`.runLoop` 四项。持续视觉更新常用 `.displayLink`，无需 RunLoop 的周期任务可用 `.gcd`。非 GCD 内核按主线程、主 RunLoop 管理。`interval` 默认 1 秒，默认重复，回调默认投递主队列。
* **回调积压**。`callbackDeliveryPolicy` 默认 `.enqueue`，保留有效 tick。繁忙时可选 `.dropIfBusy` 跳过新 tick，或者 `.coalesceLatest` 只保留最近一次。
* **生命周期**。`start()`、`pause()`、`resume()` 对应开始、暂停和恢复。`stop()` 停止且不补发回调。`fireOnce()` 停止并向配置队列异步提交一次 tick，随后调用 finish，已停止时不会重复提交。事件闭包需要访问持有者时弱捕获，结束时解除计时。
* **进度倒计时**。[JobsSwiftTimerCountdown](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTimer@Pods/JobsSwiftTimerCountdown.swift) 按经过时间计算快照，`remaining` 是剩余秒数，`remainingRatio` 是剩余比例。手动中止用 `cancel()`，回到初始状态用 `reset()`。

  ```swift
  private let countdown = JobsSwiftTimerCountdown(duration: 60,
                                                 kind: .displayLink)

  private func startCountdown() {
      countdown.onProgress = { snapshot in
          print(snapshot.remaining,
                snapshot.remainingRatio)
      }
      countdown.onFinished = { _ in
          print("倒计时结束")
      }
      countdown.start()
  }
  ```
* 和我以前用的 [**YYKit**](https://github.com/ibireme/YYKit) 中的 `YYTimer` 相比，这套封装把选择内核、设置步频、处理每次触发与结束事件分别交给调用方。普通轮询只保留必要回调，倒计时页面可以直接消费剩余时间快照。

##### <span id="jobs-toc-heading-40" data-jobs-toc="v2">3.2.15.1、倒计时按钮 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 方案一用 [UIButton 计时扩展](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIButton/UIButton+倒计时.swift)。`total` 传秒数是倒计时，传 `nil` 是正计时。`startTimer` 会停止上一次计时，暂停、继续和停止分别用 `pauseTimer()`、`resumeTimer()`、`stopTimer()`。

  用 `onCountdownTick` 刷新剩余秒数，用 `onTimerStateChange` 根据状态切换“暂停”和“继续”，停止时恢复初始按钮。暂停后可能没有下一次计时回调，按钮状态要在状态变化时更新。

  ```swift
  private lazy var startButton = UIButton.sys()
      .byTitle("开始".tr)
      .byTitleFont(JobsFont.boldSystemFont(ofSize: 22))
      .byTitleColor(JobsCor.white)
      .byBackgroundColor(JobsCor.systemBlue)
      .byCornerRadius(10)
      .onCountdownTick { _, remaining, total, kind in
          print(kind, remaining, total)
      }
      .onTimerStateChange { _, old, new in
          print(old, new)
      }
      .onTap { sender in
          sender.startTimer(total: 60,
                            interval: 1,
                            kind: .gcd) { _ in
              print("开始倒计时")
          }
      }
      .byAddTo(view) { make in
          make.center.equalToSuperview()
          make.height.equalTo(48)
          make.width.equalTo(160)
      }
  ```

* 方案二用 [JobsCountdownButton](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCountdownButton@Pods/UIButton+倒计时.swift)。`byCountdown` 只创建控制器，`byCountdownOnTapAuto()` 才把点按与启动绑定起来。手动启动时直接调用按钮的 `countdownStart()`，停止并还原用 `countdownStop(resetUI: true)` 或 `jobsStopCountdown()`。需要访问底层控制器时再取 `jobsCountdownController`。两套计时不要同时挂到一个按钮上。

  ```swift
  import JobsCountdownButton  // 独立倒计时控制器

  private lazy var countdownButton = UIButton.sys()
      .byTitle("获取验证码".tr)
      .byCountdown { config in
          config.mode = .down(from: 12)
          config.clickableWhileRunning = true
          config.onTapWhileRunning = { _, _ in
              "倒计时进行中".tr.toast
          }
          config.renderConfiguration = { seconds, base in
              var result = base
              result.title = "可点 \(seconds)s"
              return result
          }
      }
      .byCountdownOnTapAuto()
      .byBorderColor(JobsCor.cyan)
      .byBorderWidth(0.5)
      .byClipsToBounds(true)
      .byCornerRadius(8)
      .byMaskedCorners([.layerMinXMinYCorner, .layerMaxXMinYCorner])
      .byAddTo(view) { make in
          make.center.equalToSuperview()
          make.height.equalTo(44)
          make.width.equalTo(160)
      }
  ```

  **验证码发出后再开始倒计时。** 上例演示点按即启动。如果业务要求等短信接口确认成功，保留 `byCountdown`，去掉 `byCountdownOnTapAuto()`，按下面的顺序处理。

  1. 点按时先检查请求是否进行中，再检查 `countdownButton.isCountingDown`。任一条件成立就忽略重复点按。
  2. 请求期间标记为发送中。成功后解除发送中状态，调用 `countdownButton.countdownStart()`。失败或取消时恢复可点状态，允许立即重试。
  3. 切换手机号时取消旧请求或忽略它的迟到回调，调用 `countdownButton.countdownStop(resetUI: true)` 恢复按钮，避免旧号码的回调影响新号码。

##### 3.2.15.2、<span id="swift-marquee">跑马灯（实际展现的控件是按钮）</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsMarqueeView](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsMarqueeView@Pods/JobsMarqueeView.swift) 接收一组按钮，方向是 `.top`、`.bottom`、`.left`、`.right`。连续滚动用 `.continuous(speed:)`，默认内核为 `.displayLink`。布局完成后调用 `upContinuousMarquee.start()`，页面离开时调用 `stop()`。

```swift
private lazy var upContinuousMarquee = JobsMarqueeView().byDirection(.top)
    .byScrollMode(.continuous(speed: 40))
    .byItemSizeMode(.fitContent)
    .byDataSourceButtons((1...3).map { index in
        return UIButton.sys()
            .byBackgroundColor(JobsCor.systemYellow.withAlphaComponent(0.2))
            .byTitle("公告 \(index)")
            .byTitleColor(JobsCor.label)
            .byTitleFont(JobsFont.systemFont(ofSize: 14,
                                             weight: .medium))
            .bySubTitle("更多内容 \(index)")
            .bySubTitleColor(JobsCor.secondaryLabel)
            .bySubTitleFont(JobsFont.systemFont(ofSize: 11))
            .byImage("megaphone.fill".sysImg)
            .byContentEdgeInsets(.init(top: 4,
                                       left: 8,
                                       bottom: 4,
                                       right: 8))
            .byImagePlacement(.leading,
                              padding: 6)
            .byTapSound("Sound.wav")
            .onTap { sender in
                print("公告", index, sender.isSelected)
            }
            .onLongPress(minimumPressDuration: 0.8) { button, gesture in
                button.byAlpha(gesture.state == .began ? 0.6 : 1)
            }
    })
    .byAddTo(scrollView) { [unowned self] make in
        make.top.equalTo(self.scrollView.contentLayoutGuide.snp.top).offset(10)
        make.left.right.equalTo(self.scrollView.frameLayoutGuide).inset(16)
        make.height.equalTo(60)
    }
```

##### <span id="jobs-toc-heading-42" data-jobs-toc="v2">3.2.15.3、轮播图（实际展现的控件是按钮） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

按间隔切换用 `.frequency(interval:)`，默认内核是 `.gcd`。`.fillBounds` 让一页占满容器。`kf_imageURL`、`kf_options` 配置按钮图片，`kf_bgNormalLoad()` 才把图片加载到普通态背景。`banner` 与上一节共用滚动容器，同样需管理 `start()` / `stop()`。

同一张原图如果还要用于详情页，可以在 `kf_options` 中给带缩放处理器的请求加上 `.cacheOriginalImage`，方便其他尺寸复用原图。只有一个固定展示尺寸时，先评估多存一份原图带来的缓存开销。

```swift
import Kingfisher  // 轮播背景图下载选项

private lazy var banner = JobsMarqueeView().byDirection(.left)
    .byScrollMode(.frequency(interval: 3))
    .byItemSizeMode(.fillBounds)
    .byManualScrollEnabled(true)
    .byDataSourceButtons((1...3).map { index in
        return UIButton.sys()
            .byTitle("轮播图 \(index)")
            .byTitleColor(JobsCor.white)
            .bySubTitle("点按查看详情".tr)
            .bySubTitleColor(JobsCor.systemYellow)
            .kf_imageURL("https://picsum.photos/seed/banner\(index)/600/240")
            .kf_placeholderImage("Ani".img)
            .kf_options([
                .processor(DownsamplingImageProcessor(size: CGSize(width: 500,
                                                                   height: 200))),
                .scaleFactor(UIScreen.main.scale),
                .transition(.fade(0.25)),
                .retryStrategy(DelayRetryStrategy(maxRetryCount: 2,
                                                  retryInterval: .seconds(1)))
            ])
            .kf_bgNormalLoad()
            .byTapSound("Sound.wav")
            .onTap { _ in
                print("轮播图", index)
            }
            .onLongPress(minimumPressDuration: 0.8) { button, gesture in
                button.byAlpha(gesture.state == .began ? 0.6 : 1)
            }
    })
    .byAddTo(scrollView) { [unowned self] make in
        make.top.equalTo(self.upContinuousMarquee.snp.bottom).offset(12)
        make.left.right.equalTo(self.upContinuousMarquee)
        make.height.equalTo(180)
        make.bottom.equalTo(self.scrollView.contentLayoutGuide.snp.bottom).inset(20)
    }
```

##### <span id="jobs-toc-heading-43" data-jobs-toc="v2">3.2.15.4、计划任务（内核基于`JobsSwiftTimer`） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[JobsPlan](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTaskCenter@Pods/JobsTaskCenterDefine.swift) 描述调度计划，`do` 返回 `JobsTask`。把需跨回调控制的任务保存为属性，通过 `suspend()`、`resume()` 和 `cancel()` 管理。

```swift
import JobsSwiftTaskCenter

let task = JobsPlan.after(.second * 2).do {
    print("2 秒后执行")
}
print("任务状态", task.lifecycle)
```

##### <span id="jobs-toc-heading-44" data-jobs-toc="v2">3.2.15.5、动态时钟图标（内核基于`JobsSwiftTimer`） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`JobsClockIconView` 只输出无数字、无刻度的时钟图形：时针固定，分针按固定步频绕圆心旋转；默认顺时针，外界可主动传入逆时针和 Timer tick 间隔。

```swift
import JobsImageRotation  // 时钟图标

private lazy var clockIcon = JobsClockIconView(direction: .counterclockwise,
                                              interval: JobsClockIconView.defaultInterval)
    .byTintColor(JobsCor.secondaryLabel)
    .byAddTo(view) { make in
        make.center.equalToSuperview()
        make.size.equalTo(48)
    }

override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    clockIcon.start()
}

override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    clockIcon.stop()
}
```

##### <span id="jobs-toc-heading-45" data-jobs-toc="v2">3.2.15.6、红包雨 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

`JobsLuckyEnvelopeRain` 提供 `RedPacketRainView`。装配后用 `byStart()`、`byPause()`、`byResume()` 驱动。离开时 `byStop(clear: true)` 一并清除场上红包。

```swift
private lazy var rainView = RedPacketRainView.dsl(config: RedPacketRainConfig(spawnInterval: 0.2,
                                                                              minFallDuration: 5.5,
                                                                              maxFallDuration: 8,
                                                                              packetSize: CGSize(width: 44,
                                                                                                 height: 54),
                                                                              maxConcurrentCount: 80,
                                                                              spawnInsets: .init(top: 0,
                                                                                                 left: 10,
                                                                                                 bottom: 0,
                                                                                                 right: 10),
                                                                              tapEnabled: true,
                                                                              packetImage: nil),
                                                  timerKind: .gcd)
    .onPacketTap { [weak self] _, count in
        self?.countLabel.byText("已抢到 \(count) 个")
    }
    .byAddTo(view) { make in
        make.edges.equalToSuperview()
    }
```

##### <span id="jobs-toc-heading-46" data-jobs-toc="v2">3.2.15.7、网络数据的监听 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

![image-20260315180854842](./assets/image-20260315180854842.png)

流量展示在 `JobsSwiftAppTools` 中，普通、富文本视图择一使用。流量监控和等待首个网络数据使用各自的停止入口。观测到流量不代表具体业务请求成功。

* 监听：数据来源 + 上行⬆️ / 下载⬇️

  ```swift
  networkNormalListenerBy(view) // 普通文本
  /// 要显示富文本时，改用 networkRichListenerBy(view)。
  ```

  ```swift
  /// 手动移除
  deinit {
      JobsNetworkTrafficMonitorStop()  /// 停止网络实时监听
  }
  ```

* 监听第一次数据源

  ```swift
  jobsWaitNetworkDataReady(onWiFiReady: {
      print("已检测到 Wi-Fi 流量")
  }, onCellularReady: {
      print("已检测到蜂窝流量")
  })
  ```

  ```swift
  /// 手动移除
  deinit {
      JobsCancelWaitNetworkDataReady()       /// 停止网络数据源监听
  }
  ```

##### <span id="jobs-toc-heading-47" data-jobs-toc="v2">3.2.15.8、旋转的抽奖轮盘 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[LuckyWheelView](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@JobsSwiftTimer系列衍生产品/Demo@抽奖轮盘/LuckyWheelView.swift) 和同目录的 `LuckyWheelStruct.swift` 属于宿主 Demo。复用时同时查看扇区模型与减速计算。

* 配置抽奖轮盘

  ```swift
  private lazy var wheelView: LuckyWheelView = LuckyWheelView()
      .bySegments([
          .init(text: "一等奖".tr,
                textFont: JobsFont.systemFont(ofSize: 12,
                                              weight: .medium),
                textColor: .randomColor,
                backgroundColor: .randomColor,
                placeholderImage: "globe".sysImg,
                imageURLString:"https://picsum.photos/30"),
          .init(text: "二等奖".tr,
                textFont: JobsFont.systemFont(ofSize: 12,
                                              weight: .medium),
                textColor: .randomColor,
                backgroundColor: .randomColor,
                placeholderImage: "plus".sysImg,
                imageURLString:"https://picsum.photos/30"),
          .init(text: "三等奖".tr,
                textFont: JobsFont.systemFont(ofSize: 12,
                                              weight: .medium),
                textColor: .randomColor,
                backgroundColor: .randomColor,
                placeholderImage: "message".sysImg,
                imageURLString:"https://picsum.photos/30"),
          .init(text: "谢谢参与".tr,
                textFont: JobsFont.systemFont(ofSize: 12,
                                              weight: .medium),
                textColor: .randomColor,
                backgroundColor: .randomColor,
                placeholderImage: "tray".sysImg,
                imageURLString:"https://picsum.photos/30"),
      ])
      .byPointerDirection(.right) // 停止锚点作为中奖结果
      .bySpinDuration(3.0)
      .byInitialVelocity(25.0)
      .byPanRotationEnabled(true)
      .onSegmentTap { segment in
          /// 短按和旋转停止后的中奖结果
          toastBy("🍀 短按扇形 \(String(describing: segment.text?.rnl))")
      }
      .onSegmentLongPress { segment, gr in
          if gr.state == .began {
              toastBy("👆 长按开始 \(String(describing: segment.text?.rnl))")
          }
      }
      .byAddTo(view) { make in
          make.center.equalToSuperview()
          make.width.height.equalTo(300)
      }
  ```

* 停止旋转

  ```swift
  wheelView.stopSpin() // 停止
  ```

#### 3.2.16、<a id="swift-progress">进度条</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-49" data-jobs-toc="v2">3.2.16.1、系统进度条 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
/// 进度条（显示剩余/已完成比例，取决于 progressMode）
private lazy var progressView: UIProgressView = UIProgressView.jobsMake { _ in }
    .byProgress(0)
    .byAddTo(view) { [unowned self] make in
        make.centerY.equalToSuperview()
        make.left.equalToSuperview().offset(horizontalInset)
        make.right.equalToSuperview().inset(horizontalInset)
    }
```

##### <span id="jobs-toc-heading-50" data-jobs-toc="v2">3.2.16.2、自定义进度条（内核基于`JobsSwiftTimer`）  ➤ `JobsProgressBar` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
/// 自定义进度条
private lazy var progressView: JobsProgressBar = JobsProgressBar()
    .byDirection(.leftToRight)
    .byValueMode(.countDown)           // 初始：显示为 100→0
    .byTrackColor(JobsCor.systemGray5)        // 你外层灰条在父视图，这里清空即可
    .byTrackHorizontalInset(0)         // ✅ 不要内部留边
    .byTrackVerticalInset(0)           // ✅ 不要内部留边
    .byTrackThickness(nil)             // ✅ 厚度 = JobsProgressBar.height（也就是父视图高度）
    .byAutoHideLabel(true)             // ✅ 小高度自动隐藏 label（12 高会隐藏）
    .byLabelMinVisibleHeight(18)
    .byLabelBackgroundColor(JobsCor.secondarySystemBackground)
    .byLabelFont(JobsFont.monospacedDigitSystemFont(ofSize: 12,
                                                    weight: .medium))
    .byAddTo(view) { [unowned self] make in
        make.centerY.equalToSuperview()
        make.left.equalToSuperview().offset(40.w)
        make.right.equalToSuperview().inset(40.w)
        make.height.equalTo(20.h)
    }
```

#### <a id="swift-snowflake">3.2.17、</a>雪花算法的[**Swift**](https://www.swift.org/)实践 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[SnowflakeSwift](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseTools@Pods/SnowflakeSwift.swift) 按节点复用一个生成器。机房和机器编号各占 5 位，取值 `0...31`。所有生成器共享固定纪元。可失败构造在配置错误时返回 `nil`，`nextID()` 在时钟回拨、时间超界或同毫秒序列用尽时也可能返回 `nil`，交给业务稍后重试。

```swift
private let generator = SnowflakeSwift(validatingPublishMillisecond: 1_662_278_876_498,
                                       IDCID: 4,
                                       machineID: 30)

private func issueID() -> SnowflakeID? {
    guard let generator else {
        print("先检查机房、机器编号和纪元")
        return nil
    }
    return generator.nextID()
}
```

#### 3.2.18、<a id="swift-strings">对字符串的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-53" data-jobs-toc="v2">3.2.18.1、多语言化 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
titleLab.byText("🔑 注册登录".tr)
```

##### <span id="jobs-toc-heading-54" data-jobs-toc="v2">3.2.18.2、通用格式的转换 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[格式转换](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/String/String+格式转换.swift) 中 `toInt()` 转换失败回落到 `0`。需要区分失败和真实的零时用 `intValue()` 或 `Int(text)`。`toDouble(_:_:)` 返回数值，显示固定两位小数还要单独格式化。`toBool()` 会去掉首尾空白并忽略大小写。

```swift
let number = "123".toInt()          // 123
let invalid = "abc".toInt()         // 0
let checked = "abc".intValue()      // nil
let large = "9876543210".toInt64()  // Int64?
print(number, invalid, checked as Any, large as Any)

let price = "1,234.56".toDouble()    // 1234.56
let value = "3.1".toDouble(2,
                           2)
let amount = "123.45".toFloat()
print(price as Any, value as Any, amount as Any)

for input in ["true", "False", "YES", "no", "1", "0", "maybe"] {
    print(input, input.toBool() as Any)
}

let text = "你好".toNSString
let plain = "Hello".rich
let marked = "红色加粗".rich([
    .foregroundColor: JobsCor.red,
    .font: JobsFont.boldSystemFont(ofSize: 18)
])
print(text, plain.string, marked.string)
```

##### 3.2.18.3、<span id="swift-image-string">字符串加载图片资源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

* 取本地图片

  ```swift
  localImageView.byImage("Ani".img)
  ```

* 取网络图片@[**Kingfisher**](https://github.com/onevcat/Kingfisher)

  ```swift
  private func loadCover() async {
      do {
          let image = try await "https://picsum.photos/200/300".kfLoadImage()
          try Task.checkCancellation()
          localImageView.byImage(image)
      } catch is CancellationError {
          return
      } catch {
          localImageView.byImage("Ani".img)
          print("加载失败", error)
      }
  }
  ```

  同一个视图也可以指定 SDWebImage，复用时优先让视图管理加载任务。

  ```swift
  localImageView.jobs_setImage("https://picsum.photos/200",
                               fallback: "Ani".img,
                               preferredLoader: .sdwebimage)
  ```

##### <span id="jobs-toc-heading-56" data-jobs-toc="v2">3.2.18.4、字符串打开 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[系统功能调用](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/String/String+系统功能调用.swift) 在主线程执行。`open` 会尝试补齐 scheme 和编码。完成回调描述系统能否调起，不能据此认定网页加载成功或邮件发送成功。应用内打开页面可使用 `JobsSwiftOpen` 的 `JobsOpenConfiguration`，将 `byCompletion` 与 `byPageLoadCompletion` 分开处理。

```swift
import JobsSwiftOpen  // 打开页面

private func openHelp(_ url: URL) {
    let config = JobsOpenConfiguration().byURL(url)
        .byMode(.inApp)
        .byTitle("帮助".tr)
        .byCompletion { opened in
            print("页面已打开", opened)
        }
        .byPageLoadCompletion { result in
            switch result {
            case .success:
                print("网页加载成功")
            case .failure:
                print("网页加载失败")
            }
        }
    JobsOpen.shared.open(config,
                         from: self)
}
```

* 打开网站 / **`Scheme`**（带参）

  ```swift
  "www.baidu.com".open()
  "https://example.com/search?q=中文 关键词".open()
  ```

* 打电话（仅支持真机）

  ```swift
  "13434343434".call()
  ```

* 发邮件（带参）

  ```swift
  "test@qq.com".mail()
  ```

  ```swift
  "support@example.com".mail(subject: "反馈".tr,
                             body: "请描述遇到的问题".tr)
  ```

  ```swift
  "a@example.com,b@example.com".mail(subject: "日报".tr,
                                    body: "<b>今日进展</b><br/>完成示例验证",
                                    isHTML: true,
                                    cc: ["pm@example.com"],
                                    bcc: ["archive@example.com"]) { result in
      print("发送结果", result)
  }
  ```

##### <span id="jobs-toc-heading-57" data-jobs-toc="v2">3.2.18.5、🍡 字符串取色🎨（校验规定格式） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[String+取色](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/String/String+取色.swift) 支持 `RGB`、`RRGGBB` 和 `AARRGGBB`，可带 `#` 或 `0x` 前缀。非法值取 `cor` 回退到红色，指定兜底色用 `cor(_:)`。八位颜色的透明度在最前面。

```swift
for input in ["#353a3e", "353a3e", "0x353a3e", "#FFF", "80FF0000", "未知"] {
    print(input, input.isValidHexColor, input.cor)
}

/// 八位颜色优先使用字符串中的 alpha
titleLab.byTextColor("80FF0000".cor(alpha: 1))
    .byBackgroundColor("未知".cor(JobsCor.black))
```

##### 3.2.18.6、<span id="国际化">对全局普通的字符串进行多语言国际化的处理</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[LanguageManager](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/Jobsl10n@Pods/LanguageManager.swift) 通过 `LanguageManager.shared.switchTo("zh-Hans")` 设置语言，`followSystemLanguage()` 恢复跟随系统。`.tr` 适合当场翻译。要随语言刷新，使用支持重译的控件入口，或明确传入 key 和 slot。

```swift
import Jobsl10n  // 语言选择与重译

private func bindTitles() {
    TRBind.bind(btn,
                key: "提交",
                slot: "submit.title") { button, title in
        button.byTitle(title)
    }
    TRBind.bind(btn,
                key: "确认",
                slot: "submit.subtitle") { button, subtitle in
        button.bySubTitle(subtitle)
    }
}

private func removeSubtitleBinding() {
    TRAutoRefresh.unbind(btn,
                         slot: "submit.subtitle")
}
```

同一个对象、同一个 `slot` 重绑会替换原回调。上例只解除副标题，主标题仍会响应。若使用 `TRBind.bind(_:translated:slot:apply:)`，应当场传入 `.tr` 的结果。提前缓存的字符串用显式 key 更合适。

##### 3.2.18.7、<span id="富文本">富文本相关</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsTextTools](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsTextTools@Pods/JobsRichText.swift) 负责组合文字、段落与附件。下面的 `runs` 和 `ps` 从配置层选一组。`UITextView.richTextBy` 会写入富文本、关闭编辑和滚动并清空自动检测类型，返回 `Void`。需要继续点下去时用 `byAttributedText`。

[UILabel](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDSL@Pods/UIKit/iOS.SDK/UILabel/UILabel+DSL.swift) 接收 `NSAttributedString` 用 `byAttributedString`，接收 `JobsText` 用 `byJobsAttributedText`。`UITextView` 和 `UITextField` 接收 `NSAttributedString` 用 `byAttributedText`。

* 数据层（转换）

  * 把普通字符串**升格**为富文本字符串

    ```swift
    let attributed = "你好".rich
    titleLab.byAttributedString(attributed)
    ```

  * 把富文本字符串**降格**为普通字符串

    ```swift
    let attributed = "你好".rich
    titleLab.byText(attributed.string)
    ```

* UI层（设置）

  * ```swift
    UILabel.jobsMake { _ in }.richTextBy(runs,
                                         paragraphStyle: ps)
    ```

  * ```swift
    UIButton.sys()
        /// 富文本字@设置主标题
        .byRichTitle(JobsRichText.make([
            JobsRichRun(.text("¥99"))
                .font(JobsFont.systemFont(ofSize: 18,
                                          weight: .semibold))
                .color(JobsCor.systemRed),
            JobsRichRun(.text(" /月"))
                .font(JobsFont.systemFont(ofSize: 16))
                .color(JobsCor.white)
        ]))
        /// 富文本字@设置副标题
        .byRichSubTitle(JobsRichText.make([
            JobsRichRun(.text("原价 "))
                .font(JobsFont.systemFont(ofSize: 12))
                .color(JobsCor.white.withAlphaComponent(0.8)),
            JobsRichRun(.text("¥199"))
                .font(JobsFont.systemFont(ofSize: 12,
                                          weight: .medium))
                .color(JobsCor.systemYellow)
        ]))
    ```

  * ```swift
    UITextView.jobsMake { _ in }.richTextBy(runs,
                                            paragraphStyle: ps)
    ```

    ```swift
    let caption = NSMutableAttributedString.jobsMake { _ in }
        .byAdd("🔗 默认蓝色链接 ".rich([.foregroundColor: JobsCor.secondaryLabel]))
        .byAdd("Apple 官网".rich([.link: "https://www.apple.com"]))
        .byAdd("\n客服电话 400-123-4567".rich)
    textView.byAttributedText(caption)
        .byEditable(false)
        .bySelectable(true)
        .byDataDetectorTypes([.link, .phoneNumber])
    ```

  * ```swift
    UITextField.jobsMake { _ in }.richTextBy(runs,
                                             paragraphStyle: ps)
    ```

* 配置层

  * 富文本@图

    ```swift
    let attachment = NSTextAttachment.jobsMake { item in
        item.image = "paperclip".sysImg
    }
    let ps = jobsMakeParagraphStyle { style in
        style.alignment = .center
        style.lineSpacing = 2
    }
    let runs: [JobsRichRun] = [
        JobsRichRun(.attachment(attachment, CGSize(width: 16,
                                                    height: 16))),
        JobsRichRun(.text("  附件说明"))
            .font(JobsFont.systemFont(ofSize: 15))
            .color(JobsCor.secondaryLabel)
    ]
    textView.richTextBy(runs,
                        paragraphStyle: ps)
    ```

  * 下划线和删除线

    ```swift
    /// 段落样式
    let ps = jobsMakeParagraphStyle {
        $0.alignment = .center
        $0.lineSpacing = 6
    }
    /// 富文本配置数组
    let runs: [JobsRichRun] = [
        JobsRichRun(.text("欢迎使用 "))
            .font(JobsFont.systemFont(ofSize: 18))
            .color(JobsCor.secondaryLabel),

        JobsRichRun(.text("JobsRichText "))
            .font(JobsFont.boldSystemFont(ofSize: 18))
            .color(JobsCor.systemBlue)
            .underline(.single,
                       color: JobsCor.systemBlue),

        JobsRichRun(.text("封装示例"))
            .font(JobsFont.systemFont(ofSize: 18))
            .strike(.single,
                    color: JobsCor.systemRed)
    ]
    textView.richTextBy(runs,
                        paragraphStyle: ps)
    ```

  * 超链接

    ```swift
    let ps = jobsMakeParagraphStyle {
        $0.alignment = .center
        $0.lineSpacing = 4
    }

    let runs: [JobsRichRun] = [
        JobsRichRun(.text("如需帮助，请联系 "))
            .font(JobsFont.systemFont(ofSize: 15))
            .color(JobsCor.secondaryLabel),

        JobsRichRun(.text("专属客服"))
            .font(JobsFont.systemFont(ofSize: 15))
            .color(JobsCor.systemBlue)
            .link("click://customer")
    ]
    textView.richTextBy(runs,
                        paragraphStyle: ps)
    ```

  * 富文本点击事件

    * 利用 **`UITextViewDelegate`** 处理点击事件

    在 `RichTextDemoVC` 中先给文本视图设置 `byEditable(false)`、`bySelectable(true)` 与 `byDelegate(self)`。[宿主富文本示例](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@富文本／普通文本处理/Demo@富文本/Demo@富文本.swift) 在 iOS 17 起返回自定义动作，其它链接保留系统默认动作。

      ```swift
      extension RichTextDemoVC: UITextViewDelegate {

          @available(iOS 17.0, *)
          func textView(
              _ textView: UITextView,
              primaryActionFor textItem: UITextItem,
              defaultAction: UIAction
          ) -> UIAction? {
              guard case let .link(url) = textItem.content,
                    url.scheme == "click",
                    url.host == "customer" else {
                  return defaultAction
              }
              return UIAction.make(title: defaultAction.title,
                                   image: defaultAction.image) { [weak self] _ in
                  self?.handleCustomerLink(url)
              }
          }

          @available(iOS, introduced: 10.0, deprecated: 17.0)
          func textView(
              _ textView: UITextView,
              shouldInteractWith url: URL,
              in characterRange: NSRange,
              interaction: UITextItemInteraction
          ) -> Bool {
              guard url.scheme == "click", url.host == "customer" else {
                  return true
              }
              handleCustomerLink(url)
              return false
          }

          private func handleCustomerLink(_ url: URL) {
              print("专属客服", url)
          }
      }
      ```

    * 利用 [**RxSwift**](https://github.com/ReactiveX/RxSwift)/[**RxCocoa**](https://github.com/ReactiveX/RxSwift) 处理点击事件

      如果页面还要用 Rx，把上例 `handleCustomerLink(_:)` 的正文换成 `customerLinks.onNext(url)`，在 `viewDidLoad` 绑定一次。文件顶部导入 `RxSwift`，使用 `BaseVC` 的 `disposeBag`。

      ```swift
      private let customerLinks = PublishSubject<URL>()

      private func bindCustomerLinks() {
          customerLinks.observe(on: MainScheduler.instance)
              .subscribe(onNext: { url in
                  print("专属客服", url)
              })
              .disposed(by: disposeBag)
      }
      ```

* 将不同的数据合二为一 ➤ 普通字符串➕富文本字符串

  * 协议层。这里只摘录 [ViewDataProtocol](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseDefines@Pods/JobsBaseProtocolDefs.swift) 的基本声明，不要重复声明协议或再次让系统类遵循它。

    ```swift
    @MainActor
    public protocol ViewDataProtocol: AnyObject {

        @discardableResult
        func byData(_ data: Any?) -> Self

        func sendResult(_ data: Any?)

        @discardableResult
        func onResult(_ callback: @escaping (Any?) -> Void) -> Self
    }
    ```

  * 应用层。默认实现和具体类型的差别如下。

    | 接收者 | `byData` 如何处理 | 逆向回调 |
    | --- | --- | --- |
    | [UIView](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIView/UIView+传值回调.swift) | 默认原样返回，业务视图自己接收、渲染。 | 在当前对象上保存 `onResult`，`sendResult` 交付给该回调。 |
    | [UIViewController](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIViewController/UIViewController+传值回调.swift) | 默认不保存输入。目标页实现同名方法，先存值，再按生命周期渲染。 | `goBack` 收到非空结果时先发送，再退出页面。 |
    | [UICollectionViewCell](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UICollectionViewCell/UICollectionViewCell+数据渲染.swift) | 默认原样返回。需要展示数据时写具体 Cell 或在数据源中渲染。 | 使用视图回传入口。 |
    | [UITableViewCell](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UITableViewCell/UITableViewCell+数据渲染.swift) | 接受 `JobsBaseCellConfig`，依次处理标题、副标题和图片。传入其它类型不改变当前展示。 | 使用视图回传入口。 |

  * 自定义数据（模型）层 **`JobsBaseCellConfig`**

    * 模型由 `JobsSwiftBaseDefines` 提供，`title`、`detail` 是 `JobsText?`，`image` 是 `UIImage?`，`data` 保存额外业务数据，默认渲染不会自动展示它。

      ```swift
      let config = JobsBaseCellConfig(title: "头像",
                                      detail: JobsText("点击更换".rich),
                                      image: "person.crop.circle".sysImg,
                                      data: "profile.avatar")
      cell.byData(config)
      ```

    * 枚举里面的值的类型是**`JobsText`**

      ```swift
      private enum EditProfileRow: CaseIterable {

          case avatar
          case nickname
          case gender

          var title: JobsText {
              switch self {
              /// 头像编辑入口
              case .avatar:
                  return "头像"
              /// 会员显示名
              case .nickname:
                  return "昵称"
              /// 用户资料
              case .gender:
                  return "性别"
              }
          }

          var detail: JobsText? {
              switch self {
              /// 头像单独用图片展示
              case .avatar:
                  return nil
              /// 限制说明和当前名称用两段富文本
              case .nickname:
                  return JobsText(JobsRichText.make([
                      JobsRichRun(.text("等级达到2级才能修改昵称"))
                          .font(JobsFont.systemFont(ofSize: 14))
                          .color(JobsCor.systemRed),
                      JobsRichRun(.text("Eric"))
                          .font(JobsFont.boldSystemFont(ofSize: 14))
                          .color(JobsCor.secondaryLabel)
                  ]))
              /// 普通文本
              case .gender:
                  return "female"
              }
          }
      }
      ```

  * 数据灌入

    数据源先用 `byRegisterCell(BaseTableViewCellByValue1.self)` 注册，行数取 `EditProfileRow.allCases.count`。下面的代码放在 `tableView(_:cellForRowAt:)` 中。

    ```swift
    let row = EditProfileRow.allCases[indexPath.row]
    let model = JobsBaseCellConfig(title: row.title,
                                   detail: row.detail)
    let profileCell = tableView.byDequeueReusableCell(withType: BaseTableViewCellByValue1.self,
                                                      for: indexPath)
        .byTitleFont(JobsFont.systemFont(ofSize: 16))
        .byDetailTitleFont(JobsFont.systemFont(ofSize: 14))
        .bySelectionStyle(.none)
        .byAccessoryType(.disclosureIndicator)
        .bySeparatorInset(.init(top: 0,
                                left: 16,
                                bottom: 0,
                                right: 16))
        .byData(model)
    return profileCell
    ```

  * <font color=red>**数据解析（核心）**</font>

    * 解析数据到`UILabel`

      ```swift
      titleLab.byJobsAttributedText(EditProfileRow.nickname.detail)
      ```

    * 解析数据到`UITableViewCell`

      ```swift
      let model = JobsBaseCellConfig(title: "昵称",
                                     detail: EditProfileRow.nickname.detail)
      cell.byJobsText(model.title)
          .bySecondaryJobsText(model.detail)
          .byImage(model.image)
      ```


##### <span id="jobs-toc-heading-60" data-jobs-toc="v2">3.2.18.8、条形码 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `Code128 条形码`（可指定目标尺寸；自动无插值放大）

  ```swift
  UIImageView.jobsMake { _ in }.byImage(barContent.code128BarcodeImage(size: CGSize(width: 260,
                                                                                    height: 100)))
  ```

* 生成带底部文字的人类可读 `Code128 条形码`

  ```swift
  UIImageView.jobsMake { _ in }.byImage(barContent.code128ByText(width: 260,
                                                                 barHeight: 100))
  ```

##### <span id="jobs-toc-heading-61" data-jobs-toc="v2">3.2.18.9、二维码 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 纯二维码（中间无Logo）

  ```swift
  UIImageView.jobsMake { _ in }.byImage(qrContent.qrcodeImage(260))
  ```

* 生成带中心 Logo 的二维码

  ```swift
  let code = "https://www.example.com".qrcodeImage(260,
                                                  correction: "H",
                                                  centerLogo: "Ani".img,
                                                  logoRatio: 0.22,
                                                  logoCornerRadius: 10,
                                                  borderWidth: 6,
                                                  borderColor: JobsCor.white)
  UIImageView.jobsMake { _ in }
      .byImage(code)
  ```

##### <span id="jobs-toc-heading-62" data-jobs-toc="v2">3.2.18.10、裁剪 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 去掉首尾空白 / 换行

  ```swift
  let raw = "  Hello World \n"
  let cleaned = raw.byTrimmed
  print(cleaned)  // "Hello World"
  ```

* 裁剪后非空才要这个字符串（否则用 nil）

  ```swift
  let input = "   \n  "              // 仅包含空白和换行
  let value = input.byTrimmedOrNil  // -> nil

  let input2 = "  Jobs  "
  let value2 = input2.byTrimmedOrNil // -> "Jobs"
  print(value as Any, value2 as Any)
  ```

* 判断一个字符串是不是非空的 http/https URL

  ```swift
  let urlString = "  https://example.com/path  "

  if urlString.isNonEmptyHttpURL {
      print("这是一个 http(s) URL")
  } else {
      print("不是合法的 http(s) URL 字符串")
  }
  ```

* 只要 http(s) 字符串，其他一律当 nil

  ```swift
  let input = "  www.example.com  "
  let httpString = input.asHttpURLOrNil   // -> nil

  let input2 = "  https://example.com  "
  let httpString2 = input2.asHttpURLOrNil // -> "https://example.com"
  print(httpString as Any, httpString2 as Any)
  ```

#### 3.2.19、<a id="swift-events">对点击事件的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-64" data-jobs-toc="v2">3.2.19.1、封装在`UIControl` 层的点击事件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 开关状态

  ```swift
  private lazy var toggle: UISwitch = UISwitch.jobsMake { _ in }
      .onJobsChange { (sw: UISwitch) in
          print("开关状态：\(sw.isOn)")
      }
  ```

* 选择日期

  ```swift
  private lazy var datePicker: UIDatePicker = UIDatePicker.jobsMake { _ in }
      .byDatePickerMode(.date)
      .onJobsChange { (picker: UIDatePicker) in
          print("选择日期：\(picker.date)")
      }
  ```

* 滑块值

  ```swift
  private lazy var slider: UISlider = UISlider.jobsMake { _ in }
      .onJobsChange { (slider: UISlider) in
          print("滑块值：\(slider.value)")
      }
  ```

* 输入内容变化

  ```swift
  private lazy var textField: UITextField = UITextField.jobsMake { _ in }
      .onJobsEvent(.editingChanged) { (tf: UITextField) in
          print("已经填写", tf.hasText)
      }
  ```

* 分段选择

  ```swift
  private lazy var kindSeg: UISegmentedControl = UISegmentedControl(items: ["Foundation", "GCD", "DisplayLink", "RunLoopCore"])
      .bySelectedSegmentIndex(0)
      .byAddTo(view) { [unowned self] make in
          make.top.equalTo(self.view.safeAreaLayoutGuide.snp.top).offset(16)
          make.left.right.equalToSuperview().inset(16)
          make.height.equalTo(34)
      }
      .onJobsChange { [weak self] (_: UISegmentedControl) in
          self?.onKindChanged()
      }
  ```

##### <span id="jobs-toc-heading-65" data-jobs-toc="v2">3.2.19.2、**封装在`UIButton` 层的点击事件** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
UIButton.sys().byTitle("提交".tr)
    .onTap { sender in
        sender.byToggleSelected()
    }
    .byAddTo(view) { make in
        make.center.equalToSuperview()
    }
```

##### <span id="jobs-toc-heading-66" data-jobs-toc="v2">3.2.19.3、整数步进控件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[JobsSwiftNumberStepper](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftNumberStepper@Pods/Core/JobsSwiftNumberStepper/JobsSwiftNumberStepper.swift) 使用 `UIControl` 的变化事件。`setValue(_:)` 默认不发事件，程序赋值时要通知观察者就显式传 `sendActions: true`。上下界和步长由 `configure` 统一处理。

```swift
import JobsSwiftNumberStepper  // 整数步进控件

private lazy var quantity = JobsSwiftNumberStepper(frame: .zero)
    .configure(value: 2,
               minimumValue: 1,
               maximumValue: 20,
               stepValue: 1)
    .onJobsChange { (stepper: JobsSwiftNumberStepper) in
        print("数量", stepper.value)
    }
```

#### 3.2.20、<a id="swift-dialogs">对弹出框的封装</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

* [**UIAlertController**](#UIAlertController)

* **`JobsToast`**

  - 自定义持续动画时间

    ```swift
    let style = JobsToast.Config().byBackgroundColor(JobsCor.systemGreen.withAlphaComponent(0.9))
        .byCornerRadius(12)
        .byDuration(2.5)
    JobsToast.show(text: "当前控制器销毁成功".tr,
                   config: style)
    ```

  - 自定义入场动画时间

    ```swift
    JobsToast.show(text: "已保存".tr,
                   showDuration: 0.30)
    ```

  - 自定义事件

    ```swift
    JobsToast.show(text: "点我重试".tr,
                   tap: { [weak self] _ in
                       self?.tableView.byReloadData()
                   })
    ```

#### 3.2.21、<a id="swift-reusable-cells">安全取Cell</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 取到的是当前可见且已经创建的 Cell。位置越界或尚未显示时可能得到 `nil`，要访问离屏数据请从数据源查询。

```swift
let visibleItem = collectionView[section: 0, item: 3]
let visibleRow = tableView[section: 0, row: 3]
visibleItem?.byBackgroundColor(JobsCor.systemGray5)
visibleRow?.byAccessoryType(.checkmark)
```

#### 3.2.22、<a id="swift-data">（全局）协议传参（支持不定参数）</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-70" data-jobs-toc="v2">3.2.22.1、正向传参数：<font size=5>**`byData`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **VC / View**

  目标页在自身声明 `byData`，保留返回类型 `Self`。在页面加载前只保存值，`viewDidLoad` 再渲染。自定义 UIView 也可以采用相同方式。

  ```swift
  final class ProfileDetailVC: BaseVC {

      private var input: Any?

      @discardableResult
      func byData(_ any: Any?) -> Self {
          input = any
          return self
      }

      override func viewDidLoad() {
          super.viewDidLoad()
          jobsSetupGKNav(title: input as? String ?? "详情".tr)
      }
  }
  ```

* **Cell**

  先注册 `AvatarCell.self` 和 `BaseTableViewCellByValue1.self`。下面复用[富文本章节](#富文本)的 `EditProfileRow`，每个分支都用具体类型出队。

  ```swift
  func tableView(
      _ tableView: UITableView,
      cellForRowAt indexPath: IndexPath
  ) -> UITableViewCell {
      let row = EditProfileRow.allCases[indexPath.row]
      switch row {
      /// 先以具体类型出队，再交给头像 Cell 处理
      case .avatar:
          return tableView.byDequeueReusableCell(withType: AvatarCell.self,
                                                 for: indexPath)
              .byData(JobsBaseCellConfig(title: row.title,
                                         image: "person.crop.circle".sysImg))
      /// 其它行使用基座的默认渲染
      default:
          return tableView.byDequeueReusableCell(withType: BaseTableViewCellByValue1.self,
                                                 for: indexPath)
              .byTitleFont(JobsFont.systemFont(ofSize: 16))
              .byDetailTitleFont(JobsFont.systemFont(ofSize: 14))
              .bySelectionStyle(.none)
              .byAccessoryType(.disclosureIndicator)
              .byData(JobsBaseCellConfig(title: row.title,
                                         detail: row.detail))
      }
  }
  ```

  ```swift
  final class AvatarCell: UITableViewCell {

      @discardableResult
      func byData(_ any: Any?) -> Self {
          guard let model = any as? JobsBaseCellConfig else {
              return self
          }
          return self.byJobsText(model.title)
              .bySecondaryJobsText(model.detail)
              .byImage(model.image)
              .byAccessoryType(.disclosureIndicator)
      }
  }
  ```

  基座的默认渲染见[表格 Cell 的实现](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UITableViewCell/UITableViewCell+数据渲染.swift)。这里通过具体类型声明同名方法，并非覆写父类虚方法。过早把接收者写成 `UITableViewCell` 或 `ViewDataProtocol`，可能选中基座的默认实现。

##### <span id="jobs-toc-heading-71" data-jobs-toc="v2">3.2.22.2、逆向传参数：<font size=5>**`sendResult`**</font> ➤ <font size=5>**`onResult`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

调用方先注册接收闭包，再跳转。一个实例只保存当前回调，重复注册会替换先前的回调。

```swift
ProfileDetailVC().byData("编辑资料".tr)
    .onResult { (payload: Any?) in
        guard let name = payload as? String else {
            return
        }
        print("收到昵称", name)
    }
    .byPush(self)
```

在详情页确认时调用下例。若只回传、不退出，调用 `sendResult("Jobs")`。`goBack(nil)` 直接退出，显式通知一个空值用 `sendResult()`。

```swift
goBack("Jobs")
```

多参数重载把多个值包装为 `[Any?]`。单值按原值传递，数组回调也能把单值归一成一项。下面在同一实例上演示传送和接收，实际页面由目标页在业务完成时发送。

```swift
let detail = ProfileDetailVC().onResult { (values: [Any?]) in
    print("收到字段数", values.count)
}
detail.sendResult("Jobs",
                  18)
```

#### 3.2.23、<a id="swift-deallocation">Debug模式下弹窗检测是否释放`UIViewController`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [JobsDebugPanel](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsDebugPanel@Pods/README.md) 承担 Debug 悬浮按钮、功能列表与环境切换；在 `AppDelegate+JobsDebugPanel.swift` 通过 `byEnvironments`、`byEnvironmentDidChange`、`byAddAction`、`byStart` 初始化。环境 Model 的 `byIdentifier` / `byTitle` / `byBaseURL` 与 OC 的模型语义对齐；自定义 Model 通过 `byTitle` / `byImage` / `byAction` 包装一行 Cell 及其行为，先注册先展示。
- 悬浮按钮再次点击会退出本次菜单、环境页和自定义工具页面，返回打开前的宿主页面；显式 `open(from:)` 保持单向打开。Demo 的原生单元格背景、文字、选中态、附件和分隔线跟随宿主有效主题，避免 App 与系统外观不一致时颜色错配。
- 独占搜索通过 `JobsDebugPanel.shared.byFloatingEntrySuppressed(Bool)` 临时门禁隔离调试入口、摇动恢复及显式打开；解除时不改变原长按隐藏状态，也不重建浮层或重置拖动位置。宿主首页负责成对设置，临时状态不持久化。
- `JobsNetworkingDebugEnvironment.shared.byBaseURL(URL?)` 仅在 Debug 编译，作用于保留 agent 的下一次相对路径请求。Release 使用原 `JobsRequestConfig.baseURL`，已发出的请求和绝对 URL 不改目标。环境改变通知用于刷新展示，不能替代网络配置更新。
- 调试按钮仅使用打包的 `JobsDebugPanelButton.png` 圆形背景，[**iconfont**](https://www.iconfont.cn/) 检索无法核查匹配资源许可后采用官方 [**Ant Design Icons**](https://github.com/ant-design/ant-design-icons) MIT bug 图；源 SVG 与许可证保存在 Pod 的 `Resource/`，Demo 入口放在宿主 `Assets.xcassets/JobsDebugPanelIcon.imageset`。
- `UIView` 通过 `byIsAccessibilityElement`、`byAccessibilityLabel`、`byAccessibilityValue`、`byAccessibilityTraits` 配置无障碍，通过 `byAccessibilityCustomActions(_:)` 设置自定义操作（传入 `nil` 可清除），通过 `bySemanticContentAttribute` 设置语义方向。返回 `Self`，因此配置完仍可继续使用子类 DSL。控制器可通过 `byRightBarButtonItem` 设置右侧导航项。
- `UIImage.make(named:in:compatibleWith:configure:) -> UIImage?` 在 `JobsByUIKit` 的真实 UIImage 工厂层承接资源 Bundle 加载，保留资源不存在的 `nil`，调试框架资源适配层只调用该工厂。

* 引入框架 **`JobsSwiftDebugTools`**

  ```swift
  #if DEBUG
  import JobsSwiftDebugTools
  #endif
  ```

* App入口处进行调用 **➤**  **`AppDelegate.swift`**

  ```swift
  #if DEBUG
  VCDebugDeallocDebug.install()
  #endif
  ```

* 独占搜索通过 `VCDebugDeallocDebug.temporarilySuppressesDeinitTips` 临时隐藏销毁调试 Toast，退出或销毁时解除；所有调用放在 `#if DEBUG` 内，不改变 `showsDeinitTips` 持久偏好或业务 Toast。公开入口示例见 [JobsSwiftDebugTools](<https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDebugTools@Pods/README.md>)。

#### 3.2.24、<a id="swift-search">统一搜索组件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftSearcher](<https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftSearcher@Pods/README.md>) 在现有 `Config + UIView` 内承接首页与独立 Demo 的能力并集：同一个输入头、可选提交／取消、推荐、账号 scope／持久及仅内存历史、JobsEmptyAuto 空态、历史与宿主结果 View 切换。旧公开入口保留，新增 `byQuery(_:recordHistory:)`、`byResultCount(_:)`、`byResultContentView(_:)`、`focus()`／`dismissKeyboard()` 与可选 `inputOnly`。只有规范化关键词真实改变才通知一次输入变化，组合输入提交前暂缓；结果数／重配不生成输入事件，重配保留 query 与焦点。

首页实际创建该 View 并借出原 Demo table，清除了独立搜索框／历史 UI 与存储；仅保留过滤、路由及独占生命周期。取消先恢复导航与门禁再还原 table 约束、展开与滚动。独立 Demo 用同一组件展示八个实际可过滤的词条和释义，并可操作验证账号 A／B、内存历史互不覆盖。输入、明暗与十语／既有 Tagalog 沿用 App 全局设置；调试悬浮及销毁 Toast 的临时抑制只由首页宿主管理，不进入通用 Pod。

先准备一个由当前页持有的 `tableView`，让数据源从 `results` 读取行数和内容。`byResultContentView` 会将列表装入结果区并设置四边约束。借用原页面的列表时，要先解除旧的外部约束，退出搜索时再还原。

```swift
import JobsSwiftSearcher  // 搜索历史与结果承载

private lazy var search: JobsSwiftSearcherView = JobsSwiftSearcherView(config: searchConfig)
    .byResultContentView(tableView)
    .byRecommendSearches(["Swift", "UIKit"])

private lazy var searchConfig = JobsSwiftSearcherConfig().byPlaceholder("搜索".tr)
    .byShowsCancelButton(true)
    .byHistoryScope("demo.accountA")
    .byPersistsHistory(false)
    .byMaxHistoryCount(10)
    .bySearchTextChangedBlock { [weak self] query in
        guard let self else {
            return
        }
        self.results = self.catalog.filter {
            $0.localizedCaseInsensitiveContains(query)
        }
        self.tableView.byReloadData()
        self.search.byResultCount(self.results.count)
    }
    .byCancelBlock { [weak self] in
        self?.search.dismissKeyboard()
    }

private let catalog = ["Swift", "UIKit", "SnapKit"]
private var results: [String] = []
```

页面入窗后再请求焦点。`byQuery` 默认不记历史，明确提交才传 `recordHistory: true`。归一化后的关键词发生改变才触发输入回调。刷新结果数量不会再次触发搜索。

```swift
let guide = view.safeAreaLayoutGuide
search.byAddTo(view) { make in
    make.edges.equalTo(guide)
}
    .byQuery("Swift",
             recordHistory: false)
    .focus()
```

#### 3.2.25、<a id="swift-notifications">收发通知与回到主线程</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[NSObject+通知](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/NSObject/NSObject+通知.swift) 有两种写法。实例方法的 `queue:` 指定回调队列，接收者保存观察令牌。类方法用 `on:` 指定队列，调用方要自行保存和取消令牌。下面把一轮订阅的建立与清理放在一起，防止页面反复出现时重复收消息。

```swift
private var sessionToken: JobsNotificationToken?

private func bindMessages() {
    unbindMessages()
    onNotification("ProfileChanged",
                   queue: .main) { [weak self] note in
        guard let name = note.userInfo?["name"] as? String else {
            return
        }
        self?.titleLab.byText(name)
    }
    sessionToken = NSObject.onNotification("SessionEnded",
                                           on: .main) { [weak self] _ in
        self?.titleLab.byText(nil)
    }
}

private func sendName(_ name: String) {
    post("ProfileChanged",
         userInfo: ["name": name])
}

private func unbindMessages() {
    removeNotification("ProfileChanged")
    sessionToken?.cancel()
    sessionToken = nil
}
```

从后台任务更新列表时，用 `JobsSwiftBaseDefines` 的 `onMainAsync` 将工作排到主队列。已经在主线程且希望立即执行时，选 `onMainImmediateOrAsync`。不要在主线程同步等待一个还要回主线程的任务。

```swift
onMainAsync(self) { owner in
    owner.tableView.byReloadData()
}
```

#### 3.2.26、<a id="swift-observation">观察数据变化</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsObservable](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftWorker@Pods/JobsObservable.swift) 的 `observe` 返回订阅编号。首次展示读取 `currentValue`，之后 `accept` 写入新值，`mutate` 在锁内完成读改写。观察者在解锁后收到旧值和新值，UI 更新仍要切到主线程。只想存值可用 `acceptSilently`。

```swift
import JobsSwiftWorker  // 可观察值与订阅

let count = JobsObservable(0,
                           name: "unread")
let observerID = count.observe { change in
    print(change.oldValue,
          change.newValue)
}
count.accept(1)
    .mutate { value in
        value += 1
    }
count.removeObserver(observerID)
```

#### 3.2.27、<a id="swift-captcha">图形验证码</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`JobsSwiftGraphicCaptchaCharacterUnit.simplifiedChinese` / `.traditionalChinese` 分别表示简体、繁体汉字，兼容值 `.chinese` 表示两者合集。英文大写、英文小写、阿拉伯数字、简体汉字、繁体汉字按五类独立组合；配置可使用 `twoMixedConfig`、`threeMixedConfig`、`fourMixedConfig`、`fullMixedConfig`。

具体配置见 [JobsSwiftGraphicCaptcha](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftGraphicCaptcha@Pods/README.md)。在方法内展开 `JobsSwiftGraphicCaptchaFiveGroups` 可以比较各组字符组合。

#### 3.2.28、<a id="swift-avatar-history">头像历史</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsAvatarHistory](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAvatarHistory@Pods/README.md) 将头像的下拉放大、轮播和长按动作封装为 UIKit 列表头。宿主提供带稳定标识的媒体 View 和操作回调；计时、布局及手势由组件管理。视频页可复用 `JobsAvatarHistoryVideoView`，宿主提供本地文件或可取消的下载函数，并回报真实字节进度。当前视频页下载完成即播放，默认静音，有音轨时才提供声音开关。

#### 3.2.29、<a id="swift-picker">滚轮选择器的回调和异步等待</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[BRStringPicker](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/BRPickerViewSwift@Pods/Picker/BRStringPicker.swift) 每次 `byDataSource` 都重置选中行，先设置数据，再设 `bySelectedIndex`。回调式调用在展示前绑定 `byResult`。异步方式可以从已展示的面板读取本次选择。

```swift
import BRPickerViewSwift  // 单列选择与异步回传

private func chooseLanguage() async throws -> String? {
    let panel = BRStringPicker().byDataSource(["Swift", "Objective-C"])
        .bySelectedIndex(0)
        .byTitle("开发语言".tr)
        .byPresent(in: view)
    return try await panel.awaitResultOrNil()
}
```

[BRBasePicker](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/BRPickerViewSwift@Pods/Core/BRBasePicker.swift) 的 `awaitResultOrNil()` 把面板取消和任务取消都转为 `nil`，并发等待仍会抛错。要按原因分别收尾，用 `try await panel.awaitResult()` 区分 `BRPickerAwaitError.cancelled` 与 `CancellationError`。同一面板已有等待者时，再次等待会抛 `BRPickerAwaitError.alreadyAwaiting`。

#### 3.2.30、<a id="swift-list-actions">列表长按和侧滑</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsListCellContextMenu](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsListCellContextMenu@Pods/Core/JobsListCellContextMenu/JobsListCellContextMenu.swift) 和 [JobsListCellSwipeActions](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsListCellSwipeActions@Pods/Core/JobsListCellSwipeView/JobsListCellSwipeView.swift) 都支持表格与集合视图。长按时把 `makeMenu` 的返回值交给系统的上下文菜单代理。侧滑时，每个 Cell 持有自己的 `JobsListCellSwipeView`，初始化调用一次 `jobsInstallSwipeView(_:)`，行内容放到 `swipe.foreground` 中。

```swift
import JobsListCellContextMenu   // 系统长按菜单
import JobsListCellSwipeActions  // 自建侧滑操作

private func makeMenu(
    pinned: Bool,
    delete: @escaping () -> Void,
    togglePin: @escaping () -> Void
) -> UIContextMenuConfiguration? {
    return tableView.jobsContextMenu(enabled: true) {
        JobsListCellContextMenu.deleteAndPin(deleteTitle: "删除".tr,
                                              pinTitle: pinned ? "取消置顶".tr : "置顶".tr,
                                              isPinned: pinned,
                                              delete: delete,
                                              togglePin: togglePin)
    }
}

private func configureSwipe(
    _ swipe: JobsListCellSwipeView,
    rowID: String,
    delete: @escaping () -> Void
) {
    let action = JobsListCellSwipeAction.delete(title: "删除".tr,
                                                perform: delete)
    swipe.byActions([action],
                    identifierPrefix: rowID)
}
```

每次填充数据重新绑定动作。回调按模型标识寻找当前行，避免删除或排序后继续使用旧的 `IndexPath`。复用前调用 `swipe.close(animated: false)`。需要消息列表的现成组合，可看 [JobsAdvancedMessageList](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAdvancedMessageList@Pods/README.md)。

#### 3.2.31、<a id="swift-components">按功能找其它自建组件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

##### <span id="jobs-toc-heading-81" data-jobs-toc="v2">3.2.31.1、导航、页面与列表 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 使用场景 | 先看哪个模块 | 如何接入 |
| --- | --- | --- |
| 获取窗口 | [JobsGetWindow](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsGetWindow@Pods/Inlines.swift) | 有页面上下文时优先取 `view.window`。全局入口 `jobsGetMainWindow()` 返回可选窗口，多场景下先确认窗口归属。 |
| 自绘导航与局部转场 | [JobsNavBar](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsNavBar@Pods/JobsNavBar.swift)、[JobsViewPush](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsViewPush@Pods/JobsViewPush.swift) | `JobsNavBar` 用于自建导航视图。`UIView.jobsPush` 接收子视图并返回 `JobsViewPushPresentation`，可用 `dismiss` 结束。控制器跳转见 3.2.1。 |
| 欢迎页资源 | [JobsAppDoor](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAppDoor@Pods/README.md) | 图片和视频走 `JobsAppDoorResource.image(named:)`、`videoURL(named:)`。业务开屏的缓存与展示见第七章。 |
| 联系人与头像 | [JobsContactIndex](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsContactIndex@Pods/Core/JobsIndexedContactsViewController/JobsIndexedContactsViewController.h)、[JobsAvatarInitials](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAvatarInitials@Pods/Core/JobsAvatarInitials.swift) | `JobsIndexedContactsViewController(contacts:)` 接收姓名数组，`contactSelectionHandler` 回传姓名。`JobsAvatarInitials.text(for:)` 用首字符作头像，空名回退到 `#`。 |
| 国际电话区号 | [JobsSwiftCountryCodeCtrl](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftCountryCodeCtrl@Pods/JobsSwiftCountryCodeCtrl.swift) | `countrySelectionHandler` 返回 `Country`。电话区号取 `code`，地区编码取 `regionCode`。 |
| 日历 | [JobsSwiftCalendar](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftCalendar@Pods/Core/JobsSwiftCalendar/JobsSwiftCalendar.swift) | 翻页用 `setCurrentPage`，选中日期用 `selectDate`，取消选中用 `deselectDate`。 |
| 联动菜单 | [JobsSwiftLinkageMenuView](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftLinkageMenuView@Pods/JobsSwiftLinkageMenuView.swift) | `reload(menuItems:contentViews:)` 按索引配对菜单与内容，选择项用 `selectMenu(at:animated:)`。 |
| 评论区 | [JobsSwiftComment](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftComment@Pods/Core/JobsSwiftCommentView/JobsSwiftCommentView.swift) | 首屏用 `byComments`，下一页用 `appendComments`。下拉和加载更多分别调用 `endPullRefresh()`、`endLoadMore(noMoreData:)`。 |
| 冻结行列 | [JobsSwiftExcel](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftExcel@Pods/Core/JobsSwiftExcelView/JobsSwiftExcelView.swift) | `configure` 的 `freezeThroughColumn` 和 `freezeThroughRow` 是从 0 开始且包含末端的索引，传 `nil` 取消冻结。 |
| 卡包 | [JobsWalletCard](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsWalletCard@Pods/Core/JobsWalletCardView/JobsWalletCardView.swift) | `JobsWalletCardView.byCards` 接受模型数组，重新设置会收起已展开卡片。展开模式默认 `.individual`。 |

##### <span id="jobs-toc-heading-82" data-jobs-toc="v2">3.2.31.2、相册、图像、声音与外设 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 使用场景 | 先看哪个模块 | 如何接入 |
| --- | --- | --- |
| 拍照与选图 | [JobsPhotoSourceSheet](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsPhotoSourceSheet@Pods/Core/JobsPhotoSourceSheet.swift)、[JobsSwiftTools](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftTools@Pods/README.md) | `JobsPhotoSourceSheet.present` 提供来源菜单。让已入窗的页面展示，在 `onAlbum`、`onCamera` 中调用 `MediaPickerService` 相应入口。 |
| 多图编辑 | [JobsMediaGrid](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsMediaGrid@Pods/Core/JobsMediaGridView.swift)、[JobsAsyncMediaGrid](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAsyncMediaGrid@Pods/Core/JobsAsyncMediaGridView.swift) | `JobsMediaGridView().byPresenter(self).byItems(items)` 通过 `byOnItemsChange` 回传编辑结果。异步缩略图改用 `JobsAsyncMediaGridView`，沿用 `JobsMediaGridItem`。 |
| 截图与文字识别 | [JobsScreenCapture](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsScreenCapture@Pods/Core/JobsScreenshotCapturer/JobsScreenshotCapturer.swift)、[JobsRustOCR](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsRustOCR@Pods/Core/JobsRustOCR/JobsRustOCR.h) | `JobsScreenshotCapturer.capture(_:)` 在主线程取图，保存相册另用 `captureAndSave`。`JobsRustOCR.recognize(image:completion:)` 由桥接头导入，`cancel()` 会取消正在执行和排队的请求。 |
| 录音 | [JobsAudioRecorder](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAudioRecorder@Pods/Core/JobsAudioRecorderEngine.swift) | `JobsAudioRecorderEngine.shared` 先申请麦克风权限，获准后 `try start(mode:maximumDuration:)`。保留用 `stopAndSave()`，丢弃用 `cancel()`。 |
| [系统来电与推送](#jobs-call-kit) | [JobsCallKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCallKit@Pods/README.md) | 主线程持有 `JobsCallCenter`。前台由 `reportIncoming` 上报。需接入 VoIP 时，先绑定 `byDecodePush`、令牌与操作回调，再调用 `startVoIP()`。两条入口共用通话 UUID，通话状态和媒体由宿主维护。 |
| 语音播放 | [JobsVoicePlayback](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsVoicePlayback@Pods/Core/JobsVoicePlayback/JobsVoicePlayback.swift) | `play(_:id:from:)` 与 `seek(to:)` 的位置都用进度比例，状态由 `byOnChange` 回传。 |
| 按压动效 | [JobsFuseAnimation](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsFuseAnimation@Pods/JobsFuseAnimation.swift) | 按下时 `byFusePressStart(ringConfig:scale:)`，松开和取消都要 `byFusePressStop()`。 |
| 蓝牙 | [JobsBluetooth](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsBluetooth@Pods/README.md) | `JobsBluetoothManager` 通过 `byProfile` 设置设备配置，`byCallbackQueue` 选择回调队列，模拟设备用 `byMockTransport`。 |
| 图标与构建标识 | [JobsImageTools](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsImageTools@Pods/README.md)、[JobsIconfont](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsIconfont@Pods/README.md)、[JobsAppIconRibbon](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAppIconRibbon@Pods/Scripts/JobsAppIconRibbon.sh) | 运行期图片与字形分别查看 `JobsImageSource` 和 `JobsIconfontGlyph`。图标角标在编译前由脚本生成，构建配置选取对应的 AppIcon。 |

##### <span id="jobs-toc-heading-83" data-jobs-toc="v2">3.2.31.3、基础扩展与系统框架 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- [JobsSwiftStandardLibrary](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftStandardLibrary@Pods/容器/Collection.swift) 的 `items[safe: index]` 返回可选元素。[JobsSwiftFoundation](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftFoundation@Pods/UserDefaults.swift) 为 `UserDefaults` 补充 `int(forKey:default:)` 等带默认值的读取方法。
- [JobsLocalNotification](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsLocalNotification@Pods/JobsMakeLocalNotification.swift) 用 `JobsLocalNotificationModel` 描述本地通知，交给 `JobsMakeLocalNotification.triggerLocalNotification` 调度。只需进程内消息时用 3.2.25 的通知观察者。
- [JobsSwiftMarkdown](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftMarkdown@Pods/README.md) 由 `JobsMarkdownView` 展示内容，使用 `byConfiguration` 传配置。宿主文档和相对资源的打包方式见 9.2。
- [JobsSwiftPatch](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftPatch@Pods/JobsSwiftPatch.swift) 用 `JobsSwiftPatchModel` 描述目标和数据，`JobsSwiftPatchMgr.shared.installPayloadPatch` 返回安装结果。按标识查询 `containsPatch` 或调用 `rollbackPatch`，回滚时要使用同一个标识。
- [JobsByPDFKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByPDFKit@Pods/JobsByPDFKitDSLBridge.swift)、[JobsByPhotosUI](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByPhotosUI@Pods/JobsByPhotosUIDSLBridge.swift)、[JobsByQuartzCore](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByQuartzCore@Pods/JobsByQuartzCore.swift)、[JobsByWebKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByWebKit@Pods/JobsByWebKitDSLBridge.swift) 和 [JobsSwiftMetalKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/MetalKit@Pods/JobsSwiftMetalKit.swift) 均转出 `JobsSwiftDSL`。查找这些模块的 `byXxx` 定义时也要查看 [JobsSwiftDSL](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDSL@Pods)。Metal 目录名是 `MetalKit@Pods`，导入名是 `JobsSwiftMetalKit`。
- [JobsBy3rdTools](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsBy3rdTools@Pods/README.md) 负责第三方类型扩展。例如 `EKAttributes` 的 `byPosition`、`byDuration` 属于弹层配置，和 `JobsToast.Config` 的同名接口按接收者区分。

#### 3.2.32、<a id="jobs-call-kit">系统来电与 VoIP 推送</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsCallKit](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCallKit@Pods/README.md) 在 iOS 里统一封装 [**CallKit**](https://developer.apple.com/documentation/callkit) 的系统来电和 [**PushKit**](https://developer.apple.com/documentation/pushkit) 的 VoIP 注册。宿主引入 `JobsCallKit`、`Foundation` 和 `AVFAudio`。后者提供回调参数类型。两个快捷词共用一个 [JobsCallCenter](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCallKit@Pods/Core/JobsCallCenter/JobsCallCenter.swift)，`JobsPushKit` 只是[代码片段快捷词](#swift-snippets)。

- **前台来电**　在长期持有的 `@MainActor` 类内展开 `JobsCallKit`，用 `bindCallActions` 一次绑定[通话回调](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCallKit@Pods/Core/JobsCallCenter/JobsCallCenter+DSL.swift)。收到已核验的邀请再调 `reportForegroundCall(id:name:video:)`。直接使用服务端通话 UUID，避免轮询和推送各响一次。
- **远程来电**　在同一类型内展开 `JobsPushKit`。真机需要匹配的推送签名和 Voice over IP 后台模式。启动时尽早注册，本机同步校验实例、账号、设备、会话和有效期。推送里只构造 [JobsIncomingCall](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCallKit@Pods/Core/JobsCallCenter/JobsIncomingCall.swift)。组件负责按系统要求上报，解码回调不等网络、不重复上报。令牌变化时更新设备绑定，收到 `nil` 撤销原绑定，不记录令牌。
- **接听和结束**　上报成功仅表示系统受理。接听前复查原通话仍在振铃，接听、结束、静音各完成一次回调。音频按激活状态接入和释放。异机接听用原 UUID 结束，系统挂断成功后无需再报远端结束。换号先撤销旧绑定并结束通话，彻底停用时调用 `stopVoIP(on:)`。

以下两个方法放在展开上述片段的类型内。注入的归属检查和令牌更新闭包若引用宿主，应弱捕获宿主。

```swift
/// 在绑定完接听、结束和静音动作之后，按需启用远程来电。
private func enableIncomingCalls(
    owns: @escaping ([AnyHashable: Any]) -> Bool,
    bindToken: @escaping (Data?) -> Void
) {
    startVoIP(on: callCenter,
              belongsToCurrentSession: owns,
              updateBinding: bindToken)
}

/// 另一个设备已接听，由信令层告知当前设备结束同一通话。
private func peerDeviceAnswered(_ id: UUID) {
    finishRemoteCall(id: id,
                     answeredElsewhere: true)
}
```

[可运行 Demo](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@系统能力与硬件通信/Demo@JobsCallKit/JobsCallKitDemoVC.swift) 位于「系统能力与硬件通信 → CallKit · PushKit」。先点过期样本观察拒绝，再试有效样本。两种样本都只在本机解析，模拟器可拒绝来电。真实锁屏投递、接听与音频按[真机验收范围](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsCallKit@Pods/README.md#checks)另测。普通消息和保活不使用 VoIP 推送。

### 3.3、<a id="swift-snippets">Xcode 代码片段安装与速查</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

第一次使用时，按 [**JobsCodeSnippets** 的安装说明](https://github.com/JobsKits/JobsCodeSnippets#pull-and-inject) 操作。

1. 先备份 `~/Library/Developer/Xcode/UserData/CodeSnippets/` 中尚未同步的个人片段，避免安装时丢失本机修改。
2. 在 `JobsConfigOS/【MacOS】🍎JobsCodeSnippets` 更新片段仓库，再运行其中的 `【MacOS】💉双击安装JobsCodeSnippets.command` 安装入口。只拉取仓库不会更新 [**Xcode**](https://developer.apple.com/xcode/) 正在读取的目录。
3. 重启 Xcode，在 Swift 类型内输入 `JobsSwiftLabel`，选中补全项，检查展开的属性、导入和占位符。

- 使用 [**Xcode**](https://developer.apple.com/xcode) CodeSnippets 固化高频模板；代码块只记录使用方式，真实 API 仍以自建 Pod 当前实现为准。
- 调整 `JobsSwiftDSL`、`JobsByUIKit`、导航、事件闭包或固定写法后，要同步检查 CodeSnippets，避免片段继续传播旧 API。

  ![image-20251206164503864](./assets/image-20251206164503864.png)

在 [**Xcode**](https://developer.apple.com/xcode/) 的 Swift 源文件里输入下表的快捷词。完整类型放到文件里，`private lazy var` 等成员放到类型内，调用语句放到方法内。把片段开头提示的 `import` 合并到文件顶部，替换业务占位符。同一页有多处 `deinit` 示例时，把清理动作合在同一个 `deinit` 中。

| 场景 | 代码片段快捷词 | 展开后先核对 |
| --- | --- | --- |
| 页面与布局 | `VC`、`NavBar`、`Jobs@VCBg`、`Snapkit`、`JobsSwiftDSLUI`、`JobsSwiftQuick` | 页面基类、导航容器与视图的父子关系。 |
| 标签、数字与富文本 | `JobsSwiftLabel`、`JobsSwiftAnimatedLabel`、`JobsSwiftUILabelScrolling`、`JobsSwiftMarquee`、`fwb` | 单行文字滚动、多个元素轮播、富文本点击分别配置。 |
| 按钮 | `Jobs@Btn`、`Jobs@BtnNetwork`、`JobsButton`、`JobsSwiftButtonNumber`、`JobsSwiftCountdown` | 选用系统按钮或自建控件，处理状态切换、倒计时结束和图片复用。 |
| 输入与选择 | `TextField`、`JobsTextField`、`TextView`、`JobsSwiftPicker`、`jobsBRPickerAwait`、`jobsSwiftNumberStepper` | 输入回调的最后一项是控件。异步选择器要处理取消。 |
| 列表与搜索 | `TableView`、`TableViewCell`、`CollectionView`、`CollectionViewCell`、`FlowLayout`、`Jobs@GetCell`、`JobsSwiftSegment`、`JobsSwiftSearcher` | 注册与出队类型、复用标识、代理和数据源。 |
| 空态与刷新 | `JobsSwiftEmpty`、`JobsSwiftRefresh` | 更新模型后刷新列表与空态，按发起方向结束刷新。 |
| 图片与手势 | `ImageView`、`JobsImageRotation`、`Gesture`、`ProgressBar` | 图片失败兜底、任务取消、触发视图与进度范围。 |
| 导航项与弹窗 | `BarButtonItem`、`Toolbar`、`AlertController`、`JobsDialogBox` | 展示页面和 iPad 弹出锚点。 |
| 页面通信与调度 | `noti`、`om`、`plan`、`JobsTimer`、`JobsTimerMgr`、`JobsTimerUsage` | 令牌和任务的持有者、队列、停止及清理时机。 |
| 网络与网页 | `JobsSwiftNetworking`、`jobsSwiftWebSocket`、`WKWebView`、`BaseWebView` | 替换示例地址，明确取消、断开和允许桥接的来源。 |
| 主题与语言 | `JobsSwiftTheme`、`JobsSwiftLanguage` | 切换模式、资源键及绑定位置。 |
| [系统来电与 VoIP 推送](#jobs-call-kit) | `JobsCallKit`、`JobsPushKit` | 先绑定通话动作。需要远程唤醒时，再把同一个中心传入推送片段。两个模板都放在类型内。 |
| 设备与启动 | `JobsSwiftDevice`、`JobsSwiftDeviceGuard`、`JobsSwiftDeviceLaunchGate`、`JobsSwiftDeviceLaunchScene`、`Jobs@CoreMotionSwift`、`win` | 两个启动片段依赖宿主的 `JobsDeviceLaunchGate`，窗口归属当前 Scene。 |
| 调试与工具 | `JobsDebugPanel`、`JobsSwiftUIDebugPanel`、`Jobs@Bundle`、`JobsSwiftGraphicCaptchaFiveGroups`、`Jobs@SwiftEnum`、`ws`、`jd` | 区分 UIKit 与独立 SwiftUI 调试面板，按需保留 `DEBUG` 条件和闭包捕获列表。 |

### 3.4、<a id="swift-scripts">工程脚本与 JobsGenesis</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

通用开发环境和跨项目脚本先查 [**JobsGenesis**](https://github.com/JobsKits/JobsGenesis)。要追踪当前工程安装依赖时实际执行了什么，从 `Podfile` 的调用点进入本仓库的 `Scripts/`。

- `Scripts/ScriptsByDevTools/`：面向开发机环境、Xcode 配件、打包和效率工具。
- `Scripts/ScriptsByPods/`：由 `Podfile` 可选调用的 Flutter、Unity、SPM、依赖图和 [**CodeGraph**](https://github.com/colbymchenry/codegraph) 工程脚本。
- 简单系统编排优先使用 zsh；结构化解析、跨平台数据处理或现有工具链更适合 [**Python**](https://www.python.org) 时可以使用 Python，不把语言偏好凌驾于可维护性和验证性。
- 每个双击脚本需要配套 README、内置自述、防误触、日志和语法检查。

### 3.5、<a id="swift-local-pods">将组件库 Pod 化</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `Podfile.deps` 只定义 `debugPods`、`testPods`、`swiftAppCommon` 和 `byJobs` 四组依赖。`Podfile` 加载分组后声明主 target 和测试 target，主 target 负责接入 Flutter 并保留旧版网络 Demo 的两项依赖。
- `Podfile` 负责安装策略、静态 framework、统一部署目标、Build Settings、Flutter/Unity/SPM 可选脚本和安装后的依赖报告。
- 最小结构示意：

  ```ruby
  # Podfile.deps
  def byJobs
    pod 'JobsSwiftBaseDefines', :path => 'JobsModules/JobsSwiftBaseDefines@Pods'
    pod 'JobsSwiftDSL',         :path => 'JobsModules/JobsSwiftDSL@Pods'
    pod 'JobsByUIKit',          :path => 'JobsModules/JobsByUIKit@Pods'
    pod 'JobsInheritance',      :path => 'JobsModules/JobsInheritance@Pods'
    pod 'JobsNetworking',       :path => 'JobsModules/JobsNetworking@Pods', :testspecs => ['Stability']
    pod 'JobsNetworking/Async', :path => 'JobsModules/JobsNetworking@Pods'
    pod 'JobsNetworking/AF5',   :path => 'JobsModules/JobsNetworking@Pods'
  end

  # Podfile 加载依赖分组后
  target 'JobsSwiftBaseConfigDemo' do
    debugPods
    testPods
    swiftAppCommon
    byJobs

    target 'JobsSwiftBaseConfigDemoTests' do
      inherit! :search_paths
    end
  end
  ```

- 新建 Pod 时，代码放 `Core/`，资源放平级 `Resource/`，必要的兼容文件放 `Support/`；禁止出现磁盘 `Core/Core/`。
- Pod 的直接依赖写进自己的 `*.podspec`，调用方显式导入直接消费的模块，不依赖偶然的转导出。

## 四、<a id="swift-network">网络环境与 BaseURL 架构</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `JobsNetworking/Core` 负责请求模型、`JobsRequestConfig`、Agent、上传、下载、缓存和统一错误。`AF5` 用于兼容适配，`Async` 提供 iOS 13 及以上的异步调用，`PromiseKit` 按需接入。
- 宿主在 [Podfile.deps](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile.deps) 的 `byJobs` 里引入 `JobsNetworking` 及 `Stability` 测试、`/Async` 和 `/AF5`。主 target 在 [Podfile](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Podfile) 里另留 `YTKNetwork` 和 `AFNetworking` 供旧 Demo 使用。新请求通过同一个 Agent 管理地址、请求头、重试和缓存。
- 短期设备采集等敏感会话在 `JobsRequestConfig` 中设 `usesEphemeralSession: true`；默认 `false` 保留既有行为。每个 agent 使用独立内存 Cookie，同一配对流程必须复用同一 agent；系统 URLCache 与凭据存储关闭。业务仍需显式关闭日志、observer 中的敏感记录及 `cachePolicy`，并可传 `diskCache: JobsMemoryCache()` 避免创建磁盘业务缓存。设备采集使用绝对 HTTPS URL，防止 Demo 全局 BaseURL 切换改变凭据接收方，流程见根 README 的设备信息入口。
- BaseURL 至少按 Debug、Test、Release 或真实业务环境配置；切换入口、持久化、日志脱敏和发布默认值必须可审计。
- 多入口探活与动态路由是可选容灾能力，不是所有 App 的默认前提。需要时按以下顺序处理：

  1. 从签名或可信配置中读取候选服务端。
  2. 并发探活并设置总超时，不让启动页无限等待。
  3. 选出健康节点并记录失效时间、失败原因和回退顺序。
  4. 运行中出现可恢复网络错误时切换节点；鉴权失败、业务错误不能误判为节点不可达。
  5. 所有候选均失败时进入明确的离线 / 重试 / 客服降级，不静默卡死。

- 动态域名不能代替安全设计。TLS、证书策略、请求签名、Token 生命周期、重放保护和敏感日志脱敏仍需独立完成。
- [JobsNetworking 使用说明](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsNetworking@Pods/README.md)和[宿主配置请求头的示例](<https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@Pods集成@网络请求适用示例/Demo@JobsNetworking共用网络接口/JobsNetworkingDemoSubVC/Demo@一般数据请求(配置请求头).swift>)可对照阅读。

### 4.1、<a id="swift-requests">发起和取消请求</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

页面保留 Agent 和当前请求的 `JobsRequestToken`。切换页码时先取消旧请求，页面销毁时也要清理。下例取回原始 `Data`，实际对接时替换示例服务地址、用户作用域和响应类型。

```swift
import JobsNetworking  // 请求、响应与取消

private var token: JobsRequestToken?
private lazy var agent = DefaultJobsAgent(config: JobsRequestConfig(baseURL: URL(string: "https://httpbin.org")!,
                                                                   timeout: 20,
                                                                   userScope: "guest"))

private func loadPage(_ page: Int) {
    token?.cancel()
    let request = JobsRequest(path: "/get",
                              method: .get,
                              query: ["page": JobsValue(page)],
                              cachePolicy: .networkOnly)
    token = agent.send(request,
                       as: Data.self) { result in
        switch result {
        /// 原始响应字节
        case .success(let data):
            print("长度", data.count)
        /// 错误由调用方决定是否重试
        case .failure(let error):
            print("请求失败", error)
        }
    }
}

deinit {
    token?.cancel()
}
```

### 4.2、<a id="swift-query-and-body">分别传递查询参数和请求体</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

沿用上面的 `agent`。`query` 放在 URL，`body` 放在请求体，值由 `JobsValue` 包装。[JobsParameterEncoding](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsNetworking@Pods/Request/JobsParameterEncoding.swift) 中 JSON 请求体用 `.jsonBody`，表单用 `.formURLEncoded`。接入 `/Async` 后可以直接 `try await`，让调用方统一处理错误。

```swift
private func submit(_ name: String) async throws -> Data {
    let request = JobsRequest(path: "/post",
                              method: .post,
                              query: ["source": JobsValue("profile")],
                              body: ["name": JobsValue(name)],
                              encoding: .jsonBody)
    return try await agent.send(request,
                                as: Data.self)
}
```

### 4.3、<a id="swift-websocket">长连接</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftWebSocketClient](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftWebSocket@Pods/Core/JobsSwiftWebSocketClient/JobsSwiftWebSocketClient.swift) 先装配回调，再连接。下例每次进入 `.connected` 都会发送一条消息，重连时也会触发。需要只执行一次的业务动作要单独记录状态。

```swift
import JobsSwiftWebSocket  // 长连接

private let socket = JobsSwiftWebSocketClient()

private func connect(to url: URL) {
    socket.onTextMessage = { text in
        print("收到字符数", text.count)
    }
    socket.onStateChange = { [weak self] state in
        guard state == .connected else {
            return
        }
        self?.socket.send(text: "hello") { result in
            print("发送结果", result)
        }
    }
    socket.connect(to: url)
}

deinit {
    socket.disconnect()
}
```

默认心跳间隔 30 秒，等待 Pong 超时 10 秒。自动重连默认开启，最多尝试 5 次，退避基数为 1 秒，上限 16 秒。页面独占连接时，结束会话主动调用 `disconnect()`。多页面共用时，由持有连接的服务统一管理。

### 4.4、<a id="swift-route-example">实战案例：启动时选服务，运行中切换 BaseURL</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下面是早期项目用过的多入口方案。配置入口只负责返回候选业务地址，业务请求由网络层选择 BaseURL，页面只传接口路径和参数。这个方案适用于需要容灾的业务，接入 JobsNetworking 后需要另行配置。

| 阶段 | 示例 | 验收时看什么 |
| --- | --- | --- |
| 发布与启动 | 包内预置配置入口 A、B。发版时可替换，启动时也可用已验证的配置更新。 | A 超时而 B 正常时，能从 B 取得候选服务 X、Y。启动页显示进度，所有入口共用一个等待上限。 |
| 选择业务地址 | X 探活通过，网络层把新请求发给 X。 | X 返回 `401` 时进入鉴权流程。只有连接失败等可恢复故障才考虑切换到健康的 Y。 |
| 请求进行中 | 提交订单后 X 超时，客户端暂时不知道订单是否创建。 | 切换地址后先查订单状态，或按服务端约定的幂等机制重试，避免重复下单。 |
| 全部失败 | A、B 都无法取得配置，或 X、Y 都不可用。 | 到达总时限后结束进度提示，提供重试或离线入口，避免开屏一直等待。 |

旧项目曾将开屏自检控制在 **10～15 秒**。这个时间只供复盘，实际预算要结合启动耗时和弱网测试来定。已有可用节点时就继续启动，无需等满上限。

## 五、<a id="swift-ui-dsl">快速 UI DSL 全配置</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<a id="swift-dsl-guidelines">书写约定</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 所有 UI 配置优先使用 `JobsSwiftDSL` 点语法链式写法。
- 同一配置语义必须“一镜到底”：主对象只作为链起点出现一次，后续属性、子对象和终止动作继续从当前链点出；缺 API 时先补返回 `Self` 的底层 DSL。
- `UITableViewCell` 不重新起 `cell.textLabel`、`cell.detailTextLabel`、`cell.imageView` 或 `cell.contentView`；优先使用 Cell 级标题/副标题/图片 API，特殊子对象配置使用 `byTextLabel`、`byDetailTextLabel`、`byImageView`、`byContentView` 闭包。
- 点语法以行为最小单位提行书写，方便复制后按行删除或注释。
- 跟在某一行 DSL 后面的说明统一用两根双斜杠 `//`；单独成行的说明统一用三根双斜杠 `///`。
- 颗粒度要细：标题、颜色、字体、图片、状态、事件、装配、约束分别独立成行，不合并表达。
- 同一 DSL 同时存在单参数和二参数写法时，默认首选单参数写法；二参数写法只用于 `.selected`、`.disabled`、`.highlighted` 等非默认状态差异。
- 调用顺序固定为：当前 UI 类型本层 DSL、父类公共 DSL、事件 DSL、`byAddTo` + SnapKit 约束。
- 示例默认运行在当前 iOS 15.6 宿主。若同一封装要下沉到更低部署目标，兼容分支写进 `JobsSwiftDSL` / `JobsByUIKit`，调用方保持同一套 Jobs API。
- 使用 `JobsCor`、`JobsFont`、`YES` / `NO` 时显式导入 `JobsSwiftBaseDefines`：

  ```swift
  import UIKit
  import SnapKit               // 约束布局
  import Jobsl10n              // 多语言
  import JobsByUIKit           // 控件与事件
  import JobsSwiftDSL          // 链式配置
  import JobsSwiftBaseDefines  // 颜色、字体与布尔常量
  ```

  ```swift
  return cell.byText("关闭".tr)
      .byTitleCor(JobsCor.systemBlue)
      .byTitleTextAlignment(.center)
      .byTitleFont(JobsFont.systemFont(ofSize: 16,
                                       weight: .semibold))
      .byDetailText(nil)
      .bySelectionStyle(.default)
      .byContentView { content in
          content.byBackgroundColor(JobsCor.systemBackground)
      }
  ```

### 5.2、<a id="swift-dsl-label">`UILabel`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
private lazy var titleLab: UILabel = UILabel.jobsMake { _ in }
    .byText("标题") // 设置文本
    .byFont(JobsFont.boldSystemFont(ofSize: 16)) // 设置字体
    .byTextColor(JobsCor.label) // 设置文字颜色
    .byTextAlignment(.center) // 设置对齐方式
    .byNumberOfLines(1) // 设置行数
    .byLineBreakMode(.byTruncatingTail) // 设置截断方式
    .byBackgroundColor(JobsCor.clear) // 设置背景色
    .byCornerRadius(8) // 设置圆角
    .byClipsToBounds(YES) // 裁剪圆角
    .byAddTo(view) { make in // 加入父视图并部署约束
        make.top.equalToSuperview().offset(16)
        make.left.right.equalToSuperview().inset(16)
        make.height.equalTo(24)
    }
```

### 5.3、<a id="swift-dsl-button">`UIButton`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
private lazy var submitBtn: UIButton = UIButton.sys()
    .byConfiguration(UIButton.Configuration.filled()
        .byTitle("确认".tr)
        .byBaseForegroundColor(JobsCor.white)
        .byContentInsets(.init(top: 0,
                               leading: 16,
                               bottom: 0,
                               trailing: 16))
        .byBackground(UIBackgroundConfiguration.byClear()
            .byBackgroundColor(JobsCor.systemBlue)
            .byCornerRadius(10)))
    .byTitleFont(JobsFont.boldSystemFont(ofSize: 16))
    .byImage("icon_submit".img)
    .byImage("icon_submit_selected".img,
             for: .selected)
    .onTap { btn in
        btn.byToggleSelected()
    }
    .byAddTo(view) { [unowned self] make in
        make.left.right.equalToSuperview().inset(16)
        make.height.equalTo(48)
        make.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom).offset(-16)
    }
```

### 5.4、<a id="swift-dsl-text-field">`UITextField`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
private lazy var nameTextField: UITextField = UITextField.jobsMake { _ in }
    .byText("") // 设置文本
    .byFont(JobsFont.systemFont(ofSize: 15)) // 设置字体
    .byTextColor(JobsCor.label) // 设置文字颜色
    .byTextAlignment(.left) // 设置对齐方式
    .byPlaceholder("请输入名称") // 设置占位文字
    .byKeyboardType(.default) // 设置键盘类型
    .byReturnKeyType(.done) // 设置返回键
    .byClearButtonMode(.whileEditing) // 设置清除按钮
    .byDelegate(self) // 设置代理
    .byBackgroundColor(JobsCor.secondarySystemBackground) // 设置背景色
    .byCornerRadius(8) // 设置圆角
    .byClipsToBounds(YES) // 裁剪圆角
    .byAddTo(view) { make in // 加入父视图并部署约束
        make.top.equalTo(self.titleLab.snp.bottom).offset(12)
        make.left.right.equalToSuperview().inset(16)
        make.height.equalTo(44)
    }
```

### 5.5、<a id="swift-dsl-text-view">`UITextView`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
private lazy var remarkTextView: UITextView = UITextView.jobsMake { _ in }
    .byText("备注") // 设置文本
    .byFont(JobsFont.systemFont(ofSize: 15)) // 设置字体
    .byTextColor(JobsCor.label) // 设置文字颜色
    .byTextAlignment(.left) // 设置对齐方式
    .byEditable(YES) // 允许编辑
    .bySelectable(YES) // 允许选择
    .byDataDetectorTypes([]) // 设置数据识别
    .byKeyboardType(.default) // 设置键盘类型
    .byDelegate(self) // 设置代理
    .byBackgroundColor(JobsCor.secondarySystemBackground) // 设置背景色
    .byCornerRadius(8) // 设置圆角
    .byClipsToBounds(YES) // 裁剪圆角
    .byAddTo(view) { make in // 加入父视图并部署约束
        make.top.equalTo(self.nameTextField.snp.bottom).offset(12)
        make.left.right.equalToSuperview().inset(16)
        make.height.equalTo(120)
    }
```

### 5.6、<a id="swift-dsl-image-view">`UIImageView`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
private lazy var avatarImgView: UIImageView = UIImageView.jobsMake { _ in }
    .byImage("avatar_placeholder".img) // 设置图片
    .byHighlightedImage("avatar_selected".img) // 设置高亮图片
    .byContentMode(.scaleAspectFill) // 设置填充模式
    .byUserInteractionEnabled(YES) // 开启交互
    .byBackgroundColor(JobsCor.tertiarySystemBackground) // 设置背景色
    .byCornerRadius(32) // 设置圆角
    .byClipsToBounds(YES) // 裁剪圆角
    .byAddTo(view) { make in // 加入父视图并部署约束
        make.top.equalTo(self.remarkTextView.snp.bottom).offset(12)
        make.left.equalToSuperview().offset(16)
        make.size.equalTo(CGSize(width: 64,
                                 height: 64))
    }
```

### 5.7、<a id="swift-dsl-table-view">`UITableView`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
private lazy var tableView: UITableView = UITableView.jobsMake { _ in }
    .byRegisterCell(UITableViewCell.self)
    .byRowHeight(56) // 设置行高
    .byEstimatedRowHeight(56) // 设置预估行高
    .bySeparatorStyle(.singleLine) // 设置分割线
    .byKeyboardDismissMode(.onDrag) // 拖拽收键盘
    .byShowsVerticalScrollIndicator(YES) // 显示纵向滚动条
    .byAlwaysBounceVertical(YES) // 允许纵向回弹
    .byDelegate(self) // 设置代理
    .byDataSource(self) // 设置数据源
    .byBackgroundColor(JobsCor.systemBackground) // 设置背景色
    .byAddTo(view) { make in // 加入父视图并部署约束
        make.edges.equalToSuperview()
    }
```

### 5.8、<a id="swift-dsl-collection-view">`UICollectionView`</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 `byRegisterSupplementaryView(_:kind:reuseID:)` 在配置链中注册补充视图。数据源取用补充视图时传入相同的种类和复用 ID，省略复用 ID 的注册方式使用类名。

```swift
private lazy var collectionView: UICollectionView = UICollectionView(frame: .zero,
                                                                    collectionViewLayout: flowLayout)
    .byShowsVerticalScrollIndicator(NO) // 隐藏纵向滚动条
    .byAlwaysBounceVertical(YES) // 允许纵向回弹
    .byKeyboardDismissMode(.onDrag) // 拖拽收键盘
    .byDelegate(self) // 设置代理
    .byDataSource(self) // 设置数据源
    .byBackgroundColor(JobsCor.systemBackground) // 设置背景色
    .byRegisterCell(UICollectionViewCell.self)
    .byRegisterSupplementaryView(UICollectionReusableView.self,
                                 kind: UICollectionView.elementKindSectionHeader,
                                 reuseID: "sectionHeader") // 注册分区页眉
    .byAddTo(view) { make in // 加入父视图并部署约束
        make.edges.equalToSuperview()
    }
```

## 六、<a id="swift-project">成熟工程总览</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 当前宿主基线：

  - App、Unit Tests、UI Tests、Widget Extension 共同组成工程 target。
  - App、Tests、UITests 和 Widget Extension 的部署目标均为 iOS 15.6，Swift 语言版本为 5。
  - 自建 Pod 可以按自身能力保留更低部署目标；新旧系统兼容必须在封装层消化，不能把 `#available` 和已废弃系统 API 泄漏到业务调用方。

- **JobsAsyncUIKit** 通过 Swift 本地 Pod 接入。`JobsAsyncUIKitControls` 创建原生交互控件，SnapKit 管理宿主约束。文本、图片和图形在后台准备，主线程校验任务后提交。控件目录按 UIKit 类型组织，朋友圈独立归档。模块与测试入口见 [JobsAsyncUIKit 资产盘点](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/.项目相关报告/App骨架功能盘点.md#jobsasyncuikit-assets)。

### 6.1、<a id="swift-baseline">工程基线</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 维度 | 当前方案 | 维护边界 |
| --- | --- | --- |
| 宿主 | `JobsSwiftBaseConfigDemo` | 业务装配、Demo 入口、宿主资源与启动配置。 |
| 工程入口 | `JobsSwiftBaseConfigDemo.xcworkspace` | 集成 Pods 后统一从 workspace 打开和构建。 |
| 部署与语言 | iOS 15.6、Swift 5 | 自建 Pod 可保留更低部署目标，兼容由 Pod 内部承担。 |
| 链接方式 | CocoaPods 默认静态 framework | `use_frameworks! :linkage => :static`。`pre_install` 单独让 FMDB 动态链接系统 SQLite，WCDB 继续使用其静态 SQLCipher。 |
| Targets | App、Unit Tests、UI Tests、Widget Extension | 新 target 同步检查 Bundle ID、Info、Entitlements、资源与依赖。 |
| 本地组件 | `JobsModules/*@Pods` | Jobs 自建 Pod；`Pods/` 与 `ManualBySwiftPods@Pods/` 不属于维护源。 |
| 可选跨栈 | Flutter、Unity、本地 SPM | 通过安全脚本和明确入口接入，缺失时默认不阻塞主流程。 |
| 自动化 | GitHub Actions Simulator Build | 安装 Pods、构建 workspace、打包模拟器 `.app` 产物。 |

### 6.2、<a id="swift-directories">目录职责</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下是 [**JobsSwiftBaseConfigDemo** 工程目录](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/472e1a41298c4bb956eef8be7ed41d1cc134eb96)。文档另存于 `JobsDocs` 的 `iOSDoc/SwiftDoc/`。

```text
.
├── JobsSwiftBaseConfigDemo/        # App 宿主：启动、主业务、资源、多语言
├── JobsModules/                     # Jobs 自建本地 Pods 与手工第三方隔离区
├── JobsBySwiftPackageManager/      # 本地 SPM Library、Macro Demo 与验证脚本
├── JobsSwiftWidgetExtension/       # WidgetKit Extension
├── JobsSwiftWidgetShared/          # App 与 Widget 共享状态
├── Scripts/ScriptsByPods/          # Podfile 可选调用的工程脚本
├── Scripts/ScriptsByDevTools/      # 开发机环境与效率脚本
├── Podfile                         # 安装策略、脚本、Build Settings、安装钩子
├── Podfile.deps                    # 外部依赖与 Jobs 本地 Pod 声明
├── 官网/Dependencies/graph.json    # 该提交中的依赖数据
└── .github/workflows/              # CI
```

- 宿主 `Resources/` 统一承载 AppIcons、数据模型、JSON、Lottie、PDF、SVG、Storyboard、Assets、声音、字体、网页和视频。
- 主业务按 `VC`、`View` 与功能 Demo 组织；可复用能力达到稳定边界后下沉本地 Pod，不在多个页面复制。
- 一个类型或一组成套文件用同名目录包裹；控制器不顺手塞入独立 Model、Cell、View 或 Helper。

### 6.3、<a id="swift-layers">分层关系</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>
下面以 `JobsInheritance`、`JobsByUIKit` 和 `JobsSwiftDSL` 的 Podspec 为例，箭头从使用方指向它依赖的模块。图中只列主要关系。
```mermaid
flowchart TD
    App["宿主 App / Demo 页面"] --> Inheritance["JobsInheritance / BaseVC"]
    App --> UIKit["JobsByUIKit"]
    App --> Networking["JobsNetworking"]
    App --> Feature["功能 Pod / 业务组件"]
    Inheritance --> UIKit
    Inheritance --> WebKit["JobsByWebKit"]
    UIKit --> Timer["JobsSwiftTimer"]
    UIKit --> DSL["JobsSwiftDSL"]
    UIKit --> Defines["JobsSwiftBaseDefines"]
    UIKit --> ThirdParty["SnapKit 等第三方依赖"]
    DSL --> Defines
    DSL --> Block["JobsSwiftBlock"]
    Defines --> Block
    Defines --> Text["JobsTextTools"]
    DSL --> Text
    DSL --> Window["JobsGetWindow"]
```

- `JobsSwiftBaseDefines`：`JobsCor`、`JobsFont`、`YES` / `NO` 等跨模块基础定义。
- `JobsSwiftBlock`：闭包类型和跨框架事件语义。
- `JobsSwiftDSL`：系统 API 与 Jobs Model 的链式属性 / 方法封装。
- `JobsByUIKit`：UIKit 工厂、事件、装配、SnapKit 约束、导航与主题等上层 UI 能力。
- `JobsInheritance`：`BaseVC`、通用控制器 / View 基座和统一生命周期。
- 功能 Pod：只组合完成本功能所需的直接依赖，不反向污染基础层。

### 6.4、<a id="swift-ownership">权威源与所有权</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 自建 API 的唯一权威源是 `JobsByUIKit`、`JobsSwiftDSL` 等当前实现；README、本文和 CodeSnippets 都是消费说明。
- 文件位于 `JobsModules/` 不代表一定属于 Jobs。文件头、版权、上游路径或仓库历史显示为第三方时仍然排除。
- 依赖关系以 `*.podspec`、`Podfile.lock` 和[官网依赖数据](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/官网/Dependencies/graph.json)为准。链接对应的提交使用 `官网/Dependencies/graph.json`，已将官网目录改为点号前缀的工作树使用 `.官网/Dependencies/graph.json`。
- 未执行 `pod install` 时，不手工修改 `Podfile.lock`、Pods 工程和安装后生成的报告。

## 七、<a id="swift-startup">启动、根容器与全局 UI</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<a id="swift-launch">启动链路</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
sequenceDiagram
    participant System as UIKit
    participant App as AppDelegate
    participant Scene as SceneDelegate
    participant Root as RootListPreferences
    participant Window as UIWindow
    participant Splash as JobsSwiftSplash

    System->>App: didFinishLaunchingWithOptions
    App->>App: JobsDeviceLaunchGate.shared.evaluateAtLaunch()
    opt 允许业务初始化
        App->>App: CrashLog 监控与 SA() 全局配置
    end
    System->>Scene: 按 Info.plist 连接窗口会话
    alt 启动受限
        Scene->>Window: 有拦截页时用它创建窗口并返回
    else 指定演示页面或恢复 Scene Demo
        Scene->>Window: 用演示页的导航容器创建窗口
    else 常规入口
        Scene->>Root: makeAppRootViewController()
        Root-->>Scene: 侧滑抽屉与导航容器 / 可选 TabBar
        Scene->>Window: UIWindow.jobsMake(scene:root:)
        Scene->>Splash: resumePendingVideoPreloads()
        opt 允许本次展示开屏
            Scene->>Splash: JobsSplashPresenter.show(over:configuration:)
        end
    end
```

[AppDelegate](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/启动入口/AppDelegate.swift) 的两个编译分支都先执行启动检查。[SceneDelegate](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/启动入口/SceneDelegate.swift) 读取 `allowsBusinessInitialization`。未放行时尝试取得 `makeBlockedViewController()`，随后直接返回。指定演示页优先于 Scene 恢复页，只有常规入口恢复视频预加载并读取 `JobsSplashPreferences.isEnabledForNextLaunch`。

- Flutter 可用时，`AppDelegate` 继承 `FlutterAppDelegate` 并持有长生命周期 `FlutterEngine`；Flutter 不可用时走普通 `UIApplicationDelegate` 分支。
- `AppDelegate` 只做进程级配置：崩溃监控、本地通知、日志、多语言、导航、比例尺、键盘、Flutter 引擎和第三方全局初始化。
- `SceneDelegate` 只做窗口级配置：通过 `UIWindow.jobsMake(scene:root:)` 创建归属当前 `UIWindowScene` 的窗口、装配根控制器、恢复开屏缓存、展示开屏覆盖层和记录 Scene 前后台事件。
- `Info.plist` 的 `UIApplicationSceneManifest` 是场景配置的唯一来源：`UIWindowScene` + `$(PRODUCT_MODULE_NAME).SceneDelegate`，保留多窗口 `true`；纯代码窗口不声明 `UISceneStoryboardFile`，`AppDelegate` 不再重复提供 `configurationForConnecting`。
- 生命周期迁移保持宿主最低 iOS 15.6，不通过提高最低系统规避旧路径；普通 `UIApplicationDelegate` 分支没有 Flutter 类型引用和无效的 `override` / `super.application` 调用。
- 每个 Scene 持有 `FlutterPluginSceneLifeCycleDelegate` 并遵循 `FlutterSceneLifeCycleProvider`，转发真实连接、前后台、URL、活动和快捷操作。Flutter 页面入窗后自动关联引擎，转发器补发缓存的连接参数；不把共享预热引擎手工注册到全部 Scene。API 要求 Flutter 3.38+，Flutter 的并发多场景支持仍有边界，见 [UIScene adoption](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate)。
- Scene Demo 覆盖冷连接、热继续 `NSUserActivity` 与独立状态恢复。宿主未实现原生 URL scheme / 深链路由；Flutter 回调转发不等于新增原生业务支持。第三方 `LiveChat.windowScene` 仍是单一窗口入口，激活时更新、断开时清理，不承诺并发多窗口聊天。
- 新业务初始化不要继续堆进 `SA()`；能模块化的能力放到对应 Pod 或独立启动任务，再由入口编排。

### 7.2、<a id="swift-root">根容器</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 常规启动通过 [RootListPreferences.makeAppRootViewController()](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Demo@功能列表根目录/RootListSettingsVC.swift) 构造根页面。工厂无参数，`windowScene` 交给 `UIWindow.jobsMake(scene:root:)`。
- 默认结构是 `RootListVC → Jobs Navigation Container → JobsSideDrawerVC`。
- 设置允许切换为 TabBar 入口时，Demo、消息、我的三个根项各自持有导航容器。
- 更改根入口时，`RootListPreferences.applyAppRootViewController()` 遍历已连接且未脱离的场景，更新其中符合条件的普通窗口。
- 根列表新增、删除或重命名 Demo 时，同时对账 section、路由、图标映射、资源和独立 DemoVC；同一能力不因 Table / Collection 两种表现重复占用根入口。

### 7.3、<a id="swift-navigation">`BaseVC` 与导航</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Jobs 自维护页面默认继承 `BaseVC`，不要直接继承 `UIViewController`。
- `BaseVC.viewWillAppear` / `viewDidAppear` 统一补齐导航默认项、返回按钮和侧滑返回能力，不覆盖页面在 `viewDidLoad` 中声明的背景色。
- [jobsSetupGKNav(title:leftButton:rightButtons:)](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsByUIKit@Pods/iOS.SDK/UIViewController/UIViewController+GKNavigationBarSwift.swift) 有两个标题重载。要跟随语言切换，直接传 `"设置".tr`，让 `String` 重载调用 `tr_setGKNavTitle`。传入 `JobsText` 时读取 `asString`，并清掉翻译标记。右侧业务按钮用数组传入。
- 具体 Demo 右上角只保留一个入口：

  - 入口按钮始终使用透明背景，不显示额外色块。
  - 弹层统一列出白天、黑夜和跟随系统，每项用图标和本地化短标题。
  - GK 默认返回项绑定 App 语言，系统导航沿用原生返回项并更新标题。
  - 原有业务按钮先配置，再由公共导航层收纳，不能被主题按钮覆盖。

### 7.4、<a id="swift-themes">全局主题</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [JobsThemeCenter](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftBaseDefines@Pods/JobsTheme.swift) 位于 `JobsSwiftBaseDefines`。宿主在启动时调用 `try JobsThemeCenter.shared.configure(resource: "JobsThemeResources")` 读取[主题资源](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/其他/Resources/Json文件/JobsThemeResources.json)。切换用 `JobsThemeCenter.shared.setMode(.system)`、`.light` 或 `.dark`。主题中心维护当前选择、弱引用绑定及 `.JobsThemeDidChange` 通知。
- 除基本背景和文本色外，还支持 `background.emphasizedCard`、`text.onEmphasizedCard`、`text.onEmphasizedCard.secondary`、`background.floatingControl`、`background.menu`、`text.action`、`background.foldCard`、`text.selectedTab` 和 `separator.opaque` 九个语义色，涵盖卡片、悬浮操作、菜单、Tab 和设置分隔线。内建明暗值由宿主主题 JSON 定义，缺少这些角色的旧包使用基础层回退。
- `JobsSwiftDSL` 的 `byBackgroundColor`、`byTextColor`、`byTitleColor` 可识别带有主题标记的 `JobsCor`。主题改变时重放已登记的资源。对于直接表达语义的控件，优先使用 `byThemeBackground`、`byThemeTextColor`。
- 每个 `SceneDelegate` 在 `window.didSet` 将本窗口绑定到 `applicationWindow.appearance`。明暗两种固定模式写入该窗口的 `overrideUserInterfaceStyle`，系统与自定义模式恢复 `.unspecified`。系统外观变化由 `updateSystemAppearance` 同步。
- `byAccessoryType(...)` / `byEditingAccessoryType(...)` 为原生 Cell 箭头绑定局部外观，保持系统形状并跟随 App 主题；移除箭头或改用自定义附件时恢复原外观，调用方显式指定的外观优先。
- 资源包由 App 提供。图片需要显式调用 `byThemeImage` 或 `byThemeBackgroundImage`，固定图片保持原样。
- 自定义绘制、`CGColor`、`CALayer`、CoreText 和第三方容器使用 `JobsThemeCenter.bind(...)` 显式登记背景 / 文字资源，不以整页刷新代替资源绑定。

例如标签的背景、文字可以用控件上的主题接口。边框颜色需要重新解析，再赋给图层。这里用 `object` 取回绑定对象，避免闭包强持有标签。

```swift
let center = JobsThemeCenter.shared
let label = UILabel.jobsMake { _ in }
    .byThemeBackground(.emphasizedCard)
    .byThemeTextColor(.onEmphasizedCard)
    .byText("主题预览".tr)
    .byBorderWidth(1)

center.bind(label,
            slot: "preview.border") { object, theme in
    guard let preview = object as? UILabel else {
        return
    }
    preview.byBorderColor(theme.resolvedColor(.opaqueSeparator))
}
```

同一个对象使用不同的 `slot` 分别管理各个属性。撤去边框的自动更新时调用 `center.unbind(label, slot: "preview.border")`。

### 7.5、<a id="swift-page-template">页面标准骨架</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import UIKit
import SnapKit               // 约束布局
import GKNavigationBarSwift  // 导航栏布局
import Jobsl10n              // 多语言
import JobsByUIKit           // 控件与事件
import JobsSwiftDSL          // 链式配置
import JobsInheritance       // 页面基类
import JobsSwiftBaseDefines  // 颜色、字体与布尔常量

final class FeatureDemoVC: BaseVC {

    private lazy var contentView = UIView.jobsMake { _ in }
        .byBackgroundColor(JobsCor.systemBackground)
        .byAddTo(view) { [unowned self] make in
            make.top.equalTo(self.gk_navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }

    override func viewDidLoad() {
        super.viewDidLoad()
        jobsSetupGKNav(title: "功能演示".tr)
        contentView.byVisible(YES)
    }
}
```

- 长期进入视图层级、绑定事件 / 约束 / delegate 或可能刷新换肤的对象，必须是类型属性并使用懒加载。
- UI 布局统一使用 [**SnapKit**](https://github.com/SnapKit/SnapKit)；首次约束 `makeConstraints`，常量变化 `update`，结构变化才 `remake`。
- `viewDidLoad` 只编排导航、唤醒 UI、绑定数据和首屏请求，不承载大段创建与业务状态机。
- UI 验证覆盖初始、布局、交互、刷新 / 停止、前后台、明暗主题、键盘、弹层和自定义绘制状态。

## 八、<a id="swift-pod-management">本地 Pod 与依赖治理</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<a id="swift-pod-layout">标准目录</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```text
JobsModules/FeatureName@Pods/
├── Core/                      # Swift / Objective-C / C 系统源码
├── Resource/                  # 图片、字体、音视频、JSON、strings、xcprivacy
├── Support/                   # 必要的兼容或桥接实现
├── FeatureName.podspec
├── README.md
└── LICENSE
```

- `Core` 只保留一层真实目录；不要再虚拟套一层同名 `Core`。
- `Resource` 与 `Core` 平级，没有资源时不强制创建。
- 聚合入口、README、podspec、Package 清单和发布脚本可以留在根部。
- Pod 内一个主类型及其 extension、资源适配文件用同名目录成组，避免大量源码平铺在功能根目录。

### 8.2、<a id="swift-podspec">Podspec 职责</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 配置 | 规则 |
| --- | --- |
| `source_files` | 只覆盖真实源码，排除 README、脚本、样例和生成物。 |
| `resource_bundles` | 自建资源使用独立 Bundle 名，调用方不假设 `Bundle.main`。 |
| `dependency` | 写完整的直接依赖，不能依赖宿主碰巧已经安装。 |
| `platform` | 取本 Pod 能力真实最低版本，不机械复制宿主版本。 |
| `swift_version` | 与当前工具链和源码语法一致。 |
| `subspec` | 只为真实可选能力拆分，不用 subspec 掩盖循环依赖。 |

- `JobsAppDoor` 使用 `Core / Resource` subspec 与独立资源 Bundle。
- `JobsNetworking` 使用 `Core / AF5 / Async / PromiseKit` 表达兼容与并发模型边界。
- `JobsSwiftRefresher` 使用 `Core / Lottie / SDWebImage` 让动画素材能力按需安装。
- `JobsBluetooth` 将 `PrivacyInfo.xcprivacy` 通过资源 Bundle 交付。
- `JobsAdvancedMessageList` 通过宿主配置使用 `UITableViewCell` 或 `UICollectionViewCell`，并独立启用左滑和长按。普通表格也可直接引入两项手势 Pod。[组件与操作接口](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsAdvancedMessageList@Pods/README.md)

### 8.3、<a id="swift-dependency-direction">依赖方向</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 基础定义层不能依赖 UI 业务层；功能 Pod 可以依赖基础层，基础层不能反向依赖功能 Pod。
- 链式 DSL 默认返回当前具体对象类型；子类专属能力不能接在会把静态类型降为父类的 DSL 后面。
- 业务层不直接调用已纳入 Jobs 封装的系统 API；封装缺失时先补 `JobsSwiftDSL` / `JobsByUIKit`，再回到调用方。
- Apple API 的版本差异和 deprecated 回退在封装内部处理；业务调用方不重复写新旧分支。
- 使用 `JobsCor`、`JobsFont`、`YES` / `NO` 的文件显式导入 `JobsSwiftBaseDefines`，使用纯 DSL 的 Pod 显式依赖并导入 `JobsSwiftDSL`。

### 8.4、<a id="swift-podfile">`Podfile` 与脚本边界</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `Podfile.deps` 不执行外部脚本，只声明 Pods。
- `Podfile` 中脚本统一经 `jobs_run_external_script(...)`，调用前检查文件、解释器、权限和执行条件。
- Flutter、Unity、SPM、依赖报告与 CodeGraph 默认属于可选增强；脚本缺失、权限失败或主动跳过时不阻塞 `pod install`。
- 用户明确选择执行 SPM 门禁后，构建或测试失败可以停止集成，因为这是已选择的验证动作。
- `post_install` 统一宿主与 Pods Build Settings，`post_integrate` 再处理安装完成后的 CodeGraph。

### 8.5、<a id="swift-pod-changes">修改本地 Pod 后的同步扫描</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 同步检查宿主 import、类型 / 方法调用、Demo 入口、其它 Pod 的依赖、`Podfile.deps`、README、SwiftDoc 和 CodeSnippets。
- 删除或重命名时同时处理目录、文件、公开类型、菜单文案、资源名和依赖声明。
- 资源变化同步检查 resource bundle、podspec、访问 helper 和最终构建产物。
- 没有执行依赖生成流程时，最终说明 `Podfile.lock`、Pods 工程和依赖报告仍待刷新，不手工伪造一致。

### 8.6、<a id="swift-device-gate">设备越狱风险信号与业务门禁</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [JobsSwiftDeviceGuard](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsSwiftDeviceGuard@Pods/README.md) 独立封装路径、当前进程已加载镜像和可选沙盒写入三类信号，无其它 Pod 依赖。默认只读，显式开启写探测后使用随机独占文件并清理；报告保留命中、跳过、不可用和清理错误。
- `JobsDeviceGuard.inspectAsync(configuration:completion:)` 在后台执行、主线程回调，不缓存检测结果。同类多条路径仅算一类，默认两类命中标记 `jailbroken`；单类为 `suspicious`，零命中但探测不可用为 `indeterminate`；模拟器、Mac Catalyst 与 Mac 上的 iOS App 返回 `unsupported`。
- 检测核心不能阻止 iOS 安装；`noIndicators` 仅表示本次未发现特征，`report.shouldRestrict` 仍只是保守建议。宿主已使用 `JobsDeviceLaunchGate.shared.evaluateAtLaunch()` 在 `AppDelegate` 首个启动步骤同步只读检测，默认仅 `report.isJailbroken` 命中时返回 `true`、停止后续显式业务初始化与 `super` 启动；Scene 直接显示全屏原生拦截根页面，不创建正常根页面、开屏、Flutter 引擎或 Flutter 视图。`suspicious`、`indeterminate`、`unsupported` 按当前策略继续启动，不代表可信。
- 宿主预埋 `configureBeforeLaunch(policy:blockedViewControllerFactory:)`，只能在首个判定前配置；`decision`、`isDeviceBlocked` 与 `allowsBusinessInitialization` 提供冻结启动状态，多 Scene、现有 URL / 活动恢复 / 快捷与生命周期回调沿用同一结果。工厂每次返回新的无业务初始化原生页；不提供运行中重置或逐请求拦截。测试专用编译标志不进入 Release 的运行配置。
- 宿主“系统能力与硬件通信”分组提供独立 Demo：只读复检、显式写探测、先复检再门禁、三类完整结果与诊断。OC 新工程使用平行本地 Pod，OC 老工程在主工程集成同语义实现。

## 九、<a id="swift-resources">资源、多语言、隐私与系统扩展</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 9.1、<a id="swift-app-resources">宿主资源</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- App 通用资源放 `JobsSwiftBaseConfigDemo/其他/Resources/`，按类型分目录；不要把图片、JSON、字体和视频散落在控制器目录。
- 颜色优先使用语义 Asset 或 `JobsCor`；系统字体使用 `JobsFont`，不拿某个语言字体替代系统 fallback 语义。
- 本地图、网络图、SVG、Icon Font 和 Unicode 图标优先通过 `JobsImageTools` / `JobsIconfont` 等统一门面访问。
- 新增入口图标先从 [**iconfont**](https://www.iconfont.cn/) 选择语义匹配资源，落入实际使用的 Assets 或 Pod Resource Bundle；业务代码不散落远程 URL 和 codepoint。

### 9.2、<a id="swift-pod-resources">Pod 资源</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 功能资源跟随功能 Pod，通过 `resource_bundles` 交付。
- Bundle 名是公开契约，重命名时同步修改 podspec、访问 helper、README、Demo 和测试。
- 资源访问失败必须有可见兜底或明确错误，不能因为图片缺失直接崩溃。
- 动图、视频和大 JSON 需要评估首屏解码、内存峰值、后台行为和缓存清理。
- Markdown 文档浏览功能由 `JobsSwiftMarkdown` 提供运行时资源；宿主 Build Phase 扫描仓库内 Jobs 自有 `*.md`，保留相对目录并复制本地引用资源到 `JobsMarkdownDocuments.bundle`。设备端只读取该构建产物，不依赖开发机文件路径。

### 9.3、<a id="swift-localization">多语言</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- App 文案使用 `Localizable.strings` 与 `.tr`；`Info.plist` 展示名和权限文案使用各语言 `InfoPlist.strings`。
- 宿主当前包含 `en`、`zh-Hans`、`zh-Hant`、`bo`、`ja`、`fr`、`ko`、`ru`、`es`、`de` 和 `tl` 语言资源。新增语言时检查 target membership、`CFBundleLocalizations` 和缺失 key。
- `jobsSetupGKNav` 支持翻译绑定，切换语言后导航标题也要刷新。
- 不把服务端原始错误、硬编码 Toast 或按钮下一步行为留在单一语言。

### 9.4、<a id="swift-permissions">权限、Entitlements 与 Privacy Manifest</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 权限 key 只在真实能力需要时启用，文案说明“为什么需要”和“用户会得到什么”，不写空泛占位。
- `Info.plist`、`InfoPlist.strings`、target capabilities 和调用代码必须成套存在。
- App Group、后台音频、本地网络、Bonjour、相册、相机、麦克风、蓝牙等能力分别核对系统版本和审核边界。
- 使用 Required Reason API 的自建 Pod，在自己的 `Resource/PrivacyInfo.xcprivacy` 中声明并由 podspec 打包；第三方清单不手工改写。

### 9.5、<a id="swift-widget">Widget Extension 与 App Group</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `JobsSwiftWidgetExtension/` 承载 WidgetKit target；`JobsSwiftWidgetShared/JobsSwiftWidgetSharedStore.swift` 是宿主与 Widget 的共享状态入口。
- App 与 Widget 的 Entitlements 必须使用完全相同的 App Group。
- 宿主写入共享状态后调用 `WidgetCenter.reloadTimelines`；Extension 只读取共享模型并生成 Timeline。
- Widget target 保持 `APPLICATION_EXTENSION_API_ONLY = YES`，不能引用仅 App 可用的 API 或把宿主 Pod 全量拖入扩展。
- 验证需要真机 / 模拟器桌面添加 Widget，不以宿主页预览卡片代替系统 Widget 运行证据。

### 9.6、<a id="swift-app-icons">AppIcon 与最终资源</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 备用 AppIcon 是编译期资源，名称必须与 Build Settings 和 Info 配置一致。
- 当前工程在 CocoaPods 资源阶段后重新合并主工程、Pods Assets 和 Icon Composer `*.icon`，生成最终 `Assets.car`。
- 相册照片只能作为 App 内副本；要成为桌面图标，必须制作无透明通道的 `1024×1024` 编译期资源并重新构建安装。
- 排查空白图标时检查最终安装包的 `Assets.car`，不能只看 `setAlternateIconName` 回调或中间 actool 输出。

## 十、<a id="swift-tooling">跨栈能力、工具链与 CI</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<a id="swift-network-and-storage">网络、数据、日志与崩溃</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 网络统一经 `JobsNetworking`；页面状态至少区分加载、成功、空、可重试失败、不可恢复失败和取消。
- 数据层按业务选择 WCDB、ObjectBox、文件 Cache、UserDefaults 或 Keychain，不把所有状态塞进单例。
- `CocoaLumberjack` 承担结构化日志，敏感字段必须脱敏；Debug 打印不能成为 Release 唯一观测手段。
- `CrashLogCenter` 在 Scene 即将进入前台时标记运行，激活时再次幂等标记，覆盖系统权限框造成的前台 inactive 阶段；只有其它 Scene 均已离开前台时才记录后台 / 断开安全点。进程终止时由 `AppDelegate` 补记，避免某个窗口后台覆盖仍在前台窗口的运行标记。
- 定时器、录音录像、网络帧队列、WebView、通知和观察者都要有停止、清理和后台策略。

本地数据库有两条现成调用路径。[JobsMobileDB](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsModules/JobsMobileDB@Pods/Core/JobsMobileDB.swift) 的 Pod 名为 `JobsMobileDB`，Swift 模块名为 `JobsMobileDBKit`。通用接口按 `open → call → close` 使用，下例把数据库文件、配置和指令留给业务方提供。无论调用成功还是抛错，都要关闭已打开的实例。

```swift
import JobsMobileDBKit  // JobsMobileDB 的 Swift 模块

private func execute(
    file: URL,
    configuration: [String: Any],
    command: [String: Any]
) async throws -> [String: Any] {
    let database = try await JobsMobileDB.open(file: file,
                                              configuration: configuration)
    do {
        let response = try await database.call(command)
        await database.close()
        return response
    } catch {
        await database.close()
        throw error
    }
}
```

[宿主的离线演示](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsSwiftBaseConfigDemo/业务逻辑/控制器/Demo@功能列表根目录/Section@数据库/Demo@JobsMobileDB/JobsMobileDBDemoStore.swift) 使用 `jmdb_demo_run`，通过 `defer` 调用 `jmdb_demo_release`。接入时根据实际入口配对释放。

### 10.2、<a id="swift-flutter">Flutter Module</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `my_flutter/` 是可选 Flutter module；`Podfile` 先检查生成的 `podhelper.rb` 与 `Generated.xcconfig`。
- 环境或生成文件缺失时，通过 `Scripts/ScriptsByPods/配置Flutter环境.sh/` 和 `拉取Flutter侧三方资源.sh/` 尝试准备；失败默认降级为占位 helper，不阻塞原生主流程。
- `FlutterEngine` 由 `AppDelegate` 长期持有并注册 `FlutterBridge`，避免页面每次进入重复冷启动。
- Flutter 生成目录不作为手工维护源码；业务桥接协议放在 Jobs 自维护边界。

### 10.3、<a id="swift-unity">Unity</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- Unity 导出和 `.DerivedDataUnity` 是可选集成，不属于普通 Swift 页面源码。
- `pre_install` 仅在检测到 Unity 痕迹时清理 Bee / Tundra 中间缓存并解压大资源。
- 清理脚本要有范围保护，不对仓库根目录、用户目录或未知路径做递归删除。
- Unity 生成源码和缓存不做 Jobs Swift 风格批改；桥接层与宿主装配才进入维护范围。

### 10.4、<a id="swift-spm">本地 Swift Package Manager</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [JobsSPMDemoPackage](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsBySwiftPackageManager/JobsSPMDemoPackage/Package.swift) 是宿主可引用的零远程依赖 Library。
- [MacroDemo](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/JobsBySwiftPackageManager/JobsSPMDemoPackage/MacroDemo/Package.swift) 独立承载 `swift-syntax`、Macro、Client 与宏测试，不进入 App 的默认依赖图。
- 验证脚本依次执行解析、构建、测试和 Client；`pod install` 只提供一次可选门禁，不强制所有环境下载宏依赖。
- 根目录的 [Package.swift](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Package.swift) 由[脚本目录](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Scripts/ScriptsByPods/jobs_podspec_to_spm.rb)内的[转换脚本](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Scripts/ScriptsByPods/jobs_podspec_to_spm.rb/jobs_podspec_to_spm.rb)依据本地 Podspec 生成，提供 `JobsAllPods`。同一 target 不要同时链接同一模块的 Pod 和 SPM 产物。

### 10.5、<a id="swift-ci">依赖图、CodeGraph 与 CI</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `pod install` 与 `pod update` 成功后离线同步[依赖数据](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/官网/Dependencies/graph.json)（目录差异见第 6 章），检查声明中的循环依赖。[依赖图谱](https://jobskits.github.io/JobsSwiftBaseConfigDemo/#graph)提供双向查询、版本与第三方筛选。
- 仓库存在 `.codegraph/` 时，理解符号和调用路径优先使用 CodeGraph；索引是辅助证据，编译器和测试仍是正确性门禁。
- GitHub Actions 使用 workspace + App scheme 构建 iOS Simulator，并打包 `.app`；本地仅打开 `.xcodeproj` 不能代表集成构建成功。
- CI 应保持依赖安装、构建命令和产物路径可复现，避免写死个人证书、Cookie、Token 或开发机缓存。

## 十一、<a id="swift-checklist">新项目落地清单</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 11.1、<a id="swift-app-skeleton">先复制骨架，再做减法</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [ ] 修改 App、Tests、UITests、Extension target 名称和 Scheme。
- [ ] 修改 Bundle ID、Display Name、Development Team、版本号和 AppIcon。
- [ ] 统一部署目标、Swift 版本、静态链接和 User Script Sandboxing。
- [ ] 在 `Podfile` 的「目标工程」段修改主 target 和测试 target 名，按需移除旧版网络 Demo 依赖。在 `Podfile.deps` 中裁剪分组内的依赖。
- [ ] 从 `JobsInheritance` 依次核对 `JobsByUIKit`、`JobsSwiftDSL`、`JobsSwiftBaseDefines`、`JobsSwiftBlock` 的依赖，保留各模块实际需要的分支。
- [ ] 按真实需求决定 Flutter、Unity、SPM、Widget 和 App Group，不把演示能力全部带进生产项目。

### 11.2、<a id="swift-app-startup">启动与根页面</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [ ] `AppDelegate` 只保留生产需要的全局初始化，Demo 数据解析和测试打印迁出。
- [ ] `SceneDelegate` 创建 Window，并通过唯一工厂返回根容器。
- [ ] 根容器决定 Navigation / SideDrawer / TabBar，不让业务页私自重建应用根层级。
- [ ] 开屏、深链、推送和登录态跳转都通过可测试的路由 / 配置入口编排。
- [ ] 多 Scene 场景下，主题、语言、根切换和全局浮层覆盖全部 Window。

### 11.3、<a id="swift-system-capabilities">资源与系统能力</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [ ] 整理 `Resources/`，删除靶场无关大资源和未引用字体 / 视频。
- [ ] 对账 `Info.plist`、`InfoPlist.strings`、`Localizable.strings` 与权限调用。
- [ ] 对账 Entitlements、Capabilities、App Group、后台模式和 Extension Bundle ID。
- [ ] 自建 Pod 资源使用独立 Bundle；Privacy Manifest 跟随真实使用 API 的模块。
- [ ] AppIcon、备用图标和最终 `Assets.car` 在 Debug / Release 都能生成。

### 11.4、<a id="swift-components-and-business">组件与业务</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [ ] 页面继承 `BaseVC`，导航统一 `jobsSetupGKNav`。
- [ ] UI 使用属性 + 懒加载 + Jobs DSL + SnapKit。
- [ ] 按钮创建用 `UIButton.sys()` / `custom()`；背景与圆角走按钮专用配置管线。
- [ ] 颜色 / 字体使用 `JobsCor` / `JobsFont`，业务不依赖传递 import。
- [ ] 网络、缓存、日志、计时器、权限和通知分别通过稳定门面接入。
- [ ] 每个独立功能有独立 Demo / Feature 页面，空壳和聚合 Workbench 不作为完成标准。

### 11.5、<a id="swift-delivery">测试与交付</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [ ] Unit Tests 覆盖纯逻辑、解析、缓存键和状态机。
- [ ] UI Tests 覆盖启动、根入口、关键导航、主题和语言切换。
- [ ] CI 使用 workspace 构建，依赖和脚本在无个人环境时可以安全降级。
- [ ] README、SwiftDoc、Pod README、CodeSnippets 与真实 API 对齐。
- [ ] 删除、重命名或拆 Pod 后重新生成依赖图，并确认无循环依赖。

## 十二、<a id="swift-verification">验证与持续维护</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 12.1、<a id="swift-static-checks">低副作用静态检查</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先在 `JobsDocs` 根目录预览本文的目录转换。已跟踪的修改还可以用 `git diff --check` 检查空白错误。

```shell
node .jobs-markdown-toc/MarkdownToc.mjs preview \
  'iOSDoc/SwiftDoc/Swift工程项目框架配置方案.md/Swift工程项目框架配置方案.md' > /dev/null
git diff --check -- \
  'iOSDoc/SwiftDoc/Swift工程项目框架配置方案.md/Swift工程项目框架配置方案.md'
```

再到 `JobsSwiftBaseConfigDemo` 根目录检查宿主、扩展和依赖配置。

```shell
plutil -lint \
  JobsSwiftBaseConfigDemo/Info.plist \
  JobsSwiftBaseConfigDemo/其他/JobsSwiftBaseConfigDemo.entitlements \
  JobsSwiftWidgetExtension/Info.plist \
  JobsSwiftWidgetExtension/JobsSwiftWidgetExtension.entitlements

ruby -c Podfile
ruby -c Podfile.deps
```

- Markdown 还要检查标题层级、代码围栏、相对图片、内部锚点、专有名词链接和列表缩进。
- 改动 Swift 文件时，对变更文件执行 `xcrun swiftc -frontend -parse`；这只能证明语法可解析，不能替代模块编译。
- 改动 podspec 时先做语法 / spec 解析，再生成依赖报告；不把旧报告当当前证据。

### 12.2、<a id="swift-risk-checks">按风险升级验证</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 变更类型 | 最低验证 | 完整验证 |
| --- | --- | --- |
| 纯文档 | 标题、围栏、链接、图片、`git diff --check` | 人工通读代码示例与当前 API。 |
| Swift 源码 | Parse + 定向静态扫描 | 对应 Pod / Scheme 编译与相关测试。 |
| Pod / podspec | spec 解析、直接依赖扫描 | `pod install`、workspace `-list`、真实 Scheme 构建。 |
| 资源 / AppIcon | 路径、声明、尺寸、透明通道 | 检查最终 Bundle / `Assets.car` 并安装验证。 |
| UI / 主题 / 生命周期 | 静态调用链与约束检查 | 模拟器 / 真机覆盖全状态，不以静态检查冒充视觉证据。 |
| Widget / App Group | Entitlements 与共享 key 一致 | 系统桌面添加 Widget、写入共享状态并刷新 Timeline。 |
| Flutter / Unity / SPM | 脚本语法与路径检查 | 选择执行对应门禁、构建或运行示例。 |

- `pod install`、`xcodebuild`、清缓存、下载依赖等有副作用命令，只在任务确实需要时执行并明确范围。
- workspace 构建失败时区分本轮改动、项目格式 / 缓存、第三方依赖和既有环境错误，不把所有失败都归因于当前文档或组件。
- 静态通过、模块编译通过、App 编译通过、模拟器表现和真机表现是五种不同证据，交付时分别说明。
- 页面巡检清单与执行脚本放在本工程 `Scripts/ScriptsByDevTools/【MacOS】🧪iOS自动巡检.command/`，分别支持 iOS 模拟器与 iPhone 真机。Debug 的 `--jobs-coverage-route` 入口复用真实页面工厂，目标真正入窗后才发布就绪标记；Release 不启用该路由。登录 Demo 仍执行本地输入校验，未接入的服务端认证不能记录为登录成功。
- `JobsGestureUnlock` 的 Debug 公开入口 `debugReplayNodeSequence(_:)` 复用原节点命中、补点、去重与结束回调，只作为组件状态机测试，不生成系统触摸。九宫格 Demo 同时保留真实短轨迹及四点 A/B 触摸场景，报告分开统计；巡检保存图案和目录排序使用独立偏好键，不覆盖正常演示状态。调用方式见对应 Pod 的 README 与宿主 Demo；公共 Xcode CodeSnippets 当前没有该测试入口的既有片段。

### 12.3、<a id="swift-docs-maintenance">文档防漂移</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 新增或修改 Swift 底层自建 API：同步 Swift 对应实现、公开入口、相关 Pod / 根 README、宿主示例、本文相关章节以及公共 Xcode 代码块目录 `~/Library/Developer/Xcode/UserData/CodeSnippets`；没有对应项也要完成检索并在交付中说明。
- OC 底层自建 API 按相同流程同步 OC 新老工程对应实现、相关 README / Demo、两份《OC工程项目框架配置方案@Jobs.md》和同一个公共 Xcode CodeSnippets 目录。
- 修改 `Podfile` / `Podfile.deps`：更新依赖分层、脚本边界和新项目落地说明，不在文档复制完整依赖清单。
- 修改启动、根容器、导航、主题、语言或 Widget：同步更新调用流程与全生命周期验证项。
- 生成报告只记录生成器真实输出；人工结论放在非生成文档中，避免下次生成被覆盖。
- 文档示例应能直接复制，但仍需按使用模块保留最小必要 import、依赖和系统版本边界。


## 十三、<a id="swift-stability">自建 Pod 稳定性与编译门禁</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

当前宿主最低系统为 iOS 15.6，与已集成 LiveChat 的要求一致；独立 Pod 的最低系统仍以各自 Podspec 和独立消费验证为准。生产 source glob 排除测试、示例和临时文件，实际使用 UserDefaults、文件时间或系统运行时间的模块随独立资源 bundle 交付隐私原因清单。

### 13.1、<a id="swift-migration">稳定性接口与迁移</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 能力 | 当前合同与调用调整 |
| --- | --- |
| 网络 | query 与 JSON / form body 独立编码；请求每次执行有身份；取消撤销退避任务；下载通过状态和内容校验后才替换目标文件。 |
| Crypto | 默认格式验证完整性。旧 `0x02` CBC 仅由显式 legacy 入口迁移，默认解密拒绝；已有存量需按 JobsCryptoKit README 处理。 |
| BRPicker | `awaitResult()` 为 `async throws`，调用使用 `try await`；Task / 面板取消进入一次性终态；需要 nil 时用 `awaitResultOrNil()`。 |
| WebView | 配置在首文档前重建；文档加载后修改通过 `lastConfigurationError` 报告；默认桥接只允许本地 file 文档的主 frame，远程完整 origin 必须显式加入 `bridgeAllowedOrigins`。 |
| 本地化 | 同一对象不同属性使用不同 `slot`，相同 slot 替换而不是累积；`unbind(target, slot:)` 精确解除。 |
| Sendable | `AnySendableBox` 仅接收 Sendable 值；JobsText 不再声明任意属性字典可安全跨 actor，跨边界用 `asString` 或业务不可变快照。 |
| PNPlayer | 主线程隔离；`byAttach` 同步实际 MTKView 配置；Metal 错误及视频错误走公开回调，宿主 Demo 展示失败。 |
| SwiftTools | 默认 Core + Flutter 保持宿主兼容；`JobsSwiftTools/Core` 不包含 FlutterBridge，不硬引 Flutter engine / registrant。 |

### 13.2、<a id="swift-build-tests">编译与回归入口</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 `JobsSwiftBaseConfigDemo` 仓库根目录运行以下命令。

```shell
JOBS_POD_INSTALL_PURE=1 pod install --no-repo-update
ruby Scripts/Tests/JobsPodsUpgrade/validate_builds.rb
ruby Scripts/Tests/JobsPodsUpgrade/validate_builds.rb --host-only --configuration Release
```

全量验证器先逐个编译自建 Pod；每个 Pod 必须存在对应的集成 scheme，全部单元成功才构建 workspace 主 App。`--pods JobsNetworking --skip-host` 可用于定向修复，不能替代最终全量验收。JSON 结果与逐模块日志可追溯；DerivedData 位于临时目录，避开主工程成功打包阶段会重新整理的 `build/`。

核心数值、任务、Worker、Patch、加密回归与 UIKit / WebView / Picker 的 XCTest 位于 [Scripts/Tests/JobsPodsUpgrade](<https://github.com/JobsKits/JobsSwiftBaseConfigDemo/tree/472e1a41298c4bb956eef8be7ed41d1cc134eb96/Scripts/Tests/JobsPodsUpgrade>)（从工程根目录定位）。Timer fixture 仅验证上层状态机，实际 Timer 仍由 iOS 模块编译与宿主 XCTest 检查。单元编译、App 编译、模拟器测试与真机行为分别记录，不互相代替。

升级与编译的历史证据见项目相关报告目录《JobsByPods升级与编译验收报告.md》。当前自建模块的空壳排查与清理范围见[双端空壳排查报告](https://github.com/JobsKits/JobsSwiftBaseConfigDemo/blob/472e1a41298c4bb956eef8be7ed41d1cc134eb96/.项目相关报告/OC新工程与Swift空壳排查报告.md)；历史验收数量不代表当前模块数量。


<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
