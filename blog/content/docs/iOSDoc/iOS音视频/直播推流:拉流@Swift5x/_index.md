---
title: "直播推流:拉流@Swift5x"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 990
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、采集端与服务器 - 二、推流日志 - 三、浏览器拉流 ## 🔥 前言 > 当前总行数：46（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） 启动随仓直播示例。服务器仍在示例的 local-live-server/ 运行。 ## 一、采集端与服务器 🔼 🔽 - 服务器（本地）：以MacOS和"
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

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、采集端与服务器](#setup)
- [二、推流日志](#logs)
- [三、浏览器拉流](#playback)

</details>
<!-- jobs-toc:end -->

## 🔥 <span id="前言">前言</span>

> 当前总行数：46（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[启动随仓直播示例](<../../Scripts/【MacOS】⚙️双击运行本地直播服务器.command/README.md>)。服务器仍在示例的 `local-live-server/` 运行。

## 一、<span id="setup">采集端与服务器</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 服务器（本地）：以**MacOS**和本地局域网为基础，辅以[**Homebrew**](https://brew.sh/) ➤ [**node**](https://nodejs.org/en) ➤ [**node-media-server@2.3.8**](https://github.com/codivoire/node-media-server)

- 视频采集端：**iOS**@[**Swift**](https://www.swift.org/)5x➕ [**HaishinKit**](https://github.com/HaishinKit/HaishinKit.swift) ➤ 输出视频流

- 服务器端（本地）：利用**Apple主导的HLS技术**切片成<font size=5>`*.ts`</font>格式，➤ 进行推流
  * 因为是直播，所以<font size=5>`*.ts`</font>文件，<font color=red>**滚动生成，阅后即焚**</font>
  

## 二、<span id="logs">推流日志</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 推流的效果（日志）
  
  * 建立推流成功输出
  
    ```shell
    12/9/2025 11:07:44 74341 [INFO] [rtmp connect] id=QJ4MR2YV ip=::ffff:192.168.2.2 app=live args={"swfUrl":null,"audioFourCcInfoMap":{"Opus":2},"app":"live","objectEncoding":0,"videoCodecs":128,"tcUrl":"rtmp://192.168.65.91:1935/live","audioCodecs":1024,"fpad":false,"flashVer":"FMLE/3.0 (compatible; FMSc/1.0)","videoFunction":1,"fourCcList":["hvc1","Opus"],"videoFourCcInfoMap":{"hvc1":3},"capsEx":0,"capabilities":239,"pageUrl":null}
    12/9/2025 11:07:45 74341 [INFO] [rtmp publish] New stream. id=QJ4MR2YV streamPath=/live/jobs_test streamId=1
    [postPublish] {
      id: undefined,
      StreamPath: '/live/jobs_test',
      args: [Object: null prototype] {}
    }
    12/9/2025 11:07:45 74341 [INFO] [Transmuxing HLS] /live/jobs_test to $HOME/Documents/Gits/JobsDocs/直播推流:拉流@Swift5x/local-live-server/media/live/jobs_test/index.m3u8
    12/9/2025 11:07:45 74341 [INFO] [rtmp connect] id=4LJDLZKI ip=::ffff:127.0.0.1 app=live args={"app":"live","flashVer":"LNX 9,0,124,2","tcUrl":"rtmp://127.0.0.1:1935/live","fpad":false,"capabilities":15,"audioCodecs":4071,"videoCodecs":252,"videoFunction":1}
    12/9/2025 11:07:45 74341 [INFO] [rtmp play] Join stream. id=4LJDLZKI streamPath=/live/jobs_test  streamId=1 
    12/9/2025 11:07:45 74341 [INFO] [rtmp publish] Handle audio. id=QJ4MR2YV streamPath=/live/jobs_test sound_format=10 sound_type=2 sound_size=1 sound_rate=3 codec_name=AAC 48000 1ch
    12/9/2025 11:07:45 74341 [INFO] [rtmp publish] Handle video. id=QJ4MR2YV streamPath=/live/jobs_test frame_type=1 codec_id=7 codec_name=H264 0x0
    ```
  
  * 采样设备黑屏输出
  
    ```shell
    12/9/2025 11:09:01 74341 [INFO] [rtmp publish] Close stream. id=QJ4MR2YV streamPath=/live/jobs_test streamId=1
    [donePublish] {
      id: undefined,
      StreamPath: '/live/jobs_test',
      args: [Object: null prototype] {}
    }
    12/9/2025 11:09:01 74341 [INFO] [rtmp disconnect] id=QJ4MR2YV
    12/9/2025 11:09:01 74341 [INFO] [rtmp play] Close stream. id=4LJDLZKI streamPath=/live/jobs_test streamId=1
    12/9/2025 11:09:01 74341 [INFO] [rtmp disconnect] id=4LJDLZKI
    12/9/2025 11:09:01 74341 [INFO] [Transmuxing end] /live/jobs_test
    ```
  

## 三、<span id="playback">浏览器拉流</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 拉流的效果
  
  * [**Google@Chrome浏览器**](https://www.google.com/intl/zh-CN/chrome/)不支持**HLS**，[**需要做特殊处理**](#对Chrome的特殊处理)
  
    ![image-20251209102115230](./assets/image-20251209102115230.png)
  
  * Apple自带的Safari浏览器天生支持**HLS**
  
    ![image-20251209102646523](./assets/image-20251209102646523.png)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
