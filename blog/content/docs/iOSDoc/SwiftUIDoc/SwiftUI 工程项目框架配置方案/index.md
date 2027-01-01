---
title: "SwiftUI 工程项目框架配置方案"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1620
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、从靶场找到可复用的实现 - 1.1、在靶场运行示例 - 1.2、我要做什么、先看哪个实现 - 1.3、加一个页面需要改哪里 - 二、AppDelegate 初始化与调用顺序 - 2.1、为什么最后才调用 byStart() - 三、App 与窗口、语言、导航 - 3.1、把代理放在哪一行 - 3.2、一个"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从靶场找到可复用的实现](#project)
  - [1.1、在靶场运行示例](#run)
  - [1.2、我要做什么、先看哪个实现](#ownership)
  - [1.3、加一个页面需要改哪里](#register)
- [二、AppDelegate 初始化与调用顺序](#delegate)
  - [2.1、为什么最后才调用 byStart()](#startup-order)
- [三、App 与窗口、语言、导航](#scene)
  - [3.1、把代理放在哪一行](#app-entry)
  - [3.2、一个进程，多棵视图树](#scene-binding)
  - [3.3、语言、外观与通知分别由谁维护](#language)
  - [3.4、标题、系统返回和右上角按钮](#navigation)
- [四、把常用控件封装成可继续链式调用的 API](#controls)
  - [4.1、封装定义与返回类型](#view-dsl)
  - [4.2、标签、标题卡片和保存按钮](#button-label)
  - [4.3、输入框和键盘提交共用校验](#field)
  - [4.4、一份资料要在哪一层保存](#data)
  - [4.5、JobsDesignScale 比例尺和列表身份](#scale-list)
  - [4.6、用 JobsNameNotice 发布事件，用 byNameSaved 订阅](#jobs-notice)
  - [4.7、把收藏行和昵称编辑页接到父页面](#jobs-values)
  - [4.8、独立页面片段与宿主接法](#jobs-forms)
- [五、复用靶场的本地模块](#modules)
  - [5.1、侧滑菜单收起后再 push](#drawer)
  - [5.2、匹配与高亮采用同一查询](#search)
  - [5.3、登录、注册与找回密码](#account)
  - [5.4、多媒体场景先看这些模块](#more-modules)
- [六、调试面板、环境与网络请求](#panel)
  - [6.1、顺序、隐藏与持久化](#environment)
  - [6.2、网络 Demo 与图片](#network)
  - [6.3、Debug 与 Release 验证](#verify)
  - [6.4、弱网能力边界](#weak)
- [七、SwiftUI 接 Flutter、Unity 和网页](#bridge)
  - [7.1、SwiftUI 打开 Flutter 编辑页，改完后回传](#flutter)
  - [7.2、SwiftUI 启动 Unity 全屏场景，再回到原窗口](#unity)
  - [7.3、SwiftUI 和网页互相发消息](#web)
- [八、Xcode 代码片段按补全词查](#snippets)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：960（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

用 <u>[**Swift**](https://www.swift.org/)</u> 写 [**UIKit**](https://developer.apple.com/documentation/uikit) 时，习惯从 `UIButton.sys()` 一路配到点击事件和约束。换成 SwiftUI，我先把“昵称存在哪、什么时候能保存、保存后通知谁”写清楚。按钮仍能用点语法一行配一件事，SwiftUI 会根据最新状态重新计算依赖它的视图。

```swift
Button("保存",
       action: save)
    .byPrimaryAction(enabled: !value.isEmpty) // Jobs 把主按钮外观和禁用条件放在一起
    .accessibilityIdentifier("profile.save") // 继续接系统修饰符
```

这段放在页面的 `body` 里，`value` 和 `save` 由页面提供。[完整输入与提交示例](#field)可以直接展开。`byPrimaryAction` 来自[靶场的 JobsSwiftUIControls.swift](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIControls/JobsSwiftUIControls.swift)。移到独立工程，先复制[封装定义](#controls)，再复制调用。

| 我要做什么 | 直接看这里 | 运行或使用入口 |
| --- | --- | --- |
| 从 OC、Swift UIKit 快速转过来 | [多语言、通知、比例尺、传值、Block、导航与基础控件](../SwiftUI相关经验/SwiftUI相关经验.md#ui-section-1) | `JobsSwiftUIQuick` |
| 理清谁负责启动、谁负责窗口 | [AppDelegate 启动配置](#delegate) · [App 与根视图](#scene) | `JobsSwiftUIDebugPanel`、`JobsSwiftUIApp` |
| 找已有的二级 API | [控件与表单](#controls) · [页面传值](#data) · [侧滑、搜索与登录](#modules) | [全部补全词](#snippets) |
| 选环境、发请求、定位失败 | [调试面板](#panel) · [网络和重试](#network) | Debug 的「SwiftUI Debug 调试面板」 |
| [**Flutter**](https://flutter.dev/) 和原生互传文本 | [引入引擎、打开页面、回传](#flutter) | `flutterBridge` |
| 从原生进入 [**Unity**](https://unity.com/) 并返回 | [导出、装配、收发与卸载](#unity) | `unityBridge` |
| 网页和原生互相调用 | [WebKit 双向消息](#web) | `webBridge` |

## 一、<span id="project">从靶场找到可复用的实现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 1.1、<span id="run">在靶场运行示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 同级放置 [SwiftUI 靶场](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/README.md) 和 [Swift UIKit 靶场](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftBaseConfigDemo/README.md)。源码链接按 `JobsDocs` 与 `JobsBaseConfig` 在同一父目录的工作树布局编写。只下载文档时，可在[工程仓库](https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo)按文件名定位已发布内容。
- 按[安装说明](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/README.md#swiftui-run)准备依赖后，用 [**Xcode**](https://developer.apple.com/xcode) 打开 [JobsSwiftUIBaseConfigDemo.xcworkspace](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo.xcworkspace)，选 `JobsSwiftUIBaseConfigDemo` Scheme。主应用支持 iPhone 和 iPad，最低系统 17.0，`SWIFT_VERSION = 5.0`。
- 点「功能实验室 → 实用UI@Sys」或用右上角搜索。想反复跑单页，在 Debug Scheme 的 Arguments Passed On Launch 中分开添加 `--jobs-coverage-route` 和路由 ID，如 `webBridge`。用完取消勾选。直达模式绕过首页，检查返回、最近记录和抽屉时从正常首页进入。
- 下面的组件都按 App 工作区讲解。[Bazel 独立示例](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/README.md#bazel)只带部分组件。涉及 Flutter、Unity、自有词库和调试入口时使用完整宿主。

### 1.2、<span id="ownership">我要做什么、先看哪个实现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 任务 | 真实入口 | 容易用错的地方 |
| --- | --- | --- |
| 应用级启动 / 窗口 | [App](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemoApp.swift) · [AppDelegate](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIDebugAppDelegate.swift) | `byStart()` 恢复环境，`.jobsSwiftUIDebugPanel()` 绑定窗口，两步职责不同 |
| 页面注册与路由 | [DemoFeature](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/DemoFeature.swift) · [DemoHomeView](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/DemoHomeView.swift) | 稳定 ID 存进历史，标题随语言变化 |
| 列表 / 搜索 / 速览 | [DemoListView](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/DemoListView.swift) · [DemoSearchView](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/DemoSearchView/) · [DemoGalleryGrid](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@组件速览/DemoGalleryGrid.swift) | 用同一注册表，搜索记录和最近打开记录分开 |
| 全局外观与词库 | [AppPreferences](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppPreferences.swift) · [AppPalette](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppPalette.swift) · [AppText](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppText.swift) | 别给每个子页面重新建一份设置 |
| 主按钮和输入框 | [封装源码](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIControls/JobsSwiftUIControls.swift) · [Unity 页面](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityDemoView/JobsUnityDemoView.swift) | `some View` 允许继续链式调用通用修饰符，专属操作先做 |
| 调试请求 | [宿主地址](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIDebugNetworkEnvironment.swift) · [请求页面](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/JobsSwiftUIDebugPanelDemoView.swift) | 只对读取此地址的请求生效 |
| 本地组件 | [JobsModules](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/README.md) · [依赖声明](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Podfile.deps) | 共享 `JobsSwiftDSL` 来自相邻 UIKit 工程，`JobsSwiftUIControls` 是 App 内扩展 |
| 安装与编译 | [Podfile](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Podfile) · [工程配置](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj) | [**CocoaPods**](https://cocoapods.org/) 安装与构建时嵌入引擎分开 |

对应 [Swift 工程的封装方案](../../SwiftDoc/Swift工程项目框架配置方案.md/Swift工程项目框架配置方案.md#swift-api)，这里按三层找代码。系统控件保留自己的初始化器；同一组外观、事件或可访问性设置下沉到 `View` 扩展；涉及独立状态、资源和异步任务的能力归到组件或专用适配器。在 `UIViewRepresentable` 内操作 `WKWebView` 这类引用对象时，继续复用对应的 `JobsSwiftDSL`。

### 1.3、<span id="register">加一个页面需要改哪里</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用网页为例。在 [DemoFeature.swift](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/DemoFeature.swift) 声明 `case webBridge`，依次补齐 `title`、`subtitle`、`symbol` 和 `destination`。`destination` 返回 `WebBridgeDemoView()`。如果是数据库页，还要加入 `databaseFeatures`。主工程用 Xcode 同步文件夹接收源码，放到目标目录后仍应确认 target membership。

| 位置 | 网页示例的值 | 为什么这样放 |
| --- | --- | --- |
| 身份 | `webBridge` | `rawValue` 同时服务路由、排序、最近记录与巡检 |
| 标题与说明 | `SwiftUI ↔ JavaScript` 和 `AppText.text("向本地网页发送消息，点网页按钮回传结果")` | 技术名保留原文，操作说明按语种切换 |
| 图标 | `globe` | 使用系统符号，选型时核对最低系统 |
| 导航 | `path.append(.feature(feature))` | `DemoHomeRoute` 统一分发，避免每个 Cell 自己建立导航栈 |
| 历史 | `recentHistory.record(feature.rawValue)` | 普通路由进入目标时登记，移除重复项，最多 30 项 |

## 二、<span id="delegate">AppDelegate 初始化与调用顺序</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的项目里，习惯从 `application:didFinishLaunchingWithOptions:` 开始看。这里先看 `@main` 的 `App`。它用 [`@UIApplicationDelegateAdaptor`](https://developer.apple.com/documentation/swiftui/uiapplicationdelegateadaptor) 把这个启动回调交给 UIKit。代理配置进程级工具，`WindowGroup` 决定每个窗口显示什么。

**展开位置**　`JobsSwiftUIDebugPanel` 是一份完整代理类型。靶场已经有[同名实现](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIDebugAppDelegate.swift)，阅读时对照即可。移植时放进单独的 Swift 文件，替换宿主的翻译函数、网络环境与目标页。三套环境共用同一组配置方法，重点看首个环境的字段含义和最后的注册顺序。`.byImage(nil)` 展示不传图标时的默认行为。

```swift
#if DEBUG
import UIKit
import JobsSwiftUIDebugPanel

final class JobsSwiftUIDebugAppDelegate: NSObject,
                                         UIApplicationDelegate {

    func application( // 应用启动时配置一次，后续新增窗口不重复注册
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil // 系统可通过启动参数传入打开应用的原因
    ) -> Bool {
        let local = JobsSwiftUIDebugEnvironment().byIdentifier("local") // 保存稳定标识，改标题不影响恢复
            .byTitle("本地 Mock") // 显示标题交给宿主翻译
            .byBaseURL("http://127.0.0.1:18080") // 模拟器可访问开发机，真机回环指向自身
        let test = JobsSwiftUIDebugEnvironment().byIdentifier("httpbin")
            .byTitle("公共测试")
            .byBaseURL("https://httpbin.org") // 这里只填服务根地址，示例页另拼 /get
        let staging = JobsSwiftUIDebugEnvironment().byIdentifier("postman")
            .byTitle("联调测试")
            .byBaseURL("https://postman-echo.com")

        let demo = JobsSwiftUIDebugAction().byTitle("SwiftUI 调试面板使用示例")
            .byImage(nil)
            .byDestination { // 等用户点开工具再创建页面
                JobsSwiftUIDebugPanelDemoView() // 点击后由面板自己的导航栈打开
            }
        let inspect = JobsSwiftUIDebugAction().byTitle("查看当前环境")
            .byAction { // 直接执行动作，无需创建新页面
                let current = JobsSwiftUIDebugPanel.shared.currentEnvironment // 读取点击当时的选择
                let title = AppText.text(current?.title ?? "未配置")
                let url = current?.baseURL ?? ""
                JobsSwiftUIDebugPanel.shared.byFeedback(title + "\n" + url)
            }

        JobsSwiftUIDebugPanel.shared.byTextProvider(AppText.text) // 面板复用宿主的翻译函数
            .byEnvironments([local, // 已存标识和默认标识都失效时，选第一个有效环境
                             test,
                             staging])
            .byDefaultEnvironmentIdentifier("local") // 无有效历史选择时才用该标识
            .byEnvironmentChanged { environment in // 启动恢复与手动切换都要更新请求地址
                JobsSwiftUIDebugNetworkEnvironment.shared.byBaseURL(environment.baseURL) // 写回宿主可观察的网络配置
            }
            .byActions([demo, // 自定义工具按数组顺序排在环境切换之后
                        inspect])
            .byStart() // 先注册回调再启动，才能收到首次恢复的环境
        return true // 表示启动处理成功，与测试服务能否连通无关
    }
}
#endif
```

### 2.1、<span id="startup-order">为什么最后才调用 byStart()</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[面板管理器](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIDebugPanel@Pods/Core/JobsSwiftUIDebugPanel/JobsSwiftUIDebugPanel.swift)在 `byStart()` 的开头就执行 `restoreEnvironment()`。它会立即触发选择逻辑。回调放在 `byStart()` 后面，第一次恢复可能已经结束了。

| 行为 | 管理器具体做什么 | 宿主得到什么 |
| --- | --- | --- |
| `byEnvironments` | 只接受有 host 的 HTTP / HTTPS 地址，按标识保留第一个有效环境，并复制配置 | 之后再修改原模型不会自动更新面板 |
| `byDefaultEnvironmentIdentifier` | 保存默认标识，保留已有选择的优先级 | 用户选过 `postman` 后重启仍可恢复它 |
| `byEnvironmentChanged` | 保存一个闭包，再配置会替换它 | 选中时拿到整个环境，示例仅把 `baseURL` 写回 |
| `byActions` | 过滤空标题或没有行为的工具，保留数组次序 | 目标页与直接行为由各自的闭包承载 |
| `byStart` | 先恢复，再检查是否已启动，首次注册窗口和场景通知 | 重复调用不会叠加观察者，仍可能再次回调 |
| `select` | 写入 `currentEnvironment`、保存 ID、调用闭包、最后广播 `environmentDidChange` | 旧模块也能通过 `notification.object` 读取环境 |

如果只有调试浮窗没有出现，先看下面的根视图绑定。如果浮窗显示正确、请求地址仍旧，检查 `byEnvironmentChanged` 的注册顺序和请求实际读的环境对象。

## 三、<span id="scene">App 与窗口、语言、导航</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="app-entry">把代理放在哪一行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`JobsSwiftUIApp` 展示最小主入口。它依赖靶场已有的首页、设置、最近记录和色板。工程内只有一个 `@main`。合并时保留原 [debugRootView](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemoApp.swift) 的巡检参数分发，下面用普通首页展示挂载位置。

```swift
import SwiftUI
#if DEBUG
import JobsSwiftUIDebugPanel
#endif

@main
struct JobsSwiftUIBaseConfigDemoApp: App {

    @StateObject private var preferences = AppPreferences.shared // 整棵视图树共用外观和语言
    @StateObject private var recentHistory = DemoRecentHistory(availableIDs: DemoFeature.allCases.map(\.rawValue)) // 排除失效路由
    #if DEBUG
    @UIApplicationDelegateAdaptor(JobsSwiftUIDebugAppDelegate.self) private var debugDelegate // 由 SwiftUI 持有应用代理，所有窗口共用
    #endif

    var body: some Scene {
        WindowGroup { // 每个窗口获得自己的业务根视图
            Group {
                #if DEBUG
                DemoHomeView().jobsSwiftUIDebugPanel() // 把调试浮窗绑定到本窗口的根视图
                #else
                DemoHomeView()
                #endif
            }
            .environmentObject(preferences)
            .environmentObject(recentHistory) // 搜索、首页和最近页共用同一份记录
            .environment(\.locale, // 把语言带给遵循环境的系统控件
                         Locale(identifier: preferences.languageCode))
            .preferredColorScheme(preferences.colorScheme) // nil 跟随系统
            .tint(AppPalette.interactive)
            #if DEBUG
            .onChange(of: preferences.language) { _, _ in
                JobsSwiftUIDebugPanel.shared.byTextProvider(AppText.text) // 单独刷新浮窗文案，保留当前业务页面
            }
            #endif
        }
    }
}
```

### 3.2、<span id="scene-binding">一个进程，多棵视图树</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

根视图 Hook 找到自己的业务窗口，绑定到对应 `UIWindowScene`；管理器为已绑定的前台场景创建高层透明浮窗，不抢 key window。按钮支持单指拖动，保存当前场景的相对位置；整枚按钮钳制在安全区域，旋转后重新布局，拖动与点击／长按互斥。圆形以外的触摸穿透到原界面；点击推出后由独立浮层导航栈承载工具页。按钮始终在导航栈顶层，菜单、环境页和自定义页再次点击均关闭整棵调试导航栈并恢复穿透，返回打开前的业务页面；再次打开回到工具列表，所选环境保持。注入的 `jobsSwiftUIDebugOpenPanel` 仍只负责打开，重复调用不会关闭。场景失活隐藏、断开释放、业务窗口或绑定状态更换则重建。

根视图 Hook 观察宿主 `@Environment(\.colorScheme)`，同步浮窗 trait 与 SwiftUI 环境，已打开的工具列表、环境列表和自定义目标页同步刷新。宿主可以通过 `preferredColorScheme` 强制外观，值为 `nil` 时跟随系统；框架无需新的公开主题配置。全局“设置”提供白天、黑夜、跟随系统三种选择；各 Demo 读取同一设置。

根导航容器同样透明。iOS 18 起使用 [`containerBackground(_:for:)`](<https://developer.apple.com/documentation/swiftui/view/containerbackground(_:for:)>) 的 `.navigation` 背景；iOS 17 的窗口适配探针只清理自有浮层祖先，保持业务页面原有背景。

全局语言同样只在“设置”中管理，支持跟随系统及简体中文、繁体中文、藏文、英文、日文、法文、西班牙文、德文、俄罗斯文、韩文。宿主以 `AppPreferences` 保存选择，`AppText` 从打包词库读取文案；各页面观察同一状态，切换时保留导航与表单。Pod 用 `byTextProvider` 获取文案，宿主在语言改变时重新绑定以刷新已打开的浮层；Pod 不保存第二份语言偏好。

功能实验室的业务导航栈保留打开调试浮层前的状态。子页面通过 `@Environment(\.jobsSwiftUIDebugOpenPanel)` 获取打开行为。自定义 `byDestination` 返回任意 SwiftUI View 并获得同一环境值。`byAction` 直接执行行为。两种配置互斥，以最后配置为准。

### 3.3、<span id="language">语言、外观与通知分别由谁维护</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **靶场**　[设置页](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppSettingsView.swift)把选择写到 `$preferences.language`。[AppPreferences](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppPreferences.swift) 用 `com.jobs.swiftui.language` 持久化，初值 `system`。跟随系统时归一化首个偏好语言，无法识别时用英语。根视图同时注入 `.environmentObject(preferences)` 和 `.environment(\.locale, Locale(identifier: preferences.languageCode))`。前者用于订阅设置，后者给日期、数字等读取环境的控件。
- **加一条文案**　在 [AppText.json](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Resources/AppText.json) 的各语种下维护同一个中文键，例如 `"消息 %d"` 在英语下是 `"Message %d"`。[AppText](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppText.swift) 按当前语言、英语、键原文依次查找。页面在 `body` 中使用 `Text(AppText.text("设置"))`、`Text(AppText.text("消息 %d", count: count))` 或 `Text(AppText.format("普通按钮：%@", String(count)))`。`%d` 和 `%@` 的数量与类型必须一致。这个格式化入口本身不处理英语单复数。
- **切换后没更新**　确认当前页面通过 `@EnvironmentObject var preferences: AppPreferences` 或 `@ObservedObject` 观察同一个实例。只把译文放进 `@State` 会保留初始化时的旧字符串。存业务值、每次显示时翻译。权限弹窗的用途说明归各语种 `InfoPlist.strings`，与页面词库分开。
- **模块复用**　把 `AppText.text` 传给 `byTextProvider`，由宿主提供当前译文。系统控件读取 `\.locale`，面板切换语言时重新绑定翻译函数。

```swift
import SwiftUI

/// 靶场主 App 中展开。独立预览时必须从父级注入 AppPreferences.shared。
struct JobsLanguagePage: View {

    @EnvironmentObject private var preferences: AppPreferences // 订阅设置页的语言选择
    @State private var count = 3

    var body: some View {
        Form {
            Text(AppText.text("设置"))
            Stepper(AppText.text("消息 %d",
                                 count: count),
                    value: $count,
                    in: 0...100) // 参数个数和类型要与译文匹配
            Text(verbatim: preferences.languageCode)
        }.navigationTitle(AppText.text("设置"))
    }
}
```

[主题色表](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/AppPalette.swift)的 `interactive` 负责交互色，`secondaryText` 表示辅助说明。`preferences.appearance` 接受 `light`、`dark`、`system`。首选外观的 `nil` 代表继续观察系统。`.environment(\.locale, …)` 负责系统控件所见的语言环境。普通业务通知可以用 [JobsNameNotice 与 byNameSaved](#jobs-notice)。

### 3.4、<span id="navigation">标题、系统返回和右上角按钮</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`DemoHomeView` 用 `NavigationStack(path: $path)` 维护业务栈。`.demoNavigation()` 提供返回文案和主题菜单，标题由 `demoFeatureDestination` 设置。覆盖自己的右侧菜单时参照 [NavigationDemoView](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/NavigationDemoView.swift)，它是注册表中特意避开自动添加菜单的页面。模态弹出的编辑页可以有独立导航栈。

下面示例使用[控件扩展](#controls)的 `byNavigationBar`。在独立页面自己加右侧按钮时用它，接入已经自动提供右上角菜单的靶场页面时先确认动作是否重复。

```swift
import SwiftUI

/// 使用 JobsSwiftUIControls。只在业务根部创建导航栈。
struct JobsNavigationPage: View {

    @State private var path: [Int] = [] // 栈中只存可恢复的业务 ID

    var body: some View {
        NavigationStack(path: $path) { // 系统返回手势会同步写回 path
            List(1...3,
                 id: \.self) { id in
                NavigationLink("资料 \(id)",
                               value: id)
            }.navigationDestination(for: Int.self) { id in // 注册在列表外层
                Text("当前编号 \(id)").byNavigationBar("资料") {
                    Button("回首页") {
                        path.removeAll() // 一次清空当前栈
                    }
                }
            }
            .byNavigationBar("联系人") {
                Button("首项") {
                    path.append(1)
                }
            }
        }
    }
}
```

## 四、<span id="controls">把常用控件封装成可继续链式调用的 API</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

靶场示例见[按钮和菜单](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ButtonMenuDemoView.swift)、[输入与焦点](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/InputFieldsDemoView.swift)、[图文标签](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/TextImageDemoView.swift)、[开关与滑杆](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/ControlValuesDemoView.swift)。

**第一次使用**　先在独立工程的新 Swift 文件展开 `JobsSwiftUIControls`，再展开 `JobsSwiftUITextField`，把 `JobsFieldPage()` 放进 `WindowGroup`。靶场已有[这份扩展](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIControls/JobsSwiftUIControls.swift)，只展开调用示例。

| UIKit 常见操作 | 原生 SwiftUI | 我复用的写法 |
| --- | --- | --- |
| 主按钮样式、大小、`isEnabled` | `buttonStyle`、`controlSize`、`disabled` | `.byPrimaryAction(enabled: canSave)` |
| 返回键标题和 `textFieldShouldReturn` | `submitLabel`、`onSubmit` | `.byField(submitLabel: .done, onSubmit: save)` |
| 标题字体、行数、无障碍 | `font`、`lineLimit`、`accessibilityAddTraits` | `.byHeading(lines: 2)` |
| `contentInsets`、容器宽度、圆角底色 | `padding`、`frame`、`background` | `.byCard(inset: 12, radius: 10)` |
| `navigationItem.rightBarButtonItem` | `navigationTitle` 和 `toolbar` | [`.byNavigationBar("资料") { … }`](#navigation) |

### 4.1、<span id="view-dsl">封装定义与返回类型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[系统修饰符](https://developer.apple.com/documentation/swiftui/configuring-views)组合出新的视图类型。这里的 `some View` 保留后续通用链式调用。对比 `UIImageView` 的写法，`Image` 专属的 `.resizable()` 要在返回 `some View` 的修饰符前调用。`.byCard()` 先加内边距再铺底，调换两者就会把空白留到卡片外。

```swift
import SwiftUI

/// 控件保留原生语义和状态，修饰符统一可复用的外观与交互。
extension View {

    func byPrimaryAction(enabled: Bool = true) -> some View {
        self.buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!enabled) // 父容器禁用时仍服从父容器
    }

    func byField(
        submitLabel: SubmitLabel = .done,
        onSubmit: @escaping () -> Void
    ) -> some View {
        self.textFieldStyle(.roundedBorder)
            .submitLabel(submitLabel)
            .onSubmit(onSubmit) // 键盘和按钮可共用同一套校验
    }

    func byHeading(lines: Int? = nil) -> some View {
        self.font(.headline)
            .foregroundStyle(.primary)
            .lineLimit(lines) // 默认允许完整换行
            .accessibilityAddTraits(.isHeader) // 读屏时可按标题定位
    }

    func byCard(
        inset: CGFloat = 16,
        radius: CGFloat = 14
    ) -> some View {
        self.padding(inset)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(.background,
                        in: RoundedRectangle(cornerRadius: radius,
                                             style: .continuous)) // 背景要覆盖内边距，放在 padding 之后
    }

    func byNavigationBar<Trailing: View>(
        _ title: String,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        let actions = trailing()
        return self.navigationTitle(title) // 接收已经翻译好的标题
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { // 左侧保留系统返回
                    actions
                }
            }
    }
}
```

### 4.2、<span id="button-label">标签、标题卡片和保存按钮</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

界面里的纯文字通常用 `Text`。图标和文字组合时，`Label` 能沿用系统的文字和图标布局。下例把用户姓名按原文显示，在线状态用文字与图标同时表达。

```swift
import SwiftUI

/// 使用 JobsSwiftUIControls。Text 是纯文本，Label 组合图标和文字。
struct JobsTitleRow: View {

    let name: String // 运行时传入，不查本地化键
    let online: Bool

    var body: some View {
        VStack(alignment: .leading,
               spacing: 8) {
            Text(verbatim: name).byHeading() // 标记为可访问标题
                .textSelection(.enabled)
            Label(online ? "在线" : "离线",
                  systemImage: online ? "checkmark.circle" : "pause.circle")
                .labelStyle(.titleAndIcon)
                .font(.subheadline)
        }.byCard()
    }
}
```

把 `JobsSaveButton` 当成一个收两个参数的按钮。父页决定能否提交，子控件只在用户触发时调用 `onSave`。如果按钮负责提交异步请求，父页还要把 `isSaving` 纳入禁用条件，并在提交函数里防止重复进入。

```swift
import SwiftUI

/// 使用 JobsSwiftUIControls。外部传入是否可点和实际动作。
struct JobsSaveButton: View {

    let enabled: Bool
    let onSave: () -> Void // 只传事件，不把父页面的所有状态交给按钮

    var body: some View {
        Button(action: onSave) { // 使用系统按钮保留键盘与辅助功能语义
            Label("保存",
                  systemImage: "checkmark")
                .frame(maxWidth: .infinity,
                       minHeight: 44)
                .contentShape(Rectangle()) // 空白位置也能点
        }.byPrimaryAction(enabled: enabled)
            .accessibilityIdentifier("profile.save")
    }
}
```

### 4.3、<span id="field">输入框和键盘提交共用校验</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**试一次**　输入几个空格，按钮会禁用。再点键盘的「完成」，已保存的文字应保持原值。在 `Jobs` 前后各加两个空格后提交，结果去掉首尾空白并收起键盘。这里保留输入法正在组合的草稿，保存时才清理。

```swift
import SwiftUI

/// 使用 JobsSwiftUIControls。保持输入法组合态，提交时再清理首尾空格。
struct JobsFieldPage: View {

    @State private var draft = ""
    @State private var saved = "Jobs" // 已提交内容独立保存
    @FocusState private var editing: Bool

    private var value: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading,
               spacing: 12) {
            Text(verbatim: saved).byHeading()
            TextField("昵称",
                      text: $draft)
                .focused($editing) // 点击按钮后可主动收起键盘
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .byField(submitLabel: .done,
                         onSubmit: save) // 键盘走同一提交方法
            Button("保存",
                   action: save)
                .byPrimaryAction(enabled: !value.isEmpty)
        }.byCard()
    }

    private func save() {
        guard !value.isEmpty else {
            return // 回车也需要校验
        }
        saved = value
        editing = false
    }
}
```

把上例的 `Button` 换成下方调用即可复用图文按钮。`save` 传进去供稍后执行，写 `save()` 会立刻调用，得到的返回值无法作为回调传入。

```swift
JobsSaveButton(enabled: !value.isEmpty,
               onSave: save)
```

### 4.4、<span id="data">一份资料要在哪一层保存</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 需求 | 父层怎么写 | 子层怎么接 | 操作时机 |
| --- | --- | --- | --- |
| 详情只读 | `JobsTitleRow(name: saved, online: true)` | `let name: String` | 上层传入当前值 |
| 点收藏立即生效 | `JobsFavoriteRow(title: "SwiftUI", selected: $favorite)` | `@Binding var selected: Bool` | 直接读写父层状态，见[收藏行](#jobs-values) |
| 编辑后能取消 | 下方的 `JobsNameEditor` | `@State` 草稿与 `let onSave: (String) -> Void` | 点保存才回传，见[编辑页](#jobs-values) |
| 多个模块对同一事件感兴趣 | `JobsNameNotice.post(saved)` | `.byNameSaved { value in … }` | 只接收订阅期间的广播，见[通知封装](#jobs-notice) |
| 多个页面一直需要最新语言 | 在根视图注入 `preferences` | `@EnvironmentObject` | 读取共享状态，见[语言](#language) |

下面放在父页的 `sheet` 内容内，父层已有 `@State private var saved = "Jobs"`。`JobsNameEditor`、`JobsNameNotice` 分别由 `JobsSwiftUIEditor` 和 `JobsSwiftUINotification` 提供。只有父页需要结果时，删掉广播即可。

```swift
NavigationStack {
    JobsNameEditor(name: saved) { name in // 上次保存的值作为新草稿的初值
        saved = name // 子页确认后改父层状态
        JobsNameNotice.post(name) // 通知关心这个事件的其他模块
    }
}
```

### 4.5、<span id="scale-list">JobsDesignScale 比例尺和列表身份</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按 375 pt 宽设计的 60 pt 图标，在 320 pt 容器里是 51.2 pt。用片段 `JobsSwiftUIScale` 中的 `JobsDesignScale(width: proxy.size.width).w(60)` 可得这个数。实际可用宽度由父布局给出，iPad 分屏时随容器变化。文字用动态字体，一像素线读 `pixelLength`，详见[比例尺](../SwiftUI相关经验/SwiftUI相关经验.md#quick-scale)。

UIKit 基座的 `JobsScale.setup(designWidth: 375, designHeight: 812, useSafeArea: false)` 配合 `.w`、`.h`、`.fz` 使用。SwiftUI [依赖清单](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Podfile.deps)没有引入 `JobsScale`。下面的 `JobsDesignScale` 只在片段里定义，按容器宽度计算。可对照[布局示例](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/LayoutDemoView.swift)和[首页图标](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/DemoListView.swift)查看系统布局和动态字号的处理。

```swift
import SwiftUI

/// 文件级展开。示意图标按容器宽度折算，文字与交互区域独立处理。
struct JobsDesignScale {

    let width: CGFloat // 传入当前容器宽度，分屏后重新计算

    func w(_ points: CGFloat) -> CGFloat {
        points * max(0, width) / 375 // 375 点设计宽度换算为当前点数
    }
}

struct JobsScalePage: View {

    @ScaledMetric(relativeTo: .body) private var gap: CGFloat = 8 // 间距跟随动态字号
    @Environment(\.pixelLength) private var pixel // 一像素在当前环境下的点数

    var body: some View {
        GeometryReader { proxy in
            let scale = JobsDesignScale(width: proxy.size.width)
            VStack(alignment: .leading,
                   spacing: gap) {
                Image(systemName: "person.crop.circle").resizable()
                    .scaledToFit()
                    .frame(width: min(72, scale.w(60))) // 平板上限制装饰图最大宽度
                    .accessibilityHidden(true) // 标题已传达含义
                Text("个人资料").font(.headline)
                Rectangle().frame(height: pixel)
            }
        }
    }
}
```

列表从筛选后的数组生成。试着搜索 `Kit`，左滑删除 `UIKit`，再清空搜索。`SwiftUI` 仍应存在。只要换成可能重名或改名的业务模型，就用持久的 `id` 找原记录。

```swift
import SwiftUI

/// 文件级展开。示例以不可变且唯一的词条作为 ID，业务列表改用模型主键。
struct JobsListPage: View {

    @State private var items = ["SwiftUI",
                                "UIKit",
                                "WebKit"]
    @State private var keyword = ""

    private var rows: [String] {
        items.filter { item in
            keyword.isEmpty || item.localizedCaseInsensitiveContains(keyword) // 只过滤显示结果
        }
    }

    var body: some View {
        NavigationStack {
            List(rows,
                 id: \.self) { item in
                Text(verbatim: item).swipeActions {
                    Button("删除",
                           role: .destructive) {
                        items.removeAll { value in
                            value == item // 按身份删除，不拿过滤后的下标改原数组
                        }
                    }
                }
            }.searchable(text: $keyword)
                .overlay {
                    if items.isEmpty {
                        ContentUnavailableView("暂无资料",
                                               systemImage: "tray")
                    } else if rows.isEmpty {
                        ContentUnavailableView.search(text: keyword) // 无命中时保留搜索入口
                    }
                }
                .navigationTitle("框架")
        }
    }
}
```

### 4.6、<span id="jobs-notice">用 JobsNameNotice 发布事件，用 byNameSaved 订阅</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

展开 `JobsSwiftUINotification`，在 `WindowGroup` 放 `JobsNoticePage()`。这里把通知名、载荷类型与主线程切换集中在一个地方。发送端只传昵称，订阅端收到校验后的 `String`。要跨 OC 模块复用，双方约定通知名 `JobsProfile.nameDidSave` 和字段 `name`。

```swift
import SwiftUI
import Combine
import Foundation

/// 文件级展开。通知名、载荷格式与投递位置集中维护。
enum JobsNameNotice {

    static let name = Notification.Name("JobsProfile.nameDidSave")

    static func post(_ value: String) {
        NotificationCenter.default.post(name: name,
                                        object: nil,
                                        userInfo: ["name": value])
    }
}

extension View {

    func byNameSaved(_ receive: @escaping (String) -> Void) -> some View {
        let names = NotificationCenter.default.publisher(for: JobsNameNotice.name)
            .compactMap { note in
                note.userInfo?["name"] as? String // 丢弃格式错误的消息
            }
            .receive(on: RunLoop.main) // 在主运行循环更新界面
        return self.onReceive(names) { value in // 由 SwiftUI 管理视图订阅
            receive(value)
        }
    }
}

struct JobsNoticePage: View {

    @State private var latest = "等待通知" // 视图出现前的通知不会被重放

    var body: some View {
        VStack {
            Text(verbatim: latest)
            Button("发送通知") {
                JobsNameNotice.post("Jobs")
            }
        }.byNameSaved { value in
            latest = value
        }
    }
}
```

在[世界时钟](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/JobsSwiftUIClock.swift)里，系统时区和时钟变化由 `sink` 与 `Set<AnyCancellable>` 管理。Debug 面板的 `environmentDidChange` 把环境放在 `notification.object` 中。同一个请求只选通知或 `byEnvironmentChanged` 中的一条触发路径，避免切换环境时请求两次。[Swift UIKit 的通知封装](../../SwiftDoc/Swift工程项目框架配置方案.md/Swift工程项目框架配置方案.md#swift-notifications)依赖 `JobsByUIKit`。

### 4.7、<span id="jobs-values">把收藏行和昵称编辑页接到父页面</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**立即回写**　展开 `JobsSwiftUIBinding`，用 `JobsFavoritesPage()` 试拨开关。父层提供 `$favorite`，`JobsFavoriteRow` 把这份绑定继续传给系统 `Toggle`，不用额外发通知。

```swift
import SwiftUI

/// 文件级展开。父页面只持有一份状态，子控件实时修改它。
struct JobsFavoriteRow: View {

    let title: String // 正向只读
    @Binding var selected: Bool // 读写父页面的同一个值

    var body: some View {
        Toggle(isOn: $selected) {
            Label(title,
                  systemImage: selected ? "star.fill" : "star")
        }
    }
}

struct JobsFavoritesPage: View {

    @State private var favorite = false

    var body: some View {
        Form {
            JobsFavoriteRow(title: "SwiftUI",
                            selected: $favorite) // 传读写通道
            Text(favorite ? "已收藏" : "未收藏")
        }
    }
}
```

**保存后回传**　先展开 `JobsSwiftUIEditor`。子页面把初值放进草稿，只有通过校验时才执行 `onSave`。这与 OC 的 Block 回传用法对应。

```swift
import SwiftUI

/// 新建 Swift 文件展开。上层只在保存时接收新值，返回或取消都丢弃草稿。
struct JobsNameEditor: View {

    @Environment(\.dismiss) private var dismiss // 从被展示的页面读取关闭动作
    @State private var draft: String
    let onSave: (String) -> Void // 对应 OC 的 void (^)(NSString *) 回调

    init(
        name: String,
        onSave: @escaping (String) -> Void
    ) {
        _draft = State(initialValue: name) // 只为新视图身份设置初值，保留未提交的修改
        self.onSave = onSave
    }

    private var trimmed: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        Form {
            TextField("昵称",
                      text: $draft)
                .submitLabel(.done)
                .onSubmit(save) // 回车和按钮走同一条校验路径
        }.navigationTitle("编辑昵称")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { // 取消不回调
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存",
                           action: save)
                        .disabled(trimmed.isEmpty)
                }
            }
    }

    private func save() {
        guard !trimmed.isEmpty else {
            return // 防止键盘提交绕过禁用按钮
        }
        onSave(trimmed) // 先把结果交给父页面
        dismiss()
    }
}
```

再展开 `JobsSwiftUIResult`，以 `JobsNamePage()` 启动。编辑后取消，父页仍显示原值。点「保存」后，再次进入能看到上次确认的昵称。

```swift
import SwiftUI

/// 先在同一 target 展开一次 JobsSwiftUIEditor。用 JobsNamePage() 启动。
struct JobsNamePage: View {

    @State private var name = "Jobs" // 父页面保存已确认的值
    @State private var showing = false

    var body: some View {
        Form {
            LabeledContent("已保存",
                           value: name)
            Button("编辑昵称") {
                showing = true
            }
        }.sheet(isPresented: $showing) {
            NavigationStack { // 这张模态页有自己的导航栏
                JobsNameEditor(name: name) { result in // 用上次确认的值开始编辑
                    name = result // 反向回传，只有保存才赋值
                }
            }
        }
    }
}
```

### 4.8、<span id="jobs-forms">独立页面片段与宿主接法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**个人资料表单**　`JobsSwiftUIQuick` 可以单独运行。`JobsProfileForm` 把正在输入的值和已保存值分开。接入靶场时，主按钮和输入框可替换成[控件扩展](#controls)，文案按[宿主词库](#language)接入。

```swift
import SwiftUI

/// 独立页面。在 WindowGroup 放 JobsProfileForm()，观察输入和已保存值的区别。
struct JobsProfileForm: View {

    @State private var nickname = "Jobs" // 正在输入的值
    @State private var saved = "Jobs" // 上一次确认的结果
    @State private var reminders = false
    @FocusState private var focused: Bool

    private var cleaned: String {
        nickname.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack { // 已经从父栈 push 进来时删掉这一层
            Form {
                Section("资料") {
                    Label("昵称",
                          systemImage: "person.circle")
                    TextField("请输入昵称",
                              text: $nickname)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(save) // 与保存按钮共用校验
                    Toggle("接收提醒",
                           isOn: $reminders) // 这里只演示开关，不申请系统权限
                }
                Section("预览") {
                    Text(verbatim: nickname).font(.headline)
                    LabeledContent("已保存",
                                   value: saved)
                    Button(action: save) {
                        Label("保存",
                              systemImage: "checkmark")
                    }.buttonStyle(.borderedProminent)
                        .disabled(cleaned.isEmpty)
                }
            }.navigationTitle("个人资料")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("还原昵称") {
                            nickname = saved
                            focused = false
                        }
                    }
                }
        }
    }

    private func save() {
        guard !cleaned.isEmpty else {
            return // 按钮禁用时键盘仍可能提交
        }
        nickname = cleaned
        saved = cleaned // 只更新页面状态，重新启动后不会保留
        focused = false
    }
}
```

**字符串目录**　`JobsSwiftUILocalized` 供使用系统字符串目录的工程展开。在 `Localizable.xcstrings` 加好译文后，用 `JobsLocalizedPage(username: "Jobs")` 查看结果。靶场已有 `AppText.json`，需要联动「设置」时用 `JobsSwiftUILanguage`。

```swift
import SwiftUI

/// 在独立 App 展开。Localizable.xcstrings 中分别填写各语种翻译。
struct JobsLocalizedPage: View {

    let username: String
    let titleKey: LocalizedStringKey = "个人资料" // 动态传递时仍保留本地化语义

    var body: some View {
        VStack {
            Text(titleKey).font(.headline)
            Text(verbatim: username) // 不把用户输入当成词库键
            Text("编辑昵称")
        }
    }
}
```

**自定义标题与工具栏**　`JobsSwiftUIToolbar` 在已有导航栈里放入 `JobsToolbarPage()` 即可。只需要标题和右上角按钮时，可换用 [`byNavigationBar`](#navigation)。接入 `demoFeatureDestination` 时留意自动添加的 `.demoNavigation()`，避免出现重复菜单。

```swift
import SwiftUI

/// 文件级展开。在已有导航栈放 JobsToolbarPage()，可从左侧系统按钮返回。
struct JobsToolbarPage: View {

    @State private var pinned = false

    var body: some View {
        Text(pinned ? "已置顶" : "未置顶").navigationTitle("联系人")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { // 自定义中间内容，类似 titleView
                    Label("联系人",
                          systemImage: "person.2")
                        .labelStyle(.titleAndIcon)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        pinned.toggle() // 同一个状态驱动正文和按钮图标
                    } label: {
                        Label(pinned ? "取消置顶" : "置顶",
                              systemImage: pinned ? "pin.slash" : "pin")
                    }
                }
            }
    }
}
```

## 五、<span id="modules">复用靶场的本地模块</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先在 [Podfile.deps](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Podfile.deps) 核对模块名与相对路径。下面每段都是独立视图。移到别的宿主时，先确认该 target 已链接对应模块，再替换文案和业务回调。

### 5.1、<span id="drawer">侧滑菜单收起后再 push</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftUISideDrawer](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUISideDrawer@Pods/README.md) 的开关交给 `Binding`。点「设置」先记下路由，等 `onDidClose` 再入栈。点遮罩收起时没有待处理路由，页面保持原样。二级页面把侧滑打开手势让给系统返回手势。

```swift
import SwiftUI
import JobsSwiftUISideDrawer

struct JobsDrawerPage: View {

    @State private var open = false
    @State private var path: [String] = []
    @State private var pending: String? // 暂存待打开的条目

    var body: some View {
        let config = JobsSwiftUISideDrawerConfiguration(direction: .left,
                                                        contentMode: .following,
                                                        presentedRatio: 0.5,
                                                        allowsInteractiveTransition: path.isEmpty,
                                                        onDidClose: commitRoute) // 进入子页后让出系统返回手势
        JobsSwiftUISideDrawer(isOpen: $open,
                              configuration: config) {
            Button("设置") {
                pending = "settings" // 不以译文作为路由
                open = false
            }
        } content: {
            NavigationStack(path: $path) {
                Button("菜单") {
                    open = true
                }.navigationDestination(for: String.self) { _ in
                    Text("设置")
                }
            }
        }
    }

    private func commitRoute() {
        guard let route = pending else {
            return // 点遮罩关闭不跳转
        }
        pending = nil
        path.append(route) // 动画结束再 push
    }
}
```

### 5.2、<span id="search">匹配与高亮采用同一查询</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftUISearcher](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUISearcher@Pods/README.md) 把搜索框输入转换成 `JobsSwiftUISearchQuery`。一行里先判断命中，再用同一个查询标记原文。大列表可以把查询提到父层创建，复用到各行。

```swift
import SwiftUI
import JobsSwiftUISearcher

struct JobsKeywordRow: View {

    @Environment(\.locale) private var locale // 匹配沿用宿主语言
    let keyword: String
    let title: String
    let highlight: Color

    var body: some View {
        let query = JobsSwiftUISearchQuery(keyword,
                                           locale: locale) // 先清理首尾空白
        if query.isEmpty || query.matches(title) {
            Text(query.highlighted(title,
                                   background: highlight,
                                   foreground: .white)) // 保留原文和所有命中范围
        }
    }
}
```

### 5.3、<span id="account">登录、注册与找回密码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftUIAppDoor](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIAppDoor@Pods/README.md) 用 `Mode` 区分流程，`Values` 承载表单数据。宿主按需发送验证码，提交后返回 `FieldError` 指定哪一项出错，返回 `nil` 表示校验通过。认证成功后的路由和凭证管理留在业务层。

```swift
import SwiftUI
import JobsSwiftUIAppDoor

/// 由上层提供真实认证闭包。组件返回字段错误，验证成功时返回 nil。
struct JobsAccountForm: View {

    typealias Card = JobsAppDoorCard
    let submit: (Card.Mode, Card.Values) async -> Card.FieldError?
    let requestCode: (Card.Mode, String) -> Void

    var body: some View {
        Card(localize: AppText.text,
             usernameSuggestions: { input in
                 "Jobs".hasPrefix(input) ? ["Jobs"] : []
             },
             requiresVerification: { mode in
                 mode == .recovery // 仅找回密码展示验证码
             },
             onVerificationRequested: requestCode,
             onSubmit: submit) // 不在视图重绘时自动认证
    }
}
```

### 5.4、<span id="more-modules">多媒体场景先看这些模块</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 要做的事 | 复用入口 | 调用时先确认 |
| --- | --- | --- |
| 编辑和预览图片 | [JobsSwiftUIMediaGrid](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIMediaGrid@Pods/README.md) | `items: $media` 允许编辑回写，展示既有内容时传只读值 |
| 语音波形和播放 | [JobsSwiftUIVoicePlayback](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIVoicePlayback@Pods/README.md) | 波形上的 `onSeek` 表达用户想跳到哪里，播放器负责执行与回报进度 |
| 切换历史头像 | [JobsSwiftUIAvatarHistory](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIAvatarHistory@Pods/README.md) | 区分正在预览的项与最终确定的头像 |

## 六、<span id="panel">调试面板、环境与网络请求</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[JobsSwiftUIDebugPanel](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIDebugPanel@Pods/README.md) 只接入 Debug。UIKit 负责透明窗口和可拖动的圆形按钮，SwiftUI 的 `List` 与 `NavigationStack` 负责工具列表和各级页面。

### 6.1、<span id="environment">顺序、隐藏与持久化</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

工具列表首项固定为“App 环境切换”，自定义动作按 `byActions` 数组顺序展示；可选图片通过 `byImage(Image?)` 配置，不配置时只显示标题。点击环境项继续推出“选择网络环境”二级列表。

选择环境后保存标识并调用宿主回调，启动恢复顺序为“已保存且仍有效的标识 → 默认标识 → 第一项”。未配置环境时显示完整空态与重新加载入口；无效 URL、重复环境标识会被过滤。环境标题缺失时用标识显示。动作需要有效标题和行为。环境 ID 存在 `UserDefaults.standard` 的 `com.jobs.swiftui.debugPanel.environment` 键下。

长按按钮 0.8 秒后，全场景按钮在本次进程内隐藏，前后台切换和重复启动管理器都不会重新出现；冷启动重新显示。隐藏状态不持久化，环境选择则独立持久化，两者不互相影响。

### 6.2、<span id="network">网络 Demo 与图片</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Debug 的「实用UI@Sys」与「组件速览」分组均可进入「SwiftUI Debug 调试面板」。页面进入、环境或语言改变、点击重新请求时，使用当前 Base URL 请求 `GET /get`，超时 3 秒。先显示本地示例，服务器成功返回 JSON 后覆盖；请求失败、超时或解析失败继续显示本地示例与重试入口，后续成功请求自动恢复真数据。环境改变取消旧任务并检查 URL 快照，避免旧响应覆盖新环境。

本地 Mock 默认地址为 `http://127.0.0.1:18080`，模拟器对应开发 Mac 的回环服务；真机需改为设备可访问的地址。未部署服务也可展示本地数据、环境切换和自定义动作。

圆形按钮是随 Pod 打包的本地 PNG。素材先检索 [**iconfont**](https://www.iconfont.cn/)，未取得可核实作者许可后使用官方 [**Ant Design Icons**](https://github.com/ant-design/ant-design-icons/blob/master/packages/icons-svg/svg/filled/bug.svg) bug 矢量，保留 MIT 许可并组合圆底；许可随资源 bundle 打包，详见 [SOURCE.txt](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsModules/JobsSwiftUIDebugPanel@Pods/Resource/SOURCE.txt)。

### 6.3、<span id="verify">Debug 与 Release 验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Pod 声明使用 `:configurations => ['Debug']`，Pod 和 App 的 Debug 编译条件包含 `DEBUG`，Release 不添加。App 的 import、delegate 属性、根视图 Hook、注册表分支与 Demo 源码均受 `#if DEBUG` 保护。

在项目根目录按需安装依赖。已有与锁文件一致的依赖可跳过第一行。编译示例设置 `JOBS_SKIP_BUILD_IPA=YES`，保留现有 IPA。

```shell
JOBS_SKIP_CODEGRAPH=1 pod install --no-repo-update
xcodebuild -workspace JobsSwiftUIBaseConfigDemo.xcworkspace \
  -scheme JobsSwiftUIBaseConfigDemo -configuration Debug \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO JOBS_SKIP_BUILD_IPA=YES build
xcodebuild -workspace JobsSwiftUIBaseConfigDemo.xcworkspace \
  -scheme JobsSwiftUIBaseConfigDemo -configuration Release \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO JOBS_SKIP_BUILD_IPA=YES build
```

Debug 检查圆形按钮、列表顺序、二级环境选择、重启恢复、直接行为、目标页面、真实请求与长按隐藏；Release 检查不链接调试 Pod、不复制资源 bundle、不出现调试 Demo。

### 6.4、<span id="weak">弱网能力边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

调试面板切换的是请求地址。普通 App 无法用公开 API 承诺控制所有网络栈的真实带宽、丢包和设备流量，这是本框架的实现边界。Apple 说明自定义 [**URLProtocol**](https://developer.apple.com/documentation/foundation/urlsessionconfiguration/protocolclasses) 不适用于后台 URLSession，不能把请求延迟包装称为设备级弱网。

真实弱网测试使用 Apple 官方 [**Network Link Conditioner**](https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/On_Demand_Resources_Guide/TestingPerformance.html)，在开发设备 `Settings > Developer` 中开关、选择配置；文档直接提供设备入口和配置说明。

## 七、<span id="bridge">SwiftUI 接 Flutter、Unity 和网页</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**先跑网页**，它没有额外引擎依赖。再去 Flutter 页改一次昵称，最后在真机打开 Unity。三个入口都在「功能实验室 → 实用UI@Sys」。搜索 `SwiftUI ↔ JavaScript`、`Flutter`、`Unity` 也能找到。

| 选择依据 | Flutter 双向通信 | Unity as a Library | SwiftUI ↔ JavaScript |
| --- | --- | --- | --- |
| 原生侧接什么 | `UIViewControllerRepresentable` 包装 `FlutterViewController` | `JobsUnitySession` 管理独立的全屏播放器窗口 | `UIViewRepresentable` 包装 `WKWebView` |
| 谁持有会话 | 一次 `sheet` 对应一个控制器和通道 | 进程共享一个引擎，记录发起窗口 | 每页一个 `@StateObject`，同时作为 Coordinator |
| 第一次何时发 | Dart 注册通道并回报 `ready` 后 | 启动场景的 `JobsBridge.Start()` 通知原生后 | 导航完成并成功配置脚本后 |
| 回来时改哪个值 | 核对 `requestId` 后调用 `onFinish` | 收到插件通知才写 `session.reply` | `receipt` 表示网页签收，`response` 才是主动回传 |
| 调试路由 | `flutterBridge` | `unityBridge` | `webBridge` |

**把三个入口放在一起**　片段 `JobsSwiftUIBridge` 适合在靶场主 target 单独练习。保留原 App 注入的环境对象，临时用 `JobsBridgeMenu()` 作根视图即可。日常从首页正常进入，沿用原来的最近记录和导航行为。

```swift
import SwiftUI

/// 靶场主 target 的独立练习入口。父层需注入 AppPreferences，已有 NavigationStack 时去掉外层。
struct JobsBridgeMenu: View {

    var body: some View {
        NavigationStack {
            List {
                bridge(.flutterBridge) // 条件导入 Flutter，未准备时显示操作说明
                bridge(.unityBridge)
                bridge(.webBridge)
            }.navigationTitle("SwiftUI")
        }
    }

    private func bridge(_ feature: DemoFeature) -> some View {
        NavigationLink {
            demoFeatureDestination(feature) // 复用主题菜单、标题和现有目标
        } label: {
            Label(feature.title,
                  systemImage: feature.symbol)
        }
    }
}
```

**引擎装在哪里**　[工程配置](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo.xcodeproj/project.pbxproj)中主应用的 `Embed Optional Runtimes` 在打包前运行。Flutter 需要在编译前准备好搜索路径下的切片，Unity 通过运行时加载。两个脚本只把所选配置需要的文件复制到这个 App 的 `Frameworks/`。Widget 和网页都无须启动这两个引擎。移植时同时检查主 target 的搜索路径、构建阶段、嵌入路径和签名，避免另一套依赖管理又复制同名框架。

### 7.1、<span id="flutter">SwiftUI 打开 Flutter 编辑页，改完后回传</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**准备**　在靶场根目录执行下方命令。按提示确认，成功后用工作区编译 Debug 模拟器。第一次缺 SDK 缓存、依赖锁不匹配或想停用时，按[准备说明](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/my_flutter/README.md#prepare)处理。改了 [Dart 页面](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/my_flutter/lib/main.dart) 或依赖要重新准备，单独编译 Swift 不会更新预编译的 Dart 代码。

```shell
ruby my_flutter/prepare.rb
```

本工程选用预编译框架，`flutter build ios-framework` 由[准备脚本](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/my_flutter/prepare.rb)执行。[JobsFlutter.xcconfig](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/my_flutter/JobsFlutter.xcconfig) 按需读取生成的 `Available.xcconfig`，主应用的 `FRAMEWORK_SEARCH_PATHS` 只在有匹配切片时加入 `$(SRCROOT)/my_flutter/build/host/$(CONFIGURATION)/$(PLATFORM_NAME)`。`Flutter.framework` 提供引擎，`App.framework` 包含对应应用代码和资源，两者要配套。新建宿主还可查阅 [Flutter 官方 iOS 接入方式](https://docs.flutter.dev/add-to-app/ios/project-setup)。本示例没有第三方原生插件。增加插件时还须集成其原生依赖，给实际使用的引擎注册插件。

| 宿主 | 选用的框架 | 看到的行为 |
| --- | --- | --- |
| Debug 模拟器 | Flutter Debug | 能在 Flutter 里输入和回传 |
| 真机 Debug 或 Release | Flutter Release | Dart 使用 AOT，宿主仍按自己的配置签名和调试 |
| Release 模拟器或没有准备好框架 | `#if canImport(Flutter)` 的备用分支 | 显示准备说明，仍可访问其他页面 |

**SwiftUI 调用**　[靶场页面](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterDemoView/JobsFlutterDemoView.swift)把待发送文本与回传结果分开。下面的 `JobsSwiftUIFlutter` 则把结果用作下一次的初值，便于看清 `sheet(item:)` 的数据流。

```swift
import SwiftUI

/// 靶场主 target 中展开。已有 JobsFlutterPage 和 Dart 模块时可直接发起一次编辑。
struct JobsFlutterEditor: View {

    #if canImport(Flutter)
    @State private var request: JobsFlutterPage.Request? // nil 表示没有展示任务
    @State private var text = "Jobs"
    @State private var failed = false
    #endif

    var body: some View {
        #if canImport(Flutter)
        Form {
            Text(verbatim: text)
            Button(AppText.text("发送给 Flutter")) {
                failed = false
                request = .init(text: text) // 每次请求带独立 ID
            }.byPrimaryAction()
            if failed {
                Text(AppText.text("Flutter 启动失败"))
            }
        }.sheet(item: $request) { current in // 关闭手势清空 request
            JobsFlutterPage(request: current) { result in
                guard request?.id == current.id else {
                    return // 丢弃过期结果
                }
                if let result {
                    text = result // 合法的空字符串也属于回传结果
                }
                failed = result == nil // nil 表示桥接失败
                request = nil
            }
        }
        #else
        JobsFlutterDemoView()
        #endif
    }
}
```

**两个方向共用同一条通道**　[JobsFlutterPage](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Flutter/JobsFlutterPage/JobsFlutterPage.swift) 创建 [FlutterViewController](https://docs.flutter.dev/add-to-app/ios/add-flutter-screen)，从该控制器取 `binaryMessenger`。两端的 [MethodChannel](https://docs.flutter.dev/platform-integration/platform-channels) 都叫 `com.jobs/native_flutter`。通道的名称和引擎都要匹配当前页面。

| 顺序 | 谁调用谁 | 数据与接收动作 |
| --- | --- | --- |
| 1 | Dart → Swift，`ready` | Dart 先安装监听，Swift 答复 `true` 后调用 `open`。这样不会在对端还没开始监听时发出初值 |
| 2 | Swift → Dart，`open` | 传 `requestId`、`prefill`、`title`、`replyTitle`、`failure`、`dark`。同一 ID 更新语言和外观，保留仍在编辑的草稿 |
| 3 | Dart → Swift，`result` | 回传原 ID 和 `data.text`。Swift 检查类型和 ID，答复 `true` 才结束本次编辑。格式错误或过期答复 `false` |
| 4 | SwiftUI 关闭弹层 | 取消计时并移除通道监听。取消不回传。允许回传空字符串，`nil` 表示桥接失败 |

下面是两端各自函数内的关键调用。`message` 来自适配器的 `send()`，`_requestId` 和 `_editor` 来自 Dart 编辑页。在各自的文件里可看到完整错误处理。

```swift
let bridge = FlutterMethodChannel(name: "com.jobs/native_flutter",
                                  binaryMessenger: messenger) // 绑定本次控制器
bridge.invokeMethod("open",
                    arguments: message) { result in // 真实调用在 ready 之后
    let accepted = result as? Bool == true // 用确认值区分发送和接收
    print(accepted)
}
```

```dart
final accepted = await channel.invokeMethod<bool>('result', {
  'requestId': _requestId, // 原样带回，供 Swift 识别本次编辑
  'data': {
    'text': _editor.text, // 当前输入框的值
  },
}).timeout(const Duration(seconds: 8));
```

**怎样确认双向通信**　原生输入 `Hello, Jobs!`，确认弹层里能看到它。改成 `你好，SwiftUI 👋`，点「返回 SwiftUI」，原生结果应显示新值。再打开、改字、取消。靶场每次打开会清空上一次回包，取消后没有新结果，原生输入保持原样。上面的片段则用同一个状态保存确认值，取消后仍显示上次确认内容。初次握手和 `open` 确认共等 12 秒，超时先查框架版本与通道名称。Dart 等回传确认最多 8 秒，被拒绝时保留草稿供重试。可直接看[通道测试](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/my_flutter/test/bridge_test.dart)。

### 7.2、<span id="unity">SwiftUI 启动 Unity 全屏场景，再回到原窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[Unity as a Library](https://docs.unity3d.com/6000.0/Documentation/Manual/UnityasaLibrary-iOS.html) 在这里由宿主控制启动和卸载。先从[检查页面](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityDemoView/JobsUnityDemoView.swift)取当前窗口。模拟器会显示「请在真机上运行 Unity」。真机上能启动、能看到目标场景、场景能回传消息，要分别确认。

**把脚本放对 target**

1. 把 [JobsBridge.cs](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Unity/Assets/JobsBridge.cs) 和 [JobsUnityBridge.mm](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Unity/Assets/Plugins/iOS/JobsUnityBridge/JobsUnityBridge.mm) 按相同的 `Assets` 目录结构放入 Unity 工程，插件仅用于 iOS。两份都随 Unity 工程构建。
2. 在启动场景建一个启用的 `GameObject`，名称精确为 `JobsBridge`，挂载 `JobsBridge.cs`。接收方法叫 `ReceiveFromSwiftUI`，收一个字符串。检查大小写和启动场景是否正确。
3. 导出 iOS 工程，把同一次导出的 `Data` 按原层级加入 `UnityFramework` target 的资源。构建真机 arm64，将成品放到靶场根目录 `Frameworks/UnityFramework.framework`。结构检查见[Unity 接入说明](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Unity/README.md#bridge)。
4. 重建并签名真机应用。[嵌入脚本](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Unity/embed.rb)优先本仓产物。只有 Debug 真机缺少本仓包时才尝试相邻 Flutter 靶场的预编译包。该包可以检查装配，能否回传取决于其中的场景有没有上述脚本。Release 只取本仓包。`JOBS_REQUIRE_UNITY=1` 要求真机构建时必须有可用框架，显式 `JOBS_SKIP_UNITY=1` 优先跳过。

**原生调用**　`JobsSwiftUIUnity` 使用[会话对象](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnitySession/JobsUnitySession.swift)封装启动。取点击按钮所在视图的 `window`，这样多窗口时能把人带回发起操作的页面。

```swift
import UIKit
import SwiftUI

/// 在靶场主 target 中展开。复用 JobsUnitySession，场景内挂载 JobsBridge.cs。
struct JobsUnityLauncher: View {

    @ObservedObject private var session = JobsUnitySession.shared // 同一进程只用一个引擎
    @State private var source = Source()
    @State private var message = "Hello, Unity!"

    var body: some View {
        Form {
            Text(AppText.text(session.status))
            TextField(AppText.text("消息"),
                      text: $message)
            Button(AppText.text("启动 Unity")) {
                session.start(from: source.marker?.window, // 多窗口时只用当前窗口
                              message: message) // 等脚本就绪后才发送
            }.byPrimaryAction(enabled: session.canStart &&
                              !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if !session.reply.isEmpty {
                Text(verbatim: session.reply)
            }
        }.background(Reader(source: source)) // 只探测窗口，不拦截触摸
    }

    private final class Source {

        weak var marker: UIView? // 页面销毁后不持有 UIKit 视图
    }

    private struct Reader: UIViewRepresentable {

        let source: Source

        func makeUIView(context: Context) -> UIView {
            let view = UIView(frame: .zero) // 加入视图树之后才有 window
            view.isUserInteractionEnabled = false
            source.marker = view
            return view
        }

        func updateUIView(
            _ view: UIView,
            context: Context
        ) {
            source.marker = view
        }
    }
}
```

**从场景启动到回传**

| 时机 | 动作 | 失败先查哪里 |
| --- | --- | --- |
| 点「启动 Unity」 | [框架适配器](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@Unity/JobsUnityFramework/JobsUnityFramework.swift)加载 Bundle，设置宿主可执行文件头和数据包 ID，调用 `runEmbedded` | `UnityFramework.framework/Data` 与主二进制是否配套，是否真机包 |
| `Start()` | C# 调用原生插件，发布 `JobsUnityBridgeReady` | 首场景物体是否启用，插件是否参与 iOS 导出 |
| 收到就绪通知 | 宿主用 `sendMessageToGOWithName:functionName:message:` 把文字交给 `JobsBridge.ReceiveFromSwiftUI` | 对象名、方法名、参数类型、IL2CPP 裁剪 |
| 脚本收到字符串 | C# 加上 `Unity →` 前缀，经插件以 UTF-8 发布 `JobsUnityBridgeReply`，Swift 取 `notification.object` 更新界面 | 8 秒后没有结果，检查脚本与插件，再点底栏重发 |
| 点「返回 SwiftUI」 | 移除观察、恢复原窗口、调用 `unloadApplication` | 等 `unityDidUnload` 再启动。若收到 `unityDidQuit`，需重启应用 |

下面是 [C#](https://learn.microsoft.com/dotnet/csharp/) 脚本的消息入口。`[Preserve]` 用于保留由字符串调用的方法。`JobsUnityBridgeReply` 的声明、平台条件和 Editor 日志分支见[完整源文件](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/Unity/Assets/JobsBridge.cs)。

```csharp
[Preserve]
public void ReceiveFromSwiftUI(string message)
{
    string reply = "Unity → " + message;
#if UNITY_IOS && !UNITY_EDITOR
    JobsUnityBridgeReply(reply);
#else
    Debug.Log(reply);
#endif
}
```

在真机输入 `你好，Unity`，底栏应显示 `Unity → 你好，Unity`。再试手动重发、返回原页、再次启动。点击「重新加载」只会检查当前安装包，更换场景或脚本后要重新导出、嵌入并安装。

### 7.3、<span id="web">SwiftUI 和网页互相发消息</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[网页示例](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeDemoView.swift)使用 [WKWebView](https://developer.apple.com/documentation/webkit/wkwebview) 和内嵌的 HTML。在离线状态输入 `Jobs 的 "SwiftUI" <测试>`，点「发送到网页」。看到 `JavaScript #1` 表示函数已接收，网页应原样显示尖括号。再点网页内的「回传给 SwiftUI」，下方才会出现 `#1 · ×1` 和原文。再点一次变成 `×2`。

**原生页面**　片段 `JobsSwiftUIWeb` 复用[网页容器](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgePage.swift)和[会话](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgeSession.swift)。`@StateObject` 保留的是同一次交互，`body` 重算时网页不必重新加载。

```swift
import SwiftUI

/// 在靶场主 target 中展开。WebBridgePage 注册监听，WebBridgeSession 核对回包。
struct JobsWebMessenger: View {

    @StateObject private var session = WebBridgeSession() // 同一页始终使用同一个会话
    @Environment(\.locale) private var locale
    @State private var draft = "Hello, WebKit!"
    @ScaledMetric private var height = 178

    var body: some View {
        Form {
            TextField(AppText.text("输入消息"),
                      text: $draft)
            Button(AppText.text("发送到网页")) {
                session.send(draft) // 由会话生成序号并将参数交给 WebKit
            }.byPrimaryAction(enabled: session.canSend(draft)) // 已就绪、非空、最多 200 个 UTF-16 单元
            WebBridgePage(session: session,
                          language: locale.identifier).frame(height: height)
            if session.phase == .failed {
                Button(AppText.text("重新加载"),
                       action: session.reload)
            } else if let receipt = session.receipt {
                Text(verbatim: receipt) // 网页确认已收到
            }
            Text(verbatim: session.response ?? AppText.text("等待操作")) // 用户点击网页按钮后才更新
        }.scrollDismissesKeyboard(.interactively)
    }
}
```

**容器做什么**　`makeUIView` 通过 `WKWebViewConfiguration.make` 和 `WKWebView.make` 创建网页。`.byWebsiteDataStore(.nonPersistent())` 选用非持久数据存储，`.byAddHandlerWithReply` 注册 [WKScriptMessageHandlerWithReply](https://developer.apple.com/documentation/webkit/wkscriptmessagehandlerwithreply)，`.byAddUserScript` 只给主框架注入脚本。原生和脚本都使用 `.page`，通道名是 `jobsWebBridge`。`updateUIView` 同步语言和外观。

**Swift → JS**　以下是发送函数的核心调用。`id` 是本次序号的字符串。把两个值放进参数字典，由 WebKit 传给脚本，用户输入不拼进源码。完整会话还核对网页对象、状态、序号和返回类型，避免旧页面的响应覆盖新请求。

```swift
page.callAsyncJavaScript("return window.receive(id, text)",
                         arguments: ["id": id, "text": text],
                         in: nil,
                         in: .page) { result in
    guard let receipt = try? result.get() as? String, receipt == id else {
        return // 真正的会话在这里进入失败状态
    }
    print(receipt) // 脚本函数的返回值，用户还没按网页按钮
}
```

**JS → Swift**　下方用同一协议演示最小网页逻辑。`output` 和 `button` 分别引用网页的输出元素和回传按钮。页面使用 `textContent` 显示用户内容。原生回调 `replyHandler(replies, nil)` 后，网页的 Promise 收到计数。拒绝的消息也要回调一次，详细状态与重试见[完整脚本](../../../../JobsBaseConfig/JobsBaseConfig@JobsSwiftUIBaseConfigDemo/JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/WebBridgeDemoView/WebBridgePage.swift)。

```javascript
let current
window.receive = (id, text) => {
    current = { type: "reply", id, text }
    output.textContent = text
    button.disabled = false
    return id
}
button.onclick = async () => {
    const item = current
    if (!item) return
    try {
        const count = await window.webkit.messageHandlers.jobsWebBridge.postMessage(item)
        if (current === item) button.textContent = "回传给 SwiftUI ✓ " + count
    } catch {
        if (current === item) button.textContent = "请重试"
    }
}
```

| 边界 | 靶场的处理 |
| --- | --- |
| 消息来源 | `loadHTMLString` 使用固定的 `https://jobs-bridge.invalid/` 作为基准，无须访问这个域名。仅接受当前网页、主框架、指定来源与通道，拒绝后续外跳 |
| 消息内容 | 发出前排除全空白，最多 200 个 UTF-16 单元。返回字典必须恰好有 `type`、`id`、`text` 三个字符串，并与当前请求匹配。这里演示原文回传，若允许网页改字，需要另定校验规则 |
| 失败和离开 | 加载或发送超时可重新加载。`dismantleUIView` 断开会话、停载、移除代理、消息监听和本页脚本，避免控制器继续持有处理器 |
| 换成线上 H5 | 同步调整内容来源、允许的顶层导航、重定向和消息来源检查。把受信页面与通用浏览器分开，按具体动作验证参数。仅替换 URL 会被本例的检查拒绝 |

## 八、<span id="snippets">Xcode 代码片段按补全词查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Swift 文件的类型外输入完整前缀，或在 Xcode 的代码片段库搜索 `SwiftUI@JobsSwiftUI`。点击表格中的补全词可跳到对应代码。下表的短名 `Controls`、`Editor` 和 `Result` 都要补齐 `JobsSwiftUI` 前缀。原有文件已经声明的同名类型、扩展与 `@main` 不要再展开一遍。个人片段在 `$HOME/Library/Developer/Xcode/UserData/CodeSnippets/`，新装片段没有出现时，保存工作后重新打开 Xcode。

| 补全词 | 解决的问题 | 如何调用或准备 |
| --- | --- | --- |
| [`JobsSwiftUIQuick`](#jobs-forms) | 独立表单，输入、预览、保存与还原 | `JobsProfileForm()` |
| [`JobsSwiftUIControls`](#controls) | 定义五个 View 修饰符 | 每个 `target` 一份，靶场已有 |
| [`JobsSwiftUIButton`](#button-label) | 主按钮、可点区域和保存闭包 | `JobsSaveButton`，依赖 `Controls` |
| [`JobsSwiftUITextField`](#field) | 输入焦点、去空白、键盘提交 | `JobsFieldPage()`，依赖 `Controls` |
| [`JobsSwiftUILabel`](#button-label) | 标题、图标和状态卡片 | `JobsTitleRow`，依赖 `Controls` |
| [`JobsSwiftUIList`](#scale-list) | 搜索、空态、按稳定标识删除 | `JobsListPage()` |
| [`JobsSwiftUIToolbar`](#jobs-forms) | 自定义标题与右上角按钮 | 已有导航栈内放 `JobsToolbarPage()` |
| [`JobsSwiftUINavigation`](#navigation) | 按 ID 进栈、返回根页 | `JobsNavigationPage()`，依赖 `Controls` |
| [`JobsSwiftUILocalized`](#jobs-forms) | 字符串目录与用户输入分开显示 | `JobsLocalizedPage`，配 `Localizable.xcstrings` |
| [`JobsSwiftUINotification`](#jobs-notice) | 发通知并通过 byNameSaved 订阅 | `JobsNoticePage()` |
| [`JobsSwiftUIScale`](#scale-list) | 按容器折算图标、动态间距和像素线 | `JobsScalePage()` |
| [`JobsSwiftUIBinding`](#jobs-values) | 父页持有状态，子页实时回写 | `JobsFavoritesPage()` |
| [`JobsSwiftUIEditor`](#jobs-values) | 子页编辑，取消丢弃草稿 | `JobsNameEditor`，和 `Result` 配套 |
| [`JobsSwiftUIResult`](#jobs-values) | 父页传入初值，只接收保存结果 | `JobsNamePage()`，先展开 `Editor` |
| [`JobsSwiftUIApp`](#app-entry) | 主入口、代理注册、全局设置和窗口 | 靶场主入口示例，合并到唯一的 `@main` |
| [`JobsSwiftUIDebugPanel`](#delegate) | 应用代理、环境恢复、工具动作与启动顺序 | 靶场 `Debug` 代理，已有同名类型 |
| [`JobsSwiftUILanguage`](#language) | 宿主词库、计数参数和语言代码 | 靶场 `JobsLanguagePage()`，注入 `AppPreferences` |
| [`JobsSwiftUIDrawer`](#drawer) | 侧滑关闭后再跳转 | `JobsDrawerPage()`，引入 `JobsSwiftUISideDrawer` |
| [`JobsSwiftUISearch`](#search) | 按当前语言搜索与高亮 | `JobsKeywordRow`，引入 `JobsSwiftUISearcher` |
| [`JobsSwiftUIAppDoor`](#account) | 验证码请求和异步登录回调 | `JobsAccountForm`，引入 `JobsSwiftUIAppDoor` 和 `AppText` |
| [`JobsSwiftUIBridge`](#bridge) | 三个跨端页面共用一个菜单 | 靶场 `JobsBridgeMenu()`，依赖 `DemoFeature` |
| [`JobsSwiftUIFlutter`](#flutter) | 发起一次编辑，校验结果和关闭弹层 | 靶场 `JobsFlutterEditor()`，复用 `JobsFlutterPage` |
| [`JobsSwiftUIUnity`](#unity) | 定位当前窗口，等场景就绪再发送 | 靶场 `JobsUnityLauncher()`，依赖 `JobsUnitySession` |
| [`JobsSwiftUIWeb`](#web) | 发送文本，区分网页签收与按钮回传 | 靶场 `JobsWebMessenger()`，复用 `WebBridgePage` 和 `WebBridgeSession` |

**怎么挑第一组**　只想体验状态与刷新，选 [`JobsSwiftUIQuick`](#jobs-forms)。需要移植二级 API，先放 `JobsSwiftUIControls`，再放 `JobsSwiftUITextField`。想对照 OC 的 Block，依次放 [`JobsSwiftUIEditor` 和 `JobsSwiftUIResult`](#jobs-values)，用 `JobsNamePage()` 打开。独立示例里的中文文案用于演示，合并进靶场时按[语言配置](#language)接入词库。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
