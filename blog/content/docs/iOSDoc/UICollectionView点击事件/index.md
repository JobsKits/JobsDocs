---
title: "UICollectionView点击事件"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1470
summary: "🔥 前言 > 当前总行数：32（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 点击列表空白处时收起键盘，点击列表项时保留原有交互。 ## 一、手势配置与触摸位置判断 🔼 🔽 我是有底线的➤点我回到首页"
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

> 当前总行数：32（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

点击列表空白处时收起键盘，点击列表项时保留原有交互。

## 一、<span id="collection-tap">手势配置与触摸位置判断</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```objective-c
UICollectionView 似乎不能直接响应touchBegan
只能用手势

{
    _collectionView.userInteractionEnabled = YES;
    _collectionView.target = self;
    _collectionView.tapGRSEL = NSStringFromSelector(@selector(endEditing));
    _collectionView.numberOfTouchesRequired = 1;
    _collectionView.numberOfTapsRequired = 1;
    _collectionView.tapGR.enabled = YES;
}

-(void)endEditing{
    [self.view endEditing:YES];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
      shouldReceiveTouch:(UITouch *)touch{
   // 判断如果点击的View是UICollectionView就可以执行手势方法，否则不执行
   if ([touch.view isKindOfClass:UICollectionView.class]) {
       return YES;
   }return NO;
  }

<UIGestureRecognizerDelegate>
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
