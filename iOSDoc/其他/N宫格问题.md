
<iframe
  src="https://dragonir.github.io/3d/#/earth"
  title="Jobs出品，必属精品"
  width="100%"
  height="400"
  style="border:0; display:block;"
  allowfullscreen>
</iframe>

## 🔥 <span id="前言">前言</span>

> 当前总行数：31（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

N宫格问题中，已知元素的值、所在行和每行数量，求元素在行内的索引。

## 一、<span id="grid-parameters">宫格参数与排列示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

当前Value对应的Row 排
一排 M 个
一共count
item宽 itemW
item高 itemH
承接的父视图 width 、height
左边距offsetLeft
右边距offsetRight
上边距offsetTop
下边距offsetBottom
所在index的Value

1  2 3
4 5 6
7 8 9 【3宫格】

1   2   3   4
5   6   7   8
9   10 11 12
13 14 15 16 【4宫格】
 
## 二、<span id="grid-index">计算行内索引</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

结论：
Value-M * (Row - 1) -1 = index

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
