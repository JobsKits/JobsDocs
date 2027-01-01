---
title: "定一行个数得出几行"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1480
summary: "🔥 前言 > 当前总行数：27（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 已知总数和每行容量，计算需要的行数，末行未满也计一行。 ## 一、参数、推演与计算公式 🔼 🔽 我是有底线的➤点我回到首页"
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

已知总数和每行容量，计算需要的行数，末行未满也计一行。

## 一、<span id="row-count">参数、推演与计算公式</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```count:总个数
num：一排定多少个
得出的结论是目前多少排
```

```
推演：
count   num     结论
0       3   (2/3) = 0

1       3   (3/3) = 1
2       3   (4/3) = 1
3       3   (5/3) = 1

4       3   (6/3) = 2
5       3   (7/3) = 2
6       3   (8/3) = 2

7       3   (9/3) = 3
8       3   (10/3) = 3
9       3   (11/3) = 3
```

```
结论：
row = (count + (num - 1)) / num
```

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
