---
title: "同一应用，设置不同图标和名称"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 880
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、产生背景 - 二、先决理论知识 - 三、具体的操作实践 - 方法一 - 方法二 ## 🔥 前言 > 当前总行数：41（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） ## 一、产生背景 🔼 🔽 根据生产和开发经验，App拥有至少下列几种环境，而每种环境亦可细分为很多小环境 本地测试环境 U"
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
- [一、产生背景](#jobs-toc-heading-2)
- [二、先决理论知识](#jobs-toc-heading-3)
- [三、具体的操作实践](#jobs-toc-heading-4)
- [方法一](#jobs-toc-heading-5)
- [方法二](#jobs-toc-heading-6)

</details>
<!-- jobs-toc:end -->

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：41（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、产生背景 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 根据生产和开发经验，App拥有至少下列几种环境，而每种环境亦可细分为很多小环境
  * 本地测试环境
  * **UAT**预上线环境
  * 线上生产环境：可能存在的来自不同渠道的生产环境<font color=red>**这种情况多发于包网**</font>
* **GUI**图形化界面的一个优势就是对其进行区分，加快效率和过滤中间繁琐环节

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">二、先决理论知识 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* xcode在建立一个工程的时候，默认给出了`debug`和`release`两种模式，实际上程序员可以根据实际条件进行自定义
* 然后进行关联。如果你不关联你的配置文件就进不去
* [**iOS动态修改App图标icon**](https://www.jianshu.com/p/69313970d0e7)

## <span id="jobs-toc-heading-4" data-jobs-toc="v2">三、具体的操作实践 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

* 在xcode里面选中`工程名.xcodeproj`，右边菜单栏选择**Project**→**info**

## <span id="jobs-toc-heading-5" data-jobs-toc="v2">方法一 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

![image-20230915044945363](./assets/image-20230915044945363.png)

## <span id="jobs-toc-heading-6" data-jobs-toc="v2">方法二 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

![image-20230915045009815](./assets/image-20230915045009815.png)

* 选择一个 **duplicate** 。此时在工程的

  ![image-20230915045040729](./assets/image-20230915045040729.png)

  ![image-20230915045051031](./assets/image-20230915045051031.png)

  * 这里面将出现您上一步**duplicate**的东西
  * 自定义一些配置文件

* 选择**Targets**，主工程（而不是测试工程），点击右边➕，如下图所示

  ![image-20230915045158628](./assets/image-20230915045158628.png)

* 新增的自定义文件将出现在此页面最下部

  * 比如我新增字段为**APP_DISPLAY_NAME**、**APP_NAME**
  * 这些字段仿佛是自己定义的，而非系统的全局字段，如果不小心写错需要删除直接按键盘的del键进行删除。
* 对这些字段进行取值固定的写法为：例如上面我们定义的**APP_DISPLAY_NAME**、**APP_NAME**
  
  
  * 
    ${APP_DISPLAY_NAME} 和 ${APP_NAME}。并在里面填入不同环境的不同包名
  
  ![image-20230915045237901](./assets/image-20230915045237901.png)

* icon图标用Assets.xcassests 进行管理，支持中文定义

  ![image-20230915045412074](./assets/image-20230915045412074.png)

* 配置好了以后，下次进行发布的时候，急着改两个地方，以实现不同环境下同一个App不同icon和包名

  ![image-20230915045442195](./assets/image-20230915045442195.png)

  ![image-20230915045448365](./assets/image-20230915045448365.png)

























<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
