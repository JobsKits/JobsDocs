---
title: "录制与播放的四个开源案例"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 970
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、先看症状，再找代码 - 二、预览、拍照与编码各自拿到了哪一帧 - 2.1、同一台相机的两条输出路径 - 2.2、方形画幅为什么会点偏 - 2.3、人脸、分屏和染发各自需要保存什么 - 三、暂停录制后，如何把各段接回一条时间轴 - 3.1、暂停时封段，最后一次停止只触发一次导出 - 3.2、如何保留音轨的起"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、先看症状，再找代码](#questions)
- [二、预览、拍照与编码各自拿到了哪一帧](#outputs)
  - [2.1、同一台相机的两条输出路径](#jobs-toc-heading-4)
  - [2.2、方形画幅为什么会点偏](#geometry)
  - [2.3、人脸、分屏和染发各自需要保存什么](#jobs-toc-heading-6)
- [三、暂停录制后，如何把各段接回一条时间轴](#segments)
  - [3.1、暂停时封段，最后一次停止只触发一次导出](#jobs-toc-heading-8)
  - [3.2、如何保留音轨的起始偏移](#offset)
  - [3.3、水印、时间戳和编码器收尾](#encode)
- [四、循环播放为什么会无声，关闭自动播放为何仍会启动](#loop)
- [五、一个页面放两个播放器，事件应当归谁](#controls)
  - [5.1、控制面板可以拆，播放状态要有明确归属](#jobs-toc-heading-13)
  - [5.2、加载到哪里和还能连续播放多久](#jobs-toc-heading-14)
  - [5.3、暂停后拖动，应当仍然暂停](#jobs-toc-heading-15)
- [六、用一个两秒样片验证时间戳](#experiment)
- [七、参考来源](#sources)
  - [7.1、四个项目的阅读版本](#jobs-toc-heading-18)
  - [7.2、作者配套文章与技术依据](#jobs-toc-heading-19)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：152（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

> 从四个 [**iOS**](https://developer.apple.com/ios/) 项目出发，追查预览和成片不一致、暂停后音画错位、循环播放无声、拖动进度条后自动播放的原因。

## 一、<span id="questions">先看症状，再找代码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 症状 | 先查什么 | 对应项目 |
| --- | --- | --- |
| 预览有美颜，文件里没有 | 比较预览、拍照、编码各自接收哪个节点的输出 | [**VideoRecorder_iOS**](https://github.com/huizai0705/VideoRecorder_iOS) · [滤镜分支](#outputs) |
| 方形画幅边缘点不准，特效位置偏移 | 把屏幕上的点映回裁剪前的图像，核对镜像和方向 | [**SimpleCam**](https://github.com/lmf12/SimpleCam) · [坐标换算](#geometry) |
| 松开录制键后偶尔少一段或丢尾音 | 查看最后一段的写入结果、音轨起点和编码器剩余输出 | [分段合成](#segments) · [编码收尾](#encode) |
| 关闭自动播放仍开播，调整音量没反应 | 比对公开属性、读取时机和播放器实际值 | [**RepeatPlayer**](https://github.com/alstonwei/RepeatPlayer) · [循环播放](#loop) |
| A 播完，B 也显示重播按钮。暂停拖动后又开始播放 | 检查通知来自哪个播放项，以及谁有权恢复播放 | [**CustomPlayerView**](https://github.com/lzngit/CustomPlayerView) · [播放控制](#controls) |

**勘误范围**　以下结论来自[四个项目的固定版本与六篇配套文章](#sources)。源码说明示例实际执行了什么，改进建议说明如何处理边界情况。[时间戳实验](#experiment)已用合成素材验证，四个示例未在真机运行。

## 二、<span id="outputs">预览、拍照与编码各自拿到了哪一帧</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-4" data-jobs-toc="v2">2.1、同一台相机的两条输出路径 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[**GPUImage**](https://github.com/BradLarson/GPUImage) 的 `addTarget:` 把上游输出交给下游。同一个输出可以接多个消费者。预览显示的是哪张纹理，取决于预览视图挂在哪个节点，文件内容则取决于写入器收到哪一帧。

在 VideoRecorder_iOS 的 [初始接线](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/YHFFmpegRecordVC.m#L245-L250)中，美颜结果只给了预览。`dataHander` 直接接相机，把未经美颜的图像送去编码。用户[主动打开滤镜](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/YHFFmpegRecordVC.m#L155-L166)后，两路才都接到美颜节点。即使预览前后看起来一样，录下来的两段也可能不同。

```mermaid
flowchart TB
    subgraph A["初始接线"]
        A1["相机"] --> A2["美颜"] --> A3["预览"]
        A1 --> A4["原图交给编码端"]
    end
    subgraph B["主动开启美颜后"]
        B1["相机"] --> B2["美颜"]
        B2 --> B3["预览"]
        B2 --> B4["美颜图交给编码端"]
    end
    A -->|切换滤镜| B
```

SimpleCam 的[录制入口](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCCameraManager.m#L220-L259)把写入器挂到末级滤镜，麦克风通过 `audioEncodingTarget` 单独接入。[拍照入口](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCCameraManager.m#L55-L99)也从末级取图。它[替换特效](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCFilterHandler.m#L61-L94)时会把旧节点的下游逐个转接到新节点，关闭效果时用直通滤镜占位。这样录制中切换特效也能保留原来的输出关系。

**实用判断**　成片要保留的效果放在共同分支上。对焦框、辅助网格留在预览端。若只给成片加水印，就在分支之后合成。排查时拍一张带文字的测试卡，分别保存预览、编码前像素和成片解码帧，按相同采集时间比较方向、裁剪和水印。差异首次出现在哪两步之间，就从那里查起。

### 2.2、<span id="geometry">方形画幅为什么会点偏</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

SimpleCam 的[点按对焦](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCCameraManager.m#L153-L201)按视图宽高、方向和镜像转换坐标。[画幅切换](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCCameraManager.m#L307-L337)还会裁剪图像，点按路径却没有还原这个裁剪偏移。只测试画面中心很容易漏掉问题。

以竖直方向的 `720 × 1280` 图像为例，居中裁成 `720 × 720` 后，上下各去掉 `280` 行。假设预览刚好铺满方形视图，触点在可见区域的纵向比例为 `v`，原图中的归一化纵坐标就是 `(280 + 720 × v) / 1280`。

| 点按位置 | 直接按视图归一化 | 还原到竖直原图 |
| --- | ---: | ---: |
| 顶边 | 0 | 0.21875 |
| 中心 | 0.5 | 0.5 |
| 底边 | 1 | 0.78125 |

先剔除留白并还原预览缩放，再用 `原图坐标 = 裁剪原点 + 可见区坐标 × 裁剪尺寸` 还原裁剪，最后按实际旋转、镜像顺序逆变换到设备坐标。表中数值仍属于竖直原图。用原生预览层时可以从 [**AVCaptureVideoPreviewLayer** 的坐标转换](<https://developer.apple.com/documentation/avfoundation/avcapturevideopreviewlayer/capturedevicepointconverted(fromlayerpoint:)>)入手，自定义滤镜额外做过的变换仍需自行处理。

源码设置的是点按位置后自动对焦和曝光，`videoZoomFactor` 控制变焦倍率。产品文案里的“手动对焦”容易被理解成直接控制镜头位置。前后摄像头分别查询支持的模式，设备配置加锁成功后才修改参数。

### <span id="jobs-toc-heading-6" data-jobs-toc="v2">2.3、人脸、分屏和染发各自需要保存什么 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 效果 | 原文中值得保留的做法 | 移植时的边界 |
| --- | --- | --- |
| 人脸关键点 | [先检测再叠画](https://lymanli.com/blog/ios-gpuimage-face-detect)，先画原图，再以点图元画关键点。[项目代码](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Common/Utils/SCFaceDetectorManager.mm#L113-L151)还处理了裁剪、镜像和坐标归一化 | 原文讨论的 [**OpenCV**](https://github.com/opencv/opencv) 路线已在 `v0.3.1` 移除。该版使用 [**Face++**](https://www.faceplusplus.com.cn/)，也可评估系统的 [**Vision** 关键点请求](https://developer.apple.com/documentation/vision/vndetectfacelandmarksrequest)。不同模型的点数、顺序和坐标系要重新核对 |
| 静态分屏 | [片段着色器](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Filter/Split/SCGPUImageStaticSplitFilter.m#L21-L40)用行列数计算居中裁剪，再用取模重复采样。三列两行时，每格取源图横向中间的 `2/3`，左右各去掉 `1/6` | 各格采同一帧，分屏数不等于相机数量。用圆形测试卡检查宽高比 |
| 延时分屏 | [逐格冻结画面](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Filter/Split/SCGPUImageDynamicSplitFilter.m#L167-L219)，锁住最多四个帧缓冲，换轮时解锁。锁定阻止缓存池提前复用纹理 | 单独持有对象引用无法阻止池内复用。若导出要精确复现节奏，用媒体时间决定捕获点，并在退出滤镜时释放占用 |
| 染发 | [**TNN**](https://github.com/Tencent/TNN) 输出头发蒙版。[着色器](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Filter/Hair/SCColorfulHairFilter.m#L33-L50)按蒙版绿色通道和强度加色，再按着色前后明度比缩放 | 绿色通道是这套模型的约定。纯黑像素且蒙版为零时比值会出现 `0/0`，无效果时直接返回原色，分母接近零时另行保护 |

[染发文章](https://lymanli.com/blog/ios-gpuimage-hair-segmentation)用共享像素缓冲在 [**Metal**](https://developer.apple.com/metal/) 与 [**OpenGL ES**](https://www.khronos.org/opengles/) 间传纹理。共享存储能减少复制，读写顺序仍要保证。[转换函数](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Common/Utils/SCMetalTextureConverter.m#L94-L145)提交后只等到 [命令被调度](<https://developer.apple.com/documentation/metal/mtlcommandbuffer/waituntilscheduled()>)，取出底层纹理后随即释放包装对象。按 [**Core Video** 的保活要求](<https://developer.apple.com/documentation/corevideo/cvmetaltexturecachecreatetexturefromimage(_:_:_:_:_:_:_:_:_:)>)，应保留 `CVMetalTexture` 到 GPU 完成使用，并确保消费者读取前生产者已写完。异步推理还要给原图和蒙版配同一帧号，否则人物转头时，蒙版可能落后于画面。

## 三、<span id="segments">暂停录制后，如何把各段接回一条时间轴</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-8" data-jobs-toc="v2">3.1、暂停时封段，最后一次停止只触发一次导出 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

若录了 3 秒、暂停 5 秒、再录 2 秒，用户希望得到 5 秒的成片。直接跳过暂停期间的写入，再照抄一直前进的采集时间戳，会把这 5 秒空档带回来。[分段录制原文](https://blog.csdn.net/m0_37677536/article/details/90439399)选择每次暂停都结束一个文件，恢复时新开文件。这样还能在确认前删除最后一段。

VideoRecorder_iOS 的[暂停与停止](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/YHVideoRecordVC.m#L185-L213)共用一个布尔值。暂停把它设为假，此时按停止会被当成“还没开始录制”。[结束一段](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/YHVideoRecordVC.m#L385-L395)时立即登记地址，末段固定等 0.5 秒再合成，而它调用的[写入器](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/libs/GPUImage/iOS/GPUImageMovieWriter.m#L324-L360)支持异步完成。固定延时无法证明文件已可读。

**建议把录制意图和文件完成状态分开。** 每开一段就分配序号和独立的文件地址。暂停或停止先让该段停止接收新样本，等已提交的写入返回，再请求结束。按 [**AVFoundation** 写入完成规则](<https://developer.apple.com/documentation/avfoundation/avassetwriter/finishwriting(completionhandler:)>)检查状态和错误，成功段按序号进入合成列表，不能按回调先后排序。

| 用户动作 | 应有结果 |
| --- | --- |
| 正在录制时暂停 | 当前段进入收尾。已经完成的段仍可预览 |
| 暂停中按停止 | 不创建空段。等待未完成的段，再按序合成 |
| 收尾期间又按停止 | 复用已发出的结束请求，避免重复导出 |
| 一段写入失败或没有有效视频 | 指明段号和失败原因，保留可用素材。用户确认舍弃失败段后再重算时间轴 |

[SimpleCam 的保存逻辑](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/VideoResult/ViewController/SCVideoResultViewController.m#L144-L167)把预览和导出拆开。预览按段轮播，只有一段时直接保存，多段确认后才导出。但[导出回调](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Common/Utils/SCAssetHelper.m#L36-L49)没有判断成败就调用后续保存逻辑。应分别记录“文件写完”“合成导出成功”“相册写入成功”，哪一步失败就从哪一步恢复。

### 3.2、<span id="offset">如何保留音轨的起始偏移</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[VideoRecorder_iOS 的拼接循环](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/YHVideoRecordVC.m#L406-L435)和 [SimpleCam 的合成工具](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Common/Utils/SCAssetHelper.m#L82-L132)都按整个资源时长请求插入轨道，未用每次插入的成败决定是否推进时间轴。音轨可能缺失、短于视频，或在视频起点之后才开始。先确定本段要保留的视频区间，再算每条轨道实际能贡献什么。

设要保留的源视频区间为 `S`，它在成片中的起点为 `T`。对每条源轨道，取 `R = S ∩ 轨道有效区间`。若交集非空，把 `R` 插入 `T + (R.start − S.start)`。以视频为准的剪辑中，本段处理成功后只推进一次 `T = T + S.duration`。用 [**CMTimeRange**](https://developer.apple.com/documentation/coremedia/cmtimerange) 做区间运算，检查[插入结果](<https://developer.apple.com/documentation/avfoundation/avmutablecompositiontrack/inserttimerange(_:of:at:)>)，需要时给音轨补空区间。

| 段 | 源视频区间（秒） | 源音频区间（秒） | 成片视频（秒） | 成片音频（秒） |
| --- | --- | --- | --- | --- |
| A | `[0, 3)` | `[0, 3)` | `[0, 3)` | `[0, 3)` |
| B | `[0, 2)` | `[0.12, 2)` | `[3, 5)` | `[3.12, 5)` |
| C | `[1, 2)` | 无音轨 | `[5, 6)` | 保留这一秒静音 |

B 的声音从 `3.12` 秒开始。把它放在 `3.00` 秒会让声音提前 120 毫秒。C 从源文件的第 1 秒开始截取，实际只占 1 秒。若原始音画就不同步，这套算法会保留原有误差，仍需单独校准。片段方向或画幅不同时，还要逐段核对旋转矩阵、输出画布和裁剪方式。

### 3.3、<span id="encode">水印、时间戳和编码器收尾</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[动态水印](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/YHVideoRecordVC.m#L132-L150)按视频回调替换拆出的 GIF 帧。示例的 `time.value / (time.timescale / 1000)` 先做整数除法，`timescale = 600` 时分母为零。对有效、有限且同一时间轴的时间，先求相对首帧的差值，再转成秒。若 GIF 三帧分别持续 40、80、120 毫秒，循环周期就是 240 毫秒。对经过时间取模后，落在 `[120, 240)` 的画面都选第三帧，不能统一按 100 毫秒换图。

[**FFmpeg**](https://ffmpeg.org/) 路径还有一层[编码前的 BMP 叠加](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L801-L815)，它不会自动出现在相机预览里。[原文](https://blog.csdn.net/m0_37677536/article/details/93216200)分别讲了旧编码调用、收发接口和推流。读代码时先区分写 MP4 的 `YHNAVRecord` 与[使用 FLV 封装的推流分支](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHRtmpRecord.m#L248-L265)。不要直接沿用样例中的推流地址。

| 源码中的做法 | 问题与改法 |
| --- | --- |
| [按名字找编码器](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L130-L154)只取编码格式 ID，随后又[按格式 ID 查找](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L308-L321) | H.264 可以有多种实现。仅凭文章里的“软编码”或代码中的 `h264_videotoolbox` 字样都无法判定实际路径。记录最终打开的编码器名称，需要确认硬件加速时还要检查实际会话 |
| [视频帧用计数器赋显示时间](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L525-L544)，收到包以后才递增 | 编码器可以先缓存输入。采集时间和输出包数不能混用。以同一个采集起点换算音视频时间，音频还要计入首样本偏移并按累计采样数推进。封装前把包时间从编码器时间基换到流时间基 |
| [音频](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L436-L475)和[视频](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L569-L597)各发送一次只接收一次，所有负返回值走失败分支 | 一次输入可能暂时没有包，也可能有多个包。发送遇到 `EAGAIN` 时先取出已有输出，再重送同一输入。发送成功后循环接收，直至 `EAGAIN` 才需要下一份输入 |
| [停止时直接写文件尾](https://github.com/huizai0705/VideoRecorder_iOS/blob/6d74517d390baa03994b629e518baa50dd394891/RecordVideo/FFmpegRecorder/YHNAVRecord.m#L176-L190) | 停止接收新样本后，先把滤镜、重采样器和音频缓存中剩余的有效数据送入编码器。每个编码器成功送入空帧指针 `NULL` 后，持续取包到 `AVERROR_EOF`，交错写完全部包再写文件尾。其他错误单独处理 |

这里的收发条件来自 [FFmpeg 编解码 API](https://ffmpeg.org/doxygen/trunk/group__lavc__encdec.html)。同样要检查第一帧。[SimpleCam 的视频写入分支](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCGPUImageMovieWriter.m#L748-L754)即便追加像素失败，也会放行音频。它的 [`allowWriteAudio`](https://github.com/lmf12/SimpleCam/blob/0a6143eb0feedce629fdb6aad5d79609e7170583/SimpleCam/Camera/Model/SCGPUImageMovieWriter.m#L13-L17) 还是文件级静态变量。若产品要求从第一帧画面开始计时，每个写入器应独立记录首次成功写入，按同一时钟处理先到的音频。

## 四、<span id="loop">循环播放为什么会无声，关闭自动播放为何仍会启动</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

RepeatPlayer 用 `AVPlayerItem` 表示一份正在播放的媒体，用 `AVPlayer` 控制时间，用 `AVPlayerLayer` 显示画面。它[把结束通知限定到当前播放项](https://github.com/alstonwei/RepeatPlayer/blob/3ec8eee35dca4321722f2e846d28ad5d8ca975a6/RepeatPlayer/RepeatPlayer/RepeatPlayer.m#L25-L37)，这点值得保留。真正影响调用者的是[公开属性](https://github.com/alstonwei/RepeatPlayer/blob/3ec8eee35dca4321722f2e846d28ad5d8ca975a6/RepeatPlayer/RepeatPlayer/RepeatPlayer.h#L11-L24)和[实现](https://github.com/alstonwei/RepeatPlayer/blob/3ec8eee35dca4321722f2e846d28ad5d8ca975a6/RepeatPlayer/RepeatPlayer/RepeatPlayer.m#L21-L55)之间的差距。

| 调用者做了什么 | 源码实际行为 | 建议 |
| --- | --- | --- |
| 展示前设 `autoPlay = NO` | 读取方法始终返回 `YES`，添加图层时就会播放 | 初始值只设一次，展示时读取真实属性。类方法内部已经展示，若需控制首播就把配置提前 |
| 创建后再设 `playerVolume = 1` | 初始化时把尚未赋值的 `float` 零值写进播放器，之后属性变化没有转发 | 明确有声或静音策略。希望有声就保留[播放器默认音量](https://developer.apple.com/documentation/avfoundation/avplayer/volume)，后续修改同步给播放器 |
| 等待播放结束 | 同时把结束通知名当作键值观察的键，且[观察回调为空](https://github.com/alstonwei/RepeatPlayer/blob/3ec8eee35dca4321722f2e846d28ad5d8ca975a6/RepeatPlayer/RepeatPlayer/RepeatPlayer.m#L66-L77) | 用键值观察处理播放项的 `status` 和错误。用[结束通知](https://developer.apple.com/documentation/avfoundation/avplayeritem/didplaytoendtimenotification)处理正常播完，回到主线程后再核对当前项和更新界面 |

[原循环方法](https://github.com/alstonwei/RepeatPlayer/blob/3ec8eee35dca4321722f2e846d28ad5d8ca975a6/RepeatPlayer/RepeatPlayer/RepeatPlayer.m#L66-L72)收到结束通知后，发起回零并立即播放。若正好切换视频，旧项的回调可能使新视频意外开播。手动循环应在回零完成后同时检查定位成功、仍是原播放项、用户仍希望播放。对时长确定的单条循环素材，可先加载有效时长，再持有 `AVQueuePlayer` 和 [**AVPlayerLooper**](https://developer.apple.com/documentation/avfoundation/avplayerlooper)。它会创建[模板播放项的副本](https://developer.apple.com/documentation/avfoundation/avplayerlooper/loopingplayeritems)，观察原模板无法覆盖每一轮。选用它后去掉手动回零逻辑。

## 五、<span id="controls">一个页面放两个播放器，事件应当归谁</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-13" data-jobs-toc="v2">5.1、控制面板可以拆，播放状态要有明确归属 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

CustomPlayerView 的[外层视图](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Outer/ZNPlayerView.m#L78-L137)协调事件，`ZNPictureView` 管理播放器和画面，`ZNOperationView` 负责按钮与滑杆。[演示页](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/Example/Example/ViewController.m#L21-L41)同时创建了两个实例。把两路视频设成不同长度，先让短的那路播完，就能检查播放器之间是否相互干扰。README 把下载、续播记录和对外事件接口列为计划，不能据此认定已经实现。

| 观察点 | 原实现 | 改进后的判断 |
| --- | --- | --- |
| [谁播完了](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNPictureView.m#L55-L79) | 结束通知的 `object` 传 `nil`，所有实例都能收到其他播放项的结束事件 | 注册时限定当前播放项，回调再核对身份。即使两个实例播放同一 URL，也要按对象区分 |
| [是否可播](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNPictureView.m#L124-L148) | 观察的是播放项，却用播放器的枚举解释状态，凡未就绪都走失败和播完逻辑 | `AVPlayerItem.status` 区分未知、可播、失败。失败读取 `error`，只有正常播完才显示重播 |
| [为什么没有前进](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNPictureView.m#L213-L230) | 拿 `rate == 0` 推断按钮状态 | 把用户希望播放与实际进度分开，用 [`timeControlStatus`](https://developer.apple.com/documentation/avfoundation/avplayer/timecontrolstatus-swift.property) 区分暂停、等待和播放 |
| [谁维护进度](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNPictureView.m#L81-L100) | 面板出现时捕获一次总时长，隐藏动画结束才解除周期观察 | 等时长有效再算比例。更换播放项、销毁或隐藏面板时，用注册时的播放器[成对移除观察令牌](<https://developer.apple.com/documentation/avfoundation/avplayer/removetimeobserver(_:)>)，清空令牌并忽略已过期的回调 |

一种稳妥的换片次序是先让上一次请求失效，解除旧项的通知和属性观察，再替换播放项、重置进度并绑定新的观察。周期回调若由整个播放器长期持有，就每次读取当前项，避免沿用上一条视频的时长。

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">5.2、加载到哪里和还能连续播放多久 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[原实现](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNPictureView.m#L232-L245)用第一段缓存的 `start + duration` 作为进度条终点。[已加载区间](https://developer.apple.com/documentation/avfoundation/avplayeritem/loadedtimeranges)可能不连续。假设已加载 `[0, 8)` 与 `[20, 28)` 两段，播放器刚跳到第 23 秒。

- 第一段的终点是 8 秒。第二段的终点是 28 秒。当前还可以连续播放的媒体时长约为 `28 − 23 = 5` 秒。
- 若当前在第 12 秒，所在位置是空档，连续缓冲为 0。画一条从 0 到 28 秒的实线会把空档画成已加载。
- 先合并重叠或相接的区间，找出包含播放头的区间，再减去当前时间。数组为空或没有命中时显示无连续缓存。这个值不保证网络或解码不会停顿。
- [滑杆计算](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNOperationView.m#L168-L187)前检查总时长是否有限且大于零。直播若支持回看，按当前[可定位区间](https://developer.apple.com/documentation/avfoundation/avplayeritem/seekabletimeranges)映射滑杆，区间会移动，也可能有空档。没有可定位区间时禁用拖动。

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">5.3、暂停后拖动，应当仍然暂停 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

[滑杆事件](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNOperationView.m#L105-L108)只绑定数值变化和控件内抬手。[画面层](https://github.com/lzngit/CustomPlayerView/blob/9fed812372501c2771af375dfcfbb7c84e50e556/ZNPlayerView/Inner/ZNPictureView.m#L247-L271)在每次数值变化时发起定位，时间刻度为 1，抬手后只要准备好就播放。以 95 秒的视频拖到 25% 为例，目标是 23.75 秒。把它传给需要整数分子的 `CMTimeMake` 并取刻度 1，会截成 23 秒。

- **按下**时保存当前播放意图，暂时停止周期回调对滑杆的回写。用户本来就暂停时，滑完也应保持暂停。
- **移动**时先更新预览时间。需要实时预览时，沿用 [Apple QA1820](https://developer.apple.com/library/archive/qa/qa1820/_index.html) 的思路，每次只让一个定位请求执行，其间只记最新目标。例如 23.75 秒可表示为 `14250/600`，实际解码落点还受媒体与容差影响。
- **结束**时处理控件内外抬手和取消。旧请求完成后若目标已变，就继续追到最新目标。只有最后一次成功、仍是同一个播放项、且用户仍希望播放时才恢复。中途按暂停优先于拖动前保存的意图。

## 六、<span id="experiment">用一个两秒样片验证时间戳</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

下面生成[第 3.2 节](#offset)的 B 段。需要本机提供 `ffmpeg` 和 [**ffprobe**](https://ffmpeg.org/ffprobe.html)。在可写目录运行，`-n` 防止覆盖同名文件。测试音轨是数字静音，只用来测时间偏移。

```shell
ffmpeg \
  -n \
  -v error \
  -f lavfi \
  -i "testsrc2=size=160x90:rate=25:duration=2" \
  -itsoffset 0.12 \
  -f lavfi \
  -i "anullsrc=r=48000:cl=mono:d=1.88" \
  -c:v mpeg4 \
  -bf 2 \
  -c:a pcm_s16le \
  two-seconds.mov

ffprobe \
  -v error \
  -show_entries stream=codec_type,time_base,start_time,duration \
  -of compact \
  two-seconds.mov

ffprobe \
  -v error \
  -select_streams v:0 \
  -show_packets \
  -show_entries packet=pts_time,dts_time,duration_time \
  -of compact \
  two-seconds.mov
```

本机用 FFmpeg 9.1 得到以下结果。音频起点加上时长为 `0.12 + 1.88 = 2.00` 秒，恰好和视频同时结束。

| 轨道 | 时间基 | 起点（秒） | 时长（秒） |
| --- | --- | ---: | ---: |
| 视频 | `1/12800` | 0.000 | 2.000 |
| 音频 | `1/48000` | 0.120 | 1.880 |

再看前四个视频包。显示时间戳（PTS）告诉播放器何时呈现，解码时间戳（DTS）描述解码顺序。该样片允许 B 帧，后显示的参考画面可能先被解码。

| 文件中的包序 | PTS（秒） | DTS（秒） |
| --- | ---: | ---: |
| 1 | 0.000 | −0.040 |
| 2 | 0.120 | 0.000 |
| 3 | 0.040 | 0.040 |
| 4 | 0.080 | 0.080 |

按包读取时，第 3 包的 PTS 小于第 2 包，DTS 仍递增。仅凭这一处倒序就强改 PTS，会破坏正常的重排。不同编码器输出的包顺序可能不同。诊断实际文件时，先按轨道和时间基解释数值，再检查接缝两侧的显示时间、声音起点和末包时长。

**真机回归建议**

| 操作 | 通过条件 |
| --- | --- |
| 开始后立即停止、暂停中停止、快速连按停止 | 无有效帧给出提示，有有效段只导出一次，失败不误报保存成功 |
| 两段各录一次击掌，中间暂停 5 秒，第二段切换滤镜 | 成片无额外的 5 秒空档，两次声画同步，滤镜只影响预期画面 |
| 一路 3 秒，另一路 10 秒，随后互换播放地址 | 短片结束只改变自己的面板，旧通知不会重置新视频 |
| 暂停后连续拖动，在控件外松手，并在定位中切换视频 | 最终位置服从最后一次有效操作，暂停意图保留，旧请求不能启动新片 |

## 七、<span id="sources">参考来源</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### <span id="jobs-toc-heading-18" data-jobs-toc="v2">7.1、四个项目的阅读版本 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

> 仓库名链接到原始入口，提交号链接到本次阅读的固定版本。正文中的实现链接直接定位到该版本的源码行。

| 作者与仓库 | 提交 | 重点文件 |
| --- | --- | --- |
| [**huizai0705/VideoRecorder_iOS**](https://github.com/huizai0705/VideoRecorder_iOS) | [6d74517d3](https://github.com/huizai0705/VideoRecorder_iOS/tree/6d74517d390baa03994b629e518baa50dd394891) | `YHVideoRecordVC.m`、`YHFFmpegRecordVC.m`、`YHNAVRecord.m` |
| [**lmf12/SimpleCam**](https://github.com/lmf12/SimpleCam) | [0a6143eb0](https://github.com/lmf12/SimpleCam/tree/0a6143eb0feedce629fdb6aad5d79609e7170583) | `SCCameraManager.m`、`SCFilterHandler.m`、`SCAssetHelper.m` |
| [**alstonwei/RepeatPlayer**](https://github.com/alstonwei/RepeatPlayer) | [3ec8eee35](https://github.com/alstonwei/RepeatPlayer/tree/3ec8eee35dca4321722f2e846d28ad5d8ca975a6) | `RepeatPlayer.h`、`RepeatPlayer.m` |
| [**lzngit/CustomPlayerView**](https://github.com/lzngit/CustomPlayerView) | [9fed81237](https://github.com/lzngit/CustomPlayerView/tree/9fed812372501c2771af375dfcfbb7c84e50e556) | `ZNPlayerView.m`、`ZNPictureView.m`、`ZNOperationView.m` |

### <span id="jobs-toc-heading-19" data-jobs-toc="v2">7.2、作者配套文章与技术依据 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- huizai0705 的 [GPUImage 短视频录制、暂停与水印](https://blog.csdn.net/m0_37677536/article/details/90439399)和 [FFmpeg 编码、AVFilter 水印与推流](https://blog.csdn.net/m0_37677536/article/details/93216200)分别说明分段拼接与独立编码路径。
- Lyman 的 [相机与滤镜链](https://lymanli.com/blog/ios-gpuimage-camera)、[人脸关键点](https://lymanli.com/blog/ios-gpuimage-face-detect)、[静态和动态分屏](https://lymanli.com/blog/ios-gpuimage-split-filter)、[染发与纹理共享](https://lymanli.com/blog/ios-gpuimage-hair-segmentation)分别对应取帧、坐标、缓存复用与跨框架同步。
- 播放和剪辑的接口语义以 [**Apple AVFoundation**](https://developer.apple.com/documentation/avfoundation) 为准。包的收发和封装可对照 [编解码状态机](https://ffmpeg.org/doxygen/trunk/group__lavc__encdec.html)与 [复用示例](https://ffmpeg.org/doxygen/trunk/mux_8c-example.html)。各节另附直接对应的 API 链接。
- 同目录延伸阅读包括 [音视频协议与封装](../音视频/)和 [直播项目核心技术研讨](../swift直播项目核心技术研讨/)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
