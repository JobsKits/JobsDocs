---
title: "SwiftUI 相关经验"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1590
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、从 OC 和 Swift UIKit 快速上手 - 1.1、用字符串目录翻译界面，保留用户输入 - 1.2、通知的发送、接收与取消 - 1.3、比例尺、动态字号和像素线 - 1.4、页面正向传值、实时回写和保存后反向回传 - 1.5、从 OC 的 Block 到 Swift 的闭包 - 1.6、对照 UI"
bookCollapseSection: false
---


![SwiftUI](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从 OC 和 Swift UIKit 快速上手](#ui-section-1)
  - [1.1、用字符串目录翻译界面，保留用户输入](#quick-language)
  - [1.2、通知的发送、接收与取消](#quick-notice)
  - [1.3、比例尺、动态字号和像素线](#quick-scale)
  - [1.4、页面正向传值、实时回写和保存后反向回传](#quick-values)
  - [1.5、从 OC 的 Block 到 Swift 的闭包](#quick-closure)
  - [1.6、对照 UIKit 设置标题、返回和导航栏按钮](#quick-bar)
  - [1.7、用按钮、输入框和标签组成表单](#quick-controls)
  - [1.8、Swift、SwiftUI 与 UIKit 的关系](#ui-1-1)
  - [1.9、最低系统与语言模式](#ui-1-2)
  - [1.10、示例使用步骤](#ui-1-3)
- [二、从操作控件转向描述状态](#ui-section-2)
  - [2.1、从“操作控件”变成“描述状态对应的界面”](#ui-2-1)
  - [2.2、UIKit 概念迁移速查](#ui-2-2)
  - [2.3、视图描述、身份与资源](#ui-2-3)
- [三、基本语法与首个页面](#first-demo)
  - [3.1、D01：计数器](#ui-3-1)
  - [3.2、D02：App、Scene、View 三层](#ui-3-2)
  - [3.3、some View、any View 与 AnyView](#ui-3-3)
  - [3.4、D03：@ViewBuilder 组合分支](#ui-3-4)
  - [3.5、D04：尾随闭包、绑定投影与 KeyPath](#ui-3-5)
- [四、Modifier：组合外观与行为](#ui-section-4)
  - [4.1、D05：顺序不同，背景范围不同](#ui-4-1)
  - [4.2、D06：使用 ViewModifier 复用样式](#ui-4-2)
- [五、布局：按容器组织尺寸与位置](#ui-section-5)
  - [5.1、SwiftUI 布局的基本过程](#ui-5-1)
  - [5.2、D07：HStack / VStack / Spacer](#ui-5-2)
  - [5.3、D08：frame、overlay、offset](#ui-5-3)
  - [5.4、D09：底部操作栏与安全区](#ui-5-4)
  - [5.5、D10：GeometryReader 的尺寸读取边界](#ui-5-5)
- [六、状态管理第一层：State、Binding 和回调](#ui-section-6)
  - [6.1、状态只有一个权威来源](#ui-6-1)
  - [6.2、D11：父拥有 State，子拿 Binding](#ui-6-2)
  - [6.3、D12：用闭包上报事件](#ui-6-3)
  - [6.4、D13：自定义 Binding 与 \_name](#ui-6-4)
- [七、状态管理第二层：iOS 17+ 的 Observation](#ui-section-7)
  - [7.1、D14：自己拥有模型用 State，编辑模型属性用 Bindable](#ui-7-1)
  - [7.2、D15：只展示或调用模型方法时，不一定需要 Bindable](#ui-7-2)
  - [7.3、新方式和旧方式最大的机制差别](#ui-7-3)
  - [7.4、选择边界](#ui-7-4)
- [八、ObservableObject：旧式模型观察](#ui-section-8)
  - [8.1、D16：StateObject 管生命周期，ObservedObject 接外部模型](#ui-8-1)
  - [8.2、模型持有与观察边界](#ui-8-2)
  - [8.3、D17：旧式环境注入](#ui-8-3)
  - [8.4、新旧写法对照表](#ui-8-4)
- [九、Environment、AppStorage、SceneStorage](#ui-section-9)
  - [9.1、D18：Environment 注入子树依赖](#ui-9-1)
  - [9.2、D19：用户偏好和窗口恢复不是一回事](#ui-9-2)
  - [9.3、其他框架标记的职责](#ui-9-3)
- [十、List、ForEach 与稳定身份](#ui-section-10)
  - [10.1、D20：List 的可编辑数据](#ui-10-1)
  - [10.2、D21：LazyVStack 与 Lazy Grid 选型](#ui-10-2)
  - [10.3、ID 要“同一项稳定，不同项唯一”](#ui-10-3)
  - [10.4、D22：有意重置身份，而不是滥用 id 刷新](#ui-10-4)
- [十一、导航、弹窗、Tab：把跳转也看成状态](#ui-section-11)
  - [11.1、D23：NavigationStack 路径里放数据，不放 VC](#ui-11-1)
  - [11.2、D24：sheet(item:) 与 dismiss](#ui-11-2)
  - [11.3、D25：Alert / confirmationDialog](#ui-11-3)
  - [11.4、D26：每个 Tab 独立导航](#ui-11-4)
- [十二、生命周期与事件回调](#ui-section-12)
  - [12.1、D27：观察出现、消失、状态变化与 Scene](#ui-12-1)
  - [12.2、限定加载次数与生命周期](#ui-12-2)
- [十三、异步加载：任务归属与旧结果保护](#ui-section-13)
  - [13.1、D28：搜索、防抖、取消和旧结果保护](#ui-13-1)
  - [13.2、D29：下拉刷新要等待真正的工作](#ui-13-2)
  - [13.3、D30：网络服务与页面边界](#ui-13-3)
  - [13.4、MainActor、Task、async 的正确边界](#ui-13-4)
- [十四、表单、焦点和“编辑后取消”](#ui-section-14)
  - [14.1、D31：FocusState 代替到处找 firstResponder](#ui-14-1)
  - [14.2、D32：保存时提交，取消不污染正式数据](#ui-14-2)
- [十五、动画与手势：动画描述变化，状态仍然是真值](#ui-section-15)
  - [15.1、D33：withAnimation 与 transition](#ui-15-1)
  - [15.2、D34：animation(value:) 与 GestureState](#ui-15-2)
- [十六、组件和架构：SwiftUI 不强制 MVVM](#ui-section-16)
  - [16.1、D35：泛型容器和 ViewBuilder](#ui-16-1)
  - [16.2、业务层职责划分](#ui-16-2)
  - [16.3、避免 Bool 状态爆炸](#ui-16-3)
- [十七、UIKit 与 SwiftUI 互操作](#ui-section-17)
  - [17.1、嵌入方向与系统版本分开处理](#ui-17-1)
  - [17.2、D36：现有导航栈 push 一个 SwiftUI 页面](#ui-17-2)
  - [17.3、D37：UIKit Cell 用 SwiftUI 描述内容](#ui-17-3)
  - [17.4、D38：SwiftUI 包一个 UIKit 开关，完整打通双向同步](#ui-17-4)
  - [17.5、D39：包装现有控制器](#ui-17-5)
  - [17.6、D40：向 Objective-C 暴露控制器入口](#ui-17-6)
  - [17.7、渐进迁移与验收范围](#ui-17-7)
- [十八、性能、调试、无障碍与常见报错](#ui-section-18)
  - [18.1、先定位工作量，再谈“刷新太多”](#ui-18-1)
  - [18.2、常见问题速查](#ui-18-2)
  - [18.3、D41：无障碍与大字号](#ui-18-3)
  - [18.4、预览与测试的验证范围](#ui-18-4)
- [十九、综合示例：待办清单](#todo-demo)
  - [19.1、D42：模型拥有业务规则，View 负责绑定](#ui-19-1)
  - [19.2、示例中的数据流与约束](#ui-19-2)
  - [19.3、手动验收清单与生产边界](#ui-19-3)
- [二十、日常开发选型](#decision)
  - [20.1、状态与通信选型](#ui-20-1)
  - [20.2、UI 与任务选型](#ui-20-2)
- [二十一、练习顺序与查阅索引](#ui-section-21)
  - [21.1、练习顺序](#ui-21-1)
  - [21.2、主题索引](#ui-21-2)
  - [21.3、官方参考文档](#ui-21-3)
  - [21.4、运行时自检](#ui-21-4)
- [二十二、FAQ：面试问答](#faq)
  - [22.1、SwiftUI 和 UIKit 最大的区别是什么？](#ui-faq-1)
  - [22.2、为什么 SwiftUI View 通常用 struct？](#ui-faq-2)
  - [22.3、body 是什么，能在里面请求网络吗？](#ui-faq-3)
  - [22.4、some View 到底是什么意思？](#ui-faq-4)
  - [22.5、ViewBuilder 是什么？](#ui-faq-5)
  - [22.6、some View、any View、AnyView 的区别？](#ui-faq-6)
  - [22.7、Modifier 是在修改原来的 View 吗？](#ui-faq-7)
  - [22.8、State 为什么不会随 View struct 重建就清零？](#ui-faq-8)
  - [22.9、State 和 Binding 怎么选？](#ui-faq-9)
  - [22.10、$name、\_name、name 有什么区别？](#ui-faq-10)
  - [22.11、Observable 宏解决什么，不解决什么？](#ui-faq-11)
  - [22.12、Bindable 和 Binding 的区别？](#ui-faq-12)
  - [22.13、StateObject 与 ObservedObject 怎么选？](#ui-faq-13)
  - [22.14、为什么不能把 ObservableObject 简单放进 State？](#ui-faq-14)
  - [22.15、EnvironmentObject 和 Environment 是全局单例吗？](#ui-faq-15)
  - [22.16、闭包和 Binding 什么时候各用一个？](#ui-faq-16)
  - [22.17、AppStorage 和 SceneStorage 有什么区别？](#ui-faq-17)
  - [22.18、SwiftUI 布局和 Auto Layout 有什么不同？](#ui-faq-18)
  - [22.19、offset、padding、frame 有什么区别？](#ui-faq-19)
  - [22.20、GeometryReader 为什么经常把布局撑满？](#ui-faq-20)
  - [22.21、List 和 ForEach 有什么区别？](#ui-faq-21)
  - [22.22、为什么列表不能随便用数组下标当 ID？](#ui-faq-22)
  - [22.23、结构身份和显式身份是什么？](#ui-faq-23)
  - [22.24、LazyVStack 一定比 VStack 快吗？](#ui-faq-24)
  - [22.25、NavigationStack 路径应该存什么？](#ui-faq-25)
  - [22.26、sheet(item:) 为什么经常更合适？](#ui-faq-26)
  - [22.27、onAppear 等于 viewDidLoad 吗？](#ui-faq-27)
  - [22.28、task 和 task(id:) 区别是什么？](#ui-faq-28)
  - [22.29、取消请求后为什么旧结果还会回来？](#ui-faq-29)
  - [22.30、async / Task 就代表后台执行吗？](#ui-faq-30)
  - [22.31、Observable 是否自带线程安全？](#ui-faq-31)
  - [22.32、为什么 refreshable 里面要 await？](#ui-faq-32)
  - [22.33、FocusState 怎么管理多个输入框？](#ui-faq-33)
  - [22.34、withAnimation 和 transition 的区别？](#ui-faq-34)
  - [22.35、GestureState 与 State 的区别？](#ui-faq-35)
  - [22.36、SwiftUI 是否必须 MVVM？](#ui-faq-36)
  - [22.37、UIHostingController 和 UIViewRepresentable 区别？](#ui-faq-37)
  - [22.38、Representable 为什么需要 Coordinator？](#ui-faq-38)
  - [22.39、makeUIView 与 updateUIView 怎么分工？](#ui-faq-39)
  - [22.40、旧项目如何低风险接入 SwiftUI？](#ui-faq-40)
  - [22.41、State 变化是不是只刷新一个 Text？](#ui-faq-41)
  - [22.42、所有状态都放一个 AppStore 可以吗？](#ui-faq-42)
  - [22.43、如何验证一个 SwiftUI 页面？](#ui-faq-43)
  - [22.44、如果没有实际 SwiftUI 项目经验，面试怎么回答？](#ui-faq-44)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：1808（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[打开SwiftUI交互官网](./官网/html-index-html/)

从 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 或 <u>[**Swift**](https://www.swift.org/)</u> 的 [**UIKit**](https://developer.apple.com/documentation/uikit) 转过来，可以从**编辑昵称**入手。上一页需要同步显示每次输入，就让两页通过 `Binding` 读写同一份值。如果点「取消」要放弃修改，就让编辑页保留草稿，点「保存」时才用闭包回传。

| 要完成的事 | OC / UIKit 中的思路 | SwiftUI 直接使用 |
| --- | --- | --- |
| [多语言](#quick-language) | `NSLocalizedString` | `Text("保存")` 查字符串目录，`Text(verbatim: name)` 显示原文 |
| [通知](#quick-notice) | `NSNotificationCenter` | `NotificationCenter.default.post` 发送，`.onReceive` 接收 |
| [比例尺](#quick-scale) | 读父视图 `bounds`、换算设计尺寸 | `GeometryReader` 量容器，`@ScaledMetric` 跟随字号，`pixelLength` 画细线 |
| [正向与反向传值](#quick-values) | 属性传入、代理或回调传回 | `let` 接收初值，`@Binding` 实时回写，闭包提交结果 |
| [Block](#quick-closure) | `void (^)(NSString *)` | `(String) -> Void`，保存为属性时给初始化参数加 `@escaping` |
| [导航栏](#quick-bar) | `UINavigationController`、`navigationItem` | `NavigationStack`、`.navigationTitle`、`.toolbar` |
| [常用控件](#quick-controls) | `UILabel`、`UIButton`、`UITextField` | `Text`、`Button`、`TextField` |

在 [**Xcode**](https://developer.apple.com/xcode) 新建 iOS App，选择 SwiftUI，最低系统设为 iOS 17。第一次练习可直接复制[个人资料表单](#quick-controls)，在 `WindowGroup` 里放 `ProfileFormDemo()`，试着输入、保存、还原。

## 一、<span id="ui-section-1">从 OC 和 Swift UIKit 快速上手</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 1.1、<span id="quick-language">用字符串目录翻译界面，保留用户输入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按钮的「保存」是界面文案，可以翻译。如果用户把昵称写成「保存」，切换到英文后昵称仍应显示「保存」。

- 给当前 target 添加 `Localizable.xcstrings`，在项目的 Localizations 中添加简体中文和英语。编译提取字面量后，在[字符串目录](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)中为「个人资料」「昵称」「保存」填写对应译文。例如英语的「保存」填 `Save`。
- 把 `LanguageDemo()` 放进 `WindowGroup`。下例用局部环境切换预览语言，点按钮时才把输入内容复制到已保存的值。正式界面默认沿用系统传入的语言环境。

```swift
import SwiftUI

struct LanguageDemo: View {

    @State private var english = false
    @State private var name = "保存"
    @State private var saved = ""

    var body: some View {
        Form {
            Toggle("English",
                   isOn: $english)
            Section("个人资料") {
                TextField("昵称",
                          text: $name)
                Button("保存") {
                    saved = name
                }
                Text(verbatim: saved) // 用户输入按原文展示
            }
        }.environment(\.locale,
                      Locale(identifier: english ? "en" : "zh-Hans"))
    }
}
```

打开英语开关，再点 `Save`。按钮显示译文，下方显示原来的昵称。去掉 `.environment(\.locale, …)` 后，可在 Scheme 的 Run → Options → App Language 中切换测试语言。

- `Text("保存")` 的字面量按[本地化键](https://developer.apple.com/documentation/swiftui/localizedstringkey)处理。运行时的 `String` 变量默认按内容显示。确实要动态查键时，用 `Text(LocalizedStringKey(key))`，并把这些键手工加入字符串目录。
- 日期和数字可直接交给 `Text` 的 `format:` 重载。数量文案如 `Text("收到 \(count) 条消息")` 在字符串目录里按语言配置复数规则。需要随环境重新翻译的内容，状态里只保存数量等业务值。
- `.environment(\.locale, …)` 影响当前视图树。系统权限说明按语言维护在 `InfoPlist.strings` 中。

### 1.2、<span id="quick-notice">通知的发送、接收与取消</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 需求 | 接口 | 生命周期 |
| --- | --- | --- |
| 编辑页只通知打开它的父页 | `onSave` 闭包 | 保存时调用一次 |
| 同进程多个模块都关心某次事件 | `NotificationCenter` 与 [**Combine**](https://developer.apple.com/documentation/combine) | 只通知当时正在订阅的接收者 |
| 随时打开页面都要读取最新值 | 可观察模型或持久化存储 | 新页面直接读取当前值 |
| 系统横幅、锁屏提醒或远程推送 | [UserNotifications](https://developer.apple.com/documentation/usernotifications) | 本地提醒须安排请求，远程推送还涉及 APNs 注册和服务端投递 |

原来的 `NSNotificationCenter` 在 Swift 中叫 `NotificationCenter`。发送端照旧发通知。接收端把[通知发布器](<https://developer.apple.com/documentation/foundation/notificationcenter/publisher(for:object:)>)交给 [`onReceive`](<https://developer.apple.com/documentation/swiftui/view/onreceive(_:perform:)>)，在闭包里更新页面状态。

```swift
import SwiftUI
import Combine
import Foundation

struct NotificationDemo: View {

    private let notice = Notification.Name("Profile.nameDidSave")
    @State private var latest = "等待通知"

    var body: some View {
        let events = NotificationCenter.default.publisher(for: notice)
            .receive(on: RunLoop.main) // 发通知的模块可能在后台线程工作

        VStack {
            Text(verbatim: latest)
            Button("发送通知") {
                NotificationCenter.default.post(name: notice,
                                                object: nil,
                                                userInfo: ["name": "小林"])
            }
        }.onReceive(events) { event in
            guard let name = event.userInfo?["name"] as? String else {
                return
            }
            latest = name
        }
    }
}
```

- 打开 `NotificationDemo()` 并点「发送通知」，文字从「等待通知」变为「小林」。分成两页后，接收页要先建立订阅。晚到的订阅者不会自动收到上一次消息。
- `object` 可限定发送对象，`userInfo` 存附加数据。OC 端可用 `postNotificationName:object:userInfo:`，双方约定相同的通知名和字段类型即可。
- SwiftUI 管理 `.onReceive` 的订阅，视图移除时会结束订阅。被弹层遮住的父页仍可能在层级中。仅允许前台工作时，还要根据 `scenePhase` 与页面可见状态判断是否处理。

### 1.3、<span id="quick-scale">比例尺、动态字号和像素线</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 UIKit 里通常先量父视图的 `bounds.width`。在 SwiftUI 中用 [`GeometryReader`](https://developer.apple.com/documentation/swiftui/geometryreader) 读取当前容器得到的空间。iPad 分屏时屏幕宽度可能保持不变，页面可用宽度却会改变。

| 要解决的事 | 原生写法 | 实际效果 |
| --- | --- | --- |
| 两端各留 16 点 | `.padding(.horizontal, 16)` | 让父层分配剩余空间 |
| 横排放不下就竖排 | `ViewThatFits(in: .horizontal)` | 先放横排候选，再放竖排，采用第一个能容纳的布局 |
| 375 pt 设计稿上的 60 pt 图标 | `60 × 当前可用宽度 ÷ 375` | 宽 320 得 51.2，宽 430 得 68.8，平板可按设计封顶 |
| 文字与配套的间距 | `.font(.body)`、[`@ScaledMetric`](https://developer.apple.com/documentation/swiftui/scaledmetric) | 跟随系统动态字号 |
| 一条物理像素的线 | [`@Environment(\.pixelLength)`](https://developer.apple.com/documentation/swiftui/environmentvalues/pixellength) | 取当前显示环境下一个像素的点长，同时留意坐标对齐 |

```swift
import SwiftUI

struct LayoutScaleDemo: View {

    @ScaledMetric(relativeTo: .body) private var gap: CGFloat = 8
    @Environment(\.pixelLength) private var pixel

    var body: some View {
        GeometryReader { proxy in
            let width = min(72, proxy.size.width * 60 / 375)
            VStack(alignment: .leading,
                   spacing: gap) {
                Image(systemName: "person.crop.circle").resizable()
                    .scaledToFit()
                    .frame(width: width)
                    .accessibilityHidden(true)
                Text("个人资料").font(.headline)
                Rectangle().frame(height: pixel)
            }
        }.padding(.horizontal, 16) // 测量到的宽度已扣除两侧留白
    }
}
```

`@Environment(\.displayScale)` 表示每点对应的像素数。设计宽度换算用的是容器宽度与设计稿宽度的比值。`scaleEffect` 改变绘制效果，父层给视图预留的布局空间仍按原尺寸计算。参见[布局提议和实际尺寸](#ui-5-5)。

### 1.4、<span id="quick-values">页面正向传值、实时回写和保存后反向回传</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 事情 | A 传什么 | B 拿什么 | 返回时会发生什么 |
| --- | --- | --- | --- |
| 只显示名称 | `title: name` | `let title: String` | B 无权改 A 的值，A 变化时 B 可以收到新输入 |
| 点一下立刻收藏 | `selected: $favorite` | `@Binding var selected: Bool` | 立即写回，退出不会撤销 |
| 修改昵称，点保存才生效 | `name: name` 和 `onSave` | `@State` 草稿与 `(String) -> Void` | 保存调用一次，取消或下拉关闭不回写 |
| 多个页面共享登录态 | 从共同祖先注入模型 | `@EnvironmentObject` 或按类型获取 `@Environment` | 由模型所有者决定何时释放、是否持久化 |

**实时写回**　在 `WindowGroup` 中放 `FavoritesDemo()`。`favorite` 是值，`$favorite` 是[读写这份值的通道](https://developer.apple.com/documentation/swiftui/binding)。试着拨动开关，观察下面一行。

```swift
import SwiftUI

struct FavoriteOption: View {

    let title: String // 正向只读
    @Binding var selected: Bool // 读写父页面的同一个值

    var body: some View {
        Toggle(isOn: $selected) {
            Label(title,
                  systemImage: selected ? "star.fill" : "star")
        }
    }
}

struct FavoritesDemo: View {

    @State private var favorite = false

    var body: some View {
        Form {
            FavoriteOption(title: "SwiftUI",
                           selected: $favorite) // 传读写通道
            Text(favorite ? "已收藏" : "未收藏")
        }
    }
}
```

**保存才回传**　把下面两段放入同一 target，在 `WindowGroup` 打开 `EditNameDemo()`。先读父页面，看清谁决定展示、谁接收结果。

```swift
import SwiftUI

struct EditNameDemo: View {

    @State private var name = "小林" // 父页面保存已确认的值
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
                NameEditorView(name: name) { result in // 用上次确认的值开始编辑
                    name = result // 反向回传，只有保存才赋值
                }
            }
        }
    }
}
```

```swift
import SwiftUI

struct NameEditorView: View {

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

改成“张三”后取消，父页面仍是“小林”。再改成“李四”并保存，父页面显示“李四”。下次进入应读到“李四”。`_draft = State(initialValue: name)` 只为这个视图身份提供初值，父级重算时不会强制覆盖正在输入的文字。编辑不同记录时建议使用[`sheet(item:)`](#ui-11-2) 让记录身份参与展示。

### 1.5、<span id="quick-closure">从 OC 的 Block 到 Swift 的闭包</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

SwiftUI 直接使用 Swift 的[闭包](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/closures/)。上一节的 `onSave` 就是 OC 回调属性的对应写法。

| OC 声明或调用 | Swift 写法 | 何时执行 |
| --- | --- | --- |
| `void (^onTap)(void)` | `let onTap: () -> Void` | `onTap()` |
| `void (^onSave)(NSString *)` | `let onSave: (String) -> Void` | `onSave(trimmed)` |
| 可选回调先判断是否为空 | `var onCancel: (() -> Void)?` | `onCancel?()` |
| `BOOL (^validate)(NSString *)` | `let validate: (String) -> Bool` | `if validate(name) { … }` |
| 创建子控件的工厂 | `@ViewBuilder content: () -> Content` | 组合视图时求值，可能多次执行 |

- `Button(action: save)` 传函数本身，`Button { save() } label: { Text("保存") }` 传两个闭包。前一个处理点击，后一个描述界面。把请求写在后一个闭包里，重绘也可能发请求。
- 初始化器把 `onSave` 存进属性，函数返回后仍须调用，所以形参加 `@escaping`。属性本身写 `(String) -> Void`。闭包由一个类长期持有又捕获这个类时再考虑 `[weak self]`。`View` 结构体不能照搬 OC 的 `weakSelf`。
- `dismiss()` 只负责关闭当前展示。用 `onDisappear` 充当保存事件会把取消、返回也算进去。[Swift 的捕获与逃逸](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/closures/) · [绑定还是回调](#ui-faq-16)

### 1.6、<span id="quick-bar">对照 UIKit 设置标题、返回和导航栏按钮</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| UIKit | SwiftUI | 放在哪一层 |
| --- | --- | --- |
| `UINavigationController` | [`NavigationStack(path:)`](https://developer.apple.com/documentation/swiftui/navigationstack) | 每条独立导航路径的根 |
| `navigationItem.title` | `.navigationTitle` | 栈内当前页面的内容 |
| `largeTitleDisplayMode` | `.navigationBarTitleDisplayMode(.inline)` 或 `.large` | 当前页面 |
| `titleView` | `ToolbarItem(placement: .principal)` | 当前内容的 `.toolbar` |
| `leftBarButtonItem`、`rightBarButtonItem` | `.topBarLeading`、`.topBarTrailing` | 见[工具栏位置](https://developer.apple.com/documentation/swiftui/toolbaritemplacement)，普通子页先保留系统返回 |
| `push`、`pop`、`popToRoot` | `path.append(id)`、非空时 `path.removeLast()`、`path.removeAll()` | 路径的所有者，只有关闭一层也可读[当前页的 `dismiss`](https://developer.apple.com/documentation/swiftui/environmentvalues/dismiss) |

在 `WindowGroup` 里创建 `NavigationStack`，以 `ToolbarDemo()` 为内容。点右侧图钉，观察标题旁的操作和正文如何共用一个布尔值。只要系统标题时去掉 `.principal` 整块。想看到左上角返回键，先从上一页用 `NavigationLink` 推入本页。

```swift
import SwiftUI

struct ToolbarDemo: View {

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

从 UIKit 的导航栈进入时，可以把 SwiftUI 内容放进 [UIHostingController](#ui-17-2)，由现有 `UINavigationController` 负责 push 和返回。给模态页单独配置导航栏时，可在 `sheet` 内另建 `NavigationStack`。

### 1.7、<span id="quick-controls">用按钮、输入框和标签组成表单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把下面的 `ProfileFormDemo()` 放进 `WindowGroup`。先改昵称，观察“预览”和“已保存”哪一行在变。点右上角还原，再试一次由键盘完成提交。

```swift
import SwiftUI

struct ProfileFormDemo: View {

    @State private var nickname = "小林" // 正在输入的值
    @State private var saved = "小林" // 上一次确认的结果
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

| 熟悉的控件 | 直接写法 | 需要留意 |
| --- | --- | --- |
| `UILabel` / 图文组合 | `Text(verbatim: nickname)`、`Label("昵称", systemImage: "person")` | `Label` 会随工具栏等容器采用不同的标签样式 |
| `UIButton` | `Button("保存", action: save)` | 将图片、文字放入 `label` 闭包，优先保留按钮语义 |
| `UITextField` | [`TextField("昵称", text: $nickname)`](https://developer.apple.com/documentation/swiftui/textfield) | 绑定字符串，`.onSubmit` 监听确认，`.onChange` 监听值变化 |
| 密码框、多行输入 | `SecureField("密码", text: $password)`、`TextEditor(text: $notes).frame(minHeight: 120)` | 分别声明 `@State` 字符串。密码框只遮挡显示，别把密码写日志 |
| `UIImageView` | `Image("头像").resizable().scaledToFit()` | 资源名与 `Image(systemName:)` 的系统符号名分开 |
| `UISwitch`、`UISlider` | `Toggle("提醒", isOn: $enabled)`、`Slider(value: $progress, in: 0...1)` | 绑定的类型分别为 `Bool`、`Double` |
| `UIStackView`、`UITableView` | `HStack` / `VStack`、`List` / `Form` | 先组织数据，按[稳定标识](#ui-10-3)更新列表 |

**常见错误**　把 `nickname` 传给 `Text` 显示当前值，把 `$nickname` 传给 `TextField` 供它读写。`.disabled` 只限制对应控件，键盘也能触发 `.onSubmit`，因此提交函数仍需检查空白输入。

基础篇从[计数器](#first-demo)开始，进阶练习见[待办清单](#todo-demo)，日常开发查[选型表](#decision)，面试复习看[问答与追问](#faq)。

### 1.8、<span id="ui-1-1">Swift、SwiftUI 与 UIKit 的关系</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**Swift**](https://www.swift.org/) 是语言；SwiftUI 和 UIKit 是 UI 框架。[**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 也是语言，不是另一套 UI 框架。

使用 Swift 描述 SwiftUI 界面，或使用 Swift / Objective-C 操作 UIKit；语言和 UI 框架分开选择。

SwiftUI 的泛型 View 不能直接当作 OC 类使用。OC 工程接入时，通常由 Swift 层创建 Hosting Controller，再通过 OC 可见的控制器接口交回旧工程，使用 <a href="#ui-17-6" style="color:red;font-weight:bold;">控制器桥接入口</a>。

### 1.9、<span id="ui-1-2">最低系统与语言模式</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

教程按 **iOS 17+** 编写，独立示例使用 Swift 6 语言模式。编译器版本、语言模式和最低系统分别配置。

| 能力 | 常见最低 iOS 版本 | 本文处理方式 |
| --- | --- | --- |
| SwiftUI、<font color="red"><b><code>@State</code></b></font>、<font color="red"><b><code>@Binding</code></b></font>、Hosting / Representable | 13 | 基础概念仍适用 |
| SwiftUI `App` 生命周期、<font color="red"><b><code>@StateObject</code></b></font>、<font color="red"><b><code>@AppStorage</code></b></font>、<font color="red"><b><code>@SceneStorage</code></b></font>、Lazy 容器 | 14 | 老项目必须能读懂 |
| `.task`、`.refreshable`、`.searchable`、<font color="red"><b><code>@FocusState</code></b></font>、`dismiss` | 15 | 常用交互与任务 |
| `NavigationStack`、`NavigationSplitView`、`Grid`、`Layout`、`UIHostingConfiguration` | 16 | 导航、布局和混用 |
| Observation 集成、<font color="red"><b><code>@Observable</code></b></font> 配合 SwiftUI、<font color="red"><b><code>@Bindable</code></b></font>、按类型注入模型 | 17 | 新页面状态管理主线 |
| 本文的双参数 <font color="red"><b><code>.onChange(of:) { old, new in }</code></b></font> | 17 | 不和旧单参数重载混写 |

<font color="red"><b><code>#Preview</code></b></font> 是工具链宏，不能只用“手机系统版本”判断是否可用；预览目标和所用 API 的部署要求仍要检查。本文直接以 iOS 17+ 练习，减少兼容干扰。

### 1.10、<span id="ui-1-3">示例使用步骤</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 在 [**Xcode**](https://developer.apple.com/xcode) 新建 iOS App，Interface 选 SwiftUI，最低部署版本设为 iOS 17 或以上。

- 每段 `Dxx` 是一个教学单元。复制这一段涉及的类型。若注明依赖前面的模型，也一并复制。没有外部账号、图片或第三方库要求。

- 把默认 App 的 `WindowGroup` 内容替换为对应根视图，例如 `CounterDemo()`。文中只给一个 <font color="red"><b><code>@main</code></b></font>；不要把它和模板 App 的 <font color="red"><b><code>@main</code></b></font> 同时保留。

- 同一段代码里的多个类型可以放进一个 Swift 文件。使用已有的应用入口时，仅替换 `WindowGroup` 内部的视图。

- 标为“片段”的函数需要由宿主调用；定义能通过类型检查，不代表已真实执行网络、导航、动画或设备权限流程。可按[运行时自检](#ui-21-4)逐项练习。

## 二、<span id="ui-section-2">从操作控件转向描述状态</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="ui-2-1">从“操作控件”变成“描述状态对应的界面”</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

UIKit 中通常持有 Label，在事件中更新数据，再给 Label 赋值。SwiftUI 中，先声明数据和界面的对应关系，事件只修改状态。

```text
UIKit 常见思路：点击 → 修改 count → 手动设置 label.text
SwiftUI 思路：  点击 → 修改 count → SwiftUI 重新求值相关界面描述 → 更新需要变化的部分
```

这里说的是框架主导方式。UIKit 也可以使用响应式绑定，SwiftUI 也有命令式事件处理；不是两者完全互斥。

**先确定 Text 依赖的状态，再通过修改状态更新内容。**

<a href="#ui-faq-1" style="color:red;font-weight:bold;">FAQ 1</a>

### 2.2、<span id="ui-2-2">UIKit 概念迁移速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| UIKit 里熟悉的东西 | SwiftUI 的常见对应 | 不能机械等同的地方 |
| --- | --- | --- |
| `UIView` 子类 | <font color="red"><b><code>struct ...: View</code></b></font> | View 值不是长期持有的 UIView 实例 |
| `UIViewController` 页面 | 一个或多个 View + 状态模型 | 并没有强制一页一个控制器 |
| `UILabel` | `Text` | 修改输入数据，不给 Text 实例赋 text |
| `UIButton` + Target-Action / Block | `Button` + action 闭包 | 样式和事件分开表达 |
| `UITextField` | `TextField` + `Binding<String>` | 文本通过绑定读写 |
| `UIStackView` | `HStack` / `VStack` | 不是同一个布局引擎 |
| `UITableView` | `List` | 不需要自己写 DataSource / Cell 复用回调 |
| `UICollectionView` | `List`、Lazy Grid，必要时桥接 UIKit | 并非所有复杂集合布局都能直接一比一替换 |
| `UINavigationController` | `NavigationStack` | SwiftUI 路径存的是路由数据，不是控制器数组 |
| `present` | `.sheet` / `.fullScreenCover` | 展示由状态驱动 |
| Delegate / 回调 Block | 闭包 / Binding / 模型方法 | “发生事件”和“修改值”要区分 |
| 手动 `reloadData()` | 更新受观察的数据 | 不是每改一个值就保证只绘制一个像素区域 |
| KVO / 通知订阅 | 状态用 Observation 或 ObservableObject，广播用 [onReceive](#quick-notice) | 观察最新数据与接收一次事件要分开 |

### 2.3、<span id="ui-2-3">视图描述、身份与资源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**View 结构体是轻量的界面描述。** 使用值语义组合和重新计算描述；持久状态由框架关联到视图身份。结构体并非必然不可变或一定在栈上，也不保证比类更快。可观察模型仍可使用引用类型。

- **View 值**：例如新构造的 `CounterDemo()`，轻量描述，可以反复产生。
- **View 身份**：SwiftUI 判断“前后是不是同一个逻辑位置 / 数据项”的依据。
- **实际呈现资源**：框架管理的布局、渲染和平台资源，不能假定每个 View 都对应一个 UIView。

因此：`body` 再计算 ≠ `UIView` 全部销毁重建 ≠ 屏幕全部重画。身份、状态存储和更新依赖要分别讨论。[Apple：Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)。

<a href="#ui-faq-2" style="color:red;font-weight:bold;">FAQ 2</a>

## 三、<span id="first-demo">基本语法与首个页面</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="ui-3-1">D01：计数器</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct CounterDemo: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("点击了 \(count) 次")
                .font(.title2)
            Button("加一") {
                count += 1
            }
            Button("清零") {
                count = 0
            }
        }
        .padding()
    }
}
```

**效果：**点击“加一”数字变化，点击“清零”恢复 0；没有手动刷新 Label。

| 语法 | 人话解释 | UIKit 开发者容易误会的点 |
| --- | --- | --- |
| <font color="red"><b><code>struct CounterDemo</code></b></font> | 定义一个值类型 | 不继承 UIViewController |
| `: View` | 遵循 View 协议 | 冒号这里是协议遵循，不是类继承 |
| <font color="red"><b><code>@State</code></b></font> | 把状态交给 SwiftUI 管理 | 不是普通实例变量的别名 |
| <font color="red"><b><code>private</code></b></font> | 状态归当前组件内部管理 | 外部不该随便改初始存储 |
| <font color="red"><b><code>var body</code></b></font> | 一个计算属性 | 不是保存子视图数组的字段 |
| <font color="red"><b><code>some View</code></b></font> | 返回某个确定但隐藏具体名字的 View 类型 | 不是“任何类型都能随便返回” |
| `VStack(spacing: 16)` | 竖排内容，间隔 16 point | 闭包里写的是子内容 |
| `Text("...\(count)...")` | 字符串插值后展示 | `\(...)` 是 Swift 语法 |
| `.font(.title2)` | 生成带字体效果的视图描述 | 不等于修改某个 UILabel.font |
| `Button("加一") { ... }` | 点击时执行闭包 | 这里的闭包是事件，不是布局 |

**推荐：**先用这段建立状态驱动直觉。**边界：**不要在 `body` 中直接执行 `count += 1`，否则描述界面本身又改变界面依赖，可能造成更新循环。

<a href="#ui-faq-3" style="color:red;font-weight:bold;">FAQ 3</a>

### 3.2、<span id="ui-3-2">D02：App、Scene、View 三层</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

@main
struct SwiftUIExperienceApp: App {
    var body: some Scene {
        WindowGroup {
            CounterDemo()
        }
    }
}

#Preview {
    CounterDemo()
}
```

<font color="red"><b><code>@main</code></b></font> 指定程序入口；`App.body` 返回 Scene；`WindowGroup` 描述窗口内容；窗口中放 View。**App 的 body 是 <font color="red"><b><code>some Scene</code></b></font>，页面的 body 才是 <font color="red"><b><code>some View</code></b></font>。**

**已有 UIKit App 不需要改入口才能使用 SwiftUI，直接嵌入 Hosting Controller 即可。不要为了新增一页把 AppDelegate、SceneDelegate 全部改掉。**

### 3.3、<span id="ui-3-3"><font color="red"><b><code>some View</code></b></font>、<font color="red"><b><code>any View</code></b></font> 与 `AnyView`</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 写法 | 解决的问题 | 选择建议 |
| --- | --- | --- |
| <font color="red"><b><code>some View</code></b></font> | 隐藏一个确定的具体返回类型，保留类型身份 | 普通 `body`、视图片段优先 |
| `Content: View` | 由调用方决定具体类型 | 通用容器 / 组件优先 |
| <font color="red"><b><code>any View</code></b></font> | 协议存在类型，可以装不同遵循者 | 不可直接当作普通 `body` 返回类型的替代品 |
| `AnyView` | SwiftUI 提供的类型擦除包装，本身遵循 View | 真正需要运行时异构存储时再考虑 |

普通函数返回 <font color="red"><b><code>some View</code></b></font> 时，所有返回路径必须满足同一个底层类型。泛型情形是在每组泛型实参下保持该规则。[Swift：Opaque and Boxed Protocol Types](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/opaquetypes/)。

<font color="red"><b><code>any View</code></b></font> 并不意味着它在任何需要具体 `View` 的泛型位置都能直接使用；编译器有存在类型打开能力，但不能据此把 <font color="red"><b><code>var body: any View</code></b></font> 当成通用解法。

<a href="#ui-faq-4" style="color:red;font-weight:bold;">FAQ 4</a> · <a href="#ui-faq-6" style="color:red;font-weight:bold;">FAQ 6</a>

### 3.4、<span id="ui-3-4">D03：<font color="red"><b><code>@ViewBuilder</code></b></font> 组合分支</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct BuilderDemo: View {
    let isLoading: Bool

    @ViewBuilder
    private var content: some View {
        if isLoading {
            ProgressView("加载中")
        } else {
            Text("准备好了")
        }
    }

    var body: some View {
        VStack {
            Text("页面状态")
            content
        }
    }
}
```

**效果：**用 <font color="red"><b><code>BuilderDemo(isLoading: true)</code></b></font> 显示进度指示；传 <font color="red"><b><code>false</code></b></font> 显示文字。

<font color="red"><b><code>@ViewBuilder</code></b></font> 会把这些表达式和条件分支转成一个组合结果类型，不是让 <font color="red"><b><code>some View</code></b></font> 放弃“确定类型”的规则。当前主线中，`View.body` 本身具有构建器语义，所以通常不用再给 `body` 写一次 <font color="red"><b><code>@ViewBuilder</code></b></font>；普通自定义辅助属性不应盲目假设也自动拥有它。

**边界：**构建器不是任意命令执行区。不要往里面直接放返回 `Void` 的打印、请求或赋值；需要调试可在 `.onAppear` 等事件位置做，列表内容用 `ForEach`，不是随便写一个命令式 <font color="red"><b><code>for</code></b></font> 循环。

<a href="#ui-faq-5" style="color:red;font-weight:bold;">FAQ 5</a>

### 3.5、<span id="ui-3-5">D04：尾随闭包、绑定投影与 KeyPath</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct ClosureDemo: View {
    @State private var name = "小林"

    var body: some View {
        VStack {
            TextField("姓名", text: $name)
            Button {
                name = "新名字"
            } label: {
                Text("改名")
                    .font(.headline)
            }
        }
        .padding()
    }
}
```

**效果：**输入框与 `name` 双向同步，按钮点击改名。

- `Button { ... } label: { ... }`：前一个闭包执行动作；`label` 闭包构建按钮内容。
- `$name`：这里是 `State` 的投影 `Binding<String>`，不是取内存地址，也不是复制字符串。
- `$0`：另一个语法，表示闭包第一个匿名参数，和 `$name` 的投影不是一回事。
- `\.name`：Key Path，表示“从某个类型取 name 属性的路径”，不是马上读取一个实例。
- `.title2`：编译器已知道目标类型后的简写，不是动态查找字符串。
- <font color="red"><b><code>@State</code></b></font>、<font color="red"><b><code>@Binding</code></b></font> 是本基线下的属性包装器；<font color="red"><b><code>@Observable</code></b></font> 是宏；<font color="red"><b><code>@MainActor</code></b></font> 是隔离标记。**有 `@` 不代表同一种机制。**

## 四、<span id="ui-section-4">Modifier：组合外观与行为</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<span id="ui-4-1">D05：顺序不同，背景范围不同</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct ModifierOrderDemo: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("先留白，再加背景")
                .padding(16)
                .background(.blue.opacity(0.2))

            Text("先加背景，再留白")
                .background(.blue.opacity(0.2))
                .padding(16)
        }
    }
}
```

**效果：**第一段背景覆盖文字和留白；第二段背景主要覆盖文字区域，外层留白没有同样的背景。

在 UIKit 中，给同一个 `UIView` 改属性会直接影响该对象。在 SwiftUI 中，修饰符把已有内容组合成新的视图描述。**调用顺序决定修饰范围**。例如先设置背景再加内边距，新增的留白就落在背景外面。

<a href="#ui-faq-7" style="color:red;font-weight:bold;">FAQ 7</a>

### 4.2、<span id="ui-4-2">D06：使用 ViewModifier 复用样式</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct NoteCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(.blue.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

extension View {
    func noteCard() -> some View {
        modifier(NoteCardStyle())
    }
}

struct CardStyleDemo: View {
    var body: some View {
        Text("这是一张笔记卡片")
            .noteCard()
    }
}
```

**效果：**文字获得统一内边距、背景和圆角。

**选型边界：**统一外观 / 行为用 modifier；有独立内容结构用子 View；专门统一 Button 的外观和按压反馈用 `ButtonStyle`。按职责拆分，避免基类聚合无关能力。

## 五、<span id="ui-section-5">布局：按容器组织尺寸与位置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="ui-5-1">SwiftUI 布局的基本过程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

父视图提出尺寸建议，子视图返回它选择的尺寸，父视图再安排位置。它是布局协商，不是 Auto Layout 约束方程；容器可能进行多次测量，不能假设整棵树永远只计算一遍。[Apple：Laying out a simple view](https://developer.apple.com/documentation/swiftui/laying-out-a-simple-view)。

<a href="#ui-faq-18" style="color:red;font-weight:bold;">FAQ 18</a>

### 5.2、<span id="ui-5-2">D07：HStack / VStack / Spacer</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct ProfileRowDemo: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("小林")
                    .font(.headline)
                Text("传统 iOS 开发者，正在学习 SwiftUI")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .layoutPriority(1)
            Spacer(minLength: 8)
            Text("在线")
        }
        .padding()
    }
}
```

**效果：**姓名和说明竖排，状态在右侧；较窄宽度下，说明允许增高换行。

`Spacer` 消耗主轴可用空白；`layoutPriority` 影响父布局分配空间时的优先顺序，不是 Auto Layout 的“1000 必选约束”；<font color="red"><b><code>fixedSize(horizontal: false, vertical: true)</code></b></font> 表示垂直方向尽量保留理想尺寸，仍受外部整体布局环境影响。

### 5.3、<span id="ui-5-3">D08：frame、overlay、offset</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct FrameDemo: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("占满父容器允许的宽度")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.green.opacity(0.15))

            Text("正文")
                .padding(24)
                .overlay(alignment: .topTrailing) {
                    Text("新")
                        .font(.caption)
                }

            Text("视觉上向右移动")
                .offset(x: 20)
        }
        .padding()
    }
}
```

- `.frame(width:height:)` 创建布局包裹，不等于直接写 `UIView.frame`。
- `.frame(maxWidth: .infinity)` 是愿意扩展到父容器允许的宽度，不是拿到全屏宽度。
- `.offset` 主要改变呈现位置，不让兄弟布局按新位置按新位置腾出空间；不要拿它修所有排版问题。
- `overlay` 适合角标、描边等附着于主内容的层；`ZStack` 适合多个内容共同组成叠层布局。
- `frame` 本身不保证裁掉越界内容；需要裁剪时明确使用 `.clipped()` 或 `.clipShape(...)`。

布局修饰符的具体含义见 [Apple：Layout adjustments](https://developer.apple.com/documentation/swiftui/layout-adjustments)。

<a href="#ui-faq-19" style="color:red;font-weight:bold;">FAQ 19</a>

### 5.4、<span id="ui-5-4">D09：底部操作栏与安全区</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct SafeAreaDemo: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(1...30, id: \.self) { index in
                    Text("说明第 \(index) 行")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Text("底部操作区域")
                .frame(maxWidth: .infinity)
                .padding()
                .background(.regularMaterial)
        }
    }
}
```

**效果：**底部区域常驻，滚动内容考虑这块占用空间。

**推荐：**底部工具栏、购买操作区优先评估 `safeAreaInset`。背景需要铺满时才让背景 `.ignoresSafeArea()`，正文和交互区域仍需避开刘海、Home Indicator 与键盘。

### 5.5、<span id="ui-5-5">D10：GeometryReader 的尺寸读取边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct GeometryDemo: View {
    var body: some View {
        GeometryReader { proxy in
            Text("容器宽度：\(Int(proxy.size.width))")
                .frame(width: proxy.size.width * 0.7, height: 60)
                .background(.orange.opacity(0.2))
        }
        .frame(height: 80)
    }
}
```

**效果：**文字条使用自身容器宽度的 70%，不是屏幕宽度的 70%。

**推荐：**真的需要容器尺寸或坐标来计算时使用。普通两列、居中、留白先用 Stack / Grid / frame；不要每个页面都 `GeometryReader` 套满。它本身参与布局并倾向占用建议空间，尤其在 ScrollView 中要明确尺寸约束，避免测量与状态互相反馈。

更复杂的摆放算法可以实现 `Layout`（iOS 16+），负责测量与放置；已有成熟的 UIKit 复杂布局可以保留，不必为了“纯 SwiftUI”重写。[Layout 官方文档](https://developer.apple.com/documentation/swiftui/layout)。

<a href="#ui-faq-20" style="color:red;font-weight:bold;">FAQ 20</a>

## 六、<span id="ui-section-6">状态管理第一层：State、Binding 和回调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<span id="ui-6-1">状态只有一个权威来源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

同一个业务值只保留一个权威来源。明确拥有者、只读使用者与修改入口，避免父子视图各存一份再互相同步。

<font color="red"><b><code>@State</code></b></font> 的存储由 SwiftUI 关联到视图身份。View 值重建不等于 State 清零；身份结束、分支移除或有意替换身份时，状态才可能重新建立。它不负责磁盘持久化。[State 官方文档](https://developer.apple.com/documentation/swiftui/state)。

### 6.2、<span id="ui-6-2">D11：父拥有 State，子拿 Binding</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct FavoriteToggle: View {
    @Binding var isFavorite: Bool

    var body: some View {
        Button(isFavorite ? "取消收藏" : "收藏") {
            isFavorite.toggle()
        }
    }
}

struct BindingDemo: View {
    @State private var isFavorite = false

    var body: some View {
        VStack {
            Text(isFavorite ? "已收藏" : "未收藏")
            FavoriteToggle(isFavorite: $isFavorite)
        }
    }
}
```

**效果：**子组件点击按钮，父组件的状态文案跟着变化。

Binding 是对别处真值的读写通道，不是另开一份存储。<font color="red"><b><code>@Binding var x</code></b></font> 的 <font color="red"><b><code>var</code></b></font> 表示可经通道修改，不表示真值属于子组件。[Binding 官方文档](https://developer.apple.com/documentation/swiftui/binding)。

<a href="#ui-faq-8" style="color:red;font-weight:bold;">FAQ 8</a> · <a href="#ui-faq-9" style="color:red;font-weight:bold;">FAQ 9</a>

### 6.3、<span id="ui-6-3">D12：用闭包上报事件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct SaveAction: View {
    let canSave: Bool
    let onSave: () -> Void

    var body: some View {
        Button("保存", action: onSave)
            .disabled(!canSave)
    }
}

struct CallbackDemo: View {
    @State private var result = "尚未保存"

    var body: some View {
        VStack {
            Text(result)
            SaveAction(canSave: true) {
                result = "已提交保存意图"
            }
        }
    }
}
```

**效果：**子组件上报“用户点了保存”，父组件决定如何处理。

| 需求 | 推荐接口 | 原因 |
| --- | --- | --- |
| 显示标题 | <font color="red"><b><code>let title: String</code></b></font> | 只需要输入 |
| 编辑姓名 / 开关 | <font color="red"><b><code>@Binding</code></b></font> | 持续读写某个值 |
| 保存 / 删除 / 重试 / 支付 | 闭包或模型方法 | 这是业务意图，不是任意赋值权限 |
| 编辑后可取消 | 本地草稿 + 保存回调 | 不立即污染正式数据 |

<a href="#ui-faq-16" style="color:red;font-weight:bold;">FAQ 16</a>

### 6.4、<span id="ui-6-4">D13：自定义 Binding 与 `_name`</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct BindingAdapterDemo: View {
    @State private var nickname = ""

    private var limitedNickname: Binding<String> {
        Binding(
            get: { nickname },
            set: { nickname = String($0.prefix(12)) }
        )
    }

    var body: some View {
        TextField("昵称，最多 12 个字符", text: limitedNickname)
            .textFieldStyle(.roundedBorder)
            .padding()
    }
}

struct InitialDraftDemo: View {
    @State private var draft: String

    init(initialName: String) {
        _draft = State(initialValue: initialName)
    }

    var body: some View {
        TextField("本地草稿", text: $draft)
    }
}
```

第一段演示 <font color="red"><b><code>get/set</code></b></font> 适配，效果是截到 12 个 Swift `Character`，不是 12 个字节。**真实中文输入法可能有组合文本，输入过程中强截断会干扰输入；生产表单更适合提交时校验，或在掌握 marked text 状态的桥接层处理。**

第二段中 `draft` 是值，`$draft` 是绑定，`_draft` 是包装器存储。`initialName` 只用于初始化当前身份的草稿，父页面后来传新名字不会自动覆盖已有编辑。需要持续同步用 Binding；需要切换编辑对象，明确重置草稿或以对象 ID 界定编辑会话。

`Binding.constant(...)` 适合只读展示 / 预览夹具，写入不会改变真值；不要把它当成能交互的 State。

<a href="#ui-faq-10" style="color:red;font-weight:bold;">FAQ 10</a>

## 七、<span id="ui-section-7">状态管理第二层：iOS 17+ 的 Observation</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<span id="ui-7-1">D14：自己拥有模型用 State，编辑模型属性用 Bindable</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import Observation

@MainActor
@Observable
final class ProfileModel {
    var name = "小林"
    var receivesMessages = true
}

struct ProfileEditor: View {
    @Bindable var model: ProfileModel

    var body: some View {
        Form {
            TextField("名字", text: $model.name)
            Toggle("接收消息", isOn: $model.receivesMessages)
        }
    }
}

struct ObservationDemo: View {
    @State private var model = ProfileModel()

    var body: some View {
        VStack {
            Text("当前姓名：\(model.name)")
            ProfileEditor(model: model)
        }
    }
}
```

**效果：**编辑名字时，外面的姓名同步更新；没有 <font color="red"><b><code>@Published</code></b></font>，也没有 `ObservableObject`。

- <font color="red"><b><code>@Observable</code></b></font>：宏，为模型生成变化观察支持。
- <font color="red"><b><code>@State private var model</code></b></font>：当前视图需要跨求值保有自己的模型实例。
- <font color="red"><b><code>@Bindable var model</code></b></font>：为传入模型的可写属性形成 `$model.name` 这样的绑定。
- <font color="red"><b><code>@MainActor</code></b></font>：明确 UI 模型的并发隔离，不是观察机制的一部分。

“创建并稳定保有模型”和“生成属性绑定”是两件事。<font color="red"><b><code>@Bindable</code></b></font> **不替代 State 的生命周期管理职责**。[Bindable 官方文档](https://developer.apple.com/documentation/swiftui/bindable)。

<a href="#ui-faq-12" style="color:red;font-weight:bold;">FAQ 12</a>

### 7.2、<span id="ui-7-2">D15：只展示或调用模型方法时，不一定需要 Bindable</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

// 依赖 D14 的 ProfileModel，由父层持有它。
struct ProfileSummary: View {
    let model: ProfileModel

    var body: some View {
        VStack {
            Text(model.name)
            Button("恢复默认姓名") {
                model.name = "小林"
            }
        }
    }
}
```

**效果：**父层传入现代可观察模型，读取 `model.name` 会建立相关观察依赖；修改名字会使依赖它的界面有机会更新。

模型是 <font color="red"><b>class</b></font>；<font color="red"><b><code>let model</code></b></font> 限制引用改指向，不冻结对象内部属性。需要只读接口时，另外限制可写能力。

需要严格的只读接口，可以传纯值快照或只读协议；需要输入框绑定才引入 Bindable。不要把“没有 <font color="red"><b><code>@ObservedObject</code></b></font>”误判为现代模型不会触发更新。

### 7.3、<span id="ui-7-3">新方式和旧方式最大的机制差别</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Observation 主要基于 `body` 求值时实际读取的可观察属性建立依赖；不是模型每改一个无关字段，就必然以相同方式通知所有读它的界面。计算属性可以通过内部读取的可观察属性形成依赖。

这是一种更细的依赖表达，不是“保证只执行某一个 Text 的 body”或“完全不会多算”。父层输入、环境和结构变化仍然可能带来更新。[Apple：从 ObservableObject 迁移到 Observable](https://developer.apple.com/documentation/swiftui/migrating-from-the-observable-object-protocol-to-the-observable-macro)。

<a href="#ui-faq-11" style="color:red;font-weight:bold;">FAQ 11</a>

### 7.4、<span id="ui-7-4">选择边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 最低 iOS 17+ 的新页面：通常优先评估 <font color="red"><b><code>@Observable</code></b></font>。
- 项目大量依赖 <font color="red"><b>Combine</b></font> Publisher / 操作符：可以保留 ObservableObject，不必只为少几个标记重写数据流。
- 需要兼容 iOS 16 或更早：使用系统原生能力时，优先旧式观察体系；不要只把 <font color="red"><b><code>@Observable</code></b></font> 粘上去。
- <font color="red"><b><code>@Observable</code></b></font> 不负责线程安全、磁盘持久化、网络去重、权限检查；这些都要独立设计。
- <font color="red"><b><code>@State</code></b></font> 中模型的默认值表达式可能随 View 构造反复求值；**不要在模型 <font color="red"><b>init</b></font> 中发请求、写文件或做重计算**。存储稳定不等于初始化表达式有“全局只执行一次”保证。

<a href="#ui-faq-31" style="color:red;font-weight:bold;">FAQ 31</a>

## 八、<span id="ui-section-8">ObservableObject：旧式模型观察</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<span id="ui-8-1">D16：StateObject 管生命周期，ObservedObject 接外部模型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import Combine

@MainActor
final class LegacyCounterModel: ObservableObject {
    @Published var count = 0
}

struct LegacyCounterChild: View {
    @ObservedObject var model: LegacyCounterModel

    var body: some View {
        Button("加一，当前 \(model.count)") {
            model.count += 1
        }
    }
}

struct LegacyCounterDemo: View {
    @StateObject private var model = LegacyCounterModel()

    var body: some View {
        VStack {
            Text("父页面：\(model.count)")
            LegacyCounterChild(model: model)
        }
    }
}
```

**效果：**点击子组件，父页面也更新。

<font color="red"><b><code>@StateObject</code></b></font> 在同一视图身份下建立并保持模型存储；<font color="red"><b><code>@ObservedObject</code></b></font> 订阅传入对象，不负责创建对象后跨 View 重建保存它的职责。[StateObject 官方文档](https://developer.apple.com/documentation/swiftui/stateobject)。

<a href="#ui-faq-13" style="color:red;font-weight:bold;">FAQ 13</a>

### 8.2、<span id="ui-8-2">模型持有与观察边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 当前视图创建并长期拥有旧式模型时使用 <font color="red"><b><code>@StateObject</code></b></font>；外部传入的模型使用 <font color="red"><b><code>@ObservedObject</code></b></font>。
- <font color="red"><b><code>@ObservedObject</code></b></font> 不是弱引用。外部负责生命周期，不等于包装器采用 <font color="red"><b>weak</b></font>。
- 普通 <font color="red"><b>class</b></font> 放进 State 不会自动观察内部字段；旧 ObservableObject 使用旧式对象包装器，现代 Observable 使用 Observation 集成。

<a href="#ui-faq-14" style="color:red;font-weight:bold;">FAQ 14</a>

### 8.3、<span id="ui-8-3">D17：旧式环境注入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

// 依赖 D16 的 LegacyCounterModel。
struct LegacyEnvironmentChild: View {
    @EnvironmentObject private var model: LegacyCounterModel

    var body: some View {
        Button("共享计数：\(model.count)") {
            model.count += 1
        }
    }
}

struct LegacyEnvironmentDemo: View {
    @StateObject private var model = LegacyCounterModel()

    var body: some View {
        LegacyEnvironmentChild()
            .environmentObject(model)
    }
}
```

**效果：**子树不逐层传参，也能获取同一个模型。

**边界：**缺少 `.environmentObject(model)` 会出运行时错误；预览和测试也必须注入。它不是整个进程的自动单例，注入范围是视图子树。

### 8.4、<span id="ui-8-4">新旧写法对照表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 责任 | ObservableObject 体系 | Observation 体系（iOS 17+） |
| --- | --- | --- |
| 模型声明 | <font color="red"><b><code>class ...: ObservableObject</code></b></font> | <font color="red"><b><code>@Observable class ...</code></b></font> |
| 可观察属性 | 常用 <font color="red"><b><code>@Published</code></b></font> | 普通可观察存储属性，无需 Published |
| 当前 View 稳定保有模型 | <font color="red"><b><code>@StateObject</code></b></font> | <font color="red"><b><code>@State</code></b></font> |
| 外部模型输入 | <font color="red"><b><code>@ObservedObject</code></b></font> | 普通 <font color="red"><b><code>let</code></b></font> / <font color="red"><b><code>var</code></b></font> 引用即可读取观察 |
| 编辑模型属性 | 包装器投影 `$model.property` | 需要绑定时使用 <font color="red"><b><code>@Bindable</code></b></font>，或已有 State 的投影 |
| 子树共享 | `.environmentObject(...)` | `.environment(...)` |
| 子树读取 | <font color="red"><b><code>@EnvironmentObject</code></b></font> | <font color="red"><b><code>@Environment(Model.self)</code></b></font> |

不要把 <font color="red"><b><code>@Observable</code></b></font> 和 <font color="red"><b><code>@Published</code></b></font> 机械叠加；不要用 <font color="red"><b><code>@StateObject</code></b></font> 包装一个未遵循 ObservableObject 的现代模型。

## 九、<span id="ui-section-9">Environment、AppStorage、SceneStorage</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 9.1、<span id="ui-9-1">D18：Environment 注入子树依赖</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

// 依赖 D14 的 ProfileModel。
struct ModernEnvironmentChild: View {
    @Environment(ProfileModel.self) private var profile
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        @Bindable var editableProfile = profile
        VStack {
            Text(colorScheme == .dark ? "深色环境" : "浅色环境")
            TextField("姓名", text: $editableProfile.name)
        }
        .padding()
    }
}

struct ModernEnvironmentDemo: View {
    @State private var profile = ProfileModel()

    var body: some View {
        ModernEnvironmentChild()
            .environment(profile)
    }
}
```

**效果：**子层既能读取系统深浅色，又能修改注入模型；同一个模型可让多层子视图共享。

<font color="red"><b><code>@Environment(\.colorScheme)</code></b></font> 读取系统环境值；<font color="red"><b><code>@Environment(ProfileModel.self)</code></b></font> 读取指定类型的可观察模型。<font color="red"><b><code>@Environment</code></b></font> 不负责创建该模型。非可选模型未注入会导致运行时错误。[Environment 官方文档](https://developer.apple.com/documentation/swiftui/environment)。

**推荐：**登录会话、应用设置等确实被整个子树使用的依赖。小组件只要一个标题，就传标题；避免组件隐式依赖全局上下文。后代可覆盖注入，同类型模型通常取更近的环境，因此复杂依赖要注意可读性。

<a href="#ui-faq-15" style="color:red;font-weight:bold;">FAQ 15</a>

### 9.2、<span id="ui-9-2">D19：用户偏好和窗口恢复不是一回事</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct StorageDemo: View {
    @AppStorage("experience.largeText") private var largeText = false
    @SceneStorage("experience.draft") private var draft = ""

    var body: some View {
        Form {
            Toggle("使用更大文字", isOn: $largeText)
            TextField("当前窗口草稿", text: $draft)
            Text("预览文字")
                .font(largeText ? .title : .body)
        }
    }
}
```

**效果：**大字偏好通过 UserDefaults 保存；草稿作为当前 Scene 的轻量恢复状态交给系统管理。

| 包装器 / 存储 | 适合 | 不适合 |
| --- | --- | --- |
| <font color="red"><b><code>@State</code></b></font> | 页面临时状态 | 杀 App 后可靠恢复 |
| <font color="red"><b><code>@AppStorage</code></b></font> | 偏好开关、小型设置 | 密码、Token、业务数据库 |
| <font color="red"><b><code>@SceneStorage</code></b></font> | 每窗口选中项、轻量导航 / 草稿恢复 | 必须可靠保存的订单或长文档 |
| 文件 / 数据库 / SwiftData 等 | 业务数据持久化 | 用 UI 包装器代替完整一致性设计 |
| Keychain | 适合安全存储的凭据 | 把它当成普通列表缓存 |

SceneStorage 的保存时机由系统管理，不保证每次修改立刻落盘，Scene 被销毁也可能清除相关数据。**“草稿不能丢”是业务持久化需求，不能只靠 SceneStorage。**[AppStorage](https://developer.apple.com/documentation/swiftui/appstorage)、[SceneStorage](https://developer.apple.com/documentation/swiftui/scenestorage)。

<a href="#ui-faq-17" style="color:red;font-weight:bold;">FAQ 17</a>

### 9.3、<span id="ui-9-3">其他框架标记的职责</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 标记 | 负责什么 | 边界 |
| --- | --- | --- |
| <font color="red"><b><code>@ScaledMetric</code></b></font> | 数值随 Dynamic Type 缩放 | 自定义尺寸仍需验证大字号布局 |
| <font color="red"><b><code>@FetchRequest</code></b></font> / <font color="red"><b><code>@SectionedFetchRequest</code></b></font> | 观察 Core Data 查询结果 | 需要正确的托管对象上下文与查询配置 |
| <font color="red"><b><code>@Query</code></b></font> | 在 SwiftUI 中观察 SwiftData 查询 | iOS 17+；模型容器需正确注入 |
| <font color="red"><b><code>@Model</code></b></font> | 声明 SwiftData 持久化模型 | 属于宏，不等于普通属性包装器 |
| <font color="red"><b><code>@Attribute</code></b></font> / <font color="red"><b><code>@Relationship</code></b></font> / <font color="red"><b><code>@Transient</code></b></font> | 配置持久化字段、关系或忽略字段 | 按数据模型和迁移策略使用 |
| <font color="red"><b><code>@ObservationIgnored</code></b></font> | 排除 Observation 追踪的属性 | 不提供额外的线程保护 |

需要在视图中接收 `@Published` 的值时，可使用 `.onReceive(model.$count)`。只想显示最新值时，直接读取观察对象的属性即可。参见[模型观察](#ui-section-8)和[视图订阅](#quick-notice)。

## 十、<span id="ui-section-10">List、ForEach 与稳定身份</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<span id="ui-10-1">D20：List 的可编辑数据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct LearningItem: Identifiable {
    let id: Int
    var title: String
    var isDone: Bool
}

struct EditableListDemo: View {
    @State private var items = [
        LearningItem(id: 1, title: "学 State", isDone: false),
        LearningItem(id: 2, title: "学 Binding", isDone: false)
    ]

    var body: some View {
        List {
            ForEach($items) { $item in
                Toggle(item.title, isOn: $item.isDone)
            }
            .onDelete { offsets in
                items.remove(atOffsets: offsets)
            }
        }
    }
}
```

**效果：**可以勾选每行，左滑删除；删除前面的项目不会让后面的项目改成另一个身份。

`List` 是列表容器；`ForEach` 根据数据和 ID 生成重复的视图内容，它本身不负责滚动，也不是 Array 的 `.forEach`。

<font color="red"><b><code>ForEach($items) { $item in ... }</code></b></font> 是绑定集合写法：这里闭包中的 `item` 是值访问，`$item` 能继续形成属性绑定。不要把这个 `$item` 当成普通命名装饰。

<a href="#ui-faq-21" style="color:red;font-weight:bold;">FAQ 21</a>

### 10.2、<span id="ui-10-2">D21：LazyVStack 与 Lazy Grid 选型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct GridDemo: View {
    private let columns = [GridItem(.adaptive(minimum: 120), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(1...60, id: \.self) { index in
                    Text("知识卡片 \(index)")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue.opacity(0.1))
                }
            }
            .padding()
        }
    }
}
```

**效果：**宽度允许时自动放更多列；卡片内容按需构建。固定且不重排的整数范围可以用 <font color="red"><b><code>\.self</code></b></font>。

| 场景 | 优先选择 | 边界 |
| --- | --- | --- |
| 系统风格列表、分组、删除、选择 | `List` | 接受部分系统列表行为 |
| 长纵向自定义内容 | `ScrollView + LazyVStack` | 分页、滚动行为等要自己设计 |
| 很少且需立即布局的内容 | `VStack` / `HStack` | 不必为了“性能”全部 Lazy |
| 大量网格卡片 | `LazyVGrid` / `LazyHGrid` | 不等于完整 UICollectionView 能力 |
| 小型、跨行列对齐的表格 | `Grid` | 不以懒加载为主要目标 |
| 高复杂集合布局、成熟重型 Cell | UIKit 集合视图，按需混入 SwiftUI | 先测迁移收益 |

Lazy 表示延迟构建 / 按需工作，不表示屏幕外必定立刻释放，也不表示它不会预先计算部分内容，更不是自动网络分页。

LazyVGrid 按列排列并配合垂直滚动，LazyHGrid 按行排列并配合水平滚动；需要 UIKit 特有的集合布局或编辑行为时使用桥接。

<a href="#ui-faq-24" style="color:red;font-weight:bold;">FAQ 24</a>

### 10.3、<span id="ui-10-3">ID 要“同一项稳定，不同项唯一”</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**推荐：**服务器记录 ID；本地新增实体时生成一次并持久保留的 UUID；确实唯一且不变的值。

**不推荐：**每次读取都 `UUID()` 的计算属性；可能重名的标题；会删改重排列表中的下标；每次请求都给同一业务实体重新生成 UUID。

<font color="red"><b><code>id: \.self</code></b></font> 只适合值本身确实适合作身份的情况。字符串数组有两个“张三”时，名字就不是唯一 ID。

这关系到行状态、焦点、转场和增量更新，不只是消除编译错误。[Apple：Demystify SwiftUI，Identity 部分](https://developer.apple.com/videos/play/wwdc2021/10022/)。

<a href="#ui-faq-22" style="color:red;font-weight:bold;">FAQ 22</a> · <a href="#ui-faq-23" style="color:red;font-weight:bold;">FAQ 23</a>

### 10.4、<span id="ui-10-4">D22：有意重置身份，而不是滥用 id 刷新</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct IdentityResetDemo: View {
    @State private var session = 0

    var body: some View {
        VStack {
            CounterDemo()
                .id(session)
            Button("开始新的计数会话") {
                session += 1
            }
        }
    }
}
```

**效果：**子计数器先加几次，再点“开始新的计数会话”，它的本地 State 会重新建立。

**推荐：**明确开始全新编辑会话 / 重置子树。**不推荐：**数据不刷新时直接 `.id(UUID())`。那会不断换身份，丢状态、打断焦点和任务，问题可能只是观察方式选错。

条件分支移除视图也可能结束其身份。临时隐藏但要保留草稿时，优先把草稿提升到稳定父层；仅 `.opacity(0)` 不会自动禁用点击和无障碍访问，需要另行处理。

## 十一、<span id="ui-section-11">导航、弹窗、Tab：把跳转也看成状态</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 11.1、<span id="ui-11-1">D23：NavigationStack 路径里放数据，不放 VC</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

enum StudyRoute: Hashable {
    case detail(Int)
    case settings
}

struct NavigationDemo: View {
    @State private var path: [StudyRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            List {
                NavigationLink("第 7 条笔记", value: StudyRoute.detail(7))
                Button("打开设置") {
                    path.append(.settings)
                }
            }
            .navigationTitle("笔记")
            .navigationDestination(for: StudyRoute.self) { route in
                switch route {
                /// 按业务 ID 展示详情
                case .detail(let id):
                    VStack {
                        Text("笔记 ID：\(id)")
                        Button("返回根页") { path.removeAll() }
                    }
                /// 展示设置入口
                case .settings:
                    Text("设置页")
                }
            }
        }
    }
}
```

**效果：**Link 或按钮都能压栈；系统返回会更新路径；清空路径回根页。

`[StudyRoute]` 适合统一路由枚举。`NavigationPath` 适合需要异构 Hashable 元素的路径；有统一类型时，不必为了“高级”做类型擦除。[Apple：Understanding the navigation stack](https://developer.apple.com/documentation/swiftui/understanding-the-navigation-stack)。

**边界：**`navigationDestination` 注册放在 Stack 内稳定、可发现的层级，不要藏进 Lazy 行内部。深链恢复还要验证登录态、数据存在性和路径版本，不能直接信任外部 URL。

<a href="#ui-faq-25" style="color:red;font-weight:bold;">FAQ 25</a>

### 11.2、<span id="ui-11-2">D24：sheet(item:) 与 dismiss</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct SheetNote: Identifiable {
    let id: Int
    let title: String
}

struct NoteSheet: View {
    let note: SheetNote
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text(note.title)
            Button("关闭") { dismiss() }
        }
        .padding()
    }
}

struct SheetDemo: View {
    @State private var selected: SheetNote?

    var body: some View {
        Button("查看笔记") {
            selected = SheetNote(id: 7, title: "状态管理笔记")
        }
        .sheet(item: $selected) { note in
            NoteSheet(note: note)
        }
    }
}
```

**效果：**选择非 <font color="red"><b>nil</b></font> 的笔记即展示 Sheet，关闭后展示状态恢复。

有“选中哪个对象”时优先 `.sheet(item:)`，避免 `isPresented` 和 `selectedItem` 两份状态不一致；只有是否展示时，用 `.sheet(isPresented:)` 很自然。全屏模态需求使用 `.fullScreenCover`。

**重要边界：**`dismiss` 从被展示的子页面读取；如果从父页面读取后传下去，可能作用于错误的展示上下文。UIKit 承载场景也要区分由谁负责导航与关闭。

<a href="#ui-faq-26" style="color:red;font-weight:bold;">FAQ 26</a>

### 11.3、<span id="ui-11-3">D25：Alert / confirmationDialog</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct AlertDemo: View {
    @State private var showsAlert = false
    @State private var message = "草稿仍保留"

    var body: some View {
        VStack {
            Text(message)
            Button("删除草稿", role: .destructive) {
                showsAlert = true
            }
        }
        .alert("确认删除", isPresented: $showsAlert) {
            Button("删除", role: .destructive) { message = "草稿已删除" }
            Button("取消", role: .cancel) { }
        } message: {
            Text("这个教学操作只修改页面文字。")
        }
    }
}
```

**效果：**先确认，再改变页面状态，没有真实删除文件。

确认重要结果用 Alert；从拍照 / 相册等多个动作中选择可以评估 `confirmationDialog`；复杂表单不要硬塞 Alert。

### 11.4、<span id="ui-11-4">D26：每个 Tab 独立导航</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct TabsDemo: View {
    var body: some View {
        TabView {
            NavigationDemo()
                .tabItem { Text("笔记") }
            NavigationStack {
                StorageDemo()
                    .navigationTitle("偏好")
            }
            .tabItem { Text("设置") }
        }
    }
}
```

**效果：**两个业务标签，各自组织页面。

常见选法是每个 Tab 一条导航栈；需要独立恢复时，把每条 path 放进各自稳定拥有者。不应不加思考地再在外面包一层总 NavigationStack。iPad 多栏信息架构可以使用 `NavigationSplitView`，不是简单把所有设备都做成单列 push。

## 十二、<span id="ui-section-12">生命周期与事件回调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 12.1、<span id="ui-12-1">D27：观察出现、消失、状态变化与 Scene</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct LifecycleDemo: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var count = 0

    var body: some View {
        Button("计数：\(count)") { count += 1 }
            .onAppear { print("当前内容出现") }
            .onDisappear { print("当前内容消失") }
            .onChange(of: count) { oldValue, newValue in
                print("从 \(oldValue) 改成 \(newValue)")
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background {
                    print("当前 Scene 进入后台")
                }
            }
    }
}
```

**效果：**点击、页面出现 / 消失、当前 Scene 阶段变化时打印相应信息；观察输出即可，不要求固定次数。

| 放哪里 | 应该做什么 | 不应该假设什么 |
| --- | --- | --- |
| View <font color="red"><b><code>init</code></b></font> | 保存输入，做轻量初始化 | 不保证页面只调用一次 |
| `body` | 根据输入组合界面 | 不执行请求、写文件、反向改状态 |
| `.onAppear` | 出现时轻量事件 | 不是只执行一次的 viewDidLoad |
| `.onDisappear` | 离开当前呈现时的相关处理 | 不等于进程退出 / 对象 <font color="red"><b>deinit</b></font> |
| `.task` | 关联该视图呈现的异步工作 | 不保证 App 生命周期只运行一次 |
| `.task(id:)` | 输入身份变化，取消并重启相关工作 | 取消不是强制中断所有底层操作 |
| `.onChange` | 某个可比较值变化后的副作用 | 不是每次属性 setter 的逐次事件日志 |
| `scenePhase` | 当前作用域的 Scene 活跃 / 后台状态 | 不假设 App 永远只有一个窗口 |

`onChange` 是观察变化后的副作用入口，不是“为了让 Text 更新必须调用”的方法。双参数和零参数新重载需要 iOS 17；旧项目的单参数重载不要不看版本直接替换。[onChange 官方文档](https://developer.apple.com/documentation/swiftui/view/onchange(of:initial:_:)-8wgw9)。

<a href="#ui-faq-27" style="color:red;font-weight:bold;">FAQ 27</a>

### 12.2、<span id="ui-12-2">限定加载次数与生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先规定加载次数的归属：当前视图身份、路由会话、账号、缓存有效期或进程。把去重状态放在对应生命周期的拥有者中。

<font color="red"><b><code>@State private var hasLoaded</code></b></font> 只能表达当前身份范围的门禁，不能承诺整个 App 一次。通常让模型 / 数据服务根据状态、缓存有效期和请求 ID 决定是否加载；失败后能重试、取消后能再进，也应有明确规则。

## 十三、<span id="ui-section-13">异步加载：任务归属与旧结果保护</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 13.1、<span id="ui-13-1">D28：搜索、防抖、取消和旧结果保护</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import Foundation

struct SearchDemo: View {
    private enum Phase {
        case idle
        case loading
        case loaded([String])
        case failed(String)
    }

    @State private var query = ""
    @State private var phase: Phase = .idle

    var body: some View {
        NavigationStack {
            Group {
                switch phase {
                /// 没有查询词时提示输入
                case .idle:
                    Text("请输入要搜索的技术")
                /// 请求正在进行
                case .loading:
                    ProgressView("搜索中")
                /// 区分空结果和有数据
                case .loaded(let names):
                    if names.isEmpty {
                        Text("没有匹配结果")
                    } else {
                        List(names, id: \.self) { Text($0) }
                    }
                /// 展示可理解的失败状态
                case .failed(let message):
                    Text(message)
                }
            }
            .navigationTitle("技术搜索")
        }
        .searchable(text: $query)
        .task(id: query) {
            await search(query)
        }
    }

    private func search(_ requestedQuery: String) async {
        let term = requestedQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            phase = .idle
            return
        }
        phase = .loading
        do {
            try await Task.sleep(for: .milliseconds(300))
            let names = try await mockSearch(term)
            try Task.checkCancellation()
            guard query == requestedQuery else { return }
            phase = .loaded(names)
        } catch is CancellationError {
            // 输入变化或页面离开，不给用户弹“请求失败”。
        } catch {
            guard !Task.isCancelled, query == requestedQuery else { return }
            phase = .failed("搜索失败，请修改关键词重试")
        }
    }

    private func mockSearch(_ term: String) async throws -> [String] {
        try await Task.sleep(for: .milliseconds(250))
        return ["Swift", "SwiftUI", "UIKit", "Objective-C"]
            .filter { $0.localizedCaseInsensitiveContains(term) }
    }
}
```

**效果：**快速输入 `s`、`sw`、`swift` 时，先等待 300 毫秒；输入再变就取消旧任务。命中词显示列表，没命中显示空态。这里是本地模拟请求，不连接外部服务；失败分支供接入真实服务后使用。

这里有四层责任：

1、`.task(id: query)` 把任务关联到查询词和当前视图呈现。

2、<font color="red"><b><code>Task.sleep</code></b></font> 实现防抖等待，并能响应取消。

3、<font color="red"><b><code>Task.checkCancellation()</code></b></font> 在提交结果前再次检查取消。

4、校验当前 query，避免旧词结果覆盖新词。

**边界：**若同一个词允许并行刷新 / 重试，仅校验词不够，要增加递增请求序号或唯一 request ID；只有当前请求能提交结果和清理 loading。不要让旧请求的 <font color="red"><b><code>defer</code></b></font> 把新请求的 loading 关掉。

任务挂在稳定的外层 NavigationStack 上，不挂到 loading / loaded 切换时会被替换的分支上；否则分支变化本身可能打断任务生命周期。

SwiftUI 可以在视图消失后取消关联任务，ID 变化时取消并重建；取消是协作式信号，网络封装、回调桥接和计算循环必须配合，不是强杀线程。[task(id:) 官方文档](https://developer.apple.com/documentation/swiftui/view/task(id:name:priority:file:line:_:))。

<a href="#ui-faq-28" style="color:red;font-weight:bold;">FAQ 28</a> · <a href="#ui-faq-29" style="color:red;font-weight:bold;">FAQ 29</a>

### 13.2、<span id="ui-13-2">D29：下拉刷新要等待真正的工作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct RefreshDemo: View {
    @State private var version = 0

    var body: some View {
        List {
            Text("已刷新 \(version) 次")
        }
        .refreshable {
            do {
                try await Task.sleep(for: .milliseconds(500))
                try Task.checkCancellation()
                version += 1
            } catch {
                // 此 Demo 只有可取消等待，不伪装成网络错误。
            }
        }
    }
}
```

**效果：**下拉后等待半秒，再增加版本号。

不要在 `.refreshable` 里面只启动一个不等待的 <font color="red"><b><code>Task { ... }</code></b></font> 然后立即返回，那样刷新指示和真实工作生命周期脱节。直接 <font color="red"><b><code>await model.reload()</code></b></font> 更清楚。

<a href="#ui-faq-32" style="color:red;font-weight:bold;">FAQ 32</a>

### 13.3、<span id="ui-13-3">D30：网络服务与页面边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import Foundation

struct RemoteNote: Decodable, Sendable {
    let id: Int
    let title: String
}

actor NotesAPI {
    func fetch(from url: URL) async throws -> [RemoteNote] {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let response = response as? HTTPURLResponse,
              (200..<300).contains(response.statusCode) else {
            throw URLError(.badServerResponse)
        }
        try Task.checkCancellation()
        return try JSONDecoder().decode([RemoteNote].self, from: data)
    }
}
```

**这是服务片段，不会自己发请求。**调用方传入真实接口 URL，并由页面 / 模型 <font color="red"><b><code>try await</code></b></font>。假定响应结构是 `[{"id":1,"title":"笔记"}]`；真实 API 如有外层 code/data，必须按真实结构建模。

这里用普通 <font color="red"><b>actor</b></font> 让服务有独立隔离域，可在该域内处理解码；它不等于专用后台线程。没有共享可变状态的轻量服务也可以用 <font color="red"><b>struct</b></font> / 普通函数，**不是所有网络 Service 都必须 <font color="red"><b>actor</b></font>**。

生产还需：认证与脱敏、超时、错误分类、取消转发、缓存、请求去重、幂等性、分页及测试。大数据解码即使不在 Main Actor，也要考虑是否长时间占住并发执行资源。

### 13.4、<span id="ui-13-4"><font color="red"><b>MainActor</b></font>、<font color="red"><b>Task</b></font>、<font color="red"><b>async</b></font> 的正确边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- <font color="red"><b><code>async</code></b></font> 表示可以挂起，不承诺开新线程。
- <font color="red"><b><code>Task {}</code></b></font> 是任务，不是 GCD 后台队列的别名；会受创建处 <font color="red"><b>actor</b></font> 上下文影响。
- <font color="red"><b><code>@MainActor</code></b></font> 适合 UI 状态模型；在其方法里做大量同步排序 / 解码照样可能卡 UI。
- 在 Main Actor 上 <font color="red"><b><code>await</code></b></font> 真正异步网络，并不等于主线程原地等待网络。
- <font color="red"><b><code>Task.detached</code></b></font> 不继承普通 <font color="red"><b>Task</b></font> 的 <font color="red"><b>actor</b></font> 上下文等语义，且取消和生命周期需显式管理，不能作为通用的性能修复手段。
- `.task` 里再套一个 <font color="red"><b><code>Task {}</code></b></font> 会另起非结构化任务；外层取消不保证这个内层任务自动跟着取消。
- 上传、后台下载等必须跨页面存活的工作，应由服务 / 任务管理器拥有，不归短命页面任务拥有。

先确定隔离归属和任务拥有者，再选择调度方式；异步声明不能替代取消、去重和旧结果校验。

<a href="#ui-faq-30" style="color:red;font-weight:bold;">FAQ 30</a>

## 十四、<span id="ui-section-14">表单、焦点和“编辑后取消”</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 14.1、<span id="ui-14-1">D31：FocusState 代替到处找 firstResponder</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct LoginFormDemo: View {
    private enum Field: Hashable { case account, password }
    @State private var account = ""
    @State private var password = ""
    @State private var result = ""
    @FocusState private var focusedField: Field?

    var body: some View {
        Form {
            TextField("账号", text: $account)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: .account)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }

            SecureField("密码", text: $password)
                .focused($focusedField, equals: .password)
                .submitLabel(.done)
                .onSubmit { submit() }

            Button("登录演示", action: submit)
                .disabled(account.isEmpty || password.isEmpty)
            Text(result)
        }
    }

    private func submit() {
        guard !account.isEmpty, !password.isEmpty else { return }
        focusedField = nil
        result = "校验通过，尚未调用真实登录接口"
    }
}
```

**效果：**账号键盘“下一项”进入密码框，提交后收起焦点并展示结果。代码不会打印或保存密码。

FocusState 的 `$focusedField` 是焦点专用绑定，不是普通 `Binding<Field?>`。同一个焦点枚举值不要同时分配给多个输入框；需要多个字段时用可选枚举，比多个 Bool 更清楚。[FocusState 官方文档](https://developer.apple.com/documentation/swiftui/focusstate)。

禁用按钮不是完整校验：快捷键、键盘提交和其它调用入口仍需在提交方法里验证；网络请求进行中还要防重复提交。

<a href="#ui-faq-33" style="color:red;font-weight:bold;">FAQ 33</a>

### 14.2、<span id="ui-14-2">D32：保存时提交，取消不污染正式数据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct DraftEditor: View {
    @State private var draft: String
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    init(initialName: String, onSave: @escaping (String) -> Void) {
        _draft = State(initialValue: initialName)
        self.onSave = onSave
    }

    var body: some View {
        Form {
            TextField("新名字", text: $draft)
            Button("保存") {
                onSave(draft)
                dismiss()
            }
            Button("取消", role: .cancel) { dismiss() }
        }
    }
}

struct DraftDemo: View {
    @State private var name = "小林"
    @State private var isEditing = false

    var body: some View {
        VStack {
            Text(name)
            Button("编辑名字") { isEditing = true }
        }
        .sheet(isPresented: $isEditing) {
            DraftEditor(initialName: name) { name = $0 }
        }
    }
}
```

**效果：**改名字后取消，父页面仍是原名字；保存才回写。

<font color="red"><b><code>@escaping</code></b></font> 表示回调要保存下来，之后用户点击时再执行。这里是本地同步保存；真实远程保存应等待成功再关闭，失败保留草稿并提供重试。

**边界：**直接把正式模型的字段 Binding 给输入框，就意味着输入过程中已经修改正式数据，关闭 Sheet 不会自动回滚。取消语义应通过草稿 / 事务明确实现。

## 十五、<span id="ui-section-15">动画与手势：动画描述变化，状态仍然是真值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 15.1、<span id="ui-15-1">D33：withAnimation 与 transition</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct ExpandDemo: View {
    @State private var expanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(expanded ? "收起详情" : "展开详情") {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    expanded.toggle()
                }
            }
            if expanded {
                Text("这里是展开后才加入层级的详情。")
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding()
    }
}
```

**效果：**点击展开 / 收起时，内容插入或移除有过渡；启用“减弱动态效果”时取消这段动画。

`withAnimation` 为这次状态修改建立动画上下文；`transition` 说明视图进入 / 离开层级的表现。只写 transition、不触发动画事务，不等于一定会看到动画。

<a href="#ui-faq-34" style="color:red;font-weight:bold;">FAQ 34</a>

### 15.2、<span id="ui-15-2">D34：animation(value:) 与 GestureState</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct DragDemo: View {
    @GestureState private var translation: CGSize = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text("拖动我，松手回原位")
            .padding(24)
            .background(.blue.opacity(0.15))
            .offset(translation)
            .gesture(
                DragGesture().updating($translation) { value, state, _ in
                    state = value.translation
                }
            )
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: translation)
    }
}
```

**效果：**拖动文字卡片，手势结束后临时位移重置。这是解释 API 的短例，给位移加动画也可能产生跟手滞后；追求直接跟手时不对每次拖动采样做插值，只为最终吸附 / 回弹设计动画事务。

| 需求 | 选择 |
| --- | --- |
| 这次事件引起的一组变化一起动画 | `withAnimation` |
| 视图在某个值变化时应用动画 | `.animation(_:value:)` |
| 内容插入 / 删除时的进入退出表现 | `.transition` |
| 持续的业务位置 / 缩放 | <font color="red"><b><code>@State</code></b></font> 保存最终状态 |
| 手势期间临时位移 / 按压状态 | <font color="red"><b><code>@GestureState</code></b></font>，结束自动复位 |

`animation(value:)` 的 value 是触发比较依据，不代表该次更新中只有这个属性能被动画；同一作用范围和事务里的其它可动画变化也可能被带上。范围尽量缩小。[Animation 官方文档](https://developer.apple.com/documentation/swiftui/animation)。

普通可点击动作优先 Button，保留可访问性、焦点和系统交互语义；不要为了处理点击把所有 Button 换成 Text + onTapGesture。复杂拖动与 ScrollView 手势竞争时，再考虑 `simultaneousGesture` / `highPriorityGesture`，并做真机验证。

<a href="#ui-faq-35" style="color:red;font-weight:bold;">FAQ 35</a>

## 十六、<span id="ui-section-16">组件和架构：SwiftUI 不强制 MVVM</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 16.1、<span id="ui-16-1">D35：泛型容器和 ViewBuilder</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct StudyCard<Content: View>: View {
    let title: String
    private let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline)
            content
        }
        .noteCard()
    }
}

struct CompositionDemo: View {
    var body: some View {
        StudyCard(title: "今天的学习计划") {
            Text("先学状态归属")
            Text("再学导航和请求")
        }
    }
}
```

**效果：**不同内容可以复用同一张卡片外壳。依赖 D06 的 `.noteCard()`。

`Content: View` 表示内容类型由调用方决定；初始化器立即执行构建闭包并保存结果，所以这里不需要 <font color="red"><b><code>@escaping</code></b></font>。如果改为保存闭包留到以后执行，就要重新考虑逃逸与捕获语义。

### 16.2、<span id="ui-16-2">业务层职责划分</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 层 | 负责 | 不应该负责 |
| --- | --- | --- |
| View | 展示、绑定、上报意图 | Token 刷新、SQL、复杂请求重试 |
| 页面模型 / ViewModel | 页面状态、用例编排、校验 | 持有一堆 SwiftUI Text 实例 |
| Service / Repository | 请求、缓存、持久化与领域规则 | 决定页面字体和内边距 |
| 导航拥有者 | 路径和展示状态 | 同时承担所有业务的全局单例 |

小计数器没有必要再造 ViewModel；跨页面状态、复杂异步、多个错误分支、独立测试需求出现后再拆。**MVVM 是组织方式，Observation 是观察机制，SwiftUI 是 UI 框架，三者不是同一个层级。**

<a href="#ui-faq-36" style="color:red;font-weight:bold;">FAQ 36</a> · <a href="#ui-faq-42" style="color:red;font-weight:bold;">FAQ 42</a>

### 16.3、<span id="ui-16-3">避免 Bool 状态爆炸</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果同一请求同时用 `isLoading`、`hasError`、`isEmpty`、`isSuccess`，容易出现“加载中又成功又失败”的矛盾组合。互斥阶段用 <font color="red"><b>enum</b></font>；可以同时发生的独立状态，例如“数据已展示”和“正在后台刷新”，则可以分开建模。

也不要反过来把完全无关的弹窗、焦点、网络和登录都塞进一个几十种 <font color="red"><b>case</b></font> 的总枚举。建模边界看业务不变量，不看关键字偏好。

## 十七、<span id="ui-section-17">UIKit 与 SwiftUI 互操作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 17.1、<span id="ui-17-1">嵌入方向与系统版本分开处理</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 谁装谁 | API | 用途 |
| --- | --- | --- |
| UIKit 装 SwiftUI 页面 | `UIHostingController` | 原有导航里 push / present 新页面 |
| UIKit Cell 装 SwiftUI 内容 | `UIHostingConfiguration`，iOS 16+ | 保留列表体系，只替换 Cell 内容 |
| SwiftUI 装 UIView | `UIViewRepresentable` | 文本编辑器、已有自定义视图等 |
| SwiftUI 装 UIViewController | `UIViewControllerRepresentable` | 已有控制器 / 系统控制器集成 |

这些 API 解决的是 UI 框架互操作。能嵌套，并不代表高版本 API 自动获得低版本兼容能力。

<a href="#ui-faq-37" style="color:red;font-weight:bold;">FAQ 37</a>

### 17.2、<span id="ui-17-2">D36：现有导航栈 push 一个 SwiftUI 页面</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import UIKit

@MainActor
func pushCounter(from navigationController: UINavigationController) {
    let host = UIHostingController(rootView: CounterDemo())
    host.title = "SwiftUI 计数器"
    navigationController.pushViewController(host, animated: true)
}
```

**这是 UIKit 调用片段。**从旧页面按钮事件中传入当前 navigationController；效果是原生导航栈进入 SwiftUI 计数器。

此时导航由 UIKit 管理，CounterDemo 内不再套 NavigationStack。不要出现两套返回栏、两个路径拥有者互相争抢返回行为。[UIHostingController 官方文档](https://developer.apple.com/documentation/swiftui/uihostingcontroller)。

局部嵌入时还必须完成控制器 containment：`addChild(host)` → 加入 host.view 并布局 → `host.didMove(toParent:)`；移除时对应 <font color="red"><b><code>willMove(toParent: nil)</code></b></font> → 移除 view → `removeFromParent()`。**只把 host.view 加进父视图，而不建立父子控制器关系是不完整的。**外层约束可继续使用既有 [**SnapKit**](https://github.com/SnapKit/SnapKit) 体系，SwiftUI 内部仍使用自己的布局方式。

### 17.3、<span id="ui-17-3">D37：UIKit Cell 用 SwiftUI 描述内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import UIKit

@MainActor
func configureStudyCell(_ cell: UITableViewCell, title: String, subtitle: String) {
    cell.contentConfiguration = UIHostingConfiguration {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(subtitle).foregroundStyle(.secondary)
        }
    }
}
```

**效果：**保留原有 UITableView 数据源和复用策略，Cell 内容由 SwiftUI 描述。调用方在配置已复用 Cell 时传入本次数据。

**推荐：**旧列表稳定，只想渐进尝试新内容。行级重要业务状态仍放模型，不能依赖 Cell 内容中的本地 State 恰好长期存活。[UIHostingConfiguration 官方文档](https://developer.apple.com/documentation/swiftui/uihostingconfiguration)。

### 17.4、<span id="ui-17-4">D38：SwiftUI 包一个 UIKit 开关，完整打通双向同步</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import UIKit

struct UIKitSwitch: UIViewRepresentable {
    @Binding var isOn: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isOn: $isOn)
    }

    func makeUIView(context: Context) -> UISwitch {
        let control = UISwitch()
        control.addTarget(context.coordinator,
                          action: #selector(Coordinator.changed(_:)),
                          for: .valueChanged)
        return control
    }

    func updateUIView(_ uiView: UISwitch, context: Context) {
        context.coordinator.isOn = $isOn
        if uiView.isOn != isOn {
            uiView.setOn(isOn, animated: false)
        }
    }

    static func dismantleUIView(_ uiView: UISwitch, coordinator: Coordinator) {
        uiView.removeTarget(coordinator,
                            action: #selector(Coordinator.changed(_:)),
                            for: .valueChanged)
    }

    @MainActor
    final class Coordinator: NSObject {
        var isOn: Binding<Bool>

        init(isOn: Binding<Bool>) {
            self.isOn = isOn
        }

        @objc func changed(_ sender: UISwitch) {
            isOn.wrappedValue = sender.isOn
        }
    }
}

struct UIKitSwitchDemo: View {
    @State private var enabled = false

    var body: some View {
        VStack {
            Text(enabled ? "已开启" : "已关闭")
            UIKitSwitch(isOn: $enabled)
            Button("从 SwiftUI 切换") { enabled.toggle() }
        }
        .padding()
    }
}
```

**效果：**点 UIKit 开关更新 SwiftUI 文案；点 SwiftUI 按钮反向更新开关。

| 方法 / 对象 | 责任 |
| --- | --- |
| `makeUIView` | 创建并配置 UIKit 视图，绑定事件 |
| `updateUIView` | 将最新 SwiftUI 输入同步到现存 UIKit 视图 |
| `Coordinator` | 作为引用类型承接代理 / Target-Action，向 SwiftUI 回传事件 |
| `dismantleUIView` | 拆卸监听或自有资源 |

`makeUIView` 不是全局只运行一次；它对应框架管理的这次实例生命周期。`updateUIView` 可反复执行，不能在里面反复创建控件或注册同一个监听。刷新 Coordinator 持有的 Binding，是为了不让它长期使用旧的输入通道。

程序同步值时应避免触发同一事件回写循环。上例的 `setOn` 不会自动发送 `.valueChanged`；换成其它控件要检查它的实际事件语义，必要时比较值 / 增加同步保护。

不要在 `updateUIView` 同步反向修改 SwiftUI 状态来“纠正页面”，也不要自行设置被 Representable 托管根视图的 frame / bounds 去抢布局。需要自适应尺寸时，评估 intrinsicContentSize 或 iOS 16+ `sizeThatFits` 桥接。[UIViewRepresentable 官方文档](https://developer.apple.com/documentation/swiftui/uiviewrepresentable)。

<a href="#ui-faq-38" style="color:red;font-weight:bold;">FAQ 38</a> · <a href="#ui-faq-39" style="color:red;font-weight:bold;">FAQ 39</a>

### 17.5、<span id="ui-17-5">D39：包装现有控制器</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import UIKit

struct ExistingControllerHost: UIViewControllerRepresentable {
    let makeController: @MainActor () -> UIViewController

    func makeUIViewController(context: Context) -> UIViewController {
        makeController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // 此教学壳没有可变输入；真实页面应在这里同步新的配置。
    }
}
```

**这是桥接壳片段。**使用时传入构造现有控制器的闭包。控制器创建 / 更新 / 拆卸与代理桥接的分工，和 UIViewRepresentable 一样。若某次输入改变意味着换一个完全不同的控制器，不能指望创建闭包每次更新都重新执行，需要明确身份或改为更新现存控制器。

### 17.6、<span id="ui-17-6">D40：向 Objective-C 暴露控制器入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import UIKit

@MainActor
@objc final class ExperiencePageFactory: NSObject {
    @objc static func makeCounterPage() -> UIViewController {
        UIHostingController(rootView: CounterDemo())
    }
}
```

Swift 工厂对外返回 `UIViewController`，OC 侧导入当前 target 自动生成的 `ProductModuleName-Swift.h`，再调用 `makeCounterPage` 并 push / present。实际头文件名以 target 的 Product Module Name 为准。

**边界：**OC 看不到 <font color="red"><b><code>some View</code></b></font>、Swift <font color="red"><b>struct</b></font> 和这类泛型 SwiftUI 接口；不要尝试给 View <font color="red"><b>struct</b></font> 直接加 <font color="red"><b><code>@objc</code></b></font>。此工厂只隐藏语言桥接细节，不会把 SwiftUI 运行时要求变低。

### 17.7、<span id="ui-17-7">渐进迁移与验收范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先选独立、依赖少的设置页 / 详情页，用 Hosting 接到现有导航；再选一个 Cell 内容试 UIHostingConfiguration；重型编辑器、复杂第三方地图、已有稳定集合布局继续用 UIKit。

验收边界包括：数据由谁拥有、返回谁负责、退出后任务是否取消、主题与字体是否一致、键盘和侧滑返回是否冲突、旧 OC 调用入口是否稳定。**技术新旧不是迁移收益的替代指标。**

<a href="#ui-faq-40" style="color:red;font-weight:bold;">FAQ 40</a>

## 十八、<span id="ui-section-18">性能、调试、无障碍与常见报错</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 18.1、<span id="ui-18-1">先定位工作量，再谈“刷新太多”</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`body` 应便宜、可重复求值。大数组筛选排序、图片解码、格式器反复创建、同步磁盘读写、网络副作用，都不适合塞在 body 里。

拆成子 View 有助于阅读和形成清楚的依赖边界，但“文件拆开了”不自动保证更新次数减少；模型共享范围和实际读取位置更重要。

排查顺序：重现操作 → 使用 [**Instruments**](https://developer.apple.com/tutorials/instruments) 找耗时 / 频繁更新 → 检查状态依赖和身份 → 检查布局与绘制 → 改动后重测。不要只凭 <font color="red"><b><code>init</code></b></font> 的 print 次数断言“整个界面都重建了”。[Apple：Demystify SwiftUI performance](https://developer.apple.com/videos/play/wwdc2023/10160/)、[Optimize SwiftUI performance with Instruments](https://developer.apple.com/videos/play/wwdc2025/306/)。

<a href="#ui-faq-41" style="color:red;font-weight:bold;">FAQ 41</a>

### 18.2、<span id="ui-18-2">常见问题速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 现象 / 报错 | 先检查 | 不要先做 |
| --- | --- | --- |
| 改了数据却不刷新 | 检查模型是否接入匹配的观察体系 | `.id(UUID())` 强制换身份 |
| 回来后状态丢了 | 检查视图分支、稳定 ID 与状态拥有者生命周期 | 到处改成全局单例 |
| 输入框光标 / 焦点乱跳 | ID 是否变化，绑定是否回写同一值，UIKit 同步是否重设文本 | 每次刷新重新创建 UITextField |
| `Type '()' cannot conform to 'View'` | 是否把赋值、print 等 Void 表达式放进构建器 | 给副作用套 AnyView |
| <font color="red"><b><code>Cannot assign to property: &#39;self&#39; is immutable</code></b></font> | 是否在 View 中直接修改普通值属性 | 把 View 改成 <font color="red"><b>class</b></font> 碰运气 |
| 缺少环境模型 | Root、Sheet、Preview、测试是否注入了同一种类型 | 无条件强制解包 |
| 更新过程中修改状态警告 | body / updateUIView / 测量回调是否反向改状态 | 全部 asyncAfter 掩盖循环 |
| 编译器无法及时类型检查表达式 | 表达式太复杂或某个参数类型错 | 立刻认定编译器性能差 |
| 输入或搜索结果回退 | 旧请求覆盖新请求，取消未传递 | 只加主线程派发 |
| 导航栏出现两层 | UIKit 导航和 NavigationStack 是否重复拥有 | 分别隐藏两边所有导航栏 |
| 快速滚动卡顿 | 大图解码、body 重活、布局测量、ID、更新频率 | 认为 List 必然比 UIKit 快 |
| 按钮变透明后仍可点 | opacity 没有关闭命中 | 只把文字颜色设透明 |

### 18.3、<span id="ui-18-3">D41：无障碍与大字号</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI

struct AccessibilityDemo: View {
    @State private var count = 0

    var body: some View {
        Button {
            count += 1
        } label: {
            Text("加一：\(count)")
                .font(.headline)
                .padding(12)
                .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel("增加计数")
        .accessibilityValue("当前 \(count)")
        .accessibilityHint("每次增加一")
    }
}
```

**效果：**正常显示可点按钮，辅助功能能读出动作、当前值和提示。

语义字体如 `.body` / `.headline` 支持系统字体缩放；不要为了对齐固定高度截掉大字。验证深浅色、大号文字、横屏、窄容器、VoiceOver、减少动态效果，以及不只靠颜色表达状态。某些 Text 已有足够可读语义，不必给所有控件重复添加相同 label。

### 18.4、<span id="ui-18-4">预览与测试的验证范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Preview 适合快速检查排版和多种状态；它不是 UI 测试，也不证明导航、权限、输入法或异步取消流程正确。预览需要明确注入模型，网络用可控假数据。

模型单元测试验证输入到状态的规则；集成测试验证请求和错误处理；UI 测试验证用户操作；真机检查键盘、滚动、性能和系统交互。模型与服务分层的收益之一，就是可以不启动 UI 也测清业务边界。

<a href="#ui-faq-43" style="color:red;font-weight:bold;">FAQ 43</a>

## 十九、<span id="todo-demo">综合示例：待办清单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 19.1、<span id="ui-19-1">D42：模型拥有业务规则，View 负责绑定</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import SwiftUI
import Observation
import Foundation

struct TodoEntry: Identifiable {
    let id: UUID
    var title: String
    var isDone: Bool

    init(title: String) {
        id = UUID()
        self.title = title
        isDone = false
    }
}

@MainActor
@Observable
final class TodoStore {
    var items: [TodoEntry] = []

    var remainingCount: Int {
        items.filter { !$0.isDone }.count
    }

    func add(_ input: String) {
        let title = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        items.append(TodoEntry(title: title))
    }

    func removeCompleted() {
        items.removeAll { $0.isDone }
    }
}

struct TodoDemo: View {
    @State private var store = TodoStore()
    @State private var draft = ""

    private var canAdd: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            List {
                Section("新增") {
                    TextField("输入一项学习任务", text: $draft)
                        .onSubmit { add() }
                    Button("添加", action: add)
                        .disabled(!canAdd)
                }
                Section("待办，剩余 \(store.remainingCount) 项") {
                    if store.items.isEmpty {
                        Text("还没有任务")
                            .foregroundStyle(.secondary)
                    }
                    ForEach($store.items) { $item in
                        Toggle(item.title, isOn: $item.isDone)
                    }
                    .onDelete { offsets in
                        store.items.remove(atOffsets: offsets)
                    }
                }
            }
            .navigationTitle("SwiftUI 学习清单")
            .toolbar {
                Button("清理已完成") { store.removeCompleted() }
                    .disabled(!store.items.contains { $0.isDone })
            }
        }
    }

    private func add() {
        guard canAdd else { return }
        store.add(draft)
        draft = ""
    }
}
```

**如何运行：**把 App 根视图换成 `TodoDemo()`。UUID 在实体创建时生成一次，之后 Toggle 修改或删除前一项不会重新生成它。

### 19.2、<span id="ui-19-2">示例中的数据流与约束</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1、`draft` 是当前页面未提交的输入，所以放 State。

2、`store` 是页面拥有的现代可观察模型，所以由 State 稳定保有；业务规则由 Store 处理。

3、`remainingCount` 从 items 推导，不再另外维护一个容易不同步的计数变量。

4、`$store.items` 将数组元素编辑接回同一真值，不复制出第二套待办列表。

5、`TodoEntry.id` 是稳定身份；修改 title / isDone 不更换 ID。

6、按钮禁用改善交互，方法内部 <font color="red"><b>guard</b></font> 维护业务边界，两者不能互相替代。

7、模型直接暴露 items 是教学简化；若每次修改都必须经过审计 / 远程保存，可改成私有写入 + `toggle(id:)`、`delete(id:)` 等意图方法，而不是让所有子视图任意 Binding 写入。

### 19.3、<span id="ui-19-3">手动验收清单与生产边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 操作 | 期望结果 |
| --- | --- |
| 输入纯空格 | 不新增 |
| 新增两个任务 | 显示两行，剩余 2 项 |
| 勾选第一项 | 剩余变为 1 项 |
| 删除第一项 | 第二项内容和状态仍对应原任务 |
| 清理已完成 | 只删除已勾选项 |
| 删除所有任务 | 出现空态 |
| 关闭并重新启动 App | 允许恢复为空，因为没有持久化 |

此示例未包含数据库、云同步、撤销、账号隔离与冲突处理。生产接入时逐项补齐，并分别验证持久化和异步错误状态。

## 二十、<span id="decision">日常开发选型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 20.1、<span id="ui-20-1">状态与通信选型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 我现在要做什么 | 首选 | 为什么 / 何时换方案 |
| --- | --- | --- |
| 当前页展开 / 收起、选中项 | <font color="red"><b><code>@State</code></b></font> | 页面暂态；跨页面则提升拥有者 |
| 子组件展示父数据 | 普通值参数 | 不需要写权限就不给 Binding |
| 子组件编辑父数据 | <font color="red"><b><code>@Binding</code></b></font> | 修改同一真值 |
| 子组件告诉父“用户点保存” | 闭包 | 上报意图，父层决定业务 |
| iOS 17+ 页面拥有模型 | <font color="red"><b><code>@State + @Observable</code></b></font> | 先确保新体系符合部署版本 |
| 子组件需要现代模型的属性绑定 | <font color="red"><b><code>@Bindable</code></b></font> | 不负责替父层创建长期模型 |
| 老模型由当前 View 创建 | <font color="red"><b><code>@StateObject</code></b></font> | 维护当前身份下对象存储 |
| 老模型由外部传入 | <font color="red"><b><code>@ObservedObject</code></b></font> | 订阅，外部负责生命周期 |
| 子树共享现代模型 | <font color="red"><b><code>@Environment(Model.self)</code></b></font> | 上游 `.environment(model)` |
| 子树共享旧模型 | <font color="red"><b><code>@EnvironmentObject</code></b></font> | 上游 `.environmentObject(model)` |
| 用户偏好 | <font color="red"><b><code>@AppStorage</code></b></font> | 小型 UserDefaults 值，不存凭据 |
| 窗口恢复 | <font color="red"><b><code>@SceneStorage</code></b></font> | 不保证业务数据可靠落盘 |
| 表单焦点 | <font color="red"><b><code>@FocusState</code></b></font> | 多字段选可选枚举 |
| 手势中的瞬时值 | <font color="red"><b><code>@GestureState</code></b></font> | 松手自动复位，最终值用 State |

### 20.2、<span id="ui-20-2">UI 与任务选型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 需求 | 首选 | 关键边界 |
| --- | --- | --- |
| 横排 / 竖排 / 简单叠层 | Stack | 不把 GeometryReader 当默认根 |
| 页底固定操作栏 | `safeAreaInset` | 不无意覆盖滚动内容 |
| 系统行为列表 | `List` | 身份仍需稳定 |
| 大量定制卡片 | ScrollView + Lazy 容器 | 分页和内存策略自己负责 |
| 普通层级导航 | `NavigationStack` | 路由数据化，单一导航拥有者 |
| iPad 多栏 | `NavigationSplitView` | 考虑紧凑宽度退化行为 |
| 编辑某个选中对象 | `.sheet(item:)` | 数据与是否展示合为一份状态 |
| 布尔展示状态 | `.sheet(isPresented:)` | 不为简单展示硬造模型 |
| 页面加载请求 | `.task` | 配合缓存 / 幂等门禁 |
| 搜索词变化重新加载 | `.task(id:)` | 防抖、取消、旧结果保护 |
| 下拉刷新 | `.refreshable` 内直接 <font color="red"><b>await</b></font> | 不另起不等待的任务 |
| 必须跨页面继续上传 | 服务层拥有任务 | 页面只订阅进度 |
| 简单轻量值变化副作用 | `.onChange` | 不执行长同步任务 |
| 老 App 新 SwiftUI 页面 | Hosting Controller | 不要求改 App 入口 |
| 老 Cell 新内容 | Hosting Configuration | iOS 16+，状态仍归模型 |
| SwiftUI 缺成熟控件能力 | Representable | 生命周期、回调和布局要桥接完整 |

## 二十一、<span id="ui-section-21">练习顺序与查阅索引</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 21.1、<span id="ui-21-1">练习顺序</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 先跑 D01、D04、D05：读懂 View、body、闭包和 modifier 顺序。

- 再跑 D07、D08、D09：摆布局；刻意在窄宽度、大字号和深色下看一遍。

- 跑 D11、D12、D14、D16：把 State / Binding / 闭包 / 两套模型观察体系区分清楚。

- 跑 D20、D22：体验列表稳定 ID 和主动换身份的差别。

- 跑 D23、D24、D28、D32：把路由、弹窗、请求和编辑草稿放回正确的生命周期。

- 从 UIKit 调用 D36，再跑 D38：做一次真正的双向混用。保留已有 UIKit 能力。

- 运行 D42，验证综合示例的数据流七点，再练习末尾 FAQ。

<a href="#ui-faq-44" style="color:red;font-weight:bold;">FAQ 44</a>

### 21.2、<span id="ui-21-2">主题索引</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 要查的主题 | 本文位置 |
| --- | --- |
| View 使用 <font color="red"><b>struct</b></font> 的原因 | <a href="#ui-2-3" style="color:red;font-weight:bold;">视图描述、身份与资源</a> |
| <font color="red"><b>some</b></font> View 与 ViewBuilder | <a href="#ui-3-3" style="color:red;font-weight:bold;">类型表达</a>、<a href="#ui-3-4" style="color:red;font-weight:bold;">分支构建</a> |
| SwiftUI App 入口 | <a href="#ui-3-2" style="color:red;font-weight:bold;">App、Scene、View</a> |
| Text、TextField、Button | <a href="#ui-3-1" style="color:red;font-weight:bold;">计数器</a>、<a href="#ui-3-5" style="color:red;font-weight:bold;">输入与闭包</a> |
| List、LazyVGrid、LazyHGrid | <a href="#ui-10-1" style="color:red;font-weight:bold;">列表</a>、<a href="#ui-10-2" style="color:red;font-weight:bold;">Lazy 容器</a> |
| 状态包装器、模型观察、持久化标记 | <a href="#ui-6-2" style="color:red;font-weight:bold;">State / Binding</a>、<a href="#ui-7-1" style="color:red;font-weight:bold;">Observation</a>、<a href="#ui-9-3" style="color:red;font-weight:bold;">其他标记</a> |
| UIHostingController 与 UIViewRepresentable | <a href="#ui-17-2" style="color:red;font-weight:bold;">Hosting</a>、<a href="#ui-17-4" style="color:red;font-weight:bold;">双向同步</a> |

### 21.3、<span id="ui-21-3">官方参考文档</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [SwiftUI](https://developer.apple.com/documentation/swiftui)　查视图、修饰符、数据流与导航。
- [UIKit](https://developer.apple.com/documentation/uikit)　查控制器、事件、布局与生命周期。
- [Swift 闭包](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/closures/)　查尾随闭包、逃逸和捕获。

### 21.4、<span id="ui-21-4">运行时自检</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 修改一项输入，分别试保存、取消、再次进入，确认回调次数与草稿归属。
- 切换语言、深色外观和动态字号，旋转 iPad 并缩窄窗口，观察标题、按钮和光标。
- 离开时检查任务取消和订阅释放。涉及系统服务、网络、通知与无障碍时，在对应环境实际操作。
- 单个 API 的可用版本不能代表整页最低系统，示例按 iOS 17 或更高版本运行。

## 二十二、<span id="faq">FAQ：面试问答</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 使用方式：先练熟每题的“期望回答”，再看追问。回答可以承认工程取舍，不要承诺“永远只刷新一处”“只调用一次”“用了 <font color="red"><b>actor</b></font> 就一定线程安全”。下列回答是可直接口述的参考表达，不是声称自己做过尚未实践的项目。

### 22.1、<span id="ui-faq-1">SwiftUI 和 UIKit 最大的区别是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**UIKit 常以持有 UI 对象并更新其属性为主要组织方式；SwiftUI 主要声明状态和界面的映射，状态变化后由框架协调更新。UIKit 对底层控件、生命周期和成熟复杂场景控制更直接；SwiftUI 在组合界面和状态驱动表达上更简洁。两者可以渐进混用，不需要互相替代到底。

**追问：UIKit 不能响应式吗？**

**答案：**可以使用绑定、<font color="red"><b>Combine</b></font> 等构建响应式层。这里比较的是框架主导模型，不是说 UIKit 只能手工逐句赋值。

<a href="#ui-2-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.2、<span id="ui-faq-2">为什么 SwiftUI View 通常用 <font color="red"><b>struct</b></font>？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**View 用于轻量描述界面，值语义适合组合和反复产生新描述；持久状态由框架按身份管理，不要求一个长期存活的 View 对象。选择 <font color="red"><b>struct</b></font> 的理由不是“它永远在栈上且一定更快”。

**追问：View 是 <font color="red"><b>struct</b></font>，所以不能存在引用类型吗？**

**答案：**可以持有模型引用，现代可观察模型也常用 <font color="red"><b>class</b></font>。View 描述和值模型的隔离 / 生命周期是不同问题。

<a href="#ui-2-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.3、<span id="ui-faq-3">body 是什么，能在里面请求网络吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**body 是描述当前界面的计算属性，可以反复求值，应保持便宜且无业务副作用。网络应放到关联任务或模型 / 服务层，由明确生命周期触发。

**追问：body 运行很多次就一定性能差吗？**

**答案：**不一定。要看每次计算成本、依赖传播、布局和绘制负担，用 Instruments 测，不只数 print。

<a href="#ui-3-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.4、<span id="ui-faq-4"><font color="red"><b>some</b></font> View 到底是什么意思？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**它是不透明返回类型：编译器知道一个确定的具体 View 类型，调用方不必知道长的组合类型名。它保留类型身份，不是任意协议对象容器。

**追问：为什么 <font color="red"><b>if</b></font> 两边一个 Text、一个 ProgressView 也能写？**

**答案：**在 ViewBuilder 中，分支被组合成确定的结果类型；不是 <font color="red"><b>some</b></font> 允许普通函数随意返回不同底层类型。

<a href="#ui-3-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.5、<span id="ui-faq-5">ViewBuilder 是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**它是结果构建器，把多条视图表达式和支持的控制流转换成组合结果，让我们用声明式语法写内容层级。它不是运行时把每一行 addSubview 一次的脚本。

**追问：为什么不能在 VStack 中直接写 count += 1？**

**答案：**那是修改状态的副作用，不是视图内容表达式；同时求值又改依赖会破坏更新流程，应放到按钮事件等动作中。

<a href="#ui-3-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.6、<span id="ui-faq-6"><font color="red"><b>some</b></font> View、<font color="red"><b>any</b></font> View、AnyView 的区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**<font color="red"><b>some</b></font> View 隐藏但保留确定类型；<font color="red"><b>any</b></font> View 是语言的协议存在类型；AnyView 是 SwiftUI 的类型擦除包装，本身是一个 View。普通页面优先 <font color="red"><b>some</b></font> 和泛型，确有运行时异构存储需求才考虑 AnyView。

**追问：AnyView 一定会卡顿吗？**

**答案：**不一定，但会隐藏静态类型信息，可能影响优化、身份推断和诊断。不能为了解决所有分支类型错误到处包 AnyView，应先改善结构并测量。

<a href="#ui-3-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.7、<span id="ui-faq-7">Modifier 是在修改原来的 View 吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**通常是在组合新的视图描述或行为，不是像 UIView 一样对同一个实例连续赋属性。因此 modifier 顺序会影响布局、绘制和环境作用范围。

**追问：padding 和 background 为什么不能随便交换？**

**答案：**先 padding，background 会覆盖包含留白的结果；先 background，再 padding，外层留白不属于之前的背景范围。

<a href="#ui-4-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.8、<span id="ui-faq-8">State 为什么不会随 View <font color="red"><b>struct</b></font> 重建就清零？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**State 的有效存储由 SwiftUI 关联到视图身份，不简单等于某次临时 <font color="red"><b>struct</b></font> 的普通字段。保持同一身份时可以保留，身份结束或改变时会重新建立。

**追问：父参数变了，<font color="red"><b>init</b></font> 里重新给 State 初值为什么没覆盖？**

**答案：**初始值不是持续同步命令。需要联动用 Binding 或明确同步逻辑；需要全新会话才按业务身份重置。

<a href="#ui-6-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.9、<span id="ui-faq-9">State 和 Binding 怎么选？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**State 表达当前拥有者的 UI 状态；Binding 表达对子树之外某个真值的读写通道。父拥有 State，子通过 Binding 修改同一份数据，避免双份状态同步。

**追问：Binding 会复制父数据吗？**

**答案：**不会另建一份权威存储，它封装读写访问。拿到当前值再另存到 State，才产生独立副本语义。

<a href="#ui-6-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.10、<span id="ui-faq-10">$name、_name、name 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**在 State 示例里，name 是包装后的值，$name 是 projectedValue，也就是 Binding；_name 是包装器存储，常在自定义初始化时使用。它们不是地址运算。

**追问：$model 在所有包装器里含义都相同吗？**

**答案：**不相同，投影类型由包装器定义。FocusState 的投影、<font color="red"><b>Combine</b></font> 的 Published Publisher 与 State 的 Binding 不能混用。

<a href="#ui-6-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.11、<span id="ui-faq-11">Observable 宏解决什么，不解决什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**它为模型生成变化观察支持，让 SwiftUI 根据读取的可观察属性建立依赖。它不提供数据库、网络、自动线程安全或请求去重；UI 模型的 <font color="red"><b>MainActor</b></font> 隔离和业务规则仍要单独设计。

**追问：是不是所有属性都要加 Published？**

**答案：**现代 Observation 模型通常不用 Published，Published 属于旧 ObservableObject / <font color="red"><b>Combine</b></font> 流程。

<a href="#ui-7-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.12、<span id="ui-faq-12">Bindable 和 Binding 的区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**Binding 是某个具体值的双向读写通道；Bindable 用于给现代可观察对象生成其可写属性的绑定，例如 `$model.name`。Bindable 不代替 State 管理自己创建模型的持久存储。

**追问：只显示现代模型的名字需要 Bindable 吗？**

**答案：**一般不需要，传入模型引用并在 body 里读取可观察属性即可；要给 TextField 形成绑定时才需要相应投影。

<a href="#ui-7-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.13、<span id="ui-faq-13">StateObject 与 ObservedObject 怎么选？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**旧式 ObservableObject 由当前 View 创建并负责生命周期时用 StateObject；外部传入已管理好的实例时用 ObservedObject。核心是所有权和稳定存储，不是“一个刷新、一个不刷新”。

**追问：ObservedObject 是弱引用吗？**

**答案：**不是。外部拥有是架构责任描述，不等于 ARC <font color="red"><b>weak</b></font>。

<a href="#ui-8-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.14、<span id="ui-faq-14">为什么不能把 ObservableObject 简单放进 State？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**本文基线的 State 可以管理引用值，但不会因此自动订阅旧对象内部 Published 的变化。旧对象用对应对象包装器；现代 Observable 则有另一套 SwiftUI Observation 集成。

**追问：普通 <font color="red"><b>class</b></font> 呢？**

**答案：**只改普通 <font color="red"><b>class</b></font> 内部字段不会凭空出现观察机制；必须让变化成为框架能观察的输入，或更换完整值 / 引用。

<a href="#ui-8-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.15、<span id="ui-faq-15">EnvironmentObject 和 Environment 是全局单例吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**不是。它们读取视图树作用域里的依赖，生命周期由创建者负责。旧对象通过 EnvironmentObject 注入读取，现代模型可以按类型使用 Environment；系统环境值也通过 Environment 读取。

**追问：为什么 Preview 崩了但 App 不崩？**

**答案：**预览可能没有走正式 Root 的注入。Preview、测试和独立展示入口都需要提供依赖。

<a href="#ui-9-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.16、<span id="ui-faq-16">闭包和 Binding 什么时候各用一个？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**持续编辑一个值用 Binding；保存、删除、重试等业务意图用闭包或模型方法。不能为了传一次点击事件把整个父模型都开放给子组件任意改。

**追问：如何支持取消编辑？**

**答案：**编辑本地草稿，保存时提交，取消时丢弃。直接绑定正式数据后 dismiss 不会自动撤销已发生的修改。

<a href="#ui-6-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.17、<span id="ui-faq-17">AppStorage 和 SceneStorage 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**AppStorage 连接 UserDefaults，适合应用偏好；SceneStorage 管理每个 Scene 的轻量恢复状态。二者都不是完整业务数据库，也不适合存敏感凭据。

**追问：SceneStorage 能保证草稿绝不丢吗？**

**答案：**不能，保存时机和 Scene 生命周期由系统控制。重要草稿要建立明确持久化机制。

<a href="#ui-9-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.18、<span id="ui-faq-18">SwiftUI 布局和 Auto Layout 有什么不同？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**SwiftUI 主要通过父层提出尺寸、子层选择尺寸、父层安排位置来协商布局；Auto Layout 主要求解约束关系。不能把每个 frame modifier 当成一条 NSLayoutConstraint。

**追问：maxWidth: .infinity 就是屏幕宽度吗？**

**答案：**不是，它表示在父层允许的范围内扩展；在 Sheet、SplitView 或卡片内部，它面对的是该容器的空间。

<a href="#ui-5-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.19、<span id="ui-faq-19">offset、padding、frame 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**padding 为布局加入边距；frame 包裹并约束布局尺寸；offset 改变呈现位置但不让兄弟按偏移后的结果重新腾出空间。排版优先用布局关系，偏移用于明确的视觉位移。

**追问：frame 会自动裁剪越界内容吗？**

**答案：**不会保证，需要明确 clipped 或 clipShape，绘制范围与布局范围不能混为一谈。

<a href="#ui-5-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.20、<span id="ui-faq-20">GeometryReader 为什么经常把布局撑满？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**它本身是参与布局的容器，倾向使用父层提供的空间，不是没有尺寸影响的测量函数。只有需要几何信息时才用，并在滚动等环境中明确自身尺寸。

**追问：简单两列要用它吗？**

**答案：**通常不需要，HStack / Grid / LazyVGrid 更直接。复杂自定义测量和摆放才进一步考虑 Layout。

<a href="#ui-5-5" style="color:red;font-weight:bold;">返回知识点</a>

### 22.21、<span id="ui-faq-21">List 和 ForEach 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**List 是提供列表布局和平台行为的容器；ForEach 根据数据与身份生成重复内容，可以放进 List、Stack 或 Grid。ForEach 本身不提供滚动。

**追问：能用 Array.forEach 返回视图吗？**

**答案：**Array.forEach 是执行副作用并返回 Void 的方法，不是 SwiftUI 的数据驱动内容生成器。

<a href="#ui-10-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.22、<span id="ui-faq-22">为什么列表不能随便用数组下标当 ID？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**插入、删除或重排后，下标指向的业务实体会改变，框架可能把旧行状态关联到新实体。列表需要同一实体稳定、不同实体唯一的 ID。

**追问：UUID 是否一定错？**

**答案：**实体创建时生成一次并保存没有问题；计算属性每读一次生成或每次刷新给同一实体换 UUID 才有问题。

<a href="#ui-10-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.23、<span id="ui-faq-23">结构身份和显式身份是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**结构身份来自视图类型和结构位置；显式身份来自 ForEach 数据 ID 或 id modifier 等。身份影响状态生命周期、转场和增量更新。

**追问：.id 可以用来重置表单吗？**

**答案：**可以，在明确的新编辑会话上有意义；但不应把不断更换 ID 当成刷新补丁。

<a href="#ui-10-3" style="color:red;font-weight:bold;">返回知识点</a>

### 22.24、<span id="ui-faq-24">LazyVStack 一定比 VStack 快吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**不一定。Lazy 适合大量按需展示内容；少量视图用 VStack 简单直接。实际性能还受测量、身份、图片和数据更新影响。

**追问：Lazy 是否保证离屏就释放？**

**答案：**没有这种逐项确定承诺，也不等于禁止预取或提前测量。重要状态不要依赖离屏销毁时机。

<a href="#ui-10-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.25、<span id="ui-faq-25">NavigationStack 路径应该存什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**存能描述目的地的 Hashable 路由数据，例如路由枚举和业务 ID。统一类型可用数组，异构路径可用 NavigationPath，不存 UIViewController。

**追问：怎样返回根页？**

**答案：**由路径拥有者清空 path。系统返回也会同步路径；不要另外维护一套互不一致的“当前页编号”。

<a href="#ui-11-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.26、<span id="ui-faq-26">sheet(item:) 为什么经常更合适？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**展示某个对象时，可选 item 同时表达是否展示和展示谁，避免 Bool 为 <font color="red"><b>true</b></font> 但选中数据还是 <font color="red"><b>nil</b></font> 的矛盾。只有是否展示的需求仍适合 Bool。

**追问：dismiss 为什么有时没作用？**

**答案：**检查读取的环境上下文。应从真正被展示的内容内部获取，且确认展示 / 导航由 SwiftUI 还是 UIKit 管理。

<a href="#ui-11-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.27、<span id="ui-faq-27">onAppear 等于 viewDidLoad 吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**不等于。它是内容出现时的回调，可能多次执行；View <font color="red"><b>init</b></font>、body、appear、任务和身份生命周期没有 UIKit 回调的一一映射。

**追问：首次请求放哪里？**

**答案：**页面关联异步工作常用 task，但是否需要再次加载应由模型结合缓存、身份和请求状态判断。

<a href="#ui-12-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.28、<span id="ui-faq-28">task 和 task(id:) 区别是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**二者都用于关联视图的异步工作；task(id:) 还在 ID 变化时取消旧工作并启动新工作，适合搜索词或详情 ID 变化。两者都需要配合协作式取消。

**追问：搜索防抖怎么做？**

**答案：**在 task(id:) 内先做可取消 sleep，再请求，提交前检查取消和当前请求身份。不要把取消当成错误 Alert。

<a href="#ui-13-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.29、<span id="ui-faq-29">取消请求后为什么旧结果还会回来？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**取消只是协作信号，底层任务可能不支持、未传递，或结果已在路上。提交时还要检查任务取消与请求序号；同词重试不能只比较查询词。

**追问：旧请求结束能否统一把 loading 设为 <font color="red"><b>false</b></font>？**

**答案：**不能无条件这么做，旧请求可能关闭新请求的 loading。只有仍为当前请求的执行单元才能提交和清理当前状态。

<a href="#ui-13-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.30、<span id="ui-faq-30"><font color="red"><b>async</b></font> / <font color="red"><b>Task</b></font> 就代表后台执行吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**不代表。<font color="red"><b>async</b></font> 允许挂起，<font color="red"><b>Task</b></font> 是调度与生命周期抽象，并受隔离上下文影响。真正的异步等待可以让出执行机会，但同步重计算仍占用所在执行器。

**追问：给整个 ViewModel 加 <font color="red"><b>MainActor</b></font> 后能在里面解码巨大 JSON 吗？**

**答案：**会有阻塞 UI 的风险。应将重活放入合适的非 UI 服务 / 隔离域，返回可安全跨域传递的数据后更新 UI 状态。

<a href="#ui-13-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.31、<span id="ui-faq-31">Observable 是否自带线程安全？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**观察机制不等于并发隔离。UI 模型可以明确 <font color="red"><b>MainActor</b></font>，跨任务共享服务可以 <font color="red"><b>actor</b></font> 或其它正确同步机制；业务跨 <font color="red"><b>await</b></font> 的不变量仍要自己保护。

**追问：State 的文档说可以跨线程修改，为什么还推荐 <font color="red"><b>MainActor</b></font> UI 模型？**

**答案：**单个 State 存储的安全保证不等于整个 UI 模型、UIKit 对象或一组业务操作都线程安全。隔离域要覆盖真正的业务状态和 UI 访问，而不是扩大解释一个包装器的保证。

<a href="#ui-7-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.32、<span id="ui-faq-32">为什么 refreshable 里面要 <font color="red"><b>await</b></font>？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**刷新任务完成时机应该和实际工作一致。直接 <font color="red"><b>await</b></font> 让系统刷新表现跟随工作；只启动不等待的新 <font color="red"><b>Task</b></font> 后返回，会让两者脱节。

**追问：上传离开页面后还要继续呢？**

**答案：**那不是页面暂态工作，由服务层持有任务，页面订阅进度；是否使用系统后台传输能力再按需求决定。

<a href="#ui-13-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.33、<span id="ui-faq-33">FocusState 怎么管理多个输入框？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**用可选 Hashable 枚举表达当前焦点，每个字段绑定不同 <font color="red"><b>case</b></font>；修改值切换焦点，设 <font color="red"><b>nil</b></font> 取消焦点。它比多个互相冲突的 Bool 更清楚。

**追问：怎样保证密码不泄露？**

**答案：**SecureField 只解决呈现遮蔽，不等于安全存储。不要打印、写普通偏好或把密码放进无关日志，认证和凭据存储另按安全流程设计。

<a href="#ui-14-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.34、<span id="ui-faq-34">withAnimation 和 transition 的区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**withAnimation 建立状态变化的动画上下文；transition 描述视图插入和移除时怎么表现。已有视图的大小变化和视图进入离开是不同问题。

**追问：只写 transition 为什么没有动画？**

**答案：**要有真实的插入 / 移除、合适身份和带动画的更新事务；单独声明过渡并不主动改变状态。

<a href="#ui-15-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.35、<span id="ui-faq-35">GestureState 与 State 的区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**GestureState 适合手势过程中的临时值，并在手势结束后复位；State 保存需要继续存在的最终位置或业务状态。拖动时临时位移和松手后的最终位置可以分开建模。

**追问：普通点击为什么优先 Button？**

**答案：**它自带可点击控件语义、焦点与无障碍支持，不需要用手势重新补齐这些基础行为。

<a href="#ui-15-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.36、<span id="ui-faq-36">SwiftUI 是否必须 MVVM？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**不必须。简单组件可以使用本地状态和组合；复杂页面把业务状态和服务编排拆到模型层以提升可测试性。MVVM 是选择，不是遵循 View 协议的前置条件。

**追问：怎么判断何时该拆 ViewModel？**

**答案：**看业务复杂度、异步流程、共享状态和独立测试需求，不看 View 是否超过某个随意设定的行数。

<a href="#ui-16-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.37、<span id="ui-faq-37">UIHostingController 和 UIViewRepresentable 区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**Hosting Controller 把 SwiftUI 放进 UIKit；UIViewRepresentable 把 UIKit UIView 放进 SwiftUI。包装控制器则用 UIViewControllerRepresentable；两者方向相反，都是互操作，不是系统版本兼容的别名。

**追问：OC 可以直接创建一个 SwiftUI <font color="red"><b>struct</b></font> 吗？**

**答案：**不能按 OC 对象模型直接使用。通过 Swift 的 OC 可见工厂返回 UIViewController，再走 OC 既有导航。

<a href="#ui-17-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.38、<span id="ui-faq-38">Representable 为什么需要 Coordinator？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**它作为稳定引用对象承接 delegate / Target-Action 等回调，把 UIKit 事件反馈到绑定或模型。Representable 自身是会重建的值描述，不适合直接充当长期 NSObject 代理。

**追问：Coordinator 为什么要更新 parent 或 Binding？**

**答案：**避免持续使用创建时捕获的旧输入。每次更新应同步当前依赖，但不要重复注册相同监听。

<a href="#ui-17-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.39、<span id="ui-faq-39">makeUIView 与 updateUIView 怎么分工？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**make 创建这一生命周期的 UIKit 实例和基础配置；update 将最新输入同步到现存实例；dismantle 清理自有监听和资源。update 要可重复执行、避免反馈循环。

**追问：可以在 updateUIView 里改 SwiftUI State 吗？**

**答案：**不应把同步更新流程变成同步反向状态修改，容易产生更新期警告或循环。真正用户事件从回调通道上报，测量等反馈需按相应生命周期设计。

<a href="#ui-17-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.40、<span id="ui-faq-40">旧项目如何低风险接入 SwiftUI？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**先用 Hosting 接一个边界清楚的新页面，或用 Hosting Configuration 替换一个 Cell 内容；保留现有导航、成熟 UIKit 控件和服务层。明确状态、任务和导航谁拥有，并测返回、键盘、主题、性能和最低系统版本。

**追问：为什么不直接全部重写？**

**答案：**迁移目标是可验证的开发和维护收益。稳定复杂模块重写成本高、回归风险大，应逐步评估，技术新并不自动意味着业务收益大。

<a href="#ui-17-7" style="color:red;font-weight:bold;">返回知识点</a>

### 22.41、<span id="ui-faq-41">State 变化是不是只刷新一个 Text？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**不能这样承诺。依赖变化会使相关描述失效并触发更新，但 body 求值、布局和实际绘制不是同一层。现代观察能表达更细依赖，实际更新范围仍由结构与运行时共同决定。

**追问：怎么减少无关更新？**

**答案：**把依赖读取放在恰当子组件，缩小共享状态范围、保持稳定身份、避免 body 重活，并用性能工具验证。

<a href="#ui-18-1" style="color:red;font-weight:bold;">返回知识点</a>

### 22.42、<span id="ui-faq-42">所有状态都放一个 AppStore 可以吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**可以建立统一架构，但不能不区分作用域地混放。登录会话、路由、页面草稿、行临时状态有不同生命周期和权限；过大共享模型增加耦合和更新影响范围。

**追问：两个兄弟页面共享一个值怎么办？**

**答案：**把真值提升到共同稳定拥有者，通过参数、Binding 或明确环境注入共享，不在两边各建一份再靠通知互相抄。

<a href="#ui-16-2" style="color:red;font-weight:bold;">返回知识点</a>

### 22.43、<span id="ui-faq-43">如何验证一个 SwiftUI 页面？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**模型单测业务规则，服务测试网络和取消，Preview 检查可控状态布局，UI 测试验证操作流程，真机检查键盘、无障碍、滚动和性能。不同验证层不能互相替代。

**追问：编译通过是不是说明 State 生命周期正确？**

**答案：**不是。类型检查只能发现一部分语法和 API 使用问题，身份重置、焦点、并发时序等必须通过行为测试验证。

<a href="#ui-18-4" style="color:red;font-weight:bold;">返回知识点</a>

### 22.44、<span id="ui-faq-44">如果没有实际 SwiftUI 项目经验，面试怎么回答？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**期望回答：**我的主要生产经验在 UIKit，目前已系统学习 SwiftUI 的状态归属、身份、导航和混用。我会先在独立页面或 Cell 中渐进接入，并用小 Demo 验证行为。对尚未做过的生产规模或问题，我会明确说明，再讲设计和验证方法，不把练习包装成真实上线经历。

**追问：能立刻写一个什么例子展示理解？**

**答案：**先写父 State、子 Binding 的收藏按钮，再写带稳定 ID 的列表，最后解释如何用 Hosting 接入现有 UIKit 导航。关键是讲清所有权、更新方向和边界，而不只把界面画出来。

<details>
<summary>面试官视角：这些题主要在看什么？</summary>

能否把状态归属、身份、生命周期、并发和版本分开；能否指出方案的适用边界；是否会把 UIKit 经验迁移而不是照搬；是否能通过小例子验证判断；是否诚实地区分原理理解、练习经验和生产经验。背 API 名称通常不是最终目的。

</details>

<a href="#ui-21-1" style="color:red;font-weight:bold;">返回知识点</a>

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
