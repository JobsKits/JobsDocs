---
title: "iPhone CPU 架构与 Mach-O"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1290
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、从机型看架构，从构建目标选库 - 1.1、原网页里的机型表 - 1.2、同为 arm64，真机库为什么不能直接给模拟器用 - 二、从文件头辨认 Mach-O 类型 - 三、从 IPA 找到主程序，读懂它的体积 - 3.1、用 CFBundleExecutable 找准文件 - 3.2、把命令输出和问题对上"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从机型看架构，从构建目标选库](#cpu-history)
  - [1.1、原网页里的机型表](#jobs-toc-heading-3)
  - [1.2、同为 arm64，真机库为什么不能直接给模拟器用](#jobs-toc-heading-4)
- [二、从文件头辨认 Mach-O 类型](#mach-o-types)
- [三、从 IPA 找到主程序，读懂它的体积](#inspect-ipa)
  - [3.1、用 CFBundleExecutable 找准文件](#jobs-toc-heading-7)
  - [3.2、把命令输出和问题对上](#jobs-toc-heading-8)
- [四、系统动态库如何共享](#dyld-cache)
  - [4.1、依赖路径与共享缓存](#jobs-toc-heading-10)
  - [4.2、按旧截图辨认固件和缓存布局](#jobs-toc-heading-11)
- [五、原文、配图与修订范围](#sources)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：106（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

同一份代码编译了两次，`lipo` 都显示 `arm64`，为什么真机能用的库换到模拟器就链接失败？先看目标平台，再从应用包里找到真正的二进制文件，检查它的类型和依赖。

## 一、<span id="cpu-history">从机型看架构，从构建目标选库</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">1.1、原网页里的机型表 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

王立志在 2019 年为 App 瘦身整理了这张图。[**Apple** 的 iPhone 5s 规格](https://support.apple.com/en-us/111973)确认，A7 芯片已采用 64 位架构。图中机型列到 iPhone 11 系列，适合用来识别老项目里的架构名。

| 架构 | 位数 | 原图所列机型 |
| --- | --- | --- |
| `armv6` | 32 | 初代 iPhone、iPhone 3G |
| `armv7` | 32 | iPhone 3GS、4、4s |
| `armv7s` | 32 | iPhone 5、5c |
| `arm64` | 64 | iPhone 5s、6／6 Plus、6s／6s Plus、SE（第一代）、7／7 Plus、8／8 Plus、X、XR、XS／XS Max、11／11 Pro／11 Pro Max |

![王立志原图，初代 iPhone 到 iPhone 11 系列的 CPU 架构](./assets/01-iPhone架构.png)

原文还把 iPhone 6s 的 `s` 解释为 `speed`。[Apple 的发布说明](https://www.apple.com/newsroom/2015/09/09Apple-Introduces-iPhone-6s-iPhone-6s-Plus/)介绍了 64 位 A9 芯片，未给出这个命名解释。判断架构时以芯片规格和构建目标为准。

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">1.2、同为 `arm64`，真机库为什么不能直接给模拟器用 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

原文说“只要支持 `arm64`”，这条经验只考虑了当时的 64 位 [**iOS**](https://developer.apple.com/ios/) 真机。今天接入预编译库，还要核对**目标平台、架构和最低部署版本**。例如，Apple 芯片的 Mac 可以运行 `arm64` 模拟器，模拟器仍有自己的平台标识。

| 运行目标 | 常见架构 | `LC_BUILD_VERSION` 的 `platform` |
| --- | --- | --- |
| iPhone 真机 | `arm64` | `IOS`（2） |
| Apple 芯片 Mac 上的 iOS 模拟器 | `arm64` | `IOSSIMULATOR`（7） |
| 需要兼容 Intel Mac 的旧模拟器环境 | `x86_64` | `IOSSIMULATOR`（7） |

**补充实验**　在安装了 [**Xcode**](https://developer.apple.com/xcode) 及对应 SDK 的 [**MacOS**](https://www.apple.com/macos/) 上，用 [**Clang**](https://clang.llvm.org/) 把同一个最小程序编译成两个文件。实验只在临时目录中写入样本，不安装或运行产物。`16.0` 是示例最低系统版本。

```shell
(
    set -e
    scratch="$(mktemp -d)"
    printf '%s\n' 'int main(void) { return 0; }' > "$scratch/main.c"
    xcrun --sdk iphoneos clang -target arm64-apple-ios16.0 \
        "$scratch/main.c" -o "$scratch/device"
    xcrun --sdk iphonesimulator clang -target arm64-apple-ios16.0-simulator \
        "$scratch/main.c" -o "$scratch/simulator"

    for binary in "$scratch/device" "$scratch/simulator"; do
        file "$binary"
        xcrun lipo -archs "$binary"
        xcrun vtool -show-build "$binary"
    done
)
```

用 iOS 和模拟器 SDK 27.3 实测，`file` 都识别为 `Mach-O 64-bit executable arm64`，`lipo` 也都输出 `arm64`。把 `vtool` 输出的关键字段并排看，差别就清楚了。

| 样本 | `platform` | `minos` | `sdk` |
| --- | --- | --- | --- |
| `device` | `IOS` | 16.0 | 27.3 |
| `simulator` | `IOSSIMULATOR` | 16.0 | 27.3 |

`minos` 表示构建时声明的最低系统版本，`sdk` 表示构建所用 SDK 版本。遇到 `building for iOS Simulator, but linking in object file built for iOS`，先查报错点名的库。若平台不匹配，继续增加相同的 CPU 架构也解决不了问题。

- 有源码时，分别为真机和模拟器构建，把产物放进同一份 [**XCFramework**](https://developer.apple.com/documentation/xcode/creating-a-multiplatform-binary-framework-bundle) 的不同平台目录。`lipo` 适合合并同一平台的不同架构，不能用来混装真机和模拟器产物。
- 只有预编译库时，向提供方索取支持相应平台的版本。可先看 `.xcframework/Info.plist` 的 `AvailableLibraries`，核对 `SupportedPlatform`、`SupportedPlatformVariant` 和 `SupportedArchitectures`，再检查选中的二进制。
- 工程优先保留 `ARCHS = $(ARCHS_STANDARD)`，移除已废弃的 `VALID_ARCHS` 自定义覆盖。不要为修复一个模拟器依赖而全局排除 `arm64`。构建设置和临时兼容方案见 [Apple 技术说明 TN3117](https://developer.apple.com/documentation/technotes/tn3117-resolving-build-errors-for-apple-silicon)。

## 二、<span id="mach-o-types">从文件头辨认 Mach-O 类型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**Mach**](https://www.cs.cmu.edu/afs/cs/project/mach/public/www/mach.html) 是卡内基梅隆大学的操作系统研究项目。Mach-O 全称 Mach Object，是 Apple 平台表示目标文件、可执行程序、动态库等的二进制格式。一个通用二进制可以包含多个架构切片，每个 Mach-O 切片都有自己的文件头。

下图来自王立志的《iOS-认识Mach-O》。读图时要区分**文件格式**和**外层包装**。例如，静态库 `.a` 通常是归档，里面的 `.o` 成员才对应 `MH_OBJECT`。`.framework` 是目录，里面既可能放动态库，也可能放[静态库](https://developer.apple.com/documentation/xcode/creating-a-static-framework)。

![王立志原图，2019 年列出的 11 种 Mach-O 文件类型及示例](./assets/02-Mach-O类型.png)

下面按 [Apple 公开的 `mach-o/loader.h`](https://github.com/apple-oss-distributions/xnu/blob/main/EXTERNAL_HEADERS/mach-o/loader.h) 和本机 iOS SDK 头文件核对 `filetype` 字段。前 11 项对应原图，后三项为补充。工程中可通过 `#include <mach-o/loader.h>` 引用这些定义。

| `filetype` | 值 | 含义与常见误读 |
| --- | --- | --- |
| `MH_OBJECT` | `0x1` | 可重定位目标文件，例如编译生成的 `.o`。 |
| `MH_EXECUTE` | `0x2` | 可执行文件，例如 `.app` 内的主程序。 |
| `MH_FVMLIB` | `0x3` | 使用固定虚拟内存地址的旧式共享库。这里的 VM 指虚拟内存。 |
| `MH_CORE` | `0x4` | 进程的核心转储文件。 |
| `MH_PRELOAD` | `0x5` | 预加载的可执行文件。 |
| `MH_DYLIB` | `0x6` | 动态共享库，例如 `.dylib` 或动态框架内的二进制。 |
| `MH_DYLINKER` | `0x7` | 动态链接器，例如 `dyld`。 |
| `MH_BUNDLE` | `0x8` | 可动态加载的代码模块。纯资源 `.bundle` 可能完全没有二进制。 |
| `MH_DYLIB_STUB` | `0x9` | 链接阶段使用的旧式动态库存根，不含节内容。现代 SDK 常用文本格式 `.tbd`。 |
| `MH_DSYM` | `0xA` | 与程序配套的调试信息文件，通常位于 `.dSYM/Contents/Resources/DWARF/` 内。 |
| `MH_KEXT_BUNDLE` | `0xB` | 内核扩展类型，常规 iOS App 不会用它承载业务代码。 |
| `MH_FILESET` | `0xC` | 将多个 Mach-O 组织到同一个文件中。 |
| `MH_GPU_EXECUTE` | `0xD` | GPU 程序。 |
| `MH_GPU_DYLIB` | `0xE` | GPU 支持函数库。 |

## 三、<span id="inspect-ipa">从 IPA 找到主程序，读懂它的体积</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">3.1、用 `CFBundleExecutable` 找准文件 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

原图示范的是 `teyuntong.ipa`。对自己导出的 IPA 创建副本，将副本后缀改成 `.zip` 并解压，在 `Payload` 下找到 `teyuntong.app`。也可以直接用支持 ZIP 的解压工具打开 IPA。

![解包后在 Payload 下找到 teyuntong.app](./assets/03-IPA与Payload.png)

在访达中对 `.app` 选择“显示包内容”。[`CFBundleExecutable`](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundleexecutable) 给出了真正的可执行文件名，和桌面显示名可能不同。原图中单独复制出来的 `teyuntong` 是 50.1 MB。

![复制出来的主程序 teyuntong，访达显示 50.1 MB](./assets/04-主程序.png)

**补充检查**　在解压目录打开终端，把 `app` 改成自己的应用包路径。下列命令只读取构建产物，不需要复制文件。

```shell
(
    set -e
    app="./Payload/teyuntong.app"
    name="$(plutil -extract CFBundleExecutable raw -o - "$app/Info.plist")"
    binary="$app/$name"
    file "$binary"
    xcrun lipo -archs "$binary"
    xcrun otool -hv "$binary"
    xcrun vtool -show-build "$binary"
    xcrun otool -L "$binary"
    xcrun otool -l "$binary"
)
```

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">3.2、把命令输出和问题对上 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 想查什么 | 看哪里 | 判读方法 |
| --- | --- | --- |
| 它是主程序还是库 | `otool -hv` | 文件头中常见 `EXECUTE`、`DYLIB`、`OBJECT`，分别对应上表中的类型。 |
| 它为哪个平台构建 | `vtool -show-build` | 检查 `platform`、`minos` 和 `sdk`。旧文件可能只有 `LC_VERSION_MIN_*`，不能仅凭架构名推断平台。 |
| 它直接依赖哪些动态库 | `otool -L` | 对主程序，该命令列出直接依赖的安装名。静态链接进来的代码不会单列成动态库。 |
| 空间花在哪里 | `otool -l` | 找 `LC_SEGMENT_64`，分别看磁盘上的 `fileoff`、`filesize` 和映射后的 `vmaddr`、`vmsize`。 |

段（Segment）描述一片内存映射，节（Section）进一步区分内容。例如 `__TEXT,__text` 通常放机器指令，`__TEXT,__cstring` 放字符串字面量，`__DATA,__bss` 表示需清零的未初始化存储。`__LINKEDIT` 保存链接所需的元数据。实际段和节以文件中的加载命令为准。[Apple 的 Mach-O 格式概览](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/CodeFootprint/Articles/MachOOverview.html)可用于理解这些术语。

第一节的真机样本中，`__PAGEZERO` 的 `vmsize` 是 `0x100000000`，`filesize` 却是 `0`。这段地址空间不占相应的磁盘字节，也不能据此推断应用占用了 4 GiB 物理内存。

**评估瘦身效果时，先选同一设备、同一分发方式再比较。** 主程序的 50.1 MB 不包括应用包中的图片、其他资源和嵌入框架。开发阶段导出所有兼容设备变体，查看 `App Thinning Size Report.txt` 里的压缩与未压缩大小。分发后再查 [**App Store Connect** 的设备变体](https://developer.apple.com/help/app-store-connect/manage-builds/view-builds-and-metadata/)。具体流程见 [Apple 的 App 体积指南](https://developer.apple.com/documentation/xcode/reducing-your-app-s-size)。

## 四、<span id="dyld-cache">系统动态库如何共享</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">4.1、依赖路径与共享缓存 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

程序启动时，系统映射主程序，[**dyld**](https://github.com/apple-oss-distributions/dyld) 负责装载依赖、绑定符号等工作。在第一节的样本里，`otool -l` 的 `LC_LOAD_DYLINKER` 指向 `/usr/lib/dyld`，`otool -L` 列出的依赖则包括 `/usr/lib/libSystem.B.dylib`。

![三个 App 使用同一个动态链接器共享缓存，图中以 UIKit 和 MapKit 为例](./assets/05-共享缓存示意.png)

多个 App 使用 [**UIKit**](https://developer.apple.com/documentation/uikit) 或 [**MapKit**](https://developer.apple.com/documentation/mapkit) 时，系统可以让不同进程映射共享缓存中的同一批只读页。页面按需调入，各进程的可写状态仍相互隔离。缓存文件很大，不意味着每个进程都会把整个文件读进物理内存。

`otool -L` 列出的是依赖记录。系统库的安装名可能仍是熟悉的路径，内容却由共享缓存提供。看到路径上没有独立文件，不能直接认定系统缺库。参见 [Apple 工程师对链接与缓存的说明](https://developer.apple.com/forums/thread/715385)。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">4.2、按旧截图辨认固件和缓存布局 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

以下四幅图记录了旧系统样本。作者以 iOS 13.2.3（17B111）的 `.ipsw` 恢复包为例，展开后查看系统磁盘映像。图中选中的是 `048-90083-106.dmg`，大小约 3.52 GB。文件名与体积只适用于这份样本。

![iOS 13.2.3 固件内的多个磁盘映像和 BuildManifest.plist](./assets/06-iOS13固件.png)

在这份映像中，`System/Library/Caches/com.apple.dyld/` 下可见 `dyld_shared_cache_arm64`，大小约 1.59 GB。

![iOS 13.2.3 示例中的 arm64 共享缓存位置](./assets/07-arm64缓存路径.png)

另一份更早的截图同时列出 `arm64`（622.3 MB）与 `armv7s`（520.6 MB）两种缓存。不能用缓存文件数量直接推断 CPU 架构数。现代 [`dyld_cache_format.h`](https://github.com/apple-oss-distributions/dyld/blob/main/include/mach-o/dyld_cache_format.h) 还定义了 `subCacheArrayCount` 和子缓存条目，同一架构也可能分成多个文件。

![更早系统的 arm64 与 armv7s 缓存并列](./assets/08-双架构缓存.png)

最后一张图展示旧工具的输出。作者使用的是 [`dyld-655.1.1` 中的 `dsc_extractor.cpp` 测试程序](https://github.com/apple-oss-distributions/dyld/blob/dyld-655.1.1/launch-cache/dsc_extractor.cpp#L836-L868)。它依赖当时 Xcode 附带的 `dsc_extractor.bundle`，输入为缓存文件，第二个参数 `arm64` 是作者取的**输出目录名**。图中可见 `UIKit.framework` 和 `Twitter.framework`，这只能说明样本缓存里包含这些映像，不能证明某个 App 使用了它们。判断 App 的直接依赖，应回到[主程序检查](#inspect-ipa)。

![旧版工具的输出目录中可见 UIKit.framework 和 Twitter.framework](./assets/09-框架目录.png)

## 五、<span id="sources">原文、配图与修订范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **网页正文**来自王立志的[《iOS-iPhone的CPU架构》](https://lizhidada.github.io/2019/11/26/iOS-iPhone的CPU架构/)（2019-11-26）。原网页只保存了图片网址，图 1 从作者的[原图地址](<https://lizhidada.github.io/2019/11/26/iOS-iPhone的CPU架构/iPhone%20CPU架构.png>)补回。
- **图 2 至图 9** 随快照保存在本地，出自王立志的[《iOS-认识Mach-O》](https://lizhidada.github.io/2019/11/22/iOS-认识Mach-O/)（2019-11-22 发布，2019-12-12 更新）。第二至四节按原图和作者网站核对整理。旧文涉及的工具版本与缓存布局只作历史对照。
- **补充与修订**包括真机和模拟器对照实验、文件类型勘误、应用包检查命令、体积判读和子缓存说明。配图保留原貌，原文与配图署名王立志，改编内容按原作的 [CC BY-NC-SA 4.0 署名－非商业性使用－相同方式共享](https://creativecommons.org/licenses/by-nc-sa/4.0/) 许可分享。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
