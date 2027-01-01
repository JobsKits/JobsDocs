---
title: "Masonry 多控件布局与单条约束切换"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 1200
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、按布局需求选接口 - 二、等间距与等宽高布局的四种写法 - 2.1、准备四个色块 - 2.2、横排固定间距，宽度均分 - 2.3、横排固定宽度，间距均分 - 2.4、竖排固定间距，高度均分 - 2.5、竖排固定高度，间距均分 - 三、九宫格按行分宽度，按列分高度 - 四、配送面板的单条约束安装与卸载 - "
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、按布局需求选接口](#pick-axis)
- [二、等间距与等宽高布局的四种写法](#four-examples)
  - [2.1、准备四个色块](#make-views)
  - [2.2、横排固定间距，宽度均分](#horizontal-space)
  - [2.3、横排固定宽度，间距均分](#horizontal-width)
  - [2.4、竖排固定间距，高度均分](#vertical-space)
  - [2.5、竖排固定高度，间距均分](#vertical-height)
- [三、九宫格按行分宽度，按列分高度](#grid)
- [四、配送面板的单条约束安装与卸载](#delivery-rules)
  - [4.1、创建面板并保存约束](#build-panels)
  - [4.2、在选项回调中切换面板](#apply-delivery)
- [五、布局异常时怎么查](#layout-checks)
  - [5.1、按现象排查](#layout-symptoms)
  - [5.2、区分本次更新、已安装记录和系统约束](#inspect-constraints)
- [六、原文与示例来源](#sources)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：193（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 用四个色块和九宫格演示如何分配空间，再用配送面板演示如何单独安装和卸载高度约束。

## 一、<span id="pick-axis">按布局需求选接口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

一行有四个色块，容器加宽 `60 pt`，两侧边距不变。固定间距时，每个色块加宽 `15 pt`。固定宽度时，三道间隙各增加 `20 pt`。

| 需求 | 使用的接口 | 示例 |
| --- | --- | --- |
| 固定间距，均分尺寸 | `withFixedSpacing:` | [横排等宽](#horizontal-space) · [竖排等高](#vertical-space) |
| 固定尺寸，均分间隙 | `withFixedItemLength:` | [横排固定宽度](#horizontal-width) · [竖排固定高度](#vertical-height) |
| 每行等宽，每列等高 | 对行和列分别调用分布方法 | [九宫格](#grid) |
| 收起或展开面板 | 对保存的约束调用 `install` 或 `uninstall` | [配送面板](#delivery-rules) |
| 只修改高度常量 | `mas_updateConstraints:` | [调整展开高度](#inspect-constraints) |

示例使用 [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html)、[**UIKit**](https://developer.apple.com/documentation/uikit) 和 Masonry 1.1.0，适用于 [**iOS**](https://developer.apple.com/ios/) 11 及以上。四个色块、九宫格和配送面板是三个独立示例。先把视图加入容器，再创建约束。

## 二、<span id="four-examples">等间距与等宽高布局的四种写法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[数组分布方法](https://github.com/SnapKit/Masonry/blob/v1.1.0/Masonry/NSArray+MASAdditions.h)按数组顺序沿一个方向排列控件。`axisType` 决定排列方向，`leadSpacing` 和 `tailSpacing` 分别指定首尾边距。两端都传正数即可向内留白。

```objc
- (void)mas_distributeViewsAlongAxis:(MASAxisType)axisType
                   withFixedSpacing:(CGFloat)fixedSpacing
                        leadSpacing:(CGFloat)leadSpacing
                        tailSpacing:(CGFloat)tailSpacing;

- (void)mas_distributeViewsAlongAxis:(MASAxisType)axisType
                withFixedItemLength:(CGFloat)fixedItemLength
                        leadSpacing:(CGFloat)leadSpacing
                        tailSpacing:(CGFloat)tailSpacing;
```

横排时，`MASAxisTypeHorizontal` 只安排横向位置和宽度，还要补上纵向位置和高度。竖排时，`MASAxisTypeVertical` 只安排纵向位置和高度，还要补上横向位置和宽度。两种方法都[不会自动换行](https://github.com/SnapKit/Masonry/blob/v1.1.0/Masonry/NSArray+MASAdditions.m#L37-L154)。

沿排列方向扣除首尾边距后，设可用长度为 `L`，控件数为 `n`（至少两个）。相邻控件之间共有 `n − 1` 道间隙。

- 固定间距 `fixedSpacing` 时，每项长度为 `(L − (n − 1) × fixedSpacing) ÷ n`。
- 固定尺寸 `fixedItemLength` 时，每道间隙为 `(L − n × fixedItemLength) ÷ (n − 1)`。

### 2.1、<span id="make-views">准备四个色块</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 `LayoutViewController` 中声明视图数组。四种排法共用它，**每次只在 `viewDidLoad` 里调用一种**，例如 `[self test_masonry_horizontal_fixSpace]`。

```objc
#import <Masonry/Masonry.h>

@interface LayoutViewController : UIViewController

@property (nonatomic, strong) NSMutableArray<UIView *> *masonryViewArray;

@end
```

把下面的懒加载方法与选定的示例方法放在 `@implementation LayoutViewController` 内。首次访问属性时先把四个视图加入同一父视图，再让布局方法查找共同祖先。后续访问直接复用已有数组。

```objc
- (NSMutableArray<UIView *> *)masonryViewArray {
    if (!_masonryViewArray) {
        _masonryViewArray = [NSMutableArray arrayWithCapacity:4];
        for (NSInteger index = 0; index < 4; index++) {
            UIView *view = [[UIView alloc] init];
            view.backgroundColor = UIColor.redColor;
            [self.view addSubview:view];
            [_masonryViewArray addObject:view];
        }
    };return _masonryViewArray;
}
```

旧示例中的 `make.height.equalTo(80)` 依赖无前缀自动装箱宏 `MAS_SHORTHAND_GLOBALS`。以下统一使用 `mas_equalTo(80)`，也可使用 `equalTo(@80)`。位置约束显式指定父视图边缘和偏移量，便于看出参照对象。详见 [Masonry 参数与自动装箱说明](https://github.com/SnapKit/Masonry#3-nsnumber)。

### 2.2、<span id="horizontal-space">横排固定间距，宽度均分</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

容器宽 `375 pt`，左右各留 `10 pt`，间距固定为 `30 pt`。每个色块宽 `(375 − 20 − 3 × 30) ÷ 4 = 66.25 pt`。容器变宽时，四个色块一起变宽。

```objc
- (void)test_masonry_horizontal_fixSpace {
    [self.masonryViewArray mas_distributeViewsAlongAxis:MASAxisTypeHorizontal
                                      withFixedSpacing:30
                                           leadSpacing:10
                                           tailSpacing:10];
    [self.masonryViewArray mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_top).offset(150);
        make.height.mas_equalTo(80);
    }];
}
```

![横向排列四个等宽色块，相邻间距固定为 30 pt](./assets/01-横排固定间距.webp)

### 2.3、<span id="horizontal-width">横排固定宽度，间距均分</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

同样宽的容器里，把色块宽度固定为 `80 pt`，高度仍为 `80 pt`，得到四个正方形。每道间隙宽 `(375 − 20 − 4 × 80) ÷ 3 ≈ 11.67 pt`。容器变宽时，增加的空间由三道间隙均分。

```objc
- (void)test_masonry_horizontal_fixItemWidth {
    [self.masonryViewArray mas_distributeViewsAlongAxis:MASAxisTypeHorizontal
                                   withFixedItemLength:80
                                           leadSpacing:10
                                           tailSpacing:10];
    [self.masonryViewArray mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_top).offset(150);
        make.height.mas_equalTo(80);
    }];
}
```

![横向排列四个边长 80 pt 的正方形，剩余空间由三道间隙均分](./assets/02-横排固定宽度.webp)

### 2.4、<span id="vertical-space">竖排固定间距，高度均分</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

容器高 `667 pt`，上下各留 `10 pt`，间距固定为 `30 pt`。每个色块高 `(667 − 20 − 3 × 30) ÷ 4 = 139.25 pt`。原文注释将这一例误写成了固定高度，代码中的 `withFixedSpacing:30` 固定的是间距。

```objc
- (void)test_masonry_vertical_fixSpace {
    [self.masonryViewArray mas_distributeViewsAlongAxis:MASAxisTypeVertical
                                      withFixedSpacing:30
                                           leadSpacing:10
                                           tailSpacing:10];
    [self.masonryViewArray mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view.mas_left).offset(150);
        make.width.mas_equalTo(80);
    }];
}
```

![纵向排列四个等高色块，相邻间距固定为 30 pt](./assets/03-竖排固定间距.webp)

### 2.5、<span id="vertical-height">竖排固定高度，间距均分</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在同一容器中，`withFixedItemLength:80` 固定每项的高度。每道间隙高 `(667 − 20 − 4 × 80) ÷ 3 = 109 pt`。示例方法名也把原来的 `fixItemWidth` 改为 `fixItemHeight`，便于区分横排和竖排。

```objc
- (void)test_masonry_vertical_fixItemHeight {
    [self.masonryViewArray mas_distributeViewsAlongAxis:MASAxisTypeVertical
                                   withFixedItemLength:80
                                           leadSpacing:10
                                           tailSpacing:10];
    [self.masonryViewArray mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view.mas_left).offset(150);
        make.width.mas_equalTo(80);
    }];
}
```

![纵向排列四个边长 80 pt 的正方形，剩余高度由三道间隙均分](./assets/04-竖排固定高度.webp)

## 三、<span id="grid">九宫格按行分宽度，按列分高度</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把九个不同的视图按从左到右、从上到下的顺序放进数组，加入同一个宽高已确定的容器。第一行取下标 `0、1、2`，第一列取 `0、3、6`。每个格子从所在行获得横向位置和宽度，从所在列获得纵向位置和高度。

```objc
- (void)layoutGrid:(NSArray<UIView *> *)views {
    if (views.count != 9) {
        return;
    }

    for (NSUInteger index = 0; index < 3; index++) {
        NSArray *row = [views subarrayWithRange:NSMakeRange(index * 3, 3)];
        NSArray *column = @[views[index], views[index + 3], views[index + 6]];

        [row mas_distributeViewsAlongAxis:MASAxisTypeHorizontal
                         withFixedSpacing:8
                              leadSpacing:10
                              tailSpacing:10];
        [column mas_distributeViewsAlongAxis:MASAxisTypeVertical
                            withFixedSpacing:8
                                 leadSpacing:10
                                 tailSpacing:10];
    }
}
```

容器宽高均为 `336 pt` 时，每格边长为 `(336 − 2 × 10 − 2 × 8) ÷ 3 = 100 pt`。在同样的边距和间隔下，矩形容器会得到大小相同的矩形格子。要让格子保持正方形，可约束容器的宽高相等。

## 四、<span id="delivery-rules">配送面板的单条约束安装与卸载</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

两个面板上下相接，每个面板都有一条优先级为 `999` 的展开约束 `height == 80`。收起时安装优先级为 `1000` 的 `height == 0`，展开时卸载它。这样只需要保存两条零高度约束，上下位置与左右边距始终有效。

下表沿用[原文](#sources)的分支逻辑。选“新增快递”时显示的是蓝色 `carWayView`。接入自己的页面时，按面板实际内容确认对应关系。

| 选中的文案 | 橙色 `expressWayView` | 蓝色 `carWayView` |
| --- | --- | --- |
| 新增快递、原路返回 | 安装零高度约束，收起 | 卸载零高度约束，展开 |
| 自行派送、专车配送 | 卸载零高度约束，展开 | 安装零高度约束，收起 |
| 其余文案或空值 | 保持原状态 | 保持原状态 |

### 4.1、<span id="build-panels">创建面板并保存约束</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 `DeliveryViewController` 的类扩展中声明属性。用 `strong` 持有 `MASConstraint`，卸载后才能通过原引用再次安装。

```objc
#import <Masonry/Masonry.h>

@interface DeliveryViewController ()

@property (nonatomic, strong) UIView *expressWayView;
@property (nonatomic, strong) UIView *carWayView;
@property (nonatomic, strong) MASConstraint *expressWayViewHeight0;
@property (nonatomic, strong) MASConstraint *carWayViewHeight0;

@end
```

在 `viewDidLoad` 中调用一次 `[self setupDeliveryPanels]`。两条零高度约束刚创建时都生效，因此最后要立即应用默认选项“新增快递”。此时橙色面板收起，蓝色面板移到安全区顶部。已有视图和定位约束的页面可直接复用高度控制逻辑。

```objc
- (void)setupDeliveryPanels {
    self.expressWayView = [[UIView alloc] init];
    self.carWayView = [[UIView alloc] init];
    self.expressWayView.backgroundColor = UIColor.orangeColor;
    self.carWayView.backgroundColor = UIColor.blueColor;
    [self.view addSubview:self.expressWayView];
    [self.view addSubview:self.carWayView];

    [self.expressWayView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.leading.trailing.equalTo(self.view);
        make.height.mas_equalTo(80).priority(999);
    }];
    [self.carWayView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.expressWayView.mas_bottom);
        make.leading.trailing.equalTo(self.view);
        make.height.mas_equalTo(80).priority(999);
    }];

    [self.expressWayView mas_updateConstraints:^(MASConstraintMaker *make) {
        self.expressWayViewHeight0 = make.height.mas_equalTo(0).priority(1000);
    }];
    [self.carWayView mas_updateConstraints:^(MASConstraintMaker *make) {
        self.carWayViewHeight0 = make.height.mas_equalTo(0).priority(1000);
    }];

    [self applyDeliveryTitle:@"新增快递"];
}
```

这里的 `mas_updateConstraints:` 会比较优先级。原来的 `80 pt` 高度优先级为 `999`，与新设的 `1000` 不匹配，所以会另建一条零高度约束。若页面已有匹配的必需高度，更新可能直接把原高度改为零。接入前先检查[已有约束](#inspect-constraints)。

### 4.2、<span id="apply-delivery">在选项回调中切换面板</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在选项回调中调用 `[self applyDeliveryTitle:text.text]`。示例按原文的四个中文选项分支，实际业务宜用枚举或稳定的标识符，避免翻译或修改文案影响判断。

```objc
- (void)applyDeliveryTitle:(NSString *)title {
    if ([title isEqualToString:@"新增快递"] ||
        [title isEqualToString:@"原路返回"]) {
        [self.carWayViewHeight0 uninstall];
        [self.expressWayViewHeight0 install];
        self.carWayView.hidden = NO;
        self.expressWayView.hidden = YES;
    } else if ([title isEqualToString:@"自行派送"] ||
               [title isEqualToString:@"专车配送"]) {
        [self.expressWayViewHeight0 uninstall];
        [self.carWayViewHeight0 install];
        self.expressWayView.hidden = NO;
        self.carWayView.hidden = YES;
    }
}
```

**`hidden` 控制普通 `UIView` 的可见性，高度约束决定它占多少空间。** 卸载零高度约束后，仍要靠展开约束或内容撑起面板。若把 `80 pt` 和 `0 pt` 两条高度的优先级都设成 `1000`，就会产生[约束冲突](https://developer.apple.com/library/archive/documentation/UserExperience/Conceptual/AutolayoutPG/ConflictingLayouts.html)。

[**Auto Layout**](https://developer.apple.com/library/archive/documentation/UserExperience/Conceptual/AutolayoutPG/ModifyingConstraints.html) 会延后计算布局。切换后若要立即读取 `frame`，先在共同父视图上调用 `[self.view layoutIfNeeded]`。依次选中四种文案，再重复选择同一项。展开面板应高 `80 pt`，收起面板应高 `0 pt`，控制台不应报告约束冲突。

## 五、<span id="layout-checks">布局异常时怎么查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="layout-symptoms">按现象排查</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 现象 | 检查与处理 |
| --- | --- |
| 数组分布触发断言 | 两个方法都要求至少两个视图且有共同祖先。空数组跳过，单个控件单独设置位置和尺寸。 |
| 固定宽度的色块互相重叠 | 四项各宽 `80 pt`，左右各留 `10 pt`，至少需要 `340 pt`。若间距至少为 `8 pt`，则需要 `340 + 3 × 8 = 364 pt`。更窄时可固定间距让色块缩小，或自行分行。 |
| 旋转屏幕后约束增加 | 两种分布方法每次都会新建约束。仅容器尺寸改变时，沿用原约束即可，无需在 `viewDidLayoutSubviews` 里重复调用。切换排列方式前先移除旧的分布约束。 |
| 竖排内容压到状态栏 | 原图以根视图为参照。实际页面可把容器固定在[安全区域](https://developer.apple.com/documentation/uikit/uiview/safearealayoutguide)内，控件及其位置约束都以该容器为准。 |
| 从右向左阅读时首项仍在左侧 | 此版本的横排分布使用物理方向 `left`、`right`。可按界面方向调整数组顺序，或改用 `leading`、`trailing` 自行约束。 |
| 面板隐藏后仍占位，或收起时报冲突 | 检查零高度约束是否已安装。若内容的必需高度和上下边距合起来大于零，可降低内容高度或边距的优先级，或在收起时停用相关约束。 |

### 5.2、<span id="inspect-constraints">区分本次更新、已安装记录和系统约束</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

要把 `yourView` 的展开高度从 `80 pt` 调到 `96 pt`，保留原有优先级 `999`。下面第一条语句会修改布局，第二条只读取记录。若零高度约束仍生效，下次展开时才会看到新高度。

```objc
NSArray *updated = [yourView mas_updateConstraints:^(MASConstraintMaker *make) {
    make.height.mas_equalTo(96).priority(999);
}];
NSArray *installed = [MASViewConstraint installedConstraintsForView:yourView];
```

| 操作 | 实际作用与范围 |
| --- | --- |
| `[constraint uninstall]` / `[constraint install]` | 停用或重新启用已保存的 Masonry 约束。`deactivate` / `activate` 对应这两个操作。 |
| `mas_updateConstraints:` | 返回这次构建的约束对象数组。对视图、属性、关系、倍率、优先级等匹配的 Masonry 约束更新常量，找不到则新建。 |
| `[MASViewConstraint installedConstraintsForView:yourView]` | 从 Masonry 在该视图上维护的集合取出记录，顺序无保证。它不涵盖所有影响该视图的系统约束，也不会列全仅把该视图作为第二项的关系。 |
| `mas_remakeConstraints:` | 先卸载该视图登记的 Masonry 约束再重建。只切换某一条时，保留引用更容易避免误删其他定位约束。 |

`MASConstraint` 是 Masonry 的包装对象，不能把它直接作为 `NSLayoutConstraint` 传给 `removeConstraint:`。具体的匹配、安装和卸载行为可查 [MASViewConstraint.m](https://github.com/SnapKit/Masonry/blob/v1.1.0/Masonry/MASViewConstraint.m#L273-L373)，数组返回及重建范围可查 [MASConstraintMaker.m](https://github.com/SnapKit/Masonry/blob/v1.1.0/Masonry/MASConstraintMaker.m#L32-L46)。

## 六、<span id="sources">原文与示例来源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [王隆帅](https://juejin.cn/user/1134351728527773) 于 2017 年 9 月 22 日在[**掘金**](https://juejin.cn/)发表[《iOS Masonry 等间隔或等宽高排列多个控件》](https://juejin.cn/post/6844903497310158855)。[四种排法](#four-examples)的截图沿用原文顺序，另附[原文题图](./assets/00-原文题图.webp)。[九宫格](#grid)示例回应 HouWan 在评论中的提问，尺寸推算为补充说明。
- [tanpengsccd](https://www.jianshu.com/u/ca0f08449f2c) 于 2017 年 8 月 25 日在[**简书**](https://www.jianshu.com/)发表[《Masonry 单个约束的移除(卸载)和安装》](https://www.jianshu.com/p/c2dccc171c10)。[配送面板](#delivery-rules)沿用其分支逻辑，单条约束的相关讨论见 [Masonry Issue #119](https://github.com/SnapKit/Masonry/issues/119)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
