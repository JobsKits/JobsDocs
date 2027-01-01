---
title: "iOS禁用返回手势"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1510
summary: "🔥 前言 > 当前总行数：23（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 示例分别说明系统返回手势和全屏返回手势的禁用方式。 ## 一、页面中的手势设置 🔼 🔽 我是有底线的➤点我回到首页"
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

> 当前总行数：23（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

示例分别说明系统返回手势和全屏返回手势的禁用方式。

## 一、<span id="disable-pop">页面中的手势设置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```
-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    // 禁用返回手势
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
        self.navigationController.interactivePopGestureRecognizer.delegate = nil;
    }
}// 与FD相互作用下 不起作用

#import "UINavigationController+FDFullscreenPopGesture.h"
#import "UIScrollView+FDFullscreenPopGesture.h"

- (void)viewDidLoad {
  [super viewDidLoad];
  self.fd_interactivePopDisabled = YES;
}
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
