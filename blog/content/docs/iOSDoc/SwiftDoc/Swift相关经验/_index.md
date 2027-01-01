---
title: "Swift相关经验"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1370
summary: "📚 目录（点击展开 / 收起） - 前言 - 一、Swift语法精讲 - 1.1、语法与声明 - 1.1.1、关键字与符号速查 - 1.1.2、可选值：有值或无值 - 1.1.3、where：追加条件 - 1.1.4、访问控制：限制使用范围（6） - 1.2、类型：先选值还是引用 - 1.2.1、结构体、类与枚举 - 1.2.2、元组：临时组合多个值 - 1"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [前言](#%E5%89%8D%E8%A8%80)
- [一、Swift语法精讲](#swift-guide)
  - [1.1、语法与声明](#%E8%AF%AD%E6%B3%95)
    - [1.1.1、关键字与符号速查](#%E5%85%B3%E9%94%AE%E5%AD%97)
    - [1.1.2、可选值：有值或无值](#%E5%8F%AF%E9%80%89%E5%80%BC)
    - [1.1.3、where：追加条件](#where)
    - [1.1.4、访问控制：限制使用范围（6）](#%E8%AE%BF%E9%97%AE%E6%8E%A7%E5%88%B6)
  - [1.2、类型：先选值还是引用](#%E7%B1%BB%E5%9E%8B)
    - [1.2.1、结构体、类与枚举](#%E5%80%BC%E4%B8%8E%E5%BC%95%E7%94%A8)
    - [1.2.2、元组：临时组合多个值](#%E5%85%83%E7%BB%84)
    - [1.2.3、static 与 final](#static-final)
    - [1.2.4、Any 与 AnyObject](#Any-AnyObject)
    - [1.2.5、Objective-C 互操作](#OC%E4%BA%92%E6%93%8D%E4%BD%9C)
  - [1.3、内存：区分语义、布局与生命周期](#%E5%86%85%E5%AD%98)
    - [1.3.1、内存区域与执行上下文](#%E5%86%85%E5%AD%98%E5%8C%BA%E5%9F%9F)
    - [1.3.2、字节对齐：起始地址满足倍数要求](#%E5%AD%97%E8%8A%82%E5%AF%B9%E9%BD%90)
    - [1.3.3、Copy-on-Write：共享到写入前](#COW)
    - [1.3.4、ARC：管理强引用，不自动打破环](#ARC)
  - [1.4、函数与闭包：把行为作为值传递](#%E9%97%AD%E5%8C%85)
    - [1.4.1、函数类型与闭包简写](#%E5%87%BD%E6%95%B0%E7%B1%BB%E5%9E%8B)
    - [1.4.2、尾随闭包：把末尾闭包放到括号外](#%E5%B0%BE%E9%9A%8F%E9%97%AD%E5%8C%85)
    - [1.4.3、逃逸与捕获](#%E9%80%83%E9%80%B8%E4%B8%8E%E6%8D%95%E8%8E%B7)
    - [1.4.4、@autoclosure：把表达式延后求值](#%E8%87%AA%E5%8A%A8%E9%97%AD%E5%8C%85)
    - [1.4.5、mutating 修改值类型自身，inout 修改调用方传入的变量](#mutating-inout)
  - [1.5、集合操作专题：从循环到 map、joined 与 reduce](#%E9%9B%86%E5%90%88)
    - [1.5.1、数组、集合与字符串](#%E6%95%B0%E7%BB%84)
    - [1.5.2、map：每一项都换成一个新值](#map)
    - [1.5.3、compactMap：只收转换成功的值](#compactMap)
    - [1.5.4、filter：按条件保留原值](#filter)
    - [1.5.5、split：把一段文字拆成多段](#split)
    - [1.5.6、joined：把现成的片段接起来](#joined)
    - [1.5.7、flatMap：每一项变成一组，再展开一层](#flatMap)
    - [1.5.8、reduce：把一串值算成一个结果](#reduce)
    - [1.5.9、reduce(into:)：边遍历边更新结果](#reduce-into)
    - [1.5.10、forEach：逐个执行动作](#forEach)
    - [1.5.11、组合处理：从多行文本到词频表](#%E9%9B%86%E5%90%88%E9%93%BE)
    - [1.5.12、lazy：需要结果时再计算](#lazy-sequence)
    - [1.5.13、同步序列：每次计算下一个值](#%E5%90%8C%E6%AD%A5%E5%BA%8F%E5%88%97)
  - [1.6、泛型与协议：表达类型关系](#%E6%B3%9B%E5%9E%8B)
    - [1.6.1、泛型：类型参数化](#%E7%B1%BB%E5%9E%8B%E5%8F%82%E6%95%B0%E5%8C%96)
    - [1.6.2、协议：能力清单](#%E5%8D%8F%E8%AE%AE)
    - [1.6.3、associatedtype：协议中的类型占位](#%E5%85%B3%E8%81%94%E7%B1%BB%E5%9E%8B)
    - [1.6.4、some、any 与泛型](#some-any)
    - [1.6.5、协议扩展、组合与条件遵循](#%E5%8D%8F%E8%AE%AE%E6%89%A9%E5%B1%95)
    - [1.6.6、代理与隔离边界](#%E4%BB%A3%E7%90%86%E5%8D%8F%E8%AE%AE)
  - [1.7、属性、初始化与扩展](#%E5%B1%9E%E6%80%A7%E4%B8%8E%E5%88%9D%E5%A7%8B%E5%8C%96)
    - [1.7.1、属性：存储、计算与观察](#%E5%B1%9E%E6%80%A7)
    - [1.7.2、属性包装器：复用属性读写逻辑](#%E5%B1%9E%E6%80%A7%E5%8C%85%E8%A3%85%E5%99%A8)
    - [1.7.3、初始化：建立可用实例](#%E5%88%9D%E5%A7%8B%E5%8C%96)
    - [1.7.4、extension：补能力，不补实例存储](#extension)
    - [1.7.5、单例：统一入口，另管状态安全](#%E5%8D%95%E4%BE%8B)
  - [1.8、异步与 Task：管理工作及生命周期](#Task)
    - [1.8.1、async 可挂起，await 标出等待位置](#async-await)
    - [1.8.2、Task：从同步入口启动异步流程](#Task%E7%94%9F%E5%91%BD%E5%91%A8%E6%9C%9F)
    - [1.8.3、结构化并发：子任务不离开作用域](#%E7%BB%93%E6%9E%84%E5%8C%96%E5%B9%B6%E5%8F%91)
    - [1.8.4、取消与超时：主动检查，明确退出](#%E5%8F%96%E6%B6%88)
    - [1.8.5、Continuation：把一次回调接成异步返回](#Continuation)
    - [1.8.6、旧并发 API 的迁移方向](#%E5%B9%B6%E5%8F%91%E8%BF%81%E7%A7%BB)
  - [1.9、Actor：隔离共享可变状态](#Actor)
    - [1.9.1、声明、访问与返回快照](#Actor%E5%85%A5%E9%97%A8)
    - [1.9.2、可重入：等待期间，共享状态仍可变化](#Actor%E9%87%8D%E5%85%A5)
    - [1.9.3、合并请求：先登记 Task，再等待结果](#Actor%E5%8E%BB%E9%87%8D)
    - [1.9.4、Sendable：跨隔离域传值的安全契约](#Sendable)
    - [1.9.5、nonisolated：不进入所属 Actor 的隔离](#nonisolated)
    - [1.9.6、@MainActor：统一 UI 状态的隔离归属](#MainActor)
    - [1.9.7、Actor、类与锁的选型](#Actor%E9%80%89%E5%9E%8B)
  - [1.10、事件流与 Combine 专题](#%E4%BA%8B%E4%BB%B6%E6%B5%81)
    - [1.10.1、AsyncStream：把多次事件变成异步序列](#AsyncStream)
    - [1.10.2、Combine 专题：从接收通知到处理连续输入](#Combine)
      - [1.10.2.1、下游一次要几个值](#Combine%E9%9C%80%E6%B1%82)
      - [1.10.2.2、事件与状态，先看晚来的订阅者能收到什么](#Combine%E4%BA%8B%E4%BB%B6%E6%BA%90)
      - [1.10.2.3、操作符与调度：按想得到的结果选](#Combine%E6%93%8D%E4%BD%9C%E7%AC%A6)
      - [1.10.2.4、搜索实战：旧结果晚到、请求失败、清空输入](#Combine%E6%90%9C%E7%B4%A2)
      - [1.10.2.5、@Published 与属性写入顺序](#Published)
    - [1.10.3、异步接口选型](#%E4%BA%8B%E4%BB%B6%E6%B5%81%E9%80%89%E5%9E%8B)
  - [1.11、@ 标记、可用性与编译边界](#%E5%B1%9E%E6%80%A7%E6%A0%87%E8%AE%B0)
    - [1.11.1、@ 标记分类与跳转表](#%E6%A0%87%E8%AE%B0%E5%88%86%E7%B1%BB)
    - [1.11.2、@available 声明要求，#available 选择运行路径](#%E5%8F%AF%E7%94%A8%E6%80%A7)
    - [1.11.3、@main 与可执行目标的入口](#main)
    - [1.11.4、内联：用函数体替代调用](#%E5%86%85%E8%81%94)
    - [1.11.5、编译诊断和未知分支](#%E6%A0%87%E8%AE%B0%E9%80%9F%E6%9F%A5)
    - [1.11.6、从选择子到函数调用约定](#attr-objc)
    - [1.11.7、界面文件中的连接与设计属性](#attr-ib)
    - [1.11.8、任务上下文、隔离和旧接口](#attr-async)
    - [1.11.9、宏、包装器与结果构建器](#attr-macro)
    - [1.11.10、动态成员与可调用实例](#attr-dynamic)
    - [1.11.11、发布库时的承诺](#attr-library)
  - [1.12、网络与 JSON：请求、校验、解码分开](#%E7%BD%91%E7%BB%9C%E8%AF%B7%E6%B1%82)
    - [1.12.1、URLSession：先检查 HTTP，再解码业务](#URLSession)
    - [1.12.2、POST、下载与上传](#%E4%B8%8A%E4%BC%A0%E4%B8%8B%E8%BD%BD)
    - [1.12.3、Codable：按模型编解码](#Codable)
    - [1.12.4、从传输到模型，怎样定位失败的位置](#%E7%BD%91%E7%BB%9C%E5%BA%93)
  - [1.13、基础设施：网络分层、数据结构与锁](#%E5%9F%BA%E7%A1%80%E8%AE%BE%E6%96%BD)
    - [1.13.1、网络分层（7）：定位故障所在范围](#%E7%BD%91%E7%BB%9C%E5%88%86%E5%B1%82)
    - [1.13.2、数据结构（13）：按访问方式选](#%E6%95%B0%E6%8D%AE%E7%BB%93%E6%9E%84)
    - [1.13.3、锁（6）：保护完整临界区](#%E9%94%81)
  - [1.14、计时：唤醒刷新，不充当时间真值](#%E8%AE%A1%E6%97%B6)
    - [1.14.1、四种原生计时机制](#%E8%AE%A1%E6%97%B6%E5%86%85%E6%A0%B8)
    - [1.14.2、低频刷新与异步等待](#%E8%AE%A1%E6%97%B6%E7%A4%BA%E4%BE%8B)
    - [1.14.3、列表复用与停止时机](#timer-lifecycle)
- [二、FAQ（面试）](#FAQ)
  - [2.1、泛型解决什么问题？](#FAQ-%E6%B3%9B%E5%9E%8B)
  - [2.2、协议有什么用？](#FAQ-%E5%8D%8F%E8%AE%AE)
  - [2.3、some、any 与泛型怎样区分？](#FAQ-some-any)
  - [2.4、associatedtype 和枚举关联值有什么区别？](#FAQ-%E5%85%B3%E8%81%94%E7%B1%BB%E5%9E%8B)
  - [2.5、协议扩展的方法会被具体实现替换吗？](#FAQ-%E5%8D%8F%E8%AE%AE%E6%B4%BE%E5%8F%91)
  - [2.6、结构体与类的核心区别是什么？](#FAQ-%E5%80%BC%E7%B1%BB%E5%9E%8B)
  - [2.7、结构体一定在栈上吗？size 与 stride 有什么区别？](#FAQ-%E5%86%85%E5%AD%98)
  - [2.8、COW 就是深拷贝和线程安全吗？](#FAQ-COW)
  - [2.9、闭包为什么会形成循环引用？](#FAQ-ARC)
  - [2.10、@escaping 表示异步吗？](#FAQ-%E9%97%AD%E5%8C%85)
  - [2.11、mutating 和 inout 的区别是什么？](#FAQ-mutating)
  - [2.12、map、compactMap、flatMap 怎样选？](#FAQ-map)
  - [2.13、joined 一定返回数组吗？](#FAQ-joined)
  - [2.14、指定、便捷和 required 初始化器怎样配合？](#FAQ-%E5%88%9D%E5%A7%8B%E5%8C%96)
  - [2.15、extension 能增加存储属性吗？](#FAQ-%E6%89%A9%E5%B1%95)
  - [2.16、所有 @ 标记都是属性包装器吗？](#FAQ-%E5%8C%85%E8%A3%85%E5%99%A8)
  - [2.17、static let 单例线程安全吗？](#FAQ-%E5%8D%95%E4%BE%8B)
  - [2.18、public 与 open 有什么区别？](#FAQ-%E8%AE%BF%E9%97%AE%E6%8E%A7%E5%88%B6)
  - [2.19、async、await、Task 都代表后台线程吗？](#FAQ-Task)
  - [2.20、Task 创建在另一个 Task 内，就是结构化子任务吗？](#FAQ-%E7%BB%93%E6%9E%84%E5%8C%96)
  - [2.21、cancel 会立即停止任务吗？](#FAQ-%E5%8F%96%E6%B6%88)
  - [2.22、Continuation 最重要的约束是什么？](#FAQ-Continuation)
  - [2.23、Actor 比普通 class 多解决了什么？](#FAQ-Actor)
  - [2.24、用了 Actor，为什么还可能超发名额？](#FAQ-%E9%87%8D%E5%85%A5)
  - [2.25、把 class 改成 actor，就不会重复请求了吗？](#FAQ-%E5%8E%BB%E9%87%8D)
  - [2.26、Sendable 加了锁吗？不写会怎样？](#FAQ-Sendable)
  - [2.27、nonisolated、MainActor、Sendable 各管什么？](#FAQ-%E9%9A%94%E7%A6%BB)
  - [2.28、Actor 方法没写 async，为什么外部还要 await？](#FAQ-Actor-await)
  - [2.29、Actor 能继承、保证 FIFO 或自动加速吗？](#FAQ-Actor%E8%BE%B9%E7%95%8C)
  - [2.30、Actor 与锁怎样选择？](#FAQ-%E9%94%81)
  - [2.31、AsyncStream 与 Continuation 怎样区分？](#FAQ-%E6%B5%81)
  - [2.32、Combine 的订阅为什么刚建立就没了？](#FAQ-Combine)
  - [2.33、subscribe(on:) 与 receive(on:) 有什么区别？](#FAQ-%E8%B0%83%E5%BA%A6)
  - [2.34、@Published 发出新值时，属性已经改了吗？](#FAQ-Published)
  - [2.35、Combine 搜索怎样避免旧结果覆盖新结果？](#FAQ-%E6%90%9C%E7%B4%A2%E6%B5%81)
  - [2.36、@available 与条件编译有什么区别？](#FAQ-%E5%8F%AF%E7%94%A8%E6%80%A7)
  - [2.37、@inlinable 会强制内联吗？](#FAQ-%E5%86%85%E8%81%94)
  - [2.38、URLSession 没报错，就代表 HTTP 成功吗？](#FAQ-%E7%BD%91%E7%BB%9C)
  - [2.39、模型有默认值，JSON 缺字段就一定能解码吗？](#FAQ-%E8%A7%A3%E7%A0%81)
  - [2.40、哪个 Timer 最精确，能在后台一直跑吗？](#FAQ-%E8%AE%A1%E6%97%B6)
  - [2.41、链表插删一定比数组快吗？](#FAQ-%E6%95%B0%E6%8D%AE%E7%BB%93%E6%9E%84)
  - [2.42、HTTP 一定基于 TCP 吗？](#FAQ-%E7%BD%91%E7%BB%9C%E5%88%86%E5%B1%82)
  - [2.43、圆角卡片滚动卡顿，一定是离屏渲染吗？](#faq-offscreen)
  - [2.44、内存管理交给 ARC，为什么还会 OOM？怎样定位？](#faq-oom)
- [三、Swift 语言特性](#swift-language-features)
  - [3.1、注解](#jobs-toc-heading-147)
    - [3.1.1、系统注解](#jobs-toc-heading-148)
      - [3.1.1.1、@available(...)/ @unavailable(...)](#jobs-toc-heading-149)
      - [3.1.1.2、@main指定程序入口](#jobs-toc-heading-150)
      - [3.1.1.3、@inlinable/ @usableFromInline](#jobs-toc-heading-151)
      - [3.1.1.4、@frozen](#jobs-toc-heading-152)
      - [3.1.1.5、@discardableResult](#jobs-toc-heading-153)
      - [3.1.1.6、@escaping](#jobs-toc-heading-154)
      - [3.1.1.7、@autoclosure](#jobs-toc-heading-155)
      - [3.1.1.8、@Sendable](#jobs-toc-heading-156)
      - [3.1.1.9、@MainActor/ 自定义 @globalActor](#jobs-toc-heading-157)
      - [3.1.1.10、@preconcurrency](#jobs-toc-heading-158)
      - [3.1.1.11、@objc/ @objcMembers/ @nonobjc](#jobs-toc-heading-159)
      - [3.1.1.12、@warn\_unqualified\_access](#jobs-toc-heading-160)
      - [3.1.1.13、@dynamicMemberLookup & @dynamicCallable](#jobs-toc-heading-161)
      - [3.1.1.14、@resultBuilder](#jobs-toc-heading-162)
      - [3.1.1.15、@testable import ModuleName](#jobs-toc-heading-163)
      - [3.1.1.16、@IBAction/ @IBOutlet](#jobs-toc-heading-164)
      - [3.1.1.17、@IBInspectable/ @IBDesignable](#jobs-toc-heading-165)
      - [3.1.1.18、@NSManaged](#jobs-toc-heading-166)
      - [3.1.1.19、@NSCopying](#jobs-toc-heading-167)
      - [3.1.1.20、@State/@Binding/@StateObject/@ObservedObject/@Environment/@EnvironmentObject/@AppStorage/@SceneStorage/@FocusState](#jobs-toc-heading-168)
      - [3.1.1.21、@Published](#jobs-toc-heading-169)
      - [3.1.1.22、@unchecked](#jobs-toc-heading-170)
      - [3.1.1.23、@resultBuilder](#jobs-toc-heading-171)
      - [3.1.1.24、@ViewBuilder](#jobs-toc-heading-172)
      - [3.1.1.25、@SceneBuilder](#jobs-toc-heading-173)
      - [3.1.1.26、@ToolbarContentBuilder](#jobs-toc-heading-174)
      - [3.1.1.27、@CommandsBuilder](#jobs-toc-heading-175)
      - [3.1.1.28、@LibraryContentBuilder](#jobs-toc-heading-176)
    - [3.1.2、🙋 自定义注解](#jobs-toc-heading-177)
  - [3.2、协议](#jobs-toc-heading-178)
  - [3.3、属性](#jobs-toc-heading-179)
    - [3.3.1、存储属性](#jobs-toc-heading-180)
    - [3.3.2、计算属性](#jobs-toc-heading-181)
    - [3.3.3、类型属性](#jobs-toc-heading-182)
    - [3.3.4、延迟存储属性（懒加载）](#jobs-toc-heading-183)
    - [3.3.5、属性观察器](#jobs-toc-heading-184)
  - [3.4、属性包装器 @propertyWrapper](#jobs-toc-heading-185)
  - [3.5、💼 Swift 闭包](#jobs-toc-heading-186)
    - [3.5.1、闭包表达式](#jobs-toc-heading-187)
    - [3.5.2、Swift 里的闭包分类](#jobs-toc-heading-188)
      - [3.5.2.1、🌪️ 尾随闭包（语法糖）](#jobs-toc-heading-189)
      - [3.5.2.2、逃逸@escaping/非逃逸闭包](#jobs-toc-heading-190)
      - [3.5.2.3、自动（惰性）闭包@autoclosure](#jobs-toc-heading-191)
    - [3.5.3、闭包的简写](#jobs-toc-heading-192)
  - [3.7、单例](#jobs-toc-heading-193)
    - [3.7.1、无法主动销毁的单例](#jobs-toc-heading-194)
      - [3.7.1.1、推荐写法](#jobs-toc-heading-195)
      - [3.7.1.2、其他写法（对比）](#jobs-toc-heading-196)
    - [3.7.2、可以主动销毁的单例](#jobs-toc-heading-197)
  - [3.8、Swift派发（Dispatch）](#jobs-toc-heading-198)
    - [3.8.1、静态派发](#jobs-toc-heading-199)
    - [3.8.2、虚拟派发](#jobs-toc-heading-200)
    - [3.8.3、动态派发](#jobs-toc-heading-201)
    - [3.8.4、直接派发](#jobs-toc-heading-202)
  - [3.9、Swift 高阶函数](#jobs-toc-heading-203)
    - [3.9.1、joined()](#jobs-toc-heading-204)
  - [3.10、Swift 没有直接的KVO](#jobs-toc-heading-205)
  - [3.11、throw/do/try/catch/finally](#jobs-toc-heading-206)
  - [3.12、⏰ 定时器](#jobs-toc-heading-207)
    - [3.12.1、定时器分类](#jobs-toc-heading-208)
      - [3.12.1.1、Foundation.Timer（NSTimer）](#jobs-toc-heading-209)
      - [3.12.1.2、DispatchSourceTimer（GCD 计时器）](#jobs-toc-heading-210)
      - [3.12.1.3、CADisplayLink（逐帧定时）](#jobs-toc-heading-211)
      - [3.12.1.4、Combine 的 Timer.TimerPublisher](#jobs-toc-heading-212)
      - [3.12.1.5、Swift  并发的软定时器（Task.sleep / Clock）](#jobs-toc-heading-213)
    - [3.12.2、精度、耗电与后台的硬约束](#jobs-toc-heading-214)
    - [3.12.3、RunLoop 模式与线程模型](#jobs-toc-heading-215)
    - [3.12.4、典型场景代码片段](#jobs-toc-heading-216)
    - [3.12.5、SwiftUI@定时器](#jobs-toc-heading-217)
    - [3.12.6、时间来源与校正](#jobs-toc-heading-218)
  - [3.13、JSONDecoder](#jobs-toc-heading-219)
  - [3.14、Subscript](#jobs-toc-heading-220)
  - [3.15、inout](#jobs-toc-heading-221)
    - [3.15.1、基本用法](#jobs-toc-heading-222)
    - [3.15.2、参数传递的比较](#jobs-toc-heading-223)
    - [3.15.3、inout的限制](#jobs-toc-heading-224)
    - [3.15.4、使用场景](#jobs-toc-heading-225)
    - [3.15.5、底层理解](#jobs-toc-heading-226)
  - [3.16、Swift 数值类型](#jobs-toc-heading-227)
    - [3.16.1、整数类型（内建）](#jobs-toc-heading-228)
    - [3.16.2、浮点数类型（内建）](#jobs-toc-heading-229)
    - [3.16.3、其他数值相关类型](#jobs-toc-heading-230)
    - [3.16.4、特殊类型 / 标记](#jobs-toc-heading-231)
  - [3.17、Swift关键字用作变量名](#jobs-toc-heading-232)
  - [3.18、Swift方法的重载](#jobs-toc-heading-233)
  - [3.19、Swift.extension](#jobs-toc-heading-234)
    - [3.19.1、Swift.extension的基本使用](#jobs-toc-heading-235)
    - [3.19.2、Swift.extension的限制使用](#jobs-toc-heading-236)
  - [3.20、返回类对象](#jobs-toc-heading-237)
  - [3.21、Swift.Actor（高阶用法）](#jobs-toc-heading-238)
  - [3.22、@available 的使用示例](#jobs-toc-heading-239)
    - [3.22.1、基本语法](#jobs-toc-heading-240)
    - [3.22.2、常见写法示例](#jobs-toc-heading-241)
  - [3.23、嵌套定义](#jobs-toc-heading-242)
    - [3.23.1、嵌套 class](#jobs-toc-heading-243)
    - [3.23.2、嵌套 struct](#jobs-toc-heading-244)
    - [3.23.3、嵌套 enum](#jobs-toc-heading-245)
    - [3.23.4、嵌套 protocol](#jobs-toc-heading-246)
    - [3.23.5、嵌套 actor（Swift 5.5+）](#jobs-toc-heading-247)
    - [3.23.6、嵌套 func](#jobs-toc-heading-248)
    - [3.23.7、🚫不支持嵌套的（仅备注）](#jobs-toc-heading-249)
  - [3.24、typealias](#jobs-toc-heading-250)
  - [3.25、编译器（方法过期）警告抑制](#jobs-toc-heading-251)
  - [3.26、按钮的配置项](#jobs-toc-heading-252)
  - [3.27、iOS模拟器剔除](#jobs-toc-heading-253)
  - [3.28、guard 🆚 if](#jobs-toc-heading-254)
    - [3.28.1、参入校验 + 早退出](#jobs-toc-heading-255)
    - [3.28.2、Optional 绑定 🆚 判空取值](#jobs-toc-heading-256)
    - [3.28.3、多条件拍平（减少嵌套）](#jobs-toc-heading-257)
    - [3.28.4、循环中过滤（continue/break）](#jobs-toc-heading-258)
    - [3.28.5、有则用传入、无则默认](#jobs-toc-heading-259)
    - [3.28.6、抛错/失败即退出](#jobs-toc-heading-260)
    - [3.28.7、 初始化流程中的“守卫”](#jobs-toc-heading-261)
    - [3.28.8、清理/收尾（defer 对比）](#jobs-toc-heading-262)
  - [3.29、as](#jobs-toc-heading-263)
    - [3.29.1、as ➤ 编译期上转型/桥接/字面量定型](#jobs-toc-heading-264)
    - [3.29.2、as? ➤ 可选向下转型，失败返回 nil](#jobs-toc-heading-265)
    - [3.29.3、as! ➤ 强制向下转型，失败崩溃](#jobs-toc-heading-266)
  - [3.30、defer](#jobs-toc-heading-267)
    - [3.30.1、核心语义（必须掌握）](#jobs-toc-heading-268)
    - [3.30.2、作用域绑定（非常关键）](#jobs-toc-heading-269)
    - [3.30.3、变量捕获（容易误解）](#jobs-toc-heading-270)
    - [3.30.4、async 场景（现代 Swift 必会）](#jobs-toc-heading-271)
    - [3.30.5、不会执行的情况](#jobs-toc-heading-272)
    - [3.30.6、⚠️ 最大坑：作用域错位（异步 / 逃逸闭包）](#jobs-toc-heading-273)
    - [3.30.7、锁 & 并发（经典误用）](#jobs-toc-heading-274)
    - [3.30.8、性能注意（热路径）](#jobs-toc-heading-275)
    - [3.30.9、使用建议（工程实践）](#jobs-toc-heading-276)
    - [3.30.10、一句话总结](#jobs-toc-heading-277)
  - [3.31、UIAlertController](#jobs-toc-heading-278)
  - [3.32、NSProxy](#jobs-toc-heading-279)
  - [3.33、Foundation.Decimal](#jobs-toc-heading-280)
    - [3.33.1、为啥不用 Double？](#jobs-toc-heading-281)
    - [3.33.2、与 NSDecimalNumber 的关系](#jobs-toc-heading-282)
    - [3.33.3、实战建议](#jobs-toc-heading-283)
  - [3.34、Swift 随机](#jobs-toc-heading-284)
  - [3.35、Task](#jobs-toc-heading-285)
  - [3.36、溢出运算符](#jobs-toc-heading-286)
  - [3.37、mutating](#jobs-toc-heading-287)
- [四、FAQ（工程实践）](#swift-project-faq)
  - [4.1、Swift 纯类 🆚 NSObject 子类](#jobs-toc-heading-289)
  - [4.2、Swift 属性观察器 🆚 Objc KVO](#jobs-toc-heading-290)
  - [4.3、Swift 中 struct 和 class 的主要区别](#jobs-toc-heading-291)
    - [4.3.1、🔹 为什么Swift 推荐：多用 struct，少用 class？](#jobs-toc-heading-292)
    - [4.3.2、📌 什么时候一定要用 class?](#jobs-toc-heading-293)
  - [4.4、Swift 可以像ObjC那样访问内存吗？](#jobs-toc-heading-294)
    - [4.4.1、Swift 内存访问方式](#jobs-toc-heading-295)
  - [4.5、print 🆚 debugPrint](#jobs-toc-heading-296)
  - [4.6、普通参数传递 🆚 inout 参数传递](#jobs-toc-heading-297)
  - [4.7、throw/do/try/catch/finally 为什么在Objc里面几乎不用，而Swift里面却被大量使用？](#jobs-toc-heading-298)
  - [4.8、API 🆚 ABI](#jobs-toc-heading-299)
  - [4.9、Swift 中NSObject 🆚 NSObjectProtocol](#jobs-toc-heading-300)
    - [4.9.1、相关定义与继承关系](#jobs-toc-heading-301)
    - [4.9.2、NSObjectProtocol 是 Objc 世界所有对象的最小公共接口](#jobs-toc-heading-302)
  - [4.10、什么是ABI不兼容？](#jobs-toc-heading-303)
  - [4.11、📃文件 \*.xcuserstate](#jobs-toc-heading-304)
  - [4.12、OC.NSString 🆚 Swift.String](#jobs-toc-heading-305)
    - [4.12.1、OC.NSString](#jobs-toc-heading-306)
    - [4.12.2、Swift.String](#jobs-toc-heading-307)
    - [4.12.3、互转方法](#jobs-toc-heading-308)
  - [4.13、A()可能是：](#jobs-toc-heading-309)
  - [4.14、Swift.Actor 🆚 Swift.Class](#jobs-toc-heading-310)
  - [4.15、Objc.id 🆚 Swift.AnyObject 🆚 Swift.Any](#jobs-toc-heading-311)
  - [4.16、连续打包（不修改代码）产物Hash不一样](#jobs-toc-heading-312)
  - [4.17、桥接视图](#jobs-toc-heading-313)
    - [4.17.1、文件路径](#jobs-toc-heading-314)
    - [4.17.2、介绍](#jobs-toc-heading-315)
  - [4.18、UIButton的配置冲突问题](#jobs-toc-heading-316)
  - [4.19、Swift.class 🆚 Swift .enum 🆚 Swift .struct](#jobs-toc-heading-317)
    - [4.19.1、核心语义差异（值类型 🆚 引用类型）](#jobs-toc-heading-318)
    - [4.19.2、语言特性对比表](#jobs-toc-heading-319)
    - [4.19.3、生命周期与内存模型](#jobs-toc-heading-320)
    - [4.19.4、使用场景建议](#jobs-toc-heading-321)
    - [4.19.5、实战设计建议](#jobs-toc-heading-322)
    - [4.19.6、从工程维度总结](#jobs-toc-heading-323)
  - [4.20、class 🆚 static](#jobs-toc-heading-324)
  - [4.21、重写 / 覆写 🆚 重载](#jobs-toc-heading-325)
  - [4.22、DispatchQueue.main.async 🆚 @MainActor](#jobs-toc-heading-326)
    - [4.22.1、核心对比](#jobs-toc-heading-327)
    - [4.22.2、组合关系](#jobs-toc-heading-328)
    - [4.22.3、典型写法对照](#jobs-toc-heading-329)
  - [4.23、普通字符串（大量转义）🆚 原始字符串（一眼看懂）](#jobs-toc-heading-330)
  - [4.24、⛑️ \[weak self\] 🆚 \[unowned self\]](#jobs-toc-heading-331)
  - [4.25、为什么在Masonry/SnapKit里面可以不用weak化的self❓](#jobs-toc-heading-332)
  - [4.26、Objc.字典 🆚 Swift.字典](#jobs-toc-heading-333)
  - [4.27、数组是引用类型还是值类型❓](#jobs-toc-heading-334)
  - [4.28、Copy-On-Write（第一次写入且有共享时：才真的复制）](#jobs-toc-heading-335)
  - [4.29、混编 Objective-C 和 Swift 会增加包体大小吗？](#jobs-toc-heading-336)

</details>
<!-- jobs-toc:end -->

---

## <span id="前言">前言</span>

> 当前总行数：4540（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[打开Swift交互官网](./官网/html-index-html/)

[语法精讲](#swift-guide) · [面试问答](#FAQ) · [语言特性与示例](#swift-language-features) · [工程实践 FAQ](#swift-project-faq) · [返回项目](../../../)

> 从 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 转到 <u>[**Swift**](https://www.swift.org/)</u>，先抓住三个问题。这个变量存的是值还是引用？这段闭包由谁持有？等待结果期间，谁还可以改动状态？

| 从熟悉的写法出发 | 先读 | 再看 |
| --- | --- | --- |
| 对空对象发消息 | [可选值与解包](#可选值) | [解码时区分缺字段和类型错误](#Codable) |
| Block 和代理 | [函数类型](#函数类型) · [逃逸与捕获](#逃逸与捕获) | [代理的弱引用](#代理协议) · [ARC](#ARC) |
| 遍历 NSArray 拼字符串 | [集合操作选用表](#集合) | [逐项转换](#map) · [拼接与展开](#joined) |
| 回调、串行队列和通知 | [并发迁移](#并发迁移) · [<font color=red><b>Actor</b></font>](#Actor入门) | [<font color=red><b>Combine</b></font> 专题](#Combine) · [搜索结果乱序](#Combine搜索) |
| 读到陌生的 @ 标记 | [按作用和位置查表](#标记分类) | [属性包装器](#属性包装器) · [主线程隔离](#MainActor) |
| 列表滑动不流畅或进程退出 | [离屏渲染](#faq-offscreen) · [内存管理与 OOM](#faq-oom) | [<font color=red>F</font><font color=green>A</font><font color=blue>Q</font>（面试）](#FAQ) |

前两章的示例采用 <u>[**Swift**](https://www.swift.org/)</u> 6 语言模式，未标注声明的默认隔离设为 <font color=red><b>nonisolated</b></font>。涉及 <code><font color=red><b>Task</b></font>.sleep(<font color=red><b>for</b></font>:)</code> 等接口的示例以 [**iOS**](https://developer.apple.com/ios/) 16 或更高版本为例。需要前文类型或函数的示例会标明出处。视图、状态和布局另见 [SwiftUI 相关经验](../../swiftuidoc/swiftui-相关经验/)。

## 一、<span id="swift-guide"><u>[**Swift**](https://www.swift.org/)</u>语法精讲</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 1.1、<span id="语法">语法与声明</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

读函数声明时，先看名字和参数，再看返回类型。遇到 <font color=red><b>async</b></font> 或 <font color=red><b>throws</b></font>，再判断调用方要不要等待或处理错误。

#### 1.1.1、<span id="关键字">关键字与符号速查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 写法 | 含义 |
| --- | --- |
| <code><font color=red><b>let</b></font></code> / <code><font color=red><b>var</b></font></code> | 不可重新赋值 / 可以重新赋值 |
| <code><font color=red><b>func</b></font></code> / <code><font color=red><b>return</b></font></code> | 定义函数 / 返回结果 |
| <code><font color=red><b>struct</b></font></code> / <code><font color=red><b>class</b></font></code> / <code><font color=red><b>enum</b></font></code> / <code><font color=red><b>actor</b></font></code> | 结构体 / 类 / 枚举 / 隔离状态的引用类型 |
| <code><font color=red><b>protocol</b></font></code> / <code><font color=red><b>extension</b></font></code> | 约定能力 / 补充能力 |
| <code><font color=red><b>self</b></font></code> / <code><font color=red><b>Self</b></font></code> | 当前实例 / 当前类型关系中的自身类型 |
| <code>T.<font color=red><b>Type</b></font></code> / <code>T.<font color=red><b>self</b></font></code> | 类型值的类型 / 把类型本身作为值传递 |
| <code><font color=red><b>_</b></font></code> | 忽略值，或省略外部参数标签 |
| `->` / <code><font color=red><b>in</b></font></code> | 返回类型 / 分隔闭包参数与闭包体 |
| `$0` / `$1` | 闭包的第一个 / 第二个参数，不限于单参数闭包 |
| `\(表达式)` | 字符串插值：把结果放进字符串 |
| `\.name` | KeyPath：描述从根值访问 `name` 的路径 |
| <code><font color=red><b>is</b></font></code> / <code><font color=red><b>as</b></font>?</code> / <code><font color=red><b>as</b></font>!</code> | 检查类型 / 尝试转换 / 强制转换，失败崩溃 |
| `==` / `===` | 比较相等 / 判断两个类引用是否指向同一实例 |
| <font color=red><b>if</b></font> / <font color=red><b>guard</b></font> / <font color=red><b>else</b></font> | 条件成立时执行分支，或在不满足条件时提前退出 |
| <font color=red><b>switch</b></font> / <font color=red><b>case</b></font> / <font color=red><b>default</b></font> | 匹配模式，处理其余情况 |
| <font color=red><b>for</b></font> / <font color=red><b>in</b></font> / <font color=red><b>while</b></font> / <font color=red><b>repeat</b></font> | 遍历元素、先判断再循环、先执行再判断 |
| <font color=red><b>break</b></font> / <font color=red><b>continue</b></font> / <font color=red><b>defer</b></font> | 提前退出、跳过本轮、离开作用域时执行清理 |
| <font color=red><b>do</b></font> / <font color=red><b>try</b></font> / <font color=red><b>throws</b></font> / <font color=red><b>throw</b></font> / <font color=red><b>catch</b></font> | 划定处理范围、调用可抛错函数、声明可抛错、抛出错误、捕获错误 |
| <font color=red><b>async</b></font> / <font color=red><b>await</b></font> | 声明可挂起的函数、标出可能挂起的位置 |
| <font color=red><b>import</b></font> / <font color=red><b>typealias</b></font> | 引入模块、为已有类型取别名 |
| <font color=red><b>true</b></font> / <font color=red><b>false</b></font> | 布尔值，分别表示条件成立或不成立 |
| <font color=red><b>super</b></font> / <font color=red><b>override</b></font> | 访问父类的实现、明确声明重写 |
| <font color=red><b>init</b></font> / <font color=red><b>deinit</b></font> | 初始化实例、在实例销毁前清理 |
| <font color=red><b>prefix</b></font> / <font color=red><b>infix</b></font> / <font color=red><b>postfix</b></font> | 运算符在操作数之前、之间或之后。中缀运算符的结合方向可指定为 <font color=red><b>left</b></font> 或 <font color=red><b>right</b></font> |

[官方词法说明](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/lexicalstructure/) 区分保留字与只在特定上下文有意义的词。`map` 是方法，<code><font color=red><b>Combine</b></font></code> 是框架，<code><font color=red><b>@Published</b></font></code> 是属性包装器。

#### 1.1.2、<span id="可选值">可选值：有值或无值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`Int?` 是 `Optional<Int>` 的简写；本质是枚举，包含 <code>.<font color=red><b>some</b></font>(值)</code> 和 <code>.<font color=red><b>none</b></font></code>。<code><font color=red><b>nil</b></font></code> 表示无值，不等于 `0`、空字符串或 `NSNull`。

```swift
let input: String? = "42"
let number = input.flatMap(Int.init) // 有字符串才尝试转 Int；失败仍为 nil。
let displayed = number ?? 0         // nil 才使用默认值 0。

func printNumber(_ number: Int?) {
    guard let number else {
        return // 没值提前结束；后面得到非可选 Int。
    }
    print(number)
}

if let number {                     // 只在这个分支内使用解包后的值。
    print(number + 1)               // 43
}
```

可选链 `object?.method()` 在对象为空时跳过调用；强制解包 `value!` 要有可证明的不为空前提。外部输入、网络字段和用户数据使用安全解包。

[组合处理](#集合链) · [Codable](#Codable) · [flatMap](#flatMap)

#### 1.1.3、<span id="where"><font color=red><b>where</b></font>：追加条件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

运行时用在循环或模式匹配；编译期用在泛型约束。两者不能混为一类检查。

```swift
for number in 1...6 where number.isMultiple(of: 2) {
    print(number) // 2、4、6；只执行满足条件的循环体。
}

let point = (2, -2)
switch point {
/// 两个坐标互为相反数
case let (x, y) where x == -y:
    print("位于 y = -x 上")
/// 其它坐标
default:
    break
}

func equal<T>(
    _ lhs: T,
    _ rhs: T
) -> Bool where T: Equatable {
    lhs == rhs // 编译器已知 T 支持相等比较。
}
```

[泛型](#类型参数化)

#### 1.1.4、<span id="访问控制">访问控制：限制使用范围</span>（6） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 关键字 | 范围 |
| --- | --- |
| <code><font color=red><b>private</b></font></code> | 当前声明及同文件内该类型的扩展 |
| <code><font color=red><b>fileprivate</b></font></code> | 当前源文件 |
| <code><font color=red><b>internal</b></font></code> | 当前模块，**默认级别** |
| <code><font color=red><b>package</b></font></code> | 同一个 <u>[**Swift**](https://www.swift.org/)</u> Package 内的模块，需配置包身份 |
| <code><font color=red><b>public</b></font></code> | 模块外可使用；不开放模块外继承或重写 |
| <code><font color=red><b>open</b></font></code> | 类与类成员可在模块外继承或重写 |

<code><font color=red><b>private</b></font>(<font color=red><b>set</b></font>)</code> 限制 setter，不影响已声明的读取范围。访问控制不负责线程安全。<code><font color=red><b>open</b></font></code> 与 <code><font color=red><b>public</b></font></code> 的区别存在于模块边界，不取决于库以源码还是二进制交付。

[面试题 2.18 · 跨模块访问](#FAQ-访问控制)

### 1.2、<span id="类型">类型：先选值还是引用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.2.1、<span id="值与引用">结构体、类与枚举</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**值类型表达内容；引用类型表达共同持有的实例。** 选择语义，再测性能。

| 能力 | <code><font color=red><b>struct</b></font></code> | <code><font color=red><b>class</b></font></code> |
| --- | --- | --- |
| 赋值 | 得到独立的外层值 | 复制引用，仍指向同一实例 |
| 身份 | 不用 `===` 判断 | 用 `===` 判断 |
| 继承 | 不支持 | 单继承 |
| 修改自身 | 方法通常需 <code><font color=red><b>mutating</b></font></code> | 修改实例属性不需 <code><font color=red><b>mutating</b></font></code> |
| <code><font color=red><b>let</b></font></code> | 不能修改值的存储属性 | 引用不能换，实例中的可变属性仍可改 |
| 生命周期 | 普通可复制值没有 <code><font color=red><b>deinit</b></font></code> | 类可在 <code><font color=red><b>deinit</b></font></code> 清理资源 |
| 共通能力 | 属性、方法、下标、初始化、泛型、协议、扩展 | 同左 |

```swift
struct Profile {

    var name: String
}

var original = Profile(name: "小林")
var copied = original
copied.name = "New"
print(original.name) // 小林：修改副本不影响原值。

final class ProfileBox {

    var name = "小林"
}

let first = ProfileBox()
let second = first
second.name = "New"
print(first.name)       // New：两个引用指向同一对象。
print(first === second) // true
```

<code><font color=red><b>enum</b></font></code> 表达有限状态；关联值保存当前状态的数据，原始值用于固定编码。避免用多个布尔值表达互斥状态。

```swift
enum LoadState {
    case idle
    case loading
    case loaded([String]) // 关联值：这一次加载得到的数据。
    case failed(String)
}

enum HTTPMethod: String {
    case get = "GET"     // 原始值：case 的固定编码。
    case post = "POST"
}
```

模型、参数、快照优先使用结构体；需要身份、继承、共享生命周期时使用类；需要共享可变状态隔离时评估 [<font color=red><b>Actor</b></font>](#Actor)。非可复制类型 `~Copyable` 有单独的所有权与析构规则，不套用普通结构体的复制结论。

[面试题 2.6 · 值与引用](#FAQ-值类型) · [ARC](#ARC) · [Copy-on-Write](#COW)

#### 1.2.2、<span id="元组">元组：临时组合多个值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
func measure(_ text: String) -> (count: Int, isEmpty: Bool) {
    (text.count, text.isEmpty)
}

let result = measure("Swift")
print(result.count)   // 5；命名字段比 result.0 更明确。
print(result.isEmpty) // false
```

一次性返回多个值使用元组；跨多处复用、需要方法或协议遵循时定义结构体。元组比较受元素能力与工具链支持约束；不能仅因两个元组形状相同就认定支持所有比较协议。

#### 1.2.3、<span id="static-final"><font color=red><b>static</b></font> 与 <font color=red><b>final</b></font></span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>static</b></font></code> 表示成员属于类型；<code><font color=red><b>final</b></font></code> 禁止类继承或类成员重写；类中可重写的类型方法使用 <code><font color=red><b>class</b></font> <font color=red><b>func</b></font></code>。

```swift
class Formatter {

    static let separator = ","        // 类型属性，不需要创建实例。
    class func title() -> String {
        "默认" // 允许子类 override。
    }
    final func version() -> Int {
        1 // 子类不能重写。
    }
}

final class CSVFormatter: Formatter {  // 禁止继续继承这个类。

    override class func title() -> String {
        "CSV"
    }
}
```

| 语言 | <code><font color=red><b>static</b></font></code> | <code><font color=red><b>final</b></font></code> |
| --- | --- | --- |
| <u>[**Swift**](https://www.swift.org/)</u> | 类型成员 | 禁止继承 / 重写 |
| Java | 类成员 | 禁止继承 / 重写，或限制变量再次赋值 |
| C / C++ | 静态存储期或内部链接；C++ 也有类静态成员 | C 没有；C++ 可限制派生 / 虚函数重写 |

这些声明不等于指定栈、堆或常量池位置。

#### 1.2.4、<span id="Any-AnyObject"><font color=red><b>Any</b></font> 与 <font color=red><b>AnyObject</b></font></span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>Any</b></font></code> 可保存任意类型的值；<code><font color=red><b>AnyObject</b></font></code> 限定类实例。两者都不承诺具体成员，需要已知能力时优先使用具体类型、泛型或协议。

```swift
import Foundation
/// Swift 的 Array 本质上是泛型：Array<Element>，正常情况下，一个数组只能放同一种 Element 类型
let values: [Any] = [42, "小林", (x: 1, y: 2)]
for value in values {
    if let number = value as? Int { // 转换成功才使用 Int 的能力。
        print(number + 1)
    }
}

let boxed: AnyObject = 42 as NSNumber // 桥接成对象，不是 Int 变成类。
let optional: Int? = nil
let stored: Any = optional as Any    // 明确保存 Optional，而非先解包。
```

所有类满足 <font color=red><b>AnyObject</b></font>；协议继承 <font color=red><b>AnyObject</b></font> 后可用于弱引用。值类型桥接或装箱后成为对象表示，不代表原类型能遵循类专属协议。

#### 1.2.5、<span id="OC互操作">[**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 互操作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 中的结构体是 C 聚合值；不能像 <u>[**Swift**](https://www.swift.org/)</u> 结构体一样声明方法、泛型或协议遵循。`CGPoint` 等 C 结构体可被 <u>[**Swift**](https://www.swift.org/)</u> 导入；任意自定义 <u>[**Swift**](https://www.swift.org/)</u> 结构体不能直接变成 <code><font color=red><b>@objc</b></font></code> 对象。

需要公开复杂行为时使用 `NSObject` 包装类；需要共享简单二进制数据时使用明确的 C 接口。`NSValue` 是对象包装，不会赋予 C 结构体 <u>[**Swift**](https://www.swift.org/)</u> 的类型能力。

[从选择子到函数调用约定](#attr-objc)

### 1.3、<span id="内存">内存：区分语义、布局与生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[面试题 2.44 · 内存管理与 OOM](#faq-oom)

#### 1.3.1、<span id="内存区域">内存区域与执行上下文</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 区域 | 用途 |
| --- | --- |
| 代码区 | 可执行机器指令 |
| 数据区 / BSS | 静态存储；传统映像中分别承载已初始化数据与零初始化数据 |
| 栈 | 调用记录、局部数据等；随调用推进分配与回收 |
| 堆 | 动态分配、生命周期可能跨越当前调用的数据 |

**值类型不等于栈，引用类型也不能作为物理分配位置的绝对判断。** 编译器可优化、消除复制或装箱；结构体字段也能持有堆对象。不同平台的段布局和增长方向不作为业务依据。

**上下文＝继续执行所需的信息。** 同步调用可能涉及参数、局部状态、返回地址和寄存器；闭包捕获的数据可比原函数活得更久；异步任务在挂起后仍需保存恢复位置与局部状态。

#### 1.3.2、<span id="字节对齐">字节对齐：起始地址满足倍数要求</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

对齐值为 `4`，起始地址需满足 `4` 的倍数。编译器为此可能在成员之间或末尾填充字节。

```swift
struct Packet {

    let count: UInt32
    let flag: UInt8
}

print(MemoryLayout<Packet>.size)      // 常见结果 5：有效布局长度，包含内部填充。
print(MemoryLayout<Packet>.alignment) // 常见结果 4：起始地址的对齐要求。
print(MemoryLayout<Packet>.stride)    // 常见结果 8：连续存放时相邻起点的间距。
```

`size` 不含末尾为了下一个元素补齐的字节；`stride` 包含尾部补齐。以上数值只代表对应构建的结果。`MemoryLayout` 不递归统计字符串缓冲区或引用指向对象的总内存，普通 <u>[**Swift**](https://www.swift.org/)</u> 布局也不自动成为 C ABI 合同。

[面试题 2.7 · 布局与存储位置](#FAQ-内存)

#### 1.3.3、<span id="COW">Copy-on-Write：共享到写入前</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

标准库 `Array`、`Dictionary`、`String` 等值类型可共享底层存储；写入时若需要保持其他值不变，再分离存储。自定义结构体不会仅因使用了 <code><font color=red><b>struct</b></font></code> 就自动实现所有引用字段的深拷贝。

```swift
var source = [1, 2]
var copy = source       // 语义上独立，物理缓冲区暂时可能共享。
copy.append(3)          // 修改 copy，source 必须保持原内容。
print(source)           // [1, 2]

final class Item {

    var count = 0
}
let list = [Item()]
let copiedList = list
copiedList[0].count = 9  // 修改的是共享 Item 对象，不是替换数组元素。
print(list[0].count)    // 9；数组复制不等于元素对象深拷贝。
```

**COW** 不保护多个任务对同一个数组变量的并发写入。跨域传递仍按 [<font color=red><b>Sendable</b></font>](#Sendable) 与隔离规则处理。

[面试题 2.8 · 深拷贝与并发](#FAQ-COW) · [结构体、类与枚举](#值与引用)

#### 1.3.4、<span id="ARC">ARC：管理强引用，不自动打破环</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

强引用保留对象；<code><font color=red><b>weak</b></font></code> 不保留对象，对象释放后变成 <code><font color=red><b>nil</b></font></code>；<code><font color=red><b>unowned</b></font></code> 不保留对象，访问时要求对象仍存活，否则可能崩溃。

```swift
final class EventOwner {

    var onFinish: (() -> Void)?
    var count = 0

    func bind() {
        onFinish = { [weak self] in // owner 持有闭包，闭包弱持有 owner。
            self?.count += 1       // owner 已释放就跳过，避免强引用环。
        }
    }
}
```

根据持有关系选择捕获方式；没有环时不机械添加弱引用。<code><font color=red><b>guard</b></font> <font color=red><b>let</b></font> <font color=red><b>self</b></font></code> 会在后续使用范围内建立强引用，跨长时间等待时要评估持有时长。内存中的强引用环与数据结构中的环不是同一个问题。

[面试题 2.9 · 循环引用](#FAQ-ARC) · [面试题 2.44 · 内存管理与 OOM](#faq-oom) · [结构体、类与枚举](#值与引用) · [逃逸与捕获](#逃逸与捕获) · [<font color=red><b>Combine</b></font> 专题](#Combine)

### 1.4、<span id="闭包">函数与闭包：把行为作为值传递</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.4.1、<span id="函数类型">函数类型与闭包简写</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**闭包＝可携带上下文的代码块。** 可以保存、传参或返回；和 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) Block 用途相近，不是标准 C 的普通函数指针。

```swift
func add(
    _ lhs: Int,
    _ rhs: Int
) -> Int {
    lhs + rhs
}

var operation: (Int, Int) -> Int = add // 两个 Int 输入，一个 Int 输出。
print(operation(2,
                3))                 // 5
operation = {
    $0 * $1 // 换成相同签名的闭包。
}
print(operation(2,
                3))                 // 6

let full: (Int) -> String = { (value: Int) -> String in
    return "值：\(value)"              // 完整声明，in 后是执行体。
}
let named: (Int) -> String = { value in
    "值：\(value)"
}
let short: (Int) -> String = {
    "值：\($0)"
}
```

类型能推断时省类型，单表达式可省 <code><font color=red><b>return</b></font></code>，匿名参数可用 `$0`、`$1`。多行闭包仍可使用匿名参数；复杂转换优先命名，避免多层 `$0` 难以辨认。

| [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) Block | <u>[**Swift**](https://www.swift.org/)</u> 函数类型 |
| --- | --- |
| `void (^)(void)` | `() -> Void` |
| `void (^)(NSString *)` | `(String) -> Void` |
| `int (^)(int, int)` | `(Int, Int) -> Int` |

[map](#map)

#### 1.4.2、<span id="尾随闭包">尾随闭包：把末尾闭包放到括号外</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
func transformAndSort<T>(
    _ input: [T],
    using transform: (T) -> String,
    sorter: (String, String) -> Bool
) -> [String] {
    input.map(transform).sorted(by: sorter)
}

let result = transformAndSort([2, 1]) { number in
    "编号\(number)" // 每个 Int 转为 String。
} sorter: { left, right in
    left < right // 比较规则必须一致，不能用 <=。
}
print(result)                 // ["编号1", "编号2"]

let doubled = [1, 2].map {
    $0 * 2 // 最后一个闭包参数的尾随写法。
}
```

多个尾随闭包中，第一个可省标签，后续闭包保留标签。可读性优先于省字符数量。

#### 1.4.3、<span id="逃逸与捕获">逃逸与捕获</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>@escaping</b></font></code> 表示闭包参数可能在函数返回后继续存在；不等于异步、后台执行或一定发生循环引用。普通非可选闭包参数默认非逃逸。

```swift
final class CallbackStore {

    private var callback: (() -> Void)?

    func save(_ callback: @escaping () -> Void) {
        self.callback = callback // 保存到属性，生命周期超出 save 调用。
    }

    func fire() {
        let action = callback
        callback = nil // 先清空，防止回调里再次触发同一动作。
        action?()
    }
}

func makeCounter() -> () -> Int {
    var count = 0
    return {
        count += 1 // 捕获并保留 count；工厂返回后仍可修改。
        return count
    }
}

let counter = makeCounter()
print(counter()) // 1
print(counter()) // 2
```

`[value]` 显式按捕获时的值建立绑定；捕获的值若是类引用，仍指向同一对象。<u>[**Swift**](https://www.swift.org/)</u> 修改捕获变量不需要 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的 `__block`；[**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) Block 修改外部局部标量时通常需要 `__block`。

[面试题 2.10 · 逃逸闭包](#FAQ-闭包) · [ARC](#ARC) · [返回 @ 分类表](#标记分类)

#### 1.4.4、<span id="自动闭包"><font color=red><b>@autoclosure</b></font>：把表达式延后求值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
func log(
    _ enabled: Bool,
    message: @autoclosure () -> String
) {
    guard enabled else {
        return
    }
    print(message()) // 到这里才计算传入的表达式。
}

log(false,
    message: "结果：\(Array(1...3))") // 不生成 message 字符串。
```

用于短路、断言、轻量日志；不隐藏网络和磁盘副作用。<code><font color=red><b>@autoclosure</b></font></code> 与 <code><font color=red><b>@escaping</b></font></code> 是不同维度。

[返回 @ 分类表](#标记分类)

#### 1.4.5、<span id="mutating-inout"><font color=red><b>mutating</b></font> 修改值类型自身，<font color=red><b>inout</b></font> 修改调用方传入的变量</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
struct Counter {

    var value = 0

    mutating func increment() {
        value += 1 // 修改值类型自身，需要 mutating。
    }
}
// inout 允许函数/方法/闭包内部修改外部变量的值，并在函数返回时写回原变量。
func increment(_ value: inout Int) {
    value += 1     // 修改调用方交来的变量。
}

var counter = Counter()
counter.increment()            // let counter 不能调用此 mutating 方法。
increment(&counter.value)      // & 表示传入可修改的存储位置。
print(counter.value)           // 2
```

<code><font color=red><b>inout</b></font></code> 按“读入、修改、写回”理解；实现可优化为直接访问，不等于允许任意保存裸指针。访问期间要满足独占规则，不把同一变量重叠传给多个可修改参数，也不让逃逸闭包保留它。

[面试题 2.11 · 修改与独占访问](#FAQ-mutating)

### 1.5、<span id="集合">集合操作专题：从循环到 map、joined 与 reduce</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

读惯了 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的数组遍历，可以先看循环里往结果数组加了什么。每次都加一个新值，用 `map`。满足条件才加原值，用 `filter`。每次追加一整组，用 `flatMap`。

| 遍历时想做的事 | 选用 | 示例结果 |
| --- | --- | --- |
| 先选容器，确认顺序和索引 | [数组、集合与字符串](#数组) | 去重后排序得到 `[1, 3]` |
| 每个数都算平方 | [`map`](#map) | `[1, 2, 3] → [1, 4, 9]` |
| 转整数，只收成功项 | [`compactMap`](#compactMap) | `["1", "x", "0"] → [1, 0]` |
| 保留大于 1 的原值 | [`filter`](#filter) | `[1, 2, 3] → [2, 3]` |
| 按分隔符拆成几段 | [`split`](#split) | `"甲,,乙" → ["甲", "乙"]` |
| 把现成的几段接起来 | [`joined`](#joined) | `["甲", "乙"] → "甲 / 乙"` |
| 每项先变成一组，再合成一列 | [`flatMap`](#flatMap) | `[[1, 2], [3]] → [10, 20, 30]` |
| 从初值逐步累加 | [`reduce`](#reduce) | `[1, 2, 3] → 6` |
| 边遍历边更新结果字典 | [`reduce(into:)`](#reduce-into) | `["甲", "甲"] → ["甲": 2]` |
| 每项执行一次动作 | [`forEach`](#forEach) | 逐行打印 |
| 把几种操作串起来 | [拆词、拼接与统计](#集合链) | 多行可选文本 → 单词表 → 词频 |
| 只计算需要的部分 | [<code><font color=red><b>lazy</b></font></code>](#lazy-sequence) | 只取前两个平方数 |
| 每次生成下一个值 | [同步序列](#同步序列) | 依次得到 0、2、4、6 |

#### 1.5.1、<span id="数组">数组、集合与字符串</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`Array` 有序且允许重复，`Set` 去重但不保证遍历顺序，`Dictionary` 按键取值。

```swift
let values: [Int?] = [1, nil, 3]  // 第二项缺值，仍占一个位置
let numbers = Array(1...3)        // [1, 2, 3]，把序列收集成数组
let unique = Set([3, 1, 3])       // 只剩两个不同的值
let ordered = unique.sorted()     // [1, 3]，显式指定升序

let text = "A👨‍👩‍👧‍👦"
print(text.count)                 // 2 个 Character，家庭表情算一个字符
print(text[text.startIndex])      // A，String 使用自己的索引
let characters = Array(text)      // [Character]，要取字节可用 Array(text.utf8)
```

`NSArray` 需要用 `NSNull` 等对象占位，`[Int?]` 可以直接保存 <code><font color=red><b>nil</b></font></code>。数组下标越界会崩溃，取首尾元素优先用 `first`、`last`，任意下标先检查 `indices.contains(index)`。

`ArraySlice` 保留原数组的索引，首项下标可能大于 0。小切片也可能持有整块原缓冲区，长期保存时可用 `Array(slice)` 单独收集。频繁出队时，反复调用数组的 `removeFirst()` 会不断搬移剩余元素。

[返回集合选用表](#集合)

#### 1.5.2、<span id="map">map：每一项都换成一个新值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`map` 按原顺序逐项转换，每个输入恰好占一个输出位置。

```swift
let numbers = [1, 2, 3]
let squares = numbers.map { number in
    number * number              // 依次收到 1、2、3，分别交回 1、4、9
}
print(squares)                   // [1, 4, 9]，原数组仍是 [1, 2, 3]
```

把上面的闭包放回熟悉的循环，就能看出 `map` 代写了哪几行。

```swift
var squaresByLoop: [Int] = []
for number in [1, 2, 3] {
    squaresByLoop.append(number * number)
}
print(squaresByLoop)             // [1, 4, 9]
```

闭包拿到的是当前元素。省略形参名时，`$0` 就是这里的 `number`。返回值类型决定新数组的元素类型，例如把每个数转成文字会得到 `[String]`。

[返回集合选用表](#集合) · [闭包参数简写](#函数类型) · [用 map 变换事件](#Combine) · [面试题 2.12 · 三种转换怎样选](#FAQ-map)

#### 1.5.3、<span id="compactMap">compactMap：只收转换成功的值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`compactMap` 逐项转换，跳过返回 <code><font color=red><b>nil</b></font></code> 的项，把其余结果解开一层再收集。

```swift
let inputs = ["1", "x", "0"]
let attempted = inputs.map(Int.init)          // [Int?]，三个位置依次是 1、nil、0
let successful = inputs.compactMap(Int.init)  // [Int]，只留下 [1, 0]
print(successful)                             // [1, 0]
```

<code>Int.<font color=red><b>init</b></font></code> 在这里是一个接收 `String`、返回 `Int?` 的函数，遇到 `"x"` 时返回 <code><font color=red><b>nil</b></font></code>。数字 0 和空字符串本身都是有效值。若把空字符串交给整数转换，转换结果才是 <code><font color=red><b>nil</b></font></code>。需要把错误提示对回原来的行号时，用 `map` 保留位置。

[返回集合选用表](#集合)

#### 1.5.4、<span id="filter">filter：按条件保留原值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`filter` 对每一项做判断，只留下闭包返回 <code><font color=red><b>true</b></font></code> 的原元素。

```swift
let selected = [1, 2, 3].filter { number in
    number > 1                  // 返回 Bool，决定当前数是否留下
}
print(selected)                 // [2, 3]，元素仍是 Int
```

只要第一个符合条件的元素，用 <code>first(<font color=red><b>where</b></font>:)</code>，找不到会得到 <code><font color=red><b>nil</b></font></code>。只关心有没有匹配项，用 <code>contains(<font color=red><b>where</b></font>:)</code>。这两种查找都能在首次命中时结束。

[返回集合选用表](#集合)

#### 1.5.5、<span id="split">split：把一段文字拆成多段</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`split` 遇到分隔符就切开字符串，默认略过空片段。

```swift
let line = "甲,,乙"
let parts = line.split(separator: ",")  // [Substring]，中间的空片段被略过
print(parts)                            // ["甲", "乙"]

let fields = line.split(separator: ",",
                        omittingEmptySubsequences: false)
print(fields)                           // ["甲", "", "乙"]，保留空字段的位置
```

从 [**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的 `componentsSeparatedByString:` 迁移时，要特别留意连续分隔符。第二列为空仍需保留时，选第二种写法。

[返回集合选用表](#集合) · [把片段接回去](#joined)

#### 1.5.6、<span id="joined">joined：把现成的片段接起来</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

对字符串数组调用 `joined(separator:)`，会在相邻两项之间插入分隔符，拼成一个字符串。

```swift
let names = ["甲", "乙"]
let title = names.joined(separator: " / ")  // String，对应 OC 的 componentsJoinedByString:
print(title)                               // 甲 / 乙
let compact: String = names.joined()       // 甲乙，默认分隔符为空字符串
```

对二维整数数组调用 `joined()`，会按顺序跨过每一页的边界，得到可以直接遍历的扁平视图。

```swift
let pages = [[1, 2], [], [3]]
let flattened = pages.joined()    // 此时还没有创建新的 [Int]
for number in flattened {
    print(number)                 // 逐行输出 1、2、3，空页不产生元素
}
let saved = Array(flattened)      // 需要独立的 [Int] 时再收集
print(saved)                      // [1, 2, 3]
```

同名方法有多种重载。判断返回类型时，先看接收者的元素类型，再看分隔符和期望的结果类型。

[返回集合选用表](#集合) · [拆分与空字段](#split) · [先转换再展开](#flatMap) · [面试题 2.13 · 返回类型](#FAQ-joined) · [宏、包装器与结果构建器](#attr-macro)

#### 1.5.7、<span id="flatMap">flatMap：每一项变成一组，再展开一层</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

数组的 `flatMap` 先让闭包为每一项返回一组结果，再依次把各组里的元素放入同一个数组。

```swift
let pages = [[1, 2], [3]]
let expanded = pages.flatMap { page in
    page.map { number in
        number * 10               // 每个数都乘 10
    }                             // 第一页变成 [10, 20]，第二页变成 [30]
}
print(expanded)                   // [10, 20, 30]，类型为 [Int]
```

把外层 `flatMap` 换成 `map`，结果就会保留分页，得到 `[[10, 20], [30]]`。如果每页内容已经符合要求，只需把各页接起来，直接用 `joined()`。这两种展开操作每次只消掉一层。

同样写成 `flatMap`，可选值有值才进行转换，发布者则把每个事件转成新的发布者再合并输出。先看点号左边的类型。

[返回集合选用表](#集合) · [直接拼接](#joined) · [可选值的 flatMap](#可选值) · [事件流的 flatMap](#Combine操作符)

#### 1.5.8、<span id="reduce">reduce：把一串值算成一个结果</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`reduce` 从给定初值开始，每轮把上次结果和当前元素交给闭包，闭包返回下一轮的累计值。

```swift
let total = [1, 2, 3].reduce(0) { subtotal, number in
    subtotal + number             // 0 + 1 → 1，1 + 2 → 3，3 + 3 → 6
}
print(total)                      // 6，类型为 Int
```

空数组直接返回初值。求和常用 0，求积常用 1。结果也可以是字典，逐项修改同一个结果时可用下面的写法。

[返回集合选用表](#集合) · [原位累积](#reduce-into)

#### 1.5.9、<span id="reduce-into">reduce(into:)：边遍历边更新结果</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`reduce(into:)` 把可修改的累计值传进闭包，适合建字典、分组或计数。

```swift
let counts = ["甲", "甲"].reduce(into: [String: Int]()) { result, word in
    result[word,
           default: 0] += 1       // 首次遇到这个词，从 0 开始计数
}
print(counts)                     // ["甲": 2]
```

这里的 `result` 是 <code><font color=red><b>inout</b></font></code> 参数，直接改它即可。闭包返回 `Void`，整个调用返回填好的 `[String: Int]`。

[返回集合选用表](#集合) · [对照逐轮返回结果的 reduce](#reduce)

#### 1.5.10、<span id="forEach">forEach：逐个执行动作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`forEach` 让每个元素执行一次动作，适合逐项打印等无需收集返回值的场景。

```swift
[1, 2, 3].forEach { number in
    if number == 2 {
        return                    // 只结束这一次闭包调用，接下来仍会处理 3
    }
    print(number)                 // 逐行输出 1、3
}
```

需要用 <code><font color=red><b>break</b></font></code> 提前结束整次遍历，或用 <code><font color=red><b>continue</b></font></code> 跳过本轮后续语句时，使用 <code><font color=red><b>for</b></font></code> 循环。

[返回集合选用表](#集合)

#### 1.5.11、<span id="集合链">组合处理：从多行文本到词频表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先剔除缺失的行，再把每一行拆成词，最后用同一份单词表拼接摘要、统计出现次数。

```swift
let inputs: [String?] = ["hello world", nil, "swift is fun", "", "  ", "hello"]
let words = inputs.compactMap { line in
    line                          // 每项是 String?，原样交回给 compactMap
}                                 // [String]，只去 nil，空行仍在
    .flatMap { text in
        text.split(separator: " ") // 每行得到 [Substring]，空行或全空格行得到 []
    }                              // 展开一层，所有词合在同一个 [Substring] 中
    .map(String.init)              // [String]，长期保存时避免切片持有整行文本

let summary = words.joined(separator: ", ")
print(summary)                     // hello, world, swift, is, fun, hello

let counts = words.reduce(into: [String: Int]()) { result, word in
    result[word,
           default: 0] += 1
}
print(counts["hello"] ?? 0)        // 2
```

[返回集合选用表](#集合) · [可选值](#可选值)

#### 1.5.12、<span id="lazy-sequence"><font color=red><b>lazy</b></font>：需要结果时再计算</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code>.<font color=red><b>lazy</b></font></code> 可以把后续的 `map`、`filter` 等操作推迟到取元素时执行。

```swift
let squares = (1...100).lazy
    .map { number in
        number * number
    }
let firstTwo = Array(squares.prefix(2))  // 只收集前两个结果
print(firstTwo)                          // [1, 4]
```

惰性序列不会自动缓存每轮计算。重复遍历可能重复执行闭包，结果要多次复用时可以先收集成数组。性能收益取决于实际需要的元素数量和计算成本。

[返回集合选用表](#集合)

#### 1.5.13、<span id="同步序列">同步序列：每次计算下一个值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`sequence(state:next:)` 保存一份状态，每次取值时计算下一个元素，直到闭包返回 <code><font color=red><b>nil</b></font></code>。

```swift
let evens = sequence(state: 0) { current -> Int? in
    guard current <= 6 else {
        return nil                 // 没有下一个元素，遍历结束
    }
    defer {
        current += 2               // 返回当前值前，推进下一轮的状态
    }
    return current
}
print(Array(evens))                // [0, 2, 4, 6]
```

自定义序列时，由 [**Sequence**](https://developer.apple.com/documentation/swift/sequence) 提供迭代器，迭代器按 `IteratorProtocol` 的约定用 `next()` 逐项产出元素。只知道一个类型遵循 `Sequence` 时，不能假设每次遍历都能从头重来，`Collection` 才提供可重复遍历的保证。

<u>[**Swift**](https://www.swift.org/)</u> 普通函数没有 [**Dart**](https://dart.dev) 的 `sync*`、<code><font color=red><b>async</b></font>*</code> 生成器语法。<code><font color=red><b>Task</b></font>.<font color=red><b>yield</b></font>()</code> 允许其他任务获得执行机会，<code>AsyncStream.Continuation.<font color=red><b>yield</b></font>(<font color=red><b>_</b></font>:)</code> 发送事件，底层协程访问器的 <code><font color=red><b>yield</b></font></code> 则交出访问权。

[返回集合选用表](#集合) · [异步序列与事件发送](#AsyncStream)

### 1.6、<span id="泛型">泛型与协议：表达类型关系</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.6.1、<span id="类型参数化">泛型：类型参数化</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把具体类型换成参数 `T`，同一份逻辑便能处理多种类型；重复出现的 `T` 表示同一个类型关系。

```swift
func echo<T>(_ value: T) -> T {
    value // 输入什么类型，就返回同一个 T 类型。
}

let number: Int = echo(42)
let name: String = echo("小林")

func same<T: Equatable>(
    _ lhs: T,
    _ rhs: T
) -> Bool {
    lhs == rhs // 约束 T 支持 ==，函数体才可以比较。
}
print(same(1,
           1)) // true；Int 与 String 不能在这里同时充当同一个 T。
```

| 约束 | 含义 |
| --- | --- |
| `T: P` | T 遵守协议 P |
| `T: BaseClass` | T 是指定类或其子类 |
| `T: A & B` | 同时具备两种能力 |
| <code><font color=red><b>where</b></font> T.Element: Hashable</code> | 元素支持哈希 |
| <code><font color=red><b>where</b></font> L.Value == R.Value</code> | 两个关联类型必须相同 |

泛型函数体只使用约束保证的能力；调用方知道 T 是具体类型，不表示函数体能无条件访问该类型独有的属性。

[面试题 2.1 · 泛型](#FAQ-泛型) · [<font color=red><b>where</b></font>](#where)

#### 1.6.2、<span id="协议">协议：能力清单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>protocol</b></font></code> 列出必须提供的入口；具体类型实现入口；调用方只依赖清单。编译器检查声明的遵循关系，不根据“碰巧有同名方法”自动认定遵循。

```swift
protocol MessageChannel {

    var name: String { get }            // 要求能读，不规定如何存储。
    func send(_ text: String) -> String // 要求具备这个调用入口。
}

struct SMSChannel: MessageChannel {

    let name = "短信"                  // let 存储属性也满足 get 要求。
    let limit = 70
    func send(_ text: String) -> String {
        "短信：\(text)"
    }
}

struct MailChannel: MessageChannel {

    var name: String {
        "邮件" // 计算属性同样满足 get 要求。
    }
    func send(_ text: String) -> String {
        "邮件：\(text)"
    }
}

func notify(using channel: any MessageChannel) {
    print(channel.send("订单已完成"))  // 依赖协议，不依赖短信的内部实现。
}
notify(using: SMSChannel())             // 模拟发送，只打印，不联网。
```

协议可用于函数参数、服务属性、工厂返回值、容器元素、泛型约束和组合能力。类、结构体、枚举与 <font color=red><b>Actor</b></font> 都可遵循适用协议。

| 协议要求 | 实现规则 |
| --- | --- |
| <code><font color=red><b>var</b></font> name: String { <font color=red><b>get</b></font> }</code> | 至少可读，可用存储属性或计算属性；允许实现额外可写 |
| <code><font color=red><b>var</b></font> name: String { <font color=red><b>get</b></font> <font color=red><b>set</b></font> }</code> | 必须可读写，不能仅提供 <code><font color=red><b>let</b></font></code> |
| <code><font color=red><b>static</b></font> <font color=red><b>func</b></font> make() -&gt; <font color=red><b>Self</b></font></code> | 类型方法；类按是否可重写选择 <code><font color=red><b>static</b></font></code> 或 <code><font color=red><b>class</b></font></code> |
| <code><font color=red><b>mutating</b></font> <font color=red><b>func</b></font> advance()</code> | 允许值类型修改自身；类实现不写 <code><font color=red><b>mutating</b></font></code> |
| <code><font color=red><b>init</b></font>(text: String)</code> | 可按约定创建；非 <font color=red><b>final</b></font> 类通常以 <code><font color=red><b>required</b></font> <font color=red><b>init</b></font></code> 满足 |
| <code><font color=red><b>subscript</b></font>(index: Int) -&gt; String { <font color=red><b>get</b></font> }</code> | 提供下标入口；索引合法性仍由接口约定 |
| <code><font color=red><b>func</b></font> load() <font color=red><b>async</b></font> <font color=red><b>throws</b></font> -&gt; Value</code> | 调用方准备处理等待与错误 |

协议本体不分配存储，也不实现计算属性；它声明 getter / setter 要求。实现体写在具体类型或协议扩展中。

[面试题 2.2 · 协议](#FAQ-协议) · [<font color=red><b>some</b></font>、<font color=red><b>any</b></font> 与泛型](#some-any)

#### 1.6.3、<span id="关联类型"><font color=red><b>associatedtype</b></font>：协议中的类型占位</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

泛型由使用处确定类型参数；关联类型由遵循者确定。**同一个遵循关系里的同名关联类型必须一致。**

```swift
protocol Store<Value> {                 // 把 Value 列为主关联类型。

    associatedtype Value: Equatable    // 真正声明类型占位与约束。
    func load() -> Value
}

struct NameStore: Store {

    func load() -> String {
        "小林" // 推断 Value == String。
    }
}

struct DefaultNameStore: Store {

    typealias Value = String           // 也可显式声明，含义相同。
    func load() -> String {
        "小林"
    }
}

func valuesMatch<L: Store, R: Store>(
    _ lhs: L,
    _ rhs: R
) -> Bool
where L.Value == R.Value {              // 容器可以不同，读出的值必须同型。
    lhs.load() == rhs.load()
}

print(valuesMatch(NameStore(),
                  DefaultNameStore())) // true
let store: any Store<String> = NameStore()          // 隐藏存储器类型，固定输出 String。
print(store.load())                                // 小林
```

`Store<Value>` 不是让协议变成普通泛型结构体；它允许使用处约束指定关联类型。关联类型和枚举关联值分别描述类型和数据。前者约定类型，后者保存某次枚举实例的数据。

[面试题 2.4 · 关联类型](#FAQ-关联类型)

#### 1.6.4、<span id="some-any"><font color=red><b>some</b></font>、<font color=red><b>any</b></font> 与泛型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 写法 | 类型由谁确定 | 适用场景 |
| --- | --- | --- |
| `<T: P>` | 调用方通过实参确定 | 需要命名并复用类型关系 |
| 参数 <code><font color=red><b>some</b></font> P</code> | 调用方确定，是隐式泛型参数 | 参数只有一处使用，不需要给类型命名 |
| 返回 <code><font color=red><b>some</b></font> P</code> | 实现方确定一个底层类型 | 隐藏实现名称，同时保留类型关系 |
| <code><font color=red><b>any</b></font> P</code> | 运行时保存某个遵循 P 的值 | 混合容器、可替换服务、不同类型的分支返回 |

沿用[MessageChannel、SMSChannel 和 MailChannel](#协议)，对比参数和返回值的类型关系。

```swift
func echoChannel<C: MessageChannel>(_ channel: C) -> C {
    channel                           // 输入输出保持同型。
}
let sms = echoChannel(SMSChannel())
print(sms.limit)                      // 返回类型仍是 SMSChannel。

func label(_ channel: some MessageChannel) -> String {
    channel.name                      // 参数 some 是泛型简写。
}

func defaultChannel() -> some MessageChannel {
    SMSChannel()                      // 这个声明固定返回一种底层类型。
}

var current: any MessageChannel = SMSChannel()
current = MailChannel()               // 静态类型没变，内部换成另一种实现。
let channels: [any MessageChannel] = [SMSChannel(), MailChannel()]
print(channels.map(\.name))           // ["短信", "邮件"]

if let sms = current as? SMSChannel {
    print(sms.limit)                  // 转换成功后才有具体类型的独有能力。
}
```

返回 <code><font color=red><b>some</b></font> P</code> 的普通函数不能在不同分支随意返回两个不相关类型。两个独立参数 <code><font color=red><b>some</b></font> P</code> 也不代表同型；需要同型就重复使用同一个 T。

<code><font color=red><b>any</b></font></code> 保留动态类型和协议能力，但不保留所有静态同型关系。因此两个独立的 <code><font color=red><b>any</b></font> Equatable</code> 不能直接用 `==` 比较。现代 <u>[**Swift**](https://www.swift.org/)</u> 能在部分泛型调用中临时打开存在类型；不代表 <code><font color=red><b>any</b></font> P</code> 在所有位置都等价于具体遵循者。

存在类型容器可能内联保存小值，也可能间接存储大值；不保证每次都分配堆对象。泛型也不保证永远静态派发或零分配，性能依据真实热点测量。

[面试题 2.3 · 类型关系](#FAQ-some-any)

#### 1.6.5、<span id="协议扩展">协议扩展、组合与条件遵循</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
protocol Describable {

    func summary() -> String          // 写进要求，允许通过协议入口多态替换。
}

extension Describable {

    func summary() -> String {
        "默认"
    }
    func hint() -> String {
        "扩展工具" // 只在扩展中，不是协议要求。
    }
}

struct Report: Describable {

    func summary() -> String {
        "报告"
    }
    func hint() -> String {
        "具体工具"
    }
}

let report = Report()
let abstract: any Describable = report
print(abstract.summary()) // 报告：走协议要求对应的实现。
print(abstract.hint())    // 扩展工具：扩展独有方法不形成同样的多态入口。
print(report.hint())      // 具体工具：具体类型直接调用。

struct Box<Value> {

    let value: Value
}
extension Box: Equatable where Value: Equatable {} // 条件遵循，可合成 ==。
print(Box(value: 1) == Box(value: 1))               // true
```

<code><font color=red><b>protocol</b></font> Downloadable: Named, Cancellable</code> 声明继承多份能力清单；`T: Named & Cancellable` 在当前使用处组合约束。协议继承不继承存储。

[面试题 2.5 · 默认实现派发](#FAQ-协议派发) · [<font color=red><b>extension</b></font>](#extension)

#### 1.6.6、<span id="代理协议">代理与隔离边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
protocol DownloadDelegate: AnyObject {  // 限制为引用类型，才能使用 weak。

    func didFinish()
}

final class Downloader {

    weak var delegate: (any DownloadDelegate)?
}

protocol CountReading: Sendable {

    func read() async -> Int            // 允许跨隔离域调用。
}

actor CountStore: CountReading {

    private var value = 0
    func read() -> Int {
        value // Actor 的同步隔离实现可满足异步要求。
    }
}
```

<font color=red><b>Actor</b></font> 的可变状态不能随意满足同步非隔离读取要求；应设计异步协议、全局 <font color=red><b>Actor</b></font> 协议，或确实不读隔离状态的 <code><font color=red><b>nonisolated</b></font></code> 实现。

需要被 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 调用时才使用 <code><font color=red><b>@objc</b></font></code> 协议；可选要求使用 <code><font color=red><b>@objc</b></font> <font color=red><b>optional</b></font></code>，调用时检查方法是否存在。关联类型、泛型方法和多数纯 <u>[**Swift**](https://www.swift.org/)</u> 类型能力不能直接桥接。纯 <u>[**Swift**](https://www.swift.org/)</u> 代码优先使用协议要求与默认实现。

[从选择子到函数调用约定](#attr-objc)

### 1.7、<span id="属性与初始化">属性、初始化与扩展</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.7.1、<span id="属性">属性：存储、计算与观察</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 形式 | 职责 | 边界 |
| --- | --- | --- |
| 存储属性 | 保存值 | <code><font color=red><b>let</b></font></code> 固定，<code><font color=red><b>var</b></font></code> 可修改 |
| 计算属性 | 通过 getter / setter 访问 | 不因为声明了 getter 就自动缓存 |
| <code><font color=red><b>willSet</b></font></code> / <code><font color=red><b>didSet</b></font></code> | 在赋值前 / 后处理变化 | 不等于所有初始化赋值都会触发 |
| <code><font color=red><b>lazy</b></font> <font color=red><b>var</b></font></code> | 第一次访问时初始化 | 不保证并发首次访问只执行一次 |
| <code><font color=red><b>static</b></font> <font color=red><b>let</b></font></code> | 类型级按需初始化一次 | 只保证初始化，不保证实例后续可变状态安全 |

```swift
struct Rectangle {

    var width: Double
    var height: Double
    var area: Double {
        width * height // 每次访问计算，没有独立 area 存储。
    }
}
```

#### 1.7.2、<span id="属性包装器">属性包装器：复用属性读写逻辑</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`wrappedValue` 是外部读写的值；`projectedValue` 是包装器额外提供的能力，通过 `$属性名` 访问；<code><font color=red><b>_</b></font>属性名</code> 是合成的底层包装器存储，通常只在类型内部使用。

```swift
@propertyWrapper
struct Clamped {

    private var value: Int
    private let range: ClosedRange<Int>

    var wrappedValue: Int {
        get {
            value
        }
        set {
            let lowerClamped = max(newValue,
                                   range.lowerBound)
            value = min(lowerClamped,
                        range.upperBound)
        }
    }
    var projectedValue: ClosedRange<Int> {
        range
    }

    init(
        wrappedValue: Int,
        _ range: ClosedRange<Int>
    ) {
        self.range = range
        let lowerClamped = max(wrappedValue,
                               range.lowerBound)
        self.value = min(lowerClamped,
                         range.upperBound)
    }
}

struct Volume {

    @Clamped(0...100) var value = 50 // 编译器经包装器读写 value。
}

var volume = Volume()
volume.value = 200                  // 调用 wrappedValue 的 setter。
print(volume.value)                // 100：已经限制在范围内。
print(volume.$value)               // 0...100：读取 projectedValue。
```

属性包装器不等于 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 关联对象；它使用编译器合成的存储与访问入口。<code><font color=red><b>@MainActor</b></font></code> 是隔离标记，<code><font color=red><b>@Observable</b></font></code> 是宏，不能把所有 `@` 都叫包装器。

[面试题 2.16 · 标记分类](#FAQ-包装器) · [<font color=red><b>@Published</b></font> 与属性写入顺序](#Published) · [宏、包装器与结果构建器](#attr-macro) · [返回 @ 分类表](#标记分类)

#### 1.7.3、<span id="初始化">初始化：建立可用实例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

类可以有多个指定初始化器；每条路径都必须完成自身存储属性初始化，并在需要时调用父类指定初始化器，不要求所有路径最终汇入同一个指定初始化器。

```swift
class Person {

    let name: String

    required init(name: String) { // required 要求子类保持这条创建入口。
        self.name = name
    }

    convenience init() {         // 便捷入口向同类其他初始化器委托。
        self.init(name: "小林")   // 最终抵达本类的指定初始化器。
    }
}

final class Employee: Person {

    let identifier: Int

    init(
        name: String,
        identifier: Int
    ) {
        self.identifier = identifier // 先完成当前类新增存储。
        super.init(name: name)       // 再向父类指定初始化器委托。
    }

    required init(name: String) {
        self.identifier = 0
        super.init(name: name)
    }
}

struct PositiveNumber {

    let value: Int
    init?(_ value: Int) {             // 可失败初始化，返回 Optional<Self>。
        guard value > 0 else {
            return nil
        }
        self.value = value
    }
}
print(PositiveNumber(-1) == nil)      // true
```

非可选存储必须先有值，实例才能进入正常使用阶段。<code><font color=red><b>convenience</b></font></code> 仅用于类；结构体与枚举没有父类初始化链。结构体在主声明中新增自定义初始化器可能失去自动成员初始化器；放到扩展中可保留符合条件的自动入口。

[面试题 2.14 · 初始化委托](#FAQ-初始化)

#### 1.7.4、<span id="extension"><font color=red><b>extension</b></font>：补能力，不补实例存储</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
struct Score {

    let value: Int
}

extension Score {

    var passed: Bool {
        value >= 60 // 计算属性，不增加实例字段。
    }

    init(clamping value: Int) {
        let lowerClamped = max(value,
                               0)
        self.init(value: min(lowerClamped,
                             100))
    }
}

print(Score(clamping: 120).value) // 100
print(Score(value: 60).passed)    // true；原自动成员初始化器仍在。
```

扩展可添加方法、计算属性、下标、嵌套类型和协议遵循；不能增加实例存储属性或随意重写已有实现。类扩展可添加便捷初始化器，不添加指定初始化器。不要重声明标准库已有签名，再从内部调用同名初始化器造成递归。

[面试题 2.15 · 实例存储](#FAQ-扩展) · [协议扩展、组合与条件遵循](#协议扩展)

#### 1.7.5、<span id="单例">单例：统一入口，另管状态安全</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
@MainActor
final class AppSession {

    static let shared = AppSession() // 初始化一次，使用同一实例。
    private init() {}                // 外部不能直接创建。
    var displayName = ""             // 本例由 MainActor 保护后续读写。
}
```

<code><font color=red><b>static</b></font> <font color=red><b>let</b></font></code> 不会给实例自动加锁。跨任务业务状态使用 <font color=red><b>Actor</b></font> 或完整同步方案；测试需要替换实现时，优先注入依赖，避免所有业务硬编码 `.shared`。

[面试题 2.17 · 单例线程安全](#FAQ-单例)

### 1.8、<span id="Task">异步与 <font color=red><b>Task</b></font>：管理工作及生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.8.1、<span id="async-await"><font color=red><b>async</b></font> 可挂起，<font color=red><b>await</b></font> 标出等待位置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

同步调用执行完才返回；异步调用允许中途挂起。并发是交错推进，并行是同时执行；线程是执行资源，<font color=red><b>Task</b></font> 是运行时调度的工作单元。

```swift
func loadName() async throws -> String {
    try await Task.sleep(for: .milliseconds(10)) // 挂起任务，不阻塞线程。
    return "小林"                               // 模拟结果，不发网络请求。
}

func printName() async {
    do {
        let name = try await loadName() // await：可能挂起；try：可能抛错。
        print(name)                     // 结果回来以后继续。
    } catch {
        print(error)                    // 处理失败，包含取消造成的错误。
    }
}
```

<code><font color=red><b>await</b></font></code> 不保证每次都挂起，也不保证切线程；<code><font color=red><b>async</b></font></code> 不会自动把耗时同步代码搬离主 <font color=red><b>Actor</b></font>。[**并发语义**](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/) 中的挂起恢复由运行时调度，代码应依赖隔离保证。

[面试题 2.19 · 异步与线程](#FAQ-Task) · [Continuation](#Continuation) · [<font color=red><b>Task</b></font>](#Task生命周期)

#### 1.8.2、<span id="Task生命周期"><font color=red><b>Task</b></font>：从同步入口启动异步流程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

接上例的 [loadName()](#async-await)，这次要处理用户连续刷新和离开页面两种情况。

```swift
@MainActor
final class NameModel {

    private(set) var name = ""
    private(set) var errorMessage: String?
    private var loadingTask: Task<Void, Never>? // 保存句柄，便于明确取消。
    private var revision = 0                   // 区分新旧加载。

    func reload() {
        loadingTask?.cancel()                  // 请求旧任务退出。
        revision += 1
        let requestRevision = revision
        errorMessage = nil

        loadingTask = Task { [weak self] in     // 继承此处的 MainActor 隔离。
            do {
                let result = try await loadName()
                try Task.checkCancellation()   // 即使服务返回，也拒绝已取消结果。
                guard let self,
                      self.revision == requestRevision else {
                    return
                }
                self.name = result             // 仍在 MainActor 更新状态。
            } catch {
                guard !Task.isCancelled,
                      let self,
                      self.revision == requestRevision else {
                    return
                }
                self.errorMessage = String(describing: error)
            }
        }
    }

    func stop() {
        revision += 1                          // 使旧请求立即失去提交资格。
        loadingTask?.cancel()
        loadingTask = nil
    }
}
```

页面离开或业务结束时调用 `stop()`。丢弃 <font color=red><b>Task</b></font> 句柄不会自动取消任务；取消也不撤销已经完成的外部副作用。弱捕获放到等待之后再解包，避免为了等待而一直强持有模型。

<code><font color=red><b>Task</b></font> {}</code> 创建非结构化任务，通常继承创建点的 <font color=red><b>Actor</b></font>、优先级和 <font color=red><b>Task</b></font> Local；它不是父任务自动管理的结构化子任务。<code><font color=red><b>Task</b></font>.detached</code> 不继承创建处的 <font color=red><b>Actor</b></font> 隔离和任务局部值，只有确需独立边界时使用，并自行管理取消与结果。

[取消与超时](#取消) · [搜索实战](#Combine搜索)

#### 1.8.3、<span id="结构化并发">结构化并发：子任务不离开作用域</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

固定数量使用 <code><font color=red><b>async</b></font> <font color=red><b>let</b></font></code>；动态数量使用任务组。退出作用域前等待子任务结束；取消是请求，仍需子任务响应。

```swift
func loadPart(_ name: String) async throws -> String {
    try await Task.sleep(for: .milliseconds(10))
    return name
}

func loadDashboard() async throws -> [String] {
    async let profile = loadPart("资料") // 先启动，不在这里等结果。
    async let messages = loadPart("消息")
    return try await [profile, messages] // 一起等待；结果按表达式位置组织。
}
```

任务组按完成顺序交付结果；需要输入顺序时携带索引。以下限制同时在途任务数量，避免一次创建数万个任务：

```swift
func loadTitles(
    _ ids: [Int],
    limit: Int = 4
) async throws -> [String] {
    guard limit > 0,
          !ids.isEmpty else {
        return []
    }
    return try await withThrowingTaskGroup(of: (Int, String).self) { group in
        var next = 0
        var result = Array(repeating: "",
                           count: ids.count)

        let firstBatch = min(limit,
                             ids.count)
        for _ in 0..<firstBatch {
            let index = next
            let id = ids[index]
            group.addTask {
                try Task.checkCancellation()
                return (index, "标题\(id)") // 模拟异步任务的结果。
            }
            next += 1
        }

        while let (index, title) = try await group.next() {
            result[index] = title           // 完成顺序不固定，按原索引放回。
            if next < ids.count {
                let index = next
                let id = ids[index]
                group.addTask {
                    try Task.checkCancellation()
                    return (index, "标题\(id)")
                }
                next += 1                   // 完成一个，再补一个。
            }
        }
        return result
    }
}
```

子任务抛错后，错误要经过 `next()`、异步遍历等被观察；不能概括为“任一子任务抛错就立刻停止所有任务”。错误传播出任务组作用域时会取消剩余子任务并等待退出。

[面试题 2.20 · 结构化子任务](#FAQ-结构化) · [面试题 2.44 · 并发解码峰值](#faq-oom)

#### 1.8.4、<span id="取消">取消与超时：主动检查，明确退出</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- `cancel()` 设置取消请求；<code><font color=red><b>Task</b></font>.isCancelled</code> 读取状态，<code><font color=red><b>Task</b></font>.checkCancellation()</code> 抛出取消错误。
- 长 CPU 循环在合适粒度检查取消；使用 <code><font color=red><b>Task</b></font>.sleep</code> 等可取消等待，不用 `Thread.sleep` 阻塞并发线程。
- 以任务组竞速实现超时时，即使超时任务先完成，组退出仍需等待另一任务；不响应取消的工作无法保证立即停止。
- 网络超时、总业务截止时间与任务取消分开设计；处理重试时核对幂等性。

[面试题 2.21 · 取消语义](#FAQ-取消) · [<font color=red><b>Task</b></font>](#Task生命周期)

#### 1.8.5、<span id="Continuation">Continuation：把一次回调接成异步返回</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
func legacyLoad(_ completion: @escaping (Result<String, Error>) -> Void) {
    completion(.success("小林")) // 教学回调；真实旧 API 可能稍后调用。
}

func loadWithAsync() async throws -> String {
    try await withCheckedThrowingContinuation { continuation in
        legacyLoad { result in
            continuation.resume(with: result) // 成功返回值，失败抛出错误。
        }
    }
}
```

每条路径必须且只能恢复一次；遗漏会一直等待，重复恢复会触发错误。Continuation 不自动把 <font color=red><b>Task</b></font> 取消传给旧 API；需要专门接线。多次回调用 [AsyncStream](#AsyncStream)，不反复恢复同一个 Continuation。

[面试题 2.22 · 回调桥接](#FAQ-Continuation) · [<font color=red><b>async</b></font> 可挂起](#async-await)

#### 1.8.6、<span id="并发迁移">旧并发 API 的迁移方向</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 旧能力 | 对应方向 |
| --- | --- |
| completion Block | <code><font color=red><b>async</b></font> <font color=red><b>throws</b></font></code> |
| 固定多请求与 Dispatch Group | <code><font color=red><b>async</b></font> <font color=red><b>let</b></font></code> |
| 动态批量任务 | <font color=red><b>Task</b></font> Group，并限制并发数量 |
| 私有队列保护共享属性 | <font color=red><b>Actor</b></font>，保留业务状态机 |
| 主队列 UI 更新 | <code><font color=red><b>@MainActor</b></font></code> |
| 多次 delegate / notification | AsyncSequence、<font color=red><b>Combine</b></font> 或保留原接口 |
| Operation 依赖图、KVO、暂停恢复 | 按能力保留，不能只做语法替换 |
| 信号量等待异步回调 | 沿调用链改异步，避免阻塞桥接 |

### 1.9、<span id="Actor"><font color=red><b>Actor</b></font>：隔离共享可变状态</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[结构体、类与枚举](#值与引用)

#### 1.9.1、<span id="Actor入门">声明、访问与返回快照</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**<font color=red><b>Actor</b></font>＝自带隔离边界的引用类型。** 多个任务可以持有同一个 <font color=red><b>Actor</b></font>；同一实例的隔离代码不会同时读写其状态。它有属性、方法、初始化器、协议和 ARC 生命周期，**但不参与普通类继承**。

```swift
struct DownloadSnapshot: Sendable {

    let completed: Int             // 两个字段都可安全跨隔离域传递。
    let totalBytes: Int
}

actor DownloadLedger {

    nonisolated let name: String   // 固定且安全的元数据，不访问可变账本。
    private var ids: Set<String> = []
    private var totalBytes = 0

    init(name: String) {
        self.name = name
    }

    func record(
        id: String,
        bytes: Int
    ) {
        guard bytes >= 0,
              ids.insert(id).inserted else {
            return
        }
        totalBytes += bytes        // 去重与累计之间没有 await，整体提交。
    }

    func snapshot() -> DownloadSnapshot {
        DownloadSnapshot(completed: ids.count,
                         totalBytes: totalBytes)
    }
}

func useLedger() async {
    let ledger = DownloadLedger(name: "资源包") // 一个共享账本实例。
    print(ledger.name)                          // nonisolated 固定信息可同步读取。
    await ledger.record(id: "A",
                        bytes: 100)   // 外部跨隔离域调用，需要 await。
    let old = await ledger.snapshot()           // 一次取回相互一致的字段。
    await ledger.record(id: "B",
                        bytes: 200)
    let new = await ledger.snapshot()
    print(old.completed,
          old.totalBytes)        // 1 100；旧快照不会跟着变化。
    print(new.completed,
          new.totalBytes)        // 2 300
}
```

`record()` 没有声明 <code><font color=red><b>async</b></font></code>，外部仍需要 <code><font color=red><b>await</b></font></code>，因为调用要进入另一个隔离域。同一 <font color=red><b>Actor</b></font> 内部调用自己的同步方法不需要等待；同类型的另一个 <font color=red><b>Actor</b></font> 实例仍是另一个隔离域。

外部不能直接赋值隔离属性；修改通过方法完成。相关字段一次返回快照，避免两次 <code><font color=red><b>await</b></font></code> 取到不同时间点的数据。账本只做短状态操作，大文件处理放到合适的执行边界。

[面试题 2.23 · 隔离与线程](#FAQ-Actor) · [面试题 2.28 · 跨域等待](#FAQ-Actor-await) · [<font color=red><b>MainActor</b></font>](#MainActor)

#### 1.9.2、<span id="Actor重入">可重入：等待期间，共享状态仍可变化</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**<font color=red><b>Actor</b></font> 保护一次连续的隔离执行片段，不自动把跨等待的完整流程变成事务。**

```swift
actor CouponStore {

    private var remaining = 1

    func claim(
        verify: @Sendable () async throws -> Bool // 注入异步资格检查。
    ) async throws -> Bool {
        guard remaining > 0 else {
            return false // 提前拒绝，减少无效请求。
        }
        let allowed = try await verify()          // 等待期间，其他调用可改库存。
        try Task.checkCancellation()
        guard allowed,
              remaining > 0 else {
            return false // 恢复后重新确认。
        }
        remaining -= 1                            // 最终检查与扣减之间不再等待。
        return true
    }
}
```

去掉等待后的库存检查，会允许以下顺序：

| 步骤 | 调用 A | 调用 B | 库存 |
| --- | --- | --- | ---: |
| 1 | 检查通过，等待资格 | 尚未进入 | 1 |
| 2 | 仍在等待 | 检查通过，等待资格 | 1 |
| 3 | 仍在等待 | 恢复并扣减 | 0 |
| 4 | 恢复后直接扣减 | 已完成 | -1 |

过期的是“已经确认有库存”的判断，不一定是读取了旧数字。任务恢复从等待后继续，不会自动重跑前面的 <code><font color=red><b>guard</b></font></code>。这属于逻辑竞态，不需要两个隔离片段并行执行。

若业务要求先留名额，改为“检查并预留 → 等待 → 确认或补偿”；失败、取消、切账号时用请求 ID / 会话版本防止重复补偿。跨设备库存由服务端原子操作、事务和幂等控制；客户端 <font color=red><b>Actor</b></font> 只管本进程内该实例。

[面试题 2.24 · 可重入](#FAQ-重入)

#### 1.9.3、<span id="Actor去重">合并请求：先登记 <font color=red><b>Task</b></font>，再等待结果</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

仅保存最终缓存不足以阻止重复请求：第一次请求等待时，第二次仍可能读到空缓存。保存正在执行的任务，让同一 key 的调用共同等待。

```swift
actor NameRepository {

    private var cache: [Int: String] = [:]
    private var inFlight: [Int: Task<String, Error>] = [:]
    private let loader: @Sendable (Int) async throws -> String

    init(loader: @escaping @Sendable (Int) async throws -> String) {
        self.loader = loader
    }

    func name(id: Int) async throws -> String {
        if let value = cache[id] {
            return value
        }
        if let task = inFlight[id] {
            return try await task.value       // 已有请求，复用其结果。
        }

        let loader = self.loader
        let task = Task {
            try await loader(id)
        }
        inFlight[id] = task                   // 先登记；这一行之前没有挂起。
        defer {
            inFlight[id] = nil // 只有创建者负责成功 / 失败清理。
        }
        let value = try await task.value      // 等待时允许其他调用进来查表。
        cache[id] = value
        return value
    }
}

func useRepository() async throws {
    let repository = NameRepository { id in
        try await Task.sleep(for: .milliseconds(10))
        return "用户\(id)"                    // 模拟加载器。
    }
    async let first = repository.name(id: 1)
    async let second = repository.name(id: 1)
    print(try await [first, second])          // ["用户1", "用户1"]，共用一次加载。
}
```

本例由仓库持有共享请求。单个等待者取消不会自动取消共享 <font color=red><b>Task</b></font>，也不保证立即结束等待。生产接入需明确取消策略、缓存容量和失效策略；增加清空、强刷、登出功能时，加入请求 ID / 会话版本校验，防止旧请求写回缓存或清掉新任务。

[面试题 2.25 · 请求去重](#FAQ-去重) · [搜索实战](#Combine搜索)

#### 1.9.4、<span id="Sendable"><font color=red><b>Sendable</b></font>：跨隔离域传值的安全契约</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**<font color=red><b>Sendable</b></font> 承诺安全传递，不自动加锁、深拷贝或切线程。** 值类型需检查成员；普通类通常需不可变且满足更严格限制；<font color=red><b>Actor</b></font> 依靠隔离保护状态。

```swift
public struct Progress: Sendable { // 明确向使用者提供安全传递契约。

    public let completed: Int
    public let total: Int
}

func accept<T: Sendable>(_ value: T) {}

func checkContract() {
    accept(Progress(completed: 1,
                    total: 3))
}
```

在这个未标注 <font color=red><b>@frozen</b></font> 的公开结构体例子里，删掉 <code>: <font color=red><b>Sendable</b></font></code> 后不能满足 <code>T: <font color=red><b>Sendable</b></font></code>。某些内部结构体会自动推断遵循，删掉字面声明也可能仍通过。公开契约、隐式推断与某次跨域数据流检查要分开理解。

<code><font color=red><b>@Sendable</b></font></code> 用于函数 / 闭包类型，捕获也需满足并发安全。<code><font color=red><b>@unchecked</b></font> <font color=red><b>Sendable</b></font></code> 是由实现者承担安全证明的承诺，不能用于掩盖可变类的并发读写。现代隔离分析还允许某些非 <font color=red><b>Sendable</b></font> 值被单向转移，不代表它们可任意共享。

[面试题 2.26 · 传值安全](#FAQ-Sendable) · [锁（6）](#锁) · [Copy-on-Write](#COW) · [返回 @ 分类表](#标记分类)

#### 1.9.5、<span id="nonisolated"><font color=red><b>nonisolated</b></font>：不进入所属 <font color=red><b>Actor</b></font> 的隔离</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

适合固定标识、纯计算和不依赖隔离状态的同步协议实现；不能直接访问隔离可变属性。同步非隔离函数不会自动转到后台。

```swift
actor Meter {

    nonisolated let name = "下载"
    private var completed = 0

    nonisolated func label() -> String {
        "任务：\(name)"             // 只读取安全的非隔离数据。
        // 不能在这里读取 completed；改成隔离方法并由外部 await。
    }

    func completedCount() -> Int {
        completed
    }
}
```

<u>[**Swift**](https://www.swift.org/)</u> 6.2+ 开启 `NonisolatedNonsendingByDefault` 后，非隔离异步函数默认保留调用方 <font color=red><b>Actor</b></font>；旧配置的执行规则不同。明确要求离开调用方 <font color=red><b>Actor</b></font> 执行耗时异步函数时，使用支持版本中的 <code><font color=red><b>@concurrent</b></font></code>。这仍不承诺专属线程。[**异步函数隔离规则**](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0461-async-function-isolation.md)

[面试题 2.27 · 隔离标记](#FAQ-隔离) · [返回 @ 分类表](#标记分类)

#### 1.9.6、<span id="MainActor"><font color=red><b>@MainActor</b></font>：统一 UI 状态的隔离归属</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

沿用[DownloadSnapshot 和 DownloadLedger](#Actor入门)。先读一次完整快照，再提交到页面模型。

```swift
@MainActor
final class ProgressModel {

    private(set) var completed = 0

    func apply(_ snapshot: DownloadSnapshot) {
        completed = snapshot.completed // 页面状态只在 MainActor 修改。
    }
}

func refresh(
    _ model: ProgressModel,
    from ledger: DownloadLedger
) async {
    let snapshot = await ledger.snapshot() // 先从业务 Actor 取快照。
    await model.apply(snapshot)            // 再进入 UI 隔离域更新。
}
```

<code><font color=red><b>@MainActor</b></font></code> 在声明处规定归属；<code><font color=red><b>MainActor</b></font>.run</code> 在调用处进入该隔离域执行同步闭包，闭包内不能再写异步等待。已经在 <font color=red><b>MainActor</b></font> 内时直接更新，不重复切换。

<code><font color=red><b>MainActor</b></font>.assertIsolated()</code> 检查当前隔离，不切换执行器；调试断言不能替代正确的 API 隔离声明。

[面试题 2.27 · 隔离标记](#FAQ-隔离) · [任务上下文、隔离和旧接口](#attr-async) · [操作符与调度](#Combine操作符) · [返回 @ 分类表](#标记分类)

#### 1.9.7、<span id="Actor选型"><font color=red><b>Actor</b></font>、类与锁的选型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 状态与接口 | 选择 |
| --- | --- |
| 不可变参数、独立快照 | 值类型 |
| UI 状态、页面模型 | <code><font color=red><b>@MainActor</b></font> <font color=red><b>class</b></font></code> |
| 多任务共用缓存、账本、刷新凭据、连接状态 | <font color=red><b>Actor</b></font>，另外设计去重与状态机 |
| 需要继承、[**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 互操作或共享身份 | 类，按需增加隔离 |
| 极短同步临界区、调用链必须保持同步 | 完整加锁的类 |

<font color=red><b>Actor</b></font> 不保证先进先出，不代表一实例一线程，也不自动提高速度。频繁跨域调用或把无关业务放进同一 <font color=red><b>Actor</b></font>，可能形成串行瓶颈。只转发网络、没有共享可变状态的服务不必强行改 <font color=red><b>Actor</b></font>。

[面试题 2.29 · 继承与执行顺序](#FAQ-Actor边界) · [锁（6）](#锁)

### 1.10、<span id="事件流">事件流与 <font color=red><b>Combine</b></font> 专题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

从回调迁移时，先分清只等一个结果、连续消费多个值、同时组合多个来源这三种需求。见[接口选型](#事件流选型)。

#### 1.10.1、<span id="AsyncStream">AsyncStream：把多次事件变成异步序列</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
func consumeEvents() async {
    let stream = AsyncStream<Int>(bufferingPolicy: .bufferingNewest(2)) { continuation in
        continuation.yield(1) // 发送一个值；这是方法调用，不是生成器关键字。
        continuation.yield(2)
        continuation.finish() // 明确结束；消费完缓冲后循环退出。
    }

    for await value in stream { // 等待下一次事件，无需阻塞线程。
        print(value)            // 1、2
    }
}
```

真实回调源要在 `onTermination` 取消订阅或释放资源；无限来源必须选择缓冲上限。<code><font color=red><b>yield</b></font></code> 不会因消费者慢而自动等待，缓冲策略可能丢值，需按需检查返回结果。可能失败的流使用 `AsyncThrowingStream`。

[面试题 2.31 · 一次结果与事件流](#FAQ-流) · [异步接口选型](#事件流选型) · [同步序列](#同步序列) · [Continuation](#Continuation)

#### 1.10.2、<span id="Combine"><font color=red><b>Combine</b></font> 专题：从接收通知到处理连续输入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**<font color=red><b>Combine</b></font>**](https://developer.apple.com/documentation/combine) 是 [**Apple**](https://www.apple.com/) 提供的事件处理框架。把搜索框每次变化的文字当成一个值，先去空白、筛选、去重，再把结果交给同一个回调。整条处理规则只写一次，后续输入沿用这套规则。

熟悉 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的通知监听时，可以把 `sink` 理解成注册一个接收回调，把返回的 `AnyCancellable` 理解成用来取消监听的凭证。先看一条不用界面的完整订阅。

```swift
import Combine
import Foundation

func combineDemo() {
    let input = PassthroughSubject<String, Never>() // 输入是字符串，Never 表示不会以错误结束。
    var subscriptions = Set<AnyCancellable>()

    input.map { text in
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
        .filter { text in
            !text.isEmpty
        }
        .removeDuplicates() // 只比较通过筛选后相邻的两个值。
        .map { term in
            "搜索词：\(term)"
        }
        .sink { completion in
            print(completion)
        } receiveValue: { value in
            print(value)
        }
        .store(in: &subscriptions)

    input.send(" Swift ") // 搜索词：Swift
    input.send(" ")       // 空串被 filter 拦下。
    input.send("Swift")   // 上一个通过筛选的值仍是 Swift，去重。
    input.send("Actor")   // 搜索词：Actor
    input.send("Swift")   // 搜索词：Swift，与上一个值不同。
    input.send(completion: .finished) // finished
    input.send("新词")                // 已经结束，不再交付。
    withExtendedLifetime(subscriptions) {}
}
combineDemo()
```

[数组的 map](#map) 会遍历已有元素并返回数组。这里的 `map` 返回另一个发布者，等输入到达才逐个转换。把 `filter` 移到 `removeDuplicates` 之后再试一次，空串就能隔开两个相同的词，前两次 `Swift` 都会输出。

| 读代码时先找 | 这段代码里对应什么 | 负责什么 |
| --- | --- | --- |
| [发布者 Publisher](https://developer.apple.com/documentation/combine/publisher) | `input` | 用 `Output` 声明值类型，用 `Failure` 声明错误类型 |
| 操作符 Operator | `map`、`filter`、`removeDuplicates` | 接收上一步的值，按规则决定下一步收到什么 |
| 订阅者 Subscriber | `sink` 创建的接收端 | 接收零到多个值，最多再收到一次正常结束或失败 |
| 订阅关系 Subscription | 由上游交给订阅者 | 订阅者可以请求更多值，也可以取消 |
| [取消凭证 AnyCancellable](https://developer.apple.com/documentation/combine/anycancellable) | `sink` 的返回值 | 可以取消订阅，释放时也会调用 `cancel()` |

**完成与取消的方向不同。** 上游发送 `.finished` 或 `.failure(error)`，这条流就结束了。下游主动调用 `cancel()` 表示不再接收，取消本身不会触发完成回调。若多个页面都在观察同一个事件源，取消其中一个订阅不会替其他页面取消。

页面通常用实例属性保存凭证。若页面持有集合，集合里的订阅又通过闭包强持有页面，页面就无法释放。只需在页面存活时更新内容的回调可用 <code>[<font color=red><b>weak</b></font> <font color=red><b>self</b></font>]</code>，并按业务需要显式取消。调用 `removeAll()` 只移除集合里的强引用，另有持有者时凭证仍然存在。

[回看 ARC 与循环引用](#ARC) · [面试：订阅刚建立就消失](#FAQ-Combine)

[异步接口选型](#事件流选型) · [下游一次要几个值](#Combine需求) · [事件与状态](#Combine事件源) · [操作符与调度](#Combine操作符) · [搜索实战](#Combine搜索) · [<font color=red><b>@Published</b></font> 与属性写入顺序](#Published)

##### 1.10.2.1、<span id="Combine需求">下游一次要几个值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下游用 `Subscribers.Demand` 告诉上游还能接收多少个值，这就是背压。普通 `sink` 会请求 `.unlimited`。把它换成只申请一个值的订阅者，就能观察到需求耗尽的效果。

```swift
import Combine

final class OneAtATime: Subscriber {

    private var ticket: (any Subscription)?

    func receive(subscription: any Subscription) {
        ticket = subscription
        requestOne() // 订阅建立时先要一个值。
    }

    func receive(_ input: Int) -> Subscribers.Demand {
        print(input)
        return .none // 不自动追加需求。
    }

    func requestOne() {
        ticket?.request(.max(1))
    }

    func receive(completion: Subscribers.Completion<Never>) {
        ticket = nil
    }
}

let numbers = PassthroughSubject<Int, Never>()
let reader = OneAtATime()
numbers.subscribe(reader)
numbers.send(1)     // 输出 1，剩余需求为 0。
numbers.send(2)     // 这种 Subject 不缓存，2 被丢弃。
reader.requestOne() // 从现在起可再收一个值。
numbers.send(3)     // 输出 3，之前的 2 不会补发。
numbers.send(completion: .finished)
```

`.max(1)` 每次**增加**一个名额。返回 <code>.<font color=red><b>none</b></font></code> 意味着不追加，已有名额仍然有效。即使订阅者能控制交付数量，外部输入仍可能不断发生。必须保留每个值时，要另行设计缓冲上限和溢出处理。

[<font color=red><b>Combine</b></font> 专题](#Combine)

##### 1.10.2.2、<span id="Combine事件源">事件与状态，先看晚来的订阅者能收到什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 需求 | 选择 | 先发送 A，再订阅，最后发送 B |
| --- | --- | --- |
| 只关心接下来发生的点击 | [PassthroughSubject](https://developer.apple.com/documentation/combine/passthroughsubject) | 只收到 B，无订阅者或需求为零时会丢值 |
| 希望订阅时立刻知道当前筛选条件 | [CurrentValueSubject](https://developer.apple.com/documentation/combine/currentvaluesubject) | 先收到当前值 A，再收到 B |

```swift
import Combine

let taps = PassthroughSubject<String, Never>()
let selection = CurrentValueSubject<String, Never>("全部")
taps.send("A")
selection.send("A") // 当前值从“全部”变成 A。

let tapToken = taps.sink { value in
    print("点击 \(value)")
}
let stateToken = selection.sink { value in
    print("筛选 \(value)") // 订阅时立即打印“筛选 A”。
}
taps.send("B")      // 点击 B
selection.send("B") // 筛选 B
tapToken.cancel()
stateToken.cancel()
```

**冷与热要看工作何时启动、是否共享。** 通知、手势、滚动、蓝牙回调和长连接消息常来自一直运行的共享事件源，通常称为热流。用 [Deferred](https://developer.apple.com/documentation/combine/deferred) 在每次订阅时重新创建请求、查询或读取任务，通常称为冷流。即使是同一个网络接口，两次独立订阅也可能发出两次请求。让多个同时在线的订阅者复用同一个 [share()](<https://developer.apple.com/documentation/combine/publisher/share()>) 返回值，可以共享上游工作，晚来的订阅者仍收不到过去的结果。

[<font color=red><b>Combine</b></font> 专题](#Combine)

##### 1.10.2.3、<span id="Combine操作符">操作符与调度：按想得到的结果选</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 目标 | 操作符 | 关键区别 |
| --- | --- | --- |
| 转换、丢弃空值、按条件保留 | `map`、`compactMap`、`filter` | 每次处理一个事件，`compactMap` 会去掉转换得到的 <code><font color=red><b>nil</b></font></code> |
| 去除连续重复 | `removeDuplicates()` | 输入 A、A、B、A，输出 A、B、A |
| 等停顿再处理 | `debounce` | 搜索框连输时每个新值重新开始等待 |
| 持续输入时限制频率 | `throttle` | 滚动中仍可按间隔更新，用 `latest` 选择保留首值或末值 |
| 任意一项变化都重新计算 | `combineLatest` | 两边都至少发过一次，此后取各自最新值 |
| 每个值只配对一次 | `zip` | 第一个配第一个，较快的一侧等待另一侧 |
| 合并多个请求的结果 | `flatMap` | 可以有多个同时活跃的内层订阅，输出按到达顺序交付 |
| 只接收最近一次请求的结果 | `map` 加 `switchToLatest()` | 收到新的发布者时取消上一个内层订阅 |
| 失败后接续 | <code><font color=red><b>catch</b></font></code>、`replaceError(with:)` | 前者改订阅备用发布者，后者发一个替代值并正常结束 |
| 隐藏长链的具体类型 | `eraseToAnyPublisher()` | 保留 `Output` 与 `Failure`，便于声明返回类型 |

用同一组输入看两种配对规则。先输入名称 A、B，再选择数量 1、2。若页面展示当前选择，用最新的名称 B。若要把两列数据按行配对，用第一个名称 A 配第一个数量 1。两条订阅各自的输出顺序确定，同一次发送触发的两行打印谁先谁后没有保证。

```swift
import Combine

let names = PassthroughSubject<String, Never>()
let counts = PassthroughSubject<Int, Never>()
let latest = names.combineLatest(counts)
    .sink { pair in
        print("最新 \(pair)")
    }
let paired = names.zip(counts)
    .sink { pair in
        print("配对 \(pair)")
    }

names.send("A")
names.send("B") // 数量还没来，两条订阅都没有输出。
counts.send(1)  // 最新 ("B", 1)，配对 ("A", 1)
counts.send(2)  // 最新 ("B", 2)，配对 ("B", 2)
latest.cancel()
paired.cancel()
```

[数组的 flatMap](#flatMap) 把转换后的子序列按原顺序展开一层。这里展开的是发布者。批量加载所有图片时可以用 `flatMap(maxPublishers: .max(3))` 限制同时订阅的数量，图片仍可能乱序返回。搜索只关心最新输入时，改用 [switchToLatest()](<https://developer.apple.com/documentation/combine/publisher/switchtolatest()-453ht>)。

- [subscribe(on:)](<https://developer.apple.com/documentation/combine/publisher/subscribe(on:options:)>) 安排上游的订阅、请求和取消。通知由哪个线程发出，仍要看事件源。
- [receive(on:)](<https://developer.apple.com/documentation/combine/publisher/receive(on:options:)>) 安排后续的值和完成事件。若要在工作队列解码，再回主队列刷新，可把解码步骤放在两次 `receive(on:)` 之间。只在末尾切到主队列不会改变前面解码的位置。

运行时交付到主队列和编译器检查的 [<font color=red><b>@MainActor</b></font> 隔离](#MainActor) 分属两个层次。给每个值另开一个 <code><font color=red><b>Task</b></font></code> 还可能改变最终写入顺序。

[面试：两种调度的区别](#FAQ-调度) · [<font color=red><b>Combine</b></font> 专题](#Combine) · [搜索实战](#Combine搜索)

##### 1.10.2.4、<span id="Combine搜索">搜索实战：旧结果晚到、请求失败、清空输入</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

每个关键词对应一次请求。外层一直监听输入，内层只处理当前请求。用两个手动发送结果的发布者模拟网络，按自己指定的顺序送回结果，能直接看到哪一次被取消。

```swift
import Combine
import Foundation

func searchResults(
    from input: AnyPublisher<String, Never>,
    request: @escaping (String) -> AnyPublisher<String, URLError>
) -> AnyPublisher<String, Never> {
    return input.map { text in
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
        .removeDuplicates()
        .map { term -> AnyPublisher<String, Never> in
            guard !term.isEmpty else {
                return Just("清空列表").eraseToAnyPublisher()
            }
            return request(term).catch { _ in
                Just("请求失败") // 只结束本次请求，下一次输入仍可触发搜索。
            }
                .eraseToAnyPublisher()
        }
        .switchToLatest() // 收到新发布者时立即退订旧发布者。
        .eraseToAnyPublisher()
}

let input = PassthroughSubject<String, Never>()
let first = PassthroughSubject<String, URLError>()
let second = PassthroughSubject<String, URLError>()
let results = searchResults(from: input.eraseToAnyPublisher()) { term in
    if term == "a" {
        return first.eraseToAnyPublisher()
    }
    return second.eraseToAnyPublisher()
}
let token = results.sink { text in
    print(text)
}

input.send("a")
input.send("apple")
first.send("旧结果") // 订阅已经切走，无输出。
second.send(completion: .failure(URLError(.timedOut))) // 请求失败
input.send("") // 清空列表，证明输入流还在工作。
input.send("a")
first.send("新结果") // 新结果
token.cancel()
```

- **空串也要参与切换。** 若照搬第一个例子的 `filter`，删除全部文字时就没有新发布者，旧请求仍可能更新页面。这里用 `Just` 发一次清空指令再结束。
- **在单次请求里处理错误。** 若先让错误传到外层，再用 <code><font color=red><b>catch</b></font></code> 换成一次性的 `Just`，备用值发完后整个订阅就结束了。这里的 `removeDuplicates()` 还会忽略相邻的同词重试，需要重试按钮时应让按钮事件也能触发请求。
- **防抖位置决定取消时机。** 先用 `debounce` 等输入停顿再切换，等待期间旧请求仍可返回，清空操作也会延后。要求一改词就取消时，让每个新词立刻产生内层发布者，把等待移进内层，只推迟真正发起请求的动作。
- **取消有边界。** 已经交给下游的结果或服务器已经执行的操作无法靠退订撤回。结果还需异步处理时，在写入页面状态前核对请求序号，避免第一次 A 的结果覆盖后来再次输入的 A。

实际接入搜索时，下面两种放置方式按需求选一种。第一种可以把处理过的输入传给 `searchResults`，第二种用 <code>delayedRequest(<font color=red><b>for</b></font>: term, fetch: request)</code> 替换上例的 `request(term)`。

```swift
import Combine
import Foundation

// 方式一：外层防抖。新词暂时不会传给 switchToLatest。
func searchTerms(from input: AnyPublisher<String, Never>) -> AnyPublisher<String, Never> {
    return input.debounce(for: .milliseconds(300),
                          scheduler: DispatchQueue.main)
        .eraseToAnyPublisher()
}

// 方式二：内层延迟。新词立即参与切换，旧订阅连同尚未开始的请求一起取消。
func delayedRequest(
    for term: String,
    fetch: @escaping (String) -> AnyPublisher<String, URLError>
) -> AnyPublisher<String, URLError> {
    return Just(term).delay(for: .milliseconds(300),
                            scheduler: DispatchQueue.main)
        .flatMap { keyword in
            fetch(keyword) // 只有等到这里才真正创建请求。
        }
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
}
```

[面试：搜索结果乱序](#FAQ-搜索流) · [合并请求](#Actor去重) · [<font color=red><b>Task</b></font>](#Task生命周期) · [<font color=red><b>Combine</b></font> 专题](#Combine) · [操作符与调度](#Combine操作符)

##### 1.10.2.5、<span id="Published"><font color=red><b>@Published</b></font> 与属性写入顺序</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[<font color=red><b>Published</b></font>](https://developer.apple.com/documentation/combine/published) 用于类的属性。`query` 是属性值，`$query` 是它投影出来的发布者。直接同步订阅时，第一次先拿到当前值，赋新值时在 <code><font color=red><b>willSet</b></font></code> 阶段就能拿到即将写入的值。

```swift
import Combine

final class QueryModel: ObservableObject {

    @Published var query = "A"
}

func observeQuery() {
    let model = QueryModel()
    let subscription = model.$query.sink { newValue in
        print("收到 \(newValue)，读到 \(model.query)")
    }
    // 刚订阅时输出“收到 A，读到 A”。
    model.query = "B"  // 同步回调输出“收到 B，读到 A”。
    print(model.query) // 赋值结束后输出 B。
    subscription.cancel()
}
observeQuery()
```

处理本次变化用参数 `newValue`。若中间加了异步调度，回调真正执行时属性还可能已经变化多次。`ObservableObject` 和 <code><font color=red><b>@Published</b></font></code> 本身不提供线程安全保证。

[返回 @ 标记分类](#标记分类) · [面试：属性更新时机](#FAQ-Published) · [属性包装器](#属性包装器) · [<font color=red><b>Combine</b></font> 专题](#Combine)

#### 1.10.3、<span id="事件流选型">异步接口选型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

一次请求返回一次结果，用 <code><font color=red><b>async</b></font> <font color=red><b>throws</b></font></code>；连续数据按顺序处理，用 `AsyncSequence`；既有项目需要多源组合、调度和操作符链，使用 <font color=red><b>Combine</b></font>。不要只为语法统一，在三者之间反复包装。

[AsyncStream](#AsyncStream) · [<font color=red><b>Combine</b></font> 专题](#Combine) · [事件流与 <font color=red><b>Combine</b></font> 专题](#事件流)

### 1.11、<span id="属性标记">@ 标记、可用性与编译边界</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.11.1、<span id="标记分类">@ 标记分类与跳转表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 出现位置 | 点标记看用法 | 先判断什么 |
| --- | --- | --- |
| 闭包参数 | [<font color=red><b>@escaping</b></font>](#逃逸与捕获) · [<font color=red><b>@autoclosure</b></font>](#自动闭包) | 函数返回后还能不能用，实参何时求值 |
| 函数类型与协议遵循 | [<font color=red><b>@Sendable</b></font>](#Sendable) · [<font color=red><b>@unchecked</b></font> <font color=red><b>Sendable</b></font>](#锁) | 捕获能否安全传递，由谁证明共享状态安全 |
| 全局隔离与异步执行 | [<font color=red><b>@MainActor</b></font>](#MainActor) · [<font color=red><b>@globalActor</b></font>](#attr-async) · [<font color=red><b>@concurrent</b></font>](#nonisolated) · [<font color=red><b>@isolated</b></font>(<font color=red><b>any</b></font>)](#attr-async) | 状态归谁管理，调用时是否跨隔离域 |
| 任务上下文与迁移 | [<font color=red><b>@TaskLocal</b></font>](#attr-async) · [<font color=red><b>@preconcurrency</b></font>](#attr-async) | 任务继承哪些值，旧接口如何参与并发检查 |
| 包装器的声明和应用 | [<font color=red><b>@propertyWrapper</b></font>](#属性包装器) · [<font color=red><b>@Clamped</b></font>](#属性包装器) · [<font color=red><b>@Published</b></font>](#Published) | 谁接管属性读写，投影值能做什么 |
| 宏与结果构建 | [<font color=red><b>@Observable</b></font>](#attr-macro) · [<font color=red><b>@Model</b></font>](#attr-macro) · [<font color=red><b>@attached</b></font>](#attr-macro) · [<font color=red><b>@freestanding</b></font>](#attr-macro) · [<font color=red><b>@resultBuilder</b></font>](#attr-macro) · [<font color=red><b>@LineBuilder</b></font>](#attr-macro) | 编译时生成成员，还是按规则组合多条表达式 |
| 版本和兼容性 | [<font color=red><b>@available</b></font>](#可用性) · [<font color=red><b>@backDeployed</b></font>](#attr-library) | 调用方需要怎样的系统条件 |
| 程序入口 | [<font color=red><b>@main</b></font>](#main) · [<font color=red><b>@UIApplicationMain</b></font>](#main) · [<font color=red><b>@NSApplicationMain</b></font>](#main) | 从哪个类型启动，哪些是旧入口 |
| 模块与库演进 | [<font color=red><b>@inlinable</b></font>](#内联) · [<font color=red><b>@usableFromInline</b></font>](#内联) · [<font color=red><b>@frozen</b></font>](#内联) · [<font color=red><b>@export</b></font>](#attr-library) · [<font color=red><b>@retroactive</b></font>](#attr-library) | 客户端能看到什么，库的修改受到哪些限制 |
| [**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 互操作 | [<font color=red><b>@objc</b></font>](#attr-objc) · [<font color=red><b>@nonobjc</b></font>](#attr-objc) · [<font color=red><b>@objcMembers</b></font>](#attr-objc) · [<font color=red><b>@NSManaged</b></font>](#attr-objc) · [<font color=red><b>@NSCopying</b></font>](#attr-objc) · [<font color=red><b>@convention</b></font>](#attr-objc) | 成员对谁可见，存储或调用约定由谁提供 |
| 界面与编辑器 | [<font color=red><b>@IBAction</b></font>](#attr-ib) · [<font color=red><b>@IBOutlet</b></font>](#attr-ib) · [<font color=red><b>@IBSegueAction</b></font>](#attr-ib) · [<font color=red><b>@IBDesignable</b></font>](#attr-ib) · [<font color=red><b>@IBInspectable</b></font>](#attr-ib) · [<font color=red><b>@GKInspectable</b></font>](#attr-ib) | 连接事件、对象、构造入口或设计属性 |
| 动态语法 | [<font color=red><b>@dynamicMemberLookup</b></font>](#attr-dynamic) · [<font color=red><b>@dynamicCallable</b></font>](#attr-dynamic) | 成员查找或调用会转给哪段代码 |
| 诊断与分支 | [<font color=red><b>@discardableResult</b></font>](#标记速查) · [<font color=red><b>@unknown</b></font> <font color=red><b>default</b></font>](#标记速查) · [<font color=red><b>@requires_stored_property_inits</b></font>](#标记速查) · [<font color=red><b>@warn_unqualified_access</b></font>](#标记速查) | 编译器允许忽略什么，还能提醒什么 |
| 测试模块 | [<font color=red><b>@testable</b></font>](#attr-macro) · [<font color=red><b>@Test</b></font>](#attr-macro) · [<font color=red><b>@Suite</b></font>](#attr-macro) | 开放模块内部访问，或声明用例和套件 |

同一个 `@` 可以引入[语言属性](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/attributes/)、框架提供的宏、全局 <font color=red><b>Actor</b></font> 或自定义包装器。读到 <code><font color=red><b>@Clamped</b></font>(0...100) <font color=red><b>var</b></font> value = 50</code>，先找到 `Clamped` 的定义，再顺着 `wrappedValue` 看赋值为什么被限幅。

[面试题 2.16 · 区分不同的 @ 标记](#FAQ-包装器)

#### 1.11.2、<span id="可用性"><font color=red><b>@available</b></font> 声明要求，<font color=red><b>#available</b></font> 选择运行路径</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
@available(iOS 17.0, *)              // 声明最低平台要求。
func useModernFeature() {
    print("现代路径")
}

func startFeature() {
    if #available(iOS 17.0, *) {     // 运行设备满足条件才进入。
        useModernFeature()
    } else {
        print("兼容路径")
    }
    if #unavailable(iOS 17.0) {      // 表达旧系统路径。
        print("旧系统准备")
    }
}
```

<code><font color=red><b>#if</b></font></code> 是条件编译；<code><font color=red><b>#available</b></font></code> / <code><font color=red><b>#unavailable</b></font></code> 是可用性条件。可用性检查不能让编译器识别一个根本不认识的新语法。<code><font color=red><b>@available</b></font></code> 还能描述弃用、移除、重命名与 `noasync` 等限制。

[面试题 2.36 · 版本判断](#FAQ-可用性) · [返回 @ 分类表](#标记分类)

#### 1.11.3、<span id="main"><font color=red><b>@main</b></font> 与可执行目标的入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
@main
struct ExampleApp {

    static func main() async {
        print("程序开始") // 框架 App 也可通过协议扩展提供 main。
    }
}
```

可执行 Target 保留一个入口；不要同时使用 `main.swift` 顶层入口和另一个 <code><font color=red><b>@main</b></font></code>。旧 <code><font color=red><b>@UIApplicationMain</b></font></code> / <code><font color=red><b>@NSApplicationMain</b></font></code> 在 <u>[**Swift**](https://www.swift.org/)</u> 6 模式下不再使用，改为 <code><font color=red><b>@main</b></font></code>。

[返回 @ 分类表](#标记分类)

#### 1.11.4、<span id="内联">内联：用函数体替代调用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

减少调用成本，也可能增加代码体积；实际是否内联由编译器决定。C 宏是预处理文本替换，函数内联是经过类型检查后的优化；宏展开后的代码同样可能被优化。

| 标记 | 承诺与代价 |
| --- | --- |
| <code><font color=red><b>@inlinable</b></font></code> | 向客户端编译器公开函数实现，允许跨模块优化，不强制内联 |
| <code><font color=red><b>@usableFromInline</b></font></code> | 让 <font color=red><b>internal</b></font> 声明可被 <font color=red><b>@inlinable</b></font> 代码引用；源码仍非公开，但加入 ABI |
| <code><font color=red><b>@frozen</b></font></code> | 对库演进场景承诺公开布局 / 枚举 <font color=red><b>case</b></font> 集合，限制后续变更 |

```swift
@usableFromInline
internal func normalize(_ value: Int) -> Int {
    max(0,
        value)
}

@inlinable
public func normalized(_ value: Int) -> Int {
    normalize(value) // 引用的内部声明必须满足跨模块实现公开的约束。
}
```

业务 App 内不要为了“可能更快”随意扩大 ABI 承诺；<code><font color=red><b>@frozen</b></font></code> 不等于 C 布局兼容。

[面试题 2.37 · 内联与 ABI](#FAQ-内联) · [发布库时的承诺](#attr-library) · [返回 @ 分类表](#标记分类)

#### 1.11.5、<span id="标记速查">编译诊断和未知分支</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 标记 | 读法和边界 |
| --- | --- |
| <font color=red><b>@discardableResult</b></font> | 允许调用方忽略返回值，函数照常执行。适用于既能取回结果、也常单独执行的操作 |
| <font color=red><b>@unknown</b></font> <font color=red><b>default</b></font> | 匹配其余枚举情况。漏写已知 <font color=red><b>case</b></font> 时编译器仍能给出诊断，常用于可能新增成员的外部非冻结枚举 |
| <font color=red><b>@requires_stored_property_inits</b></font> | 要求类的存储属性在声明处就有初始值 |
| <font color=red><b>@warn_unqualified_access</b></font> | 提醒调用方加上限定名称，避免全局函数和成员同名时误读 |

[返回 @ 分类表](#标记分类)

#### 1.11.6、<span id="attr-objc">从选择子到函数调用约定</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>@objc</b></font></code> 让兼容的成员能被 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 运行时识别。下面的选择子带一个冒号，因为方法有一个参数。

```swift
import Foundation

final class Receiver: NSObject {

    @objc func accept(_ message: NSString) {
        print(message)
    }
}

let action = #selector(Receiver.accept(_:))
print(NSStringFromSelector(action)) // accept:
```

- <code><font color=red><b>@objcMembers</b></font></code> 会把推断扩展到符合条件的成员。只需公开一个入口时，单独写 <font color=red><b>@objc</b></font> 更清楚。<code><font color=red><b>@nonobjc</b></font></code> 可阻止特定成员暴露给 [**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html)。
- <code><font color=red><b>@NSManaged</b></font></code> 表示实现由运行时提供，常见于 [**Core Data**](https://developer.apple.com/documentation/coredata) 管理对象。<code><font color=red><b>@NSCopying</b></font></code> 让适用的类存储属性在赋值时复制传入对象，类似 [**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的 `copy` 属性语义。
- <code><font color=red><b>@convention</b></font>(c)</code> 使用 C 函数指针约定，不能带捕获上下文。<code><font color=red><b>@convention</b></font>(block)</code> 对应 [**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) Block，<code><font color=red><b>@convention</b></font>(swift)</code> 使用原生函数约定。函数参数长得相似，底层调用约定仍可能不同。

[Objective-C 互操作](#OC互操作) · [代理与隔离边界](#代理协议) · [返回 @ 分类表](#标记分类)

#### 1.11.7、<span id="attr-ib">界面文件中的连接与设计属性</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 标记 | 阅读旧界面代码时看哪里 |
| --- | --- |
| <font color=red><b>@IBOutlet</b></font> / <font color=red><b>@IBAction</b></font> | 前者连对象，例如标签属性。后者连动作，例如按钮点击后调用的方法 |
| <font color=red><b>@IBSegueAction</b></font> | 在 Storyboard 转场时参与创建目标控制器，可在构造时传入依赖 |
| <font color=red><b>@IBDesignable</b></font> / <font color=red><b>@IBInspectable</b></font> | 设计期视图预览和属性面板。实际预览能力取决于编辑器版本 |
| <font color=red><b>@GKInspectable</b></font> | 向 [**GameplayKit**](https://developer.apple.com/documentation/gameplaykit) 相关编辑器暴露属性 |

[返回 @ 分类表](#标记分类)

#### 1.11.8、<span id="attr-async">任务上下文、隔离和旧接口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>@TaskLocal</b></font></code> 让调用链在一段作用域内共享上下文。这里的请求号只在 `withValue` 包住的范围内生效，返回后恢复外层值。

```swift
enum Trace {

    @TaskLocal static var requestID = "未分配"
}

Trace.$requestID.withValue("A") {
    print(Trace.requestID) // A
}
print(Trace.requestID)     // 未分配
```

- <code><font color=red><b>@globalActor</b></font></code> 声明一个由 `shared` 实例提供的全局隔离域。把 <code><font color=red><b>@MainActor</b></font></code> 写在类型上是在使用已有的全局隔离域。
- <code><font color=red><b>@isolated</b></font>(<font color=red><b>any</b></font>)</code> 让函数值携带动态隔离信息。调用者不能假定它属于自己当前的隔离域。
- <code><font color=red><b>@preconcurrency</b></font></code> 用于并发迁移。例如在导入旧模块时调整部分诊断强度。底层数据仍然需要同步，编译器少报一条诊断不代表共享写入变安全。

[<font color=red><b>MainActor</b></font>](#MainActor) · [返回 @ 分类表](#标记分类)

#### 1.11.9、<span id="attr-macro">宏、包装器与结果构建器</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

看同样写在类型上方的两个标记。<code><font color=red><b>@propertyWrapper</b></font></code> 让一个类型可用作包装器，而 [<font color=red><b>@Observable</b></font>](<https://developer.apple.com/documentation/observation/observable()>) 是附着宏，能为类型生成观察所需的代码。<code><font color=red><b>@Model</b></font></code> 则为 [**SwiftData**](https://developer.apple.com/documentation/swiftdata) 模型生成持久化相关能力。

| 读到的声明 | 它做了什么 |
| --- | --- |
| <font color=red><b>@attached</b></font> / <font color=red><b>@freestanding</b></font> | 声明宏角色。前者依附在声明上，后者可以作为独立表达式或声明展开 |
| <font color=red><b>@resultBuilder</b></font> | 指定如何把一组语句的结果组合起来。遇到分支还需要相应的构建方法 |
| <font color=red><b>@testable</b></font> <font color=red><b>import</b></font> | 导入启用了测试支持的模块，让内部声明可被测试模块访问，仍遵守 <font color=red><b>private</b></font> 边界 |
| <font color=red><b>@Test</b></font> / <font color=red><b>@Suite</b></font> | [**Swift Testing**](https://developer.apple.com/documentation/testing) 用宏描述测试函数与套件 |

下面只实现 `buildBlock`，用它把两条字符串表达式合成一行。

```swift
@resultBuilder
enum LineBuilder {

    static func buildBlock(_ parts: String...) -> String {
        return parts.joined(separator: " / ")
    }
}

func line(@LineBuilder content: () -> String) -> String {
    return content()
}

let text = line {
    "甲"
    "乙"
}
print(text) // 甲 / 乙
```

[属性包装器](#属性包装器) · [joined](#joined) · [返回 @ 分类表](#标记分类)

#### 1.11.10、<span id="attr-dynamic">动态成员与可调用实例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code><font color=red><b>@dynamicMemberLookup</b></font></code> 允许编译器把未直接解析到的成员交给 <code><font color=red><b>subscript</b></font>(dynamicMember:)</code>。字符串版本写错名字也可能通过编译，适合字段本来就不固定的场景。

```swift
@dynamicMemberLookup
struct Fields {

    let data: [String: String]

    subscript(dynamicMember key: String) -> String? {
        return data[key]
    }
}

let fields = Fields(data: ["city": "成都"])
print(fields.city ?? "未知") // 读取 data["city"]
print(fields.ctiy ?? "未知") // 拼错也能编译，这里得到“未知”
```

<code><font color=red><b>@dynamicCallable</b></font></code> 把调用语法交给 `dynamicallyCall`。如果参数和返回类型本来就明确，直接声明 `callAsFunction` 即可获得 `instance(...)` 写法。

[返回 @ 分类表](#标记分类)

#### 1.11.11、<span id="attr-library">发布库时的承诺</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- <code><font color=red><b>@backDeployed</b></font></code> 允许符合条件的函数在指定旧平台上使用随客户端发出的实现。函数用到的新系统能力仍需自己处理可用性。
- <code><font color=red><b>@retroactive</b></font></code> 显式承认给外部类型添加外部协议遵循的风险。上游以后也加上该遵循时，冲突依然存在。
- 支持 [SE-0497](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0497-definition-visibility.md) 的工具链用 <code><font color=red><b>@export</b></font>(interface)</code> 提供可调用符号，用 <code><font color=red><b>@export</b></font>(implementation)</code> 提供实现供客户端生成代码。它们控制编译器如何获得定义，源码访问权限另由 <font color=red><b>public</b></font> 等修饰符决定。
- 名称以下划线开头的编译器内部属性可能发生变化，不宜依赖它们设计公开接口。

[内联](#内联) · [返回 @ 分类表](#标记分类)

### 1.12、<span id="网络请求">网络与 JSON：请求、校验、解码分开</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.12.1、<span id="URLSession">URLSession：先检查 HTTP，再解码业务</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import Foundation

struct Post: Decodable,
             Sendable {
    let id: Int
    let title: String
}

enum APIError: Error {
    case invalidResponse
    case httpStatus(Int)
}

func fetchPost(from url: URL) async throws -> Post {
    var request = URLRequest(url: url)       // URLSession 接收 URL / URLRequest，不接收 String。
    request.httpMethod = "GET"
    request.timeoutInterval = 15            // 请求超时策略，不等于整个业务的硬截止时间。

    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse else {
        throw APIError.invalidResponse
    }
    guard (200..<300).contains(http.statusCode) else {
        throw APIError.httpStatus(http.statusCode) // HTTP 失败不一定是传输错误。
    }
    return try JSONDecoder().decode(Post.self,
                                    from: data)
}
```

异步 API 返回结果，无需 `resume()`；completion 形式的 `dataTask` 需启动任务。分别处理传输失败、HTTP 状态失败、业务失败和解码失败；认证信息由安全凭据层注入，不在示例或日志中写真实密钥。

[面试题 2.38 · HTTP 状态](#FAQ-网络) · [从传输到模型](#网络库) · [网络分层（7）](#网络分层)

#### 1.12.2、<span id="上传下载">POST、下载与上传</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```swift
import Foundation

struct CreatePost: Encodable {

    let title: String
}

func makeCreateRequest(
    url: URL,
    title: String
) throws -> URLRequest {
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json",
                     forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(CreatePost(title: title))
    return request
}
```

下载 API 通常返回临时文件 URL，需按其生命周期要求移动到目标位置；completion 下载回调结束前应处理临时文件。上传使用 `uploadTask(with:from:)` / <code>upload(<font color=red><b>for</b></font>:from:)</code> 等明确提供数据或文件的入口，不套用 dataTask 的签名。

长后台传输使用适合的后台 URLSession 配置与系统回调恢复流程；普通 <font color=red><b>Task</b></font> 或后台队列不授予 App 常驻后台权限。

#### 1.12.3、<span id="Codable">Codable：按模型编解码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<code>Codable = Encodable &amp; <font color=red><b>Decodable</b></font></code>。只读响应用 <code><font color=red><b>Decodable</b></font></code>，只发请求用 `Encodable`；需要双向转换再用组合协议。

```swift
import Foundation

struct Article: Decodable {

    let identifier: Int
    let title: String
    let subtitle: String?

    enum CodingKeys: String,
                     CodingKey {
        case identifier = "id"       // 服务端键与本地属性名映射。
        case title
        case subtitle
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        identifier = try container.decode(Int.self,
                                          forKey: .identifier)
        title = try container.decode(String.self,
                                     forKey: .title)
        subtitle = try container.decodeIfPresent(String.self,
                                                 forKey: .subtitle)
        // decodeIfPresent 接受缺失或 null；类型不匹配仍抛错。
    }
}

let data = Data(#"{"id":1,"title":"Swift"}"#.utf8)
let article = try JSONDecoder().decode(Article.self,
                                       from: data)
print(article.title)                 // Swift
print(article.subtitle as Any)       // nil
```

自动合成解码器不会把普通存储属性的默认值一概当作缺字段兜底。需要默认值时在自定义解码中写明；日期、snake_case 和数字字符串按服务端契约显式配置，不用 <code><font color=red><b>try</b></font>?</code> 把协议错误全部吞成空值。

[面试题 2.39 · 字段缺失](#FAQ-解码) · [从传输到模型](#网络库) · [可选值](#可选值)

#### 1.12.4、<span id="网络库">从传输到模型，怎样定位失败的位置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 收到的现象 | 先看哪个原生接口 | 处理方式 |
| --- | --- | --- |
| 无网络、超时或取消 | `URLSession` 抛出的错误 | 区分取消和传输故障。重试前确认操作可安全重复 |
| 收到 401 或 500 | `HTTPURLResponse.statusCode` | 先处理 HTTP 状态，按接口约定解析错误体 |
| 收到 200，但响应体表示失败 | <code><font color=red><b>Decodable</b></font></code> 定义的业务状态 | 按业务协议处理，不能只看 HTTP 成功 |
| 收到 204 | `HTTPURLResponse` 与响应契约 | 接口约定无正文时直接成功，跳过模型解码 |
| 字段类型变化或层级不符 | `DecodingError` 的上下文与 `codingPath` | 定位出错的字段路径，区分缺失、空值和类型不匹配 |

例如 `{"id":"1"}` 中的 `id` 是字符串。若模型要求整数，`decodeIfPresent` 也会抛出类型错误。只有明确允许这两种表示时，才在解码入口分别处理它们。

[URLSession](#URLSession) · [Codable](#Codable)

### 1.13、<span id="基础设施">基础设施：网络分层、数据结构与锁</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

#### 1.13.1、<span id="网络分层">网络分层（7）：定位故障所在范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| OSI 层 | 职责 | 常见对象 |
| --- | --- | --- |
| 应用层 | 应用通信语义 | HTTP、DNS、SMTP |
| 表示层 | 编码、序列化、加解密等表示问题 | 教学分层职责，不强行映射某个独立进程 |
| 会话层 | 会话建立与管理 | 教学分层职责 |
| 传输层 | 端到端传输 | TCP、UDP |
| 网络层 | 寻址与路由 | IP |
| 数据链路层 | 链路内帧传递 | Ethernet、Wi-Fi 链路 |
| 物理层 | 信号传输 | 电、光、无线信号 |

TCP/IP 常合并为应用、传输、网际、链路四层；OSI 是参考模型，不要求真实协议严格一层一个。HTTPS 包含 HTTP 与 TLS；HTTP/3 基于 QUIC / UDP，不能概括成所有 HTTP 都走 TCP。

排查按“域名解析 → 建连 → TLS → HTTP 状态 → 业务响应 → 解码”逐步定位，避免把所有失败都记录成“网络错误”。

[面试题 2.42 · 传输协议](#FAQ-网络分层) · [URLSession](#URLSession)

#### 1.13.2、<span id="数据结构">数据结构（13）：按访问方式选</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 结构 | 核心特征 | 常见用途与边界 |
| --- | --- | --- |
| 数组 | 有序、按索引访问快 | 中部插删通常需移动元素 |
| 栈 | 后进先出 | 回退、解析；数组 append / popLast 可模拟 |
| 队列 | 先进先出 | 调度；高频出队使用合适的环形缓冲 / 双端队列 |
| 单向链表 | 每节点指向 next | 已知前驱时插删快；查找位置仍需遍历 |
| 双向链表 | 同时保存前后链接 | 已知节点便于拆接；强引用方向需避免 ARC 环 |
| 哈希表 | 按键映射 | Dictionary / Set；平均访问快，非无条件最坏 O(1) |
| 二叉搜索树 | 有序查找 | 未平衡时可退化 |
| AVL / 红黑树 | 维护平衡的搜索树 | 有序集合与映射 |
| 堆结构 | 维持最大 / 最小元素在顶端 | 优先队列；与堆内存不是同一概念 |
| B 树 / B+ 树 | 多路搜索 | 外部存储与索引 |
| Trie | 按前缀组织 | 前缀查询 |
| 后缀树 | 组织字符串后缀 | 子串匹配；不是 Trie 的中文名称 |
| 图 | 顶点与边 | 依赖、路由、关系网络 |

链表头节点可以直接保存数据；哨兵节点是可选设计。单向、双向链表都可有意构成环。快慢指针可检测链表环，比较节点身份，不比较节点内容。

[面试题 2.41 · 链表与数组](#FAQ-数据结构)

#### 1.13.3、<span id="锁">锁（6）：保护完整临界区</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 机制 | 行为 | 注意点 |
| --- | --- | --- |
| 互斥锁 | 同时只允许一个持有者进入 | 检查与修改一起保护，所有读写入口一致 |
| 自旋 | 忙等，不停重试 | 耗 CPU，业务层不自行写自旋等待 |
| 读写锁 | 多读互斥写 | 写入公平性、饥饿与实际负载需评估 |
| 条件变量 | 配合互斥锁等待条件 | 唤醒后用循环重查条件 |
| 信号量 | 按计数控制资源许可 | 不是对象隔离，禁止阻塞等待 <font color=red><b>async</b></font> 结果 |
| GCD barrier | 自建并发队列上隔开前后工作 | 不对全局并发队列提供同样的独占保证 |

```swift
import Foundation

final class LockedCounter: @unchecked Sendable {

    private let mutex = NSLock()
    private var value = 0

    func increment() -> Int { // 同步接口，整个读改写都被同一把锁保护。
        mutex.lock()
        defer {
            mutex.unlock()
        }
        value += 1
        return value
    }

    func snapshot() -> Int {  // 读也加锁，不能只锁 setter。
        mutex.lock()
        defer {
            mutex.unlock()
        }
        return value
    }
}
```

这里的 <font color=red><b>@unchecked</b></font> <font color=red><b>Sendable</b></font> 承诺依赖私有状态的全部入口都加锁。临界区保持短小，不调用未知外部回调，不在持锁期间跨 <code><font color=red><b>await</b></font></code>。普通互斥锁不递归，同线程重入也可能死锁。

[面试题 2.30 · 隔离与锁](#FAQ-锁) · [<font color=red><b>Sendable</b></font>](#Sendable) · [<font color=red><b>Actor</b></font>、类与锁的选型](#Actor选型) · [返回 @ 分类表](#标记分类)

### 1.14、<span id="计时">计时：唤醒刷新，不充当时间真值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[面试题 2.40 · 精度与后台执行](#FAQ-计时) · [面试题 2.43 · 离屏渲染](#faq-offscreen)

#### 1.14.1、<span id="计时内核">四种原生计时机制</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 内核 | 调度方式 | 适合场景 |
| --- | --- | --- |
| [**Timer / NSTimer**](https://developer.apple.com/documentation/foundation/timer) | RunLoop + Mode | 低频 UI 更新、轮播 |
| [**DispatchSourceTimer**](https://developer.apple.com/documentation/dispatch/dispatchsourcetimer) | 指定 Dispatch Queue | 工作队列心跳、维护 |
| [**CADisplayLink**](https://developer.apple.com/documentation/quartzcore/cadisplaylink) | RunLoop，配合屏幕刷新 | 逐帧视觉更新 |
| [**CFRunLoopTimer**](https://developer.apple.com/documentation/corefoundation/cfrunlooptimer) | 底层 RunLoop 接口 | C / CF 互操作、特殊 Mode |

Timer 不是实时机制。RunLoop 忙或 Mode 不匹配会延迟；重复 Timer 错过多个周期通常只补一次通知。需要滚动期间继续处理时评估 `.common`，并设置合理 `tolerance` 节省唤醒。

GCD Timer 不依赖 RunLoop，但队列阻塞同样延迟；`deadline` 与 `wallDeadline` 分别面向单调时间和墙上时间语义，`leeway` 提供调度余量。正确配平激活、挂起、恢复和取消。

DisplayLink 首选帧率是请求，实际受设备和系统策略影响；根据 `timestamp` / `targetTimestamp` 或单调时钟计算进度，不按帧次数累加。CFRunLoopTimer 与 Timer 可桥接，不天然更精确。

[面试题 2.43 · 离屏渲染](#faq-offscreen) · [列表复用与停止时机](#timer-lifecycle)

#### 1.14.2、<span id="计时示例">低频刷新与异步等待</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

倒计时只保存截止时刻。回调晚到时，用当前时刻重新计算剩余时长，避免每次减一造成累计误差。

```swift
import Foundation

@MainActor
final class Countdown {

    private var timer: Timer?
    private let endAt: Date

    init(endAt: Date) {
        self.endAt = endAt
    }

    func start() {
        stop()
        let deadline = endAt
        let timer = Timer(timeInterval: 1,
                          repeats: true) { timer in
            let remaining = max(0,
                                deadline.timeIntervalSinceNow) // 每次从截止时间重算。
            print(remaining)
            if remaining == 0 {
                timer.invalidate()
            }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer,
                         forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate() // 业务退出时主动停止，别只把引用设空。
        timer = nil
    }
}
```

绝对业务截止时间使用 `Date`，需考虑系统时间调整或服务端时钟校准；测量实际经过时间使用单调时钟。App 返回前台后重算，不靠补 tick 恢复倒计时。

一次等待使用 <code><font color=red><b>Task</b></font>.sleep</code> 或 `DispatchQueue.asyncAfter`；它们不是完整重复计时器管理方案。App 被挂起后，普通计时器不能保证继续每秒回调；后台任务与后台传输受系统资格和调度策略限制。

[列表复用与停止时机](#timer-lifecycle)

#### 1.14.3、<span id="timer-lifecycle">列表复用与停止时机</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

列表里的每一行保存自己的截止时刻和稳定标识，页面可用一个 `Timer` 刷新可见行。列表重排后按标识找回数据，避免旧回调更新复用后的单元格。页面不再需要刷新时调用 `stop()`。运行循环仍可能持有活动计时器，只清空属性不足以停止回调。

[四种原生计时机制](#计时内核) · [低频刷新与异步等待](#计时示例)

## 二、<span id="FAQ"><font color=red>F</font><font color=green>A</font><font color=blue>Q</font>（面试）</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

每道题先给短答，再拆解容易答错的地方。题末能回到对应示例。

[泛型与协议](#FAQ-泛型) · [内存与闭包](#FAQ-ARC) · [集合](#FAQ-map) · [并发](#FAQ-Task) · [<font color=red><b>Combine</b></font>](#FAQ-Combine) · [网络](#FAQ-网络) · [离屏渲染](#faq-offscreen) · [内存管理与 OOM](#faq-oom)

[返回前言](#前言)

### 2.1、<span id="FAQ-泛型">泛型解决什么问题？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　泛型就是类型参数化。例如 `echo<T>` 接收一个 `T` 并返回同一个类型。编译器据此检查输入和输出的关系，一份实现就能适用于多种类型。

**理解**　比如交换两个值，不管是 `Int` 还是 `String`，动作都一样。泛型相当于先写一个“类型占位符”，编译器在使用时知道它最终是什么，所以输入、输出之间的类型关系还在。泛型约束则是在说：“这个类型虽然没定，但它至少得会比较、会打印，或者遵守某个协议。”

**追问 · 为什么不用 <font color=red><b>Any</b></font>？**

**回答**　<font color=red><b>Any</b></font> 只是一个什么都能装的箱子，拿出来时通常还得自己判断和转换类型；泛型从编译阶段就知道类型关系，写错了能更早发现。

[返回泛型](#类型参数化) · [返回面试索引](#FAQ)

### 2.2、<span id="FAQ-协议">协议有什么用？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　协议就是一份“能力合同”。我不关心你具体是哪一个类或结构体，只要你把合同里的能力实现了，我就能按这份合同使用你。

**理解**　例如支付页面只依赖“能发起支付”的协议，真实环境接支付宝，测试环境接一个假服务，页面都不用改。协议负责规定“必须会什么”，具体类型负责决定“到底怎么做”。

**追问 · 协议里的 <font color=red><b>get</b></font> <font color=red><b>set</b></font> 是存储属性吗？**

**回答**　不是。它只要求这个值能读、能写，至于实现方用存储属性还是计算属性来完成，协议不管，也不会替它分配内存。

[返回协议](#协议) · [返回面试索引](#FAQ)

### 2.3、<span id="FAQ-some-any"><font color=red><b>some</b></font>、<font color=red><b>any</b></font> 与泛型怎样区分？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　泛型和 <font color=red><b>some</b></font> 都会保留具体类型关系；<font color=red><b>any</b></font> 更像把不同实现装进同一种协议盒子里。参数位置的 <font color=red><b>some</b></font> 可以看成没起名字的泛型，返回值的 <font color=red><b>some</b></font> 则是“我不告诉你具体类型，但我每次返回的底层类型是固定的”。

**理解**　泛型像“这次订单里的商品类型先定成 `T`，后面都按同一个 `T` 走”；<font color=red><b>some</b></font> 像“具体型号我藏起来，但其实一直是同一款”；<font color=red><b>any</b></font> 像“只要是充电设备都能放进这个箱子”，箱子里的真实型号可以不同。

**追问 · <font color=red><b>any</b></font> 一定会在堆上分配吗？**

**回答**　不一定。它怎么存跟值的大小、协议约束和编译器优化有关，不能只看到 <font color=red><b>any</b></font> 就断定一定有堆分配。

[返回 <font color=red><b>some</b></font>、<font color=red><b>any</b></font> 与泛型](#some-any) · [返回面试索引](#FAQ)

### 2.4、<span id="FAQ-关联类型"><font color=red><b>associatedtype</b></font> 和枚举关联值有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<font color=red><b>associatedtype</b></font> 占的是“类型的位置”，枚举关联值装的是“这一次的实际数据”。一个是在定义规则，一个是在保存值。

**理解**　协议说“我的元素类型先叫 `Element`，谁遵守我，谁来决定它到底是 `String` 还是 `Int`”，这就是 <font color=red><b>associatedtype</b></font>。枚举的 `.success(data)` 里那个 `data`，则是某一次成功结果真正带回来的数据。

[返回 <font color=red><b>associatedtype</b></font>](#关联类型) · [返回面试索引](#FAQ)

### 2.5、<span id="FAQ-协议派发">协议扩展的方法会被具体实现替换吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　要看这个方法有没有写进协议要求。写进协议的，具体类型可以提供自己的实现；只写在协议扩展里的同名方法，通过协议类型调用时，不会得到同样的动态替换效果。

**看输出**　把 `Report` 当作 <code><font color=red><b>any</b></font> Describable</code> 调用。`summary()` 是协议要求，打印“报告”。`hint()` 只在扩展里声明，打印“扩展工具”。用具体类型直接调用 `hint()` 才打印“具体工具”。

[返回协议扩展、组合与条件遵循](#协议扩展) · [返回面试索引](#FAQ)

### 2.6、<span id="FAQ-值类型">结构体与类的核心区别是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　结构体主要是值语义，赋值时得到一份新的外层值；类主要是引用语义，赋值时只是多了一个引用，大家仍指向同一个对象。只关心“内容是什么”时优先考虑结构体，需要“这是同一个对象”或共享生命周期时用类。

**理解**　结构体像复制一张表格，副本改了通常不影响原表；类像把同一间房子的钥匙又配了一把，两把钥匙打开的还是同一间房。

**追问 · 结构体里面放了一个 <font color=red><b>class</b></font> 呢？**

**回答**　复制结构体时，外层结构体还是两份，但里面保存的对象引用会被复制，所以两个结构体里的那个属性仍可能指向同一个对象。

[返回结构体、类与枚举](#值与引用) · [返回面试索引](#FAQ)

### 2.7、<span id="FAQ-内存">结构体一定在栈上吗？size 与 stride 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　结构体不等于一定放栈上，类也不等于一句话就能概括成只放堆上，具体位置要看编译器、是否逃逸和使用上下文。`size` 是这个值本身占到哪里，`stride` 是数组里下一个同类值从哪里开始，`alignment` 是它要求按多少字节对齐。

**看布局**　若 `Packet` 的 `size` 为 5，`alignment` 为 4，从偏移 0 开始的元素会占用前 5 字节。下一个合法起点是偏移 8，中间的 3 个字节是尾部填充。所以遍历连续存储时看 `stride`。

[返回字节对齐](#字节对齐) · [返回面试索引](#FAQ)

### 2.8、<span id="FAQ-COW">COW 就是深拷贝和线程安全吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　都不是。COW 是“只读时先共用，谁要改谁再复制”，目的是少做没必要的拷贝，同时保持值语义；它不会自动把内部引用对象深拷贝，也不会自动解决并发安全。

**理解**　两个人先共看同一份文件，谁都不改就不用复印；其中一个人要写字时，系统再给他复印一份。这叫写时复制。但文件里如果还夹着同一个对象的引用，那个对象仍可能共享；两条线程同时改同一份变量，也还是要自己做隔离或同步。

[返回 Copy-on-Write](#COW) · [返回面试索引](#FAQ)

### 2.9、<span id="FAQ-ARC">闭包为什么会形成循环引用？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　当对象强持有一个闭包，而闭包里又强引用这个对象时，两边互相拽住，引用计数都降不到零，就形成循环引用。解决方法要看真实持有关系，可以弱捕获，也可以在任务结束后清掉闭包或取消订阅。

**理解**　就像甲抓着乙，乙又抓着甲，外面的人都走了，他俩还是不松手。重点不是“见到闭包就写 <font color=red><b>weak</b></font>”，而是先画清楚谁持有谁。

**追问 · <font color=red><b>weak</b></font> 和 <font color=red><b>unowned</b></font> 怎么选？**

**回答**　对象可能先释放，就用 <font color=red><b>weak</b></font>，它释放后会变成 <font color=red><b>nil</b></font>；只有能保证每次访问时对象一定还活着，才考虑 <font color=red><b>unowned</b></font>，否则会出问题。

[返回 ARC](#ARC) · [继续看内存峰值](#faq-oom) · [返回面试索引](#FAQ)

### 2.10、<span id="FAQ-闭包"><font color=red><b>@escaping</b></font> 表示异步吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<font color=red><b>@escaping</b></font> 允许闭包在函数返回后继续存在。它可以马上同步执行，也可以以后执行，至于在哪个线程跑是另一回事。

**理解**　它描述的是“闭包能活多久”，不是“闭包在哪跑”。

**追问 · 多行闭包还能用 `$0` 吗？**

**回答**　可以，匿名参数跟闭包是不是多行没有关系；只是逻辑复杂以后，给参数起名字通常更好读。

[返回逃逸与捕获](#逃逸与捕获) · [返回面试索引](#FAQ)

### 2.11、<span id="FAQ-mutating"><font color=red><b>mutating</b></font> 和 <font color=red><b>inout</b></font> 的区别是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<font color=red><b>mutating</b></font> 是写在值类型的方法上，表示这个方法会改 <code><font color=red><b>self</b></font></code>；<font color=red><b>inout</b></font> 是写在函数参数上，表示函数能改调用方传进来的那个变量。

**理解**　一个是在说“我这个结构体方法会改自己”，另一个是在说“把你的变量临时交给我，我会直接改它”。所以 <font color=red><b>let</b></font> 定义的结构体不能调用 <font color=red><b>mutating</b></font> 方法；<font color=red><b>inout</b></font> 还要遵守独占访问，修改期间不能又从别处同时访问同一份存储。

[返回 <font color=red><b>mutating</b></font> 与 <font color=red><b>inout</b></font>](#mutating-inout) · [返回面试索引](#FAQ)

### 2.12、<span id="FAQ-map">map、compactMap、flatMap 怎样选？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　`map` 是逐个变换；`compactMap` 是逐个变换后顺便删掉 <font color=red><b>nil</b></font>；序列的 `flatMap` 是逐个变换后再摊平一层。只想按条件保留原元素，就用 `filter`。

**看输入和输出**　`[1, 2]` 变成 `["1", "2"]` 用 `map`；`["1", "x"]` 转整数并扔掉失败项用 `compactMap`；`[[1, 2], [3]]` 变成 `[1, 2, 3]` 用 `flatMap`。

**追问 · 空字符串会被 `compactMap` 删掉吗？**

**回答**　不会。空字符串还是一个真实的 `String`，只有转换闭包返回 <font color=red><b>nil</b></font> 的元素才会被删掉。

[返回 map](#map) · [返回面试索引](#FAQ)

### 2.13、<span id="FAQ-joined">joined 一定返回数组吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不一定。`[[Int]]` 调用 `joined()` 通常得到按顺序遍历的扁平视图，`Array(...)` 才把元素收进数组。`[String]` 调用字符串重载时，即使省略分隔符也能得到 `String`，例如 <code><font color=red><b>let</b></font> text: String = ["甲", "乙"].joined()</code> 的结果是 `"甲乙"`。

**追问 · 怎么判断用的是哪种重载？**　看接收者的元素类型、分隔符和结果类型。需要把两页整数传给参数是 `[Int]` 的函数时，显式收集成数组。只做一次遍历时可以直接使用扁平视图。

[返回 joined](#joined) · [返回面试索引](#FAQ)

### 2.14、<span id="FAQ-初始化">指定、便捷和 <font color=red><b>required</b></font> 初始化器怎样配合？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　指定初始化器是真正把本类属性初始化完整的主入口；便捷初始化器只是提供方便写法，最后必须绕回本类的指定初始化器；<font color=red><b>required</b></font> 表示子类也必须保留这条创建能力。

**看调用链**　`Person()` 经由便捷初始化器调用 <code><font color=red><b>self</b></font>.<font color=red><b>init</b></font>(name:)</code>。子类 `Employee` 先为自己的编号赋值，再把姓名交给 <code><font color=red><b>super</b></font>.<font color=red><b>init</b></font>(name:)</code>。如果父类声明了 <font color=red><b>required</b></font>，子类必须实现或继承该入口。

**追问 · 多个指定初始化器最终必须汇入同一个吗？**

**回答**　不用。只要每条初始化路径都正确完成本类属性初始化，并按规则调用父类指定初始化器就可以。

[返回初始化](#初始化) · [返回面试索引](#FAQ)

### 2.15、<span id="FAQ-扩展"><font color=red><b>extension</b></font> 能增加存储属性吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不能给已有类型增加实例存储属性，因为这会改变类型原来的内存布局；但可以增加计算属性、方法、下标和协议遵循。

**理解**　扩展可以给现有房子增加“使用说明”和“操作入口”，但不能凭空在房子的实体结构里再塞一间需要占空间的新房间。计算属性不自己存值，所以可以加。

[返回 <font color=red><b>extension</b></font>](#extension) · [返回面试索引](#FAQ)

### 2.16、<span id="FAQ-包装器">所有 @ 标记都是属性包装器吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　`@` 可以引入多种机制。<font color=red><b>@propertyWrapper</b></font> 定义包装器，<font color=red><b>@MainActor</b></font> 规定隔离，<font color=red><b>@Observable</b></font> 是宏，<font color=red><b>@available</b></font> 管 API 可用性。

**看声明位置**　给闭包参数加 <font color=red><b>@escaping</b></font> 是说明它可以逃逸。给属性加 <font color=red><b>@Published</b></font> 则会合成包装器存储，并提供发布者。

**追问 · `$value` 是什么？**

**回答**　它是属性包装器提供的 `projectedValue`。至于里面放绑定、发布器还是别的能力，要看这个包装器自己怎么定义。

[返回属性包装器](#属性包装器) · [返回 @ 分类表](#标记分类) · [返回面试索引](#FAQ)

### 2.17、<span id="FAQ-单例"><font color=red><b>static</b></font> <font color=red><b>let</b></font> 单例线程安全吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　它只保证这个单例的初始化是一次性的、并发下不会创建出好几份；不保证单例里面的可变属性以后被多线程同时读写时也安全。

**理解**　“店只开一家”是安全的，不等于“店里所有人同时改账本”也是安全的。UI 状态可以放到 <font color=red><b>MainActor</b></font>，跨线程共享的业务状态则需要 <font color=red><b>Actor</b></font>、锁或其它完整同步方案。

[返回单例](#单例) · [返回面试索引](#FAQ)

### 2.18、<span id="FAQ-访问控制"><font color=red><b>public</b></font> 与 <font color=red><b>open</b></font> 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<font color=red><b>public</b></font> 允许模块外使用；<font color=red><b>open</b></font> 在能使用的基础上，还允许模块外继承这个类、重写它的可重写成员。<font color=red><b>open</b></font> 的权限更大。

**理解**　<font color=red><b>public</b></font> 像“外部顾客可以进店买东西”，<font color=red><b>open</b></font> 像“外部的人还能按你的店型开分店、改经营方式”。这里看的是模块边界，不是源码能不能看到。

[返回访问控制](#访问控制) · [返回面试索引](#FAQ)

### 2.19、<span id="FAQ-Task"><font color=red><b>async</b></font>、<font color=red><b>await</b></font>、<font color=red><b>Task</b></font> 都代表后台线程吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　都不等于后台线程。<font color=red><b>async</b></font> 表示函数允许暂停，<font color=red><b>await</b></font> 标出可能暂停的位置，<font color=red><b>Task</b></font> 是一份异步工作的载体；它最终在哪执行，要看 <font color=red><b>Actor</b></font> 隔离和系统调度。

**理解**　异步的重点是“等结果时先让出执行权”，不是“自动换一条后台线程”。例如在 <font color=red><b>MainActor</b></font> 里创建普通 <font color=red><b>Task</b></font>，任务仍可能继承这个隔离环境，在主 <font color=red><b>Actor</b></font> 上执行。

[返回 <font color=red><b>async</b></font> 与 <font color=red><b>await</b></font>](#async-await) · [返回面试索引](#FAQ)

### 2.20、<span id="FAQ-结构化"><font color=red><b>Task</b></font> 创建在另一个 <font color=red><b>Task</b></font> 内，就是结构化子任务吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不是。哪怕把 <font color=red><b>Task</b></font> 写在另一个 <font color=red><b>Task</b></font> 里面，它仍是非结构化任务。真正的结构化子任务通常来自 <font color=red><b>async</b></font> <font color=red><b>let</b></font> 或任务组，它们的生命周期被父作用域管住。

**理解**　代码缩进在里面，不代表生命周期就自动属于外层。结构化并发像“孩子必须在全家离开前回来”；普通 <font color=red><b>Task</b></font> 更像单独派出去的人，句柄谁保存、何时取消、结果谁收，都要业务自己管。

[返回结构化并发](#结构化并发) · [返回面试索引](#FAQ)

### 2.21、<span id="FAQ-取消">cancel 会立即停止任务吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不会。<u>[**Swift**](https://www.swift.org/)</u> 的取消是合作式的：外面发出“请停止”的信号，任务自己或它调用的 API 要检查这个信号并及时退出，不是系统直接把任务强杀。

**理解**　取消像按下停车铃，不是瞬间把车从路上抹掉。如果任务从来不看取消状态，它可能继续跑；已经发出去的请求、已经写入的数据，也不会因为 `cancel()` 自动回滚。

[返回取消与超时](#取消) · [返回面试索引](#FAQ)

### 2.22、<span id="FAQ-Continuation">Continuation 最重要的约束是什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　每条执行路径都必须恢复一次，而且只能恢复一次。漏掉一次，等待方可能永远等下去；恢复两次，会触发错误。它只适合桥接一次性结果，多次回调应该用流。

**追问 · 取消时如何处理？**　若取消处理和正常回调都能恢复等待方，需让它们共用一个受同步保护的完成状态。只有先取得恢复权的一方调用 `resume`，另一方直接退出。取消任务还需按旧 API 的能力显式停止工作。

[返回 Continuation](#Continuation) · [返回面试索引](#FAQ)

### 2.23、<span id="FAQ-Actor"><font color=red><b>Actor</b></font> 比普通 <font color=red><b>class</b></font> 多解决了什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<font color=red><b>Actor</b></font> 给共享可变状态加了一道语言级隔离边界，编译器会帮我检查哪些访问需要跨域等待、哪些值能安全传过去。普通 <font color=red><b>class</b></font> 也能用锁保护，但是否每个入口都锁对了，只能靠开发者自己保证。

**理解**　<font color=red><b>Actor</b></font> 更像“同一个账本一次只让一个人按规则进来处理”，重点是保护账本，不是给账本永久配一条线程。

**追问 · <font color=red><b>Actor</b></font> 是不是一条专属线程？**

**回答**　不是。<font color=red><b>Actor</b></font> 管的是隔离，<font color=red><b>Task</b></font> 管的是一份工作，线程只是系统拿来执行工作的资源，这三个概念不能画等号。

[返回声明、访问与返回快照](#Actor入门) · [返回面试索引](#FAQ)

### 2.24、<span id="FAQ-重入">用了 <font color=red><b>Actor</b></font>，为什么还可能超发名额？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　因为 <font color=red><b>Actor</b></font> 方法在 <font color=red><b>await</b></font> 处实际挂起时会让出隔离域，等待期间别的调用可以进来改状态。所以等待前查到“还有一个名额”，恢复后这个结论可能已经过期。

**理解**　查库存时还有一件，等待网络期间另一个请求买走了最后一件。恢复后若直接扣库存，就会超卖。通常要在恢复后重新检查，并把最终检查和扣减放在同一段没有 <font color=red><b>await</b></font> 的代码里。

**追问 · 这算数据竞争吗？**

**回答**　不一定有两条线程同时读写同一块内存，所以可以没有底层数据竞争；但业务步骤交错后结果错了，这属于逻辑竞态。

[返回可重入](#Actor重入) · [返回面试索引](#FAQ)

### 2.25、<span id="FAQ-去重">把 <font color=red><b>class</b></font> 改成 <font color=red><b>actor</b></font>，就不会重复请求了吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不会。<font color=red><b>Actor</b></font> 只能保证访问隔离，不能自动理解“相同参数的网络请求应该合并”。第一个请求在等待网络时，缓存还没有结果，第二个调用照样可能再发一次。

**理解**　<font color=red><b>Actor</b></font> 只是把进门秩序管好了，不会替你制定“同一桌只下一次单”的业务规则。要去重，应该在发请求前按 key 记录正在执行的 <font color=red><b>Task</b></font>，后来的调用复用它，并处理失败清理、缓存过期和主动失效。

[返回合并请求](#Actor去重) · [返回面试索引](#FAQ)

### 2.26、<span id="FAQ-Sendable"><font color=red><b>Sendable</b></font> 加了锁吗？不写会怎样？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　没有。<font color=red><b>Sendable</b></font> 是一份“这个值可以安全跨并发隔离域传递”的类型承诺，编译器会检查这份承诺是否站得住，但它不会偷偷给对象加锁。

**理解**　它像货物上的“可以安全运输”标签。标签本身不会给箱子加钢板；你得先把里面的东西设计安全，标签才有意义。有些值类型编译器能自动判断，有些场景需要显式声明。

**追问 · <font color=red><b>@unchecked</b></font> <font color=red><b>Sendable</b></font> 能解决报错吗？**

**回答**　它只能让编译器相信我，不能让不安全的代码变安全。只有我已经用锁、不可变设计等方式完整证明安全，只是编译器看不出来时才用。

[返回 <font color=red><b>Sendable</b></font>](#Sendable) · [返回面试索引](#FAQ)

### 2.27、<span id="FAQ-隔离"><font color=red><b>nonisolated</b></font>、<font color=red><b>MainActor</b></font>、<font color=red><b>Sendable</b></font> 各管什么？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<font color=red><b>nonisolated</b></font> 管“这个成员不需要进入所属 <font color=red><b>Actor</b></font>”；<font color=red><b>MainActor</b></font> 管“这段代码和状态归主 <font color=red><b>Actor</b></font> 隔离”；<font color=red><b>Sendable</b></font> 管“这个值能不能安全跨隔离域传递”。三者解决的不是同一个问题。

**对照示例**　下载账本的名称能同步读取，因为它是安全的固定值。页面模型在主 <font color=red><b>Actor</b></font> 上修改。跨域传递的是满足 <font color=red><b>Sendable</b></font> 的进度快照。

[返回 <font color=red><b>nonisolated</b></font>](#nonisolated) · [返回主线程隔离](#MainActor) · [返回面试索引](#FAQ)

### 2.28、<span id="FAQ-Actor-await"><font color=red><b>Actor</b></font> 方法没写 <font color=red><b>async</b></font>，为什么外部还要 <font color=red><b>await</b></font>？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　因为方法体虽然没有主动挂起，但外部调用者要跨进这个 <font color=red><b>Actor</b></font> 的隔离域；如果 <font color=red><b>Actor</b></font> 正在处理别的工作，调用点就可能需要等，所以外部仍要写 <font color=red><b>await</b></font>。

**理解**　屋里的办事流程可能只要一分钟，但你从屋外进去之前仍可能要排队。已经在同一个 <font color=red><b>Actor</b></font> 里面调用自己的同步方法，就不需要再跨这道门。

[返回声明、访问与返回快照](#Actor入门) · [返回面试索引](#FAQ)

### 2.29、<span id="FAQ-Actor边界"><font color=red><b>Actor</b></font> 能继承、保证 FIFO 或自动加速吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　都不能这么保证。<font color=red><b>Actor</b></font> 不走普通类继承，不承诺任务严格按到达顺序执行，也不是性能加速器。它主要解决隔离正确性，可以遵循协议，复用通常靠组合。

**理解**　<font color=red><b>Actor</b></font> 像一个有门禁的办事窗口：门禁能避免大家同时冲进去改同一份资料，但不代表永远严格按你心里的顺序叫号，更不代表办事一定更快。跨 <font color=red><b>Actor</b></font> 太频繁，反而可能有成本。

[返回 <font color=red><b>Actor</b></font>、类与锁的选型](#Actor选型) · [返回面试索引](#FAQ)

### 2.30、<span id="FAQ-锁"><font color=red><b>Actor</b></font> 与锁怎样选择？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　异步业务里的一组共享状态，我会优先评估 <font color=red><b>Actor</b></font>；只是保护一小段同步临界区，或者接口必须保持同步时，可以用锁。两者不是谁绝对高级，要看调用模型。

**理解**　<font color=red><b>Actor</b></font> 适合管理“一整个异步状态对象”，锁适合守住“一小段同步代码”。锁住以后不要跨 <font color=red><b>await</b></font>；<font color=red><b>Actor</b></font> 方法跨过 <font color=red><b>await</b></font> 也会发生重入，所以整个方法并不会自动变成一笔不可插队的事务。

[返回锁（6）](#锁) · [返回面试索引](#FAQ)

### 2.31、<span id="FAQ-流">AsyncStream 与 Continuation 怎样区分？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　Continuation 用来把一次回调桥接成一次异步结果；AsyncStream 用来接一连串事件。一个像“等这一次结果”，一个像“持续订阅消息”。

**理解**　把拍照的一次回调接成异步返回，用 Continuation；持续监听定位、通知或进度，用 AsyncStream。使用流还要考虑什么时候结束、缓冲多少、消费者取消后怎么清理；<code><font color=red><b>yield</b></font></code> 发出一个值，也不代表生产者会自动停下来等慢消费者。

[返回 AsyncStream](#AsyncStream) · [返回面试索引](#FAQ)

### 2.32、<span id="FAQ-Combine"><font color=red><b>Combine</b></font> 的订阅为什么刚建立就没了？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　最常见的原因是没有把 `AnyCancellable` 保存下来。它一释放，订阅就跟着取消，所以看起来像刚订阅就没反应了。

**理解**　`sink` 返回的 `AnyCancellable` 就像订阅凭证，凭证被扔掉，相当于退订。应该把它存在明确的拥有者里，业务结束时再取消；同时还要检查订阅闭包有没有反过来强持有这个拥有者，形成循环引用。

[返回 <font color=red><b>Combine</b></font> 专题](#Combine) · [返回面试索引](#FAQ)

### 2.33、<span id="FAQ-调度">subscribe(on:) 与 receive(on:) 有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　`subscribe(on:)` 主要影响上游从哪里开始订阅、发起请求和取消；`receive(on:)` 影响它后面的下游从哪里接收值和完成事件。它们作用的方向不一样。

**理解**　如果耗时计算写在 `receive(on:)` 前面，把 `receive` 放到主队列并不会把前面的计算自动搬到别处；而调度到主队列，也不等于声明了 <font color=red><b>MainActor</b></font> 的类型隔离契约。

[返回操作符与调度](#Combine操作符) · [返回面试索引](#FAQ)

### 2.34、<span id="FAQ-Published"><font color=red><b>@Published</b></font> 发出新值时，属性已经改了吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不一定。<font color=red><b>@Published</b></font> 会在属性真正写入前发出新值，所以订阅闭包拿到的参数已经是新值，但此时重新读取原属性，仍可能读到旧值。

**理解**　把属性从 3 改成 10 时，同步接收闭包的参数已经是 10，此时再读属性却可能仍是 3。若先切到另一个调度器，回调执行时属性甚至可能已经变成下一个值。按事件处理时使用回调参数。

[返回 <font color=red><b>@Published</b></font> 与属性写入顺序](#Published) · [返回面试索引](#FAQ)

### 2.35、<span id="FAQ-搜索流"><font color=red><b>Combine</b></font> 搜索怎样避免旧结果覆盖新结果？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　把每个输入变成一个发布者，用 `switchToLatest()` 切换到最新订阅。先防抖再切换，会留出旧结果返回的窗口。要求输入一变就停掉旧搜索时，先切换，把延迟放进新发布者内部。空串也参与切换，失败在单次请求内处理。

**追问 · A → B → A 怎样区分两次 A？**　给每次请求分配不同序号，在写入页面状态前核对当前序号。只比关键词会把第一次 A 的迟到结果当成最后一次。取消也无法撤回服务端已执行的动作。

[返回搜索实战](#Combine搜索) · [返回面试索引](#FAQ)

### 2.36、<span id="FAQ-可用性"><font color=red><b>@available</b></font> 与条件编译有什么区别？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　<code><font color=red><b>@available</b></font></code> 是声明这个 API 需要什么系统版本；<code><font color=red><b>#available</b></font></code> 和 <code><font color=red><b>#unavailable</b></font></code> 是 App 运行时根据系统版本走不同分支；<code><font color=red><b>#if</b></font></code> 是编译阶段就决定这段代码要不要参与编译。

**理解**　一个是在 API 门口贴“最低版本”，一个是在运行时查“这台设备能不能走这条路”，一个是在打包前就决定“这段代码根本放不放进去”。所以运行时版本判断救不了旧编译器不认识的新语法。

[返回 <font color=red><b>@available</b></font> 声明要求](#可用性) · [返回面试索引](#FAQ)

### 2.37、<span id="FAQ-内联"><font color=red><b>@inlinable</b></font> 会强制内联吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不会。<font color=red><b>@inlinable</b></font> 只是把函数实现暴露给客户端编译器，让它有机会做跨模块优化，最后内不内联仍由优化器决定。

**追问 · 对库演进有什么影响？**　<code><font color=red><b>@usableFromInline</b></font></code> 让符合条件的内部声明成为 ABI 的一部分。<code><font color=red><b>@frozen</b></font></code> 承诺公开结构体的布局或枚举成员集合保持稳定。这些承诺都会限制库后续可以做的修改。

[返回内联](#内联) · [返回面试索引](#FAQ)

### 2.38、<span id="FAQ-网络">URLSession 没报错，就代表 HTTP 成功吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不代表。`URLSession` 没有传输错误，只能说明没有报告传输层失败；服务器返回 `404`、`500` 时，网络层照样可能没有 `error`。还要继续检查 `HTTPURLResponse` 和状态码。

**理解**　快递员把包裹送到了，不代表包裹里的业务结果一定正确。工程里最好把取消错误、传输错误、HTTP 状态错误、业务错误和解码错误分开，不然最后只剩一句“请求失败”，很难排查。

[返回 URLSession](#URLSession) · [返回面试索引](#FAQ)

### 2.39、<span id="FAQ-解码">模型有默认值，JSON 缺字段就一定能解码吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不一定。属性写了默认值，不代表自动合成的 <font color=red><b>Decodable</b></font> 会在字段缺失时统一使用它。需要稳定兜底，就要明确写自己的解码策略。

**理解**　模型里的 <code><font color=red><b>var</b></font> name = ""</code> 只是 <u>[**Swift**](https://www.swift.org/)</u> 初始化时的默认值，JSON 解码有自己的一套规则。`decodeIfPresent` 可以接受字段不存在或值为 `null`，但如果服务端把本该是整数的字段传成了对象，类型不对仍然会报错。

[返回 Codable](#Codable) · [返回面试索引](#FAQ)

### 2.40、<span id="FAQ-计时">哪个 Timer 最精确，能在后台一直跑吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　没有一种普通 Timer 能保证硬实时，也不能保证 App 被系统挂起后还每秒回调。选择重点不是单纯比谁“最准”，而是看它跟屏幕刷新、RunLoop 还是工作队列配合。

**理解**　做动画跟屏幕帧走，用 `CADisplayLink`；工作队列定时任务可以看 `DispatchSourceTimer`；普通 UI 计时可以用 RunLoop Timer。真正的倒计时不要把 tick 次数当真相，而要保存截止时间，App 回到前台后重新计算还剩多少。

[返回计时](#计时) · [继续看离屏渲染](#faq-offscreen) · [返回面试索引](#FAQ)

### 2.41、<span id="FAQ-数据结构">链表插删一定比数组快吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不一定。链表插删快的前提是我已经拿到了目标节点或前驱；如果还要从头找位置，查找本身仍可能是线性的。数组虽然中间搬移有成本，但连续内存和随机访问通常更友好。

**理解**　链表像一列用绳子串起来的人：你已经站在目标旁边，插一个人很方便；但如果先要从队头数到第十万个人，照样慢。数组还享有更好的内存局部性，所以不能只背复杂度表，要按真实访问方式选。

[返回数据结构（13）](#数据结构) · [返回面试索引](#FAQ)

### 2.42、<span id="FAQ-网络分层">HTTP 一定基于 TCP 吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　不一定。HTTP/1.1 和 HTTP/2 常见于 TCP 之上，HTTP/3 使用的是基于 UDP 的 QUIC。HTTP 规定的是请求、响应这些应用层语义，不应该和某一种传输协议绑死。

**理解**　HTTP 像货物交接规则，TCP 或 QUIC 像运输方式。规则可以延续，但底下的运输工具能换。OSI 更像帮助理解网络职责的参考模型，真实协议实现不一定严格一层只对应一个东西。

[返回网络分层（7）](#网络分层) · [返回面试索引](#FAQ)

### 2.43、<span id="faq-offscreen">圆角卡片滚动卡顿，一定是离屏渲染吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　在 [**Core Animation**](https://developer.apple.com/documentation/quartzcore) 合成图层时，如果 GPU 得先把一组图层画进中间纹理，再把结果合成到目标画面，就多了一次离屏绘制。额外的像素读写可能让这一帧赶不上显示时机。单看 `cornerRadius` 无法判定是否离屏，检测到离屏也要看它是否拖慢了这一帧。

**为什么同一张卡片的阴影和圆角容易冲突？**

假设卡片里有一张填满边界的照片。圆角需要裁掉边界外的照片，阴影却要画到边界外。把两件事交给同一层，打开裁剪就可能把阴影一起切掉。把照片放在内层，外层专门投影，两个要求就能同时满足。

| 图层效果 | 渲染器可能多做的事 | 可以改变什么 |
| --- | --- | --- |
| 动态阴影 | 先合成内容，从透明度分布推导阴影轮廓 | 轮廓已知时提供 [**shadowPath**](https://developer.apple.com/documentation/quartzcore/calayer/shadowpath)。镂空图标要保留真实轮廓，不能直接套矩形 |
| 圆角和蒙版 | 子图层需要一起裁剪时，可能先合成整组内容 | 简单圆角优先用 `cornerRadius`。只画圆角背景且内容不会越界时，可省掉裁剪 |
| 背景模糊 | 先取得背后图像，再做模糊并合成 | 缩小效果区域，减少重复叠加，保留设计必需的效果 |

**示例 · 一张有阴影的圆角照片**

把 `photo` 作为 `card` 的子视图，四边贴齐。布局完成后调用 `styleCard`，尺寸变化时重新计算路径。

```swift
import UIKit

@MainActor
func styleCard(
    _ card: UIView,
    photo: UIImageView
) {
    let radius: CGFloat = 12
    photo.contentMode = .scaleAspectFill
    photo.layer.cornerRadius = radius
    photo.clipsToBounds = true    // 只裁照片，留下圆角内的部分。

    card.clipsToBounds = false    // 外层给阴影留出空间。
    card.layer.shadowOpacity = 0.2
    card.layer.shadowRadius = 6
    let outline = UIBezierPath(roundedRect: card.bounds,
                               cornerRadius: radius)
    card.layer.shadowPath = outline.cgPath
}
```

路径使用图层自身坐标系里的 `bounds`。指定路径只省去推断阴影轮廓的工作，照片裁剪仍要单独评估。若阴影仍被截断，继续检查祖先视图的裁剪范围。

**追问 · 开启光栅化就能更快吗？**　[**shouldRasterize**](https://developer.apple.com/documentation/quartzcore/calayer/shouldrasterize) 会把图层内容先绘成位图。内容稳定、反复移动且位图能复用时才可能划算，需按显示比例设置 `rasterizationScale`。频繁换图会使位图反复重建，还会占用存储空间。把绘图放到后台队列也无法消除 GPU 的合成步骤，CPU 预绘位图和 GPU 离屏合成是两个不同环节。

**怎样证明优化有效？**　在同一台真机上用相同数据滚动同一段列表。用 [**Instruments**](https://developer.apple.com/videos/play/tech-talks/10857/) 的 Animation Hitches 找到延迟帧。若时间耗在应用提交之前，先查主线程布局和图片解码。若耗在渲染阶段，再用 [**Xcode**](https://developer.apple.com/xcode) 的视图调试器查看具体图层的离屏次数和原因。只改阴影路径后重测，对比卡顿时长、离屏次数和视觉效果。

[返回屏幕刷新与 CADisplayLink](#计时内核) · [下一题，图片解码为何引发 OOM](#faq-oom) · [返回原生计时](#计时) · [返回面试题 2.40 · 计时精度](#FAQ-计时) · [返回面试索引](#FAQ)

### 2.44、<span id="faq-oom">内存管理交给 ARC，为什么还会 OOM？怎样定位？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**面试短答**　ARC 根据强引用管理对象生命周期。OOM（Out of Memory）要看进程同时占用了多少内存，以及系统还能提供多少。即使每个对象最终都能释放，同时解码多张大图也可能在释放前就触及进程上限。排查时先确认退出原因，再区分持续增长和瞬时峰值。

**先看谁还在持有对象。**　在 <u>[**Swift**](https://www.swift.org/)</u> 中，页面持有回调，回调又强捕获页面，就会形成环。按所有权关系改用 <font color=red><b>weak</b></font> 捕获，或在任务结束时移除回调。<font color=red><b>unowned</b></font> 要求访问时对象仍然存活。即使页面的 <font color=red><b>deinit</b></font> 已执行，单例缓存仍可能持有全部照片。

**再看进程的内存占用。**　系统衡量的内存足迹（footprint）主要涉及已写入的脏页、压缩内存等。可从文件重新读取的干净页更容易回收。堆对象数量、虚拟地址空间大小、压缩图片的文件大小，都不能直接当作内存足迹。[**内存计量与位图开销**](https://developer.apple.com/videos/play/wwdc2018/416/)

**一个容易忽略的峰值 · 列表里只显示小图，为什么会占几百 MiB？**

以一张 4,000 × 3,000 像素的照片为例。按每像素 4 字节估算，完整解码需要约 45.8 MiB，八张同时存在约 366 MiB，还没计入临时缓冲区。缩小 `UIImageView` 的尺寸不保证解码时只生成小图。

若要等比放进 120 × 90 点的区域，屏幕倍率为 3，目标只需 360 × 270 像素。同样估算，一张约 0.37 MiB。可让 [**Image I/O**](https://developer.apple.com/documentation/imageio/kcgimagesourcethumbnailmaxpixelsize) 从本地文件直接生成缩略图，避免先在应用中保留完整原图再缩放。

```swift
import ImageIO
import Foundation

func thumbnail(
    at fileURL: URL,
    maxPixelSize: Int
) -> CGImage? {
    let input = [kCGImageSourceShouldCache: false] as CFDictionary
    guard maxPixelSize > 0,
          let source = CGImageSourceCreateWithURL(fileURL as CFURL,
                                                  input) else {
        return nil
    }

    let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true, // 按原图方向旋转。
        kCGImageSourceThumbnailMaxPixelSize: maxPixelSize, // 最长边，单位为像素。
        kCGImageSourceShouldCacheImmediately: true         // 在这里解码缩略图。
    ]
    return CGImageSourceCreateThumbnailAtIndex(source,
                                               0,
                                               options as CFDictionary)
}
```

上例传入 `maxPixelSize` 的值为 `360`。函数同步读文件并解码，应在有并发上限的后台队列执行，回到主线程前后注意检查列表项是否已复用。实际位图可用 `bytesPerRow × height` 估算，行对齐、像素格式和解码器的临时分配都会影响峰值。

**追问 · 怎样确认一次闪退与内存有关？**

- 查找 [**Jetsam 事件报告**](https://developer.apple.com/documentation/xcode/identifying-high-memory-use-with-jetsam-event-reports)，在 `processes` 中找到带 `reason` 的条目，核对进程名和构建标识。`largestProcess` 指占用最大的进程，不能据此认定它被终止。报告通常没有线程调用栈。
- `per-process-limit` 表示该进程越过系统施加的上限。若为 `vm-pageshortage`，系统当时可用内存紧张，需要回收后台进程的内存。后者不能单独证明被终止的应用存在泄漏。不同设备和扩展进程的上限可能不同。
- 用报告里的 `rpages × pageSize` 估算该时刻的字节数。例如 `32,768 × 16,384` 字节等于 512 MiB。这是一次采样值，不能当作所有设备的退出阈值。

**追问 · 用什么工具找到具体代码？**

| 真机上重复打开、滚动、退出相册 | 先查什么 | 如何处理 |
| --- | --- | --- |
| 每轮退出后仍多一个页面实例 | 用 [**Memory Graph**](https://developer.apple.com/documentation/xcode/gathering-information-about-memory-use) 沿强引用反查闭包、订阅和定时器 | 在所属生命周期解除持有，再看存活实例数 |
| 页面已释放，图片数量仍不断增加 | 在 Allocations 中按操作前后标记代次，检查仍存活的分配及调用栈 | 按解码后的字节数限制缓存，淘汰不再展示的图片 |
| 平时能回落，快速滚动时突然冲高 | 放大峰值区间，结合 VM Tracker 检查位图缓冲区和并发任务 | 降采样、限制并发、取消已移出屏幕的预取，复测峰值 |

**从 [**OC**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 迁移时还要注意两点。**　同步循环中若有大量自动释放的临时对象，可按批次使用 [**autoreleasepool**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/MemoryMgmt/Articles/mmAutoreleasePools.html)。数组仍强持有的结果不会随池排空而释放。[**低内存警告**](https://developer.apple.com/documentation/xcode/responding-to-low-memory-warnings) 也可能来不及送达。平时先限制内存预算，收到警告时再停止不必要的预取、释放容易重建的资源。

[返回 ARC 与闭包捕获](#ARC) · [上一题，离屏渲染与位图缓存](#faq-offscreen) · [返回内存布局](#内存) · [返回有界任务组](#结构化并发) · [返回面试题 2.9 · 循环引用](#FAQ-ARC) · [返回面试索引](#FAQ)

## 三、<span id="swift-language-features">[**Swift**](https://www.swift.org/) 语言特性</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Swift 导入按系统框架、第三方依赖、Jobs 自维护模块紧凑排列。同组按模块名从短到长。第三方及 Jobs 模块在对齐的行尾写中文用途说明。

### <span id="jobs-toc-heading-147" data-jobs-toc="v2">3.1、注解 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> [**Swift**](https://developer.apple.com/swift/) 不支持运行时反射注解
>
> 随着[**Swift**](https://developer.apple.com/swift/)版本的不断更新，也会出现新的注解。比如：<font color=red>**`@freestanding`**</font> **从 [Swift](https://developer.apple.com/swift/) 5.9 开始** 才正式可用的（也就是 Xcode 15 对应的那个 [**Swift**](https://developer.apple.com/swift/) 版本）。

#### <span id="jobs-toc-heading-148" data-jobs-toc="v2">3.1.1、系统注解 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-149" data-jobs-toc="v2">3.1.1.1、<font color=red>**`@available(...)`**</font>/ <font color=red>**`@unavailable(...)`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 控制平台/版本可用性、弃用信息

```swift
@available(iOS 14, *)
func foo() {}

@available(*, deprecated, message: "Use newFoo()")
func oldFoo() {}

@unavailable(iOS, message: "Not on iOS")
func macOnly() {}
```

##### <span id="jobs-toc-heading-150" data-jobs-toc="v2">3.1.1.2、<font color=red>**`@main`**</font>指定程序入口 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 取代旧的 `@UIApplicationMain` / `@NSApplicationMain`

```swift
@main
struct AppMain {
  static func main() { /* ... */ }
}
```

##### <span id="jobs-toc-heading-151" data-jobs-toc="v2">3.1.1.3、<font color=red>**`@inlinable`**</font>/ <font color=red>**`@usableFromInline`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 跨模块内联/符号可见性微控（发布库时常用）

```swift
@inlinable public func add(_ a:Int,_ b:Int)->Int { a+b }
@usableFromInline internal let cache = ...
```

##### <span id="jobs-toc-heading-152" data-jobs-toc="v2">3.1.1.4、<font color=red>**`@frozen`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> * 冻结 `enum` 的布局，保证 **ABI** 稳定（库作者用）
>   *  [**API 🆚 ABI**](#API🆚ABI)
>   * [**ABI不兼容**](#ABI不兼容)

```swift
@frozen public enum ColorSpace { case srgb, displayP3 }
```

##### <span id="jobs-toc-heading-153" data-jobs-toc="v2">3.1.1.5、<font color=red>**`@discardableResult`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 允许丢弃返回值（链式 API 常用）

```swift
@discardableResult
func setTitle(_ s:String) -> Self { /* ... */ return self }
```

##### <span id="jobs-toc-heading-154" data-jobs-toc="v2">3.1.1.6、<font color=red>**`@escaping`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 标记逃逸闭包参数

```swift
func asyncOp(_ block: @escaping ()->Void) { /* store & call later */ }
```

##### <span id="jobs-toc-heading-155" data-jobs-toc="v2">3.1.1.7、<font color=red>**`@autoclosure`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 调用端可省略 `{}` 延迟求值

```swift
func assert(_ cond: @autoclosure ()->Bool) {}
assert(1 < 2)   // 等价于 { 1 < 2 }
```

##### <span id="jobs-toc-heading-156" data-jobs-toc="v2">3.1.1.8、<font color=red>**`@Sendable`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 并发安全闭包（跨 **actor**/线程）

```swift
func run(_ job: @Sendable ()->Void) {}
```

##### <span id="jobs-toc-heading-157" data-jobs-toc="v2">3.1.1.9、<font id=@MainActor color=red>**`@MainActor`**</font>/ 自定义 <font color=red>**`@globalActor`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 它代表了一个**特殊的 actor**，这个 actor 绑定在 **主线程（主 runloop）** 上
>
> 被标记为 <font color=red>**`@MainActor`**</font> 的函数 / 属性 / 类型，**逻辑上归属于这个 actor 的隔离域**
>
> 如果标注在类型上，这个类型里的 **所有存储属性和实例方法**，默认都视为 <font color=red>**`@MainActor`**</font>
>
> 如果标注在属性 / 全局变量上，只会针对这个属性 / 全局变量 <font color=red>**`@MainActor`**</font>

* 编译器层面的效果（静态检查）

  ```swift
  @MainActor
  class MyViewModel {
      var title: String = ""
      func updateUI() {
          // 就算 updateUI 写的是 func（同步函数），对别的 actor 来说它也是“逻辑异步”的，
          // 因为要先 hop 到 MainActor 的执行器，这一步本身就是异步的，所以你还是要 await。这不是“标注”，是实打实改变了调用方式。
      }
  }

  actor Worker {
      func doWork(vm: MyViewModel) async {
          vm.title = "xxx"      // ❌ 跨 actor 访问 main actor 隔离的属性
          vm.updateUI()         // ❌ 跨 actor 调用 main actor 隔离的方法
      }
  }
  /// 必须 通过 await + 自动 hop 来调用：
  actor Worker {
      func doWork(vm: MyViewModel) async {
          await vm.updateUI()   // ✅ 编译器知道：这里要 hop 到 MainActor
      }
  }
  ```

* 运行时层面的效果（线程/执行器切换）

  * 发现你在非 <font color=red>**`@MainActor`**</font> 上 `await` 一个 `@MainActor` 函数
  * 自动做一件有点像 `DispatchQueue.main.async` 的事：**跳到主 actor（主线程）上执行这段代码**
  * 确保这段代码在主线程运行

* <font color=red>**`@MainActor(unsafe)`**</font>

  * 告诉编译器“这玩意算 <font color=red>**`@MainActor`**</font> 的”，但是 **实际运行时不保证真在主线程**，主要是为了一些过渡场景做兼容
  * 这个一般不推荐乱用，尤其是在搞 UI 的时候

* `nonisolated` 打洞

  ```swift
  /// 如果把一个类标记为 @MainActor，但有些方法又明确希望任何线程都能调用，可以：
  @MainActor
  final class MyViewModel {
      var state: String = ""
      nonisolated func logState() {
          // 这里不能直接访问 state（因为打破了隔离）
          // 但可以做不依赖隔离的逻辑，比如打印
          print("log")
      }
  }
  ```

##### <span id="jobs-toc-heading-158" data-jobs-toc="v2">3.1.1.10、<font color=red>**`@preconcurrency`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 为旧接口提供向后兼容的并发注释（迁移期会见到）

##### <span id="jobs-toc-heading-159" data-jobs-toc="v2">3.1.1.11、<font color=red>**`@objc`**</font>/ <font color=red>**`@objcMembers`**</font>/ <font color=red>**`@nonobjc`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font color=red>**`@objc`**</font>

  * 把 **[Swift](https://developer.apple.com/swift/) 符号暴露给 Objc运行时** 用的标记。只有暴露后，才能用 **selector / KVC / KVO / 目标-动作** 等基于 Obj-C Runtime 的机制。

  * 仅 `@objc` 只是“可见”，**不强制动态派发**；需要消息发送（`objc_msgSend`）就用 `dynamic`（`dynamic` 会隐式带上 `@objc`）。

  * 什么时候必须用❓

    * **Target-Action**（按钮、手势、定时器等）

      ```
      @objc func didTap(_ sender: UIButton) { ... }
      button.addTarget(self, action: #selector(didTap(_:)), for: .touchUpInside)
      ```

    * KVO / KVC

      ```
      @objc dynamic var titleText: String = ""   // KVO 需要动态派发
      ```

    * selector 版通知回调

      ```
      @objc private func onLangChanged(_ n: Notification) { ... }
      NotificationCenter.default.addObserver(self,
                                             selector: #selector(onLangChanged(_:)),
                                             name: .JobsLanguageDidChange, object: nil)
      ```

    * **可选协议方法**（只有 `@objc protocol` 才能 `optional`）

      ```
      @objc protocol JobsDelegate: AnyObject {
          @objc optional func didFinish(_ vc: UIViewController)
      }
      ```

  * 什么时候不需要❓

    * 全是 **纯 [Swift](https://developer.apple.com/swift/)** 闭包回调（你自己的 `.onTap { }` / Rx / Combine）。
    * 纯 [**Swift**](https://developer.apple.com/swift/) 调用、没有 selector/KVO/KVC 的场景。
    * 不对外暴露给 ObjC 的类型/方法。

  * 特别注意

    * **忘了继承 `NSObject`**：即使 `@objc` 了，某些机制仍用不了。
    * **KVO 只写了 `@objc`**：没 `dynamic` 不会触发。
    * **方法重载** 导致 selector 冲突：用 `@objc(customName:)` 指定。
    * **扩展里暴露**：在 extension 成员上单独加 `@objc`，或对类用 `@objcMembers`（同文件）。
    * **可见性**：`private` 成员给 Obj-C 用不到；一般用 `internal`/`@objc` 即可（必要时 `@objc public`）。

* <font color=red>**`@objcMembers`**</font>

  * 写在 **类** 上，让**该类的成员默认都暴露**到 ObjC（同文件内的扩展也受影响）。
  * 风险：暴露过多，ABI/二进制体积膨胀，调度开销↑。**不建议全开**，精确标注更好。

* <font color=red>**`@nonobjc`**</font>

##### <span id="jobs-toc-heading-160" data-jobs-toc="v2">3.1.1.12、<font color=red>**`@warn_unqualified_access`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 未加类型前缀调用时产生警告，逼调用方加前缀，避免 API 名称冲突

```swift
@warn_unqualified_access
func ambiguous() {}
```

##### <span id="jobs-toc-heading-161" data-jobs-toc="v2">3.1.1.13、<font color=red>**`@dynamicMemberLookup `**</font>& <font color=red>**`@dynamicCallable`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 让类型支持 `obj.someName` 动态解析或像函数一样被“调用”

```swift
@dynamicMemberLookup
struct JSON {
  subscript(dynamicMember key: String) -> JSON { /* ... */ JSON() }
}
```

##### <span id="jobs-toc-heading-162" data-jobs-toc="v2">3.1.1.14、<font color=red>**`@resultBuilder`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **SwiftUI** 等 **DSL** 背后的机制。你用到的多是框架提供的具体 **builder**

```swift
@resultBuilder
struct HTMLBuilder { /* ... */ }
```

##### <span id="jobs-toc-heading-163" data-jobs-toc="v2">3.1.1.15、<font color=red>**`@testable`**</font> **import ModuleName**  <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 允许测试访问目标模块的 **internal** 成员

##### <span id="jobs-toc-heading-164" data-jobs-toc="v2">3.1.1.16、<font color=red>**`@IBAction`**</font>/ <font color=red>**`@IBOutlet`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 连接 storyboard/xib

```swift
@IBAction func didTap(_ sender: UIButton) {}
@IBOutlet weak var titleLabel: UILabel!
```

##### <span id="jobs-toc-heading-165" data-jobs-toc="v2">3.1.1.17、<font color=red>**`@IBInspectable`**</font>/ <font color=red>**`@IBDesignable`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 在 IB 可编辑/实时渲染自定义视图属性

```swift
@IBDesignable
class CardView: UIView {
  @IBInspectable var corner: CGFloat = 8
}
```

##### <span id="jobs-toc-heading-166" data-jobs-toc="v2">3.1.1.18、<font color=red>**`@NSManaged`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **Core Data**动态解析属性/方法（不需要自己实现存取器）

```swift
class User: NSManagedObject {
  @NSManaged var name: String
}
```

##### <span id="jobs-toc-heading-167" data-jobs-toc="v2">3.1.1.19、<font color=red>**`@NSCopying`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 属性赋值时自动拷贝（要求值类型实现 `NSCopying`）

```swift
class Foo: NSObject {
  @NSCopying var path: NSString = ""
}
```

##### <span id="jobs-toc-heading-168" data-jobs-toc="v2">3.1.1.20、<font color=red>**`@State`**</font>/<font color=red>**`@Binding`**</font>/<font color=red>**`@StateObject`**</font>/<font color=red>**`@ObservedObject`**</font>/<font color=red>**`@Environment`**</font>/<font color=red>**`@EnvironmentObject`**</font>/<font color=red>**`@AppStorage`**</font>/<font color=red>**`@SceneStorage`**</font>/<font color=red>**`@FocusState`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
struct Counter: View {
  @State private var count = 0
  var body: some View { Text("\(count)") }
}
```

##### <span id="jobs-toc-heading-169" data-jobs-toc="v2">3.1.1.21、<font color=red>**`@Published`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
class VM: ObservableObject {
  @Published var name = ""
}
```

##### <span id="jobs-toc-heading-170" data-jobs-toc="v2">3.1.1.22、<font color=red>**`@unchecked`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 它是 **[Swift](https://developer.apple.com/swift/) 的一个属性修饰符**，目前主要和 **协议 `Sendable`** 结合使用
>
> 本质就是 [**Swift**](https://developer.apple.com/swift/) 提供的一个 **安全逃生口**

```swift
/// 跳过编译器的并发安全检查，由开发者自己保证。
@unchecked Sendable
```

* 背景：并发安全检查

  > 从 [**Swift**](https://developer.apple.com/swift/) 5.5 引入并发（`async/await`、`Task` 等）开始，苹果为了防止 **数据竞争**，提出了一个协议：
  >
  > ```swift
  > protocol Sendable { }
  > ```
  >
  > 一个类型如果要在 **多线程 / 并发任务** 中安全传递，就必须是 `Sendable`
  >
  > - 值类型（`struct`，内部全是 `Sendable` 成员） → 自动符合 `Sendable`。
  > - 引用类型（`class`） → 默认 **不是 `Sendable`**，因为引用可能被多线程同时访问，造成数据竞争。

##### <span id="jobs-toc-heading-171" data-jobs-toc="v2">3.1.1.23、<font color=red>**`@resultBuilder`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-172" data-jobs-toc="v2">3.1.1.24、<font color=red>**`@ViewBuilder`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-173" data-jobs-toc="v2">3.1.1.25、<font color=red>**`@SceneBuilder`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-174" data-jobs-toc="v2">3.1.1.26、<font color=red>**`@ToolbarContentBuilder`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-175" data-jobs-toc="v2">3.1.1.27、<font color=red>**`@CommandsBuilder`**</font>  <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-176" data-jobs-toc="v2">3.1.1.28、<font color=red>**`@LibraryContentBuilder`**</font>  <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-177" data-jobs-toc="v2">3.1.2、🙋 <font color=red>**自定义注解**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 宏 ([**Swift**](https://developer.apple.com/swift/) 5.9+ / [**Swift**](https://developer.apple.com/swift/) Macros)

  > [**Swift**](https://developer.apple.com/swift/) 5.9 引入了 **宏系统**，可以写类似 `@CodingKeys`、`@AddCompletionHandler` 的 **编译期注解/代码生成**。
  >  例如 Apple 提供的 `@freestanding(expression)` / `@attached(peer)` 等。
  >  未来这就是 [**Swift**](https://developer.apple.com/swift/) 版的“注解系统”。

  ```swift
  @MyMacro
  struct Foo { ... }
  ```

### <span id="jobs-toc-heading-178" data-jobs-toc="v2">3.2、协议 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* [**Swift**](https://developer.apple.com/swift/) 的系统协议大概分几大类

  * **值语义**：`RawRepresentable`, `CaseIterable`（几乎只在 <font color=red>**enum**</font> 上有意义）

    * 类型 <-> 原始值 双向映射，常用于枚举和 ID 包装类型

      ```swift
      protocol RawRepresentable {
          associatedtype RawValue
          init?(rawValue: RawValue)
          var rawValue: RawValue { get }
      }
      ```

    * 让枚举自动生成 `allCases`，可以遍历所有 case

      ```swift
      protocol CaseIterable {
          associatedtype AllCases: Collection where AllCases.Element == Self
          static var allCases: AllCases { get }
      }
      ```

  * **比较/哈希**：`Equatable`, `Comparable`, `Hashable`

    * 定义判等逻辑，`==` 运算符

      ```swift
      protocol Equatable {
          static func == (lhs: Self, rhs: Self) -> Bool
      }
      ```

    * 提供 `<` 实现，编译器能推导出 `>`, `<=`, `>=`

      ```swift
      protocol Comparable : Equatable {
          static func < (lhs: Self, rhs: Self) -> Bool
      }
      ```

    * 可作为 `Set` 元素或 `Dictionary` key，要和 `Equatable` 保持一致性

      ```swift
      protocol Hashable : Equatable {
          func hash(into hasher: inout Hasher)
      }
      ```

  * **集合**：`Sequence`, `Collection`

    * 可以被 `for-in` 遍历

      ```swift
      protocol Sequence {
          associatedtype Iterator: IteratorProtocol
          func makeIterator() -> Iterator
      }
      ```

    * 支持下标、索引

      ```swift
      /// Array、Dictionary、Set 都符合
      protocol Collection : Sequence {
          associatedtype Index : Comparable
          var startIndex: Index { get }
          var endIndex: Index { get }
          subscript(position: Index) -> Element { get }
          func index(after i: Index) -> Index
      }
      ```

  * **表示/调试**：`CustomStringConvertible`

    * 自定义 print() 显示的内容

      ```swift
      protocol CustomStringConvertible {
          var description: String { get }
      }
      ```

  * **序列化**：`Codable`

    * 自动/手动 JSON / Plist 序列化与反序列化

      ```swift
      typealias Codable = Decodable & Encodable

      protocol Encodable {
          func encode(to encoder: Encoder) throws
      }
      protocol Decodable {
          init(from decoder: Decoder) throws
      }
      ```

  * **并发**：`Sendable`

    * 表示类型在并发中安全传递。Swift Concurrency 的一部分

      ```swift
      protocol Sendable { }
      ```

  * **Foundation桥接**：`NSCopying`, `NSSecureCoding`

    * 用于对象复制 `copy()`

      ```swift
      @objc protocol NSCopying {
          func copy(with zone: NSZone? = nil) -> Any
      }
      ```

    * 用于持久化、传输

      ```swift
      /// 支持安全归档 / 解档
      @objc protocol NSSecureCoding : NSCoding {
          static var supportsSecureCoding: Bool { get }
      }
      ```

*  `associatedtype`

  * `associatedtype` 表示 **协议里的占位类型**。
  * 它不是具体的类型，而是“类型参数”，等到**某个具体类型去遵守协议时再指定**。
  * 可以理解为 **泛型的协议版**。

*  在 [**Swift**](https://developer.apple.com/swift/) 里，**没实现**协议要求（包括属性的 getter/setter）会<font color=red>**编译期报错**</font>，**不会**等到运行期才“野指针崩溃”。只有走 **`@objc` 可选协议** 的老路，且**强行解包/不做判断**，才可能在运行期崩。

*  [**Swift**](https://developer.apple.com/swift/)  ↔ **Objc** 协议对照

  | Swift 协议                                                   | 作用                     | [**Swift**](https://developer.apple.com/swift/) 用法      | Objc 对应                                                    |
  | ------------------------------------------------------------ | ------------------------ | --------------------------------------------------------- | ------------------------------------------------------------ |
  | <font color=red>`Equatable`</font>                           | 判等                     | `struct A: Equatable { let id:Int }`                      | 覆写 `-isEqual:`                                             |
  | <font color=red>`Comparable`</font>                          | 排序比较                 | `struct A: Comparable { static func < (...) -> Bool }`    | 实现 `-compare:`（返回 `NSComparisonResult`），或提供排序 block |
  | <font color=red>`Hashable`</font>                            | 可做 `Set`/字典键        | `struct A: Hashable { var id:Int }`                       | 覆写 `-isEqual:` + `-hash`                                   |
  | <font color=red>`Identifiable`</font>                        | 唯一标识（SwiftUI/List） | `struct Row: Identifiable { let id: UUID }`               | 自定义 `-identifier` 方法（无统一协议），或用主键字段        |
  | `RawRepresentable`                                           | 原始值映射               | `enum T:Int { case a=1 }`（自动符合）                     | `NS_ENUM(NSInteger, T){ T_a=1 }` + 自写“原始值 ↔ 枚举”转换函数 |
  | `CaseIterable`                                               | 枚举遍历                 | `enum T: CaseIterable { case a,b }`                       | 无等价；手写 `+allValues` 返回数组                           |
  | <font color=green>`CustomStringConvertible`</font>           | 打印友好文案             | `var description:String { ... }`                          | 覆写 `-description`                                          |
  | <font color=green>`CustomDebugStringConvertible`</font>      | 调试文案                 | `var debugDescription:String { ... }`                     | 覆写 `-debugDescription`                                     |
  | <font color=purple >`Error`</font>                           | 可抛出错误               | `enum E: Error { case bad }`                              | 约定 `NSError`（域/码/信息），或自定义 `NSError` 工厂        |
  | <font color=purple >`LocalizedError`</font>                  | 本地化错误               | `var errorDescription:String?`                            | 用 `NSError` 的 `localizedDescription`                       |
  | `Codable` (`Encodable`/`Decodable`)                          | JSON/Plist 编解码        | `struct A: Codable { ... }`                               | `NSSecureCoding`（归档）或第三方 JSON（YYModel/MJExtension），或手写 KVC |
  | <font color=blue>`Sequence`</font>                           | 可 for-in                | `struct S: Sequence { func makeIterator()->I }`           | 遵循 `NSFastEnumeration`（如 `NSArray`）                     |
  | <font color=blue>`IteratorProtocol`</font>                   | 迭代器                   | `struct I: IteratorProtocol { mutating func next()->T? }` | 自定义枚举器对象，配合 `NSFastEnumeration`                   |
  | <font color=blue>`Collection`</font>/<br>`BidirectionalCollection`/<br>`RandomAccessCollection` | 可下标/索引集合          | `struct C: Collection { ... }`                            | `NSArray`/`NSDictionary` 系列；自定义需实现 `NSFastEnumeration` + 下标方法 |
  | `ExpressibleBy*Literal` 系列                                 | 字面量初始化             | `struct A: ExpressibleByStringLiteral { ... }`            | 无等价；提供工厂方法或分类初始化                             |
  | `Sendable`                                                   | 并发可安全传递           | `struct A: Sendable { ... }`                              | 无等价；靠线程安全约束（不可变/锁/队列）                     |
  | `NSCopying`                                                  | 拷贝                     | `class A: NSCopying { -copyWithZone: }`                   | 同名协议（Foundation）                                       |
  | `NSMutableCopying`                                           | 可变拷贝                 | `-mutableCopyWithZone:`                                   | 同名协议（Foundation）                                       |
  | `NSSecureCoding`                                             | 安全归档                 | `+supportsSecureCoding` / 编解码                          | 同名协议（Foundation）                                       |
  | `NSObjectProtocol`                                           | 基础行为                 | ——                                                        | 同名协议（Objc 基础）                                        |

### <span id="jobs-toc-heading-179" data-jobs-toc="v2">3.3、属性 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-180" data-jobs-toc="v2">3.3.1、`存储属性` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 真正存放在内存里的变量/常量。可以是 `var`（可变）或 `let`（不可变）
>
> 2️⃣ <font color=red>只能定义在 **类** 和 **结构体** 里</font>。<font color=blue>不能定义在拓展（**extension**）里</font>
>
> 3️⃣ `let` 的存储属性只能在初始化时赋值
>
> 4️⃣ 类里的存储属性如果不是可选，就必须在 `init` 前全部初始化

```swift
struct User {
    var name: String      // 可变存储属性
    let id: Int           // 不可变存储属性
}
```

#### <span id="jobs-toc-heading-181" data-jobs-toc="v2">3.3.2、`计算属性` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 不直接存储值，而是通过 **getter/setter** 计算出来。**每次访问都会重新计算**
>
> 2️⃣ 计算属性不支持 `async throws`
>
> 3️⃣ <font color=red>可以定义在 **类、结构体、枚举**里</font>

```swift
struct Rectangle {
    var width: Double
    var height: Double

    var area: Double {        // 只读计算属性
        width * height
    }

    var halfWidth: Double {   // 可读写计算属性
        get { width / 2 }
        set { width = newValue * 2 }
    }
}
```

#### <span id="jobs-toc-heading-182" data-jobs-toc="v2">3.3.3、`类型属性` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 属于 **类型本身**，而不是实例。类似于 **ObjC**/**Java** 的 `static` 成员。
>
> 2️⃣ 用关键字： <font color=red>**`static`**</font>（值不可被子类重写） 或 <font color=red>**`class`**</font> （只能用于类，允许子类重写）。

```swift
struct Config {
    static let maxCount = 10   // 类型属性
}

print(Config.maxCount)   // 直接通过类型访问
```

#### <span id="jobs-toc-heading-183" data-jobs-toc="v2">3.3.4、`延迟存储属性`（懒加载） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 用 `lazy` 修饰，<font color=red>**只有第一次访问时才初始化**</font>。
>
> 常用于初始化成本较高，或者依赖外部数据的属性。

* [**属性与初始化**](#属性与初始化)

#### <span id="jobs-toc-heading-184" data-jobs-toc="v2">3.3.5、<font id=属性观察器>`属性观察器`</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 可以给存储属性加 `willSet` / `didSet`。用于监控属性值变化
>
> 2️⃣ <font color=red>**不能直接用在计算属性上**</font>（计算属性可以直接在 `set` 里写逻辑）

* 默认名

  > 在 [**Swift**](https://developer.apple.com/swift/) 的 **属性观察器** 里，如果不写参数名，系统默认给两个名字
  >
  > - `willSet` 里面的新值叫 **`newValue`**
  > - `didSet` 里面的旧值叫 **`oldValue`**

  ```swift
  var score: Int = 0 {
      willSet {   // 这里的 newValue 默认存在
          print("即将改成 \(newValue)")
      }
      didSet {    // 这里的 oldValue 默认存在
          print("从 \(oldValue) 改成 \(score)")
      }
  }
  ```

* 懒加载 + 属性观察器

  ```swift
  final class Demo {
      lazy var cache: [Int] = {
          print("lazy init")
          return [1, 2, 3]
      }() {
          willSet { print("willSet cache ->", newValue) }
          didSet  { print("didSet cache  <-", oldValue) }
      }
  }
  ```

* 自定义参数名

  ```swift
  var score: Int = 0 {
      willSet(newScore) {
          print("即将改成 \(newScore)")   // 用 newScore 代替 newValue
      }
      didSet(previousScore) {
          print("从 \(previousScore) 改成 \(score)") // 用 previousScore 代替 oldValue
      }
  }
  ```

* 与初始化 / 析构的关系

  ```swift
  final class X {
      var a: Int = 0 {
          willSet { print("willSet a ->", newValue) }
          didSet  { print("didSet  a <-", oldValue) }
      }

      init() {
          a = 1            // 不触发 willSet/didSet（构造期间）
      }

      deinit {
          a = 2            // 不触发 willSet/didSet（析构期间）
      }
  }
  ```

### <span id="jobs-toc-heading-185" data-jobs-toc="v2">3.4、属性包装器 <font color=red>**@propertyWrapper**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font color=red>**`@propertyWrapper`**</font>看起来像“注解”，但它**不是纯元数据**，而是**一段可执行、带状态的包装类型**，会真实改写这个属性的存取过程。它也不是给编译器看的静态标签

* 干预（拦截并自定义）属性的**`init`** / **`set`** / **`get`**过程，将同质化操作提取出来，便于代码的解耦。多用于架构层面，以下是使用对比👇

  * 不使用属性包装器

    ```swift
    struct Settings_NoWrapper {
        var enableHaptics: Bool {
            get { UserDefaults.standard.object(forKey: "enableHaptics") as? Bool ?? true }
            set { UserDefaults.standard.set(newValue, forKey: "enableHaptics") }
        }
        var username: String {
            get { UserDefaults.standard.string(forKey: "username") ?? "guest" }
            set { UserDefaults.standard.set(newValue, forKey: "username") }
        }
    }
    ```

  * 使用属性包装器

    ```swift
    @propertyWrapper
    struct Defaults<T> {
        let key: String
        let defaultValue: T
        var wrappedValue: T {
            get { (UserDefaults.standard.object(forKey: key) as? T) ?? defaultValue }
            set { UserDefaults.standard.set(newValue, forKey: key) }
        }
    }

    struct Settings {
        @Defaults(key: "enableHaptics", defaultValue: true)  var enableHaptics: Bool
        @Defaults(key: "username",      defaultValue: "guest") var username: String
    }
    ```

### <span id="jobs-toc-heading-186" data-jobs-toc="v2">3.5、💼 [**Swift**](https://developer.apple.com/swift/) 闭包 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-187" data-jobs-toc="v2">3.5.1、**闭包表达式** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `{ (参数) -> 返回 in 语句 }`

#### <span id="jobs-toc-heading-188" data-jobs-toc="v2">3.5.2、[**Swift**](https://developer.apple.com/swift/) 里的闭包分类 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-189" data-jobs-toc="v2">3.5.2.1、🌪️ <font id="swift-trailing-closure-example">**尾随闭包（语法糖）**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 纯粹是 **语法糖**，和闭包本质没区别。
> 用在函数的最后一个参数是闭包时，让代码更简洁。

* 单个闭包参数

  ```swift
  func doSomething(action: () -> Void) { action() }

  // 尾随闭包写法
  doSomething {
      print("尾随闭包执行")
  }
  ```

* 多个参数 + 最后一个是闭包

  ```swift
  func fetchData(from url: String, completion: (String) -> Void) {
      print("开始请求：\(url)")
      completion("服务端返回数据")
  }

  // 调用：只有最后一个闭包能用尾随闭包语法
  fetchData(from: "https://api.xxx.com") { data in
      print("结果：\(data)")
  }
  ```

* 多个参数，闭包不在最后

  ```swift
  func doSomething(first: () -> Void, second: () -> Void) {
      first()
      second()
  }

  // 调用
  doSomething(first: {
      print("第一个闭包")
  }, second: {
      print("第二个闭包")
  })
  ```

* 多个闭包参数，最后一个用尾随闭包

  ```swift
  func animate(duration: Double,
               animations: () -> Void,
               completion: () -> Void) {
      print("动画开始，持续 \(duration)s")
      animations()
      completion()
  }

  // 调用：最后一个闭包可以尾随
  animate(duration: 0.3, animations: {
      print("执行动画内容")
  }) {
      print("动画结束")
  }
  ```

* 多个尾随闭包（[**Swift**](https://developer.apple.com/swift/) 5.3+ 新语法）

  ```swift
  func animate(duration: Double,
               animations: () -> Void,
               completion: () -> Void) {
      print("动画开始，持续 \(duration)s")
      animations()
      completion()
  }

  // 调用：两个闭包都能用尾随闭包写法
  animate(duration: 0.3) {
      print("执行动画内容")
  } completion: {
      print("动画结束")
  }
  ```

##### <span id="jobs-toc-heading-190" data-jobs-toc="v2">3.5.2.2、逃逸<font color=red>**`@escaping`**</font>/非逃逸闭包 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 当一个闭包在函数**返回之后**还会被**持有或执行**时，这个闭包就是「逃逸闭包」。
>
> 2️⃣ 逃逸闭包用 <font color=red>**`@escaping`**</font> 标记，会在函数返回后才调用
>
> 3️⃣ 常见于 **异步回调/存储/跨越生命周期**、任务完成时通知
>
> 4️⃣ **默认**：参数闭包是**非逃逸**（函数体内调用完就结束）
>
> 5️⃣ **判断口诀**：闭包被**保存**（属性/数组）或**异步**调用 ⇒ <font color=red>**`@escaping`**</font>

* 逃逸闭包

  ```swift
  /// asyncOperation 调用结束时函数体已经返回；
  /// 但闭包 completion 还被 DispatchQueue 保存起来；
  /// 所以闭包在函数结束后才被执行；
  /// 因此必须标记为 @escaping。
  func asyncOperation(completion: @escaping (String) -> Void) {
      DispatchQueue.global().async {
          print("正在执行耗时任务...")
          sleep(2)
          completion("done")// 函数早已返回，这里闭包延迟执行
      }
  }
  ```

  > ```swift
  > asyncOperation {
  >     print("任务完成")
  > }
  > ```

* 非逃逸闭包（默认）

  ```swift
  /// 如果闭包在函数内部立即执行，不需要逃逸
  /// 不需要 @escaping，因为闭包会在函数返回前执行完毕
  func performNow(task: () -> Void) {
      task()
  }
  ```

##### <span id="jobs-toc-heading-191" data-jobs-toc="v2">3.5.2.3、自动（惰性）闭包<font color=red>**`@autoclosure`**</font>  <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 用 <font color=red>**`@autoclosure`**</font> 标记，**把一个表达式自动包装成闭包**。**用到才执行**；**不缓存**。
>
> 2️⃣ 常用于懒执行、断言、日志。

```swift
func debugLog(_ msg: @autoclosure () -> String, enabled: Bool) {
    guard enabled else { return } // 不需要就不执行 msg()
    print(msg())
}

debugLog("expensive build \(verySlow())", enabled: false) // 不触发 verySlow()
```

#### <span id="jobs-toc-heading-192" data-jobs-toc="v2">3.5.3、闭包的简写 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* [**尾随闭包的调用简写**](#swift-trailing-closure-example)

* ```swift
  // 完整
  let f: (Int, Int) -> Int = { (a: Int, b: Int) -> Int in return a + b }

  // 省类型 + 省 return（单表达式自动返回）
  let f1 = { a, b in a + b }

  // 参数占位简写
  let f2: (Int, Int) -> Int = { $0 + $1 }

  // 运算符函数（此时涉及到运算符/函数的重载）
  // Swift 里的 + 所有定义都是二元函数：(T, T) -> T。
  let f3 = (+)

  // KeyPath 转函数（Swift 5.2+）
  struct User { let name: String }
  let names = [User(name:"A"), User(name:"B")].map(\.name)
  ```

#### 3.5.4、[**避免循环引用**](#避免循环引用) <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.6、[**Swift**](https://developer.apple.com/swift/) 运算符重载 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 1️⃣ 运算符重载本质就是函数调用，性能没有特别损耗
>
> 2️⃣ 过度滥用会降低可读性
>
> 3️⃣ Apple 的 API 指南建议：只有在“语义非常明确”的情况下才定义运算符。复杂操作建议用函数方法而不是运算符。

* **本质**：运算符就是一个函数，只是有特殊符号写法而已

* **运算符重载**：给已有的运算符（如 `+`、`-`、`==`）提供新的实现，或者为自定义类型添加支持

* 自定义运算符

  > [**Swift**](https://developer.apple.com/swift/)  运算符分类：
  >
  > - `prefix` 前缀运算符
  > - `postfix` 后缀运算符
  > - `infix` 中缀运算符（要定义优先级组）

  ```swift
  // 声明一个中缀运算符
  infix operator **: MultiplicationPrecedence

  // 定义实现
  func ** (lhs: Int, rhs: Int) -> Int {
      return Int(pow(Double(lhs), Double(rhs)))
  }

  print(2 ** 3) // 8
  ```

* 示例

  * 重载等于号

    > [**Swift**](https://developer.apple.com/swift/) 更推荐让类型遵守 `Equatable` / `Comparable` 协议，编译器会自动合成 `==` 和 `<`

    ```swift
    struct User {
        let id: Int
    }

    func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }
    ```

### <span id="jobs-toc-heading-193" data-jobs-toc="v2">3.7、<font color=red>**单例**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-194" data-jobs-toc="v2">3.7.1、无法主动销毁的单例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-195" data-jobs-toc="v2">3.7.1.1、推荐写法 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ <font color=red>**`static let` **</font>**懒加载**： [**Swift**](https://developer.apple.com/swift/) 中 `static let` 天生就是线程安全的懒加载。不会提前初始化，也不用额外加锁。
>
> 2️⃣ <font color=red>**`final` **</font>**修饰类**：防止被继承，避免子类化破坏单例模式。
>
> 3️⃣ <font color=red>**`private` **</font>**私有化 init**：避免 `MySingleton()` 被外部直接调用，保证唯一性。

```swift
/// 线程安全懒加载单例
final class MySingleton {
    // 唯一实例（静态常量，懒加载 + 线程安全）
    static let shared = MySingleton()

    // 私有化初始化方法，避免外部 new
    private init() {
        print("MySingleton 初始化了")
    }

    // 你可以在这里写各种方法或属性
    func doSomething() {
        print("做点事情")
    }
}

MySingleton.shared.doSomething()
```

##### <span id="jobs-toc-heading-196" data-jobs-toc="v2">3.7.1.2、其他写法（对比） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 不推荐，代码更复杂

  ```swift 
  /// 延迟存储属性 + static var
  class MySingleton {
      static var shared: MySingleton = {
          let instance = MySingleton()
          return instance
      }()
      private init() {}
  }
  ```

* **ObjC** 风格的 `dispatch_once`（[**Swift**](https://developer.apple.com/swift/) 1/2 时代用的，现在多余）本质等价于 `static let`

  ```swift 
  class MySingleton {
      static let shared: MySingleton = {
          return MySingleton()
      }()
      private init() {}
  }
  ```

#### <span id="jobs-toc-heading-197" data-jobs-toc="v2">3.7.2、可以主动销毁的单例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 需要**自己维护引用**，而不是 `static let`：

```swift
final class MySingleton {
    static var shared: MySingleton? = MySingleton()
    private init() { print("初始化") }

    static func destroy() {
        print("销毁单例")
        shared = nil
    }
}

MySingleton.shared?.doSomething()
MySingleton.destroy()
```

### <span id="jobs-toc-heading-198" data-jobs-toc="v2">3.8、[**Swift**](https://developer.apple.com/swift/)派发（Dispatch）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 🔹 性能对比 (快 → 慢)
> * **静态派发**（最优化，可能内联）
> * **虚拟派发**（vtable 查表）
> * **协议 witness table 派发**
> * **动态派发**（objc_msgSend）
>
> 🔹 开发中常用的修饰符与派发关系
> * `final` → 强制静态派发（不能被 override）
> * `private` / `fileprivate` → 静态派发
> * `dynamic` → 强制动态派发（objc runtime）
> * `@objc` → 走 objc runtime
> * 协议方法 → witness table
> * 值类型 (struct/enum) → 静态派发

#### <span id="jobs-toc-heading-199" data-jobs-toc="v2">3.8.1、静态派发 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 编译期就确定调用哪个方法。
>
> 2️⃣ 运行时不需要查表，最快。
>
> 3️⃣ 适用场景：
>
> - `struct` / `enum`（值类型的方法）
> - `final class` 或 `final` 方法
> - `private` / `fileprivate` 方法
> - `static` 方法

 ```swift
 struct Foo {
     func bar() { print("bar") }
 }

 let foo = Foo()
 foo.bar()   // 静态派发，编译器直接内联
 ```

#### <span id="jobs-toc-heading-200" data-jobs-toc="v2">3.8.2、虚拟派发 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 经典的 **vtable (虚函数表)** 派发。
>
> 2️⃣ 编译器会生成一个方法表，运行时查表决定调用哪个实现。
>
> 3️⃣ 适用场景：
>
> - class 的实例方法（默认）

```swift
class A {
    func foo() { print("A") }
}
class B: A {
    override func foo() { print("B") }
}

let a: A = B()
a.foo()   // 虚拟派发，通过 vtable 查找 -> "B"
```

#### <span id="jobs-toc-heading-201" data-jobs-toc="v2">3.8.3、动态派发 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 通过 **Objective-C runtime 的消息发送机制 (`objc_msgSend`)**。
>
> 2️⃣ 性能比 vtable 慢，但更灵活。
>
> 3️⃣ 适用场景：
>
> - `@objc` 方法
> - `dynamic` 修饰的方法

```swift
class C: NSObject {
    @objc dynamic func foo() { print("C") }
}
let c = C()
c.foo()   // objc_msgSend 动态派发
```

#### <span id="jobs-toc-heading-202" data-jobs-toc="v2">3.8.4、直接派发 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ 用在 **协议的默认实现**，通过 **witness table (见证表)** 来调用。
>
> 2️⃣ 编译时不能确定实现，运行时查表决定。

```swift
protocol P {
    func foo()
}

extension P {
    func foo() { print("default") }
}

struct S: P {}
let p: P = S()
p.foo()   // witness table 派发
```

### <span id="jobs-toc-heading-203" data-jobs-toc="v2">3.9、[**Swift**](https://developer.apple.com/swift/) 高阶函数<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-204" data-jobs-toc="v2">3.9.1、`joined()` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 正常拼接

  ```Swift
  let words = ["Hello", "World", "Swift"]

  let sentence = words.joined()
  print(sentence)   // HelloWorldSwift
  ```

* 指定拼接时的分隔符

  ```Swift
  let words = ["Hello", "World", "Swift"]

  let sentence = words.joined(separator: " ")
  print(sentence)   // Hello World Swift
  ```

### <span id="jobs-toc-heading-205" data-jobs-toc="v2">3.10、[**Swift**](https://developer.apple.com/swift/) 没有直接的<font color=red>**KVO**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font color=red>**KVO**</font>的特点
  * 依赖 **runtime 动态生成子类（isa-swizzling）** 来拦截属性 setter
  * 能监听几乎任意属性（只要符合<font color=red>**KVO**</font>规则）
  * 写法繁琐（`addObserver/removeObserver`）
  * 崩溃风险大（没移除、属性没标<font color=red>**KVO**</font>）
  * 不透明（调试时很难看出背后发生了啥）
* [**Swift**](https://developer.apple.com/swift/) 为什么不直接给出<font color=red>**KVO**</font>？
  * [**Swift**](https://developer.apple.com/swift/) 的核心设计理念是 **类型安全 + 可预测性**
  * 因此 [**Swift**](https://developer.apple.com/swift/) 并没有把 **ObjC** 那套 runtime hack 级的东西搬过来，而是提供了 **更安全的选择**。
* 🔑[**Swift**](https://developer.apple.com/swift/) 中替代 <font color=red>**KVO**</font> 的方式
  *  <a href="#属性观察器" style="font-size:17px; color:green;"><b>属性观察器</b></a>
  * `ObservableObject` + `@Published`（SwiftUI / Combine）
  * 桥接**ObjC**后使用<font color=red>**KVO**</font>
  * 开源库支持：[**Bond**](https://github.com/DeclarativeHub/Bond)、[**RxSwift**](https://github.com/ReactiveX/RxSwift)、[**ReactiveSwift**](https://github.com/ReactiveCocoa/ReactiveSwift)

### <span id="jobs-toc-heading-206" data-jobs-toc="v2">3.11、`throw`/`do`/`try`/`catch`/`finally` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font color=red>**`throw`**</font>

  > 抛出一个错误（必须是 `Error` 协议类型）

  ```swift
  enum MyError: Error { case bad }
  func work() throws {
      throw MyError.bad
  }
  ```

* <font color=red>**`do`**</font>

  ```swift
do {
      let data = try encoder.encode(self)  // 可能抛错
      print("成功: \(data)")
  } catch {
      print("失败: \(error)")
  }
  ```

* <font color=red>**`try`**</font>

  * `try` → 正常抛错，必须在 `do-catch` 或者 `throws` 函数里
  * `try?` → 错误转成 `nil`
  * `try!` → 错误会直接崩溃

* <font color=red>**`catch`**</font>

  ```swift
  do {
      try work()
  } catch MyError.bad {
      print("捕获到 bad 错误")
  } catch {
      print("未知错误: \(error)")
  }
  ```

* **`finally`**（[**Swift**](https://developer.apple.com/swift/) 用 <font color=red>**`defer`**</font> 实现）

  > **[Swift](https://developer.apple.com/swift/) 没有 `finally`关键字**

  ```swift
  // 进入 test → 注册 defer
  // 执行 do/try，如果抛错跳到 catch
  // 在作用域退出时，defer 一定会执行（不管有没有抛错）
  func test() {
      defer {
          print("一定会执行（类似 finally）")
      }

      do {
          try work()
          print("这里可能抛错")
      } catch {
          print("捕获错误: \(error)")
      }
  }
  ```

### <span id="jobs-toc-heading-207" data-jobs-toc="v2">3.12、⏰ <font id=定时器>定时器</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ UI 层、简单重复 → `Timer`（配合 `.common` 模式 & `tolerance`）
>
> 2️⃣ 对精度稳定性更敏感、跑在后台队列 → `DispatchSourceTimer`
>
> 3️⃣ 动画或逐帧逻辑 → `CADisplayLink`（或 Core Animation）
>
> 4️⃣ SwiftUI/声明式 → Combine 的 `Timer.publish(...).autoconnect()` 或 `Task` 循环
>
> 5️⃣ 纯异步任务、易取消 → `Task.sleep` 循环，或（更现代）基于 `Clock`

#### <span id="jobs-toc-heading-208" data-jobs-toc="v2">3.12.1、定时器分类 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

##### <span id="jobs-toc-heading-209" data-jobs-toc="v2">3.12.1.1、Foundation.Timer（`NSTimer`）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ **RunLoop 依赖**：`Timer` 只会在其所附的 RunLoop 运行时触发。
>
> - 放主线程：默认 OK。
> - 放子线程：你得自己让该线程有 RunLoop 且在跑（`RunLoop.current.run()` 或有别的事件源）。
>
> 2️⃣ **RunLoop 模式**：
>
> - `.default`：滚动 UIScrollView 等 UI 追踪时会暂停。
> - `.common`：把定时器加入 Common Modes，滚动时也会跑。**通常业务推荐 `.common`**。
>
> 3️⃣ **强引用循环**：闭包里要用 `[weak self]`；selector 风格中 Timer 会强持有 target。
>
> 4️⃣ **销毁/停止**：调用 `invalidate()`；否则重复定时器会一直占着 RunLoop & 内存。
>
> 5️⃣ **容忍度 `tolerance`**：让系统合并唤醒，省电；一般设为 `≤ timeInterval * 0.1`。
>
> 6️⃣ **精度与漂移**：主线程卡顿/RunLoop 被占用 → 触发会延后；Timer 会按时间推进而非追帧补发。
>
> 7️⃣ **后台限制**：App 进后台后，普通 `Timer` 触发会被系统挂起（除非特定后台模式）。不要指望后台长期走时钟，改用推送、`BGTaskScheduler`、VoIP、定位等系统能力。

* 闭包风格（推荐）

  ```swift
  class Foo {
      private var timer: Timer?

      func start() {
          timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] t in
              guard let self else { return }
              // 你的逻辑
              print("tick: \(Date())")
          }
          // 注意 RunLoop 模式（见下方）
          RunLoop.current.add(timer!, forMode: .common)
          // 可选：容忍度，省电
          timer?.tolerance = 0.1
      }

      func stop() {
          timer?.invalidate()
          timer = nil
      }
  }
  ```

* `selector` 风格（**ObjC** 兼容）

  * 创建/定义 定时器

    ```swift
    timer = Timer.scheduledTimer(timeInterval: 1.0,
                                 target: self,
                                 selector: #selector(tick),
                                 userInfo: nil,
                                 repeats: true)
    ```

  * 手动添加到 RunLoop

    ```swift
    RunLoop.current.add(timer!, forMode: .common)
    ```

  * 定时器方法实现

    ```swift
    @objc private func tick() {
        // ...
    }
    ```

##### <span id="jobs-toc-heading-210" data-jobs-toc="v2">3.12.1.2、`DispatchSourceTimer`（GCD 计时器） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ **不依赖 RunLoop**，任何队列都能准点触发；更适合“服务型”任务。
>
> 2️⃣ **必须 `resume()` 一次**（新建时是 suspended）。
>
> 3️⃣ **`leeway` 非常重要**：合适的 leeway 能显著省电。
>
> 4️⃣ **线程安全**：回调在你指定的队列上，不要在里头做重 UI；要回主线程就 `DispatchQueue.main.async {}`。
>
> 5️⃣ **取消后不可复用**：取消即废，需重建。

```swift
final class Ticker {
    private var timer: DispatchSourceTimer?

    func start() {
        let queue = DispatchQueue(label: "com.example.ticker")
        let t = DispatchSource.makeTimerSource(queue: queue)
        t.schedule(deadline: .now() + 1.0,        // 首次延迟
                   repeating: 1.0,                 // 周期
                   leeway: .milliseconds(100))     // 容忍度（省电）
        t.setEventHandler { [weak self] in
            // 后台队列执行
            self?.doWork()
        }
        t.resume()     // ⚠️ 必须 resume 一次
        timer = t
    }

    func stop() {
        timer?.cancel()  // 终止事件源
        timer = nil
    }

    private func doWork() { /* ... */ }
}
```

##### <span id="jobs-toc-heading-211" data-jobs-toc="v2">3.12.1.3、`CADisplayLink`（逐帧定时）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ **用途**：自绘动画、游戏循环、进度条平滑更新。
> 2️⃣ **不要用它** 做“每 1s 一次”的业务定时，浪费电。

```swift
class DisplayDriver {
    private var link: CADisplayLink?

    func start() {
        link = CADisplayLink(target: self, selector: #selector(step))
        // 跟随 UI 交互，用 common 模式
        link?.add(to: .main, forMode: .common)
        // iOS 15+（可选）更细的帧率范围
        // link?.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: 60)
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func step() {
        // 每帧调用；受屏幕刷新率影响
    }
}
```

##### <span id="jobs-toc-heading-212" data-jobs-toc="v2">3.12.1.4、`Combine` 的 `Timer.TimerPublisher`  <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **UIKit**

  ```swift
  import Combine

  final class VM {
      private var bag = Set<AnyCancellable>()

      func start() {
          Timer.publish(every: 1.0, on: .main, in: .common)
              .autoconnect()
              .sink { _ in
                  // 每秒触发
              }
              .store(in: &bag)
      }

      func stop() {
          bag.removeAll()
      }
  }
  ```

* **SwiftUI**

  > **特点**：响应式、易组合、和 SwiftUI 天然契合。
  > **本质**：仍受 RunLoop/队列与前台状态影响，精度 ≈ `Timer`。

  ```swift
  struct ContentView: View {
      @State private var tick = 0
      private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

      var body: some View {
          Text("tick: \(tick)")
              .onReceive(timer) { _ in
                  tick += 1
              }
      }
  }
  ```

##### <span id="jobs-toc-heading-213" data-jobs-toc="v2">3.12.1.5、[**Swift**](https://developer.apple.com/swift/)  并发的<u>软定时器</u>（`Task.sleep` / `Clock`） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **优点**：无 RunLoop 依赖；天然支持取消；写法直观。
> **注意**：这不是系统级“定时器事件源”，而是协程里“睡眠 + 循环”的模式。不要在里头做阻塞工作；需要 UI 更新就回主线程。

* 最通用写法（所有系统版本可用）

  ```swift
  final class Worker {
      private var task: Task<Void, Never>?

      func start() {
          task = Task {
              while !Task.isCancelled {
                  // 你的逻辑
                  try? await Task.sleep(nanoseconds: 1_000_000_000) // 1s
              }
          }
      }

      func stop() {
          task?.cancel()
          task = nil
      }
  }
  ```

* 使用 Clock（较新的、更语义化的 API；如果你的 Swift/OS 支持）

  ```swift
  import Foundation

  let clock = ContinuousClock()   // 不受系统时间调整影响的单调时钟

  task = Task {
      var next = clock.now
      while !Task.isCancelled {
          next += .seconds(1)
          // do work
          try? await clock.sleep(until: next)
      }
  }
  ```

#### <span id="jobs-toc-heading-214" data-jobs-toc="v2">3.12.2、精度、耗电与后台的硬约束 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **精度现实**：移动端不追求纳秒级。主线程卡顿、CPU 负载、系统省电合并都会让你**延后**。

* **省电策略**：

  - 设定 `tolerance`（Timer）或合理 `leeway`（GCD）。
  - 不要把周期设得过小（<16ms 这类除非做音视频/动画）。
  - 业务上合并任务（批处理）替代高频唤醒。

* **后台限制（iOS）**：应用进入后台，普通 Timer/GCD 事件大概率被系统挂起。需要真正后台执行，用**系统支持的后台能力**：

  - `BGTaskScheduler`（后台处理/刷新）、
  - 后台音频、VoIP、定位、蓝牙等**特定**后台模式、
  - Push/静默推送（APNs + Background Fetch）。**不要**试图用定时器“偷跑”后台——会被系统杀/限。

#### <span id="jobs-toc-heading-215" data-jobs-toc="v2">3.12.3、`RunLoop` 模式与线程模型 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **模式**：

  - `.default`：普通事件。
  - `.tracking`：滚动跟踪等交互阶段。
  - `.common`：一个“标签集合”，把定时器加入 `.common` ⇒ 在多个模式下都有效（如边滚边触发）。
  - UI 层通用建议：把定时器加入 `.common`。

* **线程**：

  - `Timer` 绑定创建它的线程的 RunLoop。子线程需要手动跑 RunLoop。
  - `DispatchSourceTimer` 绑定 `DispatchQueue`，不需要 RunLoop。

#### <span id="jobs-toc-heading-216" data-jobs-toc="v2">3.12.4、典型场景代码片段 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 倒计时（UI 安全、不卡顿）

  ```swift
  final class Countdown {
      private var remain: Int
      private var timer: DispatchSourceTimer?

      init(seconds: Int) { self.remain = seconds }

      func start(tick: @escaping (Int) -> Void, done: @escaping () -> Void) {
          let q = DispatchQueue(label: "countdown")
          let t = DispatchSource.makeTimerSource(queue: q)
          t.schedule(deadline: .now(), repeating: 1, leeway: .milliseconds(50))
          t.setEventHandler { [weak self] in
              guard let self else { return }
              if self.remain <= 0 {
                  t.cancel()
                  DispatchQueue.main.async { done() }
                  return
              }
              self.remain -= 1
              DispatchQueue.main.async { tick(self.remain) }
          }
          t.resume()
          timer = t
      }

      func stop() {
          timer?.cancel()
          timer = nil
      }
  }
  ```

* 防抖/节流（主线程）

  ```swift
  /// 防抖（debounce）：只在“停止触发后一段时间”执行
  final class Debouncer {
      private var workItem: DispatchWorkItem?

      func schedule(after delay: TimeInterval, _ block: @escaping () -> Void) {
          workItem?.cancel()
          let item = DispatchWorkItem(block: block)
          workItem = item
          DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
      }
  }
  ```

  ```swift
  /// 节流（throttle）：固定窗口内最多执行一次
  final class Throttler {
      private var lastFire: DispatchTime = .now()
      private var scheduled = false

      func call(interval: TimeInterval, _ block: @escaping () -> Void) {
          let now = DispatchTime.now()
          let delta = now.uptimeNanoseconds - lastFire.uptimeNanoseconds
          if delta >= UInt64(interval * 1_000_000_000) {
              lastFire = now
              block()
          } else if !scheduled {
              scheduled = true
              let delay = Double(UInt64(interval * 1_000_000_000) - delta) / 1_000_000_000
              DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                  guard let self else { return }
                  self.lastFire = .now()
                  self.scheduled = false
                  block()
              }
          }
      }
  }
  ```

#### <span id="jobs-toc-heading-217" data-jobs-toc="v2">3.12.5、`SwiftUI`@定时器 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **Timer + onReceive**：简单列表/倒计时 UI 用这个够了
* **`Task` + `sleep`**：在 `task { }` 里写循环，支持取消，逻辑更直
* **TimelineView**（做时间驱动的视图刷新，如表盘/秒针）比生 Timer 更语义化
* **不要在 View 里直接持有 GCD timer**；把它放到 **ViewModel**/**ObservableObject** 管理

#### <span id="jobs-toc-heading-218" data-jobs-toc="v2">3.12.6、时间来源与校正 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **系统时间 🆚 单调时钟**：用户改系统时钟可能影响基于<u>**挂钟时间**</u>的调度
  - 对抗：使用单调时间（GCD/Clock），或基于相对时间推进

* **长任务漂移**：如果每轮处理时间接近周期，漂移不可避免；控制回调里工作量，必要时异步化

* **纠偏策略**：记录基准 `Date/Instant`，每次计算“应该的下一次”而非<u>**当前时间 + 固定周期**</u>

### <span id="jobs-toc-heading-219" data-jobs-toc="v2">3.13、**`JSONDecoder`** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font color=red>**标准 JSON格式 里，JSON对象的 key 永远是字符串**</font>

* **` enum CodingKeys : String, CodingKey`** ➤ 这是一个用字符串做 key 的 **CodingKey** 集合

* `keyDecodingStrategy` 🆚 `CodingKeys`

  * `JSONDecoder().keyDecodingStrategy = .convertFromSnakeCase` 这个开关可以直接全局打开
  * 最好写 `CodingKeys`。`keyDecodingStrategy`不是万能的
  * 没写 `CodingKeys` 时：用 keyDecodingStrategy 的规则。
  * 写了 `CodingKeys`：以 `CodingKeys` 为准（你手动指定是什么就是什么）。

* 当需要让一个 `struct` 或 `class` 遵守 <font color=red>**`Codable`**</font>（即，<font color=red>**`Codable`**</font> =  `Encodable` + ` Decodable`）协议时，[**Swift**](https://developer.apple.com/swift/)  默认会做 **属性名 ⇆ JSON key** 的自动映射：

  ```swift
  /// JSONDecoder解析字段@用keyDecodingStrategy处理Json字段名和模型名不一致
  func JSONDecoder_keyDecodingStrategy(){

      let json = """
      {
        "user_id": 1,
        "user_name": "Jobs"
      }
      """.data(using: .utf8)!

      struct User: Codable {
          let userId: Int
          let userName: String
      }

      do {
          let user = try JSONDecoder()
              .bykeyDecodingStrategy(.convertFromSnakeCase) // 👈 关键
              .decode(User.self, from: json)
          print(user.userId, user.userName) // 1 Jobs true
      } catch {
          print("❌ 解析失败：\(error)")
      }
  }
  ```

* 但是有些情况

  - 你的属性名和 **JSON** 字段名 **不一样**

  - 你需要 **手动控制映射**

  - 你想 **忽略某些字段**

    ```swift
    /// JSONDecoder解析字段@用CodingKeys处理Json字段名和模型名不一致以及忽略字段（age）
    func JSONDecoder_CodingKeys(){

        let json = """
        {
          "user_id": 1,
          "user_name": "Jobs"
        }
        """.data(using: .utf8)!

        struct User: Codable {
            let userId: Int
            let userName: String
            let age: Int? = nil  // 👈 想忽略:在下面的 `enum CodingKeys: String, CodingKey` 里面不做映射,并且给予默认值（否则语法错误）
            /// 模型名 = 服务器字段名
            /// 如果属性不写在 `CodingKeys` 里，就不会被编解码
            /// 结论：最好写 CodingKeys。keyDecodingStrategy不是万能的
            enum CodingKeys: String, CodingKey {
                case userId   = "user_id"
                case userName = "user_name"
            }
        }

        do {
            let user = try JSONDecoder().decode(User.self, from: json)
            print(user.userId, user.userName) // 1 Jobs true
        } catch {
            print("❌ 解析失败：\(error)")
        }
    }
    ```

* 进阶：手动实现 `init(from:)`

  ```swift
  /// CodingKeys 也常配合手写解析
  struct Person: Codable {
      var greeting: String
      var name: String

      enum CodingKeys: String, CodingKey {
          case greeting
          case name
      }

      init(from decoder: Decoder) throws {
          let container = try decoder.container(keyedBy: CodingKeys.self)
          greeting = try container.decode(String.self, forKey: .greeting)
          name = try container.decode(String.self, forKey: .name)
      }
  }
  ```

### <span id="jobs-toc-heading-220" data-jobs-toc="v2">3.14、<font id=Subscript color=red>`Subscript`</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `subscript` = 带参数的**计算属性**，用 `[]` 语法访问。用来让自定义的类型，也能像数组 / 字典那样 `obj[...]` 取值、改值。

* 经典案例

  * 安全取`Array`

    ```swift
    extension Array {
        /// 安全读：越界返回 nil，不 crash
        subscript(safe index: Int) -> Element? {
            indices.contains(index) ? self[index] : nil
        }
    }
    ```

  * 安全取`Dictionary`.`Value`

    ```swift
    extension Dictionary {
        /// 语义化安全读：其实就是 self[key]
        subscript(safe key: Key) -> Value? {
            self[key]      // 这里会调用标准库原来的 subscript(key:)
        }
    }
    ```

  * 安全取字符`String`.`Character`

    ```swift
    public extension String {
        /// 安全取字符
        subscript(_ index: Int) -> Character? {
            guard index >= 0 && index < count else { return nil }
            let i = self.index(startIndex, offsetBy: index)
            return self[i]
        }
    }
    ```

  * 安全取`UITableViewCell`

    ```swift
    extension UITableView {
        /// 校验 IndexPath 是否在当前 tableView 的有效范围内
        private func isValid(indexPath: IndexPath) -> Bool {
            let section = indexPath.section
            let row = indexPath.row

            guard section >= 0, row >= 0 else { return false }
            guard section < numberOfSections else { return false }
            guard row < numberOfRows(inSection: section) else { return false }
            return true
        }
        /// 通过 IndexPath 安全获取 cell：越界 / 不存在 返回 nil
        subscript(safe indexPath: IndexPath) -> UITableViewCell? {
            guard isValid(indexPath: indexPath) else { return nil }
            return cellForRow(at: indexPath)
        }
        /// 通过 section / row 安全获取 cell：越界 / 不存在 返回 nil
        subscript(section s: Int, row r: Int) -> UITableViewCell? {
            let indexPath = IndexPath(row: r, section: s)
            return self[safe: indexPath]
        }
    }
    ```

  * 安全取`UICollectionViewCell`

    ```swift
    extension UICollectionView {
        /// 校验 IndexPath 是否在当前 collectionView 的有效范围内
        private func isValid(indexPath: IndexPath) -> Bool {
            let section = indexPath.section
            let item = indexPath.item

            guard section >= 0, item >= 0 else { return false }
            guard section < numberOfSections else { return false }
            guard item < numberOfItems(inSection: section) else { return false }
            return true
        }
        /// 通过 IndexPath 安全获取 cell：越界 / 不存在 返回 nil
        subscript(safe indexPath: IndexPath) -> UICollectionViewCell? {
            guard isValid(indexPath: indexPath) else { return nil }
            return cellForItem(at: indexPath)
        }
        /// 通过 section / item 安全获取 cell：越界 / 不存在 返回 nil
        subscript(section section: Int, item item: Int) -> UICollectionViewCell? {
            let indexPath = IndexPath(item: item, section: section)
            return self[safe: indexPath]
        }
    }
    ```

### <span id="jobs-toc-heading-221" data-jobs-toc="v2">3.15、<font color=red>**`inout`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> - <font color=red>**`inout`**</font> 用来 **把参数当作引用传递**（类似 **C++** 的引用 / 指针，或者 **Objc** 的 `&` 参数）
> - 默认情况下，[**Swift**](https://developer.apple.com/swift/) 的函数参数是 **值传递**，函数里修改不会影响外部
> - 用 <font color=red>**`inout`**</font> 修饰后，函数里修改的就是外部变量本身

#### <span id="jobs-toc-heading-222" data-jobs-toc="v2">3.15.1、基本用法 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 为什么要写 `&`
> - [**Swift**](https://developer.apple.com/swift/) 很强调安全性，不允许你<u>无意中</u>把一个值传进去就被函数改掉。
> - `&` 是一个 **显式标记**，告诉编译器和读代码的人：⚠️ 这个函数会修改传进去的值。

```swift
func addTen(to number: inout Int) {
    number += 10
}

var value = 5
addTen(to: &value)   // 传参时要加 & 符号
print(value)         // 15
```

#### <span id="jobs-toc-heading-223" data-jobs-toc="v2">3.15.2、[**参数传递的比较**](#普通参数传递🆚inout参数传递) <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-224" data-jobs-toc="v2">3.15.3、<font color=red>**`inout`**</font>的限制 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 只能传变量，不能传常量 / 字面量

  ```swift
  var a = 10
  addTen(to: &a)   // ✅ OK

  addTen(to: &5)   // ❌ 报错：不能直接传字面量
  ```

* **不能默认值**（比如 `inout Int = 0` 这种写法不行）

* **不能和可变参数 `...` 一起用**

#### <span id="jobs-toc-heading-225" data-jobs-toc="v2">3.15.4、使用场景 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 交换两个变量

  ```swift
  func mySwap<T>(_ a: inout T, _ b: inout T) {
      let tmp = a
      a = b
      b = tmp
  }

  var x = 1, y = 2
  mySwap(&x, &y)
  print(x, y) // 2 1
  ```

* 原地修改集合

  ```swift
  func doubleAll(_ numbers: inout [Int]) {
      for i in numbers.indices {
          numbers[i] *= 2
      }
  }

  var list = [1, 2, 3]
  doubleAll(&list)
  print(list)  // [2, 4, 6]

  ```

#### <span id="jobs-toc-heading-226" data-jobs-toc="v2">3.15.5、底层理解 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> `inout` 本质上是 **Copy-In Copy-Out**：

- 调用时，把变量的地址传进函数。
- 函数内部操作的是临时引用。
- 函数返回时，把修改同步回原变量。

所以它比真正的<u>**指针**</u>安全一些，但语义上等价于<u>**引用传递**</u>

### <span id="jobs-toc-heading-227" data-jobs-toc="v2">3.16、[**Swift**](https://developer.apple.com/swift/) 数值类型 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-228" data-jobs-toc="v2">3.16.1、整数类型（内建） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 来源：**[Swift](https://developer.apple.com/swift/) 标准库 (Swift Standard Library)**

* 有符号整数 (signed)
  * `Int`：默认整数类型（和平台位宽一致，32 位系统上就是 32 位，64 位系统上就是 64 位）
  * `Int8`：8 位，范围 -128 ~ 127
  * `Int16`：16 位，范围 -32,768 ~ 32,767
  * `Int32`：32 位，范围 -2,147,483,648 ~ 2,147,483,647
  * `Int64`：64 位，范围 -9,223,372,036,854,775,808 ~ 9,223,372,036,854,775,807
* 无符号整数 (unsigned)
  * `UInt`：**和平台位宽一致**
  * `UInt8`：0 ~ 255
  * `UInt16`：0 ~ 65,535
  * `UInt32`：0 ~ 4,294,967,295
  * `UInt64`：0 ~ 18,446,744,073,709,551,615

#### <span id="jobs-toc-heading-229" data-jobs-toc="v2">3.16.2、浮点数类型（内建） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 来源：[**Swift**](https://developer.apple.com/swift/) **标准库 (Swift Standard Library)**
>
> [**Swift**](https://developer.apple.com/swift/) 遵循 **IEEE 754** 标准

* `Float`：32 位浮点数（约 6 位十进制精度）
* `Double`：64 位浮点数（约 15 位十进制精度）
* `Float16`：16 位半精度浮点数（精度低，常用于图形/机器学习优化）
* `Float80`：80 位扩展精度浮点数（仅在某些平台可用，比如 **macOS** 的 `x86_64`；**Apple Silicon** 上已经没有）

#### <span id="jobs-toc-heading-230" data-jobs-toc="v2">3.16.3、其他数值相关类型 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `Decimal`（来自 **`Foundation`**）：高精度十进制浮点数，常用于金融/货币计算，避免 `Double` 的精度误差。
* `NSNumber`（来自 **`Foundation`**，**Objc** 桥接）：可以包装 **Int**、**Float**、**Double**、**Bool** 等。
* `CGFloat`（来自 **CoreGraphics**）：<font color=red>**在 32 位平台是 `Float`，在 64 位平台是 `Double`，常用于 UI 框架。**</font>

#### <span id="jobs-toc-heading-231" data-jobs-toc="v2">3.16.4、特殊类型 / 标记 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `Bool`：严格来说不是数值类型，但只有 `true` / `false`，底层存储为 1 bit/1 byte。
* `Character`、`UnicodeScalar` 虽然能转成数值（`asciiValue` / `value`），但不算数值类型。
* `SIMD` 向量类型（`SIMD2<Float>`、`SIMD4<Double>` 等）：Apple 针对并行计算/Metal 提供的数值向量。

### <span id="jobs-toc-heading-232" data-jobs-toc="v2">3.17、<font id=swift关键字用作变量名>[**Swift**](https://developer.apple.com/swift/)关键字用作变量名</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 将[**Swift**](https://developer.apple.com/swift/)关键字用反引号包起来

```swift
let `class` = "Jobs"
print(`class`)   // 输出 "Jobs"
```

### <span id="jobs-toc-heading-233" data-jobs-toc="v2">3.18、[**Swift**](https://developer.apple.com/swift/)方法的重载 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 在 [**Swift**](https://developer.apple.com/swift/) 里，只要 **方法签名（方法名 + 参数标签 + 参数类型）不同**，就可以视为不同的方法，不会冲突。

```swift
func resizableImage(edge: UIEdgeInsets = UIEdgeInsets(top: 10.h,
                                                      left: 20.w,
                                                      bottom: 10.h,
                                                      right: 20.w)) -> UIImage {
    return self.resizableImage(
        withCapInsets: edge,
        resizingMode: .stretch
    )
}
```

### <span id="jobs-toc-heading-234" data-jobs-toc="v2">3.19、[**Swift**](https://developer.apple.com/swift/).<font color=red>**extension**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **能做的事**：
>
> * 添加 **计算属性**（不能加存储属性）
> * 添加 **方法**（实例方法、静态方法）
> * 添加 **下标**
> * 添加 **嵌套类型**
> * 添加 **协议适配**
>
> **能做的事**：
>
> * 不能加存储属性
> * 不能 <font color=red>**@override**</font>

#### <span id="jobs-toc-heading-235" data-jobs-toc="v2">3.19.1、[**Swift**](https://developer.apple.com/swift/).<font color=red>**extension**</font>的基本使用 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> [**Swift**](https://developer.apple.com/swift/) 里面 <font color=red>**extension**</font> 可以加在任何类型上，不局限于类（<font color=red>**class**</font>），也可以是 <font color=red>**struct**</font>、<font color=red>**enum**</font>、甚至 <font color=red>**protocol**</font>

* **class**

  ```swift
  class Dog {
      var name: String
      init(name: String) { self.name = name }
  }

  extension Dog {
      func bark() { print("\(name) is barking!") }
  }

  let d = Dog(name: "Buddy")
  d.bark()  // Buddy is barking!
  ```

* **struct**

  ```swift
  struct Point {
      var x: Double
      var y: Double
  }

  extension Point {
      var distance: Double {
          sqrt(x * x + y * y)
      }
  }

  let p = Point(x: 3, y: 4)
  print(p.distance)  // 5.0

  ```

* **enum**

  ```swift
  enum Direction {
      case north, south, east, west
  }

  extension Direction {
      var description: String {
          switch self {
          case .north: return "⬆️"
          case .south: return "⬇️"
          case .east:  return "➡️"
          case .west:  return "⬅️"
          }
      }
  }

  print(Direction.north.description)  // ⬆️
  ```

* **protocol**

  ```swift
  protocol Flyable {
      func fly()
  }

  // 提供默认实现（伪继承）
  extension Flyable {
      func fly() {
          print("Default flying...")
      }
  }

  struct Bird: Flyable {}
  Bird().fly()  // Default flying...
  ```

#### <span id="jobs-toc-heading-236" data-jobs-toc="v2">3.19.2、[**Swift**](https://developer.apple.com/swift/).<font color=red>**extension**</font>的限制使用 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> ```swift
> extension <类型> where <条件> {
>     // 只有满足条件时才生效的方法 / 属性
> }
> ```

* 扩展只对 `String?` 生效，`Int?` 就不能用

  ```swift
  extension Optional where Wrapped == String {
      var isEmptyOrNil: Bool {
          return self?.isEmpty ?? true
      }
  }

  let a: String? = nil
  print(a.isEmptyOrNil)  // true

  let b: String? = ""
  print(b.isEmptyOrNil)  // true
  ```

### <span id="jobs-toc-heading-237" data-jobs-toc="v2">3.20、返回类对象 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **Objc**写法

  ```objective-c
  UITableViewCell.class
  ```

* [**Swift**](https://developer.apple.com/swift/)写法

  ```swift
  UITableViewCell.self
  ```

### <span id="jobs-toc-heading-238" data-jobs-toc="v2">3.21、[**Swift**](https://developer.apple.com/swift/).**Actor**（高阶用法） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> ➤ `class` 是多线程「共享内存，自己小心加锁」
>  ➤ `actor` 是「默认不共享内存，[**Swift**](https://developer.apple.com/swift/)  编译器帮你保证不会同时访问」

* **Actor** 是什么？

  * **Actor = 一种引用类型（像 class 一样），但默认是线程安全的。**（[**Swift**](https://developer.apple.com/swift/) 5.5 引入）

  * 它和 `class` 一样是**引用类型**，有 `init`，可以继承协议，甚至也能继承 `NSObject`

  * **内部状态隔离**

    - `actor` 的存储属性不能被外部直接并发访问，访问时必须通过 `await`。
    - 编译器会强制你写 `await`，防止误用。

  * **非隔离方法 (`nonisolated`)**

    > 如果方法内部没有访问受保护的状态，可以标记为 `nonisolated`，这样外部调用时就不需要 `await`：

    ```swift
    actor Logger {
        nonisolated func version() -> String {
            "1.0"
        }
    }
    print(Logger().version())  // 不需要 await
    ```

  * 但它的关键特性是：
    - **内部状态是受保护的**，只能在同一个「执行上下文」里访问，避免多线程数据竞争
    - **通过异步消息传递来隔离并发访问**

  * <font color=red>**`@MainActor`**</font>

    > 特殊的 actor，保证代码在主线程执行

    ```swift
    @MainActor
    class ViewModel {
        func updateUI() {
            // 一定在主线程
        }
    }
    ```

* [**和类的区别**](#Actor🆚Class)

* 使用场景

  * **如果你写的 App 逻辑都在主线程（比如常规 UI 逻辑），可能一辈子用不到 `actor`**
  * 但如果你写 **网络请求层、数据库层、后台任务、并发算法**，`actor` 就能替代锁和队列，大幅降低线程安全的复杂度
  * 需要保证 **线程安全** 的全局共享对象（计数器、缓存、数据库 session）
  * 替代手动加锁的场景
  * **iOS.SwiftUI**里常用来保证 UI 更新一定在主线程

* 基本用法

  ```swift
  actor Counter {
      private var value = 0

      func increment() {
          value += 1
      }

      func getValue() -> Int {
          value
      }
  }
  ```

  ```swift
  let counter = Counter()

  // actor 的方法默认是隔离的，要用 await
  Task {
      await counter.increment()
      let v = await counter.getValue()
      print(v)
  }
  ```

### <span id="jobs-toc-heading-239" data-jobs-toc="v2">3.22、<font color=red>**@available**</font> 的使用示例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-240" data-jobs-toc="v2">3.22.1、基本语法 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
@available(平台名称 版本号, introduced: 引入版本, deprecated: 弃用版本, obsoleted: 废弃版本, message: "提示信息")
```

| 平台名称 | 说明           |
| -------- | -------------- |
| iOS      | 适用于 iOS     |
| macOS    | 适用于 macOS   |
| tvOS     | 适用于 tvOS    |
| watchOS  | 适用于 watchOS |
| *        | 适用于所有平台 |

#### <span id="jobs-toc-heading-241" data-jobs-toc="v2">3.22.2、常见写法示例 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 指定可用平台和版本

  ```swift
  @available(iOS 15.0, *)
  func useModernAPI() {
      print("仅在 iOS 15.0+ 可用")
  }
  ```

* 多平台版本分别声明

  ```swift
  @available(iOS 15.0, macOS 12.0, *)
  func crossPlatformFeature() {
      print("多平台版本要求")
  }
  ```

* 弃用（**`Deprecated`**）和废弃（**`Obsoleted`**）

  * 编译器会警告：“已弃用，请改用 newAPI()”。

    ```swift
    @available(iOS, deprecated: 16.0, message: "请改用 newAPI()")
    func oldAPI() {
        print("旧方法")
    }
    ```

  * `obsoleted` 会导致 **编译错误**（无法再使用）。

    ```swift
    @available(iOS, obsoleted: 18.0, message: "此方法在 iOS 18 后不可用")
    func removedAPI() {}
    ```

* 同时指定 **`introduced`** / **`deprecated`** / **`obsoleted`**

  ```swift
  @available(iOS, introduced: 13.0, deprecated: 17.0, obsoleted: 18.0, message: "请迁移到新版本接口")
  func lifecycleAPI() {
      print("生命周期管理API")
  }
  ```

* 仅标记弃用信息

  ```swift
  @available(*, deprecated, message: "不再推荐使用")
  func legacyFunc() {}
  ```

* 限定某平台不可用

  ```swift
  /// 在 macOS 环境下编译会直接报错。
  @available(macOS, unavailable)
  func iOSOnlyFeature() {
      print("此功能仅支持 iOS，不支持 macOS")
  }
  ```

* 结合 <font color=red>#available</font> 动态判断

  ```swift
  if #available(iOS 17.0, *) {
      useModernAPI()
  } else {
      useLegacyAPI()
  }
  ```

* 标记类或结构体

  ```swift
  @available(iOS 16.0, *)
  class ModernViewController: UIViewController {
      // ...
  }
  ```

### <span id="jobs-toc-heading-242" data-jobs-toc="v2">3.23、嵌套定义 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-243" data-jobs-toc="v2">3.23.1、嵌套 <font color=red>class</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
class Outer {
    class Inner {
        func say() {
            print("👋 Inner class")
        }
    }
}

// 使用：
let inner = Outer.Inner()
inner.say()
```

#### <span id="jobs-toc-heading-244" data-jobs-toc="v2">3.23.2、嵌套 <font color=red>struct</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
struct Container {
    struct Item {
        let name: String
    }
}

// 使用：
let i = Container.Item(name: "🍎 Apple")
print(i.name)
```

#### <span id="jobs-toc-heading-245" data-jobs-toc="v2">3.23.3、嵌套 <font color=red>enum</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
class DownloadManager {
    enum Status {
        case idle
        case downloading
        case finished
    }
}

// 使用：
let s: DownloadManager.Status = .downloading
print("状态：\(s)")
```

#### <span id="jobs-toc-heading-246" data-jobs-toc="v2">3.23.4、嵌套 <font color=red>protocol</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
class Player {
    protocol Delegate {
        func didScore(points: Int)
    }
}
```

> ```swift
> class Coach: Player.Delegate {
>      func didScore(points: Int) {
>          print("👏 Scored \(points)")
>      }
> }
> ```

#### <span id="jobs-toc-heading-247" data-jobs-toc="v2">3.23.5、嵌套 <font color=red>actor</font>（[**Swift**](https://developer.apple.com/swift/) 5.5+）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
class DataCenter {
    actor Storage {
        private var data: [String: String] = [:]

        func save(key: String, value: String) {
            data[key] = value
        }
    }
}

// 使用：
let s = DataCenter.Storage()
Task {
    await s.save(key: "name", value: "Jobs")
}
```

#### <span id="jobs-toc-heading-248" data-jobs-toc="v2">3.23.6、嵌套 <font color=red>func</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func outer() {
    func inner(_ text: String) {
        print("💬", text)
    }

    inner("Hello from inner function")
}

outer()
```

#### <span id="jobs-toc-heading-249" data-jobs-toc="v2">3.23.7、🚫不支持嵌套的（仅备注）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func badExample() {
    // ❌ 以下会报错：
    // class Inner {}     // ❌ 不能定义类
    // struct S {}        // ❌ 不能定义结构体
    // enum E {}          // ❌ 不能定义枚举
}
```

### <span id="jobs-toc-heading-250" data-jobs-toc="v2">3.24、<font color=red>`typealias`</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* ```swift
  func example() {
      typealias IntHandler = (Int) -> Void

      func run(handler: IntHandler) {
          handler(42)
      }

      run { print("🎯 \($0)") }
  }

  example()
  ```

* ```swift
  struct Network {
      typealias Completion = (Bool) -> Void

      func request(done: Completion) {
          done(true)
      }
  }

  // 使用：
  Network().request { success in
      print("✅ 成功: \(success)")
  }
  ```

### <span id="jobs-toc-heading-251" data-jobs-toc="v2">3.25、编译器（方法过期）警告抑制 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
@available(iOS, introduced: 2.0, obsoleted: 13.0)
@available(*, deprecated, message: "Use UIWindowScene.keyWindow instead on iOS 13+")
public func legacyKeyWindowPreiOS13() -> UIWindow? {
    return UIApplication.shared.keyWindow ?? UIApplication.shared.windows.first
}
```

### <span id="jobs-toc-heading-252" data-jobs-toc="v2">3.26、按钮的配置项 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 在**Objc**里面，按钮的配置项`UIButtonConfiguration`是专门以类的形式出现的

  > ```objective-c
  > UIKIT_EXTERN API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
  > @interface UIButtonConfiguration : NSObject <NSCopying, NSSecureCoding>
  > /// TODO
  > @end
  > ```

* 而在[**Swift**](https://developer.apple.com/swift/)里面，按钮的配置项`UIButton.Configuration`是以类的内部结构体的形式出现的

  > ```swift
  > @available(iOS 15.0, tvOS 15.0, *)
  > @available(watchOS, unavailable)
  > extension UIButton {
  >     public struct Configuration : Hashable {/*TODO*/}
  > }
  > ```

  ```swift
  UIButton(type: .system).byConfiguration { c in
      c = UIButton.Configuration.filled()
          .byTitle(title)
          .byImage(image)
          .byImagePadding(8)
          .byBaseForeground(.white)
          .byBaseBackground(.systemBlue)
          .byTitleAlignment(.center)
          .byContentInsets(.init(top: 8, leading: 12, bottom: 8, trailing: 12))
  }
  ```

### <span id="jobs-toc-heading-253" data-jobs-toc="v2">3.27、iOS模拟器剔除 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
#if targetEnvironment(simulator)
/// TODO
#else
/// TODO
#endif
```

### <span id="jobs-toc-heading-254" data-jobs-toc="v2">3.28、<font color=red>**guard** 🆚 **if**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 1️⃣ `guard` 后面需要的是**布尔条件**或**可选绑定**，而不是对象本身；
>
> 2️⃣ `guard ... else { ... }` 的 `else` 分支里**必须提前退出当前作用域**（`return/throw/continue/break`），不能在里头“赋个默认值然后继续”。

#### <span id="jobs-toc-heading-255" data-jobs-toc="v2">3.28.1、参入校验 + 早退出 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func pay(_ amount: Decimal?) {
    guard let amount, amount > 0 else {
        showToast("金额非法")
        return
    }
    doPay(amount)
}
```

```objective-c
- (void)pay:(NSDecimalNumber *)amount {
    if (!amount || [amount compare:@0] != NSOrderedDescending) {
        [self showToast:@"金额非法"];
        return;
    }
    [self doPay:amount];
}
```

#### <span id="jobs-toc-heading-256" data-jobs-toc="v2">3.28.2、Optional 绑定 🆚 判空取值 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
guard let user = user else { return }
print(user.name)
```

```objective-c
if (!user) return;
NSLog(@"%@", user.name);
```

#### <span id="jobs-toc-heading-257" data-jobs-toc="v2">3.28.3、多条件拍平（减少嵌套）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func submit(token: String?, payload: Data?) {
    guard let token, !token.isEmpty else { return }
    guard let payload, !payload.isEmpty else { return }
    send(token: token, payload: payload)
}
```

```objective-c
- (void)submitWithToken:(NSString *)token payload:(NSData *)payload {
    if (!token.length) return;
    if (!payload.length) return;
    [self sendWithToken:token payload:payload];
}
```

#### <span id="jobs-toc-heading-258" data-jobs-toc="v2">3.28.4、循环中过滤（continue/break）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
for item in items {
    guard item.isValid else { continue }
    process(item)
}
```

```objective-c
for (Item *item in items) {
    if (!item.isValid) { continue; }
    [self process:item];
}
```

#### <span id="jobs-toc-heading-259" data-jobs-toc="v2">3.28.5、有则用传入、无则默认 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
let request = withdraw ?? JXWalletWithdrawRequest()
```

```objective-c
JXWalletWithdrawRequest *request = withdraw ?: [JXWalletWithdrawRequest new]; // GNU 扩展
// 或标准三目：withdraw ? withdraw : [JXWalletWithdrawRequest new];
```

#### <span id="jobs-toc-heading-260" data-jobs-toc="v2">3.28.6、抛错/失败即退出 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func load(path: String?) throws -> Data {
    guard let path, !path.isEmpty else { throw LoadError.missingPath }
    return try Data(contentsOf: URL(fileURLWithPath: path))
}
```

```objective-c
- (NSData *)load:(NSString *)path error:(NSError **)error {
    if (!path.length) {
        if (error) *error = [NSError errorWithDomain:@"Load" code:1 userInfo:nil];
        return nil;
    }
    return [NSData dataWithContentsOfFile:path];
}
```

#### <span id="jobs-toc-heading-261" data-jobs-toc="v2">3.28.7、 初始化流程中的“守卫” <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
init?(config: Config?) {
    guard let c = config, c.isValid else { return nil }
    self.config = c
}
```

```objective-c
- (instancetype)initWithConfig:(Config *)config {
    if (self = [super init]) {
        if (!config || !config.isValid) return nil;
        _config = config;
    }
    return self;
}
```

#### <span id="jobs-toc-heading-262" data-jobs-toc="v2">3.28.8、清理/收尾（<font color=red>**`defer`**</font> 对比） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func work() {
    open()
    defer { close() }              // 无论中间 guard 提前 return 与否都会执行
    guard ready else { return }
    run()
}
```

```objective-c
- (void)work {
    [self open];
    @try {
        if (!self.ready) return;
        [self run];
    }
    @finally {
        [self close];
    }
}
```

### <span id="jobs-toc-heading-263" data-jobs-toc="v2">3.29、<font color=red>**`as`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-264" data-jobs-toc="v2">3.29.1、<font color=red>**`as`**</font> ➤ 编译期**上转型/桥接/字面量定型** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **上转型**（子 → 父/协议）：总是安全、无需运行时检查。

  ```swift
  let btn: UIButton = UIButton()
  let view: UIView = btn as UIView        // 子类到父类
  let p: UIAppearance = btn as UIAppearance // 遵循的协议
  ```

* **桥接到 ObjC/Foundation 类型**：

  ```swift
  let s: String = "hi"
  let ns: NSString = s as NSString        // Swift ↔︎ ObjC 桥接
  ```

* **把字面量/泛型值定型**：

  ```swift
  let x = 1 as Double                     // 指定字面量类型
  let any: Any = btn as Any
  ```

#### <span id="jobs-toc-heading-265" data-jobs-toc="v2">3.29.2、<font color=red>**`as?`**</font> ➤ **可选向下转型**，失败返回 `nil` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
let v: UIView = UIButton()
let b1 = v as? UIButton                 // Optional<UIButton>
let b2 = v as? UILabel                  // nil
if let button = b1 { button.setTitle("OK", for: .normal) }
```

#### <span id="jobs-toc-heading-266" data-jobs-toc="v2">3.29.3、<font color=red>**`as!`**</font> ➤ **强制向下转型**，失败崩溃 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 只有在你**百分百**确定类型时才用；否则用 <font color=red>**`as?`**</font>：

```swift
let v: UIView = UIButton()
let b = v as! UIButton                  // 若不是 UIButton 会崩溃
```

### <span id="jobs-toc-heading-267" data-jobs-toc="v2">3.30、<font color=red>**`defer`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> <font color=red>**`defer`**</font> = **作用域退出时必执行的收尾代码（栈式执行）**
> 类似 `finally`，但更严格、与作用域强绑定

#### <span id="jobs-toc-heading-268" data-jobs-toc="v2">3.30.1、核心语义（必须掌握） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **触发时机**：离开“当前作用域”时执行

  * 函数 / `init` / `deinit`
  * `do` 块
  * 循环体

* **无论路径都会执行**：

  * 正常结束 ✅
  * `return` ✅
  * `throw` ✅
  * `break / continue` ✅

* **执行顺序（重点）**：

  > **后注册 → 先执行（LIFO，栈）**

```swift
defer { print("A") }
defer { print("B") }
defer { print("C") }

// 输出：C → B → A
```

#### <span id="jobs-toc-heading-269" data-jobs-toc="v2">3.30.2、作用域绑定（非常关键） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> <font color=red>**`defer`**</font> 绑定的是“最近的作用域”，不是整个函数

```swift
func f() {
    defer { print("A") }       // 退出 f 时执行

    do {
        defer { print("B") }   // 退出 do 时执行（更早）
        return
    }
}
```

```swift
// 输出：B → A（内层先退出）
```

#### <span id="jobs-toc-heading-270" data-jobs-toc="v2">3.30.3、变量捕获（容易误解） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> <font color=red>**`defer`**</font> 中变量是“执行时取值”，不是注册时

```swift
var x = 1

defer { print(x) }

x = 2
// 输出：2
```

✅ 如果需要“快照”

```swift
let snapshot = x
defer { print(snapshot) }
```

#### <span id="jobs-toc-heading-271" data-jobs-toc="v2">3.30.4、async 场景（现代 Swift 必会） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
func work() async {
    let t = Task { await poll() }

    defer { t.cancel() }

    await use()
}
```

👉 常见用途：

* 任务取消
* 资源释放
* loading / HUD 收尾

⚠️ 限制：

* <font color=red>**`defer`**</font> 本身不能 `async / throws`
* 但可以写：

```swift
defer {
    try? something()
}
```

#### <span id="jobs-toc-heading-272" data-jobs-toc="v2">3.30.5、不会执行的情况 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

以下情况 <font color=red>**`defer`**</font> **不会执行**：

* `fatalError()`
* `preconditionFailure()`
* `abort()`
* 进程被杀

```swift
func crash() {
    defer { print("❌ 不会执行") }
    fatalError("boom")
}
```

#### <span id="jobs-toc-heading-273" data-jobs-toc="v2">3.30.6、⚠️ 最大坑：作用域错位（异步 / 逃逸闭包） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> <font color=red>**`defer`**</font> 只跟“当前作用域”绑定，不会等待异步

❌ 错误示例

```swift
func fetch() {
    let conn = Connection()

    defer { conn.close() }            // 函数结束就执行

    URLSession.shared.dataTask(with: url) { _,_,_ in
        use(conn)                     // ❌ conn 可能已关闭
    }.resume()
}
```

👉 问题本质：

> `defer` 跟函数走，不跟异步任务走

✅ 正确做法

✔️ 绑定到 async 作用域

```swift
func fetchBetter() async throws -> Data {
    let conn = Connection()
    defer { conn.close() }

    return try await conn.request()
}
```

✔️ 或绑定到闭包内部

```swift
URLSession.shared.dataTask(with: url) { _,_,_ in
    let conn = Connection()
    defer { conn.close() }

    // ...
}.resume()
```

#### <span id="jobs-toc-heading-274" data-jobs-toc="v2">3.30.7、锁 & 并发（经典误用） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

❌ 错误：锁提前释放

```swift
lock.lock()
defer { lock.unlock() }

DispatchQueue.global().async {
    work() // ❌ 已经 unlock
}
```

✅ 正确方式

✔️ 非逃逸闭包

```swift
lock.lock()
defer { lock.unlock() }

block()
```

✔️ 锁放进闭包

```swift
DispatchQueue.global().async {
    lock.lock()
    defer { lock.unlock() }

    work()
}
```

✔️ 更推荐（现代写法）

* 串行队列
* actor（彻底避免锁）

#### <span id="jobs-toc-heading-275" data-jobs-toc="v2">3.30.8、性能注意（热路径） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> <font color=red>**`defer`**</font> 很轻，但不是 0 成本

❌ 高频循环中滥用

```swift
for x in xs {
    defer { ... } // 每次都会注册
}
```

✅ 优化方式

```swift
for x in xs {
    do {
        acquire()
        defer { release() }
        work(x)
    }
}
```

#### <span id="jobs-toc-heading-276" data-jobs-toc="v2">3.30.9、使用建议（工程实践） <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

优先使用在：

* **资源释放**：文件 / 连接 / 句柄

* **状态恢复**：loading / UI 状态

* **对称操作**：lock / unlock

#### <span id="jobs-toc-heading-277" data-jobs-toc="v2">3.30.10、一句话总结 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> <font color=red>**`defer`**</font> = **作用域级 finally + 栈式收尾机制**

### <span id="jobs-toc-heading-278" data-jobs-toc="v2">3.31、**`UIAlertController`** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `UIAlertController`内置输入框

  ```swift
  @available(iOS 8.0, *)
  @MainActor open class UIAlertController : UIViewController {
      public convenience init(title: String?, message: String?, preferredStyle: UIAlertController.Style)
      open func addAction(_ action: UIAlertAction)
      open var actions: [UIAlertAction] { get }
      @available(iOS 9.0, *)
      open var preferredAction: UIAlertAction?
      open func addTextField(configurationHandler: ((UITextField) -> Void)? = nil) // ✅
      open var textFields: [UITextField]? { get } // ✅
      open var title: String?
      open var message: String?
      open var preferredStyle: UIAlertController.Style { get }
      @available(iOS 16.0, *)
      open var severity: UIAlertControllerSeverity
  }
  ```

### <span id="jobs-toc-heading-279" data-jobs-toc="v2">3.32、**`NSProxy`** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* [**Swift**](https://developer.apple.com/swift/) 里没有原生的 `NSProxy`，也不能用纯 [**Swift**](https://developer.apple.com/swift/) 去继承/实现 `NSProxy`

### <span id="jobs-toc-heading-280" data-jobs-toc="v2">3.33、**Foundation**.<font color=red>**`Decimal`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **十进制高精度** 的数值类型，用来避免 `Double/Float` 的二进制浮点误差，**非常适合金额/财务**等需要精确小数的场景。

#### <span id="jobs-toc-heading-281" data-jobs-toc="v2">3.33.1、为啥不用 `Double`？<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `Double/Float` 是二进制浮点，像 0.1、0.2 在二进制里是无限小数，会有误差：

  ```swift
  print(0.1 + 0.2 == 0.3) // false
  ```

* `Decimal` 用十进制存小数，**不损精度**，能达到预期：

  ```swift
  import Foundation

  let a = Decimal(string: "0.1")!
  let b = Decimal(string: "0.2")!
  print(a + b == Decimal(string: "0.3")!) // true
  ```

#### <span id="jobs-toc-heading-282" data-jobs-toc="v2">3.33.2、与 `NSDecimalNumber` 的关系 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `NSDecimalNumber` 是 `Decimal` 的 `Objc` 包装类，功能相近；在需要 `NSNumber`/`ObjC` 互操作时会用到。
* 在纯 [**Swift**](https://developer.apple.com/swift/) 里，优先用 `Decimal` + 运算符重载，简洁。

#### <span id="jobs-toc-heading-283" data-jobs-toc="v2">3.33.3、<font color=red>**实战建议**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 金额/汇率、发票税：**用 `Decimal`**，别用 `Double`
* 与后端交互：**用字符串传小数**（如 `"123.45"`），[**Swift**](https://developer.apple.com/swift/) 端 `Decimal(string:)` 解析，零损失

### <span id="jobs-toc-heading-284" data-jobs-toc="v2">3.34、[**Swift**](https://developer.apple.com/swift/) 随机 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font color=red>[**Swift**](https://developer.apple.com/swift/) 随机协议</font>

  > 1️⃣ [**Swift**](https://developer.apple.com/swift/) 的随机体系是基于 `RandomNumberGenerator` 协议
  >
  > 2️⃣ [**Swift**](https://developer.apple.com/swift/) 标准库默认`SystemRandomNumberGenerator`。系统级 CSPRNG（加密强度足够，**对大多数场景足够安全**，一般不可复现）

  * ```swift
    /// Swift/Misc$SYSTEM_DIRRandomNumberGenerator
    @frozen public struct SystemRandomNumberGenerator : RandomNumberGenerator, Sendable {
        @inlinable public init()
        @inlinable public mutating func next() -> UInt64
        @inlinable public mutating func next<T>() -> T where T : FixedWidthInteger, T : UnsignedInteger
        @inlinable public mutating func next<T>(upperBound: T) -> T where T : FixedWidthInteger, T : UnsignedInteger
    }
    ```

  * 概率随机布尔

    * **返回值**：`true` 或 `false`，概率各 **50%**

      ```swift
      Bool.random()
      ```

    * 带自定义概率的随机布尔

      ```swift
      extension Bool {
          static func random(probability p: Double) -> Bool {
              precondition(0...1 ~= p)
              return Double.random(in: 0...1) < p
          }
      }

      Bool.random(probability: 0.2)  // 约 20% 为 true
      ```

    * 指定随机源

      ```swift
      var rng = SystemRandomNumberGenerator()
      let v = Bool.random(using: &rng)
      ```

* <font color=red>[**Swift**](https://developer.apple.com/swift/) 随机源</font>

  * C 层/系统函数

    * ```c
      arc4random() / arc4random_buf() / arc4random_uniform(_:)
      ```

  * <font id=GameplayKit>**`GameplayKit`**</font>（适合游戏/仿真，非安全）

    * `GKLinearCongruentialRandomSource(seed:)`（轻量、快、可复现）
    * `GKMersenneTwisterRandomSource(seed:)`（质量更好、可复现）
    * `GKARC4RandomSource(seed:)`（已不推荐做安全用途）

    ```swift
    import GameplayKit

    struct GKAdapter: RandomNumberGenerator {
        private let src: GKRandom
        init(_ src: GKRandom) { self.src = src }
        mutating func next() -> UInt64 {
            // 组合两个 32-bit 来凑 64-bit
            let hi = UInt64(bitPattern: Int64(src.nextInt()))
            let lo = UInt64(bitPattern: Int64(src.nextInt()))
            return (hi << 32) ^ lo
        }
    }

    // 用法
    var gk = GKAdapter(GKMersenneTwisterRandomSource(seed: 12345))
    let v = Int.random(in: 0..<1000, using: &gk)
    ```

  * **`CryptoKit`**

    * 如果是**严格的密码学用途**，优先用 **`CryptoKit`**
    * 如果是**严格的密码学用途**，优先用 **`CryptoKit`**
    * 但 **`CryptoKit`** 本身不是通用 RNG

  * `Security` 框架（底层 CSPRNG）：`SecRandomCopyBytes`系统 CSPRNG，拿原始字节

    ```swift
    import Security
    // MARK: - 安全随机字节（密码学/密钥材料）
    /// 每次调用都向系统的 CSPRNG（加密安全随机数发生器）要 8 个字节，拼成一个 UInt64 返回
    /// 这比伪随机（LCG、梅森旋转）更难预测，适合密钥、nonce、token、盐等安全场景
    struct SecureRNG: RandomNumberGenerator {
        mutating func next() -> UInt64 {
            var x: UInt64 = 0
            let ok = withUnsafeMutableBytes(of: &x) {
                SecRandomCopyBytes(kSecRandomDefault, $0.count, $0.baseAddress!)
            } == errSecSuccess
            precondition(ok, "SecRandomCopyBytes failed")
            return x
        }
    }
    // MARK: - 用法
    var sec = SecureRNG()
    /// 用这个安全 RNG 生成一个 64 位的随机整数 token。范围是整个 UInt64 可表示的区间。
    /// 生成登录/重置链接的一次性 token
    /// 随机盐值（password hashing）
    /// 协议里的nonce/IV（注意很多密码库有专门 API，更推荐直接用它们）
    /// 任何需要不可预测随机性的地方
    let token = UInt64.random(in: .min... .max, using: &sec)
    ```

### <span id="jobs-toc-heading-285" data-jobs-toc="v2">3.35、Task <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 函数本身就只在主线程用（推荐）

  ```swift
  @MainActor
  func toastBy(_ string: String) {
      JobsToast.show(
          text: string,
          config: JobsToast.Config()
              .byBackgroundColor(.systemGreen.withAlphaComponent(0.9))
              .byCornerRadius(12)
      )
  }
  ```

* 允许任意线程调用这个方法

  ```swift
  func toastBy(_ string: String) {
      Task { @MainActor in
          JobsToast.show(
              text: string,
              config: JobsToast.Config()
                  .byBackgroundColor(.systemGreen.withAlphaComponent(0.9))
                  .byCornerRadius(12)
          )
      }
  }
  ```

### <span id="jobs-toc-heading-286" data-jobs-toc="v2">3.36、溢出运算符 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 通俗释义（加减乘法同源）

  ```swift
  let x: UInt8 = 0
  let y = x - 1   // ❌ 运行时直接崩溃：整数溢出
  ```

  ```swift
  let x: UInt8 = 0
  let y = x &- 1  // ✅ y == 255
  // UInt8 是 0...255，0 再减 1 就绕回最大值 255
  ```

* `&+`  溢出加法 / `&-`  溢出减法 / `&*`  溢出乘法 <font color=red>**没有溢出除法**</font>。[**Swift**](https://developer.apple.com/swift/) 很早期（1.x）的时候是有 `&/`、`&%` 的，后来在 [**Swift**](https://developer.apple.com/swift/) 1.2 / Xcode 6.3 被干掉了。官方理由大致是：

  - 它们和 `&+` / `&-` / `&*` 不一样，**不能提供统一的“二进制补码包裹（two’s complement wrapping）语义**；
  - 除法有两个“特殊情况”：
    - 除 0；
    - 有符号整数里的 `Int.min / -1`（数学上可表示，但结果超出类型范围）；
  - 这些特殊 case 需要单独处理，放在一个“看起来跟别的溢出运算符一样”的 `&/`、`&%` 里反而误导，于是干脆从语言里删掉，让你**自己写显式判断**。[Stack Overflow+2Swift Forums+2](https://stackoverflow.com/questions/30378591/overflow-division-operator-not-recognized?utm_source=chatgpt.com)

* 溢出运算符必须连写

  ```swift
  a &- b   // 溢出减法
  a & -b   // 先对 b 取负号 -b，再做按位与 &
  ```

### <span id="jobs-toc-heading-287" data-jobs-toc="v2">3.37、<font color=red>**`mutating`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 告诉编译器：这个方法会修改「值类型」本身（self），所以请按可变引用来处理

  ```swift
  struct Counter {
      var value = 0
      // 不加 mutating：❌ 编译不过。报错：Cannot assign to property: 'self' is immutable
      mutating func increment() {
          value += 1
      }
  }
  ```

  * `struct` / `enum` 是 **值类型**
  * 方法里默认把 `self` 当成 **不可变的值** 来看待
  * 所以，如果你在方法里想改 `self` 或者 `self` 的属性，必须先声明这个方法是 **mutating**，编译器才会把 `self` 当作 `inout` 来处理

* 只会出现在 **值类型** 上。在 `class` 上完全不会用 <font color=red>**`mutating`**</font>，因为引用类型的方法可以随便改 `self` 的属性，不需要额外标记

  * `struct`
  * `enum`
  * 以及它们在 **protocol** 里的方法声明

## 四、<span id="swift-project-faq">FAQ（工程实践）</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-289" data-jobs-toc="v2">4.1、[**Swift**](https://developer.apple.com/swift/) 纯类 🆚 **`NSObject`** 子类 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **不继承 `NSObject`**：用于 **纯 [Swift](https://developer.apple.com/swift/)  逻辑/模型**，轻量、性能好、安全
>
> **继承 `NSObject`**：用于 **UI 层 / 和 Objc 互操作**，需要 **KVC/KVO/Selector** 或使用 **Foundation/UIKit API** 时必须用

* [**Swift**](https://developer.apple.com/swift/) 纯类（不继承 `NSObject`）

  > 1️⃣ **值语义只靠 Swift**，不依赖 ObjC Runtime
  >
  > 2️⃣ 不能直接用 **KVC / KVO**
  >
  > 3️⃣ 不能直接用 **Selector** 调用
  >
  > 4️⃣ 不能直接存放在需要 `AnyObject & NSObjectProtocol` 的 API 中（如 `NSDictionary`）
  >
  > 5️⃣ `isEqual`, `hash`, `description` 这些都没有 `NSObject` 默认实现，需要自己写
  >
  > 6️⃣ 纯 [**Swift**](https://developer.apple.com/swift/)  类型，**性能更好**，不需要动态派发（除非你标记 `dynamic` 或 `@objc`）
  >
  > 7️⃣ **数据层/逻辑层** → 用 **纯 Swift 类** 或 `struct`

  ```swift
  class Person {
      var name: String
      init(name: String) { self.name = name }
  }
  ```

* 继承自 `NSObject`

  > 1️⃣ 自动获得 **`NSObject` 基础功能**
  >
  > 2️⃣ 可以使用 **KVC/KVO**
  >
  > 3️⃣ 可以使用 **Selector / perform**
  >
  > 4️⃣ 与 **Objc API 无缝互通**（`UIKit/AppKit` 里绝大多数 API 要求 `NSObject`）
  >
  > 5️⃣ 需要 ARC 管理，有一定性能开销
  >
  > 6️⃣ **跟 UIKit/AppKit 打交道的层** → 必须继承 `NSObject`

  ```swift 
  class Person: NSObject {
      @objc var name: String
      init(name: String) { self.name = name }
  }
  ```

### <span id="jobs-toc-heading-290" data-jobs-toc="v2">4.2、[**Swift**](https://developer.apple.com/swift/) `属性观察器` 🆚 **Objc** `KVO` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 特性     | [**Swift**](https://developer.apple.com/swift/) 属性观察器 | **ObjC** KVO               |
| -------- | ---------------------------------------------------------- | -------------------------- |
| 监听范围 | 自身属性                                                   | 其他对象属性               |
| 实现方式 | 编译器注入                                                 | Runtime 动态子类           |
| 简洁度   | 简单（`willSet` / `didSet`）                               | 繁琐（add/removeObserver） |
| 使用场景 | 内部逻辑、状态更新                                         | 跨对象监听、数据绑定       |
| 可替代性 | 不能完全替代 KVO                                           | 比观察器更强大，但更复杂   |

* [**Swift**](https://developer.apple.com/swift/) `属性观察器`：`willSet` / `didSet` → **轻量级、自用**的属性变化钩子。

  > **作用范围**：只能用于 **本类属性**。
  >
  > **触发时机**：属性被直接赋值时触发。
  >
  > **感知能力**：只能感知“我自己的属性变化”。
  >
  > **实现机制**：编译器在 setter 后面自动插入逻辑。
  >
  > **限制**：不能用在计算属性上（因为计算属性你可以直接在 `set` 写逻辑）。

  ```swift
  class Person {
      var age: Int = 0 {
          willSet {
              print("即将设置 age = \(newValue)")
          }
          didSet {
              print("age 从 \(oldValue) 改为 \(age)")
          }
      }
  }
  ```

* **Objc** `KVO` ：**通用、跨对象**的观察机制。

  > **作用范围**：可以观察 **其他对象的属性**。
  >
  > **触发时机**：不仅直接赋值会触发，KVC（`setValue:forKey:`）、有时 even Core Data 这种底层都能 hook。
  >
  > **感知能力**：跨对象，只要对象支持 KVO，就能监听。
  >
  > **实现机制**：运行时动态派生子类 + 方法替换（isa-swizzling）。
  >
  > **限制**：
  >
  > - API 比较繁琐。
  > - 线程安全和崩溃风险需要自己处理。

  ```objective-c
  [self.person addObserver:self
                forKeyPath:@"age"
                   options:NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld
                   context:nil];

  - (void)observeValueForKeyPath:(NSString *)keyPath
                        ofObject:(id)object
                          change:(NSDictionary<NSKeyValueChangeKey,id> *)change
                         context:(void *)context {
      NSLog(@"age 变化: %@", change);
  }
  ```

### <span id="jobs-toc-heading-291" data-jobs-toc="v2">4.3、[**Swift**](https://developer.apple.com/swift/) 中 `struct` 和 `class` 的主要区别 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 值类型 🆚 引用类型

  > <font color=red>`struct` 是 **值类型**</font>：赋值/传参时会复制一份。
  >
  > <font color=red>`class` 是 **引用类型**</font>：赋值/传参时只是引用同一个对象。

  ```swift
  struct S { var x = 0 }
  class C { var x = 0 }

  var s1 = S()
  var s2 = s1
  s2.x = 10
  print(s1.x)  // 0   （互不影响）

  var c1 = C()
  var c2 = c1
  c2.x = 10
  print(c1.x)  // 10  （指向同一个对象）
  ```

* 继承

  > `struct` ❌ 不支持继承
  >
  > `class` ✅ 可以继承

* **ARC** 管理

  > `struct`：因为是值类型，不需要 **ARC** 管理，生命周期简单
  >
  > `class`：由 **ARC** 管理，可能有 **循环引用** 问题，需要 `weak` / `unowned`

* 可变性

  > `struct`：在 `let` 常量下是完全不可变的（包括属性）
  >
  > `class`：在 `let` 常量下对象本身不可变，但属性仍然可改

  ```swift
  struct S {
      var x = 0
  }
  let s = S()
  // s.x = 10  ❌ 不允许

  class C {
      var x = 0
  }
  let c = C()
  c.x = 10  ✅ 可以改属性
  ```

* 类型特性

  > `struct`：自动有 **逐一成员初始化器（memberwise init）**。
  >
  > `class`：没有，需要自己写 `init`

  ```swift
  struct User { var name: String; var age: Int }
  let u = User(name: "Jobs", age: 18)  ✅
  ```

* 语义

  * `struct` 更偏向 **数据模型（封装数据 + 小逻辑）**
  * `class` 更偏向 **对象、身份、继承、多态**

#### <span id="jobs-toc-heading-292" data-jobs-toc="v2">4.3.1、🔹 <font color=blue>**为什么[Swift](https://developer.apple.com/swift/) 推荐：多用 `struct`，少用 `class`？**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **安全性更高（值语义避免共享副作用）**
  * 值类型在传递时复制，避免了对象在多处被修改带来的 bug
  * 更容易推断代码行为

* **没有循环引用问题**
  * <font color=red>**`struct` 不依赖 ARC，不会因为互相持有导致内存泄漏**</font>

* **性能更优（很多情况下）**
  * 小的 `struct` 会被编译器优化为栈上分配，访问速度快
  * 避免了 class 的 堆 分配和 ARC 引用计数开销

* **语义更清晰**
  * `struct` 强调值的不可变性，适合建模“数据”
  * `class` 强调身份和共享，适合建模“对象”

* **和 [Swift](https://developer.apple.com/swift/)  标准库一致**
  * [**Swift**](https://developer.apple.com/swift/) 里大量核心类型都是 `struct`：`String`, `Array`, `Dictionary`, `Set`
  * Apple 官方风格就是：能用值语义的地方优先用 `struct`

#### <span id="jobs-toc-heading-293" data-jobs-toc="v2">4.3.2、📌 <font color=blue>**什么时候一定要用 `class`?**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 需要 **继承**
* 需要 **引用语义**（比如 UI 控件，多处共享状态）
* 需要和 **ObjC 桥接**（**ObjC** 里只有类）

### <span id="jobs-toc-heading-294" data-jobs-toc="v2">4.4、[**Swift**](https://developer.apple.com/swift/) 可以像**ObjC**那样访问内存吗？<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **可以，但受更多限制**，因为 [**Swift**](https://developer.apple.com/swift/)  默认是安全的
>
> 如果确实需要（比如性能优化、与 **C**/**ObjC** 库交互），可以用 **`UnsafePointer` 系列**。

#### <span id="jobs-toc-heading-295" data-jobs-toc="v2">4.4.1、[**Swift**](https://developer.apple.com/swift/) 内存访问方式 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* Unsafe 指针系列

  > `UnsafePointer<T>`（相当于 `const T *`）
  >
  > `UnsafeMutablePointer<T>`（相当于 `T *`）
  >
  > `UnsafeRawPointer` / `UnsafeMutableRawPointer`（无类型指针，类似 `void *`）
  >
  > `OpaquePointer`（只保存地址，不可直接解引用）

  ```swift
  var num = 42

  // 获取指针
  let ptr = withUnsafePointer(to: &num) { $0 }
  print(ptr.pointee)  // 42

  // 修改值
  withUnsafeMutablePointer(to: &num) { p in
      p.pointee = 100
  }
  print(num)  // 100
  ```

* 原始内存操作（`malloc`/`free`）

  ```swift
  let raw = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 4)
  raw.storeBytes(of: 1234, as: Int32.self)

  let value = raw.load(as: Int32.self)
  print(value) // 1234

  raw.deallocate()
  ```

* 和 **C/Objc** 互操作

  > [**Swift**](https://developer.apple.com/swift/)  的 Unsafe 指针和 **C** 指针可以无缝桥接

  ```swift
  let arr: [Int32] = [1, 2, 3]
  /// **ObjC** 方法里需要 int * 参数，Swift 会自动映射成 UnsafePointer<Int32>
  arr.withUnsafeBufferPointer { buffer in
      c_function(buffer.baseAddress, Int32(buffer.count))
  }
  ```

### <span id="jobs-toc-heading-296" data-jobs-toc="v2">4.5、`print` 🆚 `debugPrint` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> ```swift
> let array = ["A", "B", "C"]
>
> print(array)       // [A, B, C]     ← 用户友好
> debugPrint(array)  // ["A", "B", "C"] ← 包含引号，真实表达
> ```
>
> ```swift
> let str = "Hello\nWorld"
> print(str)       // Hello
>                  // World   ← 直接换行
> debugPrint(str)  // "Hello\nWorld" ← 原始字符转义
> ```

* `print`（业务日志、用户可见的日志 ）

  * **面向用户的输出**
  * 输出时调用对象的 **`CustomStringConvertible`** 协议中的 `description`。
  * 如果对象没实现 `description`，则会用默认的简短描述。
  * **适合<u>给人看</u>的日志**。

  ```swift
  struct User: CustomStringConvertible {
      let name: String
      var description: String {
          return "👤 用户名: \(name)"
      }
  }

  let u = User(name: "Jobs")

  print(u)
  // 输出：👤 用户名: Jobs
  ```

* `debugPrint`（调试 / 排查问题、需要看到对象细节）

  * **面向开发者/调试的输出**
  * 输出时调用对象的 **`CustomDebugStringConvertible`** 协议中的 `debugDescription`。
  * 如果对象没实现 `debugDescription`，会 fallback 到 `description`，再不行就输出类型信息和内存地址。
  * **适合<u>调试场景</u>**，比如要看对象的内部细节，而不是用户友好的描述。

  ```swift
  struct User: CustomStringConvertible, CustomDebugStringConvertible {
      let name: String
      var description: String {
          return "👤 用户名: \(name)"
      }
      var debugDescription: String {
          return "User(name: \(name))"
      }
  }

  let u = User(name: "Jobs")

  print(u)       // 👤 用户名: Jobs
  debugPrint(u)  // User(name: Jobs)
  ```

### <span id="jobs-toc-heading-297" data-jobs-toc="v2">4.6、<font id=普通参数传递🆚inout参数传递>**普通参数传递** 🆚 <font color=red>**`inout`**</font> **参数传递**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 普通参数传递（值传递）

  ```swift
  func addTen(_ number: Int) {
      var num = number
      num += 10
  }

  var value = 5
  addTen(value)
  print(value)   // 5
  ```

  ```mermaid
  flowchart TD
      A["value = 5 (外部变量)"]
      B["number = 5 (函数参数副本)"]

      A -- "复制" --> B
      B -- "修改后=15" --> B
      A -. "不受影响" .-> A
  ```

* <font color=red>**`inout`**</font> 参数传递（引用传递）

  ```	swift
  func addTen(_ number: inout Int) {
      number += 10
  }

  var value = 5
  addTen(&value)
  print(value)   // 15
  ```

  ```mermaid
  flowchart TD
      A["value = 5 (外部变量)"]
      B["number 引用 -> value"]

      A <--> B
      B -- "修改=15" --> A
  ```

### <span id="jobs-toc-heading-298" data-jobs-toc="v2">4.7、`throw`/`do`/`try`/`catch`/`finally` 为什么在**Objc**里面几乎不用，而[**Swift**](https://developer.apple.com/swift/)里面却被大量使用？<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 特性               | Objc                                 | Swift                                       |
| ------------------ | ------------------------------------ | ------------------------------------------- |
| 异常 (`try/catch`) | 有，但性能差，ARC 下危险，官方不推荐 | 有，零成本设计，推荐用于“可预期错误”        |
| 推荐方式           | `NSError **` 输出参数                | `throws` + `try`，或 `Result<T,Error>`      |
| 编译器检查         | ❌ 没有                               | ✅ 调用点必须显式 `try`                      |
| 典型场景           | 系统 API 报错：传 `NSError**`        | 文件 IO / JSON 解析 / 网络请求 等可恢复错误 |
| 异常语义           | Fatal bug，不建议捕获                | 业务逻辑错误，必须处理                      |

* **Objc**

  * Apple 官方文档明确说

    * ➤ **Exceptions 用来表示程序员错误（编程 bug），不推荐用来做错误处理**

    * 比如数组越界、访问野指针，都是 fatal bug，应该直接 crash，而不是 recover

    * 正常的错误返回，Apple 推广 **NSError** 模式

      ```objective-c
      - (BOOL)writeToFile:(NSString *)path error:(NSError **)error;
      ```

  * **运行时模型原因**

    * **Objc** 的异常处理开销大（基于 setjmp/longjmp），性能差
    * ARC 下异常还可能导致内存泄漏（对象没来得及 release）
    * 所以苹果官方在 ARC 文档里直接写：**不要用 @try/@catch 捕捉一般错误**

* [**Swift**](https://developer.apple.com/swift/)

  * 安全性 & 显式性

    * [**Swift**](https://developer.apple.com/swift/) 不希望错误通过魔法方式“悄悄发生”，而是要你在调用点显式写 `try`。

    * 这样一眼就能看出这个函数可能失败

      ```swift
      func readFile(_ path: String) throws -> String
      let content = try readFile("foo.txt")
      ```

  * 性能：[**Swift**](https://developer.apple.com/swift/) 的 `throw` **不走 ObjC 的 setjmp/longjmp**，实现方式更接近 **C++**  的零成本异常模型

    * 不抛错时几乎没有开销；
    * 只有真的抛出时才走开销路径。

  * 和类型系统结合

    * [**Swift**](https://developer.apple.com/swift/) 的 `throws` 是函数签名的一部分，编译器会强制你处理。
    * **Objc** 的 **`NSError`** 靠文档和约定，没人强制。

  * 可选多种风格

    * 你可以用 `try/try? / try!` 根据需要选择安全级别。
    * 也可以把 `throws` 转换成 `Result<T, Error>`，和 `async/await`、`Combine`、[**Swift**](https://developer.apple.com/swift/) **Concurrency** 配合非常好。

### <span id="jobs-toc-heading-299" data-jobs-toc="v2">4.8、<font id=API🆚ABI>**API 🆚 ABI**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **API** = 代码层的接口（函数名、参数、返回值）

  > <font color=red>**A**</font>pplication <font color=red>**P**</font>rogramming <font color=red>**I**</font>nterface

* **ABI** = 编译之后，二进制层的接口（函数在内存里的布局、调用约定、结构体的内存排布）

  > <font color=red>**A**</font>pplication <font color=red>**B**</font>inary <font color=red>**I**</font>nterface

### <span id="jobs-toc-heading-300" data-jobs-toc="v2">4.9、[**Swift**](https://developer.apple.com/swift/) 中`NSObject` 🆚 `NSObjectProtocol` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 主要起到 **桥接Objc和相关约束** 的作用，保证了相等比较、哈希、描述、动态调用等基础能力

#### <span id="jobs-toc-heading-301" data-jobs-toc="v2">4.9.1、相关定义与继承关系 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```swift
@available(iOS 2.0, *)
open class NSObject : NSObjectProtocol {
    deinit
    open class func load()
    open class func initialize()
    public init()

    @available(*, deprecated, message: "Objective-C garbage collection is no longer supported")
    open func finalize()

    open func copy() -> Any
    open func mutableCopy() -> Any
    open class func instancesRespond(to aSelector: Selector!) -> Bool
    open class func conforms(to protocol: Protocol) -> Bool
    open func method(for aSelector: Selector!) -> IMP!
    open class func instanceMethod(for aSelector: Selector!) -> IMP!
    open func doesNotRecognizeSelector(_ aSelector: Selector!)

    @available(iOS 2.0, *)
    open func forwardingTarget(for aSelector: Selector!) -> Any?

    open class func isSubclass(of aClass: AnyClass) -> Bool

    @available(iOS 2.0, *)
    open class func resolveClassMethod(_ sel: Selector!) -> Bool

    @available(iOS 2.0, *)
    open class func resolveInstanceMethod(_ sel: Selector!) -> Bool

    open class func hash() -> Int
    open class func superclass() -> AnyClass?
    open class func description() -> String
    open class func debugDescription() -> String
}
```

#### <span id="jobs-toc-heading-302" data-jobs-toc="v2">4.9.2、`NSObjectProtocol` 是 **Objc 世界所有对象的最小公共接口** <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 生命周期相关

  * **`deinit`**：析构函数，对象销毁前调用。[**Swift**](https://developer.apple.com/swift/) 自动调用，不需要你手动写 `dealloc`。
  * **`init()`**：构造函数，创建实例时调用。
  * **`finalize()`**（已废弃）：以前是给 **Objc 垃圾回收（GC）** 用的，现在 ARC 不支持了，所以废弃。

* 类加载 & 初始化

  * **`load()`**：**类第一次被加载进运行时时调用**（比 `initialize` 还早）。几乎不用在 [**Swift**](https://developer.apple.com/swift/) 里写，但在 OC 里可以用来做<u>类级别的 hook</u>
  * **`initialize()`**：**类第一次接收消息时调用**，只会调用一次。常用于旧时代的类初始化逻辑（[**Swift**](https://developer.apple.com/swift/) 里一般用 `static let` 来替代）

* 拷贝相关

  * **`copy()`**：返回一个不可变拷贝（浅拷贝/深拷贝取决于类实现）（遵守 `NSCopying` 协议的类会实现这个）
  * **`mutableCopy()`**：返回一个可变拷贝（遵守 `NSMutableCopying` 协议的类会实现这个）

* 消息转发 & 动态方法解析

  这些是 **Objc 动态派发机制**的核心：

  - **`instancesRespond(to:)`**：判断类的实例是否能响应某个 `Selector`

    ```swift
    UIButton.instancesRespond(to: #selector(UIButton.setTitle(_:for:)))
    ```

  - **`conforms(to:)`**：判断类是否遵守某个协议。

  - **`method(for:)`**：获取实例方法的函数指针（`IMP`），可以直接调用实现函数（底层调用）。

  - **`instanceMethod(for:)`**：类方法，获取实例方法的实现。

  - **`doesNotRecognizeSelector(_:)`**：当对象收到一个 **未实现的 Selector** 时会调用 → 默认直接 crash。可以 override 做拦截（但一般用于调试）。

  - **`forwardingTarget(for:)`**：消息转发：如果对象不能响应某个方法，可以转发给其他对象。

  - **`resolveClassMethod(_:)` / `resolveInstanceMethod(_:)`**：动态方法解析：运行时尝试给类/实例动态添加方法。常用于 **runtime 动态注入方法**。

* 运行时类型 & 继承

  **`isSubclass(of:)`**： 判断一个类是否是另一个类的子类

  ```swift
  UIView.isSubclass(of: UIResponder.self) // true
  ```

  **`superclass()`**：获取父类

* 标识 & 描述

  * **`hash()`**：返回对象的哈希值，用于集合（`Set`、`Dictionary` 的 key）
     ➤ 默认基于内存地址，可以 <font color=red>**`@override`**</font>
  * **`description()`**:返回对象的字符串描述，常用于 `print()`
     ➤ 默认返回 `<ClassName: memoryAddress>`
  * **`debugDescription()`**:调试时的描述，比 `description` 更详细
     ➤ Xcode 调试器里 `po 对象` 打印出来的就是这个

### <span id="jobs-toc-heading-303" data-jobs-toc="v2">4.10、<font id=ABI不兼容>什么是ABI不兼容？</font><a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

假设你用 [**Swift**](https://developer.apple.com/swift/) 5 编译了一个动态库：

```swift
public struct Point {
    var x: Int
    var y: Int
}
```

在 [**Swift**](https://developer.apple.com/swift/) 5 里，`Point` 的 ABI 规定：

- 内存布局：先 `x`，再 `y`，每个都是 8 字节 → 共 16 字节
- 调用时，参数怎么压栈，返回值怎么放寄存器

如果 [**Swift**](https://developer.apple.com/swift/) 6 突然决定改布局，比如：

```swift
struct Point {
    var y: Int
    var x: Int
}
```

那旧版本编译的 App 在运行时就会挂掉，因为它们以为 `Point` 的第一个字段是 `x`，结果新版本却把 `y` 放在了前面。

这就是 **ABI 不兼容**。

### <span id="jobs-toc-heading-304" data-jobs-toc="v2">4.11、📃文件 `*.xcuserstate` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> `*.xcworkspace`是由`pod install`生成

* 完整路径：`*.xcworkspace`/`xcuserdata`/`mac.xcuserdatad`/<font color=red>`UserInterfaceState.xcuserstate`</font>

* 记录 **Xcode 界面状态**：比如工程窗口大小、面板布局、文件展开/折叠状态、光标位置、断点信息等。

* 属于 **用户本地个性化配置**，不同开发者的 `*.xcuserstate` 文件内容一般不同。

* 不影响代码逻辑和工程编译，只是为了下次打开工程时恢复你上次的编辑环境。

* 加入`.gitignore`进行忽略

  ```
  *.xcuserstate
  ```

* 删除`.git`里面已经存在的`*.xcuserstate`（需要提交）

  ```shell
  git rm --cached -r *.xcuserstate
  ```

### <span id="jobs-toc-heading-305" data-jobs-toc="v2">4.12、**OC**.`NSString` 🆚 [**Swift**](https://developer.apple.com/swift/).`String` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> [**Swift**](https://developer.apple.com/swift/) 的 `String` 和 **OC** 的 `NSString` 是 **桥接类型**
>
> 编译器会在大多数场景下自动桥接，但不会做<u>隐式双向完全转换</u>

#### <span id="jobs-toc-heading-306" data-jobs-toc="v2">4.12.1、**OC**.`NSString` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `NSString` 是一个 **类**（继承自 `NSObject`）
* 属于 **引用类型**（指针语义）
* `@"abc"` 这样的字符串字面量其实是一个 `NSString` 对象
* 不可变，修改会新建对象
* 有 `NSMutableString`，可变字符串
* 存储是 UTF-16 为主

#### <span id="jobs-toc-heading-307" data-jobs-toc="v2">4.12.2、[**Swift**](https://developer.apple.com/swift/).`String` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `String` 是一个 **结构体**（`struct`）
* 属于 **值类型**（拷贝语义，但编译器做了写时拷贝优化）
* 底层是 `String` + `Substring`，实现更现代，支持 `Unicode Scalar`、`Extended Grapheme Cluster`
* 是值类型，但 [**Swift**](https://developer.apple.com/swift/) 优化了 [<font color=red>**C**</font>opy-<font color=red>**O**</font>n-<font color=red>**W**</font>rite](#swift-cow-example)
* 底层存储是 UTF-8 优先，更现代，支持 Unicode 复杂字符
* 比 `NSString` 更高效，尤其在处理多语言/**emoji**

#### <span id="jobs-toc-heading-308" data-jobs-toc="v2">4.12.3、互转方法 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* ```swift
  let ns: NSString = "Hello ObjC"
  let swiftStr: String = ns as String   // 显式转换
  ```

* ```swift
  let swiftStr: String = "Hello Swift"
  let ns: NSString = swiftStr as NSString   // 显式转换
  ```

### <span id="jobs-toc-heading-309" data-jobs-toc="v2">4.13、`A()`可能是： <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **函数** → 直接执行

  ```swift
  func A() -> String {
      return "xxx"
  }
  ```

* **Class/Struct/Actor** → 实例化（调用 init）

  > <font color=red>**Enum**</font> 和 <font color=red>**Protocol**</font> **不能直接（）**

  * **Class**

    ```swift
    class A {
        init() {
            print("A init")
        }
    }
    ```

  * **Struct**

    ```
    struct A {
        var name: String = "default"
    }
    ```

  * **Actor** ([**Swift**](https://developer.apple.com/swift/) 并发里的类型)

    ```
    actor A {
        init() {
            print("actor created")
        }
    }
    ```

* **闭包变量** → 调用闭包

  ```swift
  let A: () -> String = {
      return "xxx"
  }
  ```

* **枚举 case** → 工厂方法

  ```swift
  enum MyEnum {
      case A(Int)
  }
  ```

### <span id="jobs-toc-heading-310" data-jobs-toc="v2">4.14、<font id=Actor🆚Class>[**Swift**](https://developer.apple.com/swift/).**Actor** 🆚 [**Swift**](https://developer.apple.com/swift/).**Class**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 特性     | class            | actor                        |
| -------- | ---------------- | ---------------------------- |
| 类型     | 引用类型         | 引用类型                     |
| 内存共享 | 多线程可同时访问 | 受保护，只能单线程访问       |
| 并发安全 | 手动加锁         | 编译器/运行时自动保证        |
| 调用方法 | 直接调用         | `await` 调用（异步安全边界） |

### <span id="jobs-toc-heading-311" data-jobs-toc="v2">4.15、[**Objc**.`id`](#ID) 🆚 [**Swift**](https://developer.apple.com/swift/).[**`AnyObject`**](#AnyObject) 🆚 [**Swift**](https://developer.apple.com/swift/).[**`Any`**](#Any) <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* <font id=ID>**Objc**.`id`</font>

  > ```objective-c
  > id obj = @"Hello";   // NSString
  > obj = @123;          // NSNumber
  > obj = [UIView new];  // UIView
  > ```

  * * **含义**：
      `id` 表示「某个 **Objc对象实例**」，不要求声明具体类型

    * **特性**：

      - 动态绑定（运行时决定真正类型）
      - 编译器不做严格检查，调用方法时，是否能执行取决于运行时
      - 只能存放 **Objc 对象**（继承自 `NSObject` 的类），**不能存放值类型**（比如 `int`、`struct`）
      - 在 [**Swift**](https://developer.apple.com/swift/) 混编时会自动桥接成 `AnyObject`

    * **风险**：

       ```objective-c
       [obj length];  // 如果 obj 是 NSString ✅
                      // 如果 obj 是 UIView ❌ -> crash: unrecognized selector
       ```

* <font id=AnyObject>**[Swift](https://developer.apple.com/swift/).`AnyObject`**</font>

  > ➤ 可以理解为：**`AnyObject ≈ Swift 里的安全版 id`**
  >
  > ```swift
  > var obj: AnyObject = "Hello" as NSString
  > obj = NSNumber(value: 123)
  > obj = UIView()
  > ```

  * **含义**：
      `AnyObject` 表示「任意类对象」，它是 [**Swift**](https://developer.apple.com/swift/) 世界里对标 `id` 的关键字。

  * **特性**：

    - 只能表示 **class 类型**，不能存放 **struct**/**enum** 等值类型。

    - 属于静态类型系统的一部分，支持 `is`、`as?` 等安全检查：

       ```swift
       if let str = obj as? NSString {
           print(str.length)
       }
       ```

    - 遵循 **更安全的类型检查**，不会像 `id` 那样任你乱调方法直接崩。

* <font id=Any>**[Swift](https://developer.apple.com/swift/).`Any`**</font>

  > ```swift
  > var x: Any = "Hello"   // String
  > x = 123                // Int
  > x = UIView()           // UIView
  > ```

  * **含义**：
     `Any` 表示「任何类型」，比 `AnyObject` 和 `id` 都更广。

  * **特性**：

    - 可以存 **类对象**、**值类型**、**enum**、**struct**、甚至函数。

    - [**Swift**](https://developer.apple.com/swift/) 把所有类型都能装进去，但取出来时必须手动转换：

      ```
      let a: Any = 42
      if let num = a as? Int {
          print(num + 1)  // ✅ 43
      }
      ```

    - 常用于 **混合数据容器**（比如 `[String: Any]` 的 **JSON** 字典）。

### <span id="jobs-toc-heading-312" data-jobs-toc="v2">4.16、连续打包（不修改代码）产物Hash不一样 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 场景                                   | 是否可能 hash 相同 | 说明                    |
| -------------------------------------- | ------------------ | ----------------------- |
| iOS Xcode 两次 Archive                 | ❌ 几乎不可能       | codesign 含时间戳       |
| Android 两次 Gradle 构建               | ❌ 默认不同         | zip entry、签名时间不同 |
| Flutter build apk/ipa                  | ❌ 默认不同         | 打包嵌入时间/随机 key   |
| 全部使用 reproducible 构建（冻结时钟） | ✅ 理论可行         | 需极端控制              |

### <span id="jobs-toc-heading-313" data-jobs-toc="v2">4.17、桥接视图 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> UIKit 框架在 [**Swift**](https://developer.apple.com/swift/) 和**Objc** 混合演进中的<u>语言映射机制</u>问题

#### <span id="jobs-toc-heading-314" data-jobs-toc="v2">4.17.1、文件路径 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> `arm64.swiftinterface`
> `arm64e.swiftinterface`
> `x86_64.swiftinterface`

```url
Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS.sdk$SYSTEM_DIR/Library/Frameworks/UIKit.framework/Modules/UIKit.swiftmodule/
```

#### <span id="jobs-toc-heading-315" data-jobs-toc="v2">4.17.2、介绍 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 是由 **Clang importer 自动生成的桥接视图**，并不是Apple真正写的；
* 并不是每个类都生成对应 `.swift` 源码；在某些 API 上你点进去时，Xcode 会直接跳转到 `.h`
* 当 [**Swift**](https://developer.apple.com/swift/) 接口文件不存在时，Xcode 会自动跳到原始的 **Objc** `*.h` 文件。

### <span id="jobs-toc-heading-316" data-jobs-toc="v2">4.18、**`UIButton`**的配置冲突问题 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 现象           | 原因                                                       | 解决方案                                              |
| -------------- | ---------------------------------------------------------- | ----------------------------------------------------- |
| 按钮文字消失   | 同时 setTitle ➕ 使用  **`UIButtonConfiguration`**.title    | 改为只用其中一种                                      |
| 标题颜色不生效 | **`UIButtonConfiguration`** 管理颜色，setTitleColor 被忽略 | 用 `configurationUpdateHandler` 设置                  |
| 字体失效       | titleLabel?.font 无效                                      | 需改为 `configuration.titleTextAttributesTransformer` |
| 按钮尺寸变大   | **`UIButtonConfiguration`** 自带 contentInsets             | 手动调整 `configuration.contentInsets`                |

* 在 iOS 15+ 引入  **`UIButtonConfiguration`** 体系后，一旦某个按钮启用了它（例如设置了 `button.configuration = .filled()`），UIKit 内部的绘制和状态管理机制就会**切换到新的渲染管线**。而老式写法（直接操作 `setTitle(_:for:)`、`setTitleColor(_:for:)`、`setImage(_:for:)`、`titleLabel?.font` 等）会出现异常或失效现象
*  **`UIButtonConfiguration`**一旦启用，就接管了传统的外观管理
* 如果封装链式逻辑没有区分新旧体系，那么只要有一个按钮启用了 **`UIButtonConfiguration`**，旧逻辑就会异常

### <span id="jobs-toc-heading-317" data-jobs-toc="v2">4.19、[**Swift**](https://developer.apple.com/swift/).<font color=red>**`class`**</font> 🆚 [**Swift**](https://developer.apple.com/swift/) .<font color=red>**`enum`**</font> 🆚 [**Swift**](https://developer.apple.com/swift/) .<font color=red>**`struct`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 🧩 <font color=red>**`enum`**</font> —— 状态 / 常量命名空间
>
> 📦 <font color=red>**`struct`**</font> —— 数据封装 / 值安全
>
> 🧠 <font color=red>**`class`**</font> —— 生命周期 / 继承 / 动态绑定

#### <span id="jobs-toc-heading-318" data-jobs-toc="v2">4.19.1、核心语义差异（值类型 🆚 引用类型）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 特性         | <font color=red>**`enum`**</font> | <font color=red>**`struct`**</font> | <font color=red>**`class`**</font> |
| ------------ | --------------------------------- | ----------------------------------- | ---------------------------------- |
| **类型语义** | 值类型                            | 值类型                              | 引用类型                           |
| **内存语义** | 拷贝（copy）                      | 拷贝（copy）                        | 引用（reference）                  |
| **赋值行为** | 复制一份                          | 复制一份                            | 指针指向同一实例                   |
| **线程安全** | ✅ 较安全（独立值）                | ✅ 较安全                            | ⚠️ 不安全（共享引用）               |

#### <span id="jobs-toc-heading-319" data-jobs-toc="v2">4.19.2、语言特性对比表 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 特性                        | <font color=red>**`enum`**</font> | <font color=red>**`struct`**</font>                 | <font color=red>**`class`**</font> |
| --------------------------- | --------------------------------- | --------------------------------------------------- | ---------------------------------- |
| 是否支持继承                | ❌                                 | ❌                                                   | ✅                                  |
| 是否支持协议                | ✅                                 | ✅                                                   | ✅                                  |
| 可定义方法                  | ✅                                 | ✅                                                   | ✅                                  |
| 可定义属性                  | ✅（需关联值）                     | ✅                                                   | ✅                                  |
| 是否支持存储属性            | ✅（仅在关联值中）                 | ✅                                                   | ✅                                  |
| 可定义初始化方法            | ✅                                 | ✅                                                   | ✅                                  |
| 自定义 `init()`             | ✅                                 | ✅                                                   | ✅                                  |
| `mutating` 方法             | ✅（改变自身 case 时）             | ✅                                                   | ❌（直接改）                        |
| `deinit` 析构函数           | ❌（值类型出作用域直接销毁）       | ❌（值类型出作用域直接销毁）                         | ✅                                  |
| ARC 管理                    | ❌                                 | ❌                                                   | ✅                                  |
| 可用作常量空间              | ✅（默认不可实例化）               | ✅（需 <font color=red>**`private`**</font> `init`） | ⚠️ 可，但过重                       |
| Equatable/Hashable 自动合成 | ✅                                 | ✅                                                   | ⚠️ 需自写                           |
| 可被模式匹配（switch）      | ✅                                 | ⚠️ 限制                                              | ❌                                  |
| 是否支持泛型                | ✅                                 | ✅                                                   | ✅                                  |
| 是否支持扩展（extension）   | ✅                                 | ✅                                                   | ✅                                  |

#### <span id="jobs-toc-heading-320" data-jobs-toc="v2">4.19.3、生命周期与内存模型 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 方面       | 值类型（<font color=red>**`enum`**</font>/<font color=red>**`struct`**</font>） | 引用类型（<font color=red>**`class`**</font>） |
| ---------- | ------------------------------------------------------------ | ---------------------------------------------- |
| 生命周期   | 自动回收（栈）                                               | **ARC** 引用计数（堆）                         |
| 所在内存   | 栈上                                                         | 堆上                                           |
| 拷贝代价   | 低（小对象内联）                                             | 低（拷指针）                                   |
| 跨线程共享 | 安全（值隔离）                                               | 危险（需同步）                                 |

#### <span id="jobs-toc-heading-321" data-jobs-toc="v2">4.19.4、使用场景建议 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 场景                       | 推荐类型                              | 原因                                           |
| -------------------------- | ------------------------------------- | ---------------------------------------------- |
| 只定义常量、命名空间       | ✅ <font color=red>**`enum`**</font>   | 默认不能实例化，安全                           |
| 简单数据模型（DTO、State） | ✅ <font color=red>**`struct`**</font> | 值语义，线程安全                               |
| 数据共享、生命周期管理     | ✅ <font color=red>**`class`**</font>  | 引用语义，可持久化                             |
| UI 控制器、视图、响应链    | ✅ <font color=red>**`class`**</font>  | 必须继承 **UIKit** / **AppKit**                |
| 枚举状态机、分支判断       | ✅ <font color=red>**`enum`**</font>   | 模式匹配最优雅                                 |
| 工具函数、静态常量组       | ✅ <font color=red>**`enum`**</font>   | 无需 `init()`                                  |
| 数据容器（含方法）         | ✅ <font color=red>**`struct`**</font> | 逻辑+数据封装                                  |
| 对象图复杂、有继承         | ✅ <font color=red>**`class`**</font>  | 需多态、引用共享                               |
| 生命周期需要 `deinit`      | ✅ <font color=red>**`class`**</font>  | 仅 <font color=red>**`class`**</font> 支持析构 |

#### <span id="jobs-toc-heading-322" data-jobs-toc="v2">4.19.5、实战设计建议 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 工具常量类

  > <font color=red>**`enum` 默认禁止实例化，比 `class` 更安全**</font>

  ```swift
  enum JobsColors {
      static let main = UIColor(named: "MainColor")!
  }
  ```

* 纯数据模型

  > 值语义，传递安全，不会意外修改。

  ```swift
  struct User {
      let id: Int
      var name: String
  }
  ```

* 控制器类、服务类

  > 引用语义，便于全局共享。

  ```swift
  class UserManager {
      var currentUser: User?
      func login() {}
  }
  ```

*  枚举状态机

  > 模式匹配极简优雅。

  ```swift
  enum NetworkState {
      case idle
      case loading
      case success(Data)
      case failure(Error)
  }
  ```

#### <span id="jobs-toc-heading-323" data-jobs-toc="v2">4.19.6、从工程维度总结 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 维度                             | 推荐选择                                                 |
| -------------------------------- | -------------------------------------------------------- |
| **轻量级数据模型**               | <font color=red>**`struct`**</font>                      |
| **状态机 / 分支逻辑**            | <font color=red>**`enum`**</font>                        |
| **带生命周期 / 继承 / 动态行为** | <font color=red>**`class`**</font>                       |
| **工具库 / 常量定义**            | <font color=red>**`enum`**</font>（**禁止实例化**）      |
| **可变容器但希望拷贝隔离**       | <font color=red>**`struct`**</font> + `mutating`         |
| **全局单例或引用共享**           | <font color=red>**`class`**</font> + `static let shared` |

### <span id="jobs-toc-heading-324" data-jobs-toc="v2">4.20、**`class`** 🆚 <font color=red>**`static`**</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `class` 无法修饰存储属性，而 <font color=red>**`static`**</font> 可以

* `static` 修饰的类型方法或类型属性，**不能被子类重写 <font color=red>`override`</font>**

  * ```swift
    class Parent {
        class func run() {
            print("Parent run")
        }
    }

    class Child: Parent {
        override class func run() {
            print("Child run")
        }
    }
    ```

  * ```swift
    class Parent {
        static func run() {
            print("Parent run")
        }
    }

    class Child: Parent {
        // ❌ 报错，不能 override static method
        // override static func run() {
        //     print("Child run")
        // }
    }
    ```

### <span id="jobs-toc-heading-325" data-jobs-toc="v2">4.21、重写 / 覆写 🆚 重载 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 一个是**继承行为**，一个是**函数签名行为**

* **重写 / 覆写**（<font color=red>**`override`**</font>）：子类把父类的方法**替换实现**
  * 子类对父类方法“重新实现”
  * 方法签名必须一样
  * 需要 <font color=red>**`override`**</font>
  * 运行时决定调用哪个（动态派发）
* **重载**（<font color=red>**`overload`**</font>）：同一个作用域里，<font size=5>**名字一样，参数不一样**</font>（[**Flutter**](https://flutter.dev/)里面没有重载）
  * 方法名相同
  * 参数不同（类型 / 个数 / label）
  * 编译期决定调用哪个（静态派发）

### <span id="jobs-toc-heading-326" data-jobs-toc="v2">4.22、**`DispatchQueue.main.async`** 🆚 [<font color=red>**`@MainActor`**</font>](#@MainActor) <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

#### <span id="jobs-toc-heading-327" data-jobs-toc="v2">4.22.1、核心对比 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **`DispatchQueue.main.async`**

  * 本质：**GCD** 把闭包**异步入队**到主队列@[**主执行器与 UI 隔离**](#MainActor)
  * 作用：保证**稍后**在主线程执行（通常是**当前调用返回之后**，多半是下一轮 runloop；<font color=red>**不是立刻**</font>）
  * 用途：从后台切回 UI 线程；**刻意“下一帧再做”**；把重活拆出去避免阻塞当前调用
  * 语义：**时序**（when），不提供编译器隔离检查

*  [<font color=red>**`@MainActor`**</font>](#@MainActor)

  > ```swift
  > /// 这个函数必须在主线程运行
  > /// 主线程隔离的声明
  > @MainActor
  > func updateUI() {
  >     // UI 更新
  > }
  > ```

  * 本质：[**Swift**](https://developer.apple.com/swift/).**Concurrency** 的**Actor 隔离**，把函数/属性/类型绑定到“主 Actor”（= 主线程执行器）
  * 作用：编译器/运行时**强制**在主线程上访问；从非主 Actor 调用会**hop**到主 Actor（需要 `await` 或异步调度）
  * 用途：声明“这玩意儿必须在主线程用”（UI 类型/方法，状态容器等）
  * 语义：**归属**（where/which executor），不承诺“下一帧”，可能**立刻**在主线程执行

* | 点                                                     | `@MainActor`                                          | `DispatchQueue.main.async` |
  | ------------------------------------------------------ | ----------------------------------------------------- | -------------------------- |
  | 是否静态检查                                           | ✅ 有，编译期就拦                                      | ❌ 完全靠你自觉             |
  | 是否表达数据隔离                                       | ✅ 是 actor 隔离域的一部分                             | ❌ 只是队列调度             |
  | 是否和 <font color=red>**async/await**</font> 深度整合 | ✅ 有，自动 hop、需要 <font color=red>**await**</font> | ❌ 只是闭包回调             |
  | 是否可以标记类型 / 属性                                | ✅ 可以（整类、属性、全局变量）                        | ❌ 不行                     |

#### <span id="jobs-toc-heading-328" data-jobs-toc="v2">4.22.2、组合关系 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 在主线程里调用 <font color=red>**@MainActor**</font>的**同步**函数：**立即**运行（没有“下一帧”一说）
* 在主线程里 **`DispatchQueue.main.async`**：**排队**到当前调用返回之后再跑（通常下一轮 runloop）
* 想既保证**在主线程**，又想**下一帧再做**：**用 `DispatchQueue.main.async`（或 `Task { @MainActor in … }`）**，两者都会**异步排队 + 主线程**

#### <span id="jobs-toc-heading-329" data-jobs-toc="v2">4.22.3、典型写法对照 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-330" data-jobs-toc="v2">4.23、普通字符串（大量转义）🆚 原始字符串（一眼看懂）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 单行

  ```swift
  // 普通单行
  let a = "line1\nline2"        // 有换行
  let b = "He said: \"Hi\""     // 引号要转义

  // 原始单行
  let r1 = #"C:\Users\name\Desktop"#
  let r2 = #"{"user":"\u5f20\u4e09","ok":true}"#  // \u 不会被还原
  ```

* 多行

  ```swift
  // 普通多行
  let c = """
  {
    "k": "v"
  }
  """

  // 原始多行
  let r3 = #"""
  {
    "regex": "\\d+",
    "path": "C:\\Users\\name"
  }
  """#
  ```

* 原始字符串里的插值（注意 #）

  ```swift
  let r4 = #"user id: \#(id)"#   // 输出 "user id: 42"
  ```

* // 当内容里出现 `"#`，就多加 #

  ```swift
  let tricky = ##"包含 "# 号 与 \#(插值) 的原文"##
  let ok     = ##"真的插值：\##(id)"##  // 两个 #，插值也用两 # 匹配
  ```

### <span id="jobs-toc-heading-331" data-jobs-toc="v2">4.24、⛑️ <font id=避免循环引用>`[weak self]` 🆚 `[unowned self]`</font> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **避免循环引用（强持有）**：在 [**Swift**](https://developer.apple.com/swift/)  里，<font color=red>**闭包（block）默认会强引用 `self`**</font>。如果闭包被 `self` 持有，就会形成循环引用
>
> `weak`、`unowned` 都能解决 循环引用，`unowned` 要比 `weak` 性能 稍高
>
> - 在生命周期中可能会 变成 `nil` 的使用 `weak`
> - 初始化赋值以后再也不会变成 `nil` 使用 `unowned`

| 写法             | 特点                                                         |
| ---------------- | ------------------------------------------------------------ |
| `[weak self]`    | 安全，不会崩溃；需要解包；推荐常用                           |
| `[unowned self]` | 更简洁，但不安全；适用于生命周期有保证的情况<br>`unowned` 不需要可选解包，比 `weak` 快一点（一般忽略不计） |

```mermaid
flowchart TD
  A["是否在闭包中捕获 self"] -->|否| Z["不用处理"]
  A -->|是| B{"闭包与 self 的生命周期关系"}

  B -->|可能更长| C["用 weak self安全，不会崩溃"]
  B -->|不更长| D["用 unowned self需确保存在"]

  C --> E{"闭包内是否频繁使用 self"}
  D --> E

  E -->|需要| F["guard let self = self else return强引用后再用"]
  E -->|不需要| G["self?.method()可选链调用"]

  C --> H["场景: 网络请求 / GCD / 计时器"]
  D --> I["场景: 初始化闭包 / UIView.animate"]
```

* `self` 弱引用

  ➤[**弱引用与 ARC**](#ARC)

  ```swift
  /// [weak self]：在闭包中捕获 self 的弱引用，不会增加引用计数。
  /// guard let `self` = self else { return }：解包 self，如果对象已释放则直接退出闭包。
  /// 闭包内部再用 self，就是解包之后的强引用了，避免了 retain cycle。
  someAsyncOperation { [weak self] in
      guard let `self` = self else { return }// 固定写法（推荐）语义清晰
      self.doSomething()// 或者 self?.doSomething()
  }
  ```

* `self` 无主引用（有时 `self` 的生命周期保证比闭包长，可以用 `[unowned self]`）

  > ❌ 不要滥用 `[unowned self]`，一旦生命周期判断错了，会 **直接崩溃**。

  ```swift
  /// unowned 不会增加引用计数，也不需要解包。
  /// 但如果 self 已经释放，再调用就会 野指针崩溃。
  someAsyncOperation { [unowned self] in
      self.doSomething()
  }
  ```

### <span id="jobs-toc-heading-332" data-jobs-toc="v2">4.25、为什么在[**Masonry**](https://github.com/SnapKit/Masonry)/[**SnapKit**](https://github.com/SnapKit/SnapKit)里面可以不用**weak**化的`self`❓<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 因为 [**Masonry**](https://github.com/SnapKit/Masonry)/[**SnapKit**](https://github.com/SnapKit/SnapKit) 的约束闭包是**同步执行、不会被保存（非逃逸闭包）**的

  > `mas_makeConstraints:` 的实现本质上就是：创建一个 `MASConstraintMaker`，**立刻**调用你传进来的 **block**，然后安装约束，整个过程当场结束，不会把 **block** 存到任何被 `self` 持有的地方，自然也就**不会形成 self ↔︎ block 的循环引用**。

* 只有当**闭包会被保存/逃逸**时才需要 `weak self`，例如：

  - 把 **block** 存成 `self.someBlock = ^{ ... self ... };`（典型循环引用）
  - 传给会把 **block** 保存在属性里的对象，而这个对象又被 `self` 强持有

### <span id="jobs-toc-heading-333" data-jobs-toc="v2">4.26、**Objc**.字典 🆚 [**Swift**](https://developer.apple.com/swift/).字典 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* **Objc**.字典`NSDictionary<id<NSCopying>, id> *dict;`

  * Key：对象类型、实现了 `NSCopying` 协议、**最好是不可变对象** & 哈希稳定（唯一）、不可为<font color=red>**nil**</font>。
    * ➤ 可以直接做OC.**NSDictionary**.Key的：`NSString *`、`NSNumber *`、`NSDate *`、自己实现了`NSCopying`的类
  * Value：可以是任意对象（原始类型要装箱成 `NSNumber` / `NSValue`）；不能是基本数据类型、不可为<font color=red>**nil**</font>（要用 `NSNull`）

* [**Swift**](https://developer.apple.com/swift/).字典（字典和数组都是用[]进行包裹）

  * Key：必须是 `Hashable`（即，必须能比较相等：`Equatable` ➕ 必须能提供哈希值：`func hash(into:)`）、**最好是不可变对象** & 哈希稳定（唯一）

    * ➤ 可以直接做[**Swift**](https://developer.apple.com/swift/).**Dictionary**.Key的：`String`/`Int` / `Double` / `Bool`/`UUID`/`enum`（不带关联值的自动 Hashable；带关联值需让它遵守亦可以）/自定义的结构体/枚举/类，需遵守 `Hashable`

    * Key 可以是 Optional

      ```swift
      var dict: [String?: String] = [
          nil: "空 key",
          "a": "值 A"
      ]

      let value = dict[nil] // "空 key"
      ```

  * Value：没有约束，任意类型都行（<font color=red>但字典里的 Value 类型必须统一</font>）

    ```swift
    // 全是 Int
    var d1: [String: Int] = [
        "sd": 1,
        "fg": 2
    ]
    // 全是 String
    var d2: [String: String] = [
        "sd": "1",
        "fg": "2"
    ]
    // 类似 OC 的 id
    var d3: [String: Any] = [
        "sd": 1,         // Int
        "fg": "2",       // String
        "arr": [1, 2, 3] // [Int]
    ]
    // 用的时候自己解：
    if let n = d3["sd"] as? Int { ... }
    if let s = d3["fg"] as? String { ... }
    ```

### <span id="jobs-toc-heading-334" data-jobs-toc="v2">4.27、数组是引用类型还是值类型❓<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

*  语言视角：**Array** 是 **struct**，属于值类型

  ```swift
  var a = [1, 2, 3]
  var b = a     // 这里从语义上讲是「复制了一份」

  b.append(4)

  print(a)  // [1, 2, 3]
  print(b)  // [1, 2, 3, 4]
  ```

* 实现视角：底层确实有“对象”，但对其隐藏了

  * 虽然语义是值类型，但为了性能，[**Swift**](https://developer.apple.com/swift/) **不会每次赋值就真的立刻拷贝整块内存**，而是：数组本体 (`Array<T>`) 是一个 `struct`，里面持有一个指向堆上（一个 **引用类型的存储对象**） 的引用

    ```swift
    var a = [1, 2, 3]
    var b = a     // 此时 a 和 b 共享同一个底层 buffer（RC = 2）
    b.append(4)   // 发现 buffer 被多方共享 ⇒ 触发 Copy-on-Write ⇒ 为 b 拷贝一份新 buffer
    ```

### <span id="jobs-toc-heading-335" data-jobs-toc="v2">4.28、<font color=red id="swift-cow-example">**C**</font>opy-<font color=red>**O**</font>n-<font color=red>**W**</font>rite（**第一次写入且有共享时**：才真的复制）<a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> * **定义**：当你复制一个值类型的时候，[**Swift**](https://developer.apple.com/swift/) 不会立即复制它的底层存储，而是让两个变量共享同一块内存
> * <font color=red>**COW**</font> 本质：struct + 内部 class（引用存储）
> * **触发拷贝的时机**：一旦其中一个变量尝试 **写入（修改）** 数据，[**Swift**](https://developer.apple.com/swift/) 才会真正复制一份新的内存，以保证<u>值语义</u>的正确性
> * 为什么这样设计？
>   * **性能优化**：避免不必要的深拷贝，提升效率
>   * **值语义安全**：对外表现上 `Array` 仍然是<u>值类型</u>，互不影响
>   * **内存友好**：只有在真的需要修改时，才额外分配内存
> * 内存管理细节（**COW**的运行机制）
>   * [**Swift**](https://developer.apple.com/swift/) 底层用一个 **引用计数的 buffer** 来存放元素
>   * 每次赋值，引用计数 +1；
>   * 当有人写入时，发现引用计数 > 1，就触发拷贝 → 新 buffer

* 没有修改 → 不会拷贝

  ```swift
  var a = [1, 2, 3]
  var b = a   // 这里只是增加引用计数，共享存储
  print(a === b) // Swift 不允许直接 === 比较数组，但内部确实指向同一块存储
  ```

* 修改时 → 才会拷贝

  ```swift
  var a = [1, 2, 3]
  var b = a   // 共享存储
  b.append(4) // 🚨 此刻触发 copy-on-write，b 拷贝一份新的存储
  print(a)    // [1, 2, 3]
  print(b)    // [1, 2, 3, 4]
  ```

* 概念图

  * **COW**概念图（共享→写入→分裂）

    ```mermaid
    graph LR
        subgraph "赋值后（尚未写入）"
            A["var a"]
            B["var b"]
            Buf1["Buffer #1: [1,2,3]"]
            A --> Buf1
            B --> Buf1
            note1["引用计数 = 2"]
            Buf1 --- note1
        end

        subgraph "b 发生写入（append 4）"
            A2["var a"]
            B2["var b"]
            Buf1b["Buffer #1: [1,2,3]"]
            Buf2["Buffer #2: [1,2,3,4]"]
            A2 --> Buf1b
            B2 --> Buf2
            note2["写时拷贝触发 → b 获得新缓冲"]
            Buf2 --- note2
        end

        A -.-> A2
        B -.-> B2
    ```

  * 时间线（谁什么时候共享/拷贝）

    ```mermaid
    sequenceDiagram
        participant Dev as 你（代码）
        participant A as 变量 a
        participant B as 变量 b
        participant Buf1 as Buffer #1([1,2,3])
        participant Buf2 as Buffer #2

        Dev->>A: var a = [1,2,3]
        A->>Buf1: 绑定存储（RC=1）

        Dev->>B: var b = a
        B->>Buf1: 共享存储（RC=2）\n（尚未拷贝）

        Dev->>B: b.append(4)
        Note over B,Buf1: 发现 RC>1 -> 触发 COW
        B-->>Buf2: 复制 Buffer（新建）\n写入 4 -> [1,2,3,4]

        A-->>Buf1: 仍指向旧缓冲\n值保持 [1,2,3]
        B-->>Buf2: 指向新缓冲\n值为 [1,2,3,4]
    ```

  * 状态流转（决策视角）

    ```mermaid
    flowchart TD
        S["复制赋值: b = a"] --> C{"是否写入?"}
        C -- 否 --> Share["共享同一缓冲<br/>(无拷贝, RC+=1)"]
        C -- 是 --> RC{"引用计数 > 1 ?"}
        RC -- 否 --> InPlace["独占缓冲<br/>原地修改"]
        RC -- 是 --> Copy["分配新缓冲<br/>拷贝后写入"]
    ```

### <span id="jobs-toc-heading-336" data-jobs-toc="v2">4.29、混编 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 和 [**Swift**](https://www.swift.org/) 会增加包体大小吗？ <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> **只要新增实现实际被链接、资源实际被复制，通常都会产生包体增量；但两种方向的增量往往不对称：[Objective-C](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 主工程首次引入 [Swift](https://www.swift.org/) 通常更明显，[Swift](https://www.swift.org/) 主工程加入少量 [Objective-C](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 通常较小。**

| 项目结构 | 常见包体变化 |
| --- | --- |
| [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 为主，首次加入 [**Swift**](https://www.swift.org/) | 通常更明显，可能存在一次性的 [**Swift**](https://www.swift.org/) 基础成本 |
| [**Swift**](https://www.swift.org/) 为主，加入部分 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) | 通常较小，主要增加 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 代码、元数据和资源 |
| 已经是 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) + [**Swift**](https://www.swift.org/) 混编 | 继续加入任一语言时，主要取决于新增代码、依赖和资源 |

* **[Objective-C](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 为主，首次加入 [Swift](https://www.swift.org/)**

  * 除 [**Swift**](https://www.swift.org/) 业务代码外，还会增加 [**Swift**](https://www.swift.org/) 类型、协议、泛型、反射，以及与 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 互操作所需的元数据。
  * [**Swift**](https://www.swift.org/) 5 的 ABI 稳定运行时从 iOS 12.2 开始作为系统组件提供。最低系统版本早于 iOS 12.2 时，面向旧系统的变体可能需要携带 [**Swift**](https://www.swift.org/) 运行库；运行在较新系统的 App Store 变体可通过 App Thinning 获得更小体积。
  * 即使最低系统版本高于 iOS 12.2，Xcode 仍可能根据使用到的 [**Swift**](https://www.swift.org/) 特性、兼容库和嵌入产物决定需要随 App 携带的内容。`ALWAYS_EMBED_SWIFT_STANDARD_LIBRARIES` 用于控制包装类 Target 是否始终嵌入 [**Swift**](https://www.swift.org/) 标准库，不应仅为解决包体问题盲目开启。
  * 因此，加入第一个 [**Swift**](https://www.swift.org/) 文件可能比继续加入第十个 [**Swift**](https://www.swift.org/) 文件更显著；但当前多数项目的最低系统版本已经高于 iOS 12.2，“首次加入 [**Swift**](https://www.swift.org/) 就固定增加数 MB”不能再作为通用结论。
  * 参考：[**Swift ABI 稳定性说明**](https://www.swift.org/blog/abi-stability-and-apple/)、[**Swift 5 Release Notes for Xcode 10.2**](https://developer.apple.com/documentation/xcode-release-notes/swift-5-release-notes-for-xcode-10_2)、[**Xcode Build Settings Reference**](https://developer.apple.com/documentation/xcode/build-settings-reference)。

* **[Swift](https://www.swift.org/) 为主，加入部分 [Objective-C](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html)**

  * [**Swift**](https://www.swift.org/) 相关运行时与元数据成本已经存在，新增内容通常是 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 编译后的机器码、类、方法、Selector、Category 等元数据，以及依赖携带的资源。
  * [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) Runtime、Foundation 和 UIKit 由系统提供，不会因为加入几个 `.m` 文件再给 App 打包一套 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 运行环境。
  * 所以在代码规模、依赖和资源相近时，[**Swift**](https://www.swift.org/) 主工程加入少量 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 的额外成本，通常小于纯 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 工程首次加入 [**Swift**](https://www.swift.org/)。

* **真正决定包体增量的常见因素**

  * [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 静态库为加载 Category 常配置 `-ObjC`，可能让链接器保留更多目标文件；`-all_load`、`-force_load` 的影响通常更明显。
  * [**Swift**](https://www.swift.org/) 大量使用复杂泛型或跨模块特化时，编译器可能为不同类型生成多份机器码。
  * 动态 Framework 会附带自身 Mach-O、签名和语言元数据；为了少量能力引入大型 SDK，往往比语言混编本身更占空间。
  * 图片、Bundle、字体、音视频等资源，以及同一依赖被重复打包，常常比 [**Swift**](https://www.swift.org/) / [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 代码本身更大。
  * Debug 包含更多符号和未优化代码，不能用来判断正式包体。

* **正确比较方式**

  ```text
  相同 Xcode、部署版本、架构和依赖
  → 分别生成 Release Archive
  → Distribute App 并生成 App Thinning Size Report
  → 比较同一设备变体的下载大小与安装大小
  ```

  `.xcarchive`、导出的 `.ipa`、App Store 下载大小和安装后大小不是同一个指标。Xcode 报告适合本地对比，上传后的 App Store Connect 设备变体数据最接近用户实际结果。参考：[**Reducing your app’s size**](https://developer.apple.com/documentation/xcode/reducing-your-app-s-size)、[**App Store Connect 构建大小说明**](https://developer.apple.com/help/app-store-connect/manage-builds/view-builds-and-metadata/)。

* **结论速记**

  ```text
  纯 Objective-C → 首次加入 Swift：
  可能支付一次 Swift 基础成本，增量相对明显。

  纯 Swift → 加入 Objective-C：
  通常只增加 Objective-C 代码、元数据和资源，增量相对较小。

  已经混编 → 继续增加任一语言：
  主要看新增代码、链接方式、第三方依赖和资源，不再有明显的首次混编成本。
  ```

  不需要仅为了包体刻意拒绝少量 [**Swift**](https://www.swift.org/) / [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 混编；优先检查大型 SDK、重复 Framework、资源文件、链接器加载参数、[**Swift**](https://www.swift.org/) 泛型特化和 Release 优化。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
