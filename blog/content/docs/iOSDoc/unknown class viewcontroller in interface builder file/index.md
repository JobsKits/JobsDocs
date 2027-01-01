---
title: "unknown class viewcontroller in interface builder file"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1560
summary: "🔥 前言 > 当前总行数：16（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 删除默认控制器后，故事板仍引用旧类时会出现这条提示。 ## 一、检查故事板里的控制器类名 🔼 🔽 资料来源：https://blog.csdn.net/CC1991_/article/details/100803193 原因 解决方案 我是有底线的➤点我回到首页"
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

删除默认控制器后，故事板仍引用旧类时会出现这条提示。

## 一、<span id="storyboard-class">检查故事板里的控制器类名</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

资料来源：https://blog.csdn.net/CC1991_/article/details/100803193

*原因*

```
因为新建项目中删掉了系统自动创建的那个ViewController，新建并使用了开发者自定义的ViweController， 但是项目工程main.storyboard中还是使用原来的ViewController
```

*解决方案*

```
Main.storyboard 第四个选项卡 👉🏻 Custom Class 置空
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
