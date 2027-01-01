---
title: "iOS 语言本地化与国际化"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 920
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、先确定应用支持哪些语言 - 1.1、在工程中添加语言 - 1.2、语言、书写系统与地区代码 - 二、为主屏幕配置五种应用名称 - 2.1、核对属性列表与开发语言 - 2.2、建立 InfoPlist.strings - 2.3、填写名称并核对主屏幕 - 三、让同一个按钮显示不同语言 - 3.1、为新工程创"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、先确定应用支持哪些语言](#languages)
  - [1.1、在工程中添加语言](#project-languages)
  - [1.2、语言、书写系统与地区代码](#language-tags)
- [二、为主屏幕配置五种应用名称](#display-name)
  - [2.1、核对属性列表与开发语言](#info-plist)
  - [2.2、建立 InfoPlist.strings](#%E5%88%9B%E5%BB%BAStringsFile)
  - [2.3、填写名称并核对主屏幕](#jobs-toc-heading-8)
- [三、让同一个按钮显示不同语言](#strings)
  - [3.1、为新工程创建字符串目录](#jobs-toc-heading-10)
  - [3.2、沿用传统的 Localizable.strings](#jobs-toc-heading-11)
  - [3.3、读取译文与排查缺失的键](#jobs-toc-heading-12)
- [四、多人协作时按功能拆分字符串表](#teams)
  - [4.1、指定资源包和缺省值](#bundle-tables)
- [五、为同一张界面图片提供不同版本](#images)
  - [5.1、用字符串表指定不同的图片名](#jobs-toc-heading-16)
  - [5.2、用同一个名字加载本地化资源](#jobs-toc-heading-17)
- [六、查看语言偏好与切换测试环境](#testing)
  - [6.1、区分用户偏好、应用支持范围和匹配结果](#jobs-toc-heading-19)
  - [6.2、只切换应用，或切换整台设备](#jobs-toc-heading-20)
  - [6.3、旧代码为什么能打印新值](#jobs-toc-heading-21)
- [七、补充 Storyboard 和 XIB 的本地化](#interface-builder)
- [八、用 JobsLanguageManager 即时切换业务文案](#manager)
  - [8.1、声明选项和查询方法](#manager-header)
  - [8.2、恢复偏好、选包并发送通知](#manager-implementation)
  - [8.3、让现有页面响应语言变化](#manager-notification)
  - [8.4、为切换页填写字符串表](#manager-strings)
- [九、发布前逐项检查](#checks)
- [十、参考资料与截图来源](#references)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：479（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 配好主屏幕名称、按钮和图片的翻译，再决定用系统设置切换整款应用，还是让 `JobsLanguageManager` 单独切换业务内容。

## 一、<span id="languages">先确定应用支持哪些语言</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**国际化**是让一套代码能够使用多种语言、文字方向和地区格式。**本地化**是为某种语言或地区准备合适的译文、图片和排版。例如，把写死的「主页」改成按键取值，属于国际化。给这个键填入「主页」和「Home」，就完成了两种语言的本地化。

用户可以让应用跟随设备语言，也可以单独为它选语言。这两种需求优先使用[系统提供的单应用设置](#testing)。如果阅读器要在保留当前页面、输入内容和滚动位置的同时切换译文，可以让[业务代码切换资源包](#manager)。后者只影响主动重新取值的内容。

| 需要修改的内容 | 示例中的资源 | 检查位置 |
| --- | --- | --- |
| 主屏幕图标下的名称 | `InfoPlist.strings` | [显示名称](#display-name) |
| 代码里的按钮标题 | `Localizable.xcstrings` 或 `Localizable.strings` | [默认字符串表](#strings) |
| 独立功能的文案 | `VVS.strings` 或 `VVS.xcstrings` | [自定义表](#teams) |
| 随语言变化的界面图片 | 图片资源集或各语言目录下的 `icon.png` | [图片本地化](#images) |
| 用户偏好与实际匹配结果 | `NSLocale` 和 `NSBundle` | [查看与切换语言](#testing) |
| 直接写在界面文件里的文字 | `Base.lproj` 下的布局和各语言的翻译 | [Storyboard 和 XIB](#interface-builder) |
| 应用内即时切换的文案 | `JobsLanguageKey`、`JobsLanguageManager` 和切换通知 | [业务语言选择](#manager) |

### 1.1、<span id="project-languages">在工程中添加语言</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先在 [**Xcode**](https://developer.apple.com/xcode) 的工程导航器中选中工程，再选 `PROJECT → Info → Localizations`。点 `+` 添加法语，核对待翻译的资源、参考语言和文件类型，再点 `Finish`。同样加入简体中文、繁体中文和韩语。已有语言无需反复添加，**新建的文件仍须确认是否参加本地化并属于正确的 Target**。[Apple 的工程配置说明](https://developer.apple.com/documentation/xcode/adding-support-for-languages-and-regions)列出了资源选择规则。

![工程的语言配置入口](./assets/01-工程的语言配置入口.png)

示例工程以英语为开发语言，支持 `en`、`fr`、`zh-Hans`、`zh-Hant`、`ko`。其中 `Hans` 和 `Hant` 区分简体、繁体两种书写系统。沿用 [**Xcode**](https://developer.apple.com/xcode) 生成的标识和大小写，目录后缀 `.lproj` 的首字母是小写的 `l`。

旧截图里的 `Use Base Internationalization` 适合让 Storyboard 和 XIB 共用一套布局。`Base` 存放基础资源，开发语言由工程决定。图中的英语只代表这个示例。没有对应选项时，先检查工程现有的本地化设置。

<details>
<summary>查看旧版工具添加语言的三张图</summary>

![从语言列表选择法语](./assets/02-从语言列表选择法语.png)

![选择基础界面及译文文件类型](./assets/03-选择基础界面及译文文件类型.png)

![五种语言与开发语言](./assets/04-五种语言与开发语言.png)

</details>

<details>
<summary>对照 Jobs 工程的 Base 设置、语言列表与资源选择</summary>

![勾选 Use Base Internationalization](./assets/image-20240701112537304.png)

![不勾选 Base 时的工程设置](./assets/image-20240701112613068.png)

![英语、简体中文、菲律宾语及其地区版本](./assets/image-20240701114202890.png)

![核对待本地化的资源后再完成](./assets/image-20240701112459992.png)

</details>

Jobs 工程截图里 `Filipino` 和 `Filipino (Philippines)` 各占一行，右侧均为 `0 Files Localized`。这两行说明工程已经登记语言，还要为实际文件勾选语言、添加译文并检查构建产物。下文的五语示例用于对照界面效果，[应用内切换示例](#manager)另用简繁中文、英语和菲律宾语说明偏好与回退。

### 1.2、<span id="language-tags">语言、书写系统与地区代码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

语言标签可以同时包含语言、书写系统和地区。例如 `zh-Hant-HK` 中，`zh` 表示中文，`Hant` 指繁体字，`HK` 指香港。语言子标签常来自 ISO 639，书写系统用 ISO 15924，表中两字母地区代码来自 ISO 3166-1。按 [BCP 47](https://www.rfc-editor.org/rfc/rfc5646) 比较标签时不区分大小写，工程路径和资源名仍按工具生成的实际拼写保存。

| 语言 | 常用标识 |
| --- | --- |
| 英语 | `en` 通用，`en-US` 美国，`en-GB` 英国，`en-AU` 澳大利亚，`en-CA` 加拿大，`en-NZ` 新西兰，`en-IE` 爱尔兰 |
| 其他英语地区变体 | `en-ZA` 南非，`en-IN` 印度，`en-SG` 新加坡，`en-PH` 菲律宾，`en-NG` 尼日利亚，`en-ZW` 津巴布韦 |
| 中文 | `zh` 通用，`zh-Hans` 简体，`zh-Hant` 繁体。`zh-CN`、`zh-SG` 通常用简体，`zh-TW`、`zh-HK`、`zh-MO` 通常用繁体。要明确字形，写出脚本子标签 |
| 菲律宾语和他加禄语 | `fil` 或 `fil-PH` 表示菲律宾语（Filipino），`tl` 或 `tl-PH` 表示他加禄语（Tagalog）。选项名称、译文和目录应指向同一种语言 |
| 菲律宾的其他语言 | `ceb` 宿务语，`ilo` 伊洛卡诺语，`bik` 比科尔语，`war` 瓦瑞语，`hil` 希利盖农语。它们各有语言标识，可以直接用作首个子标签 |

标签可查 [**IANA** 语言子标签注册表](https://www.iana.org/assignments/language-subtag-registry/language-subtag-registry)。标签合法、开发工具提供该选项、应用已打包对应资源是三件事，最终要以应用包和[运行时的匹配结果](#testing)为准。

## 二、<span id="display-name">为主屏幕配置五种应用名称</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

同一款应用可以按语言显示不同的名字，例如「微信」与「WeChat」。先在应用 Target 的 `Info` 设置或工程维护的 `Info.plist` 中检查 [`CFBundleDisplayName`](https://developer.apple.com/library/archive/qa/qa1823/)。这个键指定图标下的名称。先提供一个可用的默认值，系统找不到该键的本地化值时，会[读取属性列表中的值](https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/AboutInformationPropertyListFiles.html)。

### 2.1、<span id="info-plist">核对属性列表与开发语言</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

系统读取构建产物里的 `Info.plist`。维护源文件时，检查各 Target 和构建配置的 [`INFOPLIST_FILE` 与 `GENERATE_INFOPLIST_FILE`](https://developer.apple.com/documentation/xcode/build-settings-reference)。前者指向工程相对路径，后者允许构建系统从设置生成或合并属性。源文件可以放在其他目录，也可以由工具生成。原工程曾在编辑配置后丢失 XML 注释，动手前留存原文件，按差异恢复说明，避免用旧备份覆盖刚更新的键。

- `CFBundleDevelopmentRegion` 指定开发语言。采用 Base 时让它与基础布局中的文案语言一致。
- [`CFBundleLocalizations`](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundlelocalizations) 用于声明应用手动管理的本地化。已经有常规 `.lproj` 资源的项目通常无需再抄一份语言列表。
- 旧资料把 `LSHasLocalizedDisplayName` 列为开启显示名称本地化的步骤。配置本例时，直接提供 `CFBundleDisplayName` 和对应译文即可。

<details>
<summary>核对 Jobs 工程里的源文件位置与旧版显示名称开关</summary>

![工程分组与磁盘路径中的 Info.plist](./assets/image-20240706113027884.png)

![旧版 Application has localized display name 选项](./assets/image-20240701133957265.png)

</details>

<details>
<summary>仅在自行管理本地化时参考这段属性列表</summary>

假设应用手动提供英语、简体中文和菲律宾地区的菲律宾语，开发语言为英语。下列片段位于 `Info.plist` 的顶层 `dict` 内，已有键直接检查原值。

```xml
<key>CFBundleLocalizations</key>
<array>
    <string>en</string>
    <string>zh-Hans</string>
    <string>fil-PH</string>
</array>
<key>CFBundleDevelopmentRegion</key>
<string>en</string>
```

</details>

### 2.2、<span id="创建StringsFile">建立 `InfoPlist.strings`</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 先检查工程中有无同名资源。采用传统字符串文件时，按 `⌘N`，搜索 `Strings File`，旧版模板路径是 `iOS → Resource → Strings File`。保存为 `InfoPlist.strings`，若扩展名由工具自动补齐，只输入 `InfoPlist`。注意文件名与 `Info.plist` 的区别。
- <span id="Localize">选中文件</span>，在右侧 `File Inspector → Localization` 点 `Localize…`，选择原文件所用语言。本例选 `English`。若只有基础资源和开发语言可选，先回到[工程的语言清单](#languages)。
- <span id="在xcode右侧选项卡进行点选">勾选目标语言</span>，本例选择 `French`、`Chinese (Simplified)`、`Chinese (Traditional)`、`Korean`。展开工程导航器中的分组，应能看见五份同名文件。每种语言的文件在自己的 `.lproj` 目录里。

<details>
<summary>查看创建文件、选择初始语言和展开语言分组的九张图</summary>

![新建应用名称字符串文件](./assets/05-新建应用名称字符串文件.png)

![保存为InfoPlist并选择应用目标](./assets/06-保存为InfoPlist并选择应用目标.png)

![在工程中找到InfoPlist.strings](./assets/07-在工程中找到InfoPlist.strings.png)

![从文件检查器开始本地化](./assets/08-从文件检查器开始本地化.png)

![展开初始语言列表](./assets/09-展开初始语言列表.png)

![选择英语并确认](./assets/10-选择英语并确认.png)

![检查英语版本](./assets/11-检查英语版本.png)

![添加其余四种语言](./assets/12-添加其余四种语言.png)

![展开应用名称的五个版本](./assets/13-展开应用名称的五个版本.png)

</details>

同一文件已经本地化时，检查器通常直接显示语言复选框。若要移除某个版本，先确认保留哪些译文，再取消对应勾选并检查 `Remove` 对话框。仅移除工程引用时保留磁盘文件。如果之前手动删除了 `.lproj`，还要清理指向不存在文件的引用，核实没有连带删除同目录里的其他表或图片。

<details>
<summary>从工程引用定位到实际文件，核对已勾选的语言及移除选项</summary>

![在资源模板中新建字符串文件](./assets/image-20240701124321212.png)

![把文件命名为 InfoPlist.strings](./assets/image-20240701124832755.png)

![展开初始语言选项](./assets/image-20240701125902632.png)

![选择英语后开始本地化](./assets/image-20240701125953191.png)

![在磁盘上查看 en.lproj 目录](./assets/image-20240701132729019.png)

![对照工程中已本地化的文件数](./assets/image-20240701130958012.png)

![展开文件组并检查各个语言版本](./assets/image-20240701133346486.png)

![移除英语地区版本前检查磁盘删除选项](./assets/image-20240701141622517.png)

</details>

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">2.3、填写名称并核对主屏幕 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 每一行都写在对应目录的 `InfoPlist.strings` 中。旧截图把简单键名写成了裸标识符，下面统一给键和值加双引号，并保留行尾分号。

| 语言目录 | 原例的应用名称 |
| --- | --- |
| `en.lproj` | `"CFBundleDisplayName" = "Localizable App Name";` |
| `fr.lproj` | `"CFBundleDisplayName" = "Le nom de la localisation de l'App";` |
| `zh-Hans.lproj` | `"CFBundleDisplayName" = "国际化App名称";` |
| `zh-Hant.lproj` | `"CFBundleDisplayName" = "國際化App名稱";` |
| `ko.lproj` | `"CFBundleDisplayName" = "현지화 앱 명칭";` |

安装到模拟器后，切换设备语言，再回主屏幕核对图标下的文字。只覆盖应用进程的启动语言，无法检验系统主屏幕的效果。原例里一些长名称已被截断，发布前应换成简短的产品名。**原文简体中文配置写的是「国际化App名称」，主屏幕截图却显示「本地化App…」**，两张图的文案不一致。复现时以当前构建的资源为准。

<details>
<summary>逐项对照五份配置和五张主屏幕截图</summary>

| 语言 | 配置 | 主屏幕 |
| --- | --- | --- |
| 英语 | ![应用名称英语配置](./assets/14-应用名称英语配置.png) | ![英语主屏幕](./assets/19-英语主屏幕.png) |
| 法语 | ![应用名称法语配置](./assets/15-应用名称法语配置.png) | ![法语主屏幕](./assets/22-法语主屏幕.png) |
| 简体中文 | ![应用名称简体中文配置](./assets/16-应用名称简体中文配置.png) | ![简体中文主屏幕](./assets/20-简体中文主屏幕.png) |
| 繁体中文 | ![应用名称繁体中文配置](./assets/17-应用名称繁体中文配置.png) | ![繁体中文主屏幕](./assets/21-繁体中文主屏幕.png) |
| 韩语 | ![应用名称韩语配置](./assets/18-应用名称韩语配置.png) | ![韩语主屏幕](./assets/23-韩语主屏幕.png) |

旧版截图中的 `Application has localized display name` 开关见[属性列表说明](#info-plist)。

![旧版应用名称本地化开关](./assets/24-旧版应用名称本地化开关.png)

</details>

## 三、<span id="strings">让同一个按钮显示不同语言</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-10" data-jobs-toc="v2">3.1、为新工程创建字符串目录 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

使用 [**Xcode**](https://developer.apple.com/xcode) 15 或更高版本时，可先创建 [String Catalog](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)。在新建文件面板中选 `String Catalog`，保留默认名 `Localizable.xcstrings`，确认目标成员，写好下方的本地化调用后执行 `Product → Build`。打开目录，检查是否提取到 `click`，再逐种语言填写译文。

同一 Target 中，每张表保留一套维护来源。已有 `Localizable.strings` 时可沿用下一节的方式，也可用 [**Xcode**](https://developer.apple.com/xcode) 的迁移功能将这张表转换为字符串目录。迁移后检查各语言译文、注释、格式参数和[复数形式](https://developer.apple.com/documentation/xcode/localizing-strings-that-contain-plurals)，避免两份同名资源输出到同一位置。

### <span id="jobs-toc-heading-11" data-jobs-toc="v2">3.2、沿用传统的 Localizable.strings <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

原例按 `⌘N` 创建 `Strings File` 并命名为 `Localizable.strings`，然后按[应用名称的步骤](#display-name)在文件检查器中先选英语，再勾选其余四种语言。这里的 `Localizable` 是默认表名，指定其他表名的写法见[下一节](#teams)。

在 Jobs 工程中，英语版 `Localizable.strings` 和 `InfoPlist.strings` 同在 `en.lproj`。两者用途不同，分别按[本地化步骤](#Localize)为每种语言添加对应文件。

![英语目录里的默认表和应用名称表](./assets/image-20240701135711515.png)

<details>
<summary>查看默认表的创建与分组。中间五图沿用原文的 InfoPlist 检查器示意图，实际应选中 Localizable.strings</summary>

![新建默认字符串文件](./assets/25-新建默认字符串文件.png)

![保存为Localizable.strings](./assets/26-保存为Localizable.strings.png)

![确认默认表已加入工程](./assets/27-确认默认表已加入工程.png)

![从文件检查器打开本地化面板](./assets/28-从文件检查器打开本地化面板.png)

![选择文件的初始语言](./assets/29-选择文件的初始语言.png)

![确认本地化英语版本](./assets/30-确认本地化英语版本.png)

![核对已选语言](./assets/31-核对已选语言.png)

![勾选需要翻译的语言](./assets/32-勾选需要翻译的语言.png)

![展开默认表的五个版本](./assets/33-展开默认表的五个版本.png)

</details>

五种语言使用同一个键 `click`。原例的法语栏误填了意大利语 `cliccare`，韩语值还带有一个前导空格。下表保留原图信息，并给出更适合触屏按钮的写法。实际功能如果是保存，直接写「保存」比「轻点」更清楚。

| 语言 | 原图中的值 | 可写入各自默认表的示例 |
| --- | --- | --- |
| 英语 | `hit` | `"click" = "Tap";` |
| 法语 | `cliccare` | `"click" = "Touchez ici";` |
| 简体中文 | `点击` | `"click" = "轻点";` |
| 繁体中文 | `點擊` | `"click" = "點一下";` |
| 韩语 | ` 클릭해` | `"click" = "탭하세요";` |

<details>
<summary>查看原例的五份译文和对应运行效果</summary>

| 语言 | 默认表 | 按钮效果 |
| --- | --- | --- |
| 英语 | ![英语按钮译文](./assets/34-英语按钮译文.png) | ![英语按钮效果](./assets/40-英语按钮效果.png) |
| 法语 | ![法语表中的误译](./assets/35-法语表中的误译.png) | ![法语按钮效果](./assets/41-法语按钮效果.png) |
| 简体中文 | ![简体中文按钮译文](./assets/36-简体中文按钮译文.png) | ![简体中文按钮效果](./assets/42-简体中文按钮效果.png) |
| 繁体中文 | ![繁体中文按钮译文](./assets/37-繁体中文按钮译文.png) | ![繁体中文按钮效果](./assets/43-繁体中文按钮效果.png) |
| 韩语 | ![韩语按钮译文](./assets/38-韩语按钮译文.png) | ![韩语按钮效果](./assets/44-韩语按钮效果.png) |

</details>

### <span id="jobs-toc-heading-12" data-jobs-toc="v2">3.3、读取译文与排查缺失的键 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

下面的 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 片段放在控制器的 `viewDidLoad` 中，先连接好按钮 `btn`。用 [**Foundation**](https://developer.apple.com/documentation/foundation) 的 [`NSLocalizedString`](https://developer.apple.com/documentation/foundation/nslocalizedstring) 取文案，再为 [**UIKit**](https://developer.apple.com/documentation/uikit) 按钮的普通状态设置标题。

```objc
NSString *title = NSLocalizedString(@"click", @"示例页中央按钮的标题，提示用户轻点");
[self.btn setTitle:title forState:UIControlStateNormal];
```

![控制器设置按钮标题](./assets/39-控制器设置按钮标题.png)

第一个参数是查找键。自动提取时尽量使用字符串字面量，动态拼出的键需要自行维护。第二个参数给译者解释上下文，原例用 `nil`，也可以传 `@""`，它不参与运行时查找。上面这次调用的取值逻辑等价于下面这段代码，无需自行重定义宏。

```objc
NSString *title = [NSBundle.mainBundle localizedStringForKey:@"click"
                                                      value:@""
                                                      table:nil];
```

`table:nil` 使用默认表。若查不到键，且 `value` 是 `nil` 或空字符串，通常会[返回键本身](<https://developer.apple.com/documentation/foundation/bundle/localizedstring(forkey:value:table:)>)。因此，旧例从英语表删掉 `"click" = "hit";` 后可能直接显示 `click`。如果键是 `checkout.pay_button`，用户看到的也可能是这个内部标识。开发语言同样应有可读文案。

## 四、<span id="teams">多人协作时按功能拆分字符串表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

多个功能组同时编辑一份大表容易产生冲突。可以让公共文案留在默认表，另为独立模块建立 `VVS.strings`，按相同方法添加五种语言。以简体中文为例，在 `zh-Hans.lproj/VVS.strings` 写入下面的条目。

```text
"click" = "戳我";
```

调用 [`NSLocalizedStringFromTable`](https://developer.apple.com/documentation/foundation/nslocalizedstringfromtable) 时依次传入键、**不带扩展名的表名**和翻译注释。下例假设已有继承自 `UIViewController` 的 `ViewController`，并在界面文件里连好了 `btn`。

```objc
//
//  ViewController.m
//  LocalizableInfoPlist
//
//  Created by Jobs on 2026年12月28日，星期一.
//

#import "ViewController.h"

@interface ViewController ()

@property (weak, nonatomic) IBOutlet UIButton *btn;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    NSString *title = NSLocalizedStringFromTable(@"click", @"VVS", @"模块示例页的按钮标题");
    [self.btn setTitle:title forState:UIControlStateNormal];
}

@end
```

| 简体中文的 VVS 表 | 运行结果 |
| --- | --- |
| ![VVS表中的简体中文条目](./assets/48-VVS表中的简体中文条目.png) | ![读取VVS表的按钮效果](./assets/49-读取VVS表的按钮效果.png) |

同一个键在原默认表里显示「点击」，在 `VVS` 表里显示「戳我」。这两个宏都从应用主 Bundle 查找。若翻译随组件放进独立资源包，用 `NSLocalizedStringFromTableInBundle` 指定实际资源包，并核对打包结果。多人交付给译者时，也可以[导出本地化目录](https://developer.apple.com/documentation/xcode/exporting-localizations/)，连同注释和界面截图一起交付。

### 4.1、<span id="bundle-tables">指定资源包和缺省值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

Jobs 旧工程在 `NSObject (Extras)` 中提供了四个查表入口。下面保留这些方法的实现片段。只传键，或仅加表名，都使用主包。要让组件或应用内切换生效，调用带 `inBundle:` 的方法，并传入实际的资源包。

```objc
/// App 国际化相关系统宏二次封装 + 设置缺省值
+(NSString *_Nullable)localStringWithKey:(nonnull NSString *)key{
    return NSLocalizedString(key, nil);
}

+(NSString *_Nullable)localizedString:(nonnull NSString *)key
                            fromTable:(nullable NSString *)tableName{
    return NSLocalizedStringFromTable(key,
                                      tableName,
                                      nil);
}

+(NSString *_Nullable)localizedString:(nonnull NSString *)key
                            fromTable:(nullable NSString *)tableName
                             inBundle:(nullable NSBundle *)bundle{
    return NSLocalizedStringFromTableInBundle(key,
                                              tableName,
                                              bundle ?: NSBundle.mainBundle,
                                              nil);
}

+(NSString *_Nullable)localizedString:(nonnull NSString *)key
                            fromTable:(nullable NSString *)tableName
                             inBundle:(nullable NSBundle *)bundle
                         defaultValue:(nullable NSString *)defaultValue{
    return NSLocalizedStringWithDefaultValue(key,
                                             tableName,
                                             bundle ?: NSBundle.mainBundle,
                                             defaultValue,
                                             nil);
}
```

例如，设置页可以显式给出缺失译文的文案。`Settings` 指 `Settings.strings` 或对应字符串目录，`Save` 是找不到键时显示的文字。调用方若未引入上述分类，可以直接用系统宏。

```objc
NSString *saveTitle = NSLocalizedStringWithDefaultValue(@"settings.save",
                                                       @"Settings",
                                                       NSBundle.mainBundle,
                                                       @"Save",
                                                       @"提交设置变更的按钮");
```

## 五、<span id="images">为同一张界面图片提供不同版本</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

原例的 `icon.png` 是显示在 `UIImageView` 里的普通图片。若图片只有文字不同，优先用可翻译的标签叠加在通用背景上，方便调整文字大小。确实需要换图时，先决定由谁选择图片。

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">5.1、用字符串表指定不同的图片名 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

若工程已经有 `icon_en` 和 `icon_zh` 两张不同名称的图片，可以在英语默认表中写 `"icon" = "icon_en";`，简体中文默认表中写 `"icon" = "icon_zh";`。其他语言也要给出可用的资源名。这里的值必须与打包的图片名一致，交给译者前标明这是资源标识符。

```objc
NSString *imageName = NSLocalizedString(@"icon", @"示例插图的资源名");
UIImage *image = [UIImage imageNamed:imageName];
self.imageView.image = image;
```

### <span id="jobs-toc-heading-17" data-jobs-toc="v2">5.2、用同一个名字加载本地化资源 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在 [资产目录](https://developer.apple.com/documentation/xcode/localizing-assets-in-a-catalog) 中选中名为 `icon` 的 Image Set，在 `Attributes Inspector → Localization` 点 `Localize`，选择语言，再把图片拖入对应位置。代码始终读取 `icon`。

原例使用独立 PNG 文件。选中 `icon.png`，在 `File Inspector` 点 `Localize…`，先选英语。通过 `Show in Finder` 核对 `en.lproj/icon.png`。再把中文版图片放到 `zh-Hans.lproj/icon.png`，在 [**Xcode**](https://developer.apple.com/xcode) 中把它加入同一个本地化分组。展开后确认出现两种语言，并且都属于应用 Target。法语、繁体中文和韩语按需重复这一步。

<details>
<summary>查看从一张图片到中英两种资源的七张图</summary>

![为图片启用英语本地化](./assets/50-为图片启用英语本地化.png)

![英语目录中的原图](./assets/51-英语目录中的原图.png)

![添加中文图片前的目录](./assets/52-添加中文图片前的目录.png)

![简体中文目录中的同名图片](./assets/53-简体中文目录中的同名图片.png)

![将中文版图片加入工程](./assets/54-将中文版图片加入工程.png)

![查看图片分组](./assets/55-查看图片分组.png)

![展开两个语言版本](./assets/56-展开两个语言版本.png)

</details>

在控制器中连接 `imageView`，直接用固定名称取图。原文在这里沿用了上一种方式的字符串查表，若表里已经把 `icon` 映射成别的名字，就会查找另一份资源。两种方式择一即可。

```objc
//
//  ViewController.m
//  LocalizableInfoPlist
//
//  Created by Jobs on 2026年12月28日，星期一.
//

#import "ViewController.h"

@interface ViewController ()

@property (weak, nonatomic) IBOutlet UIImageView *imageView;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.imageView.image = [UIImage imageNamed:@"icon"];
}

@end
```

| 英语环境下的图片 | 简体中文环境下的图片 |
| --- | --- |
| ![英语图片效果](./assets/57-英语图片效果.png) | ![简体中文图片效果](./assets/58-简体中文图片效果.png) |

## 六、<span id="testing">查看语言偏好与切换测试环境</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-19" data-jobs-toc="v2">6.1、区分用户偏好、应用支持范围和匹配结果 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

用户首选法语，应用只支持英语和简体中文，系统会继续检查可用的语言偏好。若用户第二语言是简体中文，应用就可能显示中文。没有合适匹配时，再回退到开发语言。地区变体也可能匹配到基础语言，例如 `en-GB` 可匹配 `en`。详见 [Apple 的语言选择规则](https://developer.apple.com/library/archive/qa/qa1828/_index.html)。

```objc
NSBundle *bundle = NSBundle.mainBundle;
NSLog(@"语言偏好顺序：%@", NSLocale.preferredLanguages);
NSLog(@"主包提供的本地化：%@", bundle.localizations);
NSLog(@"主包优先采用的本地化：%@", bundle.preferredLocalizations.firstObject);
NSLog(@"开发语言：%@", bundle.developmentLocalization);
```

主包匹配到简体中文，不代表每张表里的每个键都已有译文。若某个模块单独显示英文，在它实际使用的 Bundle 上检查 `preferredLocalizations`，再查具体资源、表名和键。

### <span id="jobs-toc-heading-20" data-jobs-toc="v2">6.2、只切换应用，或切换整台设备 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- **调试应用内文字和图片**时，按 [运行方案测试指南](https://developer.apple.com/documentation/xcode/testing-localizations-when-running-your-app)打开 `Product → Scheme → Edit Scheme… → Run → Options`，分别选 `App Language` 和 `App Region`，重新运行。语言决定文案，地区影响日期、数字等格式。测完恢复 `System Language` 和 `System Region`。
- **让用户单独设置应用语言**时，iOS 13 起，多语言用户可在系统设置的应用详情页选择该应用支持的语言。返回应用时可能重新启动，重要输入应先保存。[Apple 的单应用语言演示](https://developer.apple.com/videos/play/wwdc2019/403/)说明了设置入口与重启行为。
- **检查主屏幕名称和系统界面**时，在模拟器或测试机的「设置 → 通用 → 语言与地区」中修改首选语言。这个操作会影响整台设备。

<details>
<summary>查看旧版 Scheme 的启动参数和运行效果</summary>

旧版示例在 `Edit Scheme… → Run → Arguments → Arguments Passed On Launch` 中添加了 `-AppleLanguages (zh-Hans)`。它在启动时为当前进程提供语言参数，因此韩语模拟器中也能看到「点击」。若改用上面的 `Options` 测试，先取消这项旧参数，避免两种设置互相干扰。

![打开运行方案](./assets/45-打开运行方案.png)

![添加简体中文启动参数](./assets/46-添加简体中文启动参数.png)

![韩语系统运行简体中文应用](./assets/47-韩语系统运行简体中文应用.png)

</details>

### <span id="jobs-toc-heading-21" data-jobs-toc="v2">6.3、旧代码为什么能打印新值 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

原例在 `viewDidLoad` 中从 `NSUserDefaults` 读取 `AppleLanguages`，打印数组首项，再写入只含 `en` 的数组并重新读取。下面保留这段实验的关键操作，写入语句已注释，避免复制后更改偏好。

```objc
NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
NSArray<NSString *> *before = [defaults stringArrayForKey:@"AppleLanguages"];
NSLog(@"写入前的偏好首项：%@", before.firstObject);

// 旧实验曾执行此行。不要用它实现应用语言切换。
// [defaults setObject:@[@"en"] forKey:@"AppleLanguages"];

NSArray<NSString *> *after = [defaults stringArrayForKey:@"AppleLanguages"];
NSLog(@"写入后的偏好首项：%@", after.firstObject);
```

| 原例首次读取 | 原例实际写入后再次读取 |
| --- | --- |
| ![读取语言偏好的旧日志](./assets/59-读取语言偏好的旧日志.png) | ![写入前后的偏好值对照](./assets/60-写入前后的偏好值对照.png) |

日志从 `zh-Hans` 变为 `en` 只能证明读到的偏好值发生了变化。它无法证明模拟器系统语言、资源包的选择或已创建的按钮都变成了英语。**不要把这个数组当作支持的语言清单，也不要在业务代码里写入它来切换语言。** 调试用运行方案，用户选择用系统提供的单应用语言设置。

## 七、<span id="interface-builder">补充 Storyboard 和 XIB 的本地化</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

使用[基础布局和按语言拆分的字符串文件](https://developer.apple.com/documentation/xcode/adding-support-for-languages-and-regions)时，可以参考[传统字符串文件维护指南](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPInternational/MaintaingYourOwnStringsFiles/MaintaingYourOwnStringsFiles.html)核对界面翻译。

沿用传统文件时，可保留一份 `Base.lproj/Main.storyboard` 和一份 `Base.lproj/ProfileView.xib`。在文件检查器中确认使用 Base，再为简体中文等目标语言选择 `Localizable Strings`。在本例中，[**Xcode**](https://developer.apple.com/xcode) 会生成 `zh-Hans.lproj/Main.strings` 和 `zh-Hans.lproj/ProfileView.strings`，分别归到对应的界面文件下。

假设生成的标签条目如下，保留左侧的对象标识和属性名，只翻译右侧的值。每个工程的对象标识不同，请以实际生成的键为准。

```text
/* 原文为 Home，控件为首页标题标签。 */
"abc-12-XYZ.text" = "主页";
```

更换或重建控件后，对象标识可能变化。重新导出本地化内容，比较新增和失效的键，再合并翻译。若界面加载后又在 `viewDidLoad` 中给控件赋值，最后一次赋值决定屏幕上的文案。检查这条赋值也使用了正确的字符串表。

## 八、<span id="manager">用 JobsLanguageManager 即时切换业务文案</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**先确定切换范围。** 下面的实现只选择业务查表所用的 Bundle。图标名称、系统弹窗、已加载的 Storyboard 和直接使用 `NSLocalizedString` 的代码仍按各自原有机制取值。要让整款应用统一采用一种语言，优先使用[系统设置](#testing)。

| 要问的问题 | 读取位置 | 结果示例 |
| --- | --- | --- |
| 用户按什么顺序偏好语言 | `NSLocale.preferredLanguages` | `fr-CA`、`zh-Hans`、`en` |
| 应用提供哪些本地化 | `NSBundle.mainBundle.localizations` | `zh-Hans`、`en`，以及可能出现的 `Base` |
| 系统为主包选中了什么 | `NSBundle.mainBundle.preferredLocalizations.firstObject` | `zh-Hans` |
| 用户在业务设置里点了什么 | `JobsLanguageManager.language` | `AppLanguageEnglish`，本例存整数 `3` |
| 下次业务查表用哪个包 | `JobsLanguageManager.bundle` | 选英语时用 `en.lproj`，跟随系统时用主包 |

`JobsLanguageKey` 是应用自己的偏好键。旧版 `JobsGetUserDefaultIntegerForKey` 和 `JobsSetUserDefaultKeyWithInteger` 读写的都是**整数**。`AppleLanguages` 才是[旧实验](#testing)读取的偏好数组。把 `NSLocale.preferredLanguages.firstObject` 直接拼成路径，可能错过基础语言、用户第二选择或应用单独设定的语言。因此跟随系统时将选择交给主包。

### 8.1、<span id="manager-header">声明选项和查询方法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下面用独立示例保留原有类方法和 `JobsLanguageKey`，把 `MacroDef_UserDefault.h` 里的读写操作展开为系统 API，便于在空工程复现。旧枚举 `AppLanguageTagalog` 的值为 `4`，实际查找 `fil` 或 `fil-PH`。本例让值 `4` 继续对应原资源，改名为 `AppLanguageFilipino`，原工程接入时同步修改枚举声明和调用处。若确实提供他加禄语，另外分配新值、添加 `tl` 译文并更新选项。持久化过的枚举值不能随列表排序而变化。

`JobsLanguageManager.h`

```objc
//
//  JobsLanguageManager.h
//  JobsOCBaseConfigDemo
//
//  Created by Jobs on 2024年7月5日，星期五.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#ifndef APP_LANGUAGE_ENUM_DEFINED
#define APP_LANGUAGE_ENUM_DEFINED
typedef NS_ENUM(NSInteger, AppLanguage) {
    AppLanguageBySys = 0,
    AppLanguageChineseSimplified = 1,
    AppLanguageChineseTraditional = 2,
    AppLanguageEnglish = 3,
    AppLanguageFilipino = 4
};
#endif

FOUNDATION_EXPORT NSString *const JobsLanguageKey;
FOUNDATION_EXPORT NSNotificationName const JobsLanguageSwitchNotification;

@interface JobsLanguageManager : NSObject

@property (class, nonatomic, assign) AppLanguage language;

+ (NSBundle *)bundle;
+ (nullable NSString *)languageCodeForAppLanguage:(AppLanguage)language;
+ (NSString *)localStringWithKey:(NSString *)key;

@end

NS_ASSUME_NONNULL_END
```

### 8.2、<span id="manager-implementation">恢复偏好、选包并发送通知</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

示例在主线程切换语言。每次读取时直接查询偏好，首次未设置时取 `0`。旧版在 `+initialize` 里用 `dispatch_once` 读取偏好再调用 setter，若 setter 同时发通知，会把启动恢复也当作一次用户选择。这里把读取和变更分开。常量在头文件声明，仅在实现文件定义一次，写入后[无需调用 `synchronize`](<https://developer.apple.com/documentation/foundation/userdefaults/synchronize()>)。

`JobsLanguageManager.m`

```objc
//
//  JobsLanguageManager.m
//  JobsOCBaseConfigDemo
//
//  Created by Jobs on 2024年7月5日，星期五.
//

#import "JobsLanguageManager.h"

NSString *const JobsLanguageKey = @"JobsLanguageKey";
NSNotificationName const JobsLanguageSwitchNotification = @"JobsLanguageSwitchNotification";

@implementation JobsLanguageManager

+ (AppLanguage)language {
    NSInteger raw = [NSUserDefaults.standardUserDefaults integerForKey:JobsLanguageKey];
    if (raw < AppLanguageBySys || raw > AppLanguageFilipino) {
        return AppLanguageBySys;
    };return (AppLanguage)raw;
}

+ (void)setLanguage:(AppLanguage)language {
    if (language < AppLanguageBySys || language > AppLanguageFilipino || language == self.language) {
        return;
    }
    [NSUserDefaults.standardUserDefaults setInteger:language forKey:JobsLanguageKey];
    [NSNotificationCenter.defaultCenter postNotificationName:JobsLanguageSwitchNotification
                                                     object:@(language)];
}

+ (nullable NSString *)languageCodeForAppLanguage:(AppLanguage)language {
    switch (language) {
        /// 由主包处理完整的系统匹配
        case AppLanguageBySys:
            return nil;
        /// 简体中文
        case AppLanguageChineseSimplified:
            return @"zh-Hans";
        /// 繁体中文
        case AppLanguageChineseTraditional:
            return @"zh-Hant";
        /// 通用英语
        case AppLanguageEnglish:
            return @"en";
        /// 本例先找通用菲律宾语，再找地区版本
        case AppLanguageFilipino:
            return [NSBundle.mainBundle pathForResource:@"fil" ofType:@"lproj"] ? @"fil" : @"fil-PH";
        /// 未识别的旧值按跟随系统处理
        default:
            return nil;
    }
}

+ (NSBundle *)bundle {
    NSBundle *main = NSBundle.mainBundle;
    NSString *code = [self languageCodeForAppLanguage:self.language];
    if (!code.length) {
        return main;
    }
    NSString *path = [main pathForResource:code ofType:@"lproj"];
    NSBundle *selected = path ? [NSBundle bundleWithPath:path] : nil;
    return selected ?: main;
}

+ (NSString *)localStringWithKey:(NSString *)key {
    return [self.bundle localizedStringForKey:key value:nil table:nil];
}

@end
```

**目录缺失和条目缺失分开处理。** 本例手动选择的 `.lproj` 找不到时退回主包，保留原偏好。目录存在但缺键时，默认显示键本身。正式界面应仅展示已打包、译文完整的选项，对内部标识使用[明确的缺省文案](#bundle-tables)。资源位于独立组件包时，应从实际拥有该资源的包出发查找。

### 8.3、<span id="manager-notification">让现有页面响应语言变化</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把 `MacroDef_String.h` 中的 `JobsInternationalization` 作为统一入口，先导入 `JobsLanguageManager.h`。它是内联函数，传入的键需要自行在字符串表或目录中维护。

```objc
#pragma mark —— 国际化
static inline NSString *_Nonnull JobsInternationalization(NSString *_Nonnull text) {
    return [JobsLanguageManager localStringWithKey:text];
}
```

设置页面从选中行的模型取枚举，其他页面监听 `JobsLanguageSwitchNotification`。下面是控制器中的方法片段，假设 `self.dataMutArr` 持有带 `appLanguage` 的模型，`applyLocalizedContent` 在主线程执行。

```objc
- (void)viewDidLoad {
    [super viewDidLoad];
    [NSNotificationCenter.defaultCenter addObserver:self
                                          selector:@selector(languageDidChange:)
                                              name:JobsLanguageSwitchNotification
                                            object:nil];
    [self applyLocalizedContent];
}

- (void)tableView:(UITableView *)tableView
didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    JobsLanguageManager.language = self.dataMutArr[indexPath.row].appLanguage;
}

- (void)languageDidChange:(NSNotification *)notification {
    [self applyLocalizedContent];
}

- (void)applyLocalizedContent {
    NSString *title = JobsInternationalization(@"App国际化之应用内部切换语言");
    self.navigationItem.title = title;
    self.tabBarItem.title = title;
    [self.tableView reloadData];
}
```

- 配置每一行时，根据模型的 `appLanguage == JobsLanguageManager.language` 决定 `UITableViewCellAccessoryCheckmark` 或 `UITableViewCellAccessoryNone`。只遍历 `visibleCells` 会遗漏稍后复用的行。
- 数据源优先保存键，在配置单元格时调用 `JobsInternationalization`。若已经缓存译文，先按原模型重建显示字段，再刷新列表、各页签标题、占位符和无障碍名称。保留输入、滚动位置及选中状态，纯文案切换无需重新请求网络。
- 旧工程的 `setAppLanguageAtAppLanguage:` 负责设置偏好并发通知，`changeTabBarItemTitle:` 更新页签。接入这里的 setter 时只能由一处发通知。若保留 `JobsAddNotification` 与 `selectorBlocks`，沿用 `@jobs_weakify`、`@jobs_strongify` 管理捕获，并按封装约定解除订阅。收到的 `NSNumber` 要读 `integerValue`，`boolValue` 会把所有非零语言合并为真。
- 对[字符串映射的图片](#images)，把 `NSLocalizedString(@"icon", ...)` 换为 `JobsInternationalization(@"icon")`，再以新资源名取图。系统按同名图片自动选语言时不会读取 `JobsLanguageKey`。

<details>
<summary>在已有 Jobs 通知封装中接收枚举值</summary>

已有 `JobsAddNotification`、`selectorBlocks` 和弱引用宏时，可以用这段替代上面的系统注册语句。两种方式选一种。

```objc
@jobs_weakify(self)
JobsAddNotification(self,
                    selectorBlocks(^id _Nullable(id _Nullable weakSelf, id _Nullable arg) {
    @jobs_strongify(self)
    NSNotification *notification = (NSNotification *)arg;
    if ([notification.object isKindOfClass:NSNumber.class]) {
        NSNumber *language = notification.object;
        NSLog(@"语言枚举 = %ld", (long)language.integerValue);
        [self applyLocalizedContent];
    };return nil;
}, nil, self), JobsLanguageSwitchNotification, nil);
```

</details>

### 8.4、<span id="manager-strings">为切换页填写字符串表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

旧例用中文作键。缺译时原文看起来仍然正确，容易漏测，建议显式填写简体中文表。下面四组使用同一套键。保留「他加禄语」供确实提供 `tl` 的工程使用，当前示例的值 `4` 显示「菲律宾语」。

`zh-Hans.lproj/Localizable.strings`

```text
"App国际化之应用内部切换语言" = "应用内切换语言";
"跟随系统" = "跟随系统";
"中文" = "中文";
"英文" = "英文";
"他加禄语" = "他加禄语";
"菲律宾语" = "菲律宾语";
```

`en.lproj/Localizable.strings`

```text
"App国际化之应用内部切换语言" = "App language switch";
"跟随系统" = "Follow System";
"中文" = "Chinese";
"英文" = "English";
"他加禄语" = "Tagalog";
"菲律宾语" = "Filipino";
```

`fil.lproj/Localizable.strings` 或 `fil-PH.lproj/Localizable.strings`

```text
"App国际化之应用内部切换语言" = "Paglipat ng wika ng app";
"跟随系统" = "Sundin ang sistema";
"中文" = "Intsik";
"英文" = "Ingles";
"他加禄语" = "Tagalog";
"菲律宾语" = "Filipino";
```

`zh-Hant.lproj/Localizable.strings`

```text
"App国际化之应用内部切换语言" = "在應用程式內切換語言";
"跟随系统" = "跟隨系統";
"中文" = "中文";
"英文" = "英文";
"他加禄语" = "他加祿語";
"菲律宾语" = "菲律賓語";
```

「中文」是通用文案。选项同时提供简、繁两种文字时，语言选择器分别显示「简体中文」与「繁體中文」等语言自称，避免出现两个同名选项。

## 九、<span id="checks">发布前逐项检查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 先按五种语言逐一核对主屏幕、按钮和配图。再测试应用内手动选择、重启恢复以及切回跟随系统。

| 看到的现象 | 先检查什么 |
| --- | --- |
| 主屏幕名称仍是原文 | 设备语言、应用目标、`InfoPlist.strings` 的键和打包内容 |
| 按钮直接显示 `click` | 该语言的表中是否有这一项，代码取的是默认表还是 `VVS` |
| 只有图片不切换 | 图片资源是否属于目标，按名称映射和按语言分组是否混用了 |
| 一个页面只有部分控件翻译了 | 界面文件中的对象标识、运行时代码覆盖、无障碍标签和占位文字 |
| 法语标题被截断 | 用长译文、窄屏和大号字体检查约束、换行及按钮可读性 |
| 文字正确，但金额或日期格式不符 | 分别核对应用语言、地区以及格式化器的区域设置 |
| 切换后旧页面仍显示上一种语言 | 检查通知是否发出一次、是否重新查表，以及是否还有绕开业务入口的缓存文案 |
| 选中菲律宾语却显示主包语言 | 对照 `fil.lproj`、`fil-PH.lproj` 的实际名称和目标成员，避免误用 `tl` |
| 用户第二语言本可匹配，页面却总是英语 | 跟随系统时检查是否直接使用了偏好首项拼路径 |
| 重启后语言发生变化 | 核对 `JobsLanguageKey` 存储类型、枚举值与资源是否仍匹配 |

## 十、<span id="references">参考资料与截图来源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

资料来源为 [VV木公子](https://www.jianshu.com/u/93131dfba96a)的[《3分钟实现iOS语言本地化/国际化（图文详解）》](https://cloud.tencent.com/developer/article/1143302)，原载于 2016 年 6 月 20 日，腾讯云社区页面标注修改于 2021 年 2 月 19 日。文件名以 `01-` 至 `60-` 开头的 60 张截图来自原教程，展示旧版工具和模拟器。新版操作及勘误见各节正文。文件名以 `image-202407` 开头的 15 张图沿用 Jobs 多语言设置笔记，展示工程配置及文件检查器。

- [**JobsOCBaseConfigDemo**](https://github.com/JobsKits/JobsOCBaseConfigDemo) 提供工程背景。旧笔记所引 `295060456/JobsOCBaseConfigDemo` 的 `MacroDef_String.h` 和 `NSObject+Extras` 路径已失效，相关调用见[内联函数](#manager-notification)和[分类方法](#bundle-tables)。
- [**iOS App内语言切换（国际化）**](https://blog.csdn.net/shanghaibao123/article/details/107323395)
- [**在iOS App内优雅的动态切换语言**](https://www.jianshu.com/p/b4288e5e6e4c)
- [**iOS国际化 （多语言）**](https://juejin.cn/post/6966232778987798558)
- [**Demos-LanguageSettingsDemo**](https://github.com/DarkAngel7/Demos-LanguageSettingsDemo/)
- [**iOS - 多语言本地化**](https://devma.cn/blog/2016/05/27/ios-duo-yu-yan-ben-di-hua/)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
