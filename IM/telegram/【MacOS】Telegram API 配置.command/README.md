# 在 Mac 上配置 [**Telegram**](https://my.telegram.org/apps) API 并运行 iOS 模拟器

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、给模拟器换上自己的应用凭据](#shell-api)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：37（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## 一、<span id="shell-api">给模拟器换上自己的应用凭据</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

只读源码可以跳过。模拟器能打开，点 Continue 却收到 `API_ID_INVALID` 时，先看[为什么要重新编译](../telegram.md#tg-login)。下载 [Mac API 配置向导](./【MacOS】Telegram%20API%20配置.command)，使用系统 zsh 运行。只保存配置可单独使用。要刷新工程，请将本目录和[源码下载器目录](../【MacOS】Telegram%20源代码下载.command/README.md)放在同一级。网页下载的两个 .command 文件可直接放在一起，保留原名。浏览器保存后不能双击时，在文件所在目录运行 `zsh -f "./【MacOS】Telegram API 配置.command"`。

1. 双击 `【MacOS】Telegram API 配置.command`，回车打开 [Telegram 应用管理页](https://my.telegram.org/apps)。已有应用凭据就输入 `n` 跳到第 5 步。手上已有[Windows 向导](../【WindowsOS】Telegram%20源代码下载/README.md#win-api)或本机生成的 JSON，直接拖入文件再回车即可跳到第 6 步。
2. 如需登录，请在浏览器中完成。终端里不要填手机号、密码和验证码。
3. 确认已进入应用管理页。如果登录后停在首页，点 **API development tools**。
4. 已有应用就打开，首次使用按[官方说明](https://core.telegram.org/api/obtaining_api_id)创建。找到同一应用的 `api_id` 和 `api_hash`。
5. 依次粘贴两项，每项按一次回车。输入隐藏，空行取消。ID 是 1 至 2147483647 的整数，Hash 为 32 位十六进制，不能全为零。格式通过后自动新建私有 JSON。下次在首个提示处拖入这个文件即可复用。
6. 选择是否继续生成工程。只保存配置就输入 `n`。继续时，按回车确认已识别的源码，或拖入自己的 Telegram-iOS 仓库根目录。先保存并关闭这份 Telegram 工程窗口，确认重新生成。其余 Xcode 窗口可以开着。向导比对生成的两个字段，匹配后再询问是否编译。选一台专用模拟器并确认安装，最后在 App 里登录。

```mermaid
flowchart TD
    A["启动 Mac API 配置向导"] --> B{"首个提示"}
    B -->|回车| C["浏览器登录并申请应用凭据"]
    B -->|输入 n| D["终端隐藏输入两项值"]
    C --> D
    B -->|拖入 JSON| E["只读取应用 ID 和 Hash"]
    D --> F["校验并另存私有模拟器配置"]
    E --> F
    F --> G{"继续生成工程？"}
    G -->|否| H["保留 JSON，结束"]
    G -->|是| P{"源码根目录有效？"}
    P -->|否| Q["重新输入路径或取消"]
    Q -->|重试| P
    P -->|是| R{"确认刷新工程？"}
    R -->|否| H
    R -->|是| I["检查工具链，备份工程和配置，调用 generateProject"]
    I --> J{"生成成功且两项值匹配？"}
    J -->|否| K["停止，不安装旧包"]
    J -->|是| L{"支持自动编译且确认设备？"}
    L -->|否| M["保留工程，按专题手动调试"]
    L -->|是| N["显示 Bazel 任务进度，验包后安装，自动显示所选设备"]
```

**源码目录怎么选？** 请选择用 [Mac 下载器](../【MacOS】Telegram%20源代码下载.command/【MacOS】Telegram%20源代码下载.command) 取得的官方 Git 仓库根目录。向导检查来源、HEAD、`versions.json`、`Telegram/Telegram-iOS/main.m` 和 `build-system/Make/Make.py`。选错目录会原地重问，不能用空行跳过。按 Ctrl+C 或 Esc 可取消，已保存的配置仍在。

**编译到哪了？** 交互终端原行刷新已用秒数。Bazel 报告计数后显示已完成任务数和当前总数，总数会随任务发现而变化。原始编译参数不显示。解包、启动设备、安装和启动应用分别计时。Xcode 27 使用 Device Hub 打开所选设备，旧版使用 Simulator。

**向导动了哪些文件？** 配置和备份都放在 `~/Library/Application Support/JobsDocs/Telegram-iOS/`。每次保存都新建 `profile.XXXXXXXX/configuration.json`，目录权限 `700`，文件 `600`，内容为明文。只导入两项应用凭据，使用固定的模拟器模板。生成时会切换已有签名设置，请先核对源码目录。生成前把已有的 `Telegram/Telegram.xcodeproj`、`xcodeproj.bazelrc`、`build-input/configuration-repository` 复制到 `backup.XXXXXXXX`。如需恢复，关闭对应工程，按原相对路径还原同一份备份。不要提交或分享这些内容、构建缓存、日志和 App。

**哪些步骤可以停？** 缺下载器或没有源码也能保存配置。只想看用法可传 `--help`。重新运行时可在首个提示处拖入刚才保存的 JSON。确认刷新之前选 `n` 不会编译旧包。Apple 芯片 Mac、固定提交 `4334a025cfdf`、配套 Bazel 9.2.0 和 `xcodeproj.bazelrc` 齐备时可走[直接编译主应用](../telegram.md#tg-cli-simulator)的路径。选设备需要 fzf，可用 ← 返回。其他环境或想用断点时按[模拟器教程](../telegram.md#tg-simulator)重新生成调试工程并运行。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
