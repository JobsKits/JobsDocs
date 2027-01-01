---
title: "React Native 相关经验"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 540
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、从熟悉的列表开始 - 1.1、OC、Swift、SwiftUI 开发者先认这张表 - 1.2、写的是哪门语言，手机上跑的又是什么 - 二、先建一个能独立运行的工程 - 2.1、用空白 TypeScript 模板固定入口 - 2.2、在哪个文件里改，什么时候要重新构建 - 三、出门清单，两个文件跑完一次完整"
bookCollapseSection: false
---


![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、从熟悉的列表开始](#rn-start)
  - [1.1、OC、Swift、SwiftUI 开发者先认这张表](#rn-map)
  - [1.2、写的是哪门语言，手机上跑的又是什么](#rn-runtime)
- [二、先建一个能独立运行的工程](#rn-project)
  - [2.1、用空白 TypeScript 模板固定入口](#rn-create)
  - [2.2、在哪个文件里改，什么时候要重新构建](#rn-files)
- [三、出门清单，两个文件跑完一次完整交互](#rn-demo)
  - [3.1、新建 bag.ts，先决定同名物品怎么处理](#rn-model)
  - [3.2、替换 App.tsx，让界面读取同一份清单](#rn-screen)
  - [3.3、一连做十步，发现乱序、错误勾选和重复提交](#rn-accept)
  - [3.4、不启动模拟器，单独验证清单规则](#rn-check)
- [四、手指点了一下，React 为什么知道该改哪一行](#rn-react)
  - [4.1、顺着一个动作读完全部代码](#rn-flow)
  - [4.2、一次添加为何要同时改变三个值](#rn-state)
  - [4.3、展开运算符复制了哪一层](#rn-immutable)
  - [4.4、初看 JSX，先读花括号里的表达式](#rn-jsx)
- [五、长列表、布局和输入法](#rn-list)
  - [5.1、FlatList 什么时候重画，什么时候会丢状态](#rn-flat)
  - [5.2、从约束布局切换到 Flexbox](#rn-flex)
  - [5.3、安全区、输入焦点与键盘避让](#rn-keyboard)
- [六、应用、页面和异步任务各有自己的生命周期](#rn-lifecycle)
  - [6.1、哪个回调相当于 viewDidAppear](#rn-when)
  - [6.2、给应用状态加一个观察窗口](#rn-appstate)
  - [6.3、复现后发先回，为什么输入雨伞却出现雨衣](#rn-race)
  - [6.4、冷启动为什么又只剩最初三件](#rn-storage)
- [七、同一份代码如何照顾两个原生平台](#rn-platform)
  - [7.1、先分清目录里哪一部分应该共享](#rn-split)
  - [7.2、已有一个 Swift 或 OC 类，如何接到 JavaScript](#rn-native)
  - [7.3、能看见开发页，离交付还差什么](#rn-build)
- [八、排错先判断卡在哪一层](#rn-debug)
  - [8.1、现象、第一步和复核动作](#rn-fix)
  - [8.2、哪个工具回答哪个问题](#rn-tools)
- [九、面试追问，用这份清单回答](#rn-qa)
  - [9.1、标题已经够直观，为什么还要 ID](#rn-qa-id)
  - [9.2、为什么不用 Effect 监听数组，再更新剩余数](#rn-qa-effect)
  - [9.3、勾选后明明更新了状态，为什么行还没变](#rn-qa-selector)
  - [9.4、什么时候应该拆分两端实现](#rn-qa-platform)
  - [9.5、旧请求返回时页面还在，为什么也会出错](#rn-qa-async)
- [十、从会抄到会改](#rn-practice)
  - [10.1、三个改动，三个验收条件](#rn-tasks)
  - [10.2、验证范围和继续阅读](#rn-scope)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：541（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）
>
> 从 [**iOS**](https://developer.apple.com/ios/) 转过来，先做一份「出门清单」。列表里有两把同名的雨伞，勾选其中一把，切换筛选，再滚动回来。另一把应该仍然待装。

## 一、<span id="rn-start">从熟悉的列表开始</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 [**UIKit**](https://developer.apple.com/documentation/uikit) 里做这个页面，我会先建一个 `UITableViewController`，准备数据源，等用户勾选后更新模型和对应的行。用 React Native 写同一个页面，先问三个问题。

- **谁拥有清单？** 页面持有完整数据。每一行只接收一个物品和一个动作回调。
- **点到的是哪一把雨伞？** 通过物品 ID 判断。名称可以重复，行号会被筛选改变。
- **「还差几件」存在哪儿？** 每次从完整清单数出来。只有一个地方保存「装好了没有」。

想先看效果，按[建空工程](#rn-create)、[加数据文件](#rn-model)、[替换页面](#rn-screen)、[对照操作结果](#rn-accept)顺序走。已有项目遇到问题，直接看[排错表](#rn-fix)。也可打开[专题官网](../reactnativedoc/官网/html-index-html/)阅读，早期工具说明和安装日志见[原始笔记](../reactnative/)。

### 1.1、<span id="rn-map">OC、Swift、SwiftUI 开发者先认这张表</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> [**Objective-C**](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/Introduction/Introduction.html) 和 <u>[**Swift**](https://www.swift.org/)</u> 都能调用 UIKit。下表按任务对照 UIKit、[**SwiftUI**](https://developer.apple.com/xcode/swiftui/) 和 React Native 的常见入口。

| 要做什么 | UIKit | SwiftUI | React Native |
| --- | --- | --- | --- |
| 组织页面内容 | `UIViewController` 的视图层级 | `View.body` | 函数组件返回 JSX，路由决定页面切换 |
| 横排和竖排 | `UIStackView` | `HStack`、`VStack` | `View` 配 `flexDirection` |
| 显示一段文字 | `UILabel` | `Text` | `Text`，普通字符串要放在文本组件里 |
| 输入物品名 | `UITextField` 及编辑回调 | `TextField` 和 `Binding` | `TextInput` 的 `value`、`onChangeText` |
| 点一行切换状态 | 单元格选择代理 | `Button` 或 `Toggle` | `Pressable` 的 `onPress` |
| 列表与行身份 | 数据源、模型 ID、差量快照 | `List`、`ForEach` | `FlatList`、`data`、`keyExtractor` |
| 往下传值 | 初始化参数或属性 | `let` 属性 | 只读 props |
| 往上报告动作 | 代理、Block、闭包 | 回调或绑定 | 回调 prop，例如 `onToggle(id)` |
| 保存局部输入 | 控制器属性 | `@State` | `useState`，相关联的多步变化也可用 `useReducer` |
| 多层传递主题 | 特征环境或主题服务 | `Environment` | Context、`useContext` |
| 持有输入框引用 | 控件属性 | 焦点与代理 | `useRef`，改变 `current` 不会主动刷新 UI |
| 跟踪应用前后台 | 应用和场景通知 | `scenePhase` | `AppState`，另行观察路由是否获得焦点 |

### 1.2、<span id="rn-runtime">写的是哪门语言，手机上跑的又是什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[**TypeScript**](https://www.typescriptlang.org/) 用于描述类型，运行时执行的是 [**JavaScript**](https://developer.mozilla.org/zh-CN/docs/Web/JavaScript)。`.tsx` 文件能写 JSX，例如 `<Text>雨伞</Text>`。[**React**](https://react.dev/) 负责组件、状态和更新计算。React Native 把宿主组件的变化落实到相应平台。开发时看到的 [**Metro**](https://metrobundler.dev/) 负责解析依赖、转换源码和打包。

举个具体例子。点「雨伞」以后，回调拿到 `id`，把动作交给页面。页面用新数据重新计算可见行和剩余数。React 根据类型和键识别前后对应关系，渲染器提交需要发生的界面变化。函数组件再次执行，不代表手机会把所有原生控件拆掉重建。

**第一次阅读术语时，把它们放回出错的位置。**

| 名字 | 它负责的事 | 遇到哪种问题时会查它 |
| --- | --- | --- |
| [**Node.js**](https://nodejs.org) | 在开发机运行脚手架、构建和测试工具 | 本机命令无法启动、工具链版本不匹配 |
| [**npm**](https://docs.npmjs.com/about-npm) | 解析并安装依赖，执行项目命令 | 锁文件和已安装包不一致 |
| Metro | 解析入口和依赖，生成应用要加载的代码包 | 模块路径错误、平台文件选错、转换失败 |
| [**Hermes**](https://reactnative.dev/docs/hermes) | React Native 常用的 JavaScript 引擎 | 运行时堆栈、启动开销、不同引擎下的行为 |
| [**Fabric**](https://reactnative.dev/architecture/fabric-renderer) | 新架构中的宿主视图渲染器 | 视图布局、挂载以及原生视图接入 |
| Turbo Native Module | 向 JavaScript 暴露原生能力 | 原生方法在当前安装包中找不到 |
| [**Codegen**](https://reactnative.dev/docs/the-new-architecture/what-is-codegen) | 根据规范生成两端互操作所需的代码 | 接口签名变更以后原生构建报错 |

## 二、<span id="rn-project">先建一个能独立运行的工程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="rn-create">用空白 TypeScript 模板固定入口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

这里选 [**Expo**](https://expo.dev/) 的 `blank-typescript` 模板，刻意把入口固定在 `App.tsx`。默认多页面模板可能已经包含 [**Expo Router**](https://docs.expo.dev/router/introduction/)，不能在根目录随手放一个同名文件就期待它被加载。可先核对 [create-expo-app 模板说明](https://docs.expo.dev/more/create-expo/)。

在电脑上准备 Node.js 的受支持 LTS 版本和 npm。选择一个允许创建练习目录的位置，确认没有同名工程。首次执行会联网下载模板和依赖。

<details>
<summary><b>创建 PackList，安装安全区与系统外观支持，启动开发服务器</b></summary>

```shell
npx create-expo-app@latest PackList \
  --template blank-typescript
cd PackList
npx expo install react-native-safe-area-context expo-system-ui
npx expo start
```

</details>

打开 `app.json`，在已有的 `expo` 对象里把 `userInterfaceStyle` 设为 `"automatic"`。保留名称、图标等原有配置。根据 [Expo 外观说明](https://docs.expo.dev/develop/user-interface/color-themes/)，[**Android**](https://developer.android.com/) 开发构建还需要 `expo-system-ui` 支持这一配置。若改了已编译客户端的原生配置，重新构建后观察。

- 在 [**MacOS**](https://www.apple.com/macos/) 上用 [**Xcode**](https://developer.apple.com/xcode) 安装可用的模拟器运行时。启动开发服务器后按 `i` 打开 iOS 模拟器。
- 用 [**Android Studio**](https://developer.android.com/studio?hl=zh-c) 建立并启动虚拟设备，再按 `a`。报找不到设备，先确认虚拟设备已进入桌面。
- 手机可用与工程 SDK 兼容的 [**Expo Go**](https://expo.dev/go) 做基础练习。确认开发机和手机互通。若提示需要登录，按[启动说明](https://docs.expo.dev/get-started/start-developing/)核对命令行和客户端账号。
- 先确认模板能显示，再改业务代码。运行服务器的终端留着，下面的类型检查在另一个终端里进入 `PackList` 根目录执行。

### 2.2、<span id="rn-files">在哪个文件里改，什么时候要重新构建</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 看到的文件或目录 | 先确认的事 |
| --- | --- |
| `package.json` | 看 `main` 找入口，看 `scripts` 找当前项目的命令，核对 React、React Native 和 Expo 版本 |
| `package-lock.json` | 本例使用 npm，团队项目沿用仓库已有的包管理器和锁文件 |
| `index.ts` 或其他启动文件 | 顺着入口找实际注册的根组件，保留模板的注册逻辑 |
| `App.tsx` | 本文空白模板的根组件，第三章替换这里 |
| `bag.ts` | 新建的纯数据文件，与 `App.tsx` 平级 |
| `tsconfig.json` | TypeScript 的类型检查、模块解析与 JSX 配置 |
| `app.json` 或 `app.config.*` | 应用标识、系统外观、图标、插件等配置 |
| `ios/`、`android/` | 可能由工具生成，也可能由团队直接维护。先判明归属，避免覆盖手写原生改动 |

修改字符串和页面逻辑通常只需要重新加载 JavaScript。新增客户端里没有的原生模块、修改原生权限或原生代码，则要构建并安装包含这些改动的应用。Expo Go 内置了一组固定能力，项目自己的[开发构建](https://docs.expo.dev/develop/development-builds/introduction/)可以包含自定义原生依赖。

**旧稿里有 `react-native init`、`react-native link` 和具体版本的终端输出。** 它们可以帮你辨认旧项目当时的环境。今天从零建工程，本文走上面的 Expo 模板。明确需要直接管理原生工程时，按 [Community CLI 官方路线](https://reactnative.dev/docs/getting-started-without-a-framework)核对初始化入口。已有原生应用集成 React Native 时，先确认谁负责启动原生进程和加载第一个页面。

## 三、<span id="rn-demo">出门清单，两个文件跑完一次完整交互</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="rn-model">新建 bag.ts，先决定同名物品怎么处理</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

初始清单有 `1 号身份证`、`2 号充电器`、`3 号雨伞`。其中充电器已经装好。后来又添加一把雨伞，给它 `4` 号，显示在最前面。**业务身份由 ID 决定，标题只负责显示。**

<details>
<summary><b>bag.ts · 状态、四种动作与筛选结果</b></summary>

```typescript
export type Item = Readonly<{
  id: string
  title: string
  packed: boolean
}>

export type State = Readonly<{
  items: readonly Item[]
  draft: string
  pendingOnly: boolean
  nextID: number
}>

export type Action =
  | { type: 'input'; value: string }
  | { type: 'add' }
  | { type: 'toggle'; id: string }
  | { type: 'filter'; value: boolean }

export const initialState: State = {
  items: [
    { id: '1', title: '身份证', packed: false },
    { id: '2', title: '充电器', packed: true },
    { id: '3', title: '雨伞', packed: false },
  ],
  draft: '',
  pendingOnly: false,
  nextID: 4,
}

export function reduceBag(state: State, action: Action): State {
  switch (action.type) {
    case 'input':
      return { ...state, draft: action.value }
    case 'add': {
      const title = state.draft.trim()
      if (!title) return state

      const item: Item = {
        id: String(state.nextID),
        title,
        packed: false,
      }
      return {
        ...state,
        items: [item, ...state.items],
        draft: '',
        nextID: state.nextID + 1,
      }
    }
    case 'toggle':
      return {
        ...state,
        items: state.items.map(item =>
          item.id === action.id
            ? { ...item, packed: !item.packed }
            : item
        ),
      }
    case 'filter':
      return { ...state, pendingOnly: action.value }
  }
}

export function selectBag(state: State) {
  const pending = state.items.filter(item => !item.packed)
  return {
    visible: state.pendingOnly ? pending : state.items,
    remaining: pending.length,
    total: state.items.length,
  }
}
```

</details>

这里的 `nextID` 只服务于一次内存会话。若接入数据库或多人同步，应该使用持久的唯一标识，并设计本地临时 ID 与服务端 ID 的映射。不能依赖数组长度，删除一行以后长度可能重复。

### 3.2、<span id="rn-screen">替换 App.tsx，让界面读取同一份清单</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

保留模板的启动文件。以下代码完整替换 `App.tsx`。注意 `SafeAreaView` 来自 [**react-native-safe-area-context**](https://docs.expo.dev/versions/latest/sdk/safe-area-context/)。入口负责安全区与主题，页面负责状态，行组件把动作和 ID 交回页面。

<details>
<summary><b>App.tsx · 输入、勾选、筛选、动态主题与空态</b></summary>

```tsx
import React, { createContext, useContext, useReducer } from 'react'
import {
  FlatList, KeyboardAvoidingView, Platform, Pressable,
  StatusBar, StyleSheet, Switch, Text, TextInput,
  useColorScheme, View,
} from 'react-native'
import {
  SafeAreaProvider, SafeAreaView,
} from 'react-native-safe-area-context'
import { initialState, reduceBag, selectBag } from './bag'
import type { Item } from './bag'

const light = {
  page: '#F6F7FA', text: '#182B37', rule: '#ABB7C0',
  accent: '#006250', onAccent: '#FFFFFF',
}
const dark = {
  page: '#111A22', text: '#EFF5FA', rule: '#687985',
  accent: '#91EBD2', onAccent: '#102B22',
}
const Theme = createContext(light)

type RowProps = {
  item: Item
  onToggle: (id: string) => void
}

function BagRow({ item, onToggle }: RowProps) {
  const colors = useContext(Theme)

  return (
    <Pressable
      accessibilityRole="checkbox"
      accessibilityState={{ checked: item.packed }}
      accessibilityLabel={item.title}
      onPress={() => onToggle(item.id)}
      style={[styles.line, { borderBottomColor: colors.rule }]}
    >
      <Text style={[styles.expand, { color: colors.text }]}>
        {item.title}
      </Text>
      <Text style={{ color: colors.accent }}>
        {item.packed ? '已装' : '待装'}
      </Text>
    </Pressable>
  )
}

function BagScreen() {
  const colors = useContext(Theme)
  const [state, dispatch] = useReducer(reduceBag, initialState)
  const { visible, remaining, total } = selectBag(state)
  const disabled = !state.draft.trim()
  const add = () => dispatch({ type: 'add' })

  return (
    <KeyboardAvoidingView
      style={styles.expand}
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
    >
      <Text style={[styles.title, { color: colors.text }]}>
        出门清单
      </Text>
      <Text accessibilityLiveRegion="polite" style={{ color: colors.text }}>
        共 {total} 件，还差 {remaining} 件
      </Text>
      <View style={[styles.line, { borderBottomColor: colors.rule }]}>
        <TextInput
          accessibilityLabel="物品名称"
          placeholder="还要带什么？"
          placeholderTextColor={colors.text}
          style={[styles.expand, { color: colors.text, minHeight: 48 }]}
          value={state.draft}
          onChangeText={value => dispatch({ type: 'input', value })}
          returnKeyType="done"
          onSubmitEditing={add}
        />
        <Pressable
          accessibilityRole="button"
          accessibilityState={{ disabled }}
          disabled={disabled}
          onPress={add}
          style={[
            styles.button,
            { backgroundColor: colors.accent, opacity: disabled ? 0.5 : 1 },
          ]}
        >
          <Text style={{ color: colors.onAccent }}>添加</Text>
        </Pressable>
      </View>
      <View style={[styles.line, { borderBottomColor: colors.rule }]}>
        <Text style={[styles.expand, { color: colors.text }]}>只看待装</Text>
        <Switch
          accessibilityLabel="只看待装"
          value={state.pendingOnly}
          onValueChange={value => dispatch({ type: 'filter', value })}
        />
      </View>
      <FlatList
        style={styles.expand}
        data={visible}
        keyExtractor={item => item.id}
        keyboardShouldPersistTaps="handled"
        renderItem={({ item }) => (
          <BagRow
            item={item}
            onToggle={id => dispatch({ type: 'toggle', id })}
          />
        )}
        ListEmptyComponent={
          <Text style={[styles.empty, { color: colors.text }]}>
            全部装好了，关掉筛选可查看所有物品。
          </Text>
        }
      />
    </KeyboardAvoidingView>
  )
}

export default function App() {
  const night = useColorScheme() === 'dark'
  const colors = night ? dark : light

  return (
    <SafeAreaProvider>
      <Theme.Provider value={colors}>
        <SafeAreaView style={[styles.page, { backgroundColor: colors.page }]}>
          <StatusBar barStyle={night ? 'light-content' : 'dark-content'} />
          <BagScreen />
        </SafeAreaView>
      </Theme.Provider>
    </SafeAreaProvider>
  )
}

const styles = StyleSheet.create({
  page: { flex: 1, paddingHorizontal: 20 },
  expand: { flex: 1 },
  title: { fontSize: 28, fontWeight: '700', marginVertical: 12 },
  line: {
    flexDirection: 'row',
    alignItems: 'center',
    minHeight: 56,
    paddingVertical: 6,
    gap: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  button: {
    minHeight: 48, justifyContent: 'center', paddingHorizontal: 16,
    borderRadius: 10,
  },
  empty: { marginTop: 24, textAlign: 'center' },
})
```

</details>

在项目根目录检查类型。命令成功时一般没有输出，若报错先定位第一条。Metro 能生成代码包不代表类型已通过检查。参见 [React Native 的 TypeScript 说明](https://reactnative.dev/docs/typescript)。

<details>
<summary><b>项目类型检查，不写出编译文件</b></summary>

```shell
npx tsc --noEmit
```

</details>

### 3.3、<span id="rn-accept">一连做十步，发现乱序、错误勾选和重复提交</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> ID 仅用于说明，界面仍显示原来的物品名称。以下操作从一次完整重载开始，依次执行。

| 步骤 | 操作 | 从上到下应该看见 | 计数 |
| --- | --- | --- | --- |
| A | 启动 | 身份证、充电器、雨伞 | 共 3 件，还差 2 件 |
| B | 打开「只看待装」 | 身份证、雨伞 | 共 3 件，还差 2 件 |
| C | 勾选雨伞 | 身份证 | 共 3 件，还差 1 件 |
| D | 输入两个空格 | 添加按钮禁用，列表不变 | 共 3 件，还差 1 件 |
| E | 改成前后带空格的「 雨伞 」，点添加 | 新雨伞、身份证，输入框清空 | 共 4 件，还差 2 件 |
| F | 不输入内容，再尝试提交 | 仍然只有一把待装的雨伞 | 共 4 件，还差 2 件 |
| G | 勾选新雨伞 | 身份证 | 共 4 件，还差 1 件 |
| H | 勾选身份证 | 「全部装好了」提示 | 共 4 件，还差 0 件 |
| I | 关闭筛选 | 雨伞、身份证、充电器、雨伞，四行均已装 | 共 4 件，还差 0 件 |
| J | 点最下面那把雨伞 | 第一把仍已装，最后一把变为待装 | 共 4 件，还差 1 件 |

回到 B 时，屏幕上的第二行已经从充电器变成雨伞。假如用显示行号去修改完整数组的第二项，C 就会把充电器勾回来。此时调试器里看操作参数，正确的动作带 `id: '3'`，而不是可见行号 `1`。

### 3.4、<span id="rn-check">不启动模拟器，单独验证清单规则</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

新建与 `bag.ts` 平级的 `checkBag.ts`，下面的检查从初始数据直接增加一把同名雨伞，再勾选新加的那把。它是一组独立用例，不需要先手工走完上表。

<details>
<summary><b>checkBag.ts · 验证空提交、同名项和原始数组</b></summary>

```typescript
import { initialState, reduceBag, selectBag } from './bag'

function expectEqual(actual: unknown, expected: unknown) {
  if (actual !== expected) {
    throw new Error('预期 ' + String(expected) + '，实际 ' + String(actual))
  }
}

const input = reduceBag(initialState, { type: 'input', value: '  雨伞 ' })
const first = reduceBag(input, { type: 'add' })
const second = reduceBag(first, { type: 'add' })
const changed = reduceBag(second, { type: 'toggle', id: '4' })
const filtered = reduceBag(changed, { type: 'filter', value: true })

expectEqual(first.items[0]?.title, '雨伞')
expectEqual(first.draft, '')
expectEqual(second.items.length, 4)
expectEqual(changed.items.find(item => item.id === '3')?.packed, false)
expectEqual(changed.items.find(item => item.id === '4')?.packed, true)
expectEqual(selectBag(filtered).visible.map(item => item.id).join(','), '1,3')
expectEqual(selectBag(initialState).total, 3)
console.log('清单规则通过')
```

</details>

可以用项目已有的测试运行器执行。在未声明 `"type": "module"` 的空白模板里，也可以新建下面这份独立的 `tsconfig.bag.json`，只编译两个纯逻辑文件。保留模板原来的 `tsconfig.json`。如果项目采用 ES 模块，沿用项目已有的测试入口与模块约定。

<details>
<summary><b>tsconfig.bag.json · 给逻辑测试单独指定输出位置</b></summary>

```json
{
  "compilerOptions": {
    "strict": true,
    "target": "ES2022",
    "module": "Node16",
    "types": [],
    "outDir": ".bag-check",
    "noEmitOnError": true
  },
  "files": [
    "bag.ts",
    "checkBag.ts"
  ]
}
```

</details>

在 `PackList` 根目录执行。输出写到 `.bag-check/`。确认首条编译通过再运行第二条，避免执行上一次的旧结果。

<details>
<summary><b>编译独立测试，运行后应输出「清单规则通过」</b></summary>

```shell
npx tsc --project tsconfig.bag.json
node .bag-check/checkBag.js
```

</details>

## 四、<span id="rn-react">手指点了一下，React 为什么知道该改哪一行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<span id="rn-flow">顺着一个动作读完全部代码</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

打开「只看待装」后勾选 `3` 号雨伞。按下面的位置逐个打断点，比从文件第一行读到最后一行更容易建立直觉。

| 位置 | 此刻读到什么 | 下一步 |
| --- | --- | --- |
| `BagRow` 的 `onPress` | 这一行收到的 `item.id` 为 `'3'` | 只上报 ID，行本身不保存第二份勾选状态 |
| `BagScreen` 的 `onToggle` | 业务动作是 `toggle` | `dispatch` 把动作交给 reducer |
| `reduceBag` 的 `case 'toggle'` | 旧数组仍有三件物品 | `map` 创建新数组，只替换 `3` 号对象 |
| `selectBag` | 完整数组三件，未装一件 | 根据筛选条件返回一行 |
| `FlatList` | 现在只需要身份证这一行 | 勾选的雨伞退出当前结果，完整清单里仍有它 |

这个过程可对应 [React 的渲染与提交](https://react.dev/learn/render-and-commit)。不要用「打印了几次组件函数」推断「给用户新增了几件物品」。开发模式下的额外检查可能重复调用纯函数。用 ID、动作和提交后的界面核对结果。

### 4.2、<span id="rn-state">一次添加为何要同时改变三个值</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`add` 会加入一件物品、递增 ID、清空输入框。三者属于同一次操作，所以集中交给 [`useReducer`](https://react.dev/reference/react/useReducer) 处理。如果只是一个开关，用 `useState` 更容易读。要临时记一个定时器句柄或输入框引用，不需要因此重绘时，再考虑 `useRef`。

**常见追问**　为什么点了「添加」马上打印 `state.draft`，还是原来的文字？

事件处理函数拿到的是[本次渲染时的状态快照](https://react.dev/learn/state-as-a-snapshot)。`dispatch` 安排更新，不会把当前闭包里的局部变量改写掉。若同一次操作需要连续计算，使用函数式更新或由 reducer 从收到的旧状态推导。不要为了等到新值随手加一个延时。

**试一个反例。** 把添加动作发两次，第二次 reducer 处理的是第一步清空后的草稿，所以不会再添一行。反过来，如果把每次回调捕获的标题都作为添加参数传入，第一次清空输入框也无法消除第二个动作里已经带上的标题。实际业务如果存在网络重试，还要另做请求去重。

### 4.3、<span id="rn-immutable">展开运算符复制了哪一层</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`{ ...state }` 只复制外层。假如接着直接修改旧对象的 `packed` 属性，旧数组里的项目也会被改掉。示例同时产生一份新状态、一份新数组，以及一个变化后的新物品。其他物品沿用原来的引用。

这件事在 Swift 里也有类似陷阱。数组是值类型，数组元素如果持有同一个引用对象，改对象内部字段仍然可能影响另一份数组里看到的内容。TypeScript 的 `Readonly` 有助于编译阶段发现直接赋值，不能在运行时替你冻结来自接口的对象。参考 [React 数组更新指南](https://react.dev/learn/updating-arrays-in-state)。

### 4.4、<span id="rn-jsx">初看 JSX，先读花括号里的表达式</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 表达式 | 含义 | 改错时的现象 |
| --- | --- | --- |
| `value={state.draft}` | 输入框显示由状态决定 | 只传初始值后，点添加未必清空当前输入 |
| `onPress={add}` | 将函数交给控件 | 改成 `onPress={add()}` 会在渲染时调用 |
| `onPress={() => onToggle(item.id)}` | 生成能记住本行 ID 的回调 | 直接用行号，筛选后可能改错对象 |
| `condition ? a : b` | 按条件选用一个表达式 | 用数值 `0` 直接参与逻辑与时可能渲染出意外的零 |
| `style={[base, override]}` | 后面同名样式覆盖前面的值 | 顺序颠倒后，默认颜色盖住主题色 |
| `import type { Item }` | 只用于类型检查，编译后移除 | 不能拿它当运行时构造函数 |

Hook 要在函数组件或自定义 Hook 的顶层调用。把 `useReducer` 放到依赖运行条件的分支中，会让相邻两次渲染的 Hook 顺序不一致。列表行如果要用 Hook，就像示例一样提取成独立的 `BagRow`，不要直接在普通 `renderItem` 回调里调用。

## 五、<span id="rn-list">长列表、布局和输入法</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<span id="rn-flat">FlatList 什么时候重画，什么时候会丢状态</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[`FlatList`](https://reactnative.dev/docs/flatlist) 会按可视区域附近的渲染窗口工作。滚出这个范围的内容可能被卸载。假如 `packed` 只保存在行组件的局部状态里，滚回来有机会恢复为初始值。把业务状态放回完整数据源，行重新创建后才能还原。

| 具体情况 | 合适的处理 |
| --- | --- |
| 页面就三段固定说明 | 普通 `View` 或 `ScrollView` 就够了 |
| 数据条数不定，筛选和滚动频繁 | `FlatList`，给每个条目稳定键 |
| 需要按出发日期分组 | `SectionList`，组标识和行标识分别稳定 |
| 行依赖 `data` 以外的选中集合 | 更新时替换集合引用，必要时传 `extraData`，同时检查回调是否捕获了旧值 |
| 想直接跳到很远的一行 | 等高且知道准确分隔高度时再配置 `getItemLayout` |
| 列表上方还有一段可滚走的介绍 | 放进 `ListHeaderComponent`，避免同方向滚动容器层层嵌套 |

**为什么本例没有传 `extraData`？** 勾选值本来就在 `item` 内，`data` 引用也发生了变化。若把选中项另存到一个 `Set`，并且列表其他属性都保持不变，外部选择的变化就需要单独传入。`extraData` 也救不了一个始终返回旧选择的闭包。

**定位卡顿的顺序。** 先在可代表用户体验的构建和设备上复现。输入一次，检查有没有全表重复做昂贵计算。滚动一次，区分图片解码、跨页追加、行渲染和数据处理。最后再调整窗口和分批渲染参数。放大渲染范围可能减少白块，也会增加内存成本。参见[官方列表配置说明](https://reactnative.dev/docs/optimizing-flatlist-configuration)。

### 5.2、<span id="rn-flex">从约束布局切换到 Flexbox</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[React Native 的 Flexbox](https://reactnative.dev/docs/flexbox) 默认纵向排列，`flexShrink` 默认为 `0`。在本例里，页面纵向分给标题、计数、输入、筛选和列表五块区域。`FlatList` 取得剩余高度。每一行内部再沿水平方向分给物品名和状态。

- 页面高度异常时，从最外层到列表逐层检查容器有没有可用高度。只在最里面写 `flex: 1` 无法替祖先凭空创造高度。
- 把标题换成「登机前最后一次检查移动电源」，在小屏幕上放大字号。物品名需要取得剩余宽度并允许换行，右边「待装」仍应可见。
- 需要容器真实宽度就用 `onLayout`，需要整个应用窗口宽度可用 `useWindowDimensions`。分屏、横屏和字体缩放时，页面可用空间都会变。
- 本例的行只有 `minHeight`，长标题可以撑高。若擅自假设每行恰好 56 点并据此计算滚动距离，前面多一行折行，后面的位置就会逐渐偏移。

### 5.3、<span id="rn-keyboard">安全区、输入焦点与键盘避让</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`SafeAreaProvider` 提供安全区信息。`SafeAreaView` 用它留出系统遮挡区域。进入已有导航容器时，先看导航栏有没有替内容处理顶部边距，避免两次留白。

键盘高度属于另一件事。这里给 [`KeyboardAvoidingView`](https://reactnative.dev/docs/keyboardavoidingview) 的 iOS 分支设置 `padding`，Android 分支设置 `height`，这是这个练习的起点。若实际窗口已经被系统缩小，仍要验证有没有重复避让。已有原生导航栏时再测 `keyboardVerticalOffset`。

| 手动验证 | 预期与排查 |
| --- | --- |
| 在输入框里用拼音打「雨伞」 | 允许组合输入，清理首尾空白放到提交时，避免每次输入都重写光标前的文字 |
| 键盘未关闭时点一行 | 行应能响应，检查 `keyboardShouldPersistTaps` 与外层手势 |
| 按键盘完成键，再点一次添加 | 草稿已清空时不能再创建一份相同内容 |
| 横屏、小屏、大字号 | 检查固定区域会不会耗尽列表可用高度，必要时把标题与输入区合入可滚动表头 |
| 旁白或 [**TalkBack**](https://support.google.com/accessibility/android/answer/6283677) 逐行阅读 | 每行应能读出名称和勾选状态。两条同名项需要额外上下文时，加上用户能理解的分组或位置 |
| 输入一半切换深色 | 页面、控件和状态栏重新取色。输入和选择仍保留。`accessibilityLiveRegion` 的播报效果要分别在平台上核对 |

## 六、<span id="rn-lifecycle">应用、页面和异步任务各有自己的生命周期</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<span id="rn-when">哪个回调相当于 viewDidAppear</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

没有一个 Hook 能覆盖全部时机。先想清楚你希望发生的是哪种事。

| 想做的事 | 观察位置 | 退出或变化时做什么 |
| --- | --- | --- |
| 展示还差几件 | 渲染时执行 `selectBag` | 输入变了自然重算，无须另发更新 |
| 点添加时上报一次动作 | 点击处理函数 | 避免因重复渲染而重复发送 |
| 订阅设备或应用事件 | `useEffect` | 返回清理函数移除订阅 |
| 切到详情页，返回列表时刷新 | 当前导航库的焦点事件 | 页面失焦时取消或忽略该页请求 |
| 用户切换到别的应用 | `AppState` | 按业务规则暂停轮询或保存可恢复内容 |
| 一次性读取用户存档 | 明确的数据初始化阶段 | 区分还在加载、空清单与读取失败 |

导航栈里压着的列表页可能仍处于挂载状态。盖上一个详情页再返回，并不保证空依赖的 `useEffect` 又执行一次。使用 [**React Navigation**](https://reactnavigation.org/) 时，可以参考[焦点副作用](https://reactnavigation.org/docs/use-focus-effect/)。

### 6.2、<span id="rn-appstate">给应用状态加一个观察窗口</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

可选练习。新建 `useCurrentAppState.ts`。在 `App.tsx` 引入 `import { useCurrentAppState } from './useCurrentAppState'`，在 `BagScreen` 顶层调用 `const phase = useCurrentAppState()`，暂时把计数文字的一部分换成 `{phase ?? '等待系统状态'}`。正式产品无需展示这些调试字样。

<details>
<summary><b>useCurrentAppState.ts · 订阅系统状态并在离开时清理</b></summary>

```typescript
import { useEffect, useState } from 'react'
import { AppState } from 'react-native'

export function useCurrentAppState() {
  const [status, setStatus] = useState<string | null>(
    () => AppState.currentState ?? null
  )

  useEffect(() => {
    const subscription = AppState.addEventListener('change', setStatus)
    setStatus(AppState.currentState ?? null)
    return () => subscription.remove()
  }, [])

  return status
}
```

</details>

`AppState.currentState` 尚未就绪时保留未知状态。iOS 切换过程中可能经过 `inactive`。Android 下拉通知栏时可能只出现 `blur`，应用状态本身未变。要控制敏感内容的遮挡，应另行审查具体平台事件。参见 [AppState 事件说明](https://reactnative.dev/docs/appstate)。

### 6.3、<span id="rn-race">复现后发先回，为什么输入雨伞却出现雨衣</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

给一次查询故意增加延时。输入「雨」后请求 A 要等 700 毫秒，再追加一个「伞」后请求 B 只等 100 毫秒。若 B 先回来、A 随后覆盖页面，就会给「雨伞」显示「雨伞、雨衣」两项建议。

在 `App.tsx` 旁新建 `useTips.ts`。在页面导入 `import { useTips } from './useTips'`。在 `BagScreen` 的 `useReducer` 下面加入 `const tips = useTips(state.draft)`，把 `{tips}` 临时放进计数用的 `Text`。测试时先确认「雨」已经送达应用，再在约半秒内补上「伞」。

<details>
<summary><b>useTips.ts · 本地固定延迟，不访问网络</b></summary>

```typescript
import { useEffect, useState } from 'react'

type Result = { query: string; tips: string[] }

function searchTips(query: string) {
  const delay = query === '雨' ? 700 : 100
  const names = ['雨伞', '雨衣', '充电器']

  return new Promise<string[]>(resolve => {
    setTimeout(() => {
      resolve(names.filter(name => name.includes(query)))
    }, delay)
  })
}

export function useTips(input: string) {
  const query = input.trim()
  const [result, setResult] = useState<Result | null>(null)

  useEffect(() => {
    if (!query) {
      setResult(null)
      return
    }

    let active = true
    void searchTips(query).then(tips => {
      if (active) setResult({ query, tips })
    })
    return () => {
      active = false
    }
  }, [query])

  if (!query) return ''
  if (result?.query !== query) return '查询中…'
  return result.tips.length ? result.tips.join('、') : '没有匹配的物品'
}
```

</details>

这段代码有两道检查。依赖变化后，旧 Effect 的清理函数让旧请求无法再写状态。渲染时再核对结果所属查询，避免新输入沿用上一条建议。等到 A 也返回，界面应仍只显示「雨伞」。清空输入后不显示建议。

示例特意保留定时器，让旧结果实际返回再被丢弃。真实接口若支持取消，可在清理阶段同时取消请求。仍需处理请求失败、空数据、接口返回结构异常和重试。开发模式下启用 Strict Mode，可能额外执行一次建立与清理，有助于发现忘记移除的副作用。详见 [React 的 useEffect](https://react.dev/reference/react/useEffect)。

### 6.4、<span id="rn-storage">冷启动为什么又只剩最初三件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本例的数据只保存在组件内存里。Fast Refresh 有时保留当前状态，完整重载或进程重启后初始数据会再次出现。要保存清单，先把存储边界写清楚。

- **保存什么。** 持久化完整的 `items` 和能防止 ID 冲突的信息，是否保留草稿单独决定。`visible`、`remaining` 可从数据重新计算。
- **何时首次写入。** 先读取并校验，再启用自动保存。若一挂载就把默认三项写回，可能覆盖尚未读到的旧清单。
- **如何处理坏数据。** 解析结果按未知输入检查字段、布尔值与唯一 ID。保留原始数据供恢复。别把读取失败解释成「用户没有存档」。
- **两次写入谁最后生效。** 若第一次写磁盘较慢，第二次先完成，最后落盘的反而可能是旧值。可以排队串行写入，完成后再处理最新待写快照。
- **如何验证。** 真正结束进程再启动。加入同名物品、勾选、筛选、重开，检查两件物品的 ID 和选中状态都没有串。

练习只涉及普通物品名。若改成账号应用，凭据应使用平台安全存储，另行处理访问权限和退出登录后的清理。

## 七、<span id="rn-platform">同一份代码如何照顾两个原生平台</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 7.1、<span id="rn-split">先分清目录里哪一部分应该共享</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 清单的新需求 | 建议位置 | 理由 |
| --- | --- | --- |
| 增加「取消全部勾选」 | `bag.ts` 的 action 和 reducer | 两个平台都按同一套业务规则执行 |
| 键盘避让行为不同 | 组件内 `Platform.OS` 或 `Platform.select` | 差异小，保留共同的输入和提交逻辑 |
| 两个平台选取文件的界面完全不同 | `Picker.ios.tsx` 和 `Picker.android.tsx` | 公共调用方引用 `./Picker`，两个实现提供同样的 props |
| 添加扫码硬件，库未提供所需能力 | 原生模块与共享 TypeScript 接口 | 保留稳定的成功、取消、错误语义 |
| 两端都要显示同一类原生扫描预览 | 原生视图组件 | 需要正确处理尺寸、挂载、卸载与事件订阅 |

平台扩展名由打包器解析。若编辑器或类型检查找不到 `./Picker`，核对项目的 TypeScript 模块解析和共享类型声明，并给需要支持的其他平台提供明确回退。只在工具里关掉类型错误解决不了缺失实现。详见 [平台专属代码](https://reactnative.dev/docs/platform-specific-code)。

### 7.2、<span id="rn-native">已有一个 Swift 或 OC 类，如何接到 JavaScript</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以「读取行李秤的重量」为例。先确认现有库能否完成任务。确实需要自建时，先设计接口返回的单位、取消语义和错误类型，再确定是否要额外提供原生视图。

- 只读一次重量，可考虑异步原生模块。精度、单位和无设备错误要固定，UI 再根据用户语言格式化。
- 持续推送重量，需要定义事件和取消订阅。离开页面、切入后台、断开设备都要确认是否停止采集。
- 需要原生设备取景器或波形视图时，再看原生组件。页面卸载要释放硬件资源，必要时由应用级服务管理共享连接。
- 新架构下先写受支持的规格声明，按宿主工具链接入 Codegen，分别实现与注册两端代码。生成的接口文件由工具维护。改原生实现后重新构建客户端，再核对 JavaScript 调用。

参考 [React Native 原生平台接入](https://reactnative.dev/docs/native-platform)。维护已有项目时先看版本和当前架构，旧桥接教程里的注册方法不一定适用于新工程。遇到「模块不存在」，第一步确认当前手机里安装的应用究竟包含哪个原生模块。

### 7.3、<span id="rn-build">能看见开发页，离交付还差什么</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 环节 | iOS | Android |
| --- | --- | --- |
| 开发客户端 | 确认模拟器或真机安装了匹配的客户端 | 确认虚拟设备或真机安装了匹配的客户端 |
| 原生构建失败 | 检查 target、部署版本、原生依赖与第一条编译错误 | 检查 JDK、SDK、Gradle 插件及第一条失败任务 |
| 应用身份 | 区分 Bundle Identifier、版本号与构建号 | 区分 `applicationId`、`versionName` 与 `versionCode` |
| 交付检查 | 归档与签名、系统权限文案、测试渠道安装 | 构建变体、签名、权限、目标渠道要求的 AAB 或 APK |
| 真正的离线能力 | 停掉开发服务器，使用正式构建冷启动并操作 | 停掉开发服务器，使用正式构建冷启动并操作 |

两端共用的业务代码也要分别测。若 iOS 能运行、Android 启动即报错，先确认装的是同一批源码构建出来的应用，检查新加依赖是否同时支持 Android。开发服务器正常只证明开发链路的一部分。构建流程可从 [Expo 生产构建说明](https://docs.expo.dev/build/setup/)继续读。

## 八、<span id="rn-debug">排错先判断卡在哪一层</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<span id="rn-fix">现象、第一步和复核动作</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 现象 | 第一处检查 | 怎么确认找对了 |
| --- | --- | --- |
| 改了 `App.tsx`，手机完全没变化 | `package.json` 的 `main`，当前启动目录及连接的开发服务器 | 把实际入口上的标题改成可辨认的短句 |
| `Unable to resolve module ./bag` | 同目录、拼写、大小写与导入语句 | 从 `App.tsx` 出发能准确定位 `bag.ts` |
| 模拟器能开，手机扫不出来 | 客户端兼容性、账号提示、本地网络权限和网络互通 | 先让同一台手机打开模板页，排除业务逻辑 |
| 能打包，类型检查报错 | 原生依赖声明、`tsconfig.json` 和第一处类型不匹配 | 用原项目环境重新执行 `npx tsc --noEmit` |
| `Text strings must be rendered within a <Text> component` | `View` 或 `Pressable` 内是否直接放了字符串、意外的零或标点 | 把文字放进 `Text`，条件表达式返回明确的组件或 `null` |
| 勾选后别的行变了 | 回调是不是用了筛选后行号或标题 | 走完[同名物品实验](#rn-accept)，检查动作里的 ID |
| 关闭筛选后刚才的项目找不到了 | 是在筛选展示数据，还是直接删除了原数组中的项 | 对照 `state.items.length` 和 `visible.length` |
| 能打开列表，键盘盖住按钮 | 安全区、父容器高度、系统窗口调整及键盘避让 | 按[键盘检查表](#rn-keyboard)实测两端 |
| 切深色后列表文字看不清 | 配置是否允许自动外观，颜色是否在组件外静态取值 | 不重启页面切两次外观，检查已有行与新行 |
| 原生模块未找到 | 当前客户端是否实际编入该模块 | 对应平台重新构建安装，再验证模块可调用 |
| 进入详情后，返回列表没有刷新 | 页面是否一直保持挂载 | 观察焦点变化，不要只在挂载时打一条日志 |
| 调试时卡顿，发布后又正常 | 开发检查、重复日志、渲染耗时与真实设备环境 | 用相近数据量对比正式构建，区分输入延迟与滚动掉帧 |

### 8.2、<span id="rn-tools">哪个工具回答哪个问题</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 [React Native DevTools](https://reactnative.dev/docs/debugging) 检查组件、状态和 JavaScript 调用。原生启动、签名、系统权限或原生崩溃要回到 Xcode 和 Android Studio。两端的应用日志可能包含私密内容，排查物品 ID 即可，无须记录用户的全部输入。

<details>
<summary><b>Shell · 检查依赖兼容性和工程健康情况</b></summary>

```shell
npx expo install --check
npx expo-doctor
```

</details>

上述工具可能联网获取兼容信息。若提示修复依赖，先阅读提议的版本变动。版本冲突和代码逻辑错误分别处理，避免一次性升级全部包后丢失复现条件。参考 [Expo CLI](https://docs.expo.dev/more/expo-cli/) 与 [Expo Doctor](https://docs.expo.dev/develop/tools/)。

## 九、<span id="rn-qa">面试追问，用这份清单回答</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 9.1、<span id="rn-qa-id">标题已经够直观，为什么还要 ID</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　用户能添加两把同名雨伞，标题没有唯一性。切换筛选后，同一件物品的行号也会变化。稳定 ID 既能让动作修改正确的业务对象，也能给 React 识别相邻两次渲染中的对应行。

**追问**　每次渲染都生成随机键能保证唯一吗？

**答**　哪怕没有碰撞，前后两次也已经对不上同一个对象。需要在物品创建时分配一次，之后复用。[回到数据文件](#rn-model)

### 9.2、<span id="rn-qa-effect">为什么不用 Effect 监听数组，再更新剩余数</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　剩余数是当前数组的确定结果。直接计算即可。再保存一份剩余数还要处理初始化、添加、勾选和恢复时的同步。Effect 适合连接系统事件、订阅或其他外部资源。

**追问**　如果有十万件呢？

**答**　先测筛选、数据加载和渲染各自的耗时。确认重复计算占主要成本后，考虑缓存依赖稳定的派生结果、分批加载或由查询层聚合。列表虚拟化无法减少所有数组扫描。[回到列表性能](#rn-flat)

### 9.3、<span id="rn-qa-selector">勾选后明明更新了状态，为什么行还没变</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　检查旧对象有没有被原地改写、列表属性引用是否变化、行读取的数据是否真的来自新状态，再看回调是否捕获旧选择。

**追问**　加 `extraData` 是否总能修好？

**答**　它是向列表显式提供外部变化的一种方式。如果仍修改同一个对象，或者单元格本身把旧 prop 存成局部状态后不再同步，仍然会错。[回看数组更新](#rn-immutable)

### 9.4、<span id="rn-qa-platform">什么时候应该拆分两端实现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　先识别相同的业务输入和输出。清单增删与筛选共用。键盘行为这种局部差异用平台配置。界面和生命周期明显分叉时再拆平台文件。需要系统能力时给出跨语言的契约和两端实现。

**追问**　一个库能在 Expo Go 里导入，是否证明手机支持所有功能？

**答**　还要确认当前客户端是否包含匹配的原生实现、能力开关和权限。安装后分别验证成功、取消和失败。[回看原生模块接入](#rn-native)

### 9.5、<span id="rn-qa-async">旧请求返回时页面还在，为什么也会出错</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**回答**　页面没卸载，用户的问题可能已经变了。应检查结果是否属于当前输入，切换依赖时让旧结果失效。有取消能力就同时停止不再需要的任务。

**追问**　把查找改成防抖能保证答案正确吗？

**答**　防抖减少触发次数，早已发出的请求仍可能晚于新请求返回。需要继续检查请求归属。[复现雨伞与雨衣的竞态](#rn-race)

## 十、<span id="rn-practice">从会抄到会改</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 10.1、<span id="rn-tasks">三个改动，三个验收条件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 练习 | 从哪里改 | 做到什么程度算通过 |
| --- | --- | --- |
| 撤销最近一次勾选 | 在 reducer 记录上一次变动的 ID 和原状态 | 筛选后消失的行能找回，另一把同名雨伞不受影响 |
| 只搜待装里的物品 | 为搜索单独保存关键字，给 `selectBag` 增加筛选条件 | 未搜到时区分「没有匹配项」与「全部装好」，清空恢复原筛选 |
| 重启保留清单 | 增加存储适配层与加载、错误状态 | 损坏存档不会直接被覆盖，连续勾选后重开能恢复最新状态 |

### 10.2、<span id="rn-scope">验证范围和继续阅读</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **代码检查**　主案例的 `bag.ts`、`App.tsx` 和可选 Hook、检查文件均使用 TypeScript 严格模式核对。核对环境使用 TypeScript 6.0.3、React 19.3.0、React Native 0.88.1、`react-native-safe-area-context` 5.11.1。它们是检查所用的版本，创建工程时按模板配套依赖。
- **已做的实验**　运行了十个清单状态检查点与独立的 `checkBag.ts`。另用 [**React Native for Web**](https://reactnativeweb.dev/) 加载相同页面，检查筛选、勾选、同名添加、空态、恢复全部、切换深色保留输入和 320 像素宽度下的横向溢出。
- **还要到设备上看的事**　原生安全区、软键盘、拼音组合、旁白、TalkBack、应用前后台、开发客户端与正式包均需分别在目标平台验证。本文没有执行两端原生构建、签名或上架。完整验证分层见 [React Native 测试概览](https://reactnative.dev/docs/testing-overview)。
- **继续阅读**　[React 状态管理](https://react.dev/learn/managing-state) · [React Native 核心组件](https://reactnative.dev/docs/components-and-apis) · [Expo 使用 TypeScript](https://docs.expo.dev/guides/typescript/) · [回到出门清单](#rn-demo)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
