---
title: "Apple生成*.p12文件"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 600
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、什么是\\.p12文件？ - 二、\\.p12文件的用处 - 三、生成流程 - 1、打开：钥匙串访问 (Keychain Access)🔑 - 2、从证书颁发机构请求证书 - 3、在 Apple Developer 生成 .cer - 4、导入 .cer 并导出私钥 ## 🔥 前言 > 当前总行数：67（有效"
bookCollapseSection: false
---


<iframe
  src="https://dragonir.github.io/3d/#/earth"
  title="Jobs出品，必属精品"
  width="100%"
  height="400"
  style="border:0; display:block;"
  allowfullscreen>
</iframe>

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、什么是\*.p12文件？](#jobs-toc-heading-2)
- [二、\*.p12文件的用处](#jobs-toc-heading-3)
- [三、生成流程](#jobs-toc-heading-4)
  - [1、打开：钥匙串访问 (Keychain Access)🔑](#jobs-toc-heading-5)
  - [2、从证书颁发机构请求证书](#jobs-toc-heading-6)
  - [3、在 Apple Developer 生成 .cer](#jobs-toc-heading-7)
  - [4、导入 .cer 并导出私钥](#jobs-toc-heading-8)

</details>
<!-- jobs-toc:end -->

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：67（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、什么是`*.p12`文件？ <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* `.p12` 文件全称 **PKCS#12 (Personal Information Exchange)**
* 它里面同时打包了：
  - **证书 (.cer)**
  - **私钥 (.key)**
* 并且通常会有一个导出密码保护。

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、`*.p12`文件的用处 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> ⚠️ 注意事项
>
> - `.p12` 一定要安全保存，泄露出去别人就能用它伪造推送或签名。
> - 导出的时候系统会强制你设置一个密码（保护 p12），服务端也需要这个密码才能解密使用。

*  **iOS 推送通知 (APNs)**
  * 如果你做推送服务（比如极光、环信、Firebase、EngageLab、OpenInstall），后台都要上传 `.p12`。
  * 作用：服务器拿 `.p12` 去跟 Apple APNs 建立加密连接，从而能推送消息到用户 iPhone。
* App 签名 / 分发
  * 在一些第三方平台（比如 CI/CD、MDM 管理平台），上传 `.p12` + **Provisioning Profile**，它们就能自动帮你签名 ipa 包。
  * 因为签名需要证书 + 私钥，而 `.p12` 就是打包好的。
* 跨平台证书移交
  * 如果你换了 Mac，没法直接迁移钥匙串，可以直接导出 `.p12`，在新 Mac 上导入，就能继续使用同一个证书和私钥。

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">三、生成流程 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">1、打开：钥匙串访问 (Keychain Access)🔑 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 后期的MacOS将“钥匙串”归为“密码”

* 之前的老版本MacOS系统自带有独立的 `钥匙串访问 (Keychain Access)`应用程序入口，亦可以用命令行方式打开

  ```shell
  open -a "Keychain Access"
  ```

* 目前最新版的MacOS系统进入`钥匙串访问 (Keychain Access)`的方式

  ```shell
  open $SYSTEM_DIR/Library/CoreServices$APPLICATIONS_DIR/
  ```

  ![image-20250908203759555](./assets/image-20250908203759555.png)

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2、从证书颁发机构请求证书 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 输入邮箱、常用名称，选择 “存储到磁盘”，得到 `.certSigningRequest` 文件

<p align="center">
  <img src="./assets/image-20250908204209857.png" alt="图1" width="33%"/>
  <img src="./assets/image-20250908204430358.png" alt="图2" width="33%"/>
  <img src="./assets/image-20250908204740854.png" alt="图2" width="33%"/>
</p>

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">3、在 [**Apple Developer**](https://developer.apple.com/) 生成 `.cer` <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 特殊地区需要打开VPN，苹果官网限制某些地区的IP登录 [**Apple Developer**](https://developer.apple.com/) 

* 进入 **Certificates** → 创建新证书

  <img src="./assets/image-20250908210345356.png" alt="image-20250908210345356" style="zoom:50%;" />

* 根据需求选择

  - **Apple Push Notification service SSL (Sandbox & Production)**（推送）

    <img src="./assets/image-20250908210535170.png" alt="image-20250908210535170" style="zoom:50%;" />

  - **Apple Distribution**（发布 App）

    <img src="./assets/image-20250908210656910.png" alt="image-20250908210656910" style="zoom:50%;" />

  - 其他用途的证书...

* 上传刚才生成的 `*.certSigningRequest`（系统默认生成：`CertificateSigningRequest.certSigningRequest`）

  ![image-1](./assets/image-20250908211018574.png)
  ![image-2](./assets/image-20250908211109221.png)
  ![image-3](./assets/image-20250908211440077.png)


* 下载生成的 `.cer` 文件（`aps.cer`）

  

  ![image-20250908211508056](./assets/image-20250908211508056.png)

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">4、导入 `.cer` 并导出私钥 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 双击 `.cer` 文件导入到 **钥匙串**

  <img src="./assets/image-20250908211800003.png" alt="image-20250908211800003" style="zoom:50%;" />

* 以上三个选项的区别

  * **登录 (Login)**： ✅ 最常用，存放和你当前用户绑定的私钥和证书。如果后面要导出 `.p12` 给服务端用（比如推送证书），必须选这个。
  * **iCloud**：会同步到 iCloud 钥匙串，一般不用来存开发/推送证书。
  * **系统 (System)**：面向整个系统的根证书/受信任 CA，不适合存你的开发/推送证书。

* 钥匙串里找到该证书（通常在 *我的证书* 标签下，会和私钥成对出现）

  ![image-20250908212210020](./assets/image-20250908212210020.png)

  ![image-20250908212254989](./assets/image-20250908212254989.png)

* 右键导出`*.p12`（**此步骤需要输入MacOS电脑的开机密码**）

  ![image-20250908212639049](./assets/image-20250908212639049.png)

  ![image-20250908212704967](./assets/image-20250908212704967.png)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
