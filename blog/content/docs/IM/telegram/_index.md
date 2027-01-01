---
title: "telegram"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 820
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - Telegram 源码文件索引 - 01 启动与会话列表 - 02 点击发送与入队 - 03 本地存储与列表 - 04 网络与确认回写 - 05 补差与已读 - 06 工程如何生成 - 一、Telegram iOS 专题 · 从下载到运行 - 1.1、从 Telegram 官网找到源码地址 - 1.1.1、对"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [Telegram 源码文件索引](#tg-files)
  - [01 启动与会话列表](#tg-files-start)
  - [02 点击发送与入队](#tg-files-send)
  - [03 本地存储与列表](#tg-files-storage)
  - [04 网络与确认回写](#tg-files-network)
  - [05 补差与已读](#tg-files-sync)
  - [06 工程如何生成](#tg-files-build)
- [一、Telegram iOS 专题 · 从下载到运行](#tg-source)
  - [1.1、从 Telegram 官网找到源码地址](#tg-download)
    - [1.1.1、对照一下，下载脚本替你做了什么](#tg-download-helper)
  - [1.2、Bazel 是什么，Telegram 为什么用它](#tg-project)
  - [1.3、一步步生成 Telegram.xcodeproj](#tg-build)
  - [1.4、打开工程后，怎么读第一条报错](#tg-log)
  - [1.5、在模拟器运行，停在第一个断点](#tg-simulator)
    - [1.5.1、第三步，用 Xcode 跑起来](#tg-run)
    - [1.5.2、排查时，如何单独验证主应用能否编译](#tg-cli-simulator)
  - [1.6、用自己的 Apple 团队在真机运行](#tg-device)
  - [1.7、能启动，为什么登录失败](#tg-login)
- [二、先认清谁管哪件事](#tg-map)
  - [2.1、熟悉的 iOS 框架去哪了？](#tg-frameworks)
  - [2.2、第一版就有这套架构吗？哪些能力值得自己做？](#tg-build-or-reuse)
- [三、按下发送，为什么气泡能立刻出现](#tg-send)
  - [3.1、先顺着回调找到真正的入队点](#tg-entry)
  - [3.2、一条消息为什么有好几个编号](#tg-identities)
  - [3.3、写入后谁启动网络请求](#tg-outbox)
- [四、快速确认、正式结果和已读各证明了什么](#tg-confirm)
  - [4.1、屏幕上的勾和网络日志要分开看](#tg-quick-ack)
  - [4.2、正式结果如何找回原来的气泡](#tg-mapping)
  - [4.3、真实案例：已经拿到编号 8，为什么还留着本地编号](#tg-deferred)
  - [4.4、正式结果丢失、明确失败与手动重发](#tg-retry)
- [五、收消息，断线后怎样补齐](#tg-sync)
  - [5.1、先选对同步分支，再下断点](#tg-routes)
  - [5.2、动手算一遍缺口，留意部分重叠](#tg-pts)
  - [5.3、别把三种缺口都叫作翻页](#tg-difference)
  - [5.4、为什么先写内容，再推进游标](#tg-transaction)
- [六、回到手机，列表、已读与后台各做什么](#tg-ui)
  - [6.1、沿着历史订阅找列表刷新](#tg-history)
  - [6.2、对方打开聊天后，双勾从哪里来](#tg-read)
  - [6.3、系统推送与前台追赶](#tg-background)
- [七、三次跟读，把源码变成自己的练习](#tg-lab)
- [八、FAQ：面试时怎样讲出证据](#tg-faq)
  - [8.1、退出聊天页面，消息就不发了吗？](#tg-q-outbox)
  - [8.2、快速确认到了，服务器还可能拒绝发送吗？](#tg-q-ack)
  - [8.3、消息仍有本地 ID，能直接把它重发吗？](#tg-q-id)
  - [8.4、如果回包直接丢了，还能靠随机值去重吗？](#tg-q-retry)
  - [8.5、发现编号跳了一条，马上拉差量吗？](#tg-q-sync)
  - [8.6、看过开源代码，没有线上项目经验，怎么说明自己的水平？](#tg-q-ui)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：537（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

你在 Xcode 里打开聊天页，想找发送成功后那句 `reloadData()`。顺着「发送」一路搜下去，却先看见有人往数据库写了一条待发消息。页面为什么会动？发完马上返回，原来的聊天页都释放了，又是谁在等网络回调？

**第一次读，先选一个你会在项目里碰到的问题。**

- 点发送就出现气泡，飞行模式下也一样。先看[谁把消息写进本地](#tg-entry)，再看[谁告诉列表有变化](#tg-history)。
- 退出页面还在发。跟着[待发队列](#tg-outbox)找找工作由谁接走，顺便对照[把任务放在控制器里会怎样](../#case-relaunch)。
- 明明有了服务器编号，杀掉 App 再进来，为什么还留着本地编号？[看第 5 条和第 8 条之间的空白](#tg-deferred)，比一开始啃完所有同步代码更容易理解。
- 电脑读完了，手机还有红点。看[读到哪儿这件事怎么传回来](#tg-read)，再去[把三次通知故意弄乱](../#case-unread)。
- 聊天页搜不到熟悉的布局约束。[对照常用框架找源码](#tg-frameworks)，再看[第一版、Swift 重写和自研成本](#tg-build-or-reuse)。

本文只跟普通用户间的单条短文本云端私聊，排除定时、机器人、付费、媒体组和秘密聊天。源码链接固定到 [**GitHub**](https://github.com) 官方仓库的 [`4334a025cfdf`](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f)。文内区分协议承诺、这份客户端源码能证明的行为和需要实测的问题。[模拟器实测](#tg-simulator)到了未登录欢迎页，另跑过[区间判断实验](#tg-pts)。下文的收发路径来自源码走读。没有用真实账号收发，也没有执行上游的整套测试或观察服务端内部实现。

[从下载到运行](#tg-source) · [查 31 个源码文件](#tg-files) · [返回 IM 面试导读](../) · [打开三维学习页](../html-index-html/) · [Mac 脚本](../../../jobs-html/docs/IM/【MacOS】Telegram%20源代码下载.command) · [Windows 工具包](../../../jobs-html/docs/IM/【WindowsOS】Telegram%20源代码下载.zip) · [为什么找不到主工程](#tg-project) · [面试自测](#tg-faq)

## <span id="tg-files">Telegram 源码文件索引</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**想查「点了发送，谁让气泡出现」？** 先在手头的源码目录里搜 `EnqueueMessage.swift`，打开后按 `⌘F` 搜 `enqueueMessages(transaction:`。如果想找「发完怎么还在转」，直接跳到[网络与确认回写](#tg-files-network)。

这 31 个文件按你要解决的问题分成 6 组。文件名链接打开报告对应的 `4334a025cfdf` 版本。表里的目录都从包含 `versions.json` 的源码根目录算起，整份源码搬到哪儿都能查。

**搜出同名文件，先核对目录。** 比如 `ChatController.swift`，看聊天页实现要选 `TelegramUI` 里的那份，打开 `AccountContext` 里的同名文件会先看到协议。已经生成工程可以在 [**Xcode**](https://developer.apple.com/xcode/) 按 `⌘⇧O` 搜文件。只下载了主仓也能用编辑器搜索整个目录。

**新版本找不到文件，改搜最后一列的关键词。** 用编辑器在整个源码目录里搜，沿着调用位置找新实现。文件和符号都改名时，点表里的旧版文件，对照旁边的调用代码。下面的分组只描述报告版本。

[启动与会话列表](#tg-files-start) · [点击发送与入队](#tg-files-send) · [本地存储与列表](#tg-files-storage) · [网络与确认回写](#tg-files-network) · [补差与已读](#tg-files-sync) · [工程如何生成](#tg-files-build)

### <span id="tg-files-start">01 启动与会话列表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

想知道点开图标后，为什么有的人进登录页，有的人进聊天列表？从 `main.m` 的最后两个参数追起。

| 文件名与所在目录 | 管哪件事 | 打开文件后搜 |
| --- | --- | --- |
| [`main.m`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/Telegram-iOS/main.m#L5)<br>`Telegram/Telegram-iOS/` | App 从这里进来。看最后两个参数，系统要创建哪两个对象？ | `UIApplicationMain` |
| [`Application.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/Telegram-iOS/Application.swift#L3)<br>`Telegram/Telegram-iOS/` | 在这里找到上一行的 `Application`。这个类继承 `UIApplication`，启动后的业务往下看。 | `@objc(Application)` |
| [`AppDelegate.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AppDelegate.swift#L342)<br>`submodules/TelegramUI/Sources/` | 启动回调到了。顺着账号初始化往下读，找出什么时候显示登录页。 | `didFinishLaunchingWithOptions` |
| [`ApplicationContext.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ApplicationContext.swift#L101)<br>`submodules/TelegramUI/Sources/` | 已登录时谁持有账号和主界面？和同文件里的 `UnauthorizedApplicationContext` 对照着看。 | `AuthorizedApplicationContext` |
| [`TelegramRootController.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/TelegramRootController.swift#L206)<br>`submodules/TelegramUI/Sources/` | 聊天列表从哪儿来？接着看 `makeChatListController`，找到根控制器装配标签页的位置。 | `addRootControllers` |

### <span id="tg-files-send">02 点击发送与入队</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先从发送按钮走到本地入库，再看谁接手网络请求。这四个文件各管一段。

| 文件名与所在目录 | 管哪件事 | 打开文件后搜 |
| --- | --- | --- |
| [`ChatController.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatController.swift#L253)<br>`submodules/TelegramUI/Sources/` | 聊天页控制器的实现。搜 `sendCurrentMessage:` 看它如何把发送动作交给界面节点。 | `ChatControllerImpl` |
| [`ChatControllerNode.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L5546)<br>`submodules/TelegramUI/Sources/` | 从输入框取出文字，整理成待发内容。往下找 `self.sendMessages`，看看数据交给了谁。 | `func sendCurrentMessage` |
| [`EnqueueMessage.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L917)<br>`submodules/TelegramCore/Sources/PendingMessages/` | 把这次发送写进本地事务。找 `.Unsent`，就知道请求还没回来，气泡为什么已经出现了。 | `enqueueMessages(transaction:` |
| [`PendingMessageManager.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L437)<br>`submodules/TelegramCore/Sources/State/` | 待发编号变了，谁接着干活？跟到 `beginSendingMessages` 和 `sendMessageContent`，看退出聊天页后谁还在发。 | `updatePendingMessageIds` |

**跟到 `self.sendMessages` 就断了？** 这个回调在另一个文件里赋值。打开 [`ChatControllerLoadDisplayNode.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift#L1000)，搜 `self.chatDisplayNode.sendMessages =`，再往下找 `enqueueMessages`。这一步把输入框和入队连了起来。[对照完整调用过程](#tg-entry)

### <span id="tg-files-storage">03 本地存储与列表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

一边看数据库改了哪条记录，一边看屏幕上哪一行跟着变。中间的订阅过程见[聊天列表怎么刷新](#tg-history)。

| 文件名与所在目录 | 管哪件事 | 打开文件后搜 |
| --- | --- | --- |
| [`Postbox.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/Postbox.swift#L58)<br>`submodules/Postbox/Sources/` | 从一次事务里放入消息。继续看 `postbox.addMessages`，找到实际写入历史的位置。 | `func addMessages` |
| [`Message.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/Message.swift#L3)<br>`submodules/Postbox/Sources/` | 同一条消息怎么认？对照 `MessageId`、`MessageIndex` 和 `MessageFlags`，把身份、排序和发送状态分开看。 | `struct MessageId` |
| [`MessageHistoryTable.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/MessageHistoryTable.swift#L512)<br>`submodules/Postbox/Sources/` | 查新消息怎么加到历史里。再搜 `func updateMessage`，对比更新旧记录时要改哪些索引。 | `func addMessages` |
| [`MessageHistoryUnsentTable.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/MessageHistoryUnsentTable.swift#L35)<br>`submodules/Postbox/Sources/` | 这张表只记待发送的消息编号。对照 `remove` 和 `get`，看一条记录什么时候不再待发。 | `func add` |
| [`ChatHistoryListNode.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryListNode.swift#L355)<br>`submodules/TelegramUI/Sources/` | 数据库的历史记录变了，聊天列表该插入、删除还是更新哪些行？从这里跟到界面。 | `mappedChatHistoryViewListTransition` |

### <span id="tg-files-network">04 网络与确认回写</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

这里沿着 [MtProtoKit 分支](#tg-quick-ack)追。收到快速确认、拿到正式结果和对方已读，分别发生在不同阶段。

| 文件名与所在目录 | 管哪件事 | 打开文件后搜 |
| --- | --- | --- |
| [`Network.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Network/Network.swift#L1464)<br>`submodules/TelegramCore/Sources/Network/` | 普通文本发送走的请求入口之一。看快速确认和正式结果怎么分别交给调用方。 | `requestWithAdditionalInfo` |
| [`MtProtoKitEngine.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Network/MtProtoKitEngine.swift#L404)<br>`submodules/TelegramCore/Sources/Network/` | 看上层的请求怎样变成 `MTRequest`，又把接收结果的回调交给谁。 | `func add(_ request: NetworkEngineRequest` |
| [`MTRequestMessageService.m`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/MtProtoKit/Sources/MTRequestMessageService.m#L855)<br>`submodules/MtProtoKit/Sources/` | 服务器回包时，按请求号找到等待中的请求。区分这个号和聊天气泡的消息编号。 | `rpcResultMessage.requestMessageId` |
| [`ApplyUpdateMessage.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L167)<br>`submodules/TelegramCore/Sources/State/` | 发送成功后回写原消息。搜 `DeferredCloudIdMessageAttribute`，看哪种情况下要暂时保留本地号。 | `func applyUpdateMessage` |
| [`DeferredCloudIds.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/DeferredCloudIds.swift#L77)<br>`submodules/TelegramCore/Sources/State/` | 刚才暂存的正式编号何时能用？检查 `sentMessageCloudIdIsInPlace` 的判断，再看如何替换。 | `func applyDeferredCloudIds` |

### <span id="tg-files-sync">05 补差与已读</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

断网后回来，先判断漏没漏更新，再查谁安排补拉。只想排查红点，就直接看 `SynchronizePeerReadState.swift`。

| 文件名与所在目录 | 管哪件事 | 打开文件后搜 |
| --- | --- | --- |
| [`AccountStateManager.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager.swift#L568)<br>`submodules/TelegramCore/Sources/State/` | 实时更新从哪里交进来？再找 `addUpdateGroups`，看成组的更新怎么排队处理。 | `func addUpdates` |
| [`SyncSequencing.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/SyncSequencing.swift#L43)<br>`submodules/TelegramCore/Sources/State/Sync/` | 拿本地进度和这批更新的范围比较，判断已经处理、可以接上，还是漏了一段。 | `func classify(local:` |
| [`AccountStateManager+FetchDifference.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager+FetchDifference.swift#L12)<br>`submodules/TelegramCore/Sources/State/` | 发现缺口后，谁安排补拉？跟到 `fetchAndApplyDifference` 看这一轮结束后还要不要继续。 | `func runFetchDifference` |
| [`SynchronizePeerReadState.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/SynchronizePeerReadState.swift#L465)<br>`submodules/TelegramCore/Sources/State/` | 本机读到哪条了？看 `push` 和 `validate` 两个开关，区分上报进度和向服务端核对进度。 | `func synchronizePeerReadState` |
| [`SequenceSpanTests.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Tests/StateSync/SequenceSpanTests.swift#L25)<br>`submodules/TelegramCore/Tests/StateSync/` | 用测试里的具体数字反推缺口规则，再试试前面已缺一段时，后面的更新还能不能直接用。 | `testAnythingElseIsAGap` |

### <span id="tg-files-build">06 工程如何生成</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

前四个在源码根目录。找 `BUILD` 时记得选 `Telegram` 目录里的那份。想实际编译，接着看[生成主工程](#tg-build)和[模拟器实测](#tg-simulator)。

| 文件名与所在目录 | 管哪件事 | 打开文件后搜 |
| --- | --- | --- |
| [`README.md`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/README.md#L14)<br>根目录 | 这个版本的官方构建说明。换版本后，先读手头那份说明，再决定要执行哪些命令。 | `Quick Compilation Guide` |
| [`versions.json`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/versions.json#L3)<br>根目录 | 看这个提交要求的 Xcode 和 Bazel 版本，核对本机工具链。 | `"xcode"` |
| [`.gitignore`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/.gitignore#L36)<br>根目录 | 看主工程文件的 Git 忽略规则，下一行还有例外。 | `*.xcodeproj` |
| [`MODULE.bazel`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/MODULE.bazel#L223)<br>根目录 | 看生成工程的规则从哪儿来。这里指定仓库内的本地规则目录。 | `rules_xcodeproj` |
| [`BUILD`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2097)<br>`Telegram/` | 这里定义生成工程的目标。同文件再找 `ios_application`，看真正构建 App 的目标。 | `Telegram_xcodeproj` |
| [`Make.py`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/Make.py#L520)<br>`build-system/Make/` | 官方命令 `generateProject` 进入这里准备工程。留意生成前对正在运行的 Xcode 做了什么。 | `def generate_project` |
| [`ProjectGeneration.py`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/ProjectGeneration.py#L12)<br>`build-system/Make/` | 把工程目标拼成 Bazel 命令。找 `_xcodeproj`，就能对上 `Telegram/BUILD` 中的名字。 | `def generate_xcodeproj` |

## 一、<span id="tg-source">Telegram iOS 专题 · 从下载到运行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

第一次拉下代码，你可能会按习惯找 `.xcodeproj`。找不到，打开 `main.m` 却能看到 `UIApplicationMain`。代码已经在这里了，**还缺一份告诉 Xcode 该编译哪些文件、链接哪些库的工程**。这份工程要在你的 Mac 上生成。

1. **[找官方地址，下载源码](#tg-download)**　从官网点到 GitHub，用 `origin` 和提交号确认手上的代码。
2. **[为什么要多用一个 Bazel](#tg-project)**　打开 `Telegram/BUILD`，看看平时勾选的 Target Membership 在哪里。
3. **[生成 Telegram.xcodeproj](#tg-build)**　先看到 `main.m`，再让 Xcode 能搜到 `ChatController.swift`。
4. **[在模拟器上运行](#tg-simulator)**　用同一份源码跑到 `Start Messaging`，在 `main.m` 停一次断点。
5. **[用自己的签名上真机](#tg-device)**　把自己的 Team、应用标识和 App Group 对齐。此节为配置步骤，未装机验证。
6. **[能启动，为什么登录失败](#tg-login)**　对照一次 `API_ID_INVALID`，看清应用凭据和 Apple 签名各管什么。

**已经打开工程，按 ⌘R 却报错？** 先查[第一条构建错误](#tg-log)。想知道 Xcode 和 Bazel 怎么配合，可以打开[工程生成图和启动图](#tg-project)。已经能运行，就从[31 个源码文件](#tg-files)挑一处下断点。

本文按 Telegram iOS 13.5 的 [`4334a025cfdf`](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f) 复现。下面先教你手动操作。想对照自动化过程，再看 [Mac 脚本](../../../jobs-html/docs/IM/【MacOS】Telegram%20源代码下载.command) 或 [Windows 工具包](../../../jobs-html/docs/IM/【WindowsOS】Telegram%20源代码下载.zip)。Windows 可以下载和读代码，运行这里的 iOS 工程需要 Mac。

### 1.1、<span id="tg-download">从 Telegram 官网找到源码地址</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**第一步，认准源码入口。** 打开 [Telegram Apps](https://telegram.org/apps#source-code)，往下找 **Source code**，点 **Telegram for iOS** 旁的 GitHub 链接。页面上方同名的移动应用入口通向 App Store。遇到扫码登录页面，先回到 Source code。

**第二步，确认仓库归属。** 浏览器里应显示 [TelegramMessenger / Telegram-iOS](https://github.com/TelegramMessenger/Telegram-iOS)。在文件列表上方点 [Code → Local → HTTPS](https://docs.github.com/en/repositories/creating-and-managing-repositories/cloning-a-repository)，复制框里的地址。你会拿到 `https://github.com/TelegramMessenger/Telegram-iOS.git`。下载公开源码不需要 Telegram 账号。[Telegram 应用管理页](https://my.telegram.org/apps)用于之后申请接入服务的应用凭据。

**第三步，选一个版本。** 已有源码就直接做第四步。第一次手动练习，在终端进入打算存放源码的父目录。下面两种下载方式只选一种，都会创建 `Telegram-iOS`。若已存在同名目录，先核实内容，不要覆盖。

**跟本文逐行看，固定到这次实测的提交。** 在空目录里初始化 Git，给刚才复制的地址起个本地名字 `origin`，只取这个提交，再检出里面的文件。以下命令放在子 Shell 中，完成后终端会回到父目录。

```zsh
(
    set -e
    mkdir Telegram-iOS
    cd Telegram-iOS
    git init
    git remote add origin https://github.com/TelegramMessenger/Telegram-iOS.git
    git fetch --depth=1 --no-tags origin 4334a025cfdfcbf10ed5d98d5f07914797e7c19f
    git checkout --detach FETCH_HEAD
)
```

**只想看上游今天的代码**，可以改用下面的命令。`--depth=1` 省掉更早的提交历史。GitHub 的 Download ZIP 也能读主仓，但解压后缺少 `.git`，没法照下面的 Git 步骤核对版本或补齐子模块。

```zsh
git clone --depth=1 https://github.com/TelegramMessenger/Telegram-iOS.git
```

**第四步，亲手核对。** 在终端输入 `cd` 后敲一个空格，把源码文件夹从访达拖进终端，回车。手动下载的目录叫 `Telegram-iOS`，脚本下载的可能有版本后缀。看到 `versions.json` 和 `Telegram` 才算站在源码根目录。后面的命令都从这一层开始。

```zsh
git remote get-url origin
git rev-parse --short=12 HEAD
grep -n UIApplicationMain Telegram/Telegram-iOS/main.m
```

第一行告诉你从哪儿下载，第二行告诉你拿到了哪一版，第三行能找到 App 启动代码。固定版的短提交号应为 `4334a025cfdf`。跟随最新分支时，版本要求、文件位置和行号都可能改变。

#### 1.1.1、<span id="tg-download-helper">对照一下，下载脚本替你做了什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**跟着本文找行号，选 iOS 的固定版本。** 在 Mac 上，保存 [Mac 脚本](../../../jobs-html/docs/IM/【MacOS】Telegram%20源代码下载.command)，双击 `.command`，回车进入 [**fzf** 菜单](../../../jobs-html/docs/IM/index.html#shell)，选 iOS 和「下载报告对应版本」。在 Windows 上，打开 [Windows 工具包](../../../jobs-html/docs/IM/【WindowsOS】Telegram%20源代码下载.zip)（网页下载的先解压），双击 `【WindowsOS】Telegram 源代码下载.cmd`，也选 iOS 的固定版本。两端都用 [**Git**](https://git-scm.com/) 浅拉主仓，先取指定提交的代码，省去旧历史。只读代码用不到 Python、Bazel 或 Telegram 账号。

**拿到代码先做个小验证。** 打开 `Telegram-iOS-4334a025cfdf/Telegram/Telegram-iOS/main.m`，找到 `UIApplicationMain`，看最后两个参数。能看到这行，就可以按[启动与会话列表](#tg-files-start)往下读。Windows 上也能直接查这些文件。要编译这款 iOS App，换到装有 Xcode 的 Mac 看[模拟器实测](#tg-simulator)。

**Mac 上看到两次询问，先读清楚动词。**

| 终端在问什么 | 直接回车 | 输入 `n` 再回车 |
| --- | --- | --- |
| 是否覆盖已有目录 | 同意覆盖。改过代码时先停下来确认 | 保留已有源码，继续看工程提示 |
| 是否生成工程 | 在刚下载的目录里准备依赖并生成 | 暂时只读源码 |
| 是否打开已有工程 | 用 Xcode 打开匹配的 `Telegram.xcodeproj` | 跳过打开操作 |

有了匹配的工程，脚本就问你要不要打开，省去重新生成的时间。首次生成时，脚本跳过当前提交中 [`Make.py` 的两次窗口操作](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/Make.py#L560-L575)，其他项目可以继续开着。生成成功只显示路径，等你双击打开。

从脚本旁的 `Telegram-iOS-4334a025cfdf` 进去，打开 `Telegram/Telegram.xcodeproj` 就是这份源码生成的主工程。选最新版时，默认目录换成 `Telegram-iOS-latest`，里面的工程路径相同。行号对不上就用[文件索引](#tg-files)里的函数名找。想读 Android、桌面端或 Web，先看[各客户端该用什么打开](../#telegram)。

**第一眼先看 `submodules/`。** 这个目录名很容易误导人。用 `git ls-tree HEAD:submodules` 看，`TelegramUI`、`TelegramCore`、`Postbox` 都是主仓的普通目录。对这次提交的主仓树按后缀计数，包含 8,425 个 `.swift`、979 个 `.m` 和 5,638 个 `.h` 文件，含第三方和测试文件，未展开子仓。另有 14 处真正的 [**子模块引用**](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/.gitmodules#L1-L43)，例如 `third-party/webrtc/webrtc`。所以读发消息的实现时，你可以先打开主仓里的 `EnqueueMessage.swift`。准备编译时，再补外部子模块。

下载后用任意编辑器打开目录。先点开 [`ChatController.swift` 的发送入口](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatController.swift#L2534-L2550) 和 [`MTRequestMessageService.m` 的快速确认回调](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/MtProtoKit/Sources/MTRequestMessageService.m#L1155-L1166)，就能同时看到 <u>[**Swift**](https://www.swift.org/)</u> 与 <u>[**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html)</u> 的真实实现。缺少一个现成的主工程文件，影响的是打开工程的方式。

### 1.2、<span id="tg-project">Bazel 是什么，Telegram 为什么用它</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**你找的是双击入口，`main.m` 是运行入口。** 在 Xcode 里新建一个普通 App，Xcode 会把 Target、源码、资源和依赖等工程设置存进 `.xcodeproj` 包里的 `project.pbxproj`。Telegram 的主工程依然可以双击打开，只是团队把要长期维护的构建规则放进了 `BUILD` 等文本文件，主工程由这些规则在你的 Mac 上生成。拉齐子模块也不会自动多出一个 `Telegram.xcodeproj`。

[**Bazel**](https://bazel.build/about/intro) 是构建和测试工具。你指定要做出哪个 App，它会沿着依赖关系找到需要的模块，安排编译、链接和打包。真正编译 Swift、提供 iOS SDK、运行模拟器的仍是 Apple 工具链。日常写代码、下断点和按 `⌘R` 都可以留在 Xcode 中。

**一个最熟悉的动作，勾上 Target Membership。** 打开 [`Telegram/BUILD` 第 373 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L373-L386)，把下面三处连起来读。这里借用 Xcode 的操作帮你理解文件归属，生成工程里的 Target 和 Bazel 目标未必一一对应。

1. `name = "Main"` 下面的 `srcs` 收进 `Telegram-iOS/main.m`。接下来 `name = "Lib"` 的 `srcs` 收进了 `Telegram-iOS/Application.swift`。这就交代了各自要编译哪些文件。
2. 搜 `ios_application(`，找到 `name = "Telegram"`。[它的 `deps`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2089-L2092) 同时依赖 `:Main` 和 `:Lib`。上方的 [`frameworks`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2060-L2066) 还列着 `PostboxFramework` 和 `TelegramCoreFramework`。现在你知道两个入口文件和消息模块怎样进入同一个 App 了。
3. 再往下读 `xcodeproj(`。这个目标负责把刚才描述的 App 和测试等目标交给 Xcode 使用。`Make.py generateProject` 调用它。之后按 `⌘R`，可以在工程里找到 `Generate Bazel Dependencies` 构建阶段，看到 Xcode 还会调用 Bazel。

**明明用 Xcode 就能开发，为什么多这一层？** 试想给这个 App 增加 `ArrivalBadge.swift`。你希望自己按 `⌘R` 和同事在持续集成服务器上用命令行打包时都能编进它。先找负责这个模块的 `BUILD`，看看 `srcs` 里匹配文件的 `glob` 是否已经包含它。若是逐个列文件名，就把它加到对应目标里。工程结构有变时再生成 Xcode 工程。只在生成的工程里勾一次，下一次生成就可能丢失这项改动。

这里能看出两项工程收益。**同一份规则**既供命令行构建，又能生成 Xcode 工程，减少手工维护两套文件清单的机会。**明确的依赖关系**还能帮助 Bazel 安排互不依赖的工作并行执行，复用输入和编译选项等都匹配的缓存结果。改一个角标的颜色，未变的消息存储模块就有机会直接复用。

**也要算成本。** 第一次要配工具、下载依赖、生成工程，报错可能来自生成器、Bazel、编译器或签名。Xcode 原生也有增量构建，还可以用 `xcodebuild` 做持续集成。小项目用得顺手，完全可以继续维护常规工程。这里解释的是这份仓库能观察到的取舍，没有两套构建方案的同条件测速，也无法据此断定团队当年的决策过程。

想自己动手试一次，可以打开 [Bazel 独立教程](../../../jobs-html/docs/Bazel/index.html)，再回来读下面的两张图。[阅读 Markdown 原文](../../bazel/)

**在本地逐行找证据**，先用[第六组的文件名和搜索词](#tg-files-build)定位，再看下面几行。

| 文件 | 看哪里 | 能确认什么 |
| --- | --- | --- |
| [`.gitignore`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/.gitignore#L35-L37) | 第 36 行忽略 `*.xcodeproj`，下一行例外为 `*_Xcode.xcodeproj` | 主工程名不符合这个例外。忽略规则本身不会删除已被跟踪的文件 |
| [`Telegram/BUILD`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2033-L2038) | `ios_application(name = "Telegram", …)` | 它描述要构建的 iOS App |
| [同一文件的工程生成目标](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2096-L2104) | `xcodeproj` 规则名为 `Telegram_xcodeproj`，包含 `:Telegram` | 生成工程和编译应用是两件事。规则来自 [**rules_xcodeproj**](https://github.com/MobileNativeFoundation/rules_xcodeproj) |
| [`ProjectGeneration.py`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/ProjectGeneration.py#L17-L24) | 默认目标下拼出 `bazel run //Telegram:Telegram_xcodeproj` | 双斜杠后的 `Telegram` 是包，冒号后是生成工程的目标。这段用于看懂内部调用，直接操作时走下一节的完整命令 |
| [生成路径](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/ProjectGeneration.py#L50-L53) 和 [`Make.py`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/Make.py#L565-L575) | 把 `Telegram:Telegram` 映射到 `Telegram/Telegram.xcodeproj`，原版工具随后调用 `open` | 成功后就有常规的可双击工程入口 |

```mermaid
flowchart TB
    A[用 Git 浅拉 iOS 主仓] --> B{准备做什么}
    B -->|先读代码| C[按问题选文件名]
    C --> D[查相对目录，搜函数或类型名]
    B -->|Mac 上用 Xcode| P{已有匹配的工程吗}
    P -->|有，确认打开| J
    P -->|没有，确认生成| E[核对工具链与配置，在原目录补子模块]
    E --> F[官方 Make.py 的 generateProject]
    G[Telegram/BUILD 中的目标和依赖] --> H[Bazel 执行 rules_xcodeproj]
    F --> H
    H --> I[显示 Telegram/Telegram.xcodeproj]
    I -->|双击打开| J[在 Xcode 选择 Scheme 和设备后构建调试]
```

**工程入口和运行入口各在哪？** 工程入口供开发者双击打开。运行入口是进程启动时执行的代码。按下面的顺序读普通已登录分支，登录状态不同会走到另一个界面。

```mermaid
flowchart LR
    M[main.m] --> U[UIApplicationMain]
    U --> A[Application]
    U --> D[AppDelegate 启动回调]
    D --> S{账号状态}
    S -->|已登录| C[AuthorizedApplicationContext]
    S -->|未登录| L[UnauthorizedApplicationContext]
    C --> R[TelegramRootController]
    R --> H[会话列表]
```

1. [`main.m` 第 5 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/Telegram-iOS/main.m#L3-L6) 调用 `UIApplicationMain`，传入 `Application` 和 `AppDelegate`。前者是 [`UIApplication` 子类](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/Telegram-iOS/Application.swift#L1-L7)。
2. [`AppDelegate.swift` 第 342 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AppDelegate.swift#L342-L347) 进入启动回调。继续看[已授权上下文](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AppDelegate.swift#L1412-L1416)及[未登录分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AppDelegate.swift#L1474-L1478)。这里会响应异步状态，不能把行号先后当成同步调用栈。
3. [`ApplicationContext.swift` 第 182 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ApplicationContext.swift#L179-L184) 创建 `TelegramRootController`，[第 261 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ApplicationContext.swift#L258-L263) 调用 `addRootControllers`。到 [`TelegramRootController.swift` 第 216 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/TelegramRootController.swift#L206-L218) 就能找到会话列表。要看某一条消息怎么发，再跳到[第三章](#tg-send)。

### 1.3、<span id="tg-build">一步步生成 Telegram.xcodeproj</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

你平时从双击工程开始。这次分五步走，**补齐依赖、核对工具、选一份配置、生成工程、核对结果**。如果目录里已经有 `Telegram/Telegram.xcodeproj`，先去[检查工程和报错](#tg-log)，不用重新下载。

**第一步，补齐主仓引用的外部代码。** 在源码根目录运行以下命令。`.gitmodules` 写着去哪里找外部仓库，主仓的这次提交还指定了各仓库该用哪个版本。`--recursive` 会继续处理里面嵌套的仓库。

```zsh
git submodule update --init --recursive
git submodule status --recursive
```

[子模块状态](https://git-scm.com/docs/git-submodule)每行开头是空格，说明检出版本与记录一致。开头是 `-` 代表还没初始化，`+` 代表当前版本不同，`U` 代表有合并冲突。先检查自己的改动，别靠删除整个目录解决。

**第二步，核对工具链。** [安装完整 Xcode](https://developer.apple.com/xcode/)，打开一次完成首次设置。在 Xcode 设置里确认已安装 iOS 模拟器运行时。用下面几行核对工具版本，并检查官方脚本需要的 Python 环境。缺少模块或命令时报错就先停下来。

```zsh
cat versions.json
xcode-select -p
xcodebuild -version
python3 --version
python3 -I -B -c 'import ast, json.tool, ssl, zipfile, sys; print(sys.executable, sys.version)'
```

这里的 `python3` 运行 Telegram 自己的构建工具。Bazel 的版本写在 `versions.json` 里，官方工具会按这份约定准备它。第一次生成和编译会下载依赖并写入缓存，请预留磁盘空间。

**第三步，准备一份本地配置。** 只想看欢迎页，使用下方研读配置。要登录，先看[如何换掉占位凭据](#tg-login)。要装真机，先看[自己的签名配置](#tg-device)。Apple 签名和 Telegram 登录各自解决不同问题。

| 目标 | 需要准备什么 | 判断完成的依据 |
| --- | --- | --- |
| 阅读与搜索源码 | Git 拉下来的主仓 | 能打开这篇报告引用的文件 |
| 生成工程 | Git 子模块、Python 3、匹配版本的 [**Xcode**](https://developer.apple.com/xcode)、[**Bazel**](https://bazel.build/) 和本地配置 | 生成可打开的工程，仍需编译 |
| 使用自己的客户端访问服务 | 打开 [**Telegram 应用管理页**](https://my.telegram.org/apps)，查看已有应用或按[官方申请说明](https://core.telegram.org/api/obtaining_api_id)创建应用 | 获得应用级 `api_id` 和 `api_hash`，不要提交到仓库 |
| 登录、收发与真机调试 | 账号授权，真机还要配置应用标识、开发团队、签名及相关能力 | 能在目标设备运行并实际收发。应用凭据不能代替用户登录 |

**已经用脚本下载过 iOS 主仓**，在 Mac 上双击 `.command`，选「生成官方 Xcode 工程」。指定刚才的源码根目录，也就是能看到 `versions.json` 的那一层。已有匹配工程时，回车打开，无需再跑 Python 或 Bazel。

**第一次生成**，先核对提交号和本机 Xcode 版本。脚本默认用占位配置生成工程供研读。实际开发可从菜单选择自己的 JSON 配置，或使用 `--configuration`。确认后，脚本检查 Python 3，在原目录补齐递归子模块，调用官方工具，再检查生成的工程。[查看完整流程与保护措施](../../../jobs-html/docs/IM/index.html#shell)

**下面走手动路线。** 若刚才已用脚本生成了工程，直接去[核对输出](#tg-log)。上游 [Quick Compilation Guide](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/README.md#quick-compilation-guide) 里的这行命令把「取最新主仓」和「递归获取子模块」合在一起，`-j8` 允许并行取子模块。已经做过前两节的同学可以跳过这行。

```shell
git clone --recursive -j8 https://github.com/TelegramMessenger/Telegram-iOS.git
```

在下载后的源码根目录核对 [`versions.json`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/versions.json#L1-L7) 和工具链。本文版本标注 App 13.5、Xcode 27.1、Bazel 9.2.0。终端用 `xcode-select -p` 查看当前开发目录，用 `xcodebuild -version` 看工具链版本。只装命令行工具时仍需完整的 Xcode。版本不匹配先对照当前提交的要求。

**只学构建时，先看看脚本填了什么。** 在源码根目录创建一个仅当前用户可读的临时 JSON。下面使用和下载脚本一样的占位值，不能拿去登录或真机签名。请在同一个终端标签页继续下一步，让变量 `config` 保留刚创建的路径。

```zsh
config=$(mktemp "${TMPDIR:-/tmp}/telegram-study.XXXXXXXX") &&
cat > "$config" <<'JSON'
{
    "bundle_id": "org.example.telegramreader",
    "api_id": "0",
    "api_hash": "00000000000000000000000000000000",
    "team_id": "0000000000",
    "is_internal_build": "true",
    "is_appstore_build": "false",
    "appstore_id": "0",
    "app_specific_url_scheme": "tgstudy",
    "premium_iap_product_id": "",
    "enable_siri": false,
    "enable_icloud": false
}
JSON
```

**第四步，生成官方工程。** `generateProject` 让官方工具读配置、调用 Bazel，最后生成 `Telegram/Telegram.xcodeproj`。`--xcodeManagedCodesigning` 选择 Xcode 管理签名，这个版本同时会关闭扩展。参数本身不会给你发证书。

> **先保存全部工作。** [官方原版 Make.py](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/Make.py#L552-L575) 会执行 `killall Xcode`，生成结束再打开工程。还有别的工程开着，就选上面的 Mac 菜单保留窗口。只有已自行退出 Xcode，才继续手动命令。若和本次一样，工具要求 27.1 而本机是 27.3，愿意承担兼容风险时，在 `Make.py` 后、`--cacheDir` 前加 `--overrideXcodeVersion`。它只让这次检查放行。

```shell
python3 build-system/Make/Make.py \
    --cacheDir="$HOME/telegram-bazel-cache" \
    generateProject \
    --configurationPath="${config:?请先创建或指定本地配置}" \
    --xcodeManagedCodesigning
```

**第五步，验收。** 运行下面的检查，看到「找到主工程」再往下走。它只证明 Xcode 工程文件已写出来。没有输出时回看终端中最先出现的错误，检查依赖、版本或配置。

```zsh
test -s Telegram/Telegram.xcodeproj/project.pbxproj && echo '找到主工程'
```

### 1.4、<span id="tg-log">打开工程后，怎么读第一条报错</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1. 终端显示 `Updated project at "Telegram/Telegram.xcodeproj"` 后，在访达打开 `Telegram` 目录，双击 `Telegram.xcodeproj`。按 `⌘⇧O` 搜 `ChatController.swift`，能跳转说明找到工程入口了。
2. 工具栏的 Scheme 选 `Telegram`。它决定编译和运行哪个目标。右边再选一台具体的 iPhone 模拟器，按 `⌘R`。选了泛用的 `Any iOS Device` 就没有可供安装的模拟器。
3. 构建失败时按 `⌘9`，打开最新一次 Build，向上找第一条带 `error:` 或 `ERROR:` 的记录。最后的 `Command PhaseScriptExecution failed` 只说明某个脚本返回了失败。
4. 如果出现 `Telegram_local_profile` 或 `iOS Team Provisioning Profile: org.example.telegramreader`，你遇到了这次实测的同一个问题。Bazel 正在查占位应用的开发描述文件。要跑[模拟器](#tg-simulator)就让它只构建模拟器目标，要上[真机](#tg-device)就换自己的应用标识和描述文件。重新下载不会改变这个配置。

这次拿到的代码写着 Xcode 27.1，本机是 27.3。为什么版本更高也会停？上游先对照 `versions.json` 做版本检查，在真正调用编译器之前就能停止。下载脚本会在工程确认页列出两个版本。读完风险提示后直接回车，脚本就会在 `generateProject` 前加上 `--overrideXcodeVersion`，只放宽本次版本检查，不修改 `versions.json`。下一关还得看工具、依赖和签名有没有满足要求。多套 Xcode 共存时，可以先用 `xcode-select -p` 和 `xcodebuild -version` 核对当前工具链。

| 看到什么 | 回到哪一步 |
| --- | --- |
| 仓库根目录主要是 `BUILD.bazel`、`MODULE.bazel` 和工具脚本 | 打开 `submodules/TelegramCore/Sources`。Bazel 组织构建依赖，主仓里已有实际业务代码 |
| 密钥串中看到了 Apple Development 证书 | 按官方流程核对详情中的 Organizational Unit，即开发团队标识。它和 Telegram 的应用标识各有用途 |
| 网页要求手机号、验证码 | 先确认是否已走到 [Telegram 应用管理页](https://my.telegram.org/apps)的应用注册步骤。只取主仓代码时关掉这个页面即可 |
| `Git 主仓` 报 `curl 18`、`early EOF` | 主仓传输中断。先等脚本重试，已退出就重选刚才的下载版本 |
| `Git 子模块` 报同样的错误 | 主仓已经在了。如果重试中断，回到「生成官方 Xcode 工程」，选同一个源码根目录继续准备依赖 |
| 只在编译第三方依赖时失败 | 在源码根目录运行 `git submodule status --recursive`，行首 `-` 表示未初始化，`+` 表示检出提交与父仓记录不符 |

### 1.5、<span id="tg-simulator">在模拟器运行，停在第一个断点</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**沿用上次的配置**，且已经有 `Telegram-Simulator.xcodeproj`，可[直接跳到第三步](#tg-run)。**刚用[登录向导](#tg-login)换了应用凭据**，想回 Xcode 下断点，请确认第一步的规则仍在，重新做第二步，再运行。 只有 `Telegram.xcodeproj` 的同学，先试[上一节的运行步骤](#tg-log)。能启动就不用加工程。如果模拟器也要你提供 `org.example.telegramreader` 的描述文件，下面是这次实际用的解法。

**为什么选了模拟器，还是在查真机签名？** 想象一下，你在 Xcode 里只选了一个运行目的地，Bazel 收到的[工程定义](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2096-L2104)里却同时有 `device` 和 `simulator`。而这份[主应用规则](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2040-L2044)默认还会查[本地描述文件](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L1990-L2000)。研读配置中的 Team 是占位值，查找自然失败。

[官方 README](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/README.md#codesigning-is-not-required-for-simulator-only-builds) 提到了 `--disableProvisioningProfiles`。在本次提交里，[生成函数](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/ProjectGeneration.py#L12-L53) 虽然接收这个参数，拼接命令时却没有把它写进生成参数和工程的构建配置。单独关掉查找还可能让真机目标缺少必需的描述文件。因此本节把**只选模拟器**和**对这个 Debug 工程关掉描述文件查找**放在一起。

**第一步，添加本地模拟器规则。** 以下操作适用于已经用研读配置[生成主工程](#tg-build)的 `4334a025cfdf` 和 Apple 芯片 Mac。如果换了新的终端，先用 Mac 下载脚本的「检查 Python 环境」确认工具链可用。在源码根目录看一眼 `build-input`。里面已有官方工具准备的 Bazel 和配置，我们只添加一个 `JobsSimulator/BUILD.bazel`。这是本地补充的构建规则，复用上游 `//Telegram:Telegram`。一份源码，两个打开方式，不改上游 `Telegram/BUILD`。

```zsh
(
    set -e
    setopt noclobber
    test -s Telegram/Telegram.xcodeproj/project.pbxproj
    test -s build-input/configuration-repository/variables.bzl
    mkdir -p build-input/JobsSimulator
    cat > build-input/JobsSimulator/BUILD.bazel <<'BAZEL'
# Jobs 本机模拟器入口。仅改变这个调试工程的构建配置，原工程仍可使用自己的真机签名。
load("@build_configuration//:variables.bzl", "telegram_bazel_path")
load("@rules_xcodeproj//xcodeproj:defs.bzl", "top_level_target", "xcodeproj")

xcodeproj(
    name = "TelegramSimulator_xcodeproj",
    project_name = "Telegram-Simulator",
    install_directory = "Telegram",
    bazel_path = telegram_bazel_path,
    tags = ["manual"],
    top_level_targets = [
        top_level_target("//Telegram:Telegram", target_environments = ["simulator"]),
    ],
    xcode_configurations = {
        "Debug": {
            "//command_line_option:compilation_mode": "dbg",
            "//Telegram:disableProvisioningProfiles": True,
            "//Telegram:disableExtensions": True,
        },
    },
    default_xcode_configuration = "Debug",
)
BAZEL
)
```

`noclobber` 会拒绝覆盖已有规则。提示文件已存在时，核对内容相同再做下一步。读这段规则只要抓住三处，`target_environments` 决定跑在哪，`disableProvisioningProfiles` 决定是否查描述文件，`disableExtensions` 让这次只练主应用。均仅用于此模拟器入口。

**第二步，生成调试入口。** 仍在同一层运行下面的命令。命令里 `//` 后是刚才存文件的目录，冒号后是规则里的 `name`。这一步会生成或更新本地 `Telegram-Simulator.xcodeproj`。看到 `Updated project` 后再打开。其他版本需先复核 Bazel 文件名和规则。

```zsh
build-input/bazel-9.2.0-darwin-arm64 run \
    //build-input/JobsSimulator:TelegramSimulator_xcodeproj \
    --//Telegram:disableExtensions --//Telegram:disableStripping --jobs=6
```

#### 1.5.1、<span id="tg-run">第三步，用 Xcode 跑起来</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

1. 双击 `Telegram/Telegram-Simulator.xcodeproj`。如果原工程也开着，先看当前窗口的工程名，两个工程的主 Scheme 都叫 `Telegram`。
2. 顶部选择 `Telegram`，再选具体的 iPhone 模拟器。没有可选设备时，先在 Xcode 设置里安装 iOS 运行时并创建模拟器。首次编译会编译大量依赖，打开 `⌘9` 可以看到当前进度。
3. 按 `⌘⇧O` 打开 `Telegram/Telegram-iOS/main.m`，在 `UIApplicationMain` 那行点一下行号。若断点是空心的，按 `⌘8` 打开断点导航器，点左下角 `+` 添加 **Symbolic Breakpoint**，Symbol 填 `main`，Module 填 `Telegram`。按 `⌘R`，命中后点调试栏的继续按钮。
4. 新装的研读版显示 **Start Messaging** 就完成了启动实验。此时可以不输入手机号。下一次在 [AppDelegate.swift](#tg-files-start) 的启动回调打断点，观察未登录时为什么进了欢迎页。

**这次实际做了什么？** 在 Apple 芯片 Mac 上用 Xcode 27.3（27C47）、Bazel 9.2.0 和 `4334a025cfdf`，通过 `xcodebuild` 构建 `Telegram-Simulator.xcodeproj` 的 `Telegram` Scheme，结果为 `BUILD SUCCEEDED`。用 `simctl` 把产物安装到 iOS 27.3 的 iPhone 18 Pro 模拟器，启动后进入 **Start Messaging**。再次启动让 LLDB 在 `main` 停下，继续运行又回到了欢迎页。后续请求登录验证码遇到 [API_ID_INVALID](#tg-login)。尚未验证登录成功、消息收发、推送、扩展和真机签名。

<img src="../../../jobs-html/docs/IM/Images/telegram-welcome.png" alt="本机编译的 Telegram 13.5 在 iPhone 18 Pro 模拟器上的首次启动页，底部显示 Start Messaging" style="zoom: 33%;" />

**为什么有时断点停在汇编？** 文件行断点要靠调试信息把某行源码对应到机器指令。本次用 LLDB 单独加载产物，按 `main.m:5` 没找到位置，换成函数名就能停住。看调用栈顶有没有 `Telegram` 模块的 `main`。这证明跑到了自己编译的程序入口。如果想练 LLDB，第一行用于在程序进入 main 之前设置断点，第二行等命中后再执行，查看当前线程的调用栈。已通过 Xcode 添加符号断点时，只需运行第二行。

```text
breakpoint set --name main --shlib Telegram
thread backtrace -c 4
```

**下次只想打开已安装的 App**，在 Xcode 的 [Device Hub](https://developer.apple.com/documentation/xcode/managing-your-simulated-and-physical-devices-in-device-hub/) 找到上次选的模拟器，点 Telegram 图标。想修改代码和调试时再回 Xcode。若把源码挪到新目录，先[刷新主工程和工具路径](#tg-build)，再重新生成模拟器入口。

#### 1.5.2、<span id="tg-cli-simulator">排查时，如何单独验证主应用能否编译</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果 Xcode 报错，你可以把工程生成这一层暂时拿开，直接让 Bazel 编译[主应用](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2033-L2045)。下面是独立验证方法，前面已经能运行的同学不用再装一次。若这里能成功而 Xcode 失败，就回头比较两个入口选择的目标和配置。

**想复查这次实测**，请用固定提交 `4334a025cfdf`，进入同时能看到 `versions.json` 和 `Telegram/Telegram.xcodeproj` 的源码根目录。确认 14 个子模块和固定版本一致、`xcodeproj.bazelrc` 与 `build-input` 都存在。当时使用研读占位配置、关闭扩展，版本差异已在生成时明确放行。为了保留原来的窗口，当时在调试器中跳过了关闭 Xcode 和自动打开工程这两个动作。现在从 `.command` 菜单生成，脚本会自动跳过这两步，无需开调试器。

```zsh
git submodule status --recursive
xcodebuild -version
build-input/bazel-9.2.0-darwin-arm64 --bazelrc="$PWD/xcodeproj.bazelrc" \
    build //Telegram:Telegram -c dbg \
    --ios_multi_cpus=sim_arm64 --watchos_cpus=arm64_32 \
    --//Telegram:disableProvisioningProfiles --jobs=6
```

成功后看 `bazel-bin/Telegram/Telegram.ipa`。这里的 IPA 装的是模拟器用的程序。先用 `xcrun simctl list devices available` 找到你的测试设备，把下面第一行改成它的 UDID。选一台专用模拟器，避免更新已有的同标识应用。解开本次刚编好的包，检查平台，再安装。

```zsh
DEVICE='替换成你的模拟器 UDID'
(
    set -e
    stage=$(mktemp -d)
    unzip -q bazel-bin/Telegram/Telegram.ipa -d "$stage"
    app="$stage/Payload/Telegram.app"
    xcrun vtool -show-build "$app/Telegram" | grep IOSSIMULATOR
    bundle=$(plutil -extract CFBundleIdentifier raw -o - "$app/Info.plist")
    xcrun simctl bootstatus "$DEVICE" -b
    xcrun simctl install "$DEVICE" "$app"
    xcrun simctl launch "$DEVICE" "$bundle"
    printf '解包目录 %s\n' "$stage"
)
```

`launch` 给出进程号只表明系统接受了启动请求。还要等一会儿，看欢迎页是否稳定显示。看到 `Start Messaging` 就可以停下。想读登录后才执行的聊天逻辑，可以先用[断点练习](#tg-lab)跟读源文件。想访问真实服务，还得准备自己的应用配置和测试账号。

### 1.6、<span id="tg-device">用自己的 Apple 团队在真机运行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**先分清两套身份。** Apple 要确认这台 iPhone 是否能安装你签的 App。Telegram 要确认哪个客户端正请求接入服务。前者要自己的开发签名，后者要应用凭据。你不需要加入 Telegram 的 Apple 开发者团队。

> 本节是配置指南，未在真机验证。下面的自动签名会向 Apple 注册标识，连接手机和运行会改变手机上的内容。只想走读源码或调试欢迎页，停在[模拟器](#tg-simulator)即可。真机使用 `Telegram.xcodeproj`，保留签名检查。

**第一步，用空白 App 验证自己的证书。** 在 Xcode → Settings → Apple Accounts 登录你自己的 Apple 账号。按 [Telegram 官方步骤](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/README.md#adjust-configuration) 在终端执行 `openssl rand -hex 8`，拿到一段随机字符。在源码目录以外新建一个临时 iOS App，Product Name 填 `Telegram`，Organization Identifier 填 `org.` 后接刚才的随机串。这样 Xcode 会为你拼出一个自己的 Bundle ID。记下实际值。

**第二步，配好同一个应用标识和共享容器。** 选临时 App 的 Target → Signing & Capabilities，打开 Automatically manage signing，Team 选自己有权使用的团队。添加 [App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups)，创建并勾选 `group.` 加完整 Bundle ID。这份源码的[授权声明](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L552-L561)会按这个名字访问共享容器。以下随机串仅作示意，请换成自己的。

| 你要核对的值 | 在哪看 | 示例或填写方式 |
| --- | --- | --- |
| Bundle ID | 临时 App 的 Signing & Capabilities | `org.8dfa12345678abcd.Telegram` |
| App Group | 同一页的 App Groups | `group.org.8dfa12345678abcd.Telegram` |
| Team ID | 钥匙串访问 → 对应的 Apple Development 证书 → 详细信息 → Organizational Unit | 用实际团队标识，别填团队显示名 |
| 开发描述文件 | Xcode 自动签名生成的 Provisioning Profile | 同一 Team、应用标识、App Group 和测试设备 |

**第三步，先把空白 App 装上去。** 连接自己的测试机，按系统提示完成配对、信任和开发者模式设置。按 [Apple 运行步骤](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) 选中该设备再按 `⌘R`。空白 App 都装不上时，先检查证书、能力和设备设置。它和后面的调试版共用 Bundle ID，安装调试版可能替换这个空白 App，别借用已有业务 App 的标识。

没有付费会员也可先尝试 [Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account/)，需要定期重新签名安装。请按 [Apple 能力表](https://developer.apple.com/help/account/reference/supported-capabilities-ios/) 核对自己的团队能否开通所需能力。能装主应用，不能据此推断推送、iCloud 或所有扩展都能用。

**第四步，给 Bazel 同样的一套信息。** 把 [最小开发配置模板](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/template_minimal_development_configuration.json) 复制到仓库外的私有目录。`bundle_id` 填上表的 Bundle ID，`team_id` 填同一团队的 ID，`enable_siri` 和 `enable_icloud` 先保持 `false`。走官方接入流程，请到 [Telegram 应用管理页](https://my.telegram.org/apps)申请自己的 [`api_id` 和 `api_hash`](https://core.telegram.org/api/obtaining_api_id)，替换模板中的提示文字。真实凭据不要发进聊天、截图或提交到仓库。生成结果和缓存里也可能有这些值。

**第五步，带着新配置重新生成。** 只在 Xcode 的下拉框改 Team，Bazel 仍可能按旧配置找描述文件。先保存工作，关掉本次 Telegram 工程窗口。若已有 `Telegram/Telegram.xcodeproj`，把这个工程包移到仓库外备份。脚本发现已有工程会直接打开，跳过选择配置。不要移走源码目录。

- 菜单操作依次选「iOS / iPadOS」→「生成官方 Xcode 工程」→ 选已有源码根目录 →「使用自己的开发配置 JSON…」。拖入私有副本，核对后确认。
- 手动操作回到[生成工程第四步](#tg-build)，把 `--configurationPath` 的值改成私有副本的完整路径。先读关闭 Xcode 的警告。两个工程共用本地配置，切换回研读配置后需要重新生成相应入口。

**第六步，装到手机。** 打开新生成的 `Telegram/Telegram.xcodeproj`，选 `Telegram` Scheme 和自己的 iPhone，按 `⌘R`。如果仍提示 `org.example.telegramreader`，先查配置是否沿用了占位值。若提示自己的 Bundle ID 却找不到 profile，核对临时 App 和本工程的 Team、Bundle ID、App Group 及描述文件是否一致。能启动后，再单独测试登录、收发和通知。

### 1.7、<span id="tg-login">能启动，为什么登录失败</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**输入手机号，点 Continue，只看到 “An error occurred, please try again later.”** 这句提示本身判断不了原因。这次在模拟器里比对了同一时刻的请求和返回值。客户端发出 [`auth.sendCode`](https://core.telegram.org/method/auth.sendCode)，服务端返回 `400 API_ID_INVALID`。这份研读版的 `api_id` 为 `0`，`api_hash` 也是全零占位值。服务端没有接受客户端的应用凭据，流程还没走到输入验证码。

**怎么从弹窗查到这一步？** 在 Xcode 搜 `Authorization.swift`，找到 [`Api.functions.auth.sendCode`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Authorization.swift#L188-L195)。请求除了手机号，还带着 `apiId` 和 `apiHash`。在[错误处理分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Authorization.swift#L230-L259)打断点，只看 `error.errorCode`、`error.errorDescription`。这版没有单独处理 `API_ID_INVALID`，会传给 `.generic`。[登录界面](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/AuthorizationUI/Sources/AuthorizationSequenceController.swift#L280-L282)再把它显示为 `Login_UnknownError`。换成别的错误码，就按那个码排查。

**为什么改完 JSON 还要重新编译？** [`BuildConfig/BUILD`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/BuildConfig/BUILD#L24-L25) 会把两个值作为编译参数，[`BuildConfig.m`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/BuildConfig/Sources/BuildConfig.m#L134-L135) 再从宏中读出它们。已经装进模拟器的 App 不会回头读取 Mac 上的 JSON。换手机号、切换 Apple Team 或反复点 Continue 都无法给这个安装包补上有效的应用凭据。

**先分清两次登录。** 第一次在网页上登录，给自己编译的客户端申请一对应用凭据。第二次在新装的 App 里登录，才会进入你的聊天账号。整个模拟器练习都用不到 Telegram 的 Apple 开发者团队。

| 你现在用的电脑 | 准备好这两样 | 能做到哪一步 |
| --- | --- | --- |
| Mac | 把 [Mac API 配置向导](../../../jobs-html/docs/IM/【MacOS】Telegram%20API%20配置.command) 和 [Mac 源码下载器](../../../jobs-html/docs/IM/【MacOS】Telegram%20源代码下载.command) 存在同一个文件夹，保留原文件名。仓库内保留两个平级的同名脚本目录 | 向导可独立保存配置。下载器负责在已有源码上刷新工程 |
| Windows | 打开 [Windows 工具包](../../../jobs-html/docs/IM/【WindowsOS】Telegram%20源代码下载.zip)，保留同名的 `.cmd` 和 `.ps1` | 下方步骤用于导出给 Mac。本机编译运行请看 [Windows Android 向导](../../../jobs-html/docs/IM/index.html#win-api) |

**下载后无法双击？** Mac 可在向导所在目录运行 `zsh -f "./【MacOS】Telegram API 配置.command"`。Windows 仓库里的脚本可直接使用。网页下载的包先完整解压，若执行策略拦截，请按[Windows 说明](../../../jobs-html/docs/IM/index.html#win-errors)核对来源。

1. **打开 [Telegram 应用管理页](https://my.telegram.org/apps)**。Mac 双击 `【MacOS】Telegram API 配置.command`，回车。Windows 双击 `【WindowsOS】Telegram API 配置.cmd`，回车后选择「仅保存 API 配置，供 Mac 导入」，再按回车。浏览器没有打开就手动点链接。已经有两项凭据时，在打开网页的提示处输入 `n` 跳到第 5 步。
2. **如需登录，在官网用自己的 Telegram 账号登录**。按网页提示在已有会话中找登录码。手机号、验证码和两步验证密码都留在官方登录界面，配置向导不需要这些信息。
3. **确认已进入应用管理页**。如果登录后停在首页，点 **API development tools**。这里拿到的凭据用于调用 Telegram API，和 Xcode 里的 Team、Bundle ID 各管一件事。
4. **创建自己的应用**。第一次使用时，按[官方申请说明](https://core.telegram.org/api/obtaining_api_id)填写应用标题、简称等资料并提交。已有应用可直接打开。找到同一应用下的 **App api_id** 和 **App api_hash**，先保持这个页面开着。
5. **回终端填写两项值**。先粘贴 `api_id` 的数字，按回车，再粘贴 `api_hash` 的 32 位十六进制字符，按回车。输入时看不到字符属正常现象。Windows 还会让你确认保存。看到 `configuration.json` 的完整路径再继续。脚本只校验格式，不能代替服务端确认这一对值有效。
6. **回到 Mac，重新生成工程、编译并运行模拟器**。如果你刚在 Mac 填完，就接着选源码。如果拿到的是 Windows 的 JSON 或之前保存的 JSON，启动 Mac 向导，在第一个提示处直接拖入文件并回车，无需再输入凭据。然后按下表操作。

| 终端走到哪里 | 你要做什么 | 如何判断成功 |
| --- | --- | --- |
| 选择源码 | 选原来那份 Telegram-iOS 官方 Git 仓库根目录。来源或工程入口无效会反复询问，Ctrl+C 可取消。先保存并关掉这份工程的窗口，其他 Xcode 窗口可继续开着 | 核对屏幕上的源码路径和提交号，避免选错同名目录 |
| 刷新工程 | 同意备份并重新生成。向导调用下载器的 `--refresh-project`，先体检 Python，再运行 `generateProject` | 终端提示两个构建字段已核对。看到旧的 `.xcodeproj` 还在，单凭这一点无法判断配置已经切换 |
| 编译与安装 | 在 Apple 芯片 Mac、本文提交 `4334a025cfdf` 和对应的 Bazel 9.2.0 环境下，回车同意编译，用 fzf 选专用模拟器，确认更新同标识 App | 向导[直接用 Bazel 编译主应用](#tg-cli-simulator)，显示任务计数和耗时。验包后安装并启动，自动打开所选设备的 Device Hub 或 Simulator 窗口 |

**想在 Xcode 里打断点，或向导提示手动运行？** 先确认主工程已经刷新。按[模拟器一节](#tg-simulator)创建或重新生成 `Telegram/Telegram-Simulator.xcodeproj`，选 `Telegram` Scheme 和目标模拟器，按 `⌘R`。自动安装走的是上面的 Bazel 命令，不会替你更新这份调试工程。只点下载器的「打开已有工程」也不会改变应用凭据。

**保管好这份配置。** Mac 向导每次在 `~/Library/Application Support/JobsDocs/Telegram-iOS/profile.XXXXXXXX/` 新建明文 JSON。Windows 导出给 Mac 时默认存到 `%LOCALAPPDATA%\JobsDocs\Telegram-iOS\configuration.json`，重名时保留旧文件。导入只取两个字段，其余参数沿用模拟器模板，会替换当前构建使用的签名设置。备份位置见 [Mac 向导说明](../../../jobs-html/docs/IM/index.html#shell-api)。不要把配置、备份、`variables.bzl`、编译日志或安装包公开。跨电脑传输请用你信任的加密渠道。

**重新尝试后看什么？** 仍报 `API_ID_INVALID` 就核对两项是否来自同一应用、安装的是否为刚编译的版本。如果返回了发送验证码的结果，再按[官方登录流程](https://core.telegram.org/api/auth)查看接收渠道。验证码可能发到已有登录会话，第三方客户端也可能受短信渠道限制。启动成功和登录成功要分开验证。

**自己复述一下。** 你能从哪个网址找到仓库？什么文件决定 Xcode 工程里有哪些 Target？为什么只能用模拟器的工程不能直接装到手机？如果能脱离脚本说清这三件事，就可以去[跟读消息发送流程](#tg-send)了。

## 二、<span id="tg-map">先认清谁管哪件事</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在聊天页发“我到站了”，网络很慢，气泡却马上出现在列表里。按常见的 iOS 写法，你可能会先找请求的成功回调，再找哪一行把消息追加进数组。沿着这个思路读，反而会错过最重要的一步。**这条消息在手机上先有了一份记录，界面和发送任务各自关心它的变化。**

打开 `ChatControllerLoadDisplayNode.swift`，找到 `enqueueMessages`。先把它理解为“把这条消息存进本机，标上待发”。负责存取的是 `Postbox`。从图中间的 Postbox 出发，沿“会话历史视图”往回走，能回答气泡为什么出现。沿“待发 ID 集合”往外走，能回答谁把它发给服务器。两边各自订阅，回调可以跨队列执行，图里的箭头只说明数据去向。

```mermaid
flowchart TD
    UI["TelegramUI · 输入与气泡"] -->|组装消息| E["TelegramCore · enqueueMessages"]
    E -->|写待发| P[("Postbox · 消息与索引")]
    P -->|待发 ID 集合| M["PendingMessageManager"]
    M -->|发送请求| N["Network · 网络引擎"]
    N -->|确认或调用结果| M
    M -->|改写本地记录| P
    N -->|主动更新| S["AccountStateManager"]
    S -->|回放变更| P
    P -->|会话历史视图| H["列表差异计算"]
    H -->|主线程| UI
```

| 在源码根目录打开 | 带着哪个问题读 |
| --- | --- |
| `submodules/TelegramUI/Sources/` | 输入框里的字怎么到了气泡上？先看控制器怎样接收发送操作，再看列表怎样随数据刷新、滚动和报告可见范围 |
| `submodules/TelegramCore/Sources/` | 退出聊天页，谁继续发？从 `PendingMessages/` 看准备入队的数据，从 `State/` 找负责发送和处理更新的对象 |
| `submodules/Postbox/Sources/` | 重启后从哪找回待发消息？这里[打开 SQLite 存储](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/Postbox.swift#L1962-L1971)。<u>[**SQLite**](https://sqlite.org/)</u> 负责底层存储，Postbox 在上面组织消息、索引、事务和订阅 |
| `submodules/TelegramApi/swift_scheme.tl` | Swift 方法有几十个参数，哪个能认出这次发送？对照[发送方法](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramApi/swift_scheme.tl#L2685)和[编号映射](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramApi/swift_scheme.tl#L330)里的 `random_id`。这份声明用 <u>[**TL**](https://core.telegram.org/mtproto/TL)</u> 描述参数和返回类型，字段与构造器编号要跟源码版本对齐 |
| `submodules/TelegramCore/Sources/Network/` | 请求交给哪套代码传输？底层协议是 <u>[**MTProto**](https://core.telegram.org/mtproto)</u>。该版可在 [`MtProtoKit` 和 Rust 引擎间选择](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Network/Network.swift#L734-L753)，下断点前先核对配置与运行时实际选择 |

**第一次碰到 `Signal`，先读括号里的参数。** 第 3 章会遇到 `.startStandalone(next: { messageIds in ... })`。熟悉 Swift 闭包的话，先把 `next` 当作“有值时执行”的回调。这里收到的是一组消息编号。另一个例子是账号订阅待发列表，刚订阅会收到当前集合，以后集合变了还能再收到值。只按一次性 completion 的思路读，很容易漏掉第二次回调。

再从回调往前找。谁提供值？在哪里用 `start` 或 `startStandalone` 开始订阅？长期订阅由谁持有、何时释放？遇到 `|>` 就把左边的结果交给右边继续处理，`mapToSignal` 可以接着启动另一段异步工作，`deliverOnMainQueue` 让后面的回调在主队列执行。仓库中有 [`SSignalKit` 与 `SwiftSignalKit`](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/SSignalKit)，这条 Swift 路径主要用后者。

如果搜资料时跳到了 <u>[**TDLib**](https://core.telegram.org/tdlib)</u>，先回到 `TelegramCore` 和 `Postbox`。TDLib 是供开发者构建自有客户端的跨平台库。本文要找的 iOS 主应用发送逻辑就在前面两个目录里。<u>[**Gateway API**](https://core.telegram.org/gateway)</u> 用于企业用户验证，<u>[**Bot API**](https://core.telegram.org/bots/api)</u> 用于机器人，都不在这次普通私聊的发送路径上。

### 2.1、<span id="tg-frameworks">熟悉的 iOS 框架去哪了？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在这版主应用和业务模块中，没有找到 [**SnapKit**](https://github.com/SnapKit/SnapKit)、[**Masonry**](https://github.com/SnapKit/Masonry) 的依赖或调用。那键盘弹起时，谁在移动输入框？

打开 [`ChatControllerNode.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L2198-L2202)。在系统键盘分支，键盘高度和原来的底部留白取较大值，记为 `insets.bottom`。再看[计算输入框位置的地方](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L2742-L2745)，容器高度要减去这个值、输入栏高度和其他间距。举个例子，底部留白为 `34 pt`，键盘高度变成 `300 pt`，其余条件不变，输入框就上移 `266 pt`。顺着[更新位置的调用](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L3375-L3389)，跟进 [`updateFrame`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Display/Source/ContainedViewLayoutTransition.swift#L276-L299)，即时和动画两条分支都会设置 `node.frame`，动画分支还会从原来的位置过渡到新位置。

**这份 iOS 客户端自己管理消息状态、同步和界面更新，同时复用系统组件和开源库。** 下面按开发任务对照 `4334a025cfdf` 中的实现。两边工具的职责范围有差异，不能直接互换。

| 要解决的问题 | iOS 项目里常见的选择 | 在 Telegram 里顺着哪里读 |
| --- | --- | --- |
| 输入框和气泡怎么摆 | SnapKit、Masonry | 聊天页直接计算 `CGRect`。文本气泡用 [`asyncLayoutContent`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift#L210-L215) 测量内容，再根据[文字尺寸和内边距](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift#L764-L769)定位 |
| 列表怎样增删和滚动 | `UITableView`、`UICollectionView` | [`ChatHistoryListNode.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryListNode.swift#L1048-L1057) 按配置选择 `CoreList` 或 `ListViewImpl`，先看[新旧消息如何比较](#tg-history) |
| 谁负责导航和动画 | [**UIKit**](https://developer.apple.com/documentation/uikit) 的导航控制器和视图动画 | [`NavigationController`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Display/Source/Navigation/NavigationController.swift#L154) 继承 `UINavigationController`。组件动画看 [`ComponentFlow` 的 `setFrame`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/ComponentFlow/Source/Base/Transition.swift#L232-L260) |
| 待发列表变化怎么通知 | [**RxSwift**](https://github.com/ReactiveX/RxSwift)、[**ReactiveCocoa**](https://github.com/ReactiveCocoa/ReactiveCocoa) | `SwiftSignalKit` 提供 [`Signal`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/SSignalKit/SwiftSignalKit/Source/Signal.swift#L63)。[账号订阅待发编号](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Account/Account.swift#L1559-L1563)，聊天页另行订阅会话历史 |
| 一条消息怎样发到服务器 | 常见 HTTP 项目用 [**Alamofire**](https://github.com/Alamofire/Alamofire)、[**AFNetworking**](https://github.com/AFNetworking/AFNetworking) 或 [**Moya**](https://github.com/Moya/Moya) | `TelegramApi` 描述接口。`TelegramCore` 调用 [`messages.sendMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L1923)，由 [`Network` 选择引擎](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Network/Network.swift#L734-L753)传输 MTProto 请求 |
| 消息怎样落盘 | [**FMDB**](https://github.com/ccgus/fmdb)、[**GRDB**](https://github.com/groue/GRDB.swift)、[**Realm**](https://github.com/realm/realm-swift) | `Postbox` 管理消息、索引和事务。它的 [`SqliteValueBox`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/SqliteValueBox.swift#L1-L3) 使用 [**SQLCipher**](https://www.zetetic.net/sqlcipher/) |
| 头像和媒体怎样读取 | [**Kingfisher**](https://github.com/onevcat/Kingfisher)、[**SDWebImage**](https://github.com/SDWebImage/SDWebImage) | [`TelegramEngine.Resources`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/TelegramEngine/Resources/TelegramEngineResources.swift#L525-L546) 把读取交给 `MediaBox`，还能按字节范围取数据。图片解码和显示要继续往上层找 |
| 谁组织工程和依赖 | [**CocoaPods**](https://cocoapods.org/)、[**Swift Package Manager**](https://www.swift.org/documentation/package-manager/) | [Bazel 的构建目标](#tg-project)同时描述源码、资源和依赖。想知道某个库是否接入，先看对应目标的 `deps` |

**`asyncLayout` 一定在后台运行吗？** 打开 [`ChatListItem.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/ChatListUI/Sources/Node/ChatListItem.swift#L645-L657)，看它返回的两样东西。`nodeLayout` 给出尺寸，`apply` 留到更新节点时执行。这里把测量和应用结果拆开了。要判断测量在哪个线程跑，还要看调用方怎样调度。

**仓库里有文件，主应用就用了吗？** 主应用[打包的启动页](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L2056-L2058)来自 [`LaunchScreen.xib`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/Telegram/BUILD#L366-L371)。搜到的 `Main.storyboard` 可以追到 [`CoreListDemo` 的工程配置](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/CoreList/CoreListDemo.xcodeproj/project.pbxproj#L226)。这两个文件都解释不了聊天页的输入框怎样跟随键盘。

同样的方法也能找到实际使用的开源库。打开 [`TelegramUI/BUILD`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/BUILD#L84-L100)，能看到 [**AsyncDisplayKit（Texture）**](https://github.com/TextureGroup/Texture)、[**Lottie**](https://github.com/airbnb/lottie-ios) 和 [**FFmpeg**](https://ffmpeg.org/) 的封装 `FFMpegBinding`。再回到调用处，[聊天标题面板](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerTitlePanelNodeContainer.swift#L1-L5)继承了 `ASDisplayNode`，[录音裁剪](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ManagedAudioRecorder.swift#L508-L514)调用了 `FFMpegOpusTrimmer.trim`。实时通话另看 [`TgVoipWebrtc` 的依赖](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TgVoipWebrtc/BUILD#L370-L376)，那里接入了 [**WebRTC**](https://webrtc.org/)。

### 2.2、<span id="tg-build-or-reuse">第一版就有这套架构吗？哪些能力值得自己做？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[Telegram 官方 FAQ](https://telegram.org/faq#q-how-old-is-telegram) 记载，**2013 年 8 月 14 日**首发 iOS 版，同年 10 月 20 日推出 [**Android**](https://developer.android.com/) Alpha 版。五年后，团队在 [2018 年 10 月 1 日发布的 iOS 5.0 公告](https://telegram.org/blog/telegram-5-ios)中介绍，他们花了约两年用 <u>[**Swift**](https://www.swift.org/)</u> 重写客户端。读今天的源码，要把首发时已有的能力和后来重写、积累的实现分开看。

早期团队怎么分工？[官方介绍](https://telegram.org/faq#q-who-are-the-people-behind-telegram)提到，Pavel Durov 提供资金和方向上的支持，Nikolai Durov 开发了 MTProto 协议。仅凭今天仓库里的模块数量，推算不出首版有多少工程师。

**自研的成本里，还有长期维护的人手。** 比如输入“我到站了”，点发送后立刻退出聊天页。只要账号还在运行，[待发管理器](#tg-outbox)仍能接手，回到聊天页再通过[历史订阅](#tg-history)看到结果。这种设计让发送任务可以独立于页面运行。团队也得有人长期处理[回包丢失与重试](#tg-retry)、[重启后编号映射](#tg-deferred)和[多端补差](#tg-difference)。如果卡在长列表滚动，就分别测量布局、图片解码和列表更新的耗时，再决定是否投入人手重写。

**QQ 和微信也自己做框架吗？** 两个团队都公开过具体例子。

- [**QQ**](https://im.qq.com/) 团队在[手机 QQ 架构回顾第 3.2、3.3 节](https://cloud.tencent.com/developer/article/2418076)中介绍，用 [**C++**](https://www.iso.org/standard/83626.html) 开发 NT 跨平台内核，统一消息、关系链、富媒体收发和网络传输等逻辑。先在桌面端验证，再接入 iOS 和 Android。迁移旧聊天记录时，还要支持中断后继续导入、控制耗电和发热。
- [**微信**](https://weixin.qq.com/) 团队开源了跨平台网络组件 [**Mars**](https://github.com/Tencent/mars) 和数据库框架 [**WCDB**](https://github.com/Tencent/wcdb)。WCDB 基于 SQLite 和 SQLCipher。可以对照上面的 `Postbox`，看看应用团队怎样在成熟的存储引擎上实现自己需要的能力。

**拿 JobsIM 做个取舍练习。** 保留熟悉的 SnapKit 或 Masonry，把时间花在验证“断网发一条，退出页面，恢复网络后再进来”上。能不能找回待发记录？重试后会不会出现两个气泡？服务器确认后原来的气泡怎样更新？带着这三个问题读下一章，再决定哪些模块需要自己维护。

## 三、<span id="tg-send">按下发送，为什么气泡能立刻出现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="tg-entry">先顺着回调找到真正的入队点</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Xcode 里按 `⇧⌘O`，输入 `ChatController.swift` 打开文件，再用 `⌘L` 跳到第 2534 行。假设你只在普通私聊打了“我到站了”，没有录音、转发、图片或定时发送。先看哪个分支会拿到这段字。全局搜 `sendMessage` 会同时搜到机器人、媒体和快捷操作，容易读到另一条路径。

| 看哪里 | 观察什么 |
| --- | --- |
| [`ChatController.swift` 2534–2550](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatController.swift#L2534-L2550) | 在 `sendCurrentMessage` 回调中，录音草稿走上面的分支。沿下面的 `sendNormally` 读，经过临时消息判断和必要的付费提示，找到 `self.chatDisplayNode.sendCurrentMessage`。同名方法的接收者已经换成显示节点 |
| [`ChatControllerNode.swift` 5859](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L5856-L5862) 和 [5988](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L5987-L5994) | 找到 `text.string`，看它怎样装进 `EnqueueMessage.message`，再看 `self.sendMessages(messages, …)`。这里立即拿到的 `isAccepted` 告诉输入面板这次操作有没有被聊天页接下，此刻还没有服务器的发送结果 |
| [`ChatControllerLoadDisplayNode.swift` 1000](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift#L1000-L1021) 和 [1128–1139](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/Chat/ChatControllerLoadDisplayNode.swift#L1128-L1139) | 找给 `chatDisplayNode.sendMessages` 赋值的闭包。普通分支把 `transformedMessages` 传给 `enqueueMessages`。再往下看 `next` 收到的 `messageIds`，主队列上的回调可以让列表滚到底部 |
| [`EnqueueMessage.swift` 774–816](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L774-L816) | 跟进 `postbox.transaction`，找到带 `transaction` 参数的同名重载。返回类型 `Signal<[MessageId?], NoError>` 表明数组每个位置都可能没有编号。`NoError` 只约束这段入队信号的错误类型，网络发送仍可能失败 |

**按“跳转到定义”只看到一个空闭包怎么办？** 回到第 5988 行的 `self.sendMessages`。如果跳到[属性声明与默认实现](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatControllerNode.swift#L442)，先记住这是个可被赋值的属性。按 `⇧⌘F` 搜 `chatDisplayNode.sendMessages =`，等号能帮你直接找到上表第三行。

到这里有三个容易混淆的结果。输入面板拿到 `isAccepted`，入队回调拿到 `messageIds`，第 4 章才会看到服务器的正式结果。现在先问，手机给这句话分配了什么编号，服务器又靠什么把结果还给它？

### 3.2、<span id="tg-identities">一条消息为什么有好几个编号</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设你连续发了两次“好”。屏幕上应该有两个气泡。如果第一次发送因断网又尝试了一次，仍然应该只有两个。靠文字和时间做去重会删错。解决办法是把“本机存在哪一条”“这是哪次点击”“服务器给它哪个号”分开记录。

下面用 `L` 代指手机分配的一个本地整数，`7002` 和 `8` 沿用第 4.3 节的测试数据。如果你读过 IM 手册里的例子，这里的 `7002` 起着 `C7` 的作用，`8` 起着 `M81` 的作用。两组数字都是示例，互相算不出来。手机上的 `L` 确认后可能变更，不能把它直接当成手册中始终不变的本地行号 `17`。

| 标识 | 要回答的问题 | 本例 |
| --- | --- | --- |
| [`MessageId`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/Message.swift#L3-L11) | 在当前账号下，去哪个会话、哪组编号里找哪条消息？ | `(peer, Local, L)` 表示本机记录。`peer` 指会话对象，`Local` 和 `Cloud` 区分本地与云端编号。采用云端编号后是 `(peer, Cloud, 8)` |
| `OutgoingMessageInfoAttribute.uniqueId` | 服务器怎样认出这一次发送？ | 手机[生成一个 64 位随机值](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L1040-L1056)，本例是 `7002`。发请求时它叫 `random_id`，有意再发一次相同的文字会另取随机值 |
| `stableId` 和 `stableVersion` | 原来那一项还在吗？内容更新过吗？ | [普通原记录更新分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/MessageHistoryTable.swift#L2103-L2110)保留 `stableId`，给 `stableVersion` 加一。两条记录合并时还要再看具体分支 |
| `pts` | 账号或频道已经处理到哪一步？ | 假设账号进度是 `100`。它记录同步进度，用它和消息编号 `8` 比大小没有意义 |

在 [`EnqueueMessage.swift` 的普通入队分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L1040-L1056)，从 `flags.insert(.Unsent)` 往下读。它标记“还有发送工作要做”，接着产生 `randomId`，写进 `OutgoingMessageInfoAttribute` 的 `uniqueId`，同时把 `acknowledged` 设为 `false`。此时手机还没收到快速确认。

继续看[本地命名空间](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L1206-L1219)和[存储记录的构造](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L1309)。同一个 `randomId` 还写进了 `globallyUniqueId`。为什么要写两处？看[批量写入后的循环](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L1564-L1567)，`transaction.addMessages` 返回一个对应表，这里用随机值找回刚分配的本地 `MessageId`。发送器稍后从消息属性读 `uniqueId` 组请求。两个字段在这条路径上存的是同一个数。

### 3.3、<span id="tg-outbox">写入后谁启动网络请求</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

刚才的入队回调里只有滚动列表的代码。就算一路单步执行，也不一定能走到发请求的那一行。换个文件，在 `Account.swift` 搜 `unsentMessageIdsView()`，看谁一直关心“还有哪些消息没发”。

```mermaid
sequenceDiagram
    participant U as 聊天页面
    participant P as Postbox
    participant W as 待发管理器
    participant N as 网络层
    U->>P: 写入文本、随机值和待发标记
    par 历史订阅
        P-->>U: 当前会话多一条本地记录
    and 待发订阅
        P-->>W: 待发 ID 集合发生变化
        W->>P: 按 ID 读取消息和属性
        W->>N: 发送文本和 random_id
    end
```

- [`MessageHistoryTable`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/MessageHistoryTable.swift#L316-L321) 检查标志。带 `.Unsent` 且不带 `.Failed` 的记录才加入[待发索引](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/MessageHistoryUnsentTable.swift#L35-L51)。可以把这个索引看成一份待办清单，只列消息编号，正文仍存在原记录里。
- [账号初始化时](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Account/Account.swift#L1559-L1564)就开始订阅 `unsentMessageIdsView()`。数据库打开时[从表里读出初始集合](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/Postbox.swift#L2563-L2569)，订阅者[先收到当前集合，再收到后续变化](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/ViewTracker.swift#L608-L626)。所以即使没有重新点发送，重启后账号也能发现仍在清单里的消息。
- 在 [`updatePendingMessageIds`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L437-L445) 找 `subtracting`。假如上一次有 `{A}`，这次收到 `{A, L}`，新增的只有 `L`。管理器在自己的队列里[排序并处理新增编号](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L500-L505)，按编号读回记录。普通文本走[返回单条文本内容的分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/PendingMessageUploadedContent.swift#L196-L203)，省去了上传文件的步骤。
- 等分组和发送条件满足，管理器[提交单条消息](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L929-L940)，调用 [`sendMessageContent`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L1018-L1025)。找到[取出 `uniqueId` 的地方](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L1782-L1785)，再在 [`Api.functions.messages.sendMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L1923) 那条长语句里只看两个参数。`message: message.text` 带着“我到站了”，`randomId: uniqueId` 带着本例的 `7002`。[官方接口](https://core.telegram.org/method/messages.sendMessage)规定调用成功返回 `Updates`，里面有处理结果。

**气泡一直转圈，先在哪儿停？** 在 `Account.swift` 看 `view.ids`。找不到目标编号，回查入库时的标记、失败处理，以及它是否已经收到了正式结果。找得到，再看 `addedMessageIds` 和之前的任务状态。已经启动过的任务不会每次都出现在新增集合里，接下来查内容准备、发送条件与请求回调。[回到面试题](#tg-q-outbox)

## 四、<span id="tg-confirm">快速确认、正式结果和已读各证明了什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<span id="tg-quick-ack">屏幕上的勾和网络日志要分开看</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

你盯着“我到站了”右下角，转圈变成了一个勾。切回 Xcode，发现服务器分配的消息编号还没写进本地记录。这两件事可以同时发生。要解释它，先把界面上的一个图标拆成下面几个可单独查证的事件。

| 看到的信号 | 只凭它能确认什么 |
| --- | --- |
| 本地入队成功，拿到非空编号 | 手机上有了能定位的记录。即使网络还没通，本地也能显示它 |
| <u>[**Quick ACK**](https://core.telegram.org/mtproto/mtproto-transports#quick-ack)</u>，快速确认 | 服务器收到数据包，已解密并接受处理。包里的发送请求仍可能失败。协议中还另有 `msgs_ack`，读日志时要区分 |
| `messages.sendMessage` 成功返回 | 服务器给出了这次发送的业务结果。客户端接下来要从结果中找出正式编号，写回本机 |
| <u>[**updateReadHistoryOutbox**](https://core.telegram.org/constructor/updateReadHistoryOutbox)</u> | 在普通私聊里，朋友已经读到我发出的哪一条。一次更新可以覆盖多条消息 |

在 [`Network.requestWithAdditionalInfo`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Network/Network.swift#L1464-L1507) 找 `.acknowledged` 和 `.result`。网络层把这两个事件分开交给[发送管理器](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L2146-L2157)。如果当前用的是 `MtProtoKit`，还可以从[请求绑定回调](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Network/MtProtoKitEngine.swift#L433-L437)追到[收到 Quick ACK](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/MtProtoKit/Sources/MTRequestMessageService.m#L1155-L1166)。调试时不要等第一个断点命中才给第二个设断点，快速确认不保证每次都能单独观察到。

- 收到 `.acknowledged`，进入 [`applyAcknowledgedMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L2183-L2206)。搜 `withUpdatedAcknowledged(true)`，它修改消息属性，保留原有编号和标志。此时同一条记录可以既带着发送中的标志，又已有快速确认。
- 收到 `.result`，进入 `applySentMessage`，再到 [`applyUpdateMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L2252-L2263)。这里才有正式结果。即使看到名为 `PeerPendingMessageDelivered` 的事件，也要看它[在哪里触发](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L497-L505)。这里能证明客户端处理了发送结果，无法证明朋友的某台设备收到了消息。

**现在回到气泡。** 打开[文本气泡的显示判断](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift#L346-L357)，假设是普通文字、没有更新媒体。第一行先查 `.Failed`。下一行里，只有仍在发送且 [`isSentOrAcknowledged`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Utils/MessageUtils.swift#L607-L623) 为假时，才继续显示发送中。如果刚收到快速确认，后一个值已经为真，代码会进入 `.Sent(read: item.read)`。这就解释了为什么转圈可能先消失。

[官方 FAQ](https://telegram.org/faq#q-what-do-the-check-marks-mean) 里，单勾表示到达云端，双勾表示已读，没有单独的“某台设备已收”。要定位一次具体发送卡在哪里，还得分别看正式回包和已读进度。[回到面试题](#tg-q-ack)

### 4.2、<span id="tg-mapping">正式结果如何找回原来的气泡</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设你连发了两个“好”。服务器返回一批更新，其中有编号 `8` 的消息。怎么知道要改哪一个气泡？在 [`applyUpdateMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L167-L209) 里先找 `correspondingMessageId`，看它怎样从空值变成一个数字。

第一轮循环看 `result.allUpdates`。如果遇到 <u>[**updateMessageID**](https://core.telegram.org/constructor/updateMessageID)</u>，就核对它的 `random_id` 和这条本地记录的 `uniqueId`。假设两边都是 `7002`，这一项又给出 `id = 8`，就记下 `8`。第二轮再看 `result.messages`，用刚才的编号过滤，并核对 `peerId` 是否属于同一个会话。两条文字写得一模一样也没关系。

**断点一直没进 `updateMessageID` 怎么办？** 先看 `result` 是哪种返回值。如果是 [`updateShortSentMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramApi/swift_scheme.tl#L523)，这个简短结果已经包含编号、时间和更新进度。找不到完整消息对象时，代码会读 `result.rawMessageIds.first`，这个分支能[直接取出返回的编号](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/UpdatesApiUtils.swift#L592-L595)。继续跟进[更新原记录](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L242-L254)和[准备云端编号](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L326-L348)，注意编号准备好了，写进本地的值还可能不同。

### 4.3、<span id="tg-deferred">真实案例：已经拿到编号 8，为什么还留着本地编号</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

现在把自己放到这个场景里。你打开聊天，最后一条历史是 `5`。你发送一条新消息，本机先显示气泡 `L`。服务器很快答复“这条的编号是 `8`”，中间两条却还没同步过来。换成云端位置，列表可能把 `8` 隐藏在尚未加载的历史后面，刚才那条气泡看起来就消失了。让它继续排队发送，重启后又可能多发一次。

打开官方仓库的 [`testADeferredSentMessageIsNeverResent`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Tests/StateSync/HiddenGapTests.swift#L2260-L2300)。测试用代码模拟服务器回包。读到 `applySendResult` 先停下，分别记住两组数。

- 消息这边，已有历史 `1…5`，本次发送随机值为 `7002`，服务器给它的编号是 `8`。

- 同步这边，账号进度是 `100`，返回的 `pts` 是 `103`。测试构造的这条更新[默认占一个进度位置](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Tests/StateSync/StateSyncApi.swift#L261-L263)，需要先处理到 `102` 才接得上。这里还缺 `101` 和 `102`。

```mermaid
stateDiagram-v2
    state "本地待发" as Pending
    state "已确认，暂存云端编号" as Held
    state "使用云端编号" as Cloud
    state "发送失败" as Failed
    [*] --> Pending
    Pending --> Pending: 可选的快速确认
    Pending --> Failed: 收到最终错误
    Pending --> Cloud: 成功且位置安全
    Pending --> Held: 成功但前面有缺口
    Held --> Held: 重启后仍不属于待发
    Held --> Cloud: 补齐或已找到云端副本
```

1. **先看能不能换号。** [`sentMessageCloudIdIsInPlace`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/DeferredCloudIds.swift#L38-L63) 先查数据库里有没有云端 `8`。如果已经有，就可以合并。否则检查可用的同步进度和历史缺口。本例中 `100 < 102`，这一关没过。仅凭消息编号从 `5` 跳到 `8` 还得不出这个结论。
2. **再看实际写入的值。** [写回分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L433-L450)里 `updatedId` 指向云端 `8`，`storedId` 却改回了本地 `L`。云端编号和所需的前置进度暂存在 `DeferredCloudIdMessageAttribute`，并加上 `.DeferredCloudId` 标签。关键是 `flags: []`，它清掉待发标记，[待发索引也移除这条记录](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/Postbox/Sources/MessageHistoryTable.swift#L2052-L2064)。现在回复这个气泡，`sentMessageReferenceId` 仍能[读出服务器认识的编号 `8`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/DeferredCloudIds.swift#L65-L72)。
3. **最后读模拟重启的部分。** 测试在补拉途中销毁并重建状态管理器，让服务端返回 `6、7、8`。[更新回放完成时](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/StateReplay+Finalize.swift#L532-L535)和[历史填充时](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Holes.swift#L863-L869)都会尝试 [`applyDeferredCloudIds`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/DeferredCloudIds.swift#L77-L96)，接上历史后再换号或合并。最后三条断言检查的是本地 `L` 消失、云端 `8` 存在、账号进度为 `103`。

面试时可以直接指着 `storedId` 和 `flags` 解释。**前者决定眼下用什么编号存，后者能告诉我们这条是否还在等发送。** 本例已经收到正式结果，还在等历史。下一节把条件改成连正式结果也没收到，判断依据就得换了。[回到面试题](#tg-q-id)

### 4.4、<span id="tg-retry">正式结果丢失、明确失败与手动重发</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

设想你在地铁口按下发送，接着掉线。朋友那边可能已经看到“我到站了”，你这边却等不到结果。这时先问，**接下来发出的请求，还带着上一次的 `7002` 吗？**

**沿用原随机值重试。** [官方更新规则](https://core.telegram.org/api/updates#updatemessageid-updates)说明，普通云聊中，同一账号向同一个会话重复使用已经成功用过的 `random_id`，服务器可以返回原消息。如果原请求仍在处理中，可能收到 `RANDOM_ID_DUPLICATE`。原响应丢失时，编号映射也可能经 `updates.getDifference` 再次返回。换了会话、处理实时草稿或调用特殊方法时，要单独看各自规则。

**拿到映射后，本机会自动消掉重复气泡吗？** 在这个版本中能追到[从差量结果拿 `otherUpdates`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/SyncDifference.swift#L19-L45)、[分派编号映射](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/UpdateInterpreter.swift#L428-L429)、[写入 `updatedOutgoingUniqueMessageIds`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/UpdateInterpreter+Messages.swift#L317-L319)。再搜谁读这个值，能定位到一处[处理此前要求删除的消息](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/StateReplay+Finalize.swift#L522-L530)。只凭这段代码，还无法证明所有普通私聊都能自动合并本地失败副本。要验证它，得在测试中让服务端收下请求、丢掉原响应、再单独下发差量。上一节的测试已经收到了原响应，验证的是另一种故障。

**为什么会出现失败标记？** 在[发送器的错误处理](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L2159-L2178)里找 `failMessages`。部分失效的文件引用有一次强制重传机会。其他走到这里的错误可能进入 [`failMessages`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L192-L207)，记录错误码并把标志改成 `.Failed`。底层断线一次，不一定走到这一步。

**用户主动点“重发”会怎样？** 从[界面的 `resendMessages`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatController.swift#L4245-L4259) 进入[普通文本重发分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L904-L914)。它用原文字重建入队对象、重新入队，再删除本机旧记录。回到第 3.2 节那行生成随机值的代码，这次会重新取值。如果第一次在服务器上已经成功，第二次就有可能真的再发出一条“我到站了”。[回到面试题](#tg-q-retry)

## 五、<span id="tg-sync">收消息，断线后怎样补齐</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="tg-routes">先选对同步分支，再下断点</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

朋友回了“马上来”。如果聊天页已经开着，从哪里接到这条消息？先看网络会话送来的更新。打开 [`UpdateMessageService`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/UpdateMessageService.swift#L30-L46) 的 `networkSessionDidReceive`。参数是 `Any`，只需跟到解出 `Api.Updates` 的那一行，再进 `addUpdates` 看它怎样分组。遇到[简短格式的消息](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/UpdateMessageService.swift#L56-L73)，它会先整理成 `updateNewMessage`，遇到 `updatesTooLong` 则触发重置事件。iOS 系统通知有另一套入口，第 6.3 节再看。

在 [`AccountStateManager` 订阅更新的位置](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager.swift#L514-L524)接着跟到 [`addUpdateGroups`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager.swift#L574-L588)。假如你明明看到了新消息，设在 `runProcessBatch` 的断点却一直不进，先停在 `if let core = self.core`，看 `self.core` 是不是 `nil`。它决定接下来由哪段代码调度同步。

| 断点里看到什么 | 下一站 |
| --- | --- |
| `core == nil` | 看 `absorbUpdateGroups` 能否把更新并入已有操作，否则新建一批。顺着操作队列读 [`runProcessBatch`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager+ProcessBatch.swift#L12-L41) 和[这批处理完后的分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager+ProcessBatch.swift#L55-L65) |
| `core != nil` | 跟进 `core.pushed(groups)`。这里另有[执行补拉的代码](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Core/SyncCoreExecutors.swift#L94-L114)和[把一批更新写进事务的代码](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Core/SyncCoreExecutors.swift#L313-L323) |

为什么两台设备可能走不同分支？[打开账号时](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Account/Account.swift#L368-L376)会读取 `ios_lean_sync_core` 等设置，[本地覆盖与缓存](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/LeanSyncCoreSwitch.swift#L239-L255)也会影响选择。这个开关决定由谁调度同步。第 2 章的网络引擎选择管的是怎样传输数据。下面沿 `core == nil` 的操作队列分支读，不把两条路径拼进同一个调用栈。

### 5.2、<span id="tg-pts">动手算一遍缺口，留意部分重叠</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先把编号 `8` 放一边。你要判断的是“我上次处理到哪一步，这次的新变化能直接接上吗？”在 <u>[**更新序列**](https://core.telegram.org/api/updates)</u> 里，`pts` 表示这批变化处理完应到的位置，`pts_count` 表示这次跨过几个位置。**用终点减去跨度，就知道它需要接在哪一步后面。** 一次更新可能涉及多条记录。

拿第 4.3 节的数算一遍。收到 `103 / 1`，它要接在 `103 − 1 = 102` 后面。手机只处理到 `100`，还差两步。下面每一行都独立从 `100` 开始，假设同一批里此前没有发现缺口。

| 收到 `pts / pts_count` | 从哪里接上 | 这份代码的处理 |
| --- | --- | --- |
| `101 / 1` | `101 − 1 = 100` | 正好衔接，处理并推进到 101 |
| `102 / 2` | `102 − 2 = 100` | 也正好衔接，不能硬编码每次加一 |
| `100 / 1` | 终点已经到过 | 普通消息按重复更新处理 |
| `103 / 1` | 要求本地已经到 102 | 中间缺了进度，等待补齐 |
| `101 / 2` | 从 99 接到 101，只重叠一部分 | 这个版本的 `SequenceSpan` 判为缺口 |

**怎么在代码里核对？** 打开 [`SequenceSpan.classify`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/SyncSequencing.swift#L12-L51)，把 `local` 换成 `100`、`end` 换成表格左边的终点、`count` 换成跨度。先看本地是否已到终点，再看能否刚好接上。`afterHole` 表示这批同类更新前面已经发现缺口。此时，已经处理过的仍跳过，还没处理过的先等一等。

本地复核时，从这个提交的 `SyncSequencing.swift` 单独取出完整的 `SequenceSpan` 结构，用 Swift 执行上表 5 组输入，依次得到 `apply / apply / alreadyApplied / gap / gap`。再把 `afterHole` 设为真，`101 / 1` 返回 `gap`，`99 / 1` 仍返回 `alreadyApplied`。这 7 次判断只涉及区间分类，没有调用网络或运行 Telegram。

**为什么最后一行也得等？** 从 `99` 跨到 `101`，本机处理到 `100`，前半段重复，后半段却是新的。官网通则把 `local_pts + pts_count > pts` 归入已处理。这个版本遇到终点没到、起点又对不齐的情况，会保守地判为缺口。[对应单元测试](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Tests/StateSync/SequenceSpanTests.swift#L25-L28)把数字缩成 `local = 10, end = 11, count = 2`，明确断言 `.gap`。[回到面试题](#tg-q-sync)

```mermaid
flowchart TD
    A["收到普通 pts 更新"] --> B{"本地已到终点？"}
    B -->|是| C["按已处理跳过"]
    B -->|否| D{"此前无洞且恰好接上？"}
    D -->|是| E["形成待写入的变更"]
    D -->|否| F["记下缺口，暂缓后续区间"]
    F --> G["按批次结果等待或拉取差量"]
    G --> H{"差量结果"}
    H -->|还有分片| I["应用本片再取下一片"]
    I --> G
    H -->|范围过大| J["重置相关状态后再追赶"]
    J --> G
    H -->|完整差量| E
    E --> K["校验快照，在事务中写内容和进度"]
```

### 5.3、<span id="tg-difference">别把三种缺口都叫作翻页</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

朋友问“为什么这几条看不到”，先分清他在等新消息，还是在往上翻旧消息。两种情况要找的请求不同。

- **断网一会儿，整个账号有一段变化没接上。** 从 [`SyncSequencing` 的区间判断](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/SyncSequencing.swift#L76-L96)往后看。有些批次会进入 [`gapWait`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager+GapWait.swift#L9-L25)，定时器到期后调度 [`updates.getDifference`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/DifferencePolicy.swift#L107-L116)，让服务器补回上次同步后缺的变化。返回 `isSlice: true` 表示这一片应用完还要继续取，遇到 `tooLong` 则[重置相关状态再追赶](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountStateManager+FetchDifference.swift#L36-L76)。
- **只有某个频道落后。** 频道单独记 `pts`，用 [`updates.getChannelDifference`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/ChannelPolling.swift#L413-L423) 追赶。账号已经同步到 `103`，不能据此断定频道也同步到了 `103`。
- **今天的消息都在，上滑却缺上个月的记录。** 手机可能还没下载过那一段旧历史。普通会话的历史加载分支用 [`messages.getHistory`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Holes.swift#L1298-L1305) 按区间取数据，就算实时更新都追上了，也可能还要走这条路径。

### 5.4、<span id="tg-transaction">为什么先写内容，再推进游标</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

假设有两次独立保存。第一次把手机的进度从 `100` 改成 `103`，第二次准备把 `6、7、8` 三条消息写进数据库。恰好在两次保存之间退出进程，下次启动从 `103` 往后补，前面的消息就可能一直缺着。**记录“处理到了哪一步”的那次提交，也要包含这一步处理的内容。**

回源码时先分清“准备写什么”和“真的写进数据库”这两个时刻。读 [`applyNewMessage`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/UpdateInterpreter+Messages.swift#L59-L79)，它把网络对象转成 `StoreMessage`，加入待执行的操作。跟到[回放时的 `transaction.addMessages`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/StateReplay+Messages.swift#L127-L135)，才看到存储层怎样接收这些记录。

把 [`replayFinalState`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/StateReplay.swift#L148-L161) 的最后几行连起来读。`applyContentOperations` 写内容，`applyStateAdvance` 推进进度，`finalize` 收尾，三者都在同一个事务里。还有个细节值得在面试里追问。如果等待补拉时，别的操作已经把本地进度往前推了呢？提交前会按策略[核对准备变更时的快照](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/StateReplayVerification.swift#L22-L47)，[过期的差量结果可能被拒绝](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/DifferencePolicy.swift#L175-L199)，避免照着过时的起点再应用一次。

## 六、<span id="tg-ui">回到手机，列表、已读与后台各做什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<span id="tg-history">沿着历史订阅找列表刷新</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

设想同一个气泡先出现，随后转圈变成勾，最后你长按把它选中。三次画面变化里，只有第一次需要增加一项。按写列表的习惯，可以从“这次该插入、删除，还是更新已有项”倒着查。

- 在 [`ChatHistoryListNode`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryListNode.swift#L1908-L1914) 里找 `chatHistoryViewForLocation`。这里的“历史视图”指当前浏览位置附近的一组数据。[初次加载](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryViewForLocation.swift#L96-L115)根据位置和筛选条件决定从感兴趣的位置附近读，还是从指定位置读。[账号的视图跟踪器](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/AccountViewTracker.swift#L2258-L2267)再向 Postbox 要这一段记录。
- 搜 [`combineLatest`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryListNode.swift#L2220-L2234)，先只看 `historyViewUpdate`、展示配置和 `selectedMessages`。长按选中一条消息时，即使历史原封不动，选中集合也变了。接着看[比较新旧条目的地方](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/PreparedChatHistoryViewTransition.swift#L56-L64)，对照 `fromView` 和 `toView` 里面的 `filteredEntries`，这里会算出哪些项该删、该插、该更新。
- [主队列接收列表变更](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryListNode.swift#L2848-L2868)后，`historyDisposable` 持有这份订阅。再往下读 `stopHistoryUpdates()`，可以看到它把订阅设为 `nil`。对照第 3.3 节，账号监听待发编号有自己的订阅，离开聊天页和停止发消息是两件事。

如果滚动卡顿，留意 `messageViewQueue = Queue.mainQueue()`。用了 `Signal` 仍然可能在主线程做计算。把读数据库、计算列表差异、布局和图片解码分开量耗时，再决定从哪里优化。[回到面试题](#tg-q-ui)

### 6.2、<span id="tg-read">对方打开聊天后，双勾从哪里来</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

你发出了几条消息，朋友打开聊天，一排单勾一起变成双勾。要是每个气泡都要往返一次请求，收发两端都要维护很多零散状态。普通私聊里，可以只记录“这个会话已经读到哪一条”。代码里把这个位置叫作已读上界。

```mermaid
sequenceDiagram
    participant B as 朋友的聊天列表
    participant R as 朋友的本地读状态
    participant S as 云服务
    participant A as 我的客户端
    B->>R: 可见的收件位置前进，且允许标已读
    R->>S: messages.readHistory 携带上界
    S-->>A: updateReadHistoryOutbox 携带 max_id
    A->>A: 更新发件已读上界，按读状态绘制
```

**先站到朋友那边看。** “我到站了”对朋友来说是收件。打开 [`beginReadHistoryManagement`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/ChatHistoryListNode.swift#L2870-L2903)，把 `maxVisibleIncomingMessageIndex` 读成“屏幕上看到的最新收件”，把 `canReadHistory` 读成“现在能不能标已读”。如果 `canRead` 为假，回调提前返回。允许标记时，再按命名空间比较新旧位置，避免每次滚动都重复上报。

[普通会话](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AccountContext.swift#L850-L858)会交给引擎更新，向服务器同步时可走 [`messages.readHistory`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/SynchronizePeerReadState.swift#L350-L361) 或[另一套执行器](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Core/SyncCoreReadStateExecutors.swift#L165-L174)。图中省略了任务调度。一次滚动可以跨过几条消息，没必要为每个气泡各发一个请求。

**再切回自己的手机。** 同一句话对我来说是发件。收到 [`updateReadHistoryOutbox`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/UpdateInterpreter+ReadStates.swift#L28-L30) 后，跟着 `maxId` 到 [`transaction.applyOutgoingReadMaxId`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/Sync/StateReplay+ReadStates.swift#L15-L19)。如果同一个普通私聊的云端已读上界推进到 `8`，我此前发出的多条消息都可能变成已读。最后回到第 4.1 节的 `.Sent(read: item.read)`，就能把网络更新和屏幕上的双勾对上。检查变量名时先想清楚是谁的手机、谁读了谁的消息。

### 6.3、<span id="tg-background">系统推送与前台追赶</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

通知栏已经显示“马上来”，点进去却找不到。先把问题拆开。**这条通知是哪个进程接到的？主应用里当前账号的数据库有这条消息吗？**

在 [`AppDelegate.swift`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AppDelegate.swift#L2288-L2308) 搜 `didReceiveRemoteNotification`。沿[判断推送载荷的分支](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Sources/AppDelegate.swift#L2339-L2351)往下看，如果 `userInfo["p"]` 缺失，这条路径会以 `.noData` 返回。继续处理时，能看到 `notificationManager.addNotification(userInfo)`。另外还有[通知扩展使用的独立状态管理器](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Account/Account.swift#L1861-L1873)。扩展与主应用获得运行机会的时间和时长可能不同。

<u>[**APNs 后台通知**](https://developer.apple.com/documentation/usernotifications/pushing-background-updates-to-your-app)</u> 可能被系统延后、合并或限制，所以应用回到前台仍要按持久化进度核对变化。排查时，先确认点通知后是否进入正确账号和会话。库里没有记录，就查第 5 章的更新进度和事务结果。库里有记录，就查第 6.1 节的历史范围和筛选条件。日志只留脱敏后的编号、分支名、时间与结果，不记完整推送或聊天正文。

## 七、<span id="tg-lab">三次跟读，把源码变成自己的练习</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**第一遍，拿编辑器追一次发送。** 只下载了源码也能做。用第 4.3 节的测试数字，在纸上分五栏，依次写本地编号、发送随机值、云端编号、是否待发、账号进度。先填入队那一行。每走到下面一处，问自己“现在有证据改哪一栏？”不知道的格子先留空。

| 在 Xcode 里打开 | 停在这里，先看哪个值 |
| --- | --- |
| [`EnqueueMessage.swift:1055`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/PendingMessages/EnqueueMessage.swift#L1055) | 把 `randomId` 填进随机值一栏。这里的 `7002` 是测试示例，实际运行会生成自己的值。正式编号这时还不知道 |
| [`Account.swift:1562`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/Account/Account.swift#L1562) | 找 `view.ids`，试着圈出这次发送的本地编号。这里给的是当前整组待发编号，下一步才计算差集 |
| [`PendingMessageManager.swift:1923`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L1923) | 在长参数列表里找 `randomId: uniqueId`。沿同一条记录跟下来，`uniqueId` 应该和第一行的随机值相同 |
| [`PendingMessageManager.swift:2146`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/PendingMessageManager.swift#L2146-L2156) | 先辨认 `.acknowledged` 还是 `.result`。前者到了，云端编号一栏仍留空。直接收到结果也可以继续读 |
| [`ApplyUpdateMessage.swift:439`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Sources/State/ApplyUpdateMessage.swift#L437-L446) | 对照 `updatedId`、`storedId` 和紧接着的 `flags`。如果暂缓换号，纸上会同时出现“云端编号已知”“本地编号还在”“已经移出待发” |
| [`ChatMessageTextBubbleContentNode.swift:350`](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift#L350-L356) | 按显示判断的顺序看失败、发送中、快速确认和 `item.read`。给这条气泡画出你预计看到的状态，再跟代码核对 |

**第二遍，先盖住测试结尾。** 打开 [`HiddenGapTests` 的私聊用例](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Tests/StateSync/HiddenGapTests.swift#L2260-L2300)，读到第 2276 行停下。试着只凭纸上的五栏回答两个问题。重启后还要不要发？补回 `6、7、8` 后，数据库应该还能用旧本地编号查到这条消息吗？展开最后三条断言核对。再打开 [`SequenceSpanTests` 第 27 行](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/submodules/TelegramCore/Tests/StateSync/SequenceSpanTests.swift#L25-L28)，先算出 `11 − 2`，再解释为什么本地进度 `10` 会让这次更新暂缓。

**第三遍，用能登录的测试客户端验证。** 有自己的测试账号和获准使用的测试会话后，再按表设断点。先发一条普通短文本，核对请求里的随机值是不是入队时生成的那个。接着每次只改变一个条件，分别试离线入队再联网、让另一端打开聊天、切后台再回前台。只用占位配置看到欢迎页，还不能验证这些场景。

想复现“服务器已接受，响应却丢失”，要能控制测试服务分别交付正式结果和补拉数据。切飞行模式只能制造断网，无法证明请求停在了哪一步。实验记录写下版本、触发条件、断点读数和实际界面。还没做过的场景列为待验证。

## 八、<span id="tg-faq">FAQ：面试时怎样讲出证据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<span id="tg-q-outbox">退出聊天页面，消息就不发了吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　我会查谁持有发送任务。普通私聊入队后，`Account.swift` 里的订阅把待发编号交给发送管理器。聊天页释放自己的历史订阅，账号仍能继续处理已经提交的消息。

**追问：那杀进程呢？** 内存里的任务会停。下次启动，账号可以从本地待发索引重新发现没完成的工作。像编号 `8` 这样已经收到正式结果、只差补齐历史的记录，重启后要等补拉，不该再发。[回看待发订阅](#tg-outbox)

### 8.2、<span id="tg-q-ack">快速确认到了，服务器还可能拒绝发送吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　可能。快速确认告诉我服务器已经收到并接受处理这个数据包。要确认这次发消息有没有成功，还得看 `messages.sendMessage` 的结果或错误。朋友有没有读，又是另一次更新。

**追问：界面怎么提前变成已发了？** 可以在气泡的显示判断里代入两个值。`flags.isSending` 为真，同时 `acknowledged` 也为真，`isSentOrAcknowledged` 就能让普通文本提前结束转圈。只拿到一张截图，我还会查失败标记、正式回包和已读上界。[回看气泡分支](#tg-quick-ack)

### 8.3、<span id="tg-q-id">消息仍有本地 ID，能直接把它重发吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　我会先查 `.Unsent`、`.Failed` 和 `DeferredCloudIdMessageAttribute`。官方测试里那条记录已经拿到云端编号 `8`，为了让气泡留在当前列表里，暂时沿用本地编号。它已经退出待发集合，再发一次反而可能重复。

**追问：这时回复它，引用哪个编号？** 服务器只认识云端的 `8`。`sentMessageReferenceId` 会从暂存的属性里取出它。这样本地列表可以先保留原位置，发出去的回复也能指对消息。[回看重启案例](#tg-deferred)

### 8.4、<span id="tg-q-retry">如果回包直接丢了，还能靠随机值去重吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　先查两次请求的账号、会话和 `random_id`。同一账号在同一普通私聊里沿用同一个随机值，协议有去重机制。原响应丢失后，编号映射也可能随补拉返回。至于本机能不能把原气泡合并好，还要查收到映射后执行了什么。

**追问：用户点重发也一样吗？** 这个版本会重建普通文本并重新入队，生成新的随机值。第一次结果不明时，第二次发送可能真的多出一条。我要分别验证网络层沿用原值重试和用户手动重发。[回看正式响应丢失](#tg-retry)

### 8.5、<span id="tg-q-sync">发现编号跳了一条，马上拉差量吗？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　先问跳的是哪一个数字。聊天里只看到 `5` 和 `8`，还不能断定丢了更新。要看账号或频道自己的进度能不能接上。如果只缺往上翻的旧消息，就查历史加载范围。

**追问：本地 100，收到 101，计数为 2 呢？** `101 − 2 = 99`，它从 `99` 跨到 `101`，我已经处理到 `100`，所以一部分重叠、一部分还没处理。这个版本的 `SequenceSpan` 会判为缺口。接下来要看批次是否先等待，再决定何时拉差量。[回看进度表](#tg-pts)

### 8.6、<span id="tg-q-ui">看过开源代码，没有线上项目经验，怎么说明自己的水平？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　只讲自己能当场打开文件说明的部分。比如读完上面的测试，可以说“我还没有负责过线上 IM。我跟读了 Telegram iOS 发短文本的代码。最有意思的是，服务器已经给了编号，手机却还留着本地编号。我可以打开那段重启测试，说明为什么它能继续显示，又不会被当成待发消息。”

**追问：给你一张消息重复的截图，你会先做什么？** 先拿同一个会话的两条气泡，核对它们对应几条本地记录。库里有两条，就对照发送随机值、云端编号和重发路径。库里只有一条，就去看历史订阅、稳定标识和列表插入与更新的差异。复现后再给出测试环境、观测值和结论。[回看历史视图](#tg-history) · [继续练 IM 通用题](../#faq)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
