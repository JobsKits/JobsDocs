---
title: "iOS 锁的使用"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1400
summary: "🔥 前言 > 当前总行数：18（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 下面以读取颜色值为例，展示如何用读锁保护一次读取。 ## 一、加锁、取值与解锁 🔼 🔽 我是有底线的➤点我回到首页"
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

> 当前总行数：18（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

下面以读取颜色值为例，展示如何用读锁保护一次读取。

## 一、<span id="read-lock">加锁、取值与解锁</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```objective-c
/// 获取颜色值
- (UIColor *)colorForKey:(NSString *)key {
  pthread_rwlock_rdlock(&_rwlock);// 读写锁
  UIColor *color = UIColor.redCor;
  pthread_rwlock_unlock(&_rwlock);// 读写锁
  return color;
}
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
