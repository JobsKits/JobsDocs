---
title: "配置info.plist"
date: 2026-12-22T14:45:43+08:00
draft: false
weight: 500
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - Open As Source Code，添加以下信息 - 开权限： - 添加外部字体： - 苹果公司iOS 9系统策略更新，限制了http协议的访问，此外应用需要在Info.plist中将要使用的URL Schemes列为白名单，才可正常检查其他应用是否安装。 - 屏幕旋转 - 添加Appicon ## 🔥 "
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
- [Open As Source Code，添加以下信息](#jobs-toc-heading-2)
  - [开权限：](#jobs-toc-heading-3)
  - [添加外部字体：](#jobs-toc-heading-4)
  - [苹果公司iOS 9系统策略更新，限制了http协议的访问，此外应用需要在Info.plist中将要使用的URL Schemes列为白名单，才可正常检查其他应用是否安装。](#jobs-toc-heading-5)
  - [屏幕旋转](#jobs-toc-heading-6)
  - [添加Appicon](#jobs-toc-heading-7)

</details>
<!-- jobs-toc:end -->

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：191（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">Open As Source Code，添加以下信息 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

### <span id="jobs-toc-heading-3" data-jobs-toc="v2">开权限： <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->
*多语言化*

```xml
<key>NSFaceIDUsageDescription</key>
<string>$(NSFaceIDUsageDescription)</string><!-- App需要您的同意，才能访问您的面容识别功能，用于安全验证 -->
<key>NSAppleMusicUsageDescription</key>
<string>$(NSAppleMusicUsageDescription)</string><!-- Add tracks to your music library. -->
<key>NSBluetoothAlwaysUsageDescription</key>
<string>$(NSBluetoothAlwaysUsageDescription)</string><!-- 若不允许，你将无法使用联机服务 -->
<key>NSBluetoothPeripheralUsageDescription</key>
<string>$(NSBluetoothPeripheralUsageDescription)</string><!-- 若不允许，你将无法使用联机服务 -->
<key>NSCalendarsUsageDescription</key>
<string>$(NSCalendarsUsageDescription)</string><!-- 若不允许，你将无法使用添加日历功能 -->
<key>NSCameraUsageDescription</key>
<string>$(NSCameraUsageDescription)</string><!-- 若不允许，你将无法使用拍照功能 -->
<key>NSContactsUsageDescription</key>
<string>$(NSContactsUsageDescription)</string><!-- 通讯录信息仅用于查找联系人，并会得到严格保密 -->
<key>NSHealthShareUsageDescription</key>
<string>$(NSHealthShareUsageDescription)</string><!-- 若不允许，你将无法参与运动排行榜活动 -->
<key>NSHealthUpdateUsageDescription</key>
<string>$(NSHealthUpdateUsageDescription)</string><!-- 若不允许，你将无法参与运动排行榜活动 -->
<key>NSHomeKitUsageDescription</key>
<string>$(NSHomeKitUsageDescription)</string><!-- 若不允许，你将无法使用智能家居服务 -->
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>$(NSLocationAlwaysAndWhenInUseUsageDescription)</string><!-- 我们需要获取你的定位权限以供完成查找附近商户功能 -->
<key>NSLocationAlwaysUsageDescription</key>
<string>$(NSLocationAlwaysUsageDescription)</string><!-- 我们需要您的同意,您的位置信息将用于查看当前位置信息 -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>$(NSLocationWhenInUseUsageDescription)</string><!-- 我们需要获取你的定位权限以供完成查找附近商户功能 -->
<key>NSMicrophoneUsageDescription</key>
<string>$(NSMicrophoneUsageDescription)</string><!-- 我们需要获取你的麦克风权限以供完成语音搜索功能 -->
<key>NSMotionUsageDescription</key>
<string>$(NSMotionUsageDescription)</string><!-- 我们需要获取你的运动权限以完成运动挑战赛功能 -->
<key>NSPhotoLibraryAddUsageDescription</key>
<string>$(NSPhotoLibraryAddUsageDescription)</string><!-- 我们需要获取你的相册权限以完成选择本地图片功能 -->
<key>NSPhotoLibraryUsageDescription</key>
<string>$(NSPhotoLibraryUsageDescription)</string><!-- 我们需要获取你的相册权限以完成选择本地图片功能 -->
<key>NSRemindersUsageDescription</key>
<string>$(NSRemindersUsageDescription)</string><!-- 我们需要获取你的提醒事项权限以供添加提醒事项 -->
<key>NSSiriUsageDescription</key>
<string>$(NSSiriUsageDescription)</string><!-- 我们需要获取你的Siri权限以方便完成Siri建议功能 -->
<key>NSSpeechRecognitionUsageDescription</key>
<string>$(NSSpeechRecognitionUsageDescription)</string><!-- 我们需要获取你的语音识别功能已完成键盘语音识别输入功能 -->
<key>NSVideoSubscriberAccountUsageDescription</key>
<string>$(NSVideoSubscriberAccountUsageDescription)</string><!-- 我们需要获取你的TV权限 -->
```

*Localizable.strings*

```
/// 权限设置
"NSFaceIDUsageDescription" = "App需要您的同意，才能访问您的面容识别功能，用于安全验证";
"NSAppleMusicUsageDescription" = "添加曲目到您的音乐库";
"NSBluetoothAlwaysUsageDescription" = "若不允许，你将无法使用联机服务";
"NSBluetoothPeripheralUsageDescription" = "若不允许，你将无法使用联机服务";
"NSCalendarsUsageDescription" = "若不允许，你将无法使用添加日历功能";
"NSCameraUsageDescription" = "若不允许，你将无法使用拍照功能";
"NSContactsUsageDescription" = "通讯录信息仅用于查找联系人，并会得到严格保密";
"NSHealthShareUsageDescription" = "若不允许，你将无法参与运动排行榜活动";
"NSHealthUpdateUsageDescription" = "若不允许，你将无法参与运动排行榜活动";
"NSHomeKitUsageDescription" = "若不允许，你将无法使用智能家居服务";
"NSLocationAlwaysAndWhenInUseUsageDescription" = "我们需要获取你的定位权限以供完成查找附近商户功能";
"NSLocationAlwaysUsageDescription" = "我们需要您的同意,您的位置信息将用于查看当前位置信息";
"NSLocationWhenInUseUsageDescription" = "我们需要获取你的定位权限以供完成查找附近商户功能";
"NSMicrophoneUsageDescription" = "我们需要获取你的麦克风权限以供完成语音搜索功能";
"NSMotionUsageDescription" = "我们需要获取你的运动权限以完成运动挑战赛功能";
"NSPhotoLibraryAddUsageDescription" = "我们需要获取你的相册权限以完成选择本地图片功能";
"NSPhotoLibraryUsageDescription" = "我们需要获取你的相册权限以完成选择本地图片功能";
"NSRemindersUsageDescription" = "我们需要获取你的提醒事项权限以供添加提醒事项";
"NSSiriUsageDescription" = "我们需要获取你的Siri权限以方便完成Siri建议功能";
"NSSpeechRecognitionUsageDescription" = "我们需要获取你的语音识别功能已完成键盘语音识别输入功能";
"NSVideoSubscriberAccountUsageDescription" = "我们需要获取你的TV权限";
```

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">添加外部字体： <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->
```xml
<key>UIAppFonts</key>
<array>
    <string>时尚中黑简体.ttf</string>
    <string>锐字锐线怒放黑简.ttf</string>
</array>
```

### <span id="jobs-toc-heading-5" data-jobs-toc="v2">苹果公司iOS 9系统策略更新，限制了http协议的访问，此外应用需要在`Info.plist`中将要使用的URL Schemes列为白名单，才可正常检查其他应用是否安装。 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->
当你的应用在iOS 9中需要使用 QQ/QQ空间/支付宝/微信SDK的相关能力（分享、收藏、支付、登录等）时，需要在`Info.plist`里增加如下代码：

```xml
<key>LSApplicationQueriesSchemes</key>
 <array>
    <!-- 微信 URL Scheme 白名单-->
    <string>wechat</string>
    <string>weixin</string>
    <!-- 新浪微博 URL Scheme 白名单-->
    <string>sinaweibohd</string>
    <string>sinaweibo</string>
    <string>sinaweibosso</string>
    <string>weibosdk</string>
    <string>weibosdk2.5</string>
    <!-- QQ、Qzone URL Scheme 白名单-->
    <string>mqqapi</string>
    <string>mqq</string>
    <string>mqqOpensdkSSoLogin</string>
    <string>mqqconnect</string>
    <string>mqqopensdkdataline</string>
    <string>mqqopensdkgrouptribeshare</string>
    <string>mqqopensdkfriend</string>
    <string>mqqopensdkapi</string>
    <string>mqqopensdkapiV2</string>
    <string>mqqopensdkapiV3</string>
    <string>mqzoneopensdk</string>
    <string>wtloginmqq</string>
    <string>wtloginmqq2</string>
    <string>mqqwpa</string>
    <string>mqzone</string>
    <string>mqzonev2</string>
    <string>mqzoneshare</string>
    <string>wtloginqzone</string>
    <string>mqzonewx</string>
    <string>mqzoneopensdkapiV2</string>
    <string>mqzoneopensdkapi19</string>
    <string>mqzoneopensdkapi</string>
    <string>mqzoneopensdk</string>
    <!-- 支付宝  URL Scheme 白名单-->
    <string>alipay</string>
    <string>alipayshare</string>
</array>
```

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">屏幕旋转 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```xml
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationPortraitUpsideDown</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>
```

### <span id="jobs-toc-heading-7" data-jobs-toc="v2">添加Appicon <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

```xml
<key>CFBundleIcons</key>
<dict>
    <key>CFBundleAlternateIcons</key>
    <dict>
        <key>晴</key>
        <dict>
            <key>CFBundleIconFiles</key>
            <array>
                <string>晴</string>
            </array>
            <key>UIPrerenderedIcon</key>
            <false/>
        </dict>
        <key>多云</key>
        <dict>
            <key>CFBundleIconFiles</key>
            <array>
                <string>多云</string>
            </array>
            <key>UIPrerenderedIcon</key>
            <false/>
        </dict>
        <key>小雨</key>
        <dict>
            <key>CFBundleIconFiles</key>
            <array>
                <string>小雨</string>
            </array>
            <key>UIPrerenderedIcon</key>
            <false/>
        </dict>
        <key>大雨</key>
        <dict>
            <key>CFBundleIconFiles</key>
            <array>
                <string>大雨</string>
            </array>
            <key>UIPrerenderedIcon</key>
            <false/>
        </dict>
        <key>雪</key>
        <dict>
            <key>CFBundleIconFiles</key>
            <array>
                <string>雪</string>
            </array>
            <key>UIPrerenderedIcon</key>
            <false/>
        </dict>
    </dict>
    <key>UINewsstandIcon</key>
    <dict>
        <key>CFBundleIconFiles</key>
        <array>
            <string></string>
        </array>
        <key>UINewsstandBindingEdge</key>
        <string>UINewsstandBindingEdgeLeft</string>
        <key>UINewsstandBindingType</key>
        <string>UINewsstandBindingTypeMagazine</string>
    </dict>
</dict>
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
