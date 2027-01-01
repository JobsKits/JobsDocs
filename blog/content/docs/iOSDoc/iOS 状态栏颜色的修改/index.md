---
title: "iOS 状态栏颜色的修改"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1530
summary: "🔥 前言 > 当前总行数：27（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 根据状态栏样式由谁控制，选择应用级配置或单个页面的配置。 ## 一、全局修改 🔼 🔽 ## 二、局部修改 🔼 🔽 我是有底线的➤点我回到首页"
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

> 当前总行数：27（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

根据状态栏样式由谁控制，选择应用级配置或单个页面的配置。

## 一、<span id="global-style">全局修改</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```objective-c
 1、在Info.plist里面加入如下键值对：
    1.1、View controller-based status bar appearance : NO
    1.2、Status bar style : Light Content

 2、[UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;// iOS 13 后方法被标注废弃

1.2 和 2 任意选一个即可
```

## 二、<span id="controller-style">局部修改</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```objective-c
1、在Info.plist里面加入如下键值对：
 View controller-based status bar appearance ： YES //全局是NO、局部是YES 
  
2、@interface BaseNavigationVC : UINavigationController
	2.1、在 BaseNavigationVC.m里面写入：
	- (UIViewController *)childViewControllerForStatusBarStyle {
				return self.topViewController;
	}
  2.2、在具体的需要修改的VC.m里面写入：
  -(UIStatusBarStyle)preferredStatusBarStyle{
      return UIStatusBarStyleLightContent;
  }
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
