---
title: "CMake"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 670
summary: "📚 目录（点击展开 / 收起） - 🔥 前言 - 一、构建一个程序，谁负责哪一步？ - 二、在 Mac 上准备工具 - 三、用两个文件跑出第一句问候 - 3.1、新建项目目录和两个文件 - 3.2、生成构建规则 - 3.3、编译、链接，再运行 - 四、从同一份代码生成图形化工程 - 4.1、生成并打开工程 - 4.2、为什么有时用 -D，有时用 --conf"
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
- [一、构建一个程序，谁负责哪一步？](#build)
- [二、在 Mac 上准备工具](#tools)
- [三、用两个文件跑出第一句问候](#hello)
  - [3.1、新建项目目录和两个文件](#files)
  - [3.2、生成构建规则](#configure)
  - [3.3、编译、链接，再运行](#run)
- [四、从同一份代码生成图形化工程](#xcode)
  - [4.1、生成并打开工程](#generate-ide)
  - [4.2、为什么有时用 -D，有时用 --config？](#configs)
- [五、把问候语拆成一个库](#library)
  - [5.1、分开写声明、实现和调用](#source-files)
  - [5.2、告诉程序去哪里找头文件和函数实现](#targets)
  - [5.3、重新构建，观察哪些文件变了](#rebuild)
- [六、用一个测试发现少写的感叹号](#testing)
- [七、把程序安装到本地，再打成压缩包](#install)
- [八、已有项目用了第三方库，怎么找？](#dependency)
- [九、报错先看哪一步](#troubleshoot)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：213（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

写好 `main.cpp` 后，怎样让电脑把它变成能运行的程序？这篇教程用 [**CMake**](https://cmake.org/) 构建一个会打招呼的 [**C++**](https://isocpp.org/) 程序，再把问候语拆成一个能单独测试的库。

## 一、<span id="build">构建一个程序，谁负责哪一步？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**构建**就是把源代码变成可执行文件或库。只有一个文件时，你可以直接运行编译器，告诉它输入文件和输出文件的名字。等到项目里有几十个文件，改一个头文件要重新编译哪些文件？哪些库要先准备好？这些事情可以交给构建工具。

CMake 是开源的跨平台构建工具。你在 `CMakeLists.txt` 里写清楚要生成什么、需要哪些源文件、依赖哪些库。CMake 读取这些说明，检查编译器，再为本机的工具生成构建规则。

```mermaid
flowchart TD
    A["你写的 CMakeLists.txt"] --> B["CMake 检查环境，生成 Makefile"]
    B --> C["Make 读取规则，安排构建顺序"]
    D["你写的 main.cpp"] --> E["编译器生成 main.cpp.o"]
    C --> E
    E --> F["链接器把目标文件和所需的库连成 HelloCMake"]
    F --> G["运行程序，看到问候语"]
```

上图用 [**Make**](https://www.gnu.org/software/make/) 举例。**生成了 `Makefile`，只说明构建规则准备好了。** 还要执行构建命令，才会得到程序。

| 阶段 | 做了什么 | 本例中能看到什么 |
| --- | --- | --- |
| 配置与生成 | CMake 读配置，检查编译器，写出构建规则 | `CMakeCache.txt`、`Makefile` |
| 编译（Compile） | 编译器先处理 `#include` 等指令，再把每个源文件编译成目标文件 | `main.cpp.o`，有些平台的后缀是 `.obj` |
| 链接（Link） | 链接器为代码里调用的函数找到实现，把需要的目标文件和库组合起来 | 可执行文件 `HelloCMake` |
| 运行与测试 | 启动程序，手动或自动核对结果 | 一句问候语，或[测试结果](#testing) |
| 安装与打包（Package） | 按指定目录放好要交付的文件，再把它们装进压缩包 | [安装目录和压缩包](#install) |

有的项目还要先从配置文件生成源代码。要让这一步在编译前自动执行，需要在项目里写明生成方式和依赖关系。测试、安装和打包也要单独安排。

## 二、<span id="tools">在 Mac 上准备工具</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

本文的命令在 [**MacOS**](https://www.apple.com/macos/) 终端中运行。先逐行检查，已经有的工具可以直接用。

```shell
clang++ --version
make --version
cmake --version
ctest --version
```

- `clang++` 是 [**Clang**](https://clang.llvm.org/) 的 C++ 编译命令。缺少它或 `make` 时，执行 `xcode-select --install`，按系统提示安装[**命令行工具**](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/)。完成[终端示例](#hello)不需要完整的 [**Xcode**](https://developer.apple.com/xcode)。
- 即使已经安装 [**Xcode**](https://developer.apple.com/xcode)，仍要单独检查 `cmake`。本文使用 CMake 3.20 或更高版本，后面用到的 `ctest --test-dir` 从 3.20 开始支持。
- 如果终端提示 `command not found: cmake`，可用 [**Homebrew**](https://brew.sh/) 安装。还没有 `brew` 时先按官网说明安装并完成终端环境设置，也可以直接使用 [CMake 官方安装包](https://cmake.org/download/)。

```shell
brew install cmake
```

装好后重新运行前面的检查命令。确认四条命令都能输出版本号，再继续。

## 三、<span id="hello">用两个文件跑出第一句问候</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="files">新建项目目录和两个文件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在准备存放练习的目录中执行下面的命令。如果已有同名目录，请先换一个空目录练习，避免覆盖原文件。

```shell
mkdir HelloCMake && cd HelloCMake
```

**从这里开始，所有终端命令都在 `HelloCMake/` 根目录执行。** 用编辑器创建两个纯文本文件，放在同一层。

```text
HelloCMake/
├── CMakeLists.txt
└── main.cpp
```

`main.cpp` 决定程序运行时做什么。

```cpp
// main.cpp
#include <iostream>

int main() {
    std::cout << "Hello, CMake!" << std::endl;
    return 0;
}
```

`CMakeLists.txt` 告诉构建工具怎样得到这个程序。注意文件名中 `Lists` 末尾有一个 `s`。

```cmake
cmake_minimum_required(VERSION 3.20)
project(HelloCMake LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
add_executable(HelloCMake main.cpp)
```

| 写法 | 在这个项目里的意思 |
| --- | --- |
| `cmake_minimum_required(VERSION 3.20)` | 运行配置所需的最低 CMake 版本 |
| `project(HelloCMake LANGUAGES CXX)` | 项目名是 `HelloCMake`，只需检查 C++ 编译器 |
| `set(CMAKE_CXX_STANDARD 11)` | 后面创建的目标默认请求 C++11 标准 |
| `set(CMAKE_CXX_STANDARD_REQUIRED ON)` | 如果编译器无法满足要求，让配置报错，避免自动退回更早的标准 |
| `add_executable(HelloCMake main.cpp)` | 用 `main.cpp` 生成名为 `HelloCMake` 的可执行程序 |

**目标（target）** 可以是你要构建的程序，也可以是供程序使用的库。这里项目名和目标名碰巧相同。假如最后一行写成 `add_executable(Hello main.cpp)`，项目名仍是 `HelloCMake`，可执行文件就叫 `Hello`。本例保留原写法。

### 3.2、<span id="configure">生成构建规则</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
cmake -S . \
  -B Build/Debug \
  -G "Unix Makefiles" \
  -DCMAKE_BUILD_TYPE=Debug
```

- `-S .` 指定源码目录。`.` 代表当前目录，里面应该能找到 `CMakeLists.txt`。
- `-B Build/Debug` 指定构建目录。CMake 会创建这个目录，把缓存、构建规则和编译结果放进去。
- `-G` 选择**生成器**，也就是要给哪种工具写构建规则。这里选 `Unix Makefiles`，后续由 `make` 执行。
- `-D` 给一个配置项赋值。这里将 `CMAKE_BUILD_TYPE` 设为 `Debug`，方便调试时查看源码和变量。

看到 `Build files have been written to` 后，核对后面的目录是否以 `Build/Debug` 结尾。此时能找到 `Build/Debug/Makefile` 和 `Build/Debug/CMakeCache.txt`。

### 3.3、<span id="run">编译、链接，再运行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
cmake --build Build/Debug
./Build/Debug/HelloCMake
```

第一条命令让 CMake 调用前面选好的构建工具。看到 `Built target HelloCMake` 后，再用第二条命令启动程序。终端应输出一行字。

```text
Hello, CMake!
```

**试着改一次。** 把 `main.cpp` 里的问候语改为 `Hello, Jobs!`，保存后直接运行旧程序，屏幕上仍是原来的文字。再执行上面两条命令，这次就能看到改动。只改了源文件内容，通常重新构建就够了。新增源文件时还要把文件名写进对应目标，再[重新配置](#rebuild)。

## 四、<span id="xcode">从同一份代码生成图形化工程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<span id="generate-ide">生成并打开工程</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

这一步可以跳过。想在 [**Xcode**](https://developer.apple.com/xcode) 里下断点、查看变量时，先安装完整应用并完成首次启动设置。运行 `xcode-select -p` 检查当前开发工具路径。如果只显示 `/Library/Developer/CommandLineTools`，请先在应用的设置中打开「Locations」，在「Command Line Tools」下选中已安装的版本。

```shell
cmake -S . \
  -B Build/IDE \
  -G Xcode
```

这次用[另一种生成器](https://cmake.org/cmake/help/latest/generator/Xcode.html)，所以换到新的构建目录 `Build/IDE`。它和 `Build/Debug` 共用源码，各自保留构建规则。工程文件名取自 `project(HelloCMake ...)`。

```shell
open Build/IDE/HelloCMake.xcodeproj
```

在工具栏选择 `HelloCMake` 方案和 `My Mac`，按 `⌘R` 运行，在调试控制台查看输出。以后要增加源文件或修改编译选项，改 `CMakeLists.txt` 后重新生成。只改自动生成的工程，下一次生成时改动可能丢失。

也可以在终端里构建并运行这个工程。

```shell
cmake --build Build/IDE \
  --config Debug \
  --target HelloCMake
./Build/IDE/Debug/HelloCMake
```

### 4.2、<span id="configs">为什么有时用 `-D`，有时用 `--config`？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

`Debug` 通常保留调试信息，`Release` 通常开启更多优化。差别在于[什么时候选择配置](https://cmake.org/cmake/help/latest/manual/cmake-buildsystem.7.html#build-configurations)。

| 生成器 | 选择时机 | 想再构建一份 Release 怎么办 |
| --- | --- | --- |
| `Unix Makefiles`、普通 [**Ninja**](https://ninja-build.org/) | 生成构建规则时选定 | 按[第三节](#configure)操作，把目录换成 `Build/Release`，最后一项改成 `-DCMAKE_BUILD_TYPE=Release`，再运行 `cmake --build Build/Release` |
| [**Xcode**](https://developer.apple.com/xcode)、[**Visual Studio**](https://visualstudio.microsoft.com/)、`Ninja Multi-Config` | 同一构建目录可有多种配置，构建时选择 | 保留原构建目录，把构建命令中的 `--config Debug` 改成 `--config Release` |

同一份 `CMakeLists.txt` 可以在多种平台上使用。例如，CMake 可以在 [**Linux**](https://www.kernel.org/) 上为 [**GCC**](https://gcc.gnu.org/) 生成构建规则，也可以在 [**Windows**](https://www.microsoft.com/windows/) 上为 [**MSVC**](https://learn.microsoft.com/cpp/build/reference/compiling-a-c-cpp-program) 生成工程。换机器后重新生成构建目录，编译器、生成器和运行路径要按本机环境选择。用 `cmake --help` 可以查看本机支持的生成器。

## 五、<span id="library">把问候语拆成一个库</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

现在有两个地方要用同一句问候语。一个是给用户运行的程序，一个是核对输出的测试。把生成文字的逻辑放进库，两边就可以调用同一个函数。以后即使改了标点，测试也能发现。

### 5.1、<span id="source-files">分开写声明、实现和调用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在第三节的项目根目录新建 `Include` 和 `Src` 两个文件夹。下面的目录树只列出要编辑的文件，原有的 `Build/` 保持不动。

```text
HelloCMake/
├── CMakeLists.txt
├── Include/
│   └── Greeting.h
├── Src/
│   └── Greeting.cpp
└── main.cpp
```

新建 `Include/Greeting.h`。头文件告诉调用者函数叫什么、要传什么、会返回什么。

```cpp
#pragma once
#include <string>

std::string greeting(const std::string& name);
```

新建 `Src/Greeting.cpp`，在这里实现拼接文字的逻辑。

```cpp
#include "Greeting.h"

std::string greeting(const std::string& name) {
    return "Hello, " + name + "!";
}
```

将练习项目的 `main.cpp` 改为下面的内容。它负责调用函数并显示结果。

```cpp
#include "Greeting.h"
#include <iostream>

int main() {
    std::cout << greeting("CMake") << std::endl;
    return 0;
}
```

### 5.2、<span id="targets">告诉程序去哪里找头文件和函数实现</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

把练习项目的 `CMakeLists.txt` 改成下面的完整内容。后面几节只在这个文件末尾追加代码。

```cmake
cmake_minimum_required(VERSION 3.20)
project(HelloCMake LANGUAGES CXX)

add_library(Greeting STATIC Src/Greeting.cpp)
target_include_directories(Greeting PUBLIC Include)
target_compile_features(Greeting PUBLIC cxx_std_11)

add_executable(HelloCMake main.cpp)
target_link_libraries(HelloCMake PRIVATE Greeting)
```

- `add_library` 创建名为 `Greeting` 的静态库。构建时先把 `Greeting.cpp` 编译成目标文件，再把它放进 `libGreeting.a`。链接程序时会从库里取出需要的代码。
- `target_include_directories` 让编译器到 `Include/` 下找头文件。这样 `Greeting.cpp` 和 `main.cpp` 都可以直接写 `#include "Greeting.h"`。
- `target_compile_features` 要求这个库及使用它的目标至少支持 C++11。这样就不必为整个项目的所有目标统一设置标准。
- `target_link_libraries` 说明 `HelloCMake` 使用 `Greeting`。CMake 据此安排构建顺序、传递库公开的编译要求，并把库交给链接器。

**怎样选 `PUBLIC`、`PRIVATE` 和 `INTERFACE`？** 就拿[头文件搜索目录](https://cmake.org/cmake/help/latest/command/target_include_directories.html)举例，先问两件事。

| 关键字 | 编译库自己要用吗 | 编译使用这个库的程序也要用吗 |
| --- | --- | --- |
| `PRIVATE` | 要 | 不要 |
| `PUBLIC` | 要 | 要 |
| `INTERFACE` | 不要 | 要 |

这里把 `Include` 设为 `PUBLIC`，因为库和程序都要读 `Greeting.h`。程序链接库时用 `PRIVATE`，表示程序自己使用这个库，无需再向外提供这项依赖。这两个关键字分别说明两件事。

### 5.3、<span id="rebuild">重新构建，观察哪些文件变了</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

```shell
cmake -S . \
  -B Build/Debug
cmake --build Build/Debug \
  --target HelloCMake
./Build/Debug/HelloCMake
```

第一次配置时选好的生成器和 `Debug` 已保存在 `Build/Debug/CMakeCache.txt` 中，这次可以省略。构建命令只点名了 `HelloCMake`，你仍会看到 `Greeting` 也被构建。运行后仍然输出 `Hello, CMake!`。

试着只把 `main.cpp` 里的 `"CMake"` 改成 `"Jobs"`，重新执行构建和运行命令。此时可以复用静态库，只需重新编译 `main.cpp` 并链接程序。这就是**增量构建**。把名字换回 `"CMake"`，方便对照后面的输出。

## 六、<span id="testing">用一个测试发现少写的感叹号</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

程序能启动，问候语也可能写错了。用 [**CTest**](https://cmake.org/cmake/help/latest/manual/ctest.1.html) 运行一个小程序，专门检查 `greeting("Jobs")` 的结果。测试程序返回 `0` 表示通过，返回 `1` 表示这次检查失败。

新建 `Tests/GreetingTest.cpp`。

```cpp
#include "Greeting.h"
#include <iostream>

int main() {
    const auto actual = greeting("Jobs");
    if (actual != "Hello, Jobs!") {
        std::cerr << "Expected: Hello, Jobs!\nActual: " << actual << '\n';
        return 1;
    }
    return 0;
}
```

在 `CMakeLists.txt` 末尾追加下面四行。`enable_testing()` 打开测试功能，[`add_test`](https://cmake.org/cmake/help/latest/command/add_test.html) 登记一个名叫 `GreetingText` 的测试，让它运行刚刚定义的 `GreetingTest` 程序。

```cmake
enable_testing()
add_executable(GreetingTest Tests/GreetingTest.cpp)
target_link_libraries(GreetingTest PRIVATE Greeting)
add_test(NAME GreetingText COMMAND GreetingTest)
```

这次构建全部目标，确保测试程序也编译了。最后一条命令会运行测试，发生错误时显示程序输出。

```shell
cmake -S . \
  -B Build/Debug
cmake --build Build/Debug
ctest --test-dir Build/Debug \
  --output-on-failure
```

先确认出现 `100% tests passed, 0 tests failed out of 1`。然后在 `Src/Greeting.cpp` 里把 `return "Hello, " + name + "!";` 改成 `return "Hello, " + name;`。重新构建再运行测试，就能看到差别。

```text
Expected: Hello, Jobs!
Actual: Hello, Jobs
```

把感叹号补回去，重新构建并确认测试恢复通过。**每次改完代码都先构建再测试**，否则 CTest 运行的可能还是上一次的程序。

## 七、<span id="install">把程序安装到本地，再打成压缩包</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

直接把整个 `Build/` 交给别人，会把本机路径、缓存和临时文件也带上。本例只需要交付一个程序。在 `CMakeLists.txt` 末尾追加两行。

```cmake
install(TARGETS HelloCMake RUNTIME DESTINATION bin)
include(CPack)
```

[`install`](https://cmake.org/cmake/help/latest/command/install.html) 规定把程序放进安装目录的 `bin/` 里。[`include(CPack)`](https://cmake.org/cmake/help/latest/module/CPack.html) 让 CMake 同时生成打包配置。这里单独构建一份 `Release`，测试通过后再安装。

```shell
cmake -S . \
  -B Build/Release \
  -G "Unix Makefiles" \
  -DCMAKE_BUILD_TYPE=Release
cmake --build Build/Release
ctest --test-dir Build/Release \
  --output-on-failure
```

以下命令把程序安装到练习目录内的 `Build/Stage/`，不需要管理员权限。再次安装可能替换该目录中的同名程序。

```shell
cmake --install Build/Release \
  --prefix "$PWD/Build/Stage"
./Build/Stage/bin/HelloCMake
```

能看到问候语，就可以用 [**CPack**](https://cmake.org/cmake/help/latest/manual/cpack.1.html) 生成 ZIP 文件。

```shell
cpack --config Build/Release/CPackConfig.cmake \
  -G ZIP \
  -B Build/Packages
```

看最后一行给出的压缩包路径。解压后应能找到 `bin/HelloCMake`，里面没有测试程序。CPack 按安装规则收集文件，手动放到 `Build/Stage/` 的其他文件不会自动加入。**同一份源码可以在不同平台重新构建，打好的程序仍有操作系统和处理器架构要求。**

## 八、<span id="dependency">已有项目用了第三方库，怎么找？</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

如果项目里写着 `find_package(... REQUIRED)`，先看括号里要找哪个库，再确认电脑上有没有相应的头文件和库文件。以压缩库 [**zlib**](https://zlib.net/) 为例，假设 `main.cpp` 需要调用它，可以在创建 `HelloCMake` 目标后加入这两行。这是独立示例，前面的练习不依赖它。

```cmake
find_package(ZLIB REQUIRED)
target_link_libraries(HelloCMake PRIVATE ZLIB::ZLIB)
```

- [`find_package`](https://cmake.org/cmake/help/latest/command/find_package.html) 会在配置阶段查找依赖。这里使用 CMake 自带的 [**FindZLIB**](https://cmake.org/cmake/help/latest/module/FindZLIB.html) 模块。`REQUIRED` 表示找不到就停下来报错，这两行不会替你安装库。
- `ZLIB::ZLIB` 是查找成功后提供的目标名，带有需要的头文件目录和库位置。其他库提供的名字可能不同，要查对应文档。
- 如果库装在自选目录，可以在配置命令中增加 `-DCMAKE_PREFIX_PATH="安装目录"`。把引号里的文字换成实际路径，通常是同时包含 `include/` 和 `lib/` 的上层目录。

## 九、<span id="troubleshoot">报错先看哪一步</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先找日志里第一条具体错误。末尾的 `Error 2` 或 `BUILD FAILED` 只是告诉你构建失败了，往上翻通常能看到文件名、行号或缺少的库名。

| 看到的提示或现象 | 先查什么 | 本例中怎么做 |
| --- | --- | --- |
| `does not appear to contain CMakeLists.txt` | 源码目录选错，或者文件名拼错 | 用 `pwd` 和 `ls` 找到有 `CMakeLists.txt` 的目录，再执行 `cmake -S .` 加上[构建参数](#configure) |
| `No CMAKE_CXX_COMPILER could be found` | 缺少编译器，或开发工具路径失效 | 先跑 `clang++ --version` 和 `xcode-select -p`，按[准备工具](#tools)检查 |
| `does not match the generator used previously` | 用同一个目录生成了两种工程 | 保留原目录，为新生成器换一个 `-B` 路径 |
| `Could NOT find ZLIB` | 配置时没找到依赖 | 核对[第三方库](#dependency)的安装位置、头文件和库文件 |
| `'Greeting.h' file not found` | 编译时没找到声明 | 核对文件位置、大小写，以及 `Greeting` 的 `PUBLIC Include` 设置 |
| `Undefined symbols` 或 `undefined reference` | 编译通过了，但链接器找不到函数实现 | 核对 `Src/Greeting.cpp` 是否加入库、函数签名是否一致，以及程序是否链接了 `Greeting` |
| `No tests were found` | 当前构建目录没有登记测试 | 核对 `enable_testing()`、`add_test()`，重新配置并检查 `--test-dir` 指向 |
| `Could not find executable` | 测试程序没有构建，或选错配置 | 构建全部目标。用多配置工程时，构建选 `--config Debug`，测试选 `-C Debug` |
| 运行后仍是旧输出 | 运行了另一个目录的程序，或上次构建失败 | 确认构建成功，再从同一目录运行程序，分清 `Build/Debug` 和 `Build/IDE/Debug` |
| 刚改坏代码，测试却仍通过 | 一秒内反复保存、构建时，旧版 Make 可能分不清文件修改时间的先后 | 等一秒，再执行 `touch Src/Greeting.cpp` 更新文件时间，重新构建全部目标并测试 |

想看编译器到底收到了哪些参数，可以先改动并保存一个源文件，再用详细模式构建。查头文件问题时，留意编译命令里有没有指向 `Include/` 的 `-I` 选项。查链接问题时，看链接命令中是否包含 `libGreeting.a`。

```shell
cmake --build Build/Debug \
  --verbose
```

拿到别人的工程，先读项目说明，确认最低版本、编译器和依赖，再从[配置](#configure)开始。要核对更多参数，可查 [CMake 命令行手册](https://cmake.org/cmake/help/latest/manual/cmake.1.html)和[构建目标说明](https://cmake.org/cmake/help/latest/manual/cmake-buildsystem.7.html)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
