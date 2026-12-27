# 在 Mac 上下载 [**Telegram**](https://telegram.org/apps#source-code) 源码，打开开发工程

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、第一次下载，先选你想看的端](#shell-run)
  - [1.1、已经有这个文件夹，怎么选](#shell-options)
  - [1.2、对照 iOS，其他端从哪里看](#shell-read)
  - [1.3、下载慢时，怎么读进度](#shell-speed)
- [二、脚本内部怎样运行](#shell-flow)
- [三、在同一份 iOS 源码里生成 Xcode 工程](#shell-generate)
  - [3.1、生成后去哪里找](#shell-project-files)
  - [3.2、版本不同，可以继续吗](#shell-project-config)
  - [3.3、Python 在哪一步出现](#shell-python)
  - [3.4、两个入口怎么选](#shell-simulator)
  - [3.5、如何换成自己的真机配置](#shell-device)
  - [3.6、给模拟器换上自己的应用凭据](#shell-api)
- [四、遇到报错，从哪一步继续](#shell-faq)
  - [4.1、可选的命令行用法](#shell-cli)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：159（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[下载 Mac 脚本](./【MacOS】Telegram%20源代码下载.command) · [下载 Windows 包](../【WindowsOS】Telegram%20源代码下载.zip) · [脚本内部流程](#shell-flow) · [生成 iOS 工程](#shell-generate) · [查 31 个源码文件](../telegram.md#tg-files) · [回到 IM 手册](../../IM.md#telegram)

**我想点开熟悉的 iOS 工程，该选哪一项？** 双击 `【MacOS】Telegram 源代码下载.command`，按回车，选「iOS / iPadOS」→「下载报告对应版本」→ 默认目录。下载完成，读完工程生成提示后再回车。等屏幕出现「已生成」，进源码目录的 `Telegram` 文件夹，双击 `Telegram.xcodeproj`。

**能进入 App，却在登录时报错？** 看[配置自己的应用凭据](#shell-api)，在已有源码上重新生成和编译。

**能打开，却按不了 ⌘R？** 先看 [Telegram 从下载到运行](../telegram.md#tg-source)。用研读配置时，原工程也可能查找占位应用的描述文件。模拟器可在同一份源码里[生成只面向模拟器的调试入口](../telegram.md#tg-simulator)，真机则要给[自己的 Team 配好应用标识和共享容器](../telegram.md#tg-device)。

**如果只想弄懂一条消息是怎么发出去的**，下载后输入 `n`，直接搜 `EnqueueMessage.swift`。它负责把要发送的消息写进本地。想看谁接着把消息发到网络，再搜 `PendingMessageManager.swift`。这两步都不用登录 Telegram。换电脑用 Windows，解压整个下载包，双击里面的 `.cmd`，保留同名 `.ps1`。

![真实的 fzf 菜单，选择 iOS、Android、Telegram X、Desktop、原生 macOS、两个 Web 端或 TDLib](../Images/fzf-menu.png)

| 你已经有什么 | 菜单里怎么选 | 得到什么 |
| --- | --- | --- |
| 手册，想跟着行号看 | iOS → 下载报告对应版本 | 固定提交 `4334a025cfdfcbf10ed5d98d5f07914797e7c19f` |
| 想看今天的代码 | 选择客户端 → 下载最新版本 | 下载当时默认分支的提交，依终端打印的提交号复查 |
| 有 iOS 源码，缺工程 | iOS → 生成官方 Xcode 工程 → 选择源码根目录 | 同一个目录内补依赖和生成工程，省去重下主仓 |
| 已有工程 | 仍选「生成官方 Xcode 工程」 | 核对来源和工程文件，回车打开，跳过 Python、Bazel 和重新生成 |
| 想看别的端 | 选对应客户端 → 下载，或「准备或打开已有源码」 | 显示真实入口，可选补齐子模块并用对应的工具打开 |

## 一、<span id="shell-run">第一次下载，先选你想看的端</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**Git**](https://git-scm.com/) 负责取源码，[**zsh**](https://www.zsh.org/) 负责流程，[**fzf**](https://formulae.brew.sh/formula/fzf) 负责可搜索菜单。终端里用 `git --version` 检查 Git。没有可用的 fzf 时，双击仍可通过数字菜单选择。若已装 Homebrew，想用搜索可运行 `brew install fzf`。用[命令行参数](#shell-cli)可以跳过菜单。浏览器保存的脚本可能缺执行权限，确认来源并看过脚本后，在它所在目录运行下面两行。

```zsh
chmod u+x "./【MacOS】Telegram 源代码下载.command"
zsh "./【MacOS】Telegram 源代码下载.command"
```

菜单中输入名称筛选，`↑` 和 `↓` 选中，回车确认，`←` 返回上一步，`Esc` 或 `Ctrl+C` 取消。只有出现工程确认页并同意后，才会执行对应操作。首次生成 iOS 工程还需要完整 [**Xcode**](https://developer.apple.com/xcode/)、[**Python 3**](https://www.python.org/) 和官方工具链。

### 1.1、<span id="shell-options">已经有这个文件夹，怎么选</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

默认位置跟着脚本走。从桌面启动、从终端启动、从其他目录调用，结果都在脚本旁。固定版名为 `Telegram-iOS-4334a025cfdf`，最新版按仓库名加 `-latest`。两者是不同的版本选择，选一次只取一份。

- **还想沿用手头这份**，覆盖询问输入 `n`。主仓保持原样，直接进入工程询问。也可以一开始就选「生成官方 Xcode 工程」。
- **确实要换新版本**，先备份自己的改动。覆盖询问默认是，按回车后，新源码校验通过才替换整个目录。旧版移到废纸篓，无法移入时在同级留备份。工程、额外文件和本地修改都不会合并。
- **只剩旧 ZIP 解压目录**，里面缺 Git 记录。保存好改动，再选下载并指定原路径，确认覆盖。若之前已经有带 `.git` 的工程目录，直接指定那个目录即可。脚本不会自行清理先前下载的其他文件夹。

### 1.2、<span id="shell-read">对照 iOS，其他端从哪里看</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 iOS 习惯了双击工程文件，换 Android 时最容易点错的是 `app` 模块。**选它的上一级，也就是能看到 `settings.gradle` 或 `settings.gradle.kts` 的目录。** 其他端也可以先看表中最后一列，把文件名复制到编辑器里搜索。

| 选项与源码 | Mac 上打开什么 | 第一处值得看的代码 |
| --- | --- | --- |
| [**iOS / iPadOS**](https://github.com/TelegramMessenger/Telegram-iOS) | `Telegram/Telegram.xcodeproj`，缺少时走[官方生成流程](#shell-generate) | `Telegram/Telegram-iOS/main.m`，看谁启动 App |
| [**Android**](https://github.com/TelegramMessenger/Telegram-Android) | Android Studio 打开含 `settings.gradle` 的根目录 | `LaunchActivity.java`，要追发送再搜 `SendMessagesHelper.java` |
| [**Telegram X**](https://github.com/TGX-Android/Telegram-X) | Android Studio 打开含 `settings.gradle.kts` 的根目录 | `MainActivity.java` 和 `MessagesController.java`，再看 `Tdlib.java` |
| [**Desktop**](https://github.com/telegramdesktop/tdesktop) | CLion 打开含 `CMakeLists.txt` 的根目录。若已有 `out/Telegram.xcodeproj`，优先用 Xcode | `Telegram/SourceFiles/main.cpp`，从这里跟到 `core/launcher.cpp` |
| [**原生 macOS**](https://github.com/TelegramMessenger/telegram-macos) | Xcode 打开上游自带的 `Telegram-Mac.xcworkspace` | `Telegram-Mac/app/main.swift`、`AppDelegate.swift` |
| [**Web K**](https://github.com/morethanwords/tweb) | VS Code 打开含 `package.json` 的根目录 | `src/index.ts`、`appMessagesManager.ts` |
| [**Web A**](https://github.com/Ajaxy/telegram-tt) | VS Code 打开含 `package.json` 的根目录 | `src/index.tsx`、`src/components/App.tsx` |
| [**TDLib**](https://github.com/tdlib/td) | CLion 打开含 `CMakeLists.txt` 的根目录 | 先看用法 `example/cpp/td_example.cpp`，再查实现 `td/telegram/Client.cpp` |

[**Telegram 官方应用目录**](https://telegram.org/apps#source-code)列出了这些项目。TDLib 是库，想找完整聊天页面可以看使用它的 Android X。Desktop 是跨平台客户端，原生 macOS 是另一套实现，二者都可以在 Mac 上研究。

脚本会提示是否补齐上游登记的 Git 子模块。选择 `n` 仍可打开主仓。IDE 缺失时尝试 VS Code，再由访达定位。首次打开 IDE 可能询问信任或开始加载依赖，请先核对来源。Web 端不会自动运行 npm，Android 不代填 SDK、签名或 Firebase 配置。需要构建 Desktop 时按[官方 Mac 构建说明](https://github.com/telegramdesktop/tdesktop/blob/dev/docs/building-mac.md)准备依赖和自己的 API 配置。原生 macOS 构建还要看[安装说明](https://github.com/TelegramMessenger/telegram-macos/blob/master/INSTALL.md)和 [**Xcode 27 适配说明**](https://github.com/TelegramMessenger/telegram-macos/blob/master/XCODE27.md)。

### 1.3、<span id="shell-speed">下载慢时，怎么读进度</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`Counting objects` 和 `Compressing objects` 是服务器在准备数据。看到 `Receiving objects` 再看这一行末尾的速度。下图中的 `51%` 是对象数进度，`79.02 MiB` 是累计接收量，`2.53 MiB/s` 是这一刻的传输速度。大文件可能让百分比暂时不动。

![Git 终端接收对象时的进度和速度示例](../Images/download-speed.png)

- **不想额外使用代理**，看到网络提示时输入 `d` 再回车，或传 `--network current`。会沿用现有网络设置。
- **自动判断**，只有检测到可用的本机回环代理、没有显式代理设置时，才可能向 [**Cloudflare**](https://www.cloudflare.com/cdn-cgi/trace) 查询出口，最多 3 秒。对方能看到公网 IP，日志只记地区。确认中国大陆出口才优先试本机代理，境外、港澳台和判断失败均沿用原连接。
- **代理范围**，只限本次 Git 对 GitHub 的传输，代理可见目标并消耗流量。不会写入系统或全局 Git，脚本退出后失效。原来就配置的代理仍然有效。
- **断流**，遇到 `curl 18`、`early EOF`、超时等临时错误，会按 2、4、8、16、30 秒的间隔重试，之后保持 30 秒，有备用路线就切换。`Ctrl+C` 可停止。已完成的子模块可以复用，传输中断的数据包可能从头获取。

## 二、<span id="shell-flow">脚本内部怎样运行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在脚本里搜 `select_client` 就能看到仓库地址、要检查的文件和默认编辑器。双击和命令行共用同一份配置。第一次只拉主仓最近一次提交，先在临时位置核对，再把这份目录移到最终路径。这里没有第二次克隆。

```mermaid
flowchart TD
    A["选择客户端和版本"] --> B{"目标目录已存在？"}
    B -->|否| C["确认下载和连接方式"]
    B -->|是| D{"是否覆盖？"}
    D -->|回车| C
    D -->|n| R["检查本地 Git 来源与提交"]
    C --> E["在同一磁盘浅拉取主仓"]
    E --> F{"提交和关键入口通过检查？"}
    F -->|否| G["清理本次临时文件，原目录保留"]
    F -->|是| H["再次核对路径，移动到目标目录"]
    R --> I["在原目录询问是否准备工程"]
    H --> I
    I --> J{"哪种入口？"}
    J -->|iOS| K["检查已有工程或生成"]
    J -->|其他端| L["按需补子模块，打开对应工具"]
```

为什么会先出现一个隐藏的 `.tg-…`？如果直接把新文件写到旧目录，下载中途断网，就很难分清哪些文件是新的。临时目录让 `publish_source` 可以在确认新版本完整之后才替换。正常结束会清掉临时目录。

```mermaid
sequenceDiagram
    participant U as 你
    participant S as 下载器
    participant G as Git
    participant I as 编辑器
    U->>S: 选择客户端
    S->>G: 浅拉取并核验主仓
    G-->>S: 返回本地提交
    S-->>U: 显示源码目录和入口
    opt 仓库有子模块并且你同意
        S->>G: 在原目录补齐递归依赖
    end
    opt 同意打开非 iOS 工程
        S->>I: 打开仓库提供的工作区或根目录
    end
```

## 三、<span id="shell-generate">在同一份 iOS 源码里生成 Xcode 工程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**有了 `main.m`，为什么还要生成工程？** 文件告诉你程序怎么启动。Xcode 还需要知道每个 target 包含哪些文件、怎么引用依赖。Telegram iOS 把构建规则交给 [**Bazel**](https://bazel.build/)，用上游 [**Make.py**](https://github.com/TelegramMessenger/Telegram-iOS/blob/4334a025cfdfcbf10ed5d98d5f07914797e7c19f/build-system/Make/Make.py) 的 `generateProject` 生成能点开的入口。脚本只负责核对环境和调用它。

![在同一份源码里发现已有 Xcode 工程，确认后可以直接打开](../Images/fzf-open.png)

```mermaid
flowchart TD
    A["找到本地 Git 源码"] --> B{"已有 Telegram.xcodeproj？"}
    B -->|有| C{"回车打开？"}
    C -->|是| D["检查 project.pbxproj 并交给 Xcode"]
    B -->|无| E{"显示版本差异、下载量、配置和窗口保护"}
    E -->|回车继续| F["检查 Python 和 Xcode"]
    E -->|输入 n| G["只保留源码"]
    C -->|输入 n| G
    F --> H["检查官方入口并补齐子模块"]
    H --> I["在当前仓库执行 generateProject"]
    I --> J["核验工程文件并显示路径"]
```

### 3.1、<span id="shell-project-files">生成后去哪里找</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```text
Telegram-iOS-latest/
├── .git/
├── versions.json
├── build-system/
└── Telegram/
    ├── Telegram-iOS/main.m
    └── Telegram.xcodeproj/
        └── project.pbxproj
```

`.git` 保存版本记录，`versions.json` 声明工具版本，`main.m` 是 App 入口。双击 `Telegram.xcodeproj` 即可，不用进包里找 `project.pbxproj`。工程准备可能额外下载数 GB，Bazel 缓存使用 `~/telegram-bazel-cache` 等工具目录。后续挪动源码，若旧工程仍指向旧路径，先保存改动并移走旧工程包，再在新路径重新生成。

### 3.2、<span id="shell-project-config">版本不同，可以继续吗</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

可以尝试。比如提交要求 Xcode 27.1，本机装了 27.3。回车同意后，本次给上游添加 `--overrideXcodeVersion`。不会安装、降级或切换 Xcode。SDK 或编译器差异仍可能令某个 target 编译失败。默认研读配置只填占位值，要在真机签名或连接服务要按[官方说明](https://github.com/TelegramMessenger/Telegram-iOS#readme)准备自己的配置。

![确认页列出 Xcode 版本差异和现有窗口保护，输入 n 可跳过](../Images/fzf-project.png)

可以让 Xcode 保持打开。脚本核对官方工具中的窗口操作，仅在本次 Python 进程内跳过关闭 Xcode 和自动打开工程，保留上游源码。若识别不了新的调用结构会停止。首次生成完成只显示路径，再次选择已有工程时回车打开。

### 3.3、<span id="shell-python">Python 在哪一步出现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

只有生成 iOS 工程才需要。`check_python_environment` 先确认解释器、版本及 `json.tool`、`zipfile`、`ast` 和审计钩子，再通过 `generateProject --help` 检查上游工具能否加载。缺少依赖时停在这一层，保留源码，不会自动替换系统 Python。需要提前体检，可单独选「检查 Python 环境」。

### 3.4、<span id="shell-simulator">两个入口怎么选</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **研读、真机** 用 `Telegram/Telegram.xcodeproj`。菜单负责生成或打开这个官方工程。仅用占位配置时可以查文件，遇到 `Telegram_local_profile` 先看[错误定位](../telegram.md#tg-log)。
- **模拟器调试** 用 `Telegram/Telegram-Simulator.xcodeproj`。它由[手动实验](../telegram.md#tg-simulator)额外生成，菜单不会自动创建。选 `Telegram` Scheme 和具体的 iPhone 模拟器。两个入口共用同一份源码，不用再克隆一次。

### 3.5、<span id="shell-device">如何换成自己的真机配置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

按[真机六步](../telegram.md#tg-device)核对私有 JSON、Team 和 App Group。保存并关掉本次 Telegram 工程窗口，移走并备份 `Telegram/Telegram.xcodeproj` 这个工程包。重新选择「生成官方 Xcode 工程」→ 已有源码根目录 →「使用自己的开发配置 JSON…」。已有工程在原位时，脚本会优先询问是否打开，不会切换配置。

### 3.6、<span id="shell-api">给模拟器换上自己的应用凭据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

只读源码可以跳过。模拟器能打开，点 Continue 却收到 `API_ID_INVALID` 时，先看[为什么要重新编译](../telegram.md#tg-login)。下载 [Mac API 配置向导](./【MacOS】Telegram%20API%20配置.command)，保留原名，和本目录的源码下载器放在一起。浏览器保存后不能双击时，在文件所在目录运行 `zsh -f "./【MacOS】Telegram API 配置.command"`。

1. 双击 `【MacOS】Telegram API 配置.command`，回车打开 [my.telegram.org](https://my.telegram.org/)。已有应用凭据就输入 `n`。手上已有[Windows 向导](../【WindowsOS】Telegram%20源代码下载/README.md#win-api)或本机生成的 JSON，直接拖入文件再回车即可跳到第 6 步。
2. 在浏览器登录自己的 Telegram 账号。终端里不要填手机号、密码和验证码。
3. 进入 **API development tools**。这里可以查看自己创建的应用。
4. 已有应用就打开，首次使用按[官方说明](https://core.telegram.org/api/obtaining_api_id)创建。找到同一应用的 `api_id` 和 `api_hash`。
5. 依次粘贴两项，每项按一次回车。输入隐藏，空行取消。ID 是 1 至 2147483647 的整数，Hash 为 32 位十六进制，不能全为零。格式通过后自动新建私有 JSON。下次在首个提示处拖入这个文件即可复用。
6. 核对源码目录。先保存并关闭这份 Telegram 工程窗口，确认重新生成。其余 Xcode 窗口可以开着。向导比对生成的两个字段，匹配后再询问是否编译。选一台专用模拟器并确认安装，最后在 App 里登录。

```mermaid
flowchart TD
    A["启动 Mac API 配置向导"] --> B{"首个提示"}
    B -->|回车| C["浏览器登录并申请应用凭据"]
    B -->|输入 n| D["终端隐藏输入两项值"]
    C --> D
    B -->|拖入 JSON| E["只读取应用 ID 和 Hash"]
    D --> F["校验并另存私有模拟器配置"]
    E --> F
    F --> G{"已选源码并同意刷新？"}
    G -->|否| H["保留 JSON，结束"]
    G -->|是| I["检查工具链，备份工程和配置，调用 generateProject"]
    I --> J{"生成成功且两项值匹配？"}
    J -->|否| K["停止，不安装旧包"]
    J -->|是| L{"支持自动编译且确认设备？"}
    L -->|否| M["保留工程，按专题手动调试"]
    L -->|是| N["Bazel 编译，检查包标识和平台，安装并启动"]
```

**向导动了哪些文件？** 配置和备份都放在 `~/Library/Application Support/JobsDocs/Telegram-iOS/`。每次保存都新建 `profile.XXXXXXXX/configuration.json`，目录权限 `700`，文件 `600`，内容为明文。只导入两项应用凭据，使用固定的模拟器模板。生成时会切换已有签名设置，请先核对源码目录。生成前把已有的 `Telegram/Telegram.xcodeproj`、`xcodeproj.bazelrc`、`build-input/configuration-repository` 复制到 `backup.XXXXXXXX`。如需恢复，关闭对应工程，按原相对路径还原同一份备份。不要提交或分享这些内容、构建缓存、日志和 App。

**哪些步骤可以停？** 缺下载器或没有源码也能保存配置。找到默认源码时输入 `n` 只保存。有多个版本就拖入所需目录。确认刷新之前选 `n` 不会编译旧包。Apple 芯片 Mac、固定提交 `4334a025cfdf`、配套 Bazel 9.2.0 和 `xcodeproj.bazelrc` 齐备时可走[直接编译主应用](../telegram.md#tg-cli-simulator)的路径。选设备需要 fzf，可用 ← 返回。其他环境或想用断点时按[模拟器教程](../telegram.md#tg-simulator)重新生成调试工程并运行。

## 四、<span id="shell-faq">遇到报错，从哪一步继续</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 终端里最后看到的提示 | 接下来怎么做 |
| --- | --- |
| `Git 主仓` 下载中断 | 同一轮会重试。已取消则重新选原版本，确认目标目录 |
| `Git 子模块` 失败 | 选择已有源码或拒绝覆盖，继续准备工程。主仓不用再下 |
| 找不到 Git 目录 | 选择能看到 `.git` 的源码根目录，别选里层的 `Telegram` 子目录 |
| 已跟踪文件有改动 | 运行 `git status` 查看，先保存自己的改动。脚本不会重置工作树 |
| `generateProject` 失败 | 看终端里最早的错误，核对 `versions.json`、磁盘和 Xcode。系统临时目录中的 `download-telegram.log.*` 记录步骤与退出码，原始 Git 诊断保留在终端 |
| 已有工程无法打开 | 检查工程内 `project.pbxproj` 是否非空、可读。保留旧文件，再决定要不要重新生成 |

### 4.1、<span id="shell-cli">可选的命令行用法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在脚本目录运行。路径含空格时请保留双引号。

```zsh
tool="./【MacOS】Telegram 源代码下载.command"
zsh "$tool" --list
zsh "$tool" --client android
zsh "$tool" --client desktop --network current
zsh "$tool" --client web-a --dest "$HOME/Downloads/Telegram Web A"
zsh "$tool" --fixed --no-project
zsh "$tool" --latest --generate-project
zsh "$tool" --check-python
```

| 参数 | 行为 |
| --- | --- |
| `--help`、`-h`、`--list` | 查看帮助或八个标识和仓库地址 |
| `--client` | `ios`、`android`、`android-x`、`desktop`、`macos`、`web-k`、`web-a`、`tdlib` |
| `--fixed`、`--latest` | iOS 默认固定版，其他端只取最新提交 |
| `--dest` | 指定完整目录，相对路径以当前终端目录为准 |
| `--generate-project` | 使用已有源码，iOS 准备或打开工程，其他端进入打开选项 |
| `--refresh-project` | 仅 iOS，和 `--generate-project --dest 目录 --configuration 私有文件` 一起用。备份后原地重新生成，明确跳过返回 3，向导会正常结束 |
| `--configuration`、`--override-xcode-version` | 仅 iOS，传自己的 JSON 或明确放宽版本检查。配置值可能写入构建目录，请勿分享 |
| `--network auto`、`--network current` | 交互默认自动判断，`--yes` 默认沿用原连接 |
| `--no-project`、`--yes` | 前者仅取主仓，后者只跳过下载确认。覆盖、生成和打开仍需交互同意 |

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
