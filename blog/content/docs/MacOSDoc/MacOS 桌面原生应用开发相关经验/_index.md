---
title: "MacOS 桌面原生应用开发相关经验"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 70
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、从手机上的一个页面，到桌面上的两个窗口 - 1.1、从现在会写的代码开始 - 1.2、选工程时，先分清语言、界面框架和运行平台 - 1.3、UIKit、AppKit 与 SwiftUI 对照速查 - 二、第一次运行，先把两个窗口分开 - 2.1、建工程和选择运行目标 - 2.2、用两次输入验证状态归属 -"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从手机上的一个页面，到桌面上的两个窗口](#start)
  - [1.1、从现在会写的代码开始](#route)
  - [1.2、选工程时，先分清语言、界面框架和运行平台](#stack)
  - [1.3、UIKit、AppKit 与 SwiftUI 对照速查](#mapping)
- [二、第一次运行，先把两个窗口分开](#first-window)
  - [2.1、建工程和选择运行目标](#project)
  - [2.2、用两次输入验证状态归属](#two-drafts)
  - [2.3、一只手留在键盘上，观察应用和窗口](#keyboard)
- [三、应用、场景、窗口和视图的生命周期](#hierarchy)
  - [3.1、哪些对象应该活得一样久](#ownership)
  - [3.2、同一个界面要开一份，还是可以开很多份](#choose-scene)
  - [3.3、在哪里打断点，才能知道发生了什么](#lifecycle)
- [四、综合练习，把草稿窗口改成逐行去重工具](#line-lab)
  - [4.1、先定规则，让算法离开窗口也能跑](#algorithm)
  - [4.2、左边是输入，右边是算出来的结果](#editor)
  - [4.3、屏幕顶部一套菜单，怎样只改当前窗口](#focus-command)
  - [4.4、把菜单挂到窗口组，把选项放进设置](#line-entry)
  - [4.5、先预测，再按键验证](#observe)
- [五、鼠标、键盘和菜单到底发给谁](#responders)
  - [5.1、Key Window、Main Window 和 First Responder](#key-main)
  - [5.2、为什么同一个「复制」能复制不同控件的内容](#responder-chain)
  - [5.3、顶部菜单、工具栏、右键菜单放什么](#command-entry)
- [六、从 UIViewController 过来，手写一个 AppKit 窗口](#cocoa-demo)
  - [6.1、控制器、控件和 Auto Layout](#appkit-controller)
  - [6.2、从 main 到 showWindow](#appkit-entry)
  - [6.3、换成 OC 看相同的 Target-Action](#objc)
- [七、窗口大小会变，侧栏、列表和鼠标坐标怎么办](#layout)
  - [7.1、初始大小、最小大小和恢复大小](#size)
  - [7.2、一个可以搜索的侧栏与详情](#sidebar)
  - [7.3、从手指点击换成鼠标点击和悬停](#mouse)
  - [7.4、Sheet、独立窗口和弹窗如何选择](#panel)
- [八、SwiftUI 和 AppKit 双向混用](#bridge)
  - [8.1、SwiftUI 里放一个 NSSearchField](#representable)
  - [8.2、反过来，在 AppKit 窗口里放 SwiftUI](#hosting)
- [九、导入一份文本，导出一份结果](#file-lab)
  - [9.1、App Sandbox 在哪里开，允许访问什么](#sandbox-setup)
  - [9.2、从系统选择器拿到 URL，读完再停止访问](#read)
  - [9.3、导出用的 FileDocument](#export)
  - [9.4、把选择器和保存面板接到当前窗口](#file-actions)
  - [9.5、拿随文样本核对成功、取消和错误](#file-test)
- [十、文件路径、长期授权和真正的文档编辑器](#document)
  - [10.1、应用究竟需要保存什么](#file-choice)
  - [10.2、退出后还想打开原来的外部文件](#bookmark)
  - [10.3、另做一版能新建、打开和保存的编辑器](#document-group)
  - [10.4、为什么加了 Task，界面还是卡](#async)
- [十一、菜单栏小工具、访达与桌面交互](#desktop)
  - [11.1、屏幕右上角放一个随时可用的入口](#menu-extra)
  - [11.2、怎么把导出结果交回访达](#finder)
  - [11.3、复制、拖放和撤销各自承诺了什么](#edit)
  - [11.4、明暗外观、本地化和键盘操作](#accessibility)
- [十二、手里已经有 iOS 工程，哪些代码值得带过来](#migration)
  - [12.1、用逐行去重反推模块怎么拆](#boundary)
  - [12.2、平台判断和版本判断分开写](#compile-conditions)
  - [12.3、打开一个 .app 看看里面有什么](#bundle)
- [十三、从自己跑通到交给另一台 Mac](#release)
  - [13.1、同样是权限，排查位置不一样](#capabilities)
  - [13.2、Mac App Store 和站外直接分发](#distribution)
  - [13.3、交付前拿真正要发的包再试一次](#release-check)
- [十四、遇到问题时，先看现象再找断点](#troubleshoot)
  - [14.1、从 Xcode 到访达，常见错误速查](#debug)
  - [14.2、三个工具分别回答什么问题](#tools)
  - [14.3、从模仿到能自己写的五次练习](#exercise)
- [十五、FAQ 与面试追问](#faq)
  - [15.1、已经会写 SwiftUI，为什么还要学 AppKit](#faq-native)
  - [15.2、一个 App 可以同时有几个窗口，几套菜单](#faq-window)
  - [15.3、NSWindowController 和 NSViewController 为什么都需要](#faq-controller)
  - [15.4、拿到了文件 URL，为什么还会读失败](#faq-file)
  - [15.5、@State 为什么不能替代保存按钮](#faq-data)
  - [15.6、我自己的 Mac 能打开，就说明可以发给别人了吗](#faq-release)
- [十六、同一份逐行去重工具，OC、Swift 和 SwiftUI 各写一遍](#trio)
  - [16.1、新建第二扇窗口，第一份原文为什么还在](#trio-start)
  - [16.2、去掉重复行，仍按原顺序显示](#trio-algorithm)
  - [16.3、每输入一个字，结果区怎样刷新](#trio-window)
  - [16.4、菜单只改变当前窗口，切到设置后置灰](#trio-menu)
  - [16.5、勾选忽略大小写，所有草稿都立刻重算](#trio-settings)
  - [16.6、导入、取消和拒绝覆盖新输入](#trio-files)
  - [16.7、导出按钮先固定结果，再请用户决定保存位置](#trio-save)
  - [16.8、逐文件阅读 Objective-C + AppKit 完整实现](#trio-oc)
  - [16.9、逐文件阅读 Swift + AppKit 完整实现](#trio-swift)
  - [16.10、三套实现用同一张表验证](#trio-check)
- [十七、继续阅读与示例边界](#reference)
  - [17.1、带着问题读官方资料](#official)
  - [17.2、这份练习能验证到哪里](#scope)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：2408（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）
>
> 写过 [**iOS**](https://developer.apple.com/ios/) 的朋友，先做个实验。打开两份草稿，在屏幕顶部点一次「只看结果」，哪一份应该变化？再按 `⌘,` 修改去重规则，这次又该影响几份？

[打开交互官网](../官网/html-index-html/) · [同功能三种写法](#trio) · [OC + AppKit 源码](./assets/LineDesk-OC.zip) · [Swift + AppKit 源码](./assets/LineDesk-Swift.zip) · [SwiftUI 源码](./assets/LineDesk.zip)

## 一、<span id="start">从手机上的一个页面，到桌面上的两个窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在手机上做文本工具，我会先画一个输入框、一个按钮、一块结果区。把这个界面放到 Mac 上，很快就会遇到一个新问题。**屏幕顶部只有一套菜单，同一个应用却能同时打开好几份内容。** 要让菜单找到正确的那一份，先分清三件事。

- 谁保存原文？每个工作窗口各自保存。
- 谁决定「只看结果」？当前操作的窗口。换到另一个窗口，菜单要重新判断。
- 谁决定去重时是否忽略大小写？这个例子把它做成应用偏好，修改一次，所有窗口重算。

![逐行去重的原生窗口，左边四行原文，右边保留三行](./assets/逐行去重.png)

上图是[接好文件读写](#file-actions)后的窗口，预先填入了示例。左边两个 `Swift` 合并成一个，小写的 `swift` 仍保留。刚启动时两栏都是空的。第一次跟做，先让[两个草稿窗口](#first-window)各自记住输入，随后再加菜单和文件操作。

想先跑图中的 SwiftUI 版，可以下载[逐行去重源码包](./assets/LineDesk.zip)和[练习文本](./assets/去重练习.txt)。源码包内是七份 <u>[**Swift**](https://www.swift.org/)</u> 源文件。[新建空白工程](#project)后，用包内两个同名文件的内容替换模板入口和内容视图，把其余五份加入 LineDesk target，按[沙盒设置](#sandbox-setup)开启用户所选文件的读写权限，即可直接做[样本实验](#file-test)。逐章手写时不必再导入源码包。

### 1.1、<span id="route">从现在会写的代码开始</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 已有经验 | 先做的实验 | 应该能解释什么 |
| --- | --- | --- |
| [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html)（OC）和 [**UIKit**](https://developer.apple.com/documentation/uikit) | 用 [**AppKit**](https://developer.apple.com/documentation/appkit) [手写窗口](#cocoa-demo)，再看[同一个动作的 OC 写法](#objc) | 窗口、控制器、视图各由谁持有，按钮如何找到处理人 |
| <u>[**Swift**](https://www.swift.org/)</u> 和 UIKit | [建立第一个工程](#first-window)，再做[逐行去重](#line-lab) | 同一个视图类型创建两次，为什么输入能互不干扰 |
| [**SwiftUI**](https://developer.apple.com/xcode/swiftui/) | [让菜单跟着窗口走](#focus-command)，然后[增加文件读写](#file-lab) | `Scene`、焦点、文档和授权各是什么关系 |
| 正准备迁移现有项目 | [对照常用控件](#mapping)，再查[哪些代码能共用](#migration) | 怎么保留已有模型和算法，如何换掉平台入口 |

语法忘了，回看 [OC 相关经验](../../iosdoc/ocdoc/objective-c-相关经验/)、[Swift 语法精讲](../../iosdoc/swiftdoc/swift相关经验/#swift-guide) 和 [SwiftUI 的状态与绑定](../../iosdoc/swiftuidoc/swiftui-相关经验/#ui-6-2)。这里专门讲换到桌面以后需要重新判断的地方。

### 1.2、<span id="stack">选工程时，先分清语言、界面框架和运行平台</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **语言。** Swift 和 OC 都能调用 [**AppKit**](https://developer.apple.com/documentation/appkit)。看到 `NSWindow`，只能判断使用了桌面窗口 API，不能据此判断语言。
- **界面框架。** AppKit 提供窗口、视图、菜单和事件系统。SwiftUI 用声明式代码描述场景和视图。一个原生 Mac 工程里可以同时用两者。
- **工程目标。** 本文在 [**Xcode**](https://developer.apple.com/xcode) 里新建 `macOS → App`，直接使用 Mac SDK。运行目标看见 `My Mac` 还不够，要核对 target 支持的平台。

| 你想解决的事情 | 从哪里开始 | 边界 |
| --- | --- | --- |
| 新写一个桌面工具 | 原生 Mac target，SwiftUI 管窗口和设置，需要时嵌入 AppKit | 本文主线 |
| 接手现有 Cocoa 工程，已有窗口控制器和大量代理 | 保留 AppKit 的窗口与响应链，逐块引入 SwiftUI | [双向混用](#bridge) |
| 已有完整的 iPad 界面，期望继续使用 UIKit | 评估 [**Mac Catalyst**](https://developer.apple.com/documentation/uikit/mac-catalyst) | 继续走 UIKit 体系，能使用的 Mac API 受可用性限制 |
| 让兼容的移动应用直接在 Apple 芯片的 Mac 上运行 | [在 Mac 上运行 iOS 应用](https://developer.apple.com/documentation/apple-silicon/running-your-ios-apps-in-macos) | 运行的是移动应用，不能据此把 `UIView` 当成 `NSView` |

### 1.3、<span id="mapping">UIKit、AppKit 与 SwiftUI 对照速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 按职责找入口。最后一列是从移动端迁移时值得停下来检查的地方。

| iOS 里常写的东西 | AppKit | SwiftUI | 桌面上的差异 |
| --- | --- | --- | --- |
| `UIApplication.shared` | `NSApplication.shared`、`NSApp` | `App` | 一个应用可以没有可见窗口 |
| `UIApplicationDelegate` | `NSApplicationDelegate` | `@NSApplicationDelegateAdaptor` | 进程级回调别塞进每个窗口的 `onAppear` |
| `UIWindowScene`、`UIWindow` | `NSWindowController`、`NSWindow` | `WindowGroup`、`Window` | 组定义创建规则，窗口是实例 |
| `rootViewController` | `contentViewController` | 场景闭包中的根视图 | 窗口还有标题栏、工具栏和第一响应者 |
| `UIViewController`、`UIView` | `NSViewController`、`NSView` | `View` | 控制器出现时机和窗口是否取得键盘焦点分开看 |
| `UINavigationController` | `NSSplitViewController`、`NSTabViewController` 等 | `NavigationSplitView`、`NavigationStack` | 先判断是否适合同时看见列表和详情 |
| `UILabel`、`UITextField` | `NSTextField(labelWithString:)`、可编辑的 `NSTextField` | `Text`、`TextField` | 同一类可以承担标签和单行输入两种职责 |
| `UITextView` | `NSTextView`，常放在 `NSScrollView` 内 | `TextEditor` | 注意选区、输入法组合文本、滚动容器和撤销 |
| `UIButton`、`UISwitch` | `NSButton`、`NSSwitch` | `Button`、`Toggle` | 同一动作常有工具栏、菜单和快捷键三个入口 |
| `UITableView` | `NSTableView`、树形的 `NSOutlineView` | `List`、`Table`、`OutlineGroup` | 多列、排序、多选、键盘移动很常见 |
| `UICollectionView` | `NSCollectionView` | `LazyVGrid` 等 | 拖放和框选要定义操作的对象集合 |
| `UINavigationItem` | `NSToolbar`、`NSToolbarItem` | `.toolbar` | 窗口变窄后，低优先级操作可能收进溢出菜单 |
| `UIAlertController` | `NSAlert` | `.alert`、`.confirmationDialog` | 可依附到发起操作的那扇窗 |
| `UIDocumentPickerViewController` | `NSOpenPanel`、`NSSavePanel` | `.fileImporter`、`.fileExporter` | 选到 URL 后还要处理授权的有效期 |
| `UIPasteboard` | `NSPasteboard` | `.textSelection(.enabled)` 等 | 允许用户选中复制与应用主动覆盖剪贴板是两种行为 |
| `UIColor`、`UIImage`、`UIFont` | `NSColor`、`NSImage`、`NSFont` | `Color`、`Image`、`Font` | 语义色随外观变，图片可能包含多种像素表示 |
| `UIHostingController`、`UIViewRepresentable` | `NSHostingController`、`NSHostingView` | `NSViewRepresentable` | 先判断由哪一侧创建、布局和销毁控件 |

## 二、<span id="first-window">第一次运行，先把两个窗口分开</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="project">建工程和选择运行目标</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本文代码按 **Xcode 26 或更新版本、Swift 6.2 或更新的编译器、Swift 6 语言模式、最低系统 MacOS 14** 编写。后面会用到类型级 `nonisolated`。编译器版本和用户电脑上的最低系统版本分别设置。

- 在 Xcode 选 `File → New → Project… → macOS → App`。产品名填 `LineDesk`，Interface 选 `SwiftUI`，Language 选 `Swift`。如果有 Storage 选项，选 `None`。测试选项不影响这一步。
- 选左侧工程，进入 `TARGETS → LineDesk → General`，确认目标平台为 `macOS`，最低版本填 `14.0`。在 `Build Settings` 搜 `Swift Language Version`，确认是 `Swift 6`。工程保留默认签名和沙盒，文件访问权限到[文件实验](#sandbox-setup)再配。
- 在运行目标选本机 `My Mac`，先按 `⌘R` 跑模板。能看见模板窗口，再按 `⌘.` 停止。从工程导航器找到带 `@main` 的文件和 `ContentView.swift`。
- 下面两段分别替换对应文件里从 `import` 起的内容。保留文件头。新建源码时确认右侧 File Inspector 里的 `Target Membership` 包含 `LineDesk`。同一个 target 只保留一个应用入口。

**`LineDeskApp.swift`** 决定可以开哪类窗口。

<details>
<summary>SwiftUI｜LineDeskApp.swift，声明草稿窗口组</summary>

```swift
import SwiftUI

@main
struct LineDeskApp: App {

    var body: some Scene {
        WindowGroup("草稿") {
            ContentView()
        }
    }
}
```

</details>

**`ContentView.swift`** 决定每扇窗口里有什么。

<details>
<summary>SwiftUI｜ContentView.swift，独立保存草稿</summary>

```swift
import SwiftUI

struct ContentView: View {

    @State private var draft = ""

    var body: some View {
        VStack(alignment: .leading,
               spacing: 10) {
            Text("本窗口共 \(draft.count) 个字符").font(.headline)
            TextEditor(text: $draft).accessibilityLabel("草稿")
        }.padding()
            .frame(minWidth: 360,
                   minHeight: 220)
    }
}
```

</details>

### 2.2、<span id="two-drafts">用两次输入验证状态归属</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 按 `⌘R`，在第一扇窗口输入「上海」。显示 2 个字符。
- 让 LineDesk 保持在最前面，按 `⌘N`。若系统把新窗口合并成标签页，切换标签也能做同一个实验。在新窗口输入「杭州湾」。这里显示 3 个字符。
- 回到第一扇窗口，应该仍是「上海」。拖宽它，第二扇窗口的输入保持不变。
- 按 `⌘W` 关闭当前窗口或标签。再按 `⌘N`，得到新的空白草稿。最后按 `⌘Q` 退出应用。

**为什么同一行 `@State` 能存两份值？** [`WindowGroup`](https://developer.apple.com/documentation/swiftui/windowgroup) 每次创建窗口，都会为它建立独立的内容视图树。`draft` 声明在这棵树里，存储随视图身份保留。`body` 重新求值并不意味着草稿要重建。

**反过来试一次。** 仅在这个空白练习工程，把 `@State private var draft = ""` 改成 `@AppStorage("experimentDraft") private var draft = ""`。再开两扇窗。现在输入会影响另一个窗口，重启还有内容。原因是两边都读写同一偏好键。实验结束换回 `@State`，别用真实笔记做这个测试。

### 2.3、<span id="keyboard">一只手留在键盘上，观察应用和窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 操作 | 观察 | 代码里应区分 |
| --- | --- | --- |
| `⌘N` | 当前应用新建内容 | 产生新窗口或新标签 |
| `⌘M` | 这扇窗缩到程序坞 | 仍然存在，恢复它不会新建一份草稿 |
| `⌘H` | 这个应用的窗口一起隐藏 | 应用仍运行 |
| `⌘Tab` | 切到别的应用 | 原应用失去激活状态，不等于释放视图 |
| `⌘W`、红色关闭按钮 | 关当前标签或窗口 | 最后一扇关掉以后是否退出取决于场景和策略 |
| `⌘,` | 打开应用设置 | 在[添加 Settings](#line-entry)后试 |
| `⌘Q` | 请求退出当前应用 | 可能先处理未保存文档或终止确认 |

草稿存在内存中，**关闭不会询问保存**。这正好能看出普通窗口与[文档型应用](#document)的区别。

## 三、<span id="hierarchy">应用、场景、窗口和视图的生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="ownership">哪些对象应该活得一样久</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart TD
    A["LineDesk 进程"] --> B["WindowGroup · 窗口组"]
    A --> C["Settings · 设置场景"]
    B --> D["窗口 A"]
    B --> E["窗口 B"]
    D --> F["原文 A 和只看结果 A"]
    E --> G["原文 B 和只看结果 B"]
    C --> H["偏好 ignoreCase"]
    H -.-> F
    H -.-> G
```

这是状态归属图。SwiftUI 的 `Scene` 描述一组界面的组织方式，和 AppKit 对象之间没有要求开发者维护的一一映射。用纯 AppKit 建窗时，常见结构是应用代理或文档持有窗口控制器，窗口控制器管理窗口，窗口通过 `contentViewController` 安装内容。

| 需求 | 存放位置 | 什么时候失效 |
| --- | --- | --- |
| 各自的编辑内容、选中行、弹窗开关 | 窗口根视图里的 `@State` 或由它拥有的模型 | 相应视图身份销毁时 |
| 临时恢复上次选中的侧栏项 | [`@SceneStorage`](https://developer.apple.com/documentation/swiftui/scenestorage) 保存小型可恢复值 | 系统决定何时保存和恢复，不能承诺草稿必定可找回 |
| 所有窗口共用的账号会话 | 在 `App` 层创建模型，向下传递同一个实例 | 进程退出时，另有持久化的部分除外 |
| 字号、显示方式等用户偏好 | [`@AppStorage`](https://developer.apple.com/documentation/swiftui/appstorage) 绑定同一个偏好键 | 重启可继续读取，直到移除或修改 |
| 真正要保存的用户作品 | 文档、应用支持目录里的文件或数据库 | 以保存结果和数据管理规则为准 |

即使用了两个 `@State`，如果它们初始都指向某个 `shared` 单例，改同一个引用对象的属性仍会互相影响。判断是否共享，先找对象在哪儿创建，再看包装器。

### 3.2、<span id="choose-scene">同一个界面要开一份，还是可以开很多份</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 场景 | 用法 | 重复触发 |
| --- | --- | --- |
| 多份独立草稿 | `WindowGroup` | 可以新建多份，每份有自己的视图状态 |
| 一扇固定的工具窗 | `Window("统计", id: "stats")` | `openWindow(id: "stats")` 打开或前置已有窗口 |
| 一个条目一扇窗 | `WindowGroup(for: UUID.self)` | `openWindow(value: id)` 可前置已展示这个值的窗口；无值新建需处理 `nil` |
| 应用级设置 | `Settings` | 由应用菜单和 `⌘,` 进入 |
| 顶部状态区工具 | `MenuBarExtra` | 从右上角图标打开菜单或面板 |
| 按文件新建、打开、编辑和保存 | `DocumentGroup` | 由系统文档机制管理文件及相关界面 |

**为什么有人关最后一扇窗就退出，有人还在程序坞？** 按 [`Window` 的说明](https://developer.apple.com/documentation/swiftui/window)，在 Mac 上以单个 `Window` 为主场景时，关闭它会退出应用。以 `WindowGroup` 为主场景的普通应用，默认可以留在运行状态。独立菜单栏场景、文档和应用代理会影响最终行为。纯 AppKit 应用可以实现 [`applicationShouldTerminateAfterLastWindowClosed(_:)`](<https://developer.apple.com/documentation/appkit/nsapplicationdelegate/applicationshouldterminateafterlastwindowclosed(_:)>) 选择策略。

### 3.3、<span id="lifecycle">在哪里打断点，才能知道发生了什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 想观察 | SwiftUI | AppKit | 常见误判 |
| --- | --- | --- | --- |
| 进程完成启动 | 应用代理适配器 | `applicationDidFinishLaunching(_:)` | 每新开一扇窗都跑一次初始化 |
| 应用切回前台 | 在 `App` 读取 `scenePhase` 看各场景综合状态 | `applicationDidBecomeActive(_:)` | 把激活当成第一次启动 |
| 某个窗口取得键盘焦点 | 场景焦点值、`@FocusState` 跟踪具体控件 | `windowDidBecomeKey(_:)` | 把主窗口当成键盘窗口 |
| 视图进入层级 | `.onAppear`、`.task` | `viewDidLoad()` 做加载配置，`viewDidAppear()` 观察显示 | 在 `viewDidLoad()` 强取 `view.window` |
| 关闭前询问 | 文档机制或宿主窗口策略 | `windowShouldClose(_:)` | 在 `windowWillClose(_:)` 才拦截 |
| 发出退出请求 | 必要时桥接应用代理 | `applicationShouldTerminate(_:)` | 把持久化全压到进程将要退出的回调 |

[`scenePhase`](https://developer.apple.com/documentation/swiftui/scenephase) 在视图里反映所在场景，在 `App` 中反映应用内各场景的综合情况。要判断某个输入框能不能收到键盘输入，直接观察[第一响应者](#responders)。要验证控制器真的释放，可以在 `deinit` 打断点，再用 Xcode 的内存图查持有者。

## 四、<span id="line-lab">综合练习，把草稿窗口改成逐行去重工具</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

继续使用 LineDesk。先完成本章四个文件再按 `⌘R`。替换上章的两个同名文件，另加 `UniqueLines.swift`、`LineCommands.swift`。这四份构成可以独立运行的版本，下一步才需要处理文件权限。

### 4.1、<span id="algorithm">先定规则，让算法离开窗口也能跑</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

我希望把一列城市名去重后，还能按原来的先后顺序粘回表格。简单地把数组转成 `Set` 再转回来，会丢失原顺序。让集合负责判断「以前见过了吗」，让数组负责保留顺序和第一次出现的原文。

**新建 `UniqueLines.swift`。** 这个文件没有导入界面框架，可以给 iOS 和 Mac 两个 target 使用。

<details>
<summary>Swift｜UniqueLines.swift，按首次出现顺序去重</summary>

```swift
enum UniqueLines {

    nonisolated static func keepFirst(
        _ text: String,
        ignoreCase: Bool
    ) -> [String] {
        var seen = Set<String>()
        var output: [String] = []

        for row in text.split(whereSeparator: \.isNewline) {
            let line = String(row)
            let key = ignoreCase ? line.lowercased() : line
            if seen.insert(key).inserted {
                output.append(line)
            }
        }

        return output
    }
}
```

</details>

| 输入，`\n` 表示换行 | 忽略大小写 | 输出 | 原因 |
| --- | --- | --- | --- |
| `上海\n杭州\n上海` | 关闭 | `上海\n杭州` | 相同内容只收第一次 |
| `Swift\nswift\nSWIFT` | 开启 | `Swift` | 只把比较用的键转成小写 |
| `A\r\n\r\nB\nA\n` | 关闭 | `A\nB` | 按换行字符切分，省略空行 |
| `A\n A` | 关闭 | `A\n A` | 没做首尾空格清理 |
| 空字符串 | 任意 | 空数组，界面显示 0 行 | 没有非空行 |

这里的忽略大小写指 `lowercased()` 后按 Swift 字符串相等规则比较。它没有实现按某个地区语言规则的排序或模糊搜索。输出用 `\n` 重新拼接，不保留原换行格式和末尾换行。

### 4.2、<span id="editor">左边是输入，右边是算出来的结果</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**替换 `ContentView.swift`。** 先看顶部三个属性，再往下看视图。`source` 和 `resultOnly` 每窗一份，`ignoreCase` 对所有窗口生效。右边的 `output` 每次从当前输入算出，省掉一套同步代码。

<details>
<summary>SwiftUI｜ContentView.swift，原文与预览</summary>

```swift
import SwiftUI

struct ContentView: View {

    @State private var source = ""
    @State private var resultOnly = false
    @AppStorage("ignoreCase") private var ignoreCase = false

    var body: some View {
        let lines = UniqueLines.keepFirst(source,
                                          ignoreCase: ignoreCase)
        let output = lines.joined(separator: "\n")

        VStack(alignment: .leading,
               spacing: 12) {
            HStack {
                Button("填入示例") {
                    source = "Swift\nAppKit\nSwift\nswift"
                }.disabled(!source.isEmpty || resultOnly)
                Spacer()
                Toggle("只看结果",
                       isOn: $resultOnly)
            }

            HStack(alignment: .top,
                   spacing: 16) {
                if !resultOnly {
                    VStack(alignment: .leading) {
                        Text("原文").font(.headline)
                        TextEditor(text: $source).accessibilityLabel("原文")
                            .scrollContentBackground(.hidden)
                            .padding(.vertical, 6)
                            .background(.background)
                            .border(.quaternary)
                    }.frame(maxWidth: .infinity)
                }

                VStack(alignment: .leading) {
                    Text("结果（\(lines.count) 行）").font(.headline)
                    ScrollView {
                        Text(verbatim: output).textSelection(.enabled)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                            .padding(6)
                    }.background(.background)
                        .border(.quaternary)
                }.frame(maxWidth: .infinity)
            }.font(.body.monospaced())

            Text(ignoreCase ? "忽略大小写，保留首次写法" : "区分大小写，保留首次写法")
                .foregroundStyle(.secondary)
        }.padding(16)
            .frame(minWidth: 500,
                   minHeight: 280)
            .focusedSceneValue(\.resultOnly,
                               $resultOnly)
    }
}
```

</details>

- `TextEditor` 要改原文，传 `$source`。右侧只展示结果，`Text(verbatim:)` 直接显示用户内容。加上 `.textSelection(.enabled)` 后可以选一段再按 `⌘C`。
- `.disabled(!source.isEmpty || resultOnly)` 防止「填入示例」覆盖已经输入的文字，或在看不到原文时修改它。
- 两栏都用 `.frame(maxWidth: .infinity)` 接受可用空间。「只看结果」打开时，左栏退出视图树。原文由外层持有，恢复显示时仍在。光标和滚动位置由编辑控件管理，重建后未必保持。
- `.focusedSceneValue` 把本窗的开关交给命令系统。`\.resultOnly` 在下一节定义。只抄到这里时编译器找不到这个成员是正常的。

### 4.3、<span id="focus-command">屏幕顶部一套菜单，怎样只改当前窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**新建 `LineCommands.swift`。** 想象一下把「只看结果」写成一条不带目标的通知。两扇窗都订阅了它，按一次快捷键，两边一起切换。这里让每扇窗提供自己的 `Binding<Bool>`，菜单在执行前拿当前场景的那一份。

<details>
<summary>SwiftUI｜LineCommands.swift，当前窗口的命令</summary>

```swift
import SwiftUI

private struct ResultOnlyKey: FocusedValueKey {
    typealias Value = Binding<Bool>
}

extension FocusedValues {

    var resultOnly: Binding<Bool>? {
        get {
            return self[ResultOnlyKey.self]
        }
        set {
            self[ResultOnlyKey.self] = newValue
        }
    }
}

struct LineCommands: Commands {

    @FocusedValue(\.resultOnly) private var resultOnly

    var body: some Commands {
        CommandMenu("文本") {
            Button(resultOnly?.wrappedValue == true ? "显示原文" : "只看结果") {
                resultOnly?.wrappedValue.toggle()
            }.keyboardShortcut("l",
                               modifiers: [.command, .shift])
                .disabled(resultOnly == nil)
        }
    }
}
```

</details>

| 代码 | 负责什么 | 缺少这一步会怎样 |
| --- | --- | --- |
| `ResultOnlyKey` | 声明该键对应 `Binding<Bool>` | 菜单不能凭一个布尔值找到写入位置 |
| `extension FocusedValues` | 把键暴露为 `\.resultOnly` | 发布者和读取方没有共用的键路径 |
| `.focusedSceneValue` | 从窗口根视图提供绑定 | 菜单收不到该窗口的状态 |
| `@FocusedValue` | 随焦点读取可选值 | 固定保存上一个窗口的对象会操作错窗 |
| `.disabled(resultOnly == nil)` | 没有适用对象时置灰 | 用户能点击一个没有目标的动作 |

[`.focusedValue`](https://developer.apple.com/documentation/swiftui/focusedvalues) 适合动作只对焦点所在的子树有效，例如只给正文编辑器的特殊命令。[`.focusedSceneValue`](<https://developer.apple.com/documentation/swiftui/view/focusedscenevalue(_:_:)>) 适合场景级动作，即使焦点从原文移到工具栏，也希望继续控制这份内容。`@FocusState` 另有用途，它可以把输入焦点移到某个控件。

### 4.4、<span id="line-entry">把菜单挂到窗口组，把选项放进设置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**替换 `LineDeskApp.swift`。** `.commands` 修饰场景，`Settings` 和 `WindowGroup` 平级。应用入口仍然只有这一处。

<details>
<summary>SwiftUI｜LineDeskApp.swift，菜单和设置</summary>

```swift
import SwiftUI

@main
struct LineDeskApp: App {

    @AppStorage("ignoreCase") private var ignoreCase = false

    var body: some Scene {
        WindowGroup("逐行去重") {
            ContentView()
        }.defaultSize(width: 680,
                      height: 320)
            .commands {
                LineCommands()
            }

        Settings {
            Toggle("去重时忽略大小写",
                   isOn: $ignoreCase)
                .padding(24)
        }
    }
}
```

</details>

在 [`Settings`](https://developer.apple.com/documentation/swiftui/settings) 和 `ContentView` 都写了一次 `@AppStorage("ignoreCase")`，它们指向同一偏好键。把这个键统一改名，会读到另一个值。只改其中一处，设置界面能切换，正文却没有反应。

### 4.5、<span id="observe">先预测，再按键验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 先到应用菜单的「设置…」确认关闭「去重时忽略大小写」，避免上一次练习留下的偏好影响结果。

| 操作 | 窗口 A | 窗口 B |
| --- | --- | --- |
| A 点「填入示例」，`⌘N` 打开 B，B 也填入示例 | 4 行输入、3 行结果 | 4 行输入、3 行结果 |
| 在 B 的原文中点一下，按 `⇧⌘L` | 仍是左右两栏 | 隐藏原文，菜单标题变成「显示原文」 |
| 点 A 的原文，再打开顶部「文本」菜单 | 菜单显示「只看结果」 | 仍只看结果 |
| 按 `⌘,`，开启「去重时忽略大小写」 | 右边变成 `Swift`、`AppKit` 两行 | 也变为这两行 |
| 关闭设置，回到 B，按 `⇧⌘L` | 显示状态不变 | 找回原来四行输入，包括小写 `swift` |
| 退出后重开，新建空白窗口并填入示例 | 偏好保留，得到两行结果 | 旧草稿没有保存承诺 |

如果两个窗口同时显示或隐藏了原文，检查 `resultOnly` 是不是也放进 `@AppStorage` 了。如果菜单一直是灰的，先把断点放在 `FocusedValues.resultOnly` 的 getter，看当前窗口是否发布了值。

## 五、<span id="responders">鼠标、键盘和菜单到底发给谁</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="key-main">Key Window、Main Window 和 First Responder</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

设想文档 A 正在编辑，随后打开一个浮动颜色面板，光标进入面板的色值输入框。键盘此刻应该输入色值，颜色修改仍要作用在文档 A 上。这里有三个不同的角色。

| 角色 | 调试时看什么 | 上例中的可能值 |
| --- | --- | --- |
| 键盘窗口 | `NSApp.keyWindow` | 能接收键盘的颜色面板 |
| 主窗口 | `NSApp.mainWindow` | 仍是文档 A |
| 第一响应者 | `NSApp.keyWindow?.firstResponder` | 正在编辑色值的文本对象 |

在普通草稿窗口中，前两者常常是同一对象。应用失去激活、没有窗口或正在切换时还可能看到 `nil`。`NSApp.windows.first` 的数组位置不能回答「用户此刻正在编辑哪份内容」。

在导入了 AppKit 的 Swift 代码中，给按钮回调打断点。在 [**LLDB**](https://lldb.llvm.org/) 控制台逐行执行，换窗后再比较。

<details>
<summary>LLDB｜查看主窗口、键盘窗口和第一响应者</summary>

```text
po NSApp.keyWindow?.title
po NSApp.mainWindow?.title
po NSApp.keyWindow?.firstResponder
po NSApp.keyWindow?.windowNumber
```

</details>

两扇窗可能同名，所以最后一行比只看标题更有用。编辑 `NSTextField` 时看到 `NSTextView` 也正常。窗口可以提供共享的[字段编辑器](<https://developer.apple.com/documentation/appkit/nswindow/fieldeditor(_:for:)>)。在字段对象上调用 `currentEditor()`，能判断它当前是否处于编辑状态。

### 5.2、<span id="responder-chain">为什么同一个「复制」能复制不同控件的内容</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**按钮明确设置了 target**，AppKit 把 action 交给指定对象。**菜单动作的 target 为 `nil`**，系统会寻找能处理它的对象。下图只画常见菜单动作的查找顺序，具体路径会受窗口控制器、委托和文档架构影响。

```mermaid
flowchart TD
    A["菜单动作"] --> B{"明确指定 target？"}
    B -->|是| C["向指定对象发送 action"]
    B -->|否| D["查键盘窗口的响应链"]
    D --> E{"找到处理者？"}
    E -->|是| F["由匹配对象处理"]
    E -->|否| G["按需查主窗口和应用等对象"]
    G --> H{"有处理者？"}
    H -->|是| F
    H -->|否| I["动作无人处理，自动验证时通常置灰"]
```

- 在左边选一个词，执行系统「编辑 → 复制」。再到右边选另一个词，重复操作。用户的选择改变了动作目标。具体查找规则见 [`sendAction(_:to:from:)`](<https://developer.apple.com/documentation/appkit/nsapplication/sendaction(_:to:from:)>)。
- 自定义 AppKit 菜单项可以用 `validateMenuItem(_:)` 依据当前选区启用或禁用。SwiftUI 命令则可以像[上面的例子](#focus-command)那样直接观察焦点绑定。
- 希望某个输入框取得焦点，用 `window.makeFirstResponder(field)`，然后再看实际第一响应者或字段编辑器。旧对象可能拒绝交出焦点，新对象也可能无法接收。
- App 内的 `.keyboardShortcut` 交给当前应用处理。切换到别的应用后仍要生效的全局热键是独立需求，别用全局键盘监听去替代普通菜单命令。

### 5.3、<span id="command-entry">顶部菜单、工具栏、右键菜单放什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 入口 | 适合放的动作 | 逐行去重示例 |
| --- | --- | --- |
| 屏幕顶部的应用主菜单 | 有稳定名字，适合键盘操作 | 「文本 → 只看结果」 |
| 窗口工具栏 | 始终和这份内容相关的高频动作 | 导入、导出 |
| 右键上下文菜单 | 当前对象或当前选择能做的操作 | 复制选中的几行 |
| 屏幕右上角的状态项 | 不必先打开主窗口的轻量操作 | 打开一份空白草稿 |

**入口可以有好几个，业务动作只写一份。** 例如右键点了未选中的 B 行，原选区还在 A。先定义是处理 B 还是对原选区批量操作，再把明确的条目 ID 交给同一个函数。菜单打开后列表若被重新排序，索引可能已经指向别的条目。

## 六、<span id="cocoa-demo">从 UIViewController 过来，手写一个 AppKit 窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果习惯 `AppDelegate → UIWindow → UIViewController` 这条路，先单独做一个计数器。按按钮时计数加一，把断点放在 `increment(_:)` 里，顺着 `sender.window` 往上找窗口。

**另建一个原生 Mac App，产品名用 `Counter`，从 SwiftUI 模板开始，保持没有主故事板。** 将生成的应用入口文件替换为下文 `CounterApp.swift`，新增 `CounterController.swift`。模板的 `ContentView.swift` 可以留着不用。不要把这两段直接加到 LineDesk 的应用入口旁边。

### 6.1、<span id="appkit-controller">控制器、控件和 Auto Layout</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<details>
<summary>Swift + AppKit｜CounterController.swift，按钮计数</summary>

```swift
import AppKit

final class CounterController: NSViewController {

    private var count = 0
    private let label = NSTextField(labelWithString: "点了 0 次")

    override func loadView() {
        let root = NSView()
        let button = NSButton(title: "加一次",
                              target: self,
                              action: #selector(increment(_:)))
        let stack = NSStackView(views: [label, button])
        stack.orientation = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: root.centerYAnchor)
        ])
        view = root
    }

    @objc private func increment(_ sender: NSButton) {
        count += 1
        label.stringValue = "点了 \(count) 次"
    }
}
```

</details>

- `loadView()` 负责创建根视图，最后明确赋给 `view`。此处完全手写视图，创建过程中直接用局部变量 `root`。尚未赋值就反过来访问 `self.view`，可能再次触发加载。
- `NSTextField(labelWithString:)` 创建用作标签的文本控件。按钮把 `self` 作为接收者，`#selector` 描述消息签名，`@objc` 让方法能经由 OC 的消息机制被调用。
- `NSStackView` 根据子控件固有尺寸排布。把作为子视图的 `stack` 的 `translatesAutoresizingMaskIntoConstraints` 关闭，再用两条约束把它居中。拖动窗框时无需重新计算屏幕宽度。

### 6.2、<span id="appkit-entry">从 main 到 showWindow</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<details>
<summary>Swift + AppKit｜CounterApp.swift，启动并显示窗口</summary>

```swift
import AppKit

@main
@MainActor
final class CounterApp: NSObject,
                        NSApplicationDelegate {

    private var controller: NSWindowController?

    static func main() {
        let app = NSApplication.shared
        let delegate = CounterApp()
        app.delegate = delegate
        withExtendedLifetime(delegate) {
            app.run()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let item = NSMenuItem()
        menu.addItem(item)
        let appMenu = NSMenu(title: "计数器")
        appMenu.addItem(withTitle: "退出计数器",
                        action: #selector(NSApplication.terminate(_:)),
                        keyEquivalent: "q")
        item.submenu = appMenu
        NSApp.mainMenu = menu

        let window = NSWindow(contentViewController: CounterController())
        window.title = "计数器"
        window.styleMask = [.titled, .closable, .resizable, .miniaturizable]
        window.setContentSize(NSSize(width: 360,
                                     height: 220))
        window.contentMinSize = NSSize(width: 220,
                                       height: 140)
        window.center()

        let owner = NSWindowController(window: window)
        controller = owner
        owner.showWindow(nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}
```

</details>

按 `⌘R` 后应出现「计数器」。点两次显示「点了 2 次」，拖动窗口边缘，按钮和文字仍居中。标题栏的红色按钮关闭唯一窗口，应用代理返回 `true`，应用请求退出。这个例子只建立了退出菜单，不会凭空出现「文件 → 新建」。

**有三个持有关系容易漏。**

- `NSApplication` 的 `delegate` 是弱引用。这里使用局部变量创建代理，显式让它活到 `app.run()` 返回。
- `controller` 是代理的强属性。若只在启动方法里临时创建窗口控制器，方法结束后可能找不到负责管理窗口的对象。多窗时需要由文档或集合分别管理，并在真正关闭后移除。
- 窗口管理内容控制器，控制器管理视图。手动管理裸 `NSWindow` 时还要核对 [`isReleasedWhenClosed`](https://developer.apple.com/documentation/appkit/nswindow/isreleasedwhenclosed)。已由 [`NSWindowController`](https://developer.apple.com/documentation/appkit/nswindowcontroller) 管理时，按其窗口生命周期处理，别再套一套手动释放逻辑。

**已经有 SwiftUI 入口怎么办？** 保留原来的 `@main struct LineDeskApp: App`。确实需要接收应用事件时，用 [`@NSApplicationDelegateAdaptor`](https://developer.apple.com/documentation/swiftui/nsapplicationdelegateadaptor) 接入代理。例如在 `LineDeskApp` 的属性区声明 `@NSApplicationDelegateAdaptor(LaunchObserver.self) private var observer`，再加下面这个类型。不要在代理里再次调用 `run()`。

<details>
<summary>Swift + AppKit｜LaunchObserver.swift，观察进程启动</summary>

```swift
import AppKit

final class LaunchObserver: NSObject,
                            NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        print("进程完成启动")
    }
}
```

</details>

试着连开三扇窗。控制台的这条启动日志应只出现一次。窗口级初始化继续放在各自视图或窗口控制器里。

### 6.3、<span id="objc">换成 OC 看相同的 Target-Action</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

这是上面计数器的 **OC 控制器版本**，可作为独立的 `.m` 示例阅读。用来对照控件和消息写法。它省去了居中外壳，也没有创建另一套应用入口。与同名 Swift 控制器二选一。

<details>
<summary>Objective-C + AppKit｜CounterController.m，按钮计数</summary>

```objective-c
#import <AppKit/AppKit.h>

@interface CounterController : NSViewController
@property(nonatomic, assign) NSInteger count;
@property(nonatomic, strong) NSTextField *label;
@end

@implementation CounterController

- (void)loadView {
    self.label = [NSTextField labelWithString:@"点了 0 次"];
    NSButton *button = [NSButton buttonWithTitle:@"加一次"
                                          target:self
                                          action:@selector(increment:)];
    NSStackView *stack = [NSStackView stackViewWithViews:@[self.label, button]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.spacing = 12;
    self.view = stack;
}

- (void)increment:(NSButton *)sender {
    self.count += 1;
    self.label.stringValue = [NSString stringWithFormat:@"点了 %ld 次", (long)self.count];
}

@end
```

</details>

`[NSButton buttonWithTitle:target:action:]` 中的 `@selector(increment:)` 有一个冒号，对应 Swift 的 `#selector(increment(_:))`。更新标签用 `stringValue`。如果你在现有 OC 工程接入这个控制器，把 `@interface` 移到同名头文件，让建窗方能导入声明，再把控制器交给 `NSWindow` 的 `contentViewController`。

## 七、<span id="layout">窗口大小会变，侧栏、列表和鼠标坐标怎么办</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<span id="size">初始大小、最小大小和恢复大小</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 想做的事 | 处理方式 | 验证方法 |
| --- | --- | --- |
| 第一次开窗有适合阅读的大小 | 场景上写 `.defaultSize(width:height:)` | 用新窗口观察。系统恢复的旧尺寸可能优先 |
| 缩小时仍能看到操作按钮 | 内容设合理最小尺寸，再检查布局优先级与工具栏溢出 | 把窗口拖到最窄，验证长文案和不同语言 |
| 候选按钮横排太宽时改为竖排 | `ViewThatFits(in: .horizontal)` 放横排和竖排候选 | 确保横排不会靠截断文字假装能放下 |
| AppKit 中设内容区大小 | `window.setContentSize(_:)`、`contentMinSize` | 区分内容区和含标题栏的窗框 |
| 恢复手写窗口的位置 | 由 AppKit 窗口设置稳定的 `setFrameAutosaveName(_:)` | 两个独立窗口别共用一份尺寸标识 |

iOS 上根据当前容器布局的经验可以保留。桌面还要多做一次测试，把窗口拖到另一台显示器再改宽度。`NSScreen.main` 不一定是目标窗口所在的屏幕。需要屏幕信息就从 `window.screen` 取，需要布局就量内容容器。字号、边距用点表示，位图尺寸才考虑点到像素的换算。

### 7.2、<span id="sidebar">一个可以搜索的侧栏与详情</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

单独练习时将 LineDesk 的 `WindowGroup` 内的 `ContentView()` 暂时改为 `SidebarLab()`，加入下列代码。原文菜单这时没有绑定来源，会置灰。练完换回 `ContentView()`。

<details>
<summary>SwiftUI｜SidebarLab.swift，侧栏搜索与选择</summary>

```swift
import SwiftUI

struct SidebarLab: View {

    private let rows = ["上海", "杭州", "苏州"]
    @State private var selection: String?
    @State private var keyword = ""

    var body: some View {
        let visible = rows.filter {
            keyword.isEmpty || $0.contains(keyword)
        }

        NavigationSplitView {
            List(visible,
                 id: \.self,
                 selection: $selection) { city in
                Text(verbatim: city)
            }.searchable(text: $keyword)
                .navigationTitle("城市")
        } detail: {
            if let selection,
               visible.contains(selection) {
                Text(verbatim: "当前选择「\(selection)」")
            } else {
                ContentUnavailableView("请选择一个可见城市",
                                       systemImage: "sidebar.left")
            }
        }.frame(minWidth: 560,
                minHeight: 300)
    }
}
```

</details>

先选「杭州」，搜索「上」。右边不应继续展示一项看不见的内容。清空搜索，「杭州」仍在原始数组中，可以重新显示。这里故意保留选择值。希望过滤时永久取消选择，就在过滤条件变化时主动校验并清空它。

示例里城市名唯一且不改名，才能用 `\.self`。若列表有两个同名联系人，用稳定的业务 ID。排序、过滤、增删都可能改变行号。多选通常用 `Set<Item.ID>`，执行删除前再和当前可操作集合求交集。

### 7.3、<span id="mouse">从手指点击换成鼠标点击和悬停</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`NSEvent.locationInWindow` 给的是窗口坐标。你在一个缩进 40 点的子视图上按下鼠标，直接拿窗口中的 `x` 和子视图按钮范围比较，就会偏掉那段距离。把下面的类加进 Counter，再把 `let root = NSView()` 换成 `let root = PointView()`，点按钮外面的空白处。

<details>
<summary>Swift + AppKit｜PointView.swift，鼠标坐标转换</summary>

```swift
import AppKit

final class PointView: NSView {

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow,
                            from: nil)
        print("窗口",
              event.locationInWindow,
              "本地",
              point,
              "向下为正",
              isFlipped)
    }
}
```

</details>

- [`NSView.isFlipped`](https://developer.apple.com/documentation/appkit/nsview/isflipped) 默认是 `false`，通常原点在左下角，`y` 向上增加。翻转视图一般按左上方起算，`y` 向下增加。可以重写这个只读属性返回 `true`，然后再点一次。
- `convert(_:from: nil)` 把窗口基准坐标转到当前视图。来自屏幕的点先经 `window.convertPoint(fromScreen:)`。多显示器还可能产生负的屏幕坐标。不要写死「屏幕高度减去 y」。
- SwiftUI 仅做悬停提示可用 `.onHover`，需要连续位置时看 `.onContinuousHover`。AppKit 用 `NSTrackingArea` 时，更新跟踪区域要移除旧区域，避免反复叠加。
- 自定义 `keyDown(with:)` 时，只消费自己明确处理的事件，其余传给 `super`。编辑文本时优先尊重系统文本输入、输入法和现有快捷键。

### 7.4、<span id="panel">Sheet、独立窗口和弹窗如何选择</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 情况 | 首选 | 操作范围 |
| --- | --- | --- |
| 从 A 导出文件，B 还要继续工作 | 附着在 A 的 sheet | 限制 A 的交互，B 继续可用 |
| 一直对照原文和参考资料 | 独立窗口或检查器 | 允许并排查看、切换和调整大小 |
| 点工具栏按钮，临时选择格式 | `popover` | 从触发点出现，收起后返回原操作 |
| 删除多条记录需要确认 | 有明确对象和数量的确认框 | 区分取消与破坏性按钮，取消不改变选择 |
| 全局修改忽略大小写 | `Settings` | 同一应用的各窗口读取相同偏好 |

AppKit 的 `NSOpenPanel`、`NSSavePanel` 或 `NSAlert` 都能依附于明确的父窗口。已有发起按钮时，优先从 `sender.window` 往上找，别等异步任务结束才读一次可能已经改变的 `keyWindow`。

## 八、<span id="bridge">SwiftUI 和 AppKit 双向混用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<span id="representable">SwiftUI 里放一个 NSSearchField</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

普通搜索先试 `.searchable`。这里特意包一层 [`NSViewRepresentable`](https://developer.apple.com/documentation/swiftui/nsviewrepresentable)，练习平台控件和 SwiftUI 如何双向传值。和 iOS 上的 [UIViewRepresentable 开关示例](../../iosdoc/swiftuidoc/swiftui-相关经验/#ui-17-4) 对照看。

**`NativeSearch.swift`**

<details>
<summary>SwiftUI｜NativeSearch.swift，包装原生搜索框</summary>

```swift
import SwiftUI
import AppKit

struct NativeSearch: NSViewRepresentable {

    @Binding var text: String

    func makeCoordinator() -> Coordinator {
        return Coordinator(value: $text)
    }

    func makeNSView(context: Context) -> NSSearchField {
        let field = NSSearchField()
        field.placeholderString = "按原文筛选"
        field.delegate = context.coordinator
        return field
    }

    func updateNSView(
        _ field: NSSearchField,
        context: Context
    ) {
        context.coordinator.value = $text
        if field.stringValue != text {
            field.stringValue = text
        }
    }

    @MainActor
    final class Coordinator: NSObject,
                             NSSearchFieldDelegate {

        var value: Binding<String>

        init(value: Binding<String>) {
            self.value = value
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSSearchField else {
                return
            }
            value.wrappedValue = field.stringValue
        }
    }
}
```

</details>

**`SearchLab.swift`** 加入同一个 target，在 `WindowGroup` 里暂放 `SearchLab()`。

<details>
<summary>SwiftUI｜SearchLab.swift，绑定与清空输入</summary>

```swift
import SwiftUI

struct SearchLab: View {

    @State private var query = ""

    var body: some View {
        VStack {
            NativeSearch(text: $query)
            Text(verbatim: "收到的关键字「\(query)」")
            Button("清空") {
                query = ""
            }
        }.padding()
            .frame(minWidth: 320)
    }
}
```

</details>

输入「杭州」，下面应同步显示。点「清空」，搜索框也要跟着清空。试着用拼音连续输入，再回到中间修改。

| 方向 | 经过哪里 | 为什么这样写 |
| --- | --- | --- |
| 初次创建 | `makeNSView` | 装代理和固定配置，避免每次更新重复绑定 |
| SwiftUI 改控件 | `updateNSView` | 同步最新绑定，值不同才写回，减少无意义的光标跳动 |
| 控件改 SwiftUI | `Coordinator.controlTextDidChange` | 通过绑定写回同一份状态 |
| 结束使用 | 必要时实现 `dismantleNSView` | 取消自行注册的通知、观察和任务 |

不要在 `updateNSView` 里强改 SwiftUI 管理的 `frame`。也别在每次键入时强制格式化整个字符串。需要外部模型同时改文字时，先检查字段编辑器的 `hasMarkedText()`，明确组合输入期间是暂存外部改动还是让用户完成输入后再合并。示例只演示普通输入与按钮清空。

### 8.2、<span id="hosting">反过来，在 AppKit 窗口里放 SwiftUI</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

保留 Counter 的 `CounterApp`，给它加入上一节两个搜索类型和以下函数。将建窗那一行的 `CounterController()` 换成 `makeSearchController()`。主菜单、窗口大小和退出策略仍由 Counter 决定。

<details>
<summary>Swift + AppKit｜安装 NSHostingController</summary>

```swift
import AppKit
import SwiftUI

@MainActor
func makeSearchController() -> NSViewController {
    return NSHostingController(rootView: SearchLab())
}
```

</details>

整个内容控制器交给 [`NSHostingController`](https://developer.apple.com/documentation/swiftui/nshostingcontroller)，只嵌一小块视图用 [`NSHostingView`](https://developer.apple.com/documentation/swiftui/nshostingview)。若要包装一个已有的 `NSViewController` 交给 SwiftUI，换用 `NSViewControllerRepresentable`。要点是让父层负责布局，双方通过明确的数据入口沟通。

## 九、<span id="file-lab">导入一份文本，导出一份结果</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

回到[四文件版 LineDesk](#line-lab)，恢复 `ContentView()`。以下实验只读取纯文本，把结果另存。**练习时选择新文件名，若系统问是否替换原文件，先取消。** 普通草稿窗没有自动保存和关闭确认，别拿唯一一份重要文件试手。

### 9.1、<span id="sandbox-setup">App Sandbox 在哪里开，允许访问什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 `TARGETS → LineDesk → Signing & Capabilities` 检查 [**App Sandbox**](https://developer.apple.com/documentation/xcode/configuring-the-macos-app-sandbox)。缺少时通过 `+ Capability` 添加。找到 `File Access → User Selected File`，本次选 `Read/Write`。只做导入的应用可以选 `Read Only`。不用为这个实验开启整盘访问，也不用关闭沙盒。

| 问题 | 例子 | 去哪里找答案 |
| --- | --- | --- |
| 代码打算干什么 | 读取、导出、长期重开 | 先画清文件流向 |
| 应用签了哪些能力 | 用户选取的文件允许读写 | target 的 Capabilities、实际签名内的 entitlements |
| 这一次能用哪个文件 | 用户在系统面板中选了 `去重练习.txt` | 本次授权的 URL 和作用域 |
| 文件本身是否允许该操作 | 只读卷、文件被移走、目标目录受限 | 实际读写错误和文件状态 |
| 涉及麦克风等隐私资源吗 | 本练习不涉及 | 对应能力、用途说明和系统隐私授权分别核对 |

**知道路径不代表获得访问权。** 把同一个外部文件路径写进字符串，再用 `URL(fileURLWithPath:)` 拼回去，不能恢复用户当初授予的权限。测试时最好选择应用容器之外的练习文件。完整说明见 [Apple 沙盒文件访问](https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox)。

### 9.2、<span id="read">从系统选择器拿到 URL，读完再停止访问</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**新增 `TextReader.swift`。** 这里的 `read(_:)` 专门接收 SwiftUI [`fileImporter`](<https://developer.apple.com/documentation/swiftui/view/fileimporter(ispresented:allowedcontenttypes:oncompletion:)>) 返回的安全作用域 URL。应用自己容器里的普通文件可以直接走 `decodeFile(_:)`。

<details>
<summary>Swift｜TextReader.swift，受限访问与读取</summary>

```swift
import Foundation

actor TextReader {

    func read(_ url: URL) throws -> String {
        guard url.startAccessingSecurityScopedResource() else {
            throw CocoaError(.fileReadNoPermission)
        }
        defer {
            url.stopAccessingSecurityScopedResource()
        }

        return try decodeFile(url)
    }

    func decodeFile(_ url: URL) throws -> String {
        let info = try url.resourceValues(forKeys: [.isRegularFileKey])
        guard info.isRegularFile == true else {
            throw CocoaError(.fileReadUnsupportedScheme)
        }

        let limit = 64 * 1024
        let handle = try FileHandle(forReadingFrom: url)
        defer {
            try? handle.close()
        }

        var data = Data()
        while data.count <= limit {
            try Task.checkCancellation()
            let remaining = limit + 1 - data.count
            guard let part = try handle.read(upToCount: remaining),
                  !part.isEmpty else {
                break
            }
            data.append(part)
        }

        guard data.count <= limit else {
            throw CocoaError(.fileReadTooLarge)
        }
        guard let text = String(data: data,
                                encoding: .utf8) else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }

        return text
    }
}
```

</details>

- 先拿访问权，成功后用 `defer` 成对释放。若把 `defer` 写在选择器回调里，再从里面启动异步读取，回调结束时可能文件还没读。把开始、读取和停止放在同一个函数，异常和提前返回也能走到释放逻辑。
- 先确认是普通文件，再用 `FileHandle` 分段读取。上限 64 KiB，最多再取 1 字节用来识别超限。恰好达到上限仍可导入。扩展名和选择器的类型过滤都无法保证内容真是 UTF-8。
- `actor` 把这段工作与主界面隔离。内部仍是同步的文件读操作。取消检查只能在代码重新取得执行机会时生效。这个小实验不覆盖网络卷、大文件、跨进程同时编辑和云端占位文件。
- 原生 `NSOpenPanel`、`NSSavePanel` 以及书签解析得到的 URL 有各自的授权约定。移植代码前先查交付 URL 的 API，别把这段专用于 SwiftUI 导入回调的检查套到所有路径上。

### 9.3、<span id="export">导出用的 FileDocument</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**新增 `PlainText.swift`。** [`FileDocument`](https://developer.apple.com/documentation/swiftui/filedocument) 要求说明支持的类型，以及文件和模型如何互相转换。这里用 [**Uniform Type Identifiers**](https://developer.apple.com/documentation/uniformtypeidentifiers) 的 `.plainText`，写出内容固定为 UTF-8。

<details>
<summary>SwiftUI｜PlainText.swift，文档和 UTF-8 字节</summary>

```swift
import SwiftUI
import UniformTypeIdentifiers

nonisolated struct PlainText: FileDocument {

    static var readableContentTypes: [UTType] {
        return [.plainText]
    }

    var text: String

    init(text: String = "") {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let decoded = String(data: data,
                                   encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        text = decoded
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}
```

</details>

这个类型可以被文件系统相关代码调用，不持有界面对象。显式写 `nonisolated`，让它在默认隔离为 `MainActor` 的项目里也能用于非界面工作。`FileWrapper` 描述要写出的内容，真正的目标由系统保存面板决定。这里只导出文件，读取构造器留给[文档实验](#document)使用。

### 9.4、<span id="file-actions">把选择器和保存面板接到当前窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**新增 `FileActions.swift`。** 子视图要把读入内容传回原文，所以收 `@Binding`。导出只需要读结果，给普通的 `String`。点「导出…」才生成这一次要保存的快照。

<details>
<summary>SwiftUI｜FileActions.swift，导入与导出</summary>

```swift
import SwiftUI
import UniformTypeIdentifiers

struct FileActions: View {

    @Binding var source: String
    let output: String

    @State private var importing = false
    @State private var exporting = false
    @State private var pendingURL: URL?
    @State private var snapshot = PlainText()
    @State private var message = ""
    @State private var failed = false

    var body: some View {
        HStack {
            Button("导入…") {
                importing = true
            }.disabled(!source.isEmpty || pendingURL != nil)
                .help("请在空白窗口导入 UTF-8 文本，最大 64 KiB")

            Button("导出…") {
                snapshot = PlainText(text: output)
                exporting = true
            }.disabled(output.isEmpty || pendingURL != nil)

            if pendingURL != nil {
                ProgressView().controlSize(.small)
            }
        }.fileImporter(isPresented: $importing,
                       allowedContentTypes: [.plainText]) { result in
            do {
                pendingURL = try result.get()
            } catch {
                report(error.localizedDescription)
            }
        }.task(id: pendingURL) {
            guard let url = pendingURL else {
                return
            }
            defer {
                pendingURL = nil
            }

            do {
                let text = try await TextReader().read(url)
                try Task.checkCancellation()
                guard source.isEmpty else {
                    report("已有新输入。请新建窗口再导入。")
                    return
                }
                source = text
            } catch {
                if !Task.isCancelled {
                    report("请选取 64 KiB 以内的 UTF-8 文本。\n" + error.localizedDescription)
                }
            }
        }.fileExporter(isPresented: $exporting,
                       document: snapshot,
                       contentType: .plainText,
                       defaultFilename: "去重结果.txt") { result in
            if case .failure(let error) = result {
                report(error.localizedDescription)
            }
        }.alert("文件操作未完成",
                isPresented: $failed) {
            Button("知道了",
                   role: .cancel) {}
        } message: {
            Text(verbatim: message)
        }
    }

    private func report(_ detail: String) {
        message = detail
        failed = true
    }
}
```

</details>

**最后改一处 `ContentView.swift`。** 找到「填入示例」和 `Spacer()` 之间的位置，插入下面两行。原来的 `Spacer()` 和 `Toggle` 都保留。

<details>
<summary>SwiftUI｜把文件按钮接入 ContentView</summary>

```swift
FileActions(source: $source,
            output: output)
```

</details>

现在 LineDesk 的同一个 target 里应有下面七个文件。检查有没有漏掉文件、重复粘贴入口、或者把刚才的计数器也选进来。

| 文件 | 看到什么就查它 |
| --- | --- |
| `LineDeskApp.swift` | 窗口组、设置、命令注册 |
| `ContentView.swift` | 原文、预览、局部开关和布局 |
| `UniqueLines.swift` | 确定哪些行相同、保留哪一行 |
| `LineCommands.swift` | 菜单、快捷键、焦点绑定 |
| `TextReader.swift` | 安全作用域、文件上限、解码、关闭句柄 |
| `PlainText.swift` | 纯文本类型、导出字节与文档读入 |
| `FileActions.swift` | 导入、导出、忙碌反馈、错误提示和回填 |

### 9.5、<span id="file-test">拿随文样本核对成功、取消和错误</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 [`去重练习.txt`](./assets/去重练习.txt) 练习。网页中点开如果显示纯文本，先把它保存为 UTF-8 的 `.txt` 文件。也可以在纯文本编辑器中照着输入，第四行和第六行之间留一个空行。

<details>
<summary>样本｜七行输入，含一行空白</summary>

```text
Swift
AppKit
Swift
swift

杭州
杭州
```

</details>

| 操作 | 预期结果 | 若不符合先查 |
| --- | --- | --- |
| 新建空白窗口，点导入，再取消 | 没有错误弹窗，仍能点导入 | 是否把忙碌状态绑在了打开面板的动作上 |
| 保持区分大小写，导入样本 | 依次为 `Swift`、`AppKit`、`swift`、`杭州` | 空行自动略去，顺序按第一次出现 |
| 打开「忽略大小写」 | 依次为 `Swift`、`AppKit`、`杭州` | 菜单设置键与内容视图的键是否一致 |
| 已经有原文，再想导入另一份 | 导入置灰，按 `⌘N` 后可在空白窗口导入 | 这是防覆盖条件，和磁盘权限无关 |
| 导出为全新的 `结果.txt`，用纯文本编辑器打开 | 看到右侧结果，共三行，原文件仍有重复行 | 传给 `PlainText` 的是 `output` 还是 `source` |
| 新建空白窗口，选取超过 64 KiB 的纯文本 | 提示失败，不截断冒充成功，仍能再导入 | 按 UTF-8 字节数检查上限 |
| 选择不能按 UTF-8 解码的普通文本 | 提示失败，原文仍为空 | 文件名后缀不能证明编码 |

本例使用仅提供 `onCompletion` 的[导入](<https://developer.apple.com/documentation/swiftui/view/fileimporter(ispresented:allowedcontenttypes:oncompletion:)>)和[导出](<https://developer.apple.com/documentation/swiftui/view/fileexporter(ispresented:document:contenttype:defaultfilename:oncompletion:)>)重载。用户取消时，展示标记会复位，完成回调不会执行。所以用 `pendingURL` 区分「正在挑选」和「正在读取」。导出成功时系统已经写完，不需要在回调里再写一遍。

## 十、<span id="document">文件路径、长期授权和真正的文档编辑器</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<span id="file-choice">应用究竟需要保存什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 场景 | 建议保存 | 不合适的做法 |
| --- | --- | --- |
| 每次启动沿用去重规则 | `UserDefaults` 中的小型偏好 | 序列化整个控件 |
| 用户选择「导入副本」 | 内容副本或应用自己的模型，放应用支持目录 | 每次都重新依赖原文件 |
| 用户选择「下次继续处理这个外部目录」 | 安全作用域书签和可供展示的名称 | 只存 `url.path` 就承诺重启可访问 |
| 缩略图和能重新生成的索引 | `Caches` 目录 | 把不可丢的数据当缓存 |
| 用户打开一个文件，修改后希望原处保存 | `DocumentGroup` 或 [`NSDocument`](https://developer.apple.com/documentation/appkit/nsdocument) | 用普通窗口的 `onDisappear` 猜测保存时机 |
| 账号凭据 | [**Keychain**](https://developer.apple.com/documentation/security/keychain-services) | 以明文放偏好或日志 |

查找持久目录时用系统 API，例如 `URL.applicationSupportDirectory`。它给出当前进程环境中的位置。要在其下再建产品目录，先创建再写入。不要硬编码某台电脑的用户名或沙盒容器路径。打包进去的只读模板用 `Bundle.main.url(forResource:withExtension:)` 查找，编辑前复制到可写位置。

### 10.2、<span id="bookmark">退出后还想打开原来的外部文件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**只有明确需要再次操作原件，才持久化访问授权。** 先按 [Apple 书签权限说明](https://developer.apple.com/documentation/professional-video-applications/enabling-security-scoped-bookmark-and-url-access) 核对应用级 `com.apple.security.files.bookmarks.app-scope` 等相关能力，再处理下图中的失败分支。书签数据具有授权意义，不输出到日志。

```mermaid
flowchart TD
    A["用户选择文件并授予访问权"] --> B["创建安全作用域书签"]
    B -->|创建成功| C["保存书签 Data"]
    B -->|失败| R["保留内容，提示重选"]
    C --> D["再次启动后解析书签"]
    D -->|失败| R
    D -->|成功| E{"能开始访问吗？"}
    E -->|否| R
    E -->|是| F{"书签已过期吗？"}
    F -->|是| G["重建并更新书签"]
    F -->|否| H["读写并处理错误"]
    G -->|成功| H
    G -->|失败| I["标记需要重新授权"]
    H --> J["停止本次访问"]
    I --> J
    R -->|用户愿意重新选择| A
```

创建用 `url.bookmarkData(options: .withSecurityScope, …)`，解析用 `URL(resolvingBookmarkData:options:relativeTo:bookmarkDataIsStale:)` 并带 `.withSecurityScope`。解析成功时仍要检查 `isStale`，有效访问期内刷新。每次成功的 `startAccessingSecurityScopedResource()` 都配一次 `stopAccessingSecurityScopedResource()`。书签解析成功仍可能读写失败，例如外置盘拔掉了。允许用户重新定位或忘记授权。

### 10.3、<span id="document-group">另做一版能新建、打开和保存的编辑器</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

前面的去重工具把外部文件当输入，用户点导出才写一份结果。如果需求改成「打开 `日记.txt`，编辑后按 `⌘S` 保存它」，文件就具有持续身份。另建一个 `DocumentLab` 原生 Mac App，沿用[`PlainText.swift`](#export) 和用户选取文件读写能力。把模板入口换为以下内容。

<details>
<summary>SwiftUI｜DocumentLab.swift，文档编辑器</summary>

```swift
import SwiftUI

@main
struct DocumentLab: App {

    var body: some Scene {
        DocumentGroup(newDocument: PlainText()) { file in
            TextEditor(text: file.$document.text)
                .padding()
                .frame(minWidth: 400,
                       minHeight: 260)
        }
    }
}
```

</details>

- 先用 `⌘N` 创建空白文档，输入两行，`⌘S` 选一个新的文件名。关闭后用 `⌘O` 重新打开，检查内容。
- `file.$document.text` 直接绑定到当前文档的数据。不同文档有不同的内容，系统能参与新建、打开、保存及文档生命周期。参考 [`DocumentGroup`](https://developer.apple.com/documentation/swiftui/documentgroup)。
- 文档编辑可能触发自动保存。练习只用副本。这个简化类型按 UTF-8 读写整个文件，既不保留富文本格式，也没有沿用 `TextReader` 的大小限制。
- 要让用户在访达的「打开方式」里找到应用，还需在 target 的 `Info → Document Types` 声明可处理的类型和角色，例如 `public.plain-text`、`Editor`。系统已有的纯文本类型不必再声明成自己的新类型。双击默认打开哪个程序还取决于系统关联和用户选择。

### 10.4、<span id="async">为什么加了 Task，界面还是卡</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在主执行器上下文里创建的 `Task { … }` 可以继承当前隔离。若开头就同步读完一个大文件，再进行复杂文本处理，界面仍会停顿。`await` 表示这里可能挂起，不能单凭它判断在哪个线程计算。

- 本文导入把同步读取放进单独的 `TextReader` actor。视图通过 `.task(id:)` 关联读取任务，离开时请求取消。拿到内容后再检查取消和新输入，避免晚回来的数据覆盖用户刚输入的字。
- `UniqueLines.keepFirst` 是同步函数。声明 `nonisolated` 没有自动把计算送到后台。当前版本每次修改都会重算，手工粘贴没有 64 KiB 上限。大文本要先分析实际耗时，再做分批处理和取消。
- 自己扩展为异步搜索时，给每次请求一个版本号。A 先发，B 后发，B 先回时只显示 B。A 最后回来也要检查版本。取消和拒绝旧结果解决两个问题。
- 深入看 [Swift 的 MainActor](../../iosdoc/swiftdoc/swift相关经验/#MainActor)、[actor 入门](../../iosdoc/swiftdoc/swift相关经验/#Actor入门) 与 [SwiftUI 搜索防抖](../../iosdoc/swiftuidoc/swiftui-相关经验/#ui-13-1)。

## 十一、<span id="desktop">菜单栏小工具、访达与桌面交互</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 11.1、<span id="menu-extra">屏幕右上角放一个随时可用的入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

左上角「文件」「编辑」那一排是当前应用的菜单，右上角常驻的图标属于另一种入口。SwiftUI 可用 [`MenuBarExtra`](https://developer.apple.com/documentation/swiftui/menubarextra)，AppKit 可用 `NSStatusBar` 创建 `NSStatusItem` 并由应用持有它。

另建 `MenuLab` 原生 Mac App，替换应用入口。这里保留普通应用身份，先理解同一工具窗怎么重复使用。

<details>
<summary>SwiftUI｜MenuLab.swift，菜单栏与固定窗口</summary>

```swift
import SwiftUI

@main
struct MenuLab: App {

    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        Window("小工具",
               id: "tool") {
            Text("这是同一扇工具窗").padding(32)
        }

        MenuBarExtra("小工具",
                     systemImage: "text.badge.plus") {
            Button("显示小工具") {
                openWindow(id: "tool")
            }
            Button("退出") {
                NSApp.terminate(nil)
            }
        }
    }
}
```

</details>

- 运行后，点右上角图标，再选「显示小工具」。连续操作三次，检查窗口菜单，应该只看到一扇工具窗。把它拉到别处，再次打开，观察原位置。
- 想改成点击图标直接展开一块交互区域，可在 `MenuBarExtra` 上加 `.menuBarExtraStyle(.window)`，把内容换成表单。短命令列表保持默认菜单即可。
- 只保留状态项时，可评估 `Info.plist` 的 [`LSUIElement`](https://developer.apple.com/documentation/bundleresources/information-property-list/lsuielement)（Application is agent）。这会影响程序坞和切换应用的体验。先做好退出、设置和召回入口，别把唯一能找回应用的入口藏掉。
- 登录时自动打开是另一个需求。MacOS 13 起可看 [`SMAppService`](https://developer.apple.com/documentation/servicemanagement/smappservice)，由用户主动开启，界面按系统返回状态显示，处理等待批准、关闭和注册失败。加了状态项不等于开机启动。

### 11.2、<span id="finder">怎么把导出结果交回访达</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

想给成功导出增加「在访达中显示」，先把 `FileActions` 的成功结果 URL 存到该视图的 `@State private var exportedURL: URL?`。在文件顶部加 `import AppKit`，将原有 `fileExporter` 完成闭包里的 `if case .failure` 换成下面的分支。

<details>
<summary>SwiftUI｜保存上次导出的 URL</summary>

```swift
switch result {
case .success(let url):
    exportedURL = url
case .failure(let error):
    report(error.localizedDescription)
}
```

</details>

随后在该视图的 `HStack` 内增加按钮。练习时把主窗拉宽，正式工具可以把这项次要操作放到工具栏溢出菜单，避免挤压编辑区。

<details>
<summary>SwiftUI｜在访达中定位上次导出</summary>

```swift
if let exportedURL {
    Button("显示上次导出") {
        NSWorkspace.shared.activateFileViewerSelecting([exportedURL])
    }
}
```

</details>

这里请求访达定位文件。原件被移动或删除时，旧位置可能已经失效。要进一步打开它，可看 [`NSWorkspace`](https://developer.apple.com/documentation/appkit/nsworkspace)。要继续读取原件，仍要判断[访问授权](#bookmark)。

### 11.3、<span id="edit">复制、拖放和撤销各自承诺了什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 用户动作 | 从哪里入手 | 容易漏掉的验证 |
| --- | --- | --- |
| 选中两行，按 `⌘C` | 先用系统可选文本或文本视图的复制能力 | 选了两行就只复制这两行 |
| 点「复制全部结果」 | 明确点击后用 [`NSPasteboard`](https://developer.apple.com/documentation/appkit/nspasteboard) 写入字符串 | 写入前先判断结果有内容，清空剪贴板会影响其他应用 |
| 拖一段文字到窗口 | SwiftUI 的 `.draggable` 和拖放目标，传递可转换的数据 | 处理不支持的类型和多条数据，完成前不要报告成功 |
| 从访达拖入文件 | 验证类型、数量、大小与访问期限 | 临时副本可能只在回调期可用，需要保留就及时复制到自己的可写位置 |
| 输入错误，按 `⌘Z` | 先保留系统编辑器的撤销能力 | 确认撤销的是当前文档的上一步 |
| 批量替换了 500 行 | 使用 [`UndoManager`](https://developer.apple.com/documentation/foundation/undomanager) 登记能还原的模型修改并设置操作名 | 让用户一次撤销整批，重做时恢复相同结果 |

去重实验右侧保持只读有个直接好处。切换大小写规则只影响预览，原文的编辑历史不用跟着重写。如果添加「用结果覆盖原文」，就要把它当成一次可撤销的编辑操作。

### 11.4、<span id="accessibility">明暗外观、本地化和键盘操作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 保留系统标题栏和可见的窗口标题，多窗口最好显示能区分内容的名称。两个「逐行去重」窗口是教学用的，正式版可用当前文件名或草稿名。
- 优先用 `.primary`、`.secondary`、`.background` 和 AppKit 的语义色。观察运行期间切换系统明暗、提高对比度和减少透明度后的旧窗口。选中背景上的文字也要可读。
- 界面文案进 [Xcode 字符串目录](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)，例如「导入…」需要翻译。若用户输入的文件内容本身就叫「导入…」，用 `Text(verbatim:)` 原样显示。
- 打开系统键盘导航后，用 `Tab`、`⇧Tab`、空格和 `Esc` 走一次流程。给无文字按钮补可读名称。再用「旁白」检查两个编辑区域能否区分。Mac 布局规范见[为 Mac 设计](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos)。

## 十二、<span id="migration">手里已经有 iOS 工程，哪些代码值得带过来</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 12.1、<span id="boundary">用逐行去重反推模块怎么拆</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 原有代码 | 迁移判断 | 第一次验证 |
| --- | --- | --- |
| 纯 Swift 算法、`Codable` 模型、格式校验 | 先直接共用 | 拿[同一组输入](#algorithm)同时跑两个 target |
| [**Foundation**](https://developer.apple.com/documentation/foundation) 网络层、缓存层 | 核查可用性、目录、钥匙串和沙盒网络能力 | 在打开沙盒的 Mac target 实际请求和读写 |
| OC 模型与业务服务 | 可以保留不依赖 UIKit 的部分 | 检查头文件有无间接导入 UIKit、是否支持 Mac 架构 |
| 通用 SwiftUI 行视图、空态 | 先试编译，再验布局、焦点、输入与多选 | 把窗口拖到最窄，换到深色外观 |
| 推送页面、底部 Tab、全屏弹窗 | 按桌面任务考虑侧栏、独立窗口、sheet | 同时打开两份内容，检查命令目标 |
| `UIApplication.shared`、`UIPasteboard`、`UIImagePickerController` | 把能力留给平台层实现 | 共享层能否在没有 UIKit 时单独编译 |
| 第三方二进制、插件、动态库 | 确认包含 Mac 平台的正确架构和依赖 | 真正链接 Mac target，再从访达启动 Release 包 |

**处理顺序。** 先让 `UniqueLines.swift` 同时勾选两个 target 的成员资格。模块稳定后，可抽成 [**Swift Package**](https://www.swift.org/documentation/package-manager/) 并声明支持平台。桌面层负责窗口、菜单、文件选择和授权。在移动端，同一算法可以由一个导航页面调用。

### 12.2、<span id="compile-conditions">平台判断和版本判断分开写</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下独立例子只演示条件编译，把它放在两端都能看到的 Swift 文件里。`targetEnvironment(macCatalyst)` 要放在普通 iOS 分支前面。

<details>
<summary>Swift｜区分 Mac Catalyst、MacOS 和 iOS</summary>

```swift
enum RunningPlatform {

    static var name: String {
        #if targetEnvironment(macCatalyst)
        return "Mac Catalyst"
        #elseif os(macOS)
        return "MacOS"
        #elseif os(iOS)
        return "iOS"
        #else
        return "其他平台"
        #endif
    }
}
```

</details>

- `#if os(macOS)` 决定当前目标编不编这段源码。`#if canImport(AppKit)` 判断这个模块能否导入。两者回答的问题不同。
- `if #available(macOS 14, *)` 在运行时判断某个系统版本的 API 是否可用。它不能让一个 iOS target 凭空获得 AppKit。
- 同样叫 `arm64`，也可能分别为真机、模拟器、Mac Catalyst 或原生 Mac 构建。只看 CPU 名称，无法确认二进制能不能链接。要看框架声明的平台及其变体。

### 12.3、<span id="bundle">打开一个 .app 看看里面有什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Xcode 的 Products 下找到运行产物，从访达中显示。对 `LineDesk.app` 点右键，选「显示包内容」。这是常见布局，只有真正用到相应内容时才有全部子目录。

<details>
<summary>目录树｜LineDesk.app 的常见布局</summary>

```text
LineDesk.app/
└── Contents/
    ├── Info.plist
    ├── MacOS/
    │   └── LineDesk
    ├── Resources/
    ├── Frameworks/
    └── PlugIns/
```

</details>

`Contents/MacOS/LineDesk` 是可执行文件。`Resources` 放资源和本地化内容，`Frameworks` 可包含随包分发的动态框架，`PlugIns` 可包含应用扩展。`Info.plist` 可能由 Xcode 根据构建设置生成。参考 [Apple 的应用包布局](https://developer.apple.com/documentation/bundleresources/placing-content-in-a-bundle)。

**一个典型的坑。** 在 Xcode 里能从相对路径读出配置，双击应用却失败。先问配置属于哪一类。出厂模板随 target 打包，由 `Bundle` 定位。用户修改后的副本放应用支持目录。外部配置通过选择器取得。启动时的当前工作目录无法替代这三者。发布后再直接往签过名的应用包里改内容，也会破坏签名完整性。

## 十三、<span id="release">从自己跑通到交给另一台 Mac</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 13.1、<span id="capabilities">同样是权限，排查位置不一样</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 现象 | 先看什么 | 再做什么 |
| --- | --- | --- |
| 能选文件，读的时候却失败 | 实际签名能力与 URL 来源 | 确认开始访问和读取的时间顺序，输出错误域和错误码 |
| 能导入，保存面板报错 | `User Selected File` 是否只有只读 | 确认目标卷可写、路径仍有效、用户没有取消 |
| 读取本地文件正常，联网失败 | 沙盒中的 `Outgoing Connections (Client)` | 继续核查网络、服务地址、证书和传输策略 |
| 申请相机、麦克风等能力失败 | 对应资源能力、用途说明、系统隐私授权 | 在系统设置检查用户的选择，拒绝后提供可用的替代路径 |
| 调试包正常，别人的 Mac 启动失败 | Release 配置、平台、架构、动态库、签名和公证 | 让对方保留完整报错，自己在另一账户或机器复现 |

[App Sandbox](https://developer.apple.com/documentation/security/app-sandbox) 约束运行时能访问的资源，[Hardened Runtime](https://developer.apple.com/documentation/security/hardened-runtime) 限制一些可能破坏进程完整性的行为，系统隐私授权还要看资源和用户的决定。它们不能互相替代。只为用到的功能添加能力。

### 13.2、<span id="distribution">Mac App Store 和站外直接分发</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 第一次学习只需本机运行。决定把安装包交给其他人时，再按 [Apple 的分发渠道](https://developer.apple.com/macos/distribution/) 选择签名和交付路径。

| 环节 | Mac App Store | 官网等渠道直接交付 |
| --- | --- | --- |
| 工程能力 | 要求启用 App Sandbox，核对所用能力是否适合商店 | 按功能选择并尽量保留沙盒，核对 Developer ID 的能力支持 |
| 归档 | `Product → Archive`，在 Organizer 选择商店分发 | 同样归档，在 Organizer 选择直接分发流程 |
| 身份 | 按商店分发流程由 Xcode 管理证书和描述文件 | 应用使用 `Developer ID Application`，签名安装包 `.pkg` 使用 `Developer ID Installer` |
| 安全与审核 | 上传到 [**App Store Connect**](https://appstoreconnect.apple.com/)，按商店流程测试、提交审核 | 正确签名嵌套代码，启用 Hardened Runtime 和安全时间戳，提交 Apple 公证 |
| 给用户什么 | 从商店获取 | 提供合适的 `.zip`、`.dmg` 或 `.pkg`，验证最终下载件 |

**签名、公证和审核各管一件事。** 签名用于检查代码身份和完整性。公证是 Apple 对提交软件的自动安全检查。商店还有应用审核流程，商店提交无需另走一遍 Developer ID 公证。参见[公证前提](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)与[自定义公证流程](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow)。

**站外分发的最后一步容易漏。** 采用命令行时可用 `notarytool` 提交并检查结果，等待 `Accepted`，有问题先看日志。通过后用 `stapler` 将票据附到支持的分发对象，便于离线检查。ZIP 可以提交公证，不能直接给 ZIP 贴票。分发 ZIP 时，给其中的 `.app` 贴票后再重新压缩。

### 13.3、<span id="release-check">交付前拿真正要发的包再试一次</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 从实际交付渠道下载最终文件，解压或安装到另一台支持的 Mac。在未启动 Xcode 的情况下从访达打开，确认窗口、菜单和退出入口。
- 保留安全检查，记录 [**Gatekeeper**](https://support.apple.com/guide/security/gatekeeper-and-runtime-protection-sec5599b66df/web) 的原始提示。若失败，从签名、嵌套框架、最低版本、架构和公证结果逐项定位。
- 换一个没有开发机目录和偏好的账户，用中文及带空格的路径导入样本，取消一次，再成功导出一次。重启后验证设置，核对原文和导出文件。
- 如果承诺了多架构或旧系统支持，分别在相应系统和硬件上验证。把部署目标填成 `14.0` 只能表达兼容目标，无法代替真实系统验证。

## 十四、<span id="troubleshoot">遇到问题时，先看现象再找断点</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 14.1、<span id="debug">从 Xcode 到访达，常见错误速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 现象或报错 | 先查什么 | 下一步 |
| --- | --- | --- |
| `No such module 'UIKit'` | 当前编的是原生 Mac target 吗 | 把 UIKit 控件留在移动 target，共用算法抽出去 |
| `No such module 'AppKit'` | Scheme、运行目标、文件所属 target | 检查是否让 iOS target 也编了桌面文件 |
| `'main' attribute can only apply to one type in a module` | 搜索 `@main`，查看 Target Membership | 同一个练习 target 留一个入口，独立实验分开 |
| 找不到 `LineCommands` 或 `resultOnly` 成员 | 是否漏了 `LineCommands.swift`，文件是否进入编译 | 对照[七文件清单](#file-actions) |
| `nonisolated` 不能修饰类型 | 先看编译器版本，再看 Swift 语言模式 | 使用支持类型级隔离声明的工具链，单改最低系统版本无效 |
| 窗口一闪消失，进程还在 | 窗口控制器、应用代理是谁持有 | 在局部变量离开作用域和 `deinit` 处打断点 |
| 没有可见窗口，进程仍在 | 查 `WindowGroup`、隐藏、最小化和主菜单 | 先试 `⌘N`，再看是否需要主动提供召回入口 |
| 右侧结果没刷新 | 先看 `source` 和 `ignoreCase` 的实时值 | 在 `keepFirst` 单步看输入，别先强行刷新视图 |
| 快捷键触发两次 | 检查是否既注册了命令又装了事件监听 | 先留一个入口，检查重复注册和移除时机 |
| 输入中文时光标跳到末尾 | 对照 `controlTextDidChange` 与 `updateNSView` | 避免重复赋值，检查是否在拼音组合期间改了全文 |
| `⌘S` 没有保存当前草稿 | 确认当前跑的是哪个示例 | LineDesk 是导出工具，文档保存看 [DocumentLab](#document-group) |
| 内存随着开关窗口增长 | 先确认窗口是关闭还是隐藏，是否还有任务活着 | 用内存图查窗口控制器集合、观察者、闭包和定时器 |
| 沙盒外文件首次可读，重启失败 | 只保存了路径，或书签失效 | 重新选择并刷新授权，失败时保留已有数据 |
| 双击 `.app` 却找不到资源 | 对照产品包的 `Contents/Resources` | 检查成员资格、资源复制和路径基准 |

### 14.2、<span id="tools">三个工具分别回答什么问题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **Debug View Hierarchy** 用于确认控件到底在哪一层、内容区多大、有没有视图遮住按钮。遇到窄窗截断时，先看父容器给了多少空间。
- **Debug Memory Graph** 用于确认关闭后谁还持有控制器。先开一扇窗再关掉，重复几次，区分仍被缓存的窗口与每次都多出的对象。闭包捕获回看 [Swift 的 ARC](../../iosdoc/swiftdoc/swift相关经验/#ARC)。
- [**Instruments**](https://developer.apple.com/documentation/xcode/analyzing-cpu-profiles-with-call-tree-views) 的 Time Profiler 用来找输入卡顿时的耗时调用，Allocations 用来观察对象分配。先拿短文本建立对照，再粘贴大段重复行，比单看一次内存峰值更有用。

### 14.3、<span id="exercise">从模仿到能自己写的五次练习</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 顺序 | 独立完成的改动 | 检查自己是否真的理解 |
| --- | --- | --- |
| A | 跑通[双窗口草稿](#two-drafts)，把字数改成非空行数 | 输入空行、中文和表情，解释字符数、行数与字节数的区别 |
| B | 给[逐行去重](#line-lab)加「显示原文行数」 | A 窗口显示、B 窗口隐藏，两边仍共享去重规则 |
| C | 做[计数器](#cocoa-demo)，再把它的内容换成搜索框 | 指出哪个对象在收按钮动作，哪个对象接代理回调 |
| D | 跑通[文件实验](#file-test)，增加「显示上次导出」 | 取消、非法编码、超限、文件移走后都不损坏当前输入 |
| E | 独立写[文档编辑器](#document-group)和[菜单栏工具](#menu-extra) | 能解释为什么一个需要文件身份，另一个需要固定窗口身份 |

**进一步练习。** 给 LineDesk 增加「忽略首尾空白」。想好两件事再写。忽略空白时，是只清理参与比较的键，还是要改变输出内容？这个偏好应该影响所有窗口吗？

<details>
<summary><b>展开看一组验收数据</b></summary>

输入三行 `" Swift "`、`"swift"`、`"Swift"`，引号只标出空格边界。假设两个开关都是应用偏好，清理只作用在比较键，输出保留第一次的原文。

| 忽略首尾空白 | 忽略大小写 | 输出行数 | 第一行 |
| --- | --- | --- | --- |
| 关 | 关 | 3 | `" Swift "` |
| 开 | 关 | 2 | `" Swift "` |
| 关 | 开 | 2 | `" Swift "` |
| 开 | 开 | 1 | `" Swift "` |

换到另一个窗口，偏好应跟着变，原文仍然独立。额外试一行只有空格的文本。若产品定义清理后空行也要丢弃，判断空键必须放在清理之后。

</details>

## 十五、<span id="faq">FAQ 与面试追问</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 15.1、<span id="faq-native">已经会写 SwiftUI，为什么还要学 AppKit</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　SwiftUI 能完成窗口、菜单、设置和多数常见界面。接手已有桌面项目、排查响应链、使用专门的文本控件时，理解 AppKit 能帮助我找准负责对象。

**追问**　页面中只有搜索框需要 AppKit，整扇窗口都要重写吗？

**答**　用 `NSViewRepresentable` 包住需要的部分，绑定传值，协调器接代理。反方向用 Hosting 容纳 SwiftUI。[回看双向混用](#bridge)

### 15.2、<span id="faq-window">一个 App 可以同时有几个窗口，几套菜单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　可以有多扇内容窗口。当前活跃应用向屏幕顶部提供主菜单，菜单内容和可执行状态可以跟随当前场景或选择变化。每扇窗还可以有自己的工具栏和上下文菜单。

**追问**　如何保证按快捷键时只改当前那份草稿？

**答**　用窗口根视图发布当前绑定，命令从焦点环境读取。没有目标就禁用。用 A、B 两扇窗轮流操作验证。[回看焦点命令](#focus-command)

### 15.3、<span id="faq-controller">NSWindowController 和 NSViewController 为什么都需要</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　前者管理窗口及其生命周期，后者管理窗口中的一部分内容。窗口可以替换内容控制器，也可以在一个窗口中组合若干子控制器。SwiftUI 管理场景时，开发者通常不用显式创建这两层。

**追问**　窗口关掉是不是控制器马上释放？

**答**　先看是谁持有它。窗口控制器集合、任务和闭包仍可能保留对象。用 `deinit` 断点和内存图确认。[回看持有关系](#appkit-entry)

### 15.4、<span id="faq-file">拿到了文件 URL，为什么还会读失败</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　URL 描述资源位置。沙盒能力、访问作用域、用户选择、文件系统权限和文件是否仍存在都会影响实际读取。选择器宣布选择完成与成功解码内容是两个时刻。

**追问**　只要保存一次文件路径，下次就能自动处理吗？

**答**　如果必须使用外部原件，按授权范围使用书签，重启后解析、检查过期、开始访问并配对停止。只要副本时，可以导入到自己的可写目录。[回看长期授权](#bookmark)

### 15.5、<span id="faq-data">@State 为什么不能替代保存按钮</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　它能让同一个视图身份在刷新期间保留值。用户关闭文档、退出进程或换机器后能否找回，要靠明确的持久化方案。

**追问**　那我把全文塞进 `@AppStorage` 行不行？

**答**　它适合小型偏好。同一键还会让多窗口共用内容。要保留作品，直接定义文档或独立的数据模型。[回看状态归属](#ownership)

### 15.6、<span id="faq-release">我自己的 Mac 能打开，就说明可以发给别人了吗</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　本机调试能证明当前机器上的一条运行路径。交付还涉及系统版本、二进制架构、动态库、签名、沙盒和渠道要求。

**追问**　公证已经通过，还需要测什么？

**答**　用真正下载到手的分发包，在干净账户做首次启动、外部文件访问、重启恢复和异常处理。公证无法替你检查菜单有没有操作错窗口。[回看交付检查](#release-check)

## 十六、<span id="trio">同一份逐行去重工具，OC、Swift 和 SwiftUI 各写一遍</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

同样按 `⇧⌘L`，为什么前两套要查询 `keyWindow`，第三套却只改一个 `Binding`？先把界面保持一致，再顺着动作找代码。**前两套换语言，后两套换界面框架。** SwiftUI 这套也用 Swift 编写，因此同一份 `UniqueLines.swift` 可以原样复用。

| 比较的动作 | Objective-C + AppKit | Swift + AppKit | SwiftUI |
| --- | --- | --- | --- |
| [新建窗口](#trio-start) | `EditorWindow *` 入数组 | `EditorWindow` 入数组 | `WindowGroup` 实例化视图树 |
| [判重与保序](#trio-algorithm) | `NSMutableSet` 和 `NSMutableArray` | `Set.insert` 和 `append` | 复用同一 Swift 函数 |
| [编辑后马上预览](#trio-window) | `textDidChange:` | `textDidChange(_:)` | `TextEditor` 绑定 `@State` |
| [只切换当前窗口](#trio-menu) | `NSApp.keyWindow.windowController` | `NSApp.keyWindow?.windowController` | `@FocusedValue` |
| [所有窗口共享规则](#trio-settings) | `NSUserDefaults` | `UserDefaults` | `Settings` 和 `@AppStorage` |
| [导入小文件](#trio-files) | `NSOpenPanel` 和后台队列 | `NSOpenPanel` 和 actor | `fileImporter` 和 `.task` |
| [另存结果](#trio-save) | `NSSavePanel` 和 `NSString` | `NSSavePanel` 和 `Data` | `fileExporter` 和 `FileDocument` |

**运行前。** 建三个独立的 `macOS → App` 练习工程，各用独立的 Bundle Identifier。每个 target 只选一套源码。可以统一从没有主故事板的 SwiftUI 模板开始，关闭存储模板，按[建工程](#project)和[用户所选文件授权](#sandbox-setup)设置。下载的是源文件，解压后从 Xcode 添加到对应 target。

- [OC 完整源码](#trio-oc)使用 `main.m` 启动。让模板中的 Swift 入口、内容视图退出该 target，加入全部 `.h` 和 `.m`，保持 ARC 开启。纯 OC 不需要桥接头。在 `Build Phases → Link Binary With Libraries` 核对 `AppKit.framework`、`Foundation.framework` 和 `UniformTypeIdentifiers.framework`。
- [Swift + AppKit 完整源码](#trio-swift)同样移除模板入口和内容视图的 target 成员资格，加入四个 Swift 文件。若从旧故事板工程开始，先清理练习 target 的 Main Interface 和主故事板启动配置，避免重复创建窗口。
- [SwiftUI 完整源码](./assets/LineDesk.zip)按[四文件主界面](#line-lab)和[文件读写](#file-actions)组合。ZIP 里的 `ContentView.swift` 已经插入 `FileActions`，不必再加第二次。

下面先对照动作。每个折叠框都是相应工程中的局部代码。真正运行时使用整套文件，尤其留意属性、委托和菜单是在哪里接上的。

### 16.1、<span id="trio-start">新建第二扇窗口，第一份原文为什么还在</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按 `⌘N` 时，两套 AppKit 程序都创建新的窗口控制器并放进 `editors`。关窗时从数组移除，由仍在使用的窗口保留各自内容。SwiftUI 每次从同一个组创建一棵新的视图树。

<details>
<summary>Objective-C + AppKit｜创建、持有和移除窗口</summary>

```objective-c
- (void)newEditor {
    self.number += 1;
    EditorWindow *editor = [[EditorWindow alloc] initWithNumber:self.number];
    editor.window.delegate = self;
    self.nextCorner = [editor.window cascadeTopLeftFromPoint:self.nextCorner];
    [self.editors addObject:editor];
    [editor showWindow:nil];
}

- (void)windowWillClose:(NSNotification *)notification {
    NSWindow *window = notification.object;
    if (window.windowController) {
        [self.editors removeObject:window.windowController];
    }
}
```

</details>

<details>
<summary>Swift + AppKit｜创建、持有和移除窗口</summary>

```swift
@objc private func newEditor() {
    number += 1
    let editor = EditorWindow(number: number)
    editor.window?.delegate = self
    if let window = editor.window {
        nextCorner = window.cascadeTopLeft(from: nextCorner)
    }
    editors.append(editor)
    editor.showWindow(nil)
}

func windowWillClose(_ notification: Notification) {
    guard let window = notification.object as? NSWindow else {
        return
    }
    editors.removeAll {
        $0.window === window
    }
}
```

</details>

<details>
<summary>SwiftUI｜窗口组负责创建，视图负责状态</summary>

```swift
WindowGroup("逐行去重") {
    ContentView()
}.defaultSize(width: 680,
              height: 320)
    .commands {
        LineCommands()
    }

// ContentView 中的窗口局部状态
@State private var source = ""
@State private var resultOnly = false
```

</details>

### 16.2、<span id="trio-algorithm">去掉重复行，仍按原顺序显示</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

导入[练习文本](./assets/去重练习.txt)，关闭忽略大小写时留下 `Swift`、`AppKit`、`swift`、`杭州` 四行。集合只负责判重，数组保存第一份原文。OC 版本额外对比较键做规范组合，避免把常见的预组合字符与分解字符当成两行。

<details>
<summary>Objective-C + AppKit｜先判断是否出现过，再保存原文</summary>

```objective-c
+ (NSArray<NSString *> *)keepFirst:(NSString *)text ignoreCase:(BOOL)ignoreCase {
    NSMutableSet<NSString *> *seen = [NSMutableSet set];
    NSMutableArray<NSString *> *output = [NSMutableArray array];
    NSArray<NSString *> *rows = [text componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet];
    for (NSString *line in rows) {
        if (line.length == 0) {
            continue;
        }
        NSString *key = ignoreCase ? line.lowercaseString : line;
        key = key.precomposedStringWithCanonicalMapping;
        if (![seen containsObject:key]) {
            [seen addObject:key];
            [output addObject:line];
        }
    };return output.copy;
}
```

</details>

<details>
<summary>Swift + AppKit｜用 insert 的结果决定是否追加</summary>

```swift
enum UniqueLines {

    nonisolated static func keepFirst(
        _ text: String,
        ignoreCase: Bool
    ) -> [String] {
        var seen = Set<String>()
        var output: [String] = []

        for row in text.split(whereSeparator: \.isNewline) {
            let line = String(row)
            let key = ignoreCase ? line.lowercased() : line
            if seen.insert(key).inserted {
                output.append(line)
            }
        }

        return output
    }
}
```

</details>

<details>
<summary>SwiftUI｜直接调用同一个算法，在视图内拼接输出</summary>

```swift
let lines = UniqueLines.keepFirst(source,
                                  ignoreCase: ignoreCase)
let output = lines.joined(separator: "\n")
```

</details>

### 16.3、<span id="trio-window">每输入一个字，结果区怎样刷新</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在原文末尾再输一行「杭州」，观察结果行数。AppKit 通过 `source.delegate = self` 收到用户输入。代码直接给 `string` 赋值时要自己调用 `refresh`，例如「填入示例」。SwiftUI 把键入和按钮赋值都写入同一份 `source`。

<details>
<summary>Objective-C + AppKit｜编辑通知与示例按钮都进入 refresh</summary>

```objective-c
- (void)textDidChange:(NSNotification *)notification {
    [self refresh];
}

- (void)refresh {
    BOOL ignoreCase = [NSUserDefaults.standardUserDefaults boolForKey:@"ignoreCase"];
    NSArray<NSString *> *lines = [UniqueLines keepFirst:self.source.string ignoreCase:ignoreCase];
    self.result.string = [lines componentsJoinedByString:@"\n"];
    self.right.title = [NSString stringWithFormat:@"结果（%lu 行）", (unsigned long)lines.count];
    self.hint.stringValue = ignoreCase ? @"忽略大小写，保留首次写法" : @"区分大小写，保留首次写法";
    if (self.busy) {
        self.hint.stringValue = @"正在处理文件…";
    }
    self.fill.enabled = self.source.string.length == 0 && !self.resultOnly;
    self.load.enabled = self.source.string.length == 0 && !self.busy;
    self.save.enabled = self.result.string.length > 0 && !self.busy;
}

- (void)fillSample {
    self.source.string = @"Swift\nAppKit\nSwift\nswift";
    [self refresh];
}
```

</details>

<details>
<summary>Swift + AppKit｜NSTextViewDelegate 和按钮共用刷新逻辑</summary>

```swift
func textDidChange(_ notification: Notification) {
    refresh()
}

func refresh() {
    let ignoreCase = UserDefaults.standard.bool(forKey: "ignoreCase")
    let lines = UniqueLines.keepFirst(source.string,
                                      ignoreCase: ignoreCase)
    result.string = lines.joined(separator: "\n")
    right.title = "结果（\(lines.count) 行）"
    hint.stringValue = ignoreCase ? "忽略大小写，保留首次写法" : "区分大小写，保留首次写法"
    if busy {
        hint.stringValue = "正在处理文件…"
    }
    fill.isEnabled = source.string.isEmpty && !resultOnly
    load.isEnabled = source.string.isEmpty && !busy
    save.isEnabled = !result.string.isEmpty && !busy
}

@objc private func fillSample() {
    source.string = "Swift\nAppKit\nSwift\nswift"
    refresh()
}
```

</details>

<details>
<summary>SwiftUI｜按钮和编辑器修改同一份原文</summary>

```swift
Button("填入示例") {
    source = "Swift\nAppKit\nSwift\nswift"
}.disabled(!source.isEmpty || resultOnly)

TextEditor(text: $source).accessibilityLabel("原文")
    .scrollContentBackground(.hidden)
    .padding(.vertical, 6)
    .background(.background)
    .border(.quaternary)
```

</details>

### 16.4、<span id="trio-menu">菜单只改变当前窗口，切到设置后置灰</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先点窗口 A 的原文，再按 `⇧⌘L`，窗口 B 保持不变。AppKit 每次验证、执行命令时都重新查询键盘窗口。只有控制器确实是 `EditorWindow` 时才接受动作。SwiftUI 由窗口发布绑定，菜单读取当前绑定。

<details>
<summary>Objective-C + AppKit｜检查窗口控制器类型再发送消息</summary>

```objective-c
- (EditorWindow *)activeEditor {
    NSWindowController *controller = NSApp.keyWindow.windowController;
    return [controller isKindOfClass:EditorWindow.class] ? (EditorWindow *)controller : nil;
}

- (void)toggleResult {
    [self.activeEditor togglePreview];
}

- (BOOL)validateMenuItem:(NSMenuItem *)item {
    if (item.action == @selector(toggleResult)) {
        item.title = self.activeEditor.resultOnly ? @"显示原文" : @"只看结果";
        return self.activeEditor != nil;
    };return YES;
}
```

</details>

<details>
<summary>Swift + AppKit｜条件转换失败时不执行命令</summary>

```swift
private var activeEditor: EditorWindow? {
    return NSApp.keyWindow?.windowController as? EditorWindow
}

@objc private func toggleResult() {
    activeEditor?.togglePreview()
}

func validateMenuItem(_ item: NSMenuItem) -> Bool {
    if item.action == #selector(toggleResult) {
        item.title = activeEditor?.resultOnly == true ? "显示原文" : "只看结果"
        return activeEditor != nil
    }
    return true
}
```

</details>

<details>
<summary>SwiftUI｜从场景提供的绑定读取和写回</summary>

```swift
struct LineCommands: Commands {

    @FocusedValue(\.resultOnly) private var resultOnly

    var body: some Commands {
        CommandMenu("文本") {
            Button(resultOnly?.wrappedValue == true ? "显示原文" : "只看结果") {
                resultOnly?.wrappedValue.toggle()
            }.keyboardShortcut("l",
                               modifiers: [.command, .shift])
                .disabled(resultOnly == nil)
        }
    }
}
```

</details>

### 16.5、<span id="trio-settings">勾选忽略大小写，所有草稿都立刻重算</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按 `⌘,` 打开设置。两套 AppKit 实现把新值写入偏好，再主动刷新窗口集合。SwiftUI 的设置页和每个内容视图引用同一键。这里的共享限于该应用自己的偏好域。三个 Bundle Identifier 的设置彼此独立。

<details>
<summary>Objective-C + AppKit｜将设置写入 NSUserDefaults，刷新全部窗口</summary>

```objective-c
- (void)changeRule:(NSButton *)button {
    [NSUserDefaults.standardUserDefaults setBool:button.state == NSControlStateValueOn forKey:@"ignoreCase"];
    for (EditorWindow *editor in self.editors) {
        [editor refresh];
    }
}
```

</details>

<details>
<summary>Swift + AppKit｜将设置写入 UserDefaults，刷新全部窗口</summary>

```swift
@objc private func changeRule(_ button: NSButton) {
    UserDefaults.standard.set(button.state == .on,
                              forKey: "ignoreCase")
    for editor in editors {
        editor.refresh()
    }
}
```

</details>

<details>
<summary>SwiftUI｜设置与内容视图读写同名偏好键</summary>

```swift
@AppStorage("ignoreCase") private var ignoreCase = false

// SceneBuilder 中的设置场景
Settings {
    Toggle("去重时忽略大小写",
           isOn: $ignoreCase)
        .padding(24)
}

// ContentView 中的属性
@AppStorage("ignoreCase") private var ignoreCase = false
```

</details>

### 16.6、<span id="trio-files">导入、取消和拒绝覆盖新输入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

文件选择器负责让用户选取文件。真正读文件放到后台，回到 UI 时再看输入是否为空。打开面板后直接取消应保持原状。读到第 65,537 字节则拒绝整份文件，避免误以为只读到的前半段就是全部。

<details>
<summary>Objective-C + AppKit｜面板回调后切到后台队列，再回主队列</summary>

```objective-c
- (void)importText {
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.allowedContentTypes = @[UTTypePlainText];
    __weak typeof(self) weakSelf = self;
    [panel beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse answer) {
        NSURL *url = panel.URL;
        if (answer != NSModalResponseOK || !url) {
            return;
        }
        weakSelf.busy = YES;
        [weakSelf refresh];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSError *error;
            NSString *text = [TextFiles readURL:url error:&error];
            dispatch_async(dispatch_get_main_queue(), ^{
                EditorWindow *editor = weakSelf;
                editor.busy = NO;
                if (error) {
                    [editor report:[@"请选取 64 KiB 以内的 UTF-8 文本。\n" stringByAppendingString:error.localizedDescription]];
                } else if (editor.source.string.length > 0) {
                    [editor report:@"已有新输入。请新建窗口再导入。"];
                } else {
                    editor.source.string = text;
                }
                [editor refresh];
            });
        });
    }];
}
```

</details>

<details>
<summary>Swift + AppKit｜面板回调后等待 TextFiles 的结果</summary>

```swift
@objc private func importText() {
    guard let window else {
        return
    }
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.plainText]
    panel.beginSheetModal(for: window) { [weak self] answer in
        guard answer == .OK,
              let url = panel.url else {
            return
        }
        self?.busy = true
        self?.refresh()
        Task { @MainActor [weak self] in
            defer {
                self?.busy = false
                self?.refresh()
            }
            do {
                let text = try await TextFiles().read(url)
                guard let self else {
                    return
                }
                guard self.source.string.isEmpty else {
                    self.report("已有新输入。请新建窗口再导入。")
                    return
                }
                self.source.string = text
            } catch {
                self?.report("请选取 64 KiB 以内的 UTF-8 文本。\n" + error.localizedDescription)
            }
        }
    }
}
```

</details>

<details>
<summary>SwiftUI｜选择成功后才启动与视图绑定的读取任务</summary>

```swift
.fileImporter(isPresented: $importing,
              allowedContentTypes: [.plainText]) { result in
    do {
        pendingURL = try result.get()
    } catch {
        report(error.localizedDescription)
    }
}.task(id: pendingURL) {
    guard let url = pendingURL else {
        return
    }
    defer {
        pendingURL = nil
    }

    do {
        let text = try await TextReader().read(url)
        try Task.checkCancellation()
        guard source.isEmpty else {
            report("已有新输入。请新建窗口再导入。")
            return
        }
        source = text
    } catch {
        if !Task.isCancelled {
            report("请选取 64 KiB 以内的 UTF-8 文本。\n" + error.localizedDescription)
        }
    }
}
```

</details>

AppKit 版本的 `TextFiles` 仅用于系统面板刚交给应用的 URL。按 [Apple 沙盒文件访问说明](https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox)，系统在这种交接时启动访问，文件操作结束后释放。SwiftUI 版本按[导入器的回调约定](#read)显式配对访问。自行解析的持久书签另走[恢复授权流程](#bookmark)。

### 16.7、<span id="trio-save">导出按钮先固定结果，再请用户决定保存位置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

刚打开保存面板时的三行结果，就是这次准备导出的内容。即使其他窗口改变全局规则，已经捕获的快照仍保持不变。练习时保存到新文件。若面板提示替换已有文件，请取消并换名。

<details>
<summary>Objective-C + AppKit｜复制字符串，再交给后台写出</summary>

```objective-c
- (void)exportText {
    NSString *snapshot = self.result.string.copy;
    NSSavePanel *panel = [NSSavePanel savePanel];
    panel.allowedContentTypes = @[UTTypePlainText];
    panel.nameFieldStringValue = @"去重结果.txt";
    __weak typeof(self) weakSelf = self;
    [panel beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse answer) {
        NSURL *url = panel.URL;
        if (answer != NSModalResponseOK || !url) {
            return;
        }
        weakSelf.busy = YES;
        [weakSelf refresh];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSError *error;
            [TextFiles save:snapshot toURL:url error:&error];
            dispatch_async(dispatch_get_main_queue(), ^{
                EditorWindow *editor = weakSelf;
                editor.busy = NO;
                [editor refresh];
                if (error) {
                    [editor report:error.localizedDescription];
                }
            });
        });
    }];
}
```

</details>

<details>
<summary>Swift + AppKit｜保存 String 快照并处理写入错误</summary>

```swift
@objc private func exportText() {
    guard let window else {
        return
    }
    let snapshot = result.string
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.plainText]
    panel.nameFieldStringValue = "去重结果.txt"
    panel.beginSheetModal(for: window) { [weak self] answer in
        guard answer == .OK,
              let url = panel.url else {
            return
        }
        self?.busy = true
        self?.refresh()
        Task { @MainActor [weak self] in
            defer {
                self?.busy = false
                self?.refresh()
            }
            do {
                try await TextFiles().save(snapshot,
                                           to: url)
            } catch {
                self?.report(error.localizedDescription)
            }
        }
    }
}
```

</details>

<details>
<summary>SwiftUI｜把结果快照交给系统导出器</summary>

```swift
Button("导出…") {
    snapshot = PlainText(text: output)
    exporting = true
}.disabled(output.isEmpty || pendingURL != nil)

// 挂在容器上的导出修饰符
.fileExporter(isPresented: $exporting,
              document: snapshot,
              contentType: .plainText,
              defaultFilename: "去重结果.txt") { result in
    if case .failure(let error) = result {
        report(error.localizedDescription)
    }
}
```

</details>

### 16.8、<span id="trio-oc">逐文件阅读 Objective-C + AppKit 完整实现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[下载 OC 源码](./assets/LineDesk-OC.zip)。从 `main.m` 看谁持有应用代理，接着看 `LineDeskApp.m` 的菜单分发，再到 `EditorWindow.m` 看编辑和回填。头文件只声明调用方要用的接口。

<details>
<summary>Objective-C + AppKit｜main.m 完整源码</summary>

```objective-c
//
//  main.m
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import "LineDeskApp.h"

int main(void) {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        __attribute__((objc_precise_lifetime)) LineDeskApp *delegate = [LineDeskApp new];
        app.delegate = delegate;
        [app run];
    };return 0;
}
```

</details>

<details>
<summary>Objective-C + AppKit｜LineDeskApp.h 完整源码</summary>

```objective-c
//
//  LineDeskApp.h
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import <AppKit/AppKit.h>

@interface LineDeskApp : NSObject <NSApplicationDelegate, NSWindowDelegate, NSMenuItemValidation>
@end
```

</details>

<details>
<summary>Objective-C + AppKit｜LineDeskApp.m 完整源码</summary>

```objective-c
//
//  LineDeskApp.m
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import "LineDeskApp.h"
#import "EditorWindow.h"

@interface LineDeskApp ()
@property(nonatomic, strong) NSMutableArray<EditorWindow *> *editors;
@property(nonatomic, strong) NSWindowController *settings;
@property(nonatomic, assign) NSInteger number;
@property(nonatomic, assign) NSPoint nextCorner;
@end

@implementation LineDeskApp

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    self.editors = [NSMutableArray array];
    [self installMenus];
    [self newEditor];
}

- (void)newEditor {
    self.number += 1;
    EditorWindow *editor = [[EditorWindow alloc] initWithNumber:self.number];
    editor.window.delegate = self;
    self.nextCorner = [editor.window cascadeTopLeftFromPoint:self.nextCorner];
    [self.editors addObject:editor];
    [editor showWindow:nil];
}

- (void)windowWillClose:(NSNotification *)notification {
    NSWindow *window = notification.object;
    if (window.windowController) {
        [self.editors removeObject:window.windowController];
    }
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)visible {
    if (self.editors.count == 0) {
        [self newEditor];
    };return YES;
}

- (EditorWindow *)activeEditor {
    NSWindowController *controller = NSApp.keyWindow.windowController;
    return [controller isKindOfClass:EditorWindow.class] ? (EditorWindow *)controller : nil;
}

- (void)toggleResult {
    [self.activeEditor togglePreview];
}

- (BOOL)validateMenuItem:(NSMenuItem *)item {
    if (item.action == @selector(toggleResult)) {
        item.title = self.activeEditor.resultOnly ? @"显示原文" : @"只看结果";
        return self.activeEditor != nil;
    };return YES;
}

- (void)showSettings {
    if (!self.settings) {
        NSButton *toggle = [NSButton checkboxWithTitle:@"去重时忽略大小写"
                                                target:self
                                                action:@selector(changeRule:)];
        BOOL checked = [NSUserDefaults.standardUserDefaults boolForKey:@"ignoreCase"];
        toggle.state = checked ? NSControlStateValueOn : NSControlStateValueOff;
        NSWindow *panel = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 260, 90)
                                                     styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
                                                       backing:NSBackingStoreBuffered
                                                         defer:NO];
        panel.title = @"设置";
        [toggle sizeToFit];
        [toggle setFrameOrigin:NSMakePoint(24, 32)];
        [panel.contentView addSubview:toggle];
        [panel center];
        self.settings = [[NSWindowController alloc] initWithWindow:panel];
    }
    [self.settings showWindow:nil];
}

- (void)changeRule:(NSButton *)button {
    [NSUserDefaults.standardUserDefaults setBool:button.state == NSControlStateValueOn forKey:@"ignoreCase"];
    for (EditorWindow *editor in self.editors) {
        [editor refresh];
    }
}

- (NSMenu *)addMenu:(NSString *)title to:(NSMenu *)root {
    NSMenuItem *item = [NSMenuItem new];
    item.title = title;
    [root addItem:item];
    NSMenu *menu = [[NSMenu alloc] initWithTitle:title];
    item.submenu = menu;
    return menu;
}

- (void)installMenus {
    NSMenu *root = [NSMenu new];
    NSMenu *app = [self addMenu:@"LineDesk" to:root];
    [app addItemWithTitle:@"设置…" action:@selector(showSettings) keyEquivalent:@","].target = self;
    [app addItemWithTitle:@"退出 LineDesk" action:@selector(terminate:) keyEquivalent:@"q"];

    NSMenu *file = [self addMenu:@"文件" to:root];
    [file addItemWithTitle:@"新建" action:@selector(newEditor) keyEquivalent:@"n"].target = self;
    [file addItemWithTitle:@"关闭" action:@selector(performClose:) keyEquivalent:@"w"];

    NSMenu *edit = [self addMenu:@"编辑" to:root];
    [edit addItemWithTitle:@"撤销" action:@selector(undo:) keyEquivalent:@"z"];
    [edit addItemWithTitle:@"剪切" action:@selector(cut:) keyEquivalent:@"x"];
    [edit addItemWithTitle:@"复制" action:@selector(copy:) keyEquivalent:@"c"];
    [edit addItemWithTitle:@"粘贴" action:@selector(paste:) keyEquivalent:@"v"];
    [edit addItemWithTitle:@"全选" action:@selector(selectAll:) keyEquivalent:@"a"];

    NSMenu *text = [self addMenu:@"文本" to:root];
    NSMenuItem *item = [text addItemWithTitle:@"只看结果" action:@selector(toggleResult) keyEquivalent:@"l"];
    item.target = self;
    item.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagShift;
    NSApp.mainMenu = root;
}

@end
```

</details>

<details>
<summary>Objective-C + AppKit｜EditorWindow.h 完整源码</summary>

```objective-c
//
//  EditorWindow.h
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import <AppKit/AppKit.h>

@interface EditorWindow : NSWindowController

@property(nonatomic, readonly) BOOL resultOnly;

- (instancetype)initWithNumber:(NSInteger)number;
- (void)refresh;
- (void)togglePreview;

@end
```

</details>

<details>
<summary>Objective-C + AppKit｜EditorWindow.m 完整源码</summary>

```objective-c
//
//  EditorWindow.m
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import "EditorWindow.h"
#import "TextFiles.h"
#import "UniqueLines.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@interface EditorWindow () <NSTextViewDelegate>
@property(nonatomic, strong) NSTextView *source;
@property(nonatomic, strong) NSTextView *result;
@property(nonatomic, strong) NSBox *left;
@property(nonatomic, strong) NSBox *right;
@property(nonatomic, strong) NSTextField *hint;
@property(nonatomic, strong) NSButton *fill;
@property(nonatomic, strong) NSButton *load;
@property(nonatomic, strong) NSButton *save;
@property(nonatomic, strong) NSButton *preview;
@property(nonatomic, assign) BOOL busy;
@end

@implementation EditorWindow

- (instancetype)initWithNumber:(NSInteger)number {
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                              NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable;
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 680, 320)
                                                  styleMask:style
                                                    backing:NSBackingStoreBuffered
                                                      defer:NO];
    if (self = [super initWithWindow:window]) {
        window.title = [NSString stringWithFormat:@"逐行去重 · %ld", (long)number];
        window.contentMinSize = NSMakeSize(500, 280);
        [self buildContent];
        [self refresh];
    };return self;
}

- (BOOL)resultOnly {
    return self.left.hidden;
}

- (void)buildContent {
    NSView *content = self.window.contentView;
    self.fill = [NSButton buttonWithTitle:@"填入示例" target:self action:@selector(fillSample)];
    self.load = [NSButton buttonWithTitle:@"导入…" target:self action:@selector(importText)];
    self.save = [NSButton buttonWithTitle:@"导出…" target:self action:@selector(exportText)];
    self.preview = [NSButton checkboxWithTitle:@"只看结果" target:self action:@selector(togglePreview)];
    NSStackView *controls = [NSStackView stackViewWithViews:@[self.fill, self.load, self.save, self.preview]];
    [controls setHuggingPriority:NSLayoutPriorityRequired forOrientation:NSLayoutConstraintOrientationVertical];

    self.source = [NSTextView new];
    self.result = [NSTextView new];
    self.left = [self column:@"原文" text:self.source];
    self.right = [self column:@"结果" text:self.result];
    self.source.delegate = self;
    self.source.allowsUndo = YES;
    self.result.editable = NO;

    NSStackView *columns = [NSStackView stackViewWithViews:@[self.left, self.right]];
    columns.distribution = NSStackViewDistributionFillEqually;
    columns.spacing = 12;
    [columns setHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationVertical];
    columns.detachesHiddenViews = YES;
    self.hint = [NSTextField labelWithString:@""];
    self.hint.textColor = NSColor.secondaryLabelColor;
    [self.hint setContentHuggingPriority:NSLayoutPriorityRequired forOrientation:NSLayoutConstraintOrientationVertical];
    NSStackView *stack = [NSStackView stackViewWithViews:@[controls, columns, self.hint]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.distribution = NSStackViewDistributionFill;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 12;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [content addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-16],
        [stack.topAnchor constraintEqualToAnchor:content.topAnchor constant:16],
        [stack.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-16],
        [columns.widthAnchor constraintEqualToAnchor:stack.widthAnchor],
        [self.left.heightAnchor constraintEqualToAnchor:columns.heightAnchor],
        [self.right.heightAnchor constraintEqualToAnchor:columns.heightAnchor]
    ]];
    self.window.initialFirstResponder = self.source;
}

- (NSBox *)column:(NSString *)title text:(NSTextView *)text {
    NSScrollView *scroll = [NSScrollView new];
    scroll.hasVerticalScroller = YES;
    scroll.autohidesScrollers = YES;
    text.richText = NO;
    text.automaticQuoteSubstitutionEnabled = NO;
    text.automaticDashSubstitutionEnabled = NO;
    text.automaticTextReplacementEnabled = NO;
    text.automaticSpellingCorrectionEnabled = NO;
    text.verticallyResizable = YES;
    text.autoresizingMask = NSViewWidthSizable;
    text.textContainer.widthTracksTextView = YES;
    text.font = [NSFont monospacedSystemFontOfSize:NSFont.systemFontSize weight:NSFontWeightRegular];
    text.accessibilityLabel = title;
    scroll.documentView = text;
    NSBox *box = [NSBox new];
    box.title = title;
    box.contentView = scroll;
    return box;
}

- (void)textDidChange:(NSNotification *)notification {
    [self refresh];
}

- (void)refresh {
    BOOL ignoreCase = [NSUserDefaults.standardUserDefaults boolForKey:@"ignoreCase"];
    NSArray<NSString *> *lines = [UniqueLines keepFirst:self.source.string ignoreCase:ignoreCase];
    self.result.string = [lines componentsJoinedByString:@"\n"];
    self.right.title = [NSString stringWithFormat:@"结果（%lu 行）", (unsigned long)lines.count];
    self.hint.stringValue = ignoreCase ? @"忽略大小写，保留首次写法" : @"区分大小写，保留首次写法";
    if (self.busy) {
        self.hint.stringValue = @"正在处理文件…";
    }
    self.fill.enabled = self.source.string.length == 0 && !self.resultOnly;
    self.load.enabled = self.source.string.length == 0 && !self.busy;
    self.save.enabled = self.result.string.length > 0 && !self.busy;
}

- (void)togglePreview {
    self.left.hidden = !self.left.hidden;
    self.preview.state = self.resultOnly ? NSControlStateValueOn : NSControlStateValueOff;
    [self.window makeFirstResponder:self.resultOnly ? self.result : self.source];
    [self refresh];
}

- (void)fillSample {
    self.source.string = @"Swift\nAppKit\nSwift\nswift";
    [self refresh];
}

- (void)importText {
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.allowedContentTypes = @[UTTypePlainText];
    __weak typeof(self) weakSelf = self;
    [panel beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse answer) {
        NSURL *url = panel.URL;
        if (answer != NSModalResponseOK || !url) {
            return;
        }
        weakSelf.busy = YES;
        [weakSelf refresh];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSError *error;
            NSString *text = [TextFiles readURL:url error:&error];
            dispatch_async(dispatch_get_main_queue(), ^{
                EditorWindow *editor = weakSelf;
                editor.busy = NO;
                if (error) {
                    [editor report:[@"请选取 64 KiB 以内的 UTF-8 文本。\n" stringByAppendingString:error.localizedDescription]];
                } else if (editor.source.string.length > 0) {
                    [editor report:@"已有新输入。请新建窗口再导入。"];
                } else {
                    editor.source.string = text;
                }
                [editor refresh];
            });
        });
    }];
}

- (void)exportText {
    NSString *snapshot = self.result.string.copy;
    NSSavePanel *panel = [NSSavePanel savePanel];
    panel.allowedContentTypes = @[UTTypePlainText];
    panel.nameFieldStringValue = @"去重结果.txt";
    __weak typeof(self) weakSelf = self;
    [panel beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse answer) {
        NSURL *url = panel.URL;
        if (answer != NSModalResponseOK || !url) {
            return;
        }
        weakSelf.busy = YES;
        [weakSelf refresh];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSError *error;
            [TextFiles save:snapshot toURL:url error:&error];
            dispatch_async(dispatch_get_main_queue(), ^{
                EditorWindow *editor = weakSelf;
                editor.busy = NO;
                [editor refresh];
                if (error) {
                    [editor report:error.localizedDescription];
                }
            });
        });
    }];
}

- (void)report:(NSString *)message {
    if (!self.window.visible) {
        return;
    }
    NSAlert *alert = [NSAlert new];
    alert.messageText = @"文件操作未完成";
    alert.informativeText = message;
    [alert beginSheetModalForWindow:self.window completionHandler:nil];
}

@end
```

</details>

<details>
<summary>Objective-C + AppKit｜UniqueLines.h 完整源码</summary>

```objective-c
//
//  UniqueLines.h
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import <Foundation/Foundation.h>

@interface UniqueLines : NSObject

+ (NSArray<NSString *> *)keepFirst:(NSString *)text ignoreCase:(BOOL)ignoreCase;

@end
```

</details>

<details>
<summary>Objective-C + AppKit｜UniqueLines.m 完整源码</summary>

```objective-c
//
//  UniqueLines.m
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import "UniqueLines.h"

@implementation UniqueLines

+ (NSArray<NSString *> *)keepFirst:(NSString *)text ignoreCase:(BOOL)ignoreCase {
    NSMutableSet<NSString *> *seen = [NSMutableSet set];
    NSMutableArray<NSString *> *output = [NSMutableArray array];
    NSArray<NSString *> *rows = [text componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet];
    for (NSString *line in rows) {
        if (line.length == 0) {
            continue;
        }
        NSString *key = ignoreCase ? line.lowercaseString : line;
        key = key.precomposedStringWithCanonicalMapping;
        if (![seen containsObject:key]) {
            [seen addObject:key];
            [output addObject:line];
        }
    };return output.copy;
}

@end
```

</details>

<details>
<summary>Objective-C + AppKit｜TextFiles.h 完整源码</summary>

```objective-c
//
//  TextFiles.h
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import <Foundation/Foundation.h>

/// 两个入口只接收 AppKit 系统面板刚刚交付的 URL。
@interface TextFiles : NSObject

+ (NSString *)readURL:(NSURL *)url error:(NSError **)error;
+ (BOOL)save:(NSString *)text toURL:(NSURL *)url error:(NSError **)error;

@end
```

</details>

<details>
<summary>Objective-C + AppKit｜TextFiles.m 完整源码</summary>

```objective-c
//
//  TextFiles.m
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import "TextFiles.h"

@implementation TextFiles

+ (NSString *)readURL:(NSURL *)url error:(NSError **)error {
    NSNumber *regular;
    NSFileHandle *handle;
    NSMutableData *data = [NSMutableData data];
    const NSUInteger limit = 64 * 1024;
    NSError *failure;
    NSString *text;

    if ([url getResourceValue:&regular forKey:NSURLIsRegularFileKey error:&failure]) {
        if (regular.boolValue) {
            handle = [NSFileHandle fileHandleForReadingFromURL:url error:&failure];
        } else {
            failure = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadUnknownError userInfo:nil];
        }
    }

    while (handle && data.length <= limit) {
        NSData *part = [handle readDataUpToLength:limit + 1 - data.length error:&failure];
        if (part.length == 0) {
            break;
        }
        [data appendData:part];
    }
    [handle closeAndReturnError:nil];
    [url stopAccessingSecurityScopedResource];

    if (!failure && data.length > limit) {
        failure = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadTooLargeError userInfo:nil];
    }
    if (!failure) {
        text = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        if (!text) {
            failure = [NSError errorWithDomain:NSCocoaErrorDomain
                                           code:NSFileReadInapplicableStringEncodingError
                                       userInfo:nil];
        }
    }
    if (error) {
        *error = failure;
    };return text;
}

+ (BOOL)save:(NSString *)text toURL:(NSURL *)url error:(NSError **)error {
    BOOL success = [text writeToURL:url atomically:YES encoding:NSUTF8StringEncoding error:error];
    [url stopAccessingSecurityScopedResource];
    return success;
}

@end
```

</details>

### 16.9、<span id="trio-swift">逐文件阅读 Swift + AppKit 完整实现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[下载 Swift + AppKit 源码](./assets/LineDesk-Swift.zip)。`LineDeskApp.swift` 里保留 `@main` 和事件循环，窗口控制器接收控件事件。比较时可以把 `EditorWindow.m` 和 `EditorWindow.swift` 先后展开，按相同方法名看下去。

<details>
<summary>Swift + AppKit｜LineDeskApp.swift 完整源码</summary>

```swift
//
//  LineDeskApp.swift
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import AppKit

@main
@MainActor
final class LineDeskApp: NSObject,
                         NSApplicationDelegate,
                         NSWindowDelegate,
                         NSMenuItemValidation {

    private var editors: [EditorWindow] = []
    private var settings: NSWindowController?
    private var number = 0
    private var nextCorner = NSPoint.zero

    static func main() {
        let app = NSApplication.shared
        let delegate = LineDeskApp()
        app.delegate = delegate
        withExtendedLifetime(delegate) {
            app.run()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        installMenus()
        newEditor()
    }

    @objc private func newEditor() {
        number += 1
        let editor = EditorWindow(number: number)
        editor.window?.delegate = self
        if let window = editor.window {
            nextCorner = window.cascadeTopLeft(from: nextCorner)
        }
        editors.append(editor)
        editor.showWindow(nil)
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow else {
            return
        }
        editors.removeAll {
            $0.window === window
        }
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        if editors.isEmpty {
            newEditor()
        }
        return true
    }

    private var activeEditor: EditorWindow? {
        return NSApp.keyWindow?.windowController as? EditorWindow
    }

    @objc private func toggleResult() {
        activeEditor?.togglePreview()
    }

    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        if item.action == #selector(toggleResult) {
            item.title = activeEditor?.resultOnly == true ? "显示原文" : "只看结果"
            return activeEditor != nil
        }
        return true
    }

    @objc private func showSettings() {
        if settings == nil {
            let toggle = NSButton(checkboxWithTitle: "去重时忽略大小写",
                                  target: self,
                                  action: #selector(changeRule(_:)))
            toggle.state = UserDefaults.standard.bool(forKey: "ignoreCase") ? .on : .off
            let panel = NSWindow(contentRect: NSRect(x: 0,
                                                     y: 0,
                                                     width: 260,
                                                     height: 90),
                                 styleMask: [.titled,
                                             .closable],
                                 backing: .buffered,
                                 defer: false)
            panel.title = "设置"
            toggle.sizeToFit()
            toggle.setFrameOrigin(NSPoint(x: 24,
                                          y: 32))
            panel.contentView?.addSubview(toggle)
            panel.center()
            settings = NSWindowController(window: panel)
        }
        settings?.showWindow(nil)
    }

    @objc private func changeRule(_ button: NSButton) {
        UserDefaults.standard.set(button.state == .on,
                                  forKey: "ignoreCase")
        for editor in editors {
            editor.refresh()
        }
    }

    private func installMenus() {
        let root = NSMenu()
        func menu(_ title: String) -> NSMenu {
            let item = NSMenuItem()
            item.title = title
            root.addItem(item)
            let submenu = NSMenu(title: title)
            item.submenu = submenu
            return submenu
        }

        let app = menu("LineDesk")
        app.addItem(withTitle: "设置…",
                    action: #selector(showSettings),
                    keyEquivalent: ",").target = self
        app.addItem(withTitle: "退出 LineDesk",
                    action: #selector(NSApplication.terminate(_:)),
                    keyEquivalent: "q")

        let file = menu("文件")
        file.addItem(withTitle: "新建",
                     action: #selector(newEditor),
                     keyEquivalent: "n").target = self
        file.addItem(withTitle: "关闭",
                     action: #selector(NSWindow.performClose(_:)),
                     keyEquivalent: "w")

        let edit = menu("编辑")
        edit.addItem(withTitle: "撤销",
                     action: Selector(("undo:")),
                     keyEquivalent: "z")
        edit.addItem(withTitle: "剪切",
                     action: #selector(NSText.cut(_:)),
                     keyEquivalent: "x")
        edit.addItem(withTitle: "复制",
                     action: #selector(NSText.copy(_:)),
                     keyEquivalent: "c")
        edit.addItem(withTitle: "粘贴",
                     action: #selector(NSText.paste(_:)),
                     keyEquivalent: "v")
        edit.addItem(withTitle: "全选",
                     action: #selector(NSText.selectAll(_:)),
                     keyEquivalent: "a")

        let item = menu("文本").addItem(withTitle: "只看结果",
                                     action: #selector(toggleResult),
                                     keyEquivalent: "l")
        item.target = self
        item.keyEquivalentModifierMask = [.command, .shift]
        NSApp.mainMenu = root
    }
}
```

</details>

<details>
<summary>Swift + AppKit｜EditorWindow.swift 完整源码</summary>

```swift
//
//  EditorWindow.swift
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import AppKit
import UniformTypeIdentifiers

@MainActor
final class EditorWindow: NSWindowController,
                          NSTextViewDelegate {

    private let source = NSTextView()
    private let result = NSTextView()
    private let left = NSBox()
    private let right = NSBox()
    private let hint = NSTextField(labelWithString: "")
    private let fill = NSButton()
    private let load = NSButton()
    private let save = NSButton()
    private let preview = NSButton()
    private var busy = false

    var resultOnly: Bool {
        return left.isHidden
    }

    convenience init(number: Int) {
        let window = NSWindow(contentRect: NSRect(x: 0,
                                                  y: 0,
                                                  width: 680,
                                                  height: 320),
                              styleMask: [.titled,
                                          .closable,
                                          .miniaturizable,
                                          .resizable],
                              backing: .buffered,
                              defer: false)
        self.init(window: window)
        window.title = "逐行去重 · \(number)"
        window.contentMinSize = NSSize(width: 500,
                                       height: 280)
        buildContent()
        refresh()
    }

    private func buildContent() {
        guard let content = window?.contentView else {
            return
        }
        fill.title = "填入示例"
        fill.action = #selector(fillSample)
        load.title = "导入…"
        load.action = #selector(importText)
        save.title = "导出…"
        save.action = #selector(exportText)
        preview.setButtonType(.switch)
        preview.title = "只看结果"
        preview.action = #selector(togglePreview)

        let controls = NSStackView()
        controls.setHuggingPriority(.required,
                                    for: .vertical)
        hint.setContentHuggingPriority(.required,
                                       for: .vertical)
        for button in [fill,
                       load,
                       save,
                       preview] {
            button.target = self
            controls.addArrangedSubview(button)
        }

        configure(left,
                  title: "原文",
                  text: source)
        configure(right,
                  title: "结果",
                  text: result)
        source.delegate = self
        source.allowsUndo = true
        result.isEditable = false

        let columns = NSStackView(views: [left,
                                          right])
        columns.distribution = .fillEqually
        columns.spacing = 12
        columns.setHuggingPriority(.init(1),
                                   for: .vertical)
        columns.detachesHiddenViews = true
        hint.textColor = .secondaryLabelColor
        let stack = NSStackView(views: [controls,
                                        columns,
                                        hint])
        stack.orientation = .vertical
        stack.distribution = .fill
        stack.alignment = .leading
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)
        NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo: content.leadingAnchor,
                                                                     constant: 16),
                                     stack.trailingAnchor.constraint(equalTo: content.trailingAnchor,
                                                                      constant: -16),
                                     stack.topAnchor.constraint(equalTo: content.topAnchor,
                                                                constant: 16),
                                     stack.bottomAnchor.constraint(equalTo: content.bottomAnchor,
                                                                   constant: -16),
                                     columns.widthAnchor.constraint(equalTo: stack.widthAnchor),
                                     left.heightAnchor.constraint(equalTo: columns.heightAnchor),
                                     right.heightAnchor.constraint(equalTo: columns.heightAnchor)])
        window?.initialFirstResponder = source
    }

    private func configure(
        _ box: NSBox,
        title: String,
        text: NSTextView
    ) {
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        text.isRichText = false
        text.isAutomaticQuoteSubstitutionEnabled = false
        text.isAutomaticDashSubstitutionEnabled = false
        text.isAutomaticTextReplacementEnabled = false
        text.isAutomaticSpellingCorrectionEnabled = false
        text.isVerticallyResizable = true
        text.autoresizingMask = .width
        text.textContainer?.widthTracksTextView = true
        text.font = .monospacedSystemFont(ofSize: NSFont.systemFontSize,
                                          weight: .regular)
        text.setAccessibilityLabel(title)
        scroll.documentView = text
        box.title = title
        box.contentView = scroll
    }

    func textDidChange(_ notification: Notification) {
        refresh()
    }

    func refresh() {
        let ignoreCase = UserDefaults.standard.bool(forKey: "ignoreCase")
        let lines = UniqueLines.keepFirst(source.string,
                                          ignoreCase: ignoreCase)
        result.string = lines.joined(separator: "\n")
        right.title = "结果（\(lines.count) 行）"
        hint.stringValue = ignoreCase ? "忽略大小写，保留首次写法" : "区分大小写，保留首次写法"
        if busy {
            hint.stringValue = "正在处理文件…"
        }
        fill.isEnabled = source.string.isEmpty && !resultOnly
        load.isEnabled = source.string.isEmpty && !busy
        save.isEnabled = !result.string.isEmpty && !busy
    }

    @objc func togglePreview() {
        left.isHidden.toggle()
        preview.state = resultOnly ? .on : .off
        window?.makeFirstResponder(resultOnly ? result : source)
        refresh()
    }

    @objc private func fillSample() {
        source.string = "Swift\nAppKit\nSwift\nswift"
        refresh()
    }

    @objc private func importText() {
        guard let window else {
            return
        }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText]
        panel.beginSheetModal(for: window) { [weak self] answer in
            guard answer == .OK,
                  let url = panel.url else {
                return
            }
            self?.busy = true
            self?.refresh()
            Task { @MainActor [weak self] in
                defer {
                    self?.busy = false
                    self?.refresh()
                }
                do {
                    let text = try await TextFiles().read(url)
                    guard let self else {
                        return
                    }
                    guard self.source.string.isEmpty else {
                        self.report("已有新输入。请新建窗口再导入。")
                        return
                    }
                    self.source.string = text
                } catch {
                    self?.report("请选取 64 KiB 以内的 UTF-8 文本。\n" + error.localizedDescription)
                }
            }
        }
    }

    @objc private func exportText() {
        guard let window else {
            return
        }
        let snapshot = result.string
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "去重结果.txt"
        panel.beginSheetModal(for: window) { [weak self] answer in
            guard answer == .OK,
                  let url = panel.url else {
                return
            }
            self?.busy = true
            self?.refresh()
            Task { @MainActor [weak self] in
                defer {
                    self?.busy = false
                    self?.refresh()
                }
                do {
                    try await TextFiles().save(snapshot,
                                               to: url)
                } catch {
                    self?.report(error.localizedDescription)
                }
            }
        }
    }

    private func report(_ message: String) {
        guard let window,
              window.isVisible else {
            return
        }
        let alert = NSAlert()
        alert.messageText = "文件操作未完成"
        alert.informativeText = message
        alert.beginSheetModal(for: window)
    }
}
```

</details>

<details>
<summary>Swift + AppKit｜UniqueLines.swift 完整源码</summary>

```swift
//
//  UniqueLines.swift
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

enum UniqueLines {

    nonisolated static func keepFirst(
        _ text: String,
        ignoreCase: Bool
    ) -> [String] {
        var seen = Set<String>()
        var output: [String] = []

        for row in text.split(whereSeparator: \.isNewline) {
            let line = String(row)
            let key = ignoreCase ? line.lowercased() : line
            if seen.insert(key).inserted {
                output.append(line)
            }
        }

        return output
    }
}
```

</details>

<details>
<summary>Swift + AppKit｜TextFiles.swift 完整源码</summary>

```swift
//
//  TextFiles.swift
//  LineDesk
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import Foundation

/// 两个入口只接收 AppKit 系统面板刚刚交付的 URL。
actor TextFiles {

    func read(_ url: URL) throws -> String {
        defer {
            url.stopAccessingSecurityScopedResource()
        }

        let info = try url.resourceValues(forKeys: [.isRegularFileKey])
        guard info.isRegularFile == true else {
            throw CocoaError(.fileReadUnknown)
        }

        let limit = 64 * 1024
        let handle = try FileHandle(forReadingFrom: url)
        defer {
            try? handle.close()
        }

        var data = Data()
        while data.count <= limit {
            try Task.checkCancellation()
            let remaining = limit + 1 - data.count
            guard let part = try handle.read(upToCount: remaining),
                  !part.isEmpty else {
                break
            }
            data.append(part)
        }

        guard data.count <= limit else {
            throw CocoaError(.fileReadTooLarge)
        }
        guard let text = String(data: data,
                                encoding: .utf8) else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }

        return text
    }

    func save(
        _ text: String,
        to url: URL
    ) throws {
        defer {
            url.stopAccessingSecurityScopedResource()
        }
        try Data(text.utf8).write(to: url,
                                  options: .atomic)
    }
}
```

</details>

### 16.10、<span id="trio-check">三套实现用同一张表验证</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

每套先在自己的设置里关闭忽略大小写，再按相同顺序走一遍。练习只使用副本。

| 操作 | 三套都应该看到什么 | 不符合时先查哪里 |
| --- | --- | --- |
| A 导入练习文本，B 填入示例 | A 有四行结果，B 有三行 | 各窗口的原文是不是共用了同一对象 |
| 在 B 执行「只看结果」 | B 的原文隐藏，A 保持双栏 | 当前键盘窗口或场景绑定 |
| 打开「忽略大小写」 | A 变三行，B 变两行 | 偏好键是否统一，AppKit 是否刷新所有窗口 |
| 在 B 恢复原文 | 原来四行输入仍在，结果保持两行 | 隐藏操作是否误删了数据 |
| 新建空白窗口，取消导入 | 保持空白，仍可再次导入 | 是否提前把忙碌标志置为真 |
| 选择超限文件或无效 UTF-8 | 提示错误，不回填半份文本 | 文件读取是否识别错误和大小边界 |
| 在 A 导出一份新文件 | 新文件是结果，原始样本仍含重复行 | 捕获的是预览还是原文 |
| 关 B 后再操作 A | A 仍有自己的内容 | 窗口关闭时是否误清整个集合 |

想做一次独立改动，可以把「显示结果行数」换成「显示保留行数和去掉的行数」。先定义空行算不算被去掉，再把相同输入交给三套程序，检查统计口径能否一致。

## 十七、<span id="reference">继续阅读与示例边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 17.1、<span id="official">带着问题读官方资料</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 手上正在做的事 | 阅读入口 | 阅读重点 |
| --- | --- | --- |
| 第一次设计 Mac 界面 | [Mac 设计指南](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos) · [窗口](https://developer.apple.com/design/human-interface-guidelines/windows) | 多窗、调整大小、键盘、主窗口和键盘窗口 |
| 选择场景 | [WindowGroup](https://developer.apple.com/documentation/swiftui/windowgroup) · [Window](https://developer.apple.com/documentation/swiftui/window) · [DocumentGroup](https://developer.apple.com/documentation/swiftui/documentgroup) | 实例数量、重复打开和文件身份 |
| 看不懂老工程 | [AppKit](https://developer.apple.com/documentation/appkit) · [NSResponder](https://developer.apple.com/documentation/appkit/nsresponder) | 控制器、事件传递和菜单动作 |
| 想从现有桌面界面渐进引入 SwiftUI | [WWDC22 · Use SwiftUI with AppKit](https://developer.apple.com/videos/play/wwdc2022/10075/) | Hosting、布局边界和 Coordinator |
| 文件只能打开一次 | [沙盒文件访问](https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox) | 用户选择、临时访问和书签 |
| 准备给别人试用 | [Mac 软件分发](https://developer.apple.com/macos/distribution/) · [公证工作流](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow) | 分发身份、提交、查日志、贴票和最终交付件 |

### 17.2、<span id="scope">这份练习能验证到哪里</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **可在本机复核的代码**　示例按 Swift 6 语言模式、MacOS 14 部署目标，使用 Xcode 27.3 的 Mac SDK 和 Swift 6.4.4 编译器检查。LineDesk 的三阶段、计数器、菜单栏工具和文档入口都能分别编译。两套完整 AppKit 实现均已编译链接，Swift 版分别检查了默认隔离为 MainActor 和 nonisolated 的配置。OC 版用 [**Clang**](https://clang.llvm.org/) 开启 ARC 编译。
- **实际跑过的内容**　窗口图来自本机加载的 SwiftUI 内容视图，预填了示例原文。去重规则、样本读取、文件大小边界和编码错误做了独立测试。AppKit 计数器触发两次按钮后显示「点了 2 次」，搜索控制器能安装进同一扇窗。两套 AppKit 版还分别在进程内触发了填入示例和预览开关，核对两窗状态互相独立、文本修改后刷新、UTF-8 读写、64 KiB 上限和异常输入。
- **需要在应用里动手的内容**　多窗口菜单焦点、沙盒选择器授权、导出与取消、系统恢复、不同系统版本和签名公证，按各章步骤分别验证。窗口截图和类型检查不能证明这些交互全部通过。三套源代码包仅供学习，文件导入限定小型 UTF-8 文本，普通窗口不自动保存草稿。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
