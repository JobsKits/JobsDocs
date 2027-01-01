---
title: "读取本地plist"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1490
summary: "🔥 前言 > 当前总行数：24（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 从应用包内的 MetaData.plist 读取 appType，首次调用后复用读取结果。 ## 一、读取配置与缓存站点类型 🔼 🔽 我是有底线的➤点我回到首页"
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

## 🔥 <span id="前言">前言</span>

> 当前总行数：24（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

从应用包内的 `MetaData.plist` 读取 `appType`，首次调用后复用读取结果。

## 一、<span id="site-type">读取配置与缓存站点类型</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```objective-c
+ (TYFSITE)siteType{
    static NSInteger site = 6;
    static dispatch_once_t dispatchOnce;
    dispatch_once(&dispatchOnce, ^{
        NSString *filePath = [[NSBundle mainBundle] pathForResource:@"MetaData" ofType:@"plist"];
        NSFileManager *fm = [NSFileManager defaultManager];
        if ([fm fileExistsAtPath:filePath]) {
            NSDictionary *config = [[NSDictionary alloc] initWithContentsOfFile:filePath];
            NSString *appTypeStr = config[@"appType"];
            site = appTypeStr.integerValue;
        }
    });return site;
}
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
