# [**Windows**](https://www.microsoft.com/windows) 上下载和阅读 [**Telegram**](https://telegram.org/apps) 源码

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、第一次下载和下次接着看](#win-run)
- [二、选了哪个仓库，第一眼看哪个文件](#win-clients)
- [三、脚本内部流程](#win-flow)
- [四、在 PowerShell 里重复执行](#win-args)
- [五、速度、断流和打不开的文件](#win-errors)
- [六、配置 Telegram API，编译 Android 或导出给 Mac](#win-api)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：114（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[双击启动器](./【WindowsOS】Telegram%20源代码下载.cmd) · [查看脚本](./【WindowsOS】Telegram%20源代码下载.ps1)

[双击 API 配置向导](./【WindowsOS】Telegram%20API%20配置.cmd) · [查看配置脚本](./【WindowsOS】Telegram%20API%20配置.ps1)

**想准备登录？** [在 Windows 编译并运行 Android，或只保存一份供 Mac 导入的配置](#win-api)。只读代码时可跳过。

**想跟着报告看 iOS 发送消息的代码？** 把名称含「源代码下载」的 `.cmd` 和 `.ps1` 放在一个可写的文件夹里，双击 `【WindowsOS】Telegram 源代码下载.cmd`，回车后选第一项。脚本会检查 [**Git for Windows**](https://git-scm.com/downloads/win)，缺失就安装，已有旧版会升级到官方稳定版。安装前校验文件大小和 SHA-256，复检通过后再拉取源码。查版网络不可用时只沿用健康版本。下载完问你要不要补子模块，先输入 `n`。打开 `Telegram-iOS-4334a025cfdf`，在 `Telegram/Telegram-iOS/main.m` 里搜 `UIApplicationMain`。从最后两个参数往下追，就能找到 App 启动入口。

读代码不需要登录 Telegram，也不用装 Python、Bazel 或 Xcode。脚本只用 Git 获取公开源码。Windows 可以查 Swift 和 Objective-C 代码，生成、编译 iOS 工程和运行 iOS 模拟器需要装有 [**Xcode**](https://developer.apple.com/xcode/) 的 Mac。

## 一、<span id="win-run">第一次下载和下次接着看</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 你想做什么 | 在窗口里怎么选 | 磁盘上会发生什么 |
| --- | --- | --- |
| 跟着报告读 | 选择 `ios 4334a025cfdf`，确认路径后按回车 | 脚本旁出现 `Telegram-iOS-4334a025cfdf`，里面有 `.git` |
| 读上游的新改动 | 选择 `ios latest` 或其他客户端 | 新下载取默认分支当时的提交，终端显示完整提交号 |
| 只想接着读 | 询问替换时输入 `n`，询问子模块时再输入 `n` | 沿用本地版本，主仓和子模块都不下载 |
| 上次漏了子模块 | 替换时选 `n`，子模块提问时按回车 | 按当前提交在原目录里递归获取依赖，可能额外占用数 GB |
| 想重新下载 | 确认可以替换时按回车，再确认下载 | 新主仓检出成功后，旧版优先移入同盘 `%LOCALAPPDATA%\Telegram-Source-Downloader\Backups`，终端会打印恢复路径 |

装有 [**fzf**](https://github.com/junegunn/fzf) 时输入名称筛选，方向键选择，回车确认，Esc 退出。没有 fzf 时按数字选，回车默认第一项。文字提问可输入 `q` 退出，传输时可按 Ctrl+C 中止。

**怎么还原旧版本？** 先把新目录改名，再把终端打印的备份移回原位置并改回原名。备份会占用磁盘空间。网络盘、跨盘、路径不安全或无法移动时，旧版留在同级带 `.backup-随机编号` 后缀的文件夹里。脚本不清空旧版，也不依赖系统回收站。脚本拒绝替换桌面、文档、下载等特殊目录、普通文件、链接和来源不符的非空目录。只有来源与版本通过检查的独立 Git 目录才能复用。复用 `latest` 时保留本地提交，想更新到上游最新版本需要重新下载。

## 二、<span id="win-clients">选了哪个仓库，第一眼看哪个文件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下表按 [**Telegram 的公开源码目录**](https://telegram.org/apps) 列出上游。报告使用 [**固定提交**](https://github.com/TelegramMessenger/Telegram-iOS/commit/4334a025cfdfcbf10ed5d98d5f07914797e7c19f) `4334a025cfdfcbf10ed5d98d5f07914797e7c19f`。其余选项取 `HEAD`，路径可能随版本变化。

| 选择 | 仓库与默认文件夹 | 在 Windows 上打开根目录后，从这里开始 |
| --- | --- | --- |
| `ios` | [**Telegram-iOS**](https://github.com/TelegramMessenger/Telegram-iOS) · `Telegram-iOS-4334a025cfdf` 或 `Telegram-iOS-latest` | 在 VS Code 看 `Telegram/Telegram-iOS/main.m`，再搜 `AppDelegate.swift` |
| `android` | [**Telegram-Android**](https://github.com/TelegramMessenger/Telegram-Android) · `Telegram-Android-latest` | 用 Android Studio 打开含 `settings.gradle` 的目录，搜 `LaunchActivity.java` |
| `android-x` | [**Telegram-X**](https://github.com/TGX-Android/Telegram-X) · `Telegram-X-latest` | 用 Android Studio 打开含 `settings.gradle.kts` 的目录，搜 `MainActivity.java` |
| `desktop` | [**tdesktop**](https://github.com/telegramdesktop/tdesktop) · `tdesktop-latest` | 用 Visual Studio 打开含 `CMakeLists.txt` 的目录，看 `Telegram/SourceFiles/main.cpp` |
| `macos` | [**telegram-macos**](https://github.com/TelegramMessenger/telegram-macos) · `telegram-macos-latest` | 在 VS Code 看 `Telegram-Mac/app/main.swift`。在 Mac 上打开 `Telegram-Mac.xcworkspace` |
| `web-k` | [**tweb**](https://github.com/morethanwords/tweb) · `tweb-latest` | 在 VS Code 看 `src/index.ts` |
| `web-a` | [**telegram-tt**](https://github.com/Ajaxy/telegram-tt) · `telegram-tt-latest` | 在 VS Code 看 `src/index.tsx` |
| `tdlib` | [**td**](https://github.com/tdlib/td) · `td-latest` | 这是客户端库。用 Visual Studio 打开含 `CMakeLists.txt` 的目录，看 `td/telegram/Client.cpp` |

最后询问是否打开时，输入 `y` 才会启动对应的 [**Android Studio**](https://developer.android.com/studio)、[**Visual Studio**](https://visualstudio.microsoft.com/) 或 [**VS Code**](https://code.visualstudio.com/)。在常用位置或 PATH 里找不到时，改用资源管理器。IDE 可能询问是否信任项目，或开始加载依赖、运行构建配置。只想读文件时可以按回车跳过，先自行检查项目。

## 三、<span id="win-flow">脚本内部流程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```mermaid
flowchart TD
    A["双击 cmd，启动同名 ps1"] --> B["选择客户端和版本，检查 Git 和目标路径"]
    B --> C{"已有目录？"}
    C -->|否| D["确认下载，准备同级临时目录"]
    C -->|是| E{"是否替换？"}
    E -->|回车| F["核验旧目录，拒绝不匹配的非空目录"]
    F --> D
    E -->|输入 n| G["核验来源和提交，保留当前版本"]
    D --> H["Git 浅拉取主仓，检出并核对提交和客户端入口"]
    H -->|失败| I["清理临时目录，原目录不动"]
    H -->|成功| J["暂存旧版，发布新目录，移动旧版到同盘备份区"]
    G --> K{"存在子模块且同意获取？"}
    J --> K
    K -->|是| L["在原目录按提交递归获取并核对子模块"]
    K -->|否| M["显示阅读入口"]
    L --> M
    M --> N{"同意打开？"}
    N -->|是| O["启动对应编辑器或资源管理器"]
    N -->|否| P["结束，保留源码"]
```

主仓只拉一层历史，检出后 `HEAD` 直接指向提交。你看到的文件与终端打印的提交对应。子模块单独确认，失败时已到手的主仓仍可阅读。

## 四、<span id="win-args">在 PowerShell 里重复执行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在脚本所在目录打开 [**PowerShell**](https://learn.microsoft.com/powershell/)，按需要单独执行一行。交互菜单不需要背这些参数。

```powershell
$run = '.\【WindowsOS】Telegram 源代码下载.cmd'
& $run -Help
& $run -Client ios -Yes -NoProject
& $run -Client ios -Yes -Reuse -Submodules
& $run -Client ios -Latest -Yes -Network current
& $run -Client android -Dest '.\Android 阅读版' -Yes -NoProject
& $run -Client desktop -Yes -Open
```

- `-Client` 接受上表的值。省略时默认 `ios`。`-Latest` 仅改变 iOS 的版本选择。
- `-Dest` 指向完整目标目录。相对路径按调用时所在目录解析，未指定时以脚本位置为准。
- `-Yes` 跳过提问，默认只下载主仓，不启动软件。目标已存在时会停下，明确加 `-Reuse` 才能复用。`-Open` 表示已同意打开项目。
- `-NoProject` 跳过子模块和打开软件的提问，`-Submodules` 主动获取子模块，二者只能选一个。
- `-Network current` 保持原连接。`-Network auto` 同意按下一节说明判断是否尝试本机代理。自动执行 `-Yes` 默认用 `current`。

## 五、<span id="win-errors">速度、断流和打不开的文件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**为什么一开始看不到下载速度？** Git 先让服务器清点和压缩对象，接收阶段才可能出现 `Receiving objects` 和每秒传输量。断流、超时及部分服务端错误会等待 2 秒再试，等待时间逐次翻倍，最长 30 秒，可按 Ctrl+C 中止。磁盘空间不足、权限和证书错误会停止。进入下载阶段后，日志路径显示在终端，通常在 `%TEMP%\telegram-source-*.log`。

**不想额外查询网络怎么办？** 在下载确认时输入 `d`，或使用 `-Network current`。交互默认的自动模式只考虑系统已启用、格式受支持的本机回环 HTTP 代理。已显式指定代理环境变量或检测到 Git 代理配置时会沿用原连接。符合条件时会向 [**Cloudflare**](https://www.cloudflare.com/cdn-cgi/trace) 直连查询一次，服务方可见出口 IP。只有明确返回 `CN` 才尝试本机代理，网络错误可切回原连接。代理可见目标站点，设置仅作用于本次 Git 传输，退出后不保留。

**为什么检出文件数少了？** Windows 不能直接创建某些保留名称或含特殊符号的路径。脚本尝试用 Git 稀疏检出排除这些主仓路径，可查看 `.git/info/sparse-checkout`。大小写冲突、超长路径或子模块仍可能失败。需要完整还原时可在 [**WSL**](https://learn.microsoft.com/windows/wsl/) 的 Linux 文件系统中使用 Git，避免把工作树放在 Windows 挂载目录。

**为什么双击后被拦截？** 启动器用系统 Windows PowerShell 5.1 和当前进程的 `RemoteSigned` 策略。来自网络的未签名文件或组织策略可能阻止启动。核对来源和两个脚本的内容，在系统允许且已确认可信时再按本机策略处理。脚本不会修改系统执行策略。

## 六、<span id="win-api">配置 Telegram API，编译 Android 或导出给 Mac</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**模拟器里的 Telegram 能打开，点 Continue 却收到 `API_ID_INVALID`？** 研读用的占位值可以让你读代码、调试界面。要尝试登录，还需要给你编译的客户端配置自己的应用身份。下载源码和准备登录配置分别双击对应的 `.cmd`，两套向导可以独立使用。

**在 Windows 本机运行 Android**

1. 双击 `【WindowsOS】Telegram 源代码下载.cmd`，选 `android latest`，下载[官方 Android 工程](https://github.com/TelegramMessenger/Telegram-Android)。已有可信完整源码就直接用。Telegram X 和 iOS 源码不适用。
2. 双击 `【WindowsOS】Telegram API 配置.cmd`，按回车，选「Android · 从源码编译并运行模拟器」。回车采用脚本旁的 `Telegram-Android-latest` 或拖入仓库根目录。缺工程会提示重选，输入 `q` 取消。执行 Gradle 前先确认源码可信。
3. 向导按工程声明检查 Gradle Wrapper、JDK、SDK 平台、Build Tools、NDK、CMake、adb 和 Android Emulator。缺少组件会列出补装内容，确认后下载并复检。工具和镜像会保留，可能占用数 GB。许可由本人阅读决定。本次 Java 和 SDK 环境变量只影响向导进程。
4. 从已有 AVD 中选择设备。装有 fzf 时可搜索，方向键移动、回车确认、← 返回、Esc 取消。没有 fzf 时输入编号，`0` 返回。可刷新列表。x64 Windows 下也可选「新建模拟器…」，确认机型和系统镜像后创建，再从列表里选中它。
5. 按下方步骤填写 API 凭据并保存。确认编译后，向导使用项目自带的 Wrapper 构建 `:TMessagesProj_App:assembleAfatDebug`，显示已用时间和 Gradle 报告的任务数。只取这次生成的单个 APK，使用 aapt2 核对包名和启动入口。原工程的 `BuildVars.java` 保持不变，本次编译使用私有目录里的临时副本。
6. 向导复用或启动所选模拟器并尝试将窗口置前。核对设备和包名后回车覆盖安装并启动，输入 `n` 跳过安装。脚本在安装和启动前分别核对 AVD 名和设备串号。不会改用 USB 真机。出现同名设备或设备离线时停止。

**申请凭据或导出给 Mac**

- **打开应用管理页。** Android 在选好设备后进入这一步。只为 Mac 准备配置时，双击 `【WindowsOS】Telegram API 配置.cmd`，按回车后选「仅保存 API 配置，供 Mac 导入」，无需 Android 工程或 SDK。按回车打开 [**Telegram 应用管理页**](https://my.telegram.org/apps)。已持有两项凭据就输入 `n` 再回车跳过。未能自动打开时，手动进入同一个网址。
- **如需登录，在浏览器中完成。** 只在 Telegram 官方页面登录自己的账号。验证码和密码都不交给脚本。
- **确认已进入应用管理页。** 如果登录后停在首页，点 **API development tools**。可对照[官方申请说明](https://core.telegram.org/api/obtaining_api_id)。
- **获取一对凭据。** 有应用就查看它的 App api_id 和 App api_hash。没有时按页面要求填写应用资料并创建。两项必须来自同一个应用。
- **回到终端。** 依次粘贴 `api_id` 和 `api_hash`，每项输入后按回车。屏幕隐藏内容，格式不对只重填这一项。凭据输入处直接空回车取消。最后确认时按回车才写入，输入 `n` 再回车放弃。写好后会显示文件位置。
- **仅导出给 Mac 时。** 将生成的 JSON 通过你信任的加密渠道交给自己的 Mac，放在 Git 仓库外并只允许自己读取。双击 `【MacOS】Telegram API 配置.command`，选择导入已有 JSON，确认重新生成工程。重新编译并在模拟器中启动新包，再试登录。只更新 JSON 不会改变旧 App 的行为。

```mermaid
flowchart TD
    A["双击 API 配置 cmd，启动同名 ps1"] --> B{"在 Windows 交互终端确认开始？"}
    B -->|否| X["结束，不保存新配置"]
    B -->|是| C{"选择操作"}
    C -->|仅保存给 Mac| D{"需要打开应用管理页？"}
    C -->|Android| M{"官方 Android 工程完整？"}
    M -->|否| O["提示重新选择或取消"]
    O -->|重选| M
    M -->|是| P["体检并按确认补齐依赖，选择模拟器"]
    P --> D
    D -->|回车| E["打开浏览器，本人登录并查看或创建应用"]
    D -->|已有凭据，输入 n| F["终端遮罩读取 api_id 和 api_hash"]
    E --> F
    F -->|空回车| X
    F -->|格式不符| F
    F -->|两项通过| G{"确认保存？"}
    G -->|输入 n| X
    G -->|回车| H["以当前用户权限创建临时文件，核对访问控制"]
    H -->|未通过| X
    H -->|通过| I["写入并回读校验，同目录改名，不覆盖旧文件"]
    I -->|失败| X
    I -->|导出成功| J["安全传到 Mac 重新生成和运行"]
    I -->|Android 保存成功| K{"同意编译？"}
    K -->|否| R["保留已有结果"]
    K -->|是| L["Gradle 编译并打开所选 AVD"]
    L --> N{"APK 核验通过并同意安装？"}
    N -->|否| R
    N -->|是| Q["复核设备，安装并启动"]
```

**文件在哪里？** Android 的两项配置保存在 `%LOCALAPPDATA%\JobsDocs\Telegram-Android\profile-随机编号\configuration.json`。同级私有构建目录保留 APK 和中间文件，编译结束后清除临时 Java 和 Gradle 脚本。导出给 Mac 时，复制 `%LOCALAPPDATA%\JobsDocs\Telegram-iOS` 到资源管理器地址栏。首次生成 `configuration.json`，已有同名文件时使用 `configuration-随机编号.json`，认准本次打印的路径。向导沿用 Mac 的模拟器模板，其中 `bundle_id` 是 `org.example.telegramreader`，签名仍是研读占位配置。不要把它用于真机签名。

**保存了什么？** JSON 是 UTF-8 无 BOM 的明文。脚本核对访问权限仅授予当前用户，拒绝将文件放到 Git 工作树或经过重解析点的路径。文件和后续构建产物仍须保密，不要发给别人，不要推到仓库。配置向导不记录日志，不会上传文件，也不替你请求验证码。`api_id` 必须是 1 到 2147483647 的十进制整数，不带前导零，`api_hash` 必须是 32 位十六进制且不能全为零。通过检查只代表格式符合要求。

**双击没有开始？** `.cmd` 和同名 `.ps1` 须放在一起，使用 Windows 自带的交互式 [**PowerShell**](https://learn.microsoft.com/powershell/scripting/windows-powershell/overview) 5.1。执行策略拦截时先看上一节。只导出配置无需 Git、Python 或管理员权限。使用 `-Help` 只查看说明，不接受命令行传入的凭据。正常结束返回 `0`，配置失败返回 `1`，启动环境不符返回 `2`，主动放弃返回 `130`。若访问控制无法确认，检查本机用户目录和磁盘权限，再重试。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
