---
title: "精确度量 iOS App 的启动时间"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1440
summary: "🔥 前言 > 当前总行数：16（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 用启动日志查看程序进入 main 之前各阶段的耗时。 ## 一、在运行参数中开启耗时统计 🔼 🔽 参考资料来源：https://www.jianshu.com/p/c14987eee107 方法一： Edit scheme --> Run --> Argument"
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

> 当前总行数：16（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

用启动日志查看程序进入 `main` 之前各阶段的耗时。

## 一、<span id="startup-timing">在运行参数中开启耗时统计</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

参考资料来源：https://www.jianshu.com/p/c14987eee107
方法一：
Edit scheme --> Run --> Arguments 中将环境变量 DYLD_PRINT_STATISTICS 设为 1，就可以看到 main 之前各个阶段的时间消耗。
方法二：
Edit scheme --> Run --> Arguments 中将环境变量 DYLD_PRINT_STATISTICS_DETAILS 设为 1 就可以。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
