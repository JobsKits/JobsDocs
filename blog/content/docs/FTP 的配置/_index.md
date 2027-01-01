---
title: "FTP 的配置"
date: 2027-01-01T12:53:07+08:00
draft: false
weight: 450
summary: "🔥 前言 > 当前总行数：384（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入） FTP（File Transfer Protocol，文件传输协议）用一条 TCP 连接收发命令，另开连接传输目录列表和文件。能登录却列不出目录时，先查数据连接。登录成功只说明控制连接和账号验证通过了。 本文以 Ubuntu 24.04 LTS 上的 vsftp"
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

> 当前总行数：384（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[**FTP**](https://www.rfc-editor.org/rfc/rfc959)（File Transfer Protocol，文件传输协议）用一条 TCP 连接收发命令，另开连接传输目录列表和文件。**能登录却列不出目录**时，先查数据连接。登录成功只说明控制连接和账号验证通过了。

本文以 [**Ubuntu**](https://ubuntu.com/server/docs/how-to/networking/ftp/) 24.04 LTS 上的 [**vsftpd**](https://packages.ubuntu.com/en/noble/vsftpd) 为例。先在服务器本机验证账号和目录权限，再启用显式 FTPS，最后从另一台机器上传文件、下载副本并比较内容。

- **搭建服务**可从[安装与备份](#install)开始，按顺序做到[本机验收](#local-test)。只做本机实验，到这里就可以停。
- **连接已有服务**先向管理员确认协议、域名、端口和账号，再看[客户端设置](#client)。
- **定位故障**可直接查[响应码和日志](#troubleshooting)。要管理服务器，使用[SSH](#server-access)。

## 一、<a id="basics">前置条件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 1.1、<a id="ftp-connection">协议、端口与连接模式</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

上传和下载通常会在另一端生成文件副本。需要把远端目录挂载到本地、直接读写远端文件时，可以考虑 [**NFS**](https://datatracker.ietf.org/doc/html/rfc8881)。传图片、压缩包或程序时使用二进制模式（`TYPE I`），避免文本模式（`TYPE A`）转换换行符。

| 协议 | 常用端口 | 连接与加密 |
| --- | --- | --- |
| FTP | TCP `21` | 普通 FTP 明文传送口令和数据。本文仅在本机回环地址测试 |
| [**显式 FTPS**](https://www.rfc-editor.org/rfc/rfc4217) | TCP `21` | 连接后用 `AUTH TLS` 升级控制连接，用 `PROT P` 保护数据连接 |
| [**隐式 FTPS**](https://winscp.net/eng/docs/ftps) | TCP `990` | 建连后立即进行 TLS 握手，服务端须支持该模式 |
| [**SFTP**](https://man.openbsd.org/sftp) | TCP `22` | 独立的 SSH 文件传输协议，可用公钥或口令认证。由 SSH 服务提供，无需 FTP 被动端口 |

FTP 和 FTPS 都由客户端发起控制连接。`USER`、`PASS`、`PWD` 等命令走这条连接，`LIST` 列目录、`RETR` 下载、`STOR` 上传都要另建数据连接。**主动和被动只区分谁发起数据连接**，两个模式都能上传和下载。

| 模式 | 谁监听 | 谁发起连接 | 常见阻碍 |
| --- | --- | --- | --- |
| 主动 `PORT` / `EPRT` | 客户端选好端口并告知服务器 | 服务器回连客户端 | 客户端防火墙或地址转换设备拒绝入站 |
| 被动 `PASV` / `EPSV` | 服务器选好端口并通知客户端 | 客户端连接服务器 | 服务端防火墙、云安全组或端口映射遗漏数据端口 |

主动模式传统上使用服务器的 TCP `20` 作为**源端口**，实际取决于服务端配置。客户端的监听端口也不必等于控制连接源端口加一。本文只用被动模式，服务器无需放行 TCP `20` 入站。

每次列目录或传文件都可能需要重新协商端口、建立连接。网络往返时间越长，大量小文件的传输开销越明显。以 `EPSV` 列目录为例，客户端收到 `229` 后才知道这次要连接的端口。下图的 `40007` 只是一次协商结果。

```mermaid
sequenceDiagram
    participant C as 客户端
    participant S as 服务器
    C->>S: 连接 TCP 21，完成登录
    S-->>C: 230 登录成功
    C->>S: EPSV
    S-->>C: 229 本次监听 40007
    C->>S: 连接 TCP 40007
    C->>S: 控制连接发送 LIST
    S-->>C: 150 准备传输
    S-->>C: 数据连接返回目录，传完关闭
    S-->>C: 控制连接返回 226
```

[**RFC 2428**](https://www.rfc-editor.org/rfc/rfc2428) 定义的 `EPSV` 只返回端口，客户端沿用控制连接的对端地址。传统 `PASV` 还会返回 IPv4 地址，服务器在路由器后面时要留意[地址与端口映射](#firewall)。

<details>
<summary>展开对照主动模式的建连过程与 FTP 地址写法</summary>

- 客户端从临时端口连接服务器的 `21`，在另一个本地端口监听，并用 `PORT` 或 `EPRT` 告诉服务器如何回连。
- 客户端发出传输命令，服务器向指定端口发起连接。客户端接受连接后，双方按传输命令收发数据，结束状态仍走控制连接。
- 地址通常写作 `ftp://[用户名@]主机[:端口]/路径`，方括号表示可选部分。例如 `ftp://ftp.example.com:21/upload/testfile.txt`。口令在客户端提示时输入，避免留在网址、历史记录和日志中。

</details>

### 1.2、<a id="vsftpd-requirements">服务端软件与运行条件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

vsftpd（Very Secure FTP Daemon）支持 FTP 和 FTPS。本文用系统账号做身份认证，由 PAM 检查登录资格，用 `chroot` 限定可见目录，再用文件系统权限限制写入。虚拟用户和匿名上传都不需要启用。

| 准备项 | 本文示例 | 实际部署时要确认的内容 |
| --- | --- | --- |
| 服务器 | 一台新装的 Ubuntu 主机，使用 IPv4 | 有 `sudo` 权限，能通过控制台或独立管理账号维护 |
| 传输账号 | `ftp_client` | 不与管理员共用账号或密码，主目录和同名组尚未占用 |
| 远程服务 | `ftp.example.com` | 替换成解析到服务器入口、包含在证书中的域名 |
| 网络 | TCP `21` 和 `40000–40049` | 控制端口未占用，被动端口范围可用，知道客户端的实际出口地址 |

> 下文的域名和 [示例 IP 地址](https://www.rfc-editor.org/rfc/rfc5737) 只用于说明。已有服务先核对账号、目录、证书和访问策略，安排维护时间。安装软件包可能自动启动服务，安装前先从网络边界限制入站访问。

## 二、<a id="install">安装与备份</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

以下命令在服务器执行。先查端口和软件包。新主机上通常没有监听记录，`dpkg` 可能提示找不到软件包。若已有程序监听 `21`，先查明用途，避免中断现有传输。

```shell
sudo ss -ltnp 'sport = :21'
dpkg -l vsftpd
```

在新主机上安装服务端、[**curl**](https://curl.se/) 和证书检查工具，随后停止可能自动启动的服务。发行版自带的 PAM 配置已能认证本地账号，无需额外安装 `selinux-utils` 或 Telnet 服务。

```shell
sudo apt update
sudo apt install vsftpd curl openssl ca-certificates
sudo systemctl stop vsftpd
```

**修改前先备份。** 每次用独立目录保存配置，记下打印的路径。后面的回退步骤会用到它。命令报错就先停下处理。

```shell
backup_dir=$(sudo mktemp -d /root/vsftpd-backup.XXXXXXXX)
sudo cp -a /etc/vsftpd.conf /etc/shells "${backup_dir:?}/"
printf '%s\n' "$backup_dir"
```

若已有 `/etc/vsftpd.user_list`，也把它备份到同一目录。先查原来的 `userlist_deny`。**不要把旧黑名单直接当成白名单**，否则原本受限的账号会获得认证资格。只填入核实过的授权账号。

## 三、<a id="ftp-user">创建 FTP 用户与上传目录</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<a id="login-policy">限制账号的登录范围</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先查同名账号、组和目录。新主机上的两条 `getent` 通常无输出，`ls` 会提示目录不存在。已有任一项时先核实归属，跳过对应的创建命令，不要直接更改现有目录的属主。

```shell
getent passwd ftp_client
getent group ftp_client
ls -ld /home/ftp_client
```

新账号使用 [**useradd**](https://manpages.ubuntu.com/manpages/noble/man8/useradd.8.html) 创建同名组，稍后单独建目录。`/usr/sbin/nologin` 拒绝交互式 Shell。

```shell
sudo useradd \
  --user-group \
  --no-create-home \
  --home-dir /home/ftp_client \
  --shell /usr/sbin/nologin \
  ftp_client
```

**设置口令前先核对两道限制。**

- **FTP 认证**取决于 `/etc/pam.d/vsftpd`。启用 [**pam_shells**](https://manpages.ubuntu.com/manpages/noble/man8/pam_shells.8.html) 时，账号的 Shell 路径必须逐字出现在 `/etc/shells`。缺少时，按 [Ubuntu 的配置说明](https://ubuntu.com/server/docs/how-to/networking/ftp/) 用 `sudoedit /etc/shells` 单独加入一行 `/usr/sbin/nologin`。这是系统级有效 Shell 清单，会影响其他读取它的服务。共享主机须先评估影响，保留原有 PAM 检查。
- **SSH 准入**需要单独控制。`nologin` 无法单独阻止 SSH 端口转发。若服务器运行 [**OpenSSH**](https://ubuntu.com/server/docs/how-to/security/openssh/)，确认现有策略已排除 `ftp_client`，或按[管理连接的限制](#ssh-policy)设置后再继续。

```shell
sudo grep -E 'pam_shells|ftpusers|common-auth' /etc/pam.d/vsftpd
grep -Fx /usr/sbin/nologin /etc/shells
```

确认准入策略后，交互式设置独立口令。

```shell
sudo passwd ftp_client
```

### 3.2、<a id="directory">分开只读根目录和可写目录</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

开启 `chroot_local_user=YES` 后，登录所见的 `/` 对应服务器上的 `/home/ftp_client`。根目录归 `root`，传输账号只能在 `upload` 内写入。

| 服务器路径 | 客户端看到的路径 | 谁能写 |
| --- | --- | --- |
| `/home/ftp_client` | `/` | 仅管理员 |
| `/home/ftp_client/testfile.txt` | `/testfile.txt` | 管理员创建，传输账号可下载 |
| `/home/ftp_client/upload` | `/upload` | `ftp_client` 可上传、改名和删除自己的测试文件 |

```shell
sudo install -d \
  -o root \
  -g root \
  -m 0755 \
  /home/ftp_client
sudo install -d \
  -o ftp_client \
  -g ftp_client \
  -m 0700 \
  /home/ftp_client/upload
```

在新建的根目录放一个只供下载的示例文件，再以传输账号检查权限。预期依次显示 `root protected` 和 `upload writable`。

```shell
printf '%s\n' 'This is the content in the file.' |
  sudo tee /home/ftp_client/testfile.txt >/dev/null
sudo chmod 0644 /home/ftp_client/testfile.txt
sudo -u ftp_client test ! -w /home/ftp_client && echo 'root protected'
sudo -u ftp_client test -w /home/ftp_client/upload && echo 'upload writable'
```

<details>
<summary>展开查看旧版示例文件截图</summary>

截图保留了 `testfile.txt` 的内容和位置。权限以本节的设置为准。

![服务器主目录中的 testfile.txt 及其一行示例文本](./assets/image-20230529015352961.png)

</details>

## 四、<a id="vsftpd-conf">配置 vsftpd 并在本机验收</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 4.1、<a id="userlist">白名单、黑名单与目录限制</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

创建白名单时只填一行 `ftp_client`，不要写密码、冒号或行尾注释。文件由管理员维护，普通用户不可写。

```shell
sudoedit /etc/vsftpd.user_list
sudo chown root:root /etc/vsftpd.user_list
sudo chmod 0600 /etc/vsftpd.user_list
sudo grep -Fx ftp_client /etc/vsftpd.user_list
sudo grep -Fx ftp_client /etc/ftpusers
```

第一条 `grep` 应找到账号，第二条应无匹配。若被明确禁用，先核实禁用原因。保留 `root` 等系统账号的拒绝规则。

| 机制 | 如何判断 |
| --- | --- |
| 白名单 | `userlist_enable=YES` 且 `userlist_deny=NO` 时，只有 `userlist_file` 列出的名字能继续认证 |
| 黑名单 | `userlist_enable=YES` 且 `userlist_deny=YES` 时，拒绝文件中的名字，其余账号仍须通过认证 |
| PAM 禁止登录名单 | Ubuntu 默认通过 `/etc/pam.d/vsftpd` 检查 `/etc/ftpusers`。白名单无法覆盖这项拒绝 |
| 目录限制例外 | 同时启用 `chroot_local_user` 和 `chroot_list_enable` 时，`chroot_list_file` 中的账号会免于目录限制。本文关闭例外名单 |

### 4.2、<a id="local-config">编辑服务配置文件</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 `sudoedit /etc/vsftpd.conf` 对照[配置手册](https://manpages.ubuntu.com/manpages/noble/man5/vsftpd.conf.5.html)逐项修改。保留发行版的 `secure_chroot_dir` 等无冲突设置。**每个选项只留一条生效记录，等号两边不留空格，注释另起一行。** 配置文件不展开 Shell 变量。

下面这组配置只监听 `127.0.0.1`。保留本机地址，完成[加密和防火墙配置](#ftps)后再对外监听。

```ini
listen=YES
listen_ipv6=NO
listen_address=127.0.0.1
listen_port=21
ssl_enable=NO

anonymous_enable=NO
local_enable=YES
guest_enable=NO
pam_service_name=vsftpd
userlist_enable=YES
userlist_deny=NO
userlist_file=/etc/vsftpd.user_list
chroot_local_user=YES
chroot_list_enable=NO
write_enable=YES
local_umask=077

port_enable=NO
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40049
pasv_promiscuous=NO

idle_session_timeout=600
data_connection_timeout=300
xferlog_enable=YES
xferlog_std_format=NO
syslog_enable=NO
vsftpd_log_file=/var/log/vsftpd.log
```

- `listen` 和 `listen_ipv6` 不能同时为 `YES`。本例使用独立 IPv4 监听器。
- `write_enable` 允许执行写命令，实际能否写入还要看目录权限。`local_umask=077` 作用于本地账号新建的文件和目录，一般得到 `0600` 和 `0700`。
- `port_enable=NO` 禁用主动模式。`pasv_promiscuous=NO` 保留数据连接与控制连接的来源地址检查。
- `idle_session_timeout=600` 表示两条客户端命令间最多空闲 **10 分钟**。`data_connection_timeout=300` 限制数据传输停滞时间，单位也是秒。

<details>
<summary>展开查看匿名写入、虚拟用户、日志和旧配置的区别</summary>

| 选项 | 适用情形 |
| --- | --- |
| `anon_upload_enable`、`anon_mkdir_write_enable`、`anon_other_write_enable` | 分别控制匿名上传、建目录及其他写操作（如删除、改名）。本文禁止匿名登录，保持这些开关关闭 |
| `guest_enable`、`guest_username` | 将非匿名登录映射到指定系统账号。虚拟用户还需配套认证后端，不要混入这套本地用户配置 |
| `pam_service_name`、`user_config_dir` | 前者选择 PAM 服务，后者可按用户加载额外配置。`vsftpd.vu` 需要相应 PAM 文件，本例使用 `vsftpd` |
| `local_root` | 指定本地用户登录后的起始目录。这里使用各自的主目录，移除指向其他用户目录的旧设置 |
| `connect_from_port_20` | 决定主动传输是否使用传统数据源端口，不会让服务器常驻监听 `20` |
| `dual_log_enable=YES` | 同时写原生日志与标准传输日志，后者路径由 `xferlog_file` 指定，通常为 `/var/log/xferlog` |
| `use_localtime=YES` | 列目录等时间显示使用服务器本地时间。跨时区排错先对齐时区 |
| `tcp_wrappers` | 取决于编译支持。本文在防火墙限制来源，在 PAM 和账号名单限制登录 |

</details>

### 4.3、<a id="restart">重启服务并查看监听端口</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

保存后启动或重启服务。修改已有服务会影响连接，应在维护窗口内操作。

```shell
sudo systemctl restart vsftpd
sudo systemctl status vsftpd --no-pager
sudo ss -ltnp 'sport = :21'
```

预期看到 `active (running)`，且只有 `127.0.0.1:21` 在监听。若出现 `0.0.0.0:21` 或 `[::]:21`，先停止服务并核对监听配置。空闲时看不到整段被动端口属于正常情况。
<details>
<summary>展开查看服务状态和端口输出示例</summary>

```text
● vsftpd.service - vsftpd FTP server
     Loaded: loaded (/usr/lib/systemd/system/vsftpd.service; enabled)
     Active: active (running)
   Main PID: 1234 (vsftpd)

State   Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN  0      32         127.0.0.1:21        0.0.0.0:*    users:(("vsftpd",pid=1234,fd=3))
```

旧系统若已安装 `net-tools`，也可以用 `sudo netstat -ntlp | grep vsftpd` 过滤结果。进程号和队列大小以现场为准。

</details>

### 4.4、<a id="local-test">验证登录、列目录和下载</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在**服务器本机**运行。每条命令都会提示输入 `ftp_client` 的口令。第一条应列出 `testfile.txt` 和 `upload`，第二条应输出刚写入的那行文字。`-q` 放在首个参数位置，跳过个人配置。[`--noproxy`](https://everything.curl.dev/usingcurl/proxies/env.html) 只让本次请求直连指定主机，避免把明文的本机请求交给代理。

```shell
curl -q ftp://127.0.0.1/ \
  --noproxy 127.0.0.1 \
  --user ftp_client \
  --list-only
curl -q ftp://127.0.0.1/testfile.txt \
  --noproxy 127.0.0.1 \
  --user ftp_client
```

<details>
<summary>展开查看交互式 ftp 客户端的本机会话与响应码</summary>

若已安装传统客户端，可运行 `ftp 127.0.0.1`。确认使用被动模式。下面是删去主机信息的示意会话，`ftp>` 是提示符。客户端一般用 `quit` 或 `bye` 退出，部分也支持 `exit`。

```text
220 (vsFTPd 3.0.5)
Name (127.0.0.1): ftp_client
331 Please specify the password.
Password:
230 Login successful.
ftp> pwd
257 "/" is the current directory
ftp> ls
229 Entering Extended Passive Mode (|||40007|)
150 Here comes the directory listing.
-rw-r--r--    1 0     0        33 May 28 20:44 testfile.txt
drwx------    2 1001  1001   4096 May 28 20:44 upload
226 Directory send OK.
ftp> quit
221 Goodbye.
```

在 [**MacOS**](https://www.apple.com/macos/) 上复现旧客户端操作时，[**Homebrew**](https://brew.sh/) 的 [**inetutils**](https://formulae.brew.sh/formula/inetutils) 提供 `ftp` 和 `gftp`。仅为访问下文的 FTPS 服务，无需安装它。`127.0.0.1` 始终指向运行命令的机器。

```shell
brew install inetutils
command -v ftp
command -v gftp
```

</details>

本机验证通过后，如需开机自启，执行 `sudo systemctl enable vsftpd`。只做临时实验则可用 `sudo systemctl disable --now vsftpd` 停止并取消自启。

## 五、<a id="ftps">启用显式 FTPS 和远程访问</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 5.1、<a id="tls">先在本机验证证书</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**保持 `listen_address=127.0.0.1`。** 准备客户端信任的证书链和配套私钥，确认证书的使用者备用名称（SAN）包含服务域名。证书链用 PEM 格式，先放服务器证书，再放中间证书。私钥只授权服务启动所需的账号读取。没有合适证书时，停留在本机实验阶段。

再次编辑 `/etc/vsftpd.conf`。把原来的 `ssl_enable=NO` 改为 `YES`，其余同名项也原位修改。下面的证书路径需要换成实际文件路径。

```ini
ssl_enable=YES
implicit_ssl=NO
force_local_logins_ssl=YES
force_local_data_ssl=YES
require_ssl_reuse=YES
rsa_cert_file=/etc/ssl/certs/ftp.example.com.fullchain.pem
rsa_private_key_file=/etc/ssl/private/ftp.example.com.key
```

重启后，用 [**OpenSSL**](https://manpages.ubuntu.com/manpages/noble/man1/openssl-s_client.1ssl.html) 连接本机。把 `-servername` 和 `-verify_hostname` 后的域名都换成真实域名。私有 CA 签发时，另用 `-CAfile` 指向可信 CA 文件。

```shell
sudo systemctl restart vsftpd
openssl s_client \
  -starttls ftp \
  -connect 127.0.0.1:21 \
  -servername ftp.example.com \
  -verify_hostname ftp.example.com \
  -verify_return_error \
  -brief </dev/null
```

确认输出含 `Verification: OK` 并协商到 TLS 1.2 或更新版本。握手成功后，再在本机列一次目录。下列 [`--resolve`](https://curl.se/docs/manpage.html#--resolve) 只对这次请求把域名指向回环地址，仍会校验域名。把命令中的 `ftp.example.com` 换成证书对应的域名。私有 CA 需另加 `--cacert` 和 CA 文件路径。

```shell
host='ftp.example.com'
curl -q "ftp://$host/" \
  --noproxy "$host" \
  --resolve "$host:21:127.0.0.1" \
  --ssl-reqd \
  --user ftp_client \
  --list-only
```

看到 `testfile.txt` 与 `upload` 后再继续。如果报 `522`，先查[数据连接的 TLS 会话复用](#diagnostics)。

### 5.2、<a id="firewall">防火墙、云安全组和 NAT</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

被动模式需要同时放行控制端口和约定的数据端口。下面用 [**UFW**](https://ubuntu.com/server/docs/how-to/security/firewalls/) 限定来源，先把 `198.51.100.25` 换成**客户端出站后服务器实际看到的 IPv4 地址**。

- 先运行 `sudo ufw status verbose`。若已启用，检查默认入站策略及旧规则，已有的宽泛放行规则不会被一条更窄的允许规则抵消。
- 若由其他防火墙管理，在对应位置设置同等规则。若决定使用 UFW 且尚未安装，运行 `sudo apt install ufw`。启用前确认已允许实际 SSH 管理端口、管理来源和其他必需服务，保留控制台和当前会话。远程操作时不要直接启用或重置防火墙。

```shell
sudo ufw allow proto tcp from 198.51.100.25 to any port 21
sudo ufw allow proto tcp from 198.51.100.25 to any port 40000:40049
sudo ufw status numbered
```

只有确认管理通道和默认入站策略后，才在需要时执行 `sudo ufw enable`。重新检查规则生效，并用另一个管理会话确认仍能登录。

| 网络位置 | 核对内容 |
| --- | --- |
| 云安全组、主机防火墙 | 对同一客户端来源允许 TCP `21` 与 `40000–40049`，不要额外开放 `20`、`23` 或 `990` |
| 网关做地址转换（NAT） | 将上述端口逐一按原端口转发到同一台服务器，不要只转发 `21` |
| 传统 `PASV` 返回内网地址 | 在 `vsftpd.conf` 设置 `pasv_address=203.0.113.10`，换成客户端确实可达的公网地址。`EPSV` 不使用这项返回地址 |

### 5.3、<a id="remote-listen">切换监听地址</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

确认强制加密和来源限制都已生效，再把 `listen_address=127.0.0.1` 改成服务器网卡上实际绑定的 IPv4 地址。位于 NAT 后时通常填写内网地址，公网映射地址只用于网关和必要的 `pasv_address`。本例只监听 IPv4，测试域名应有指向正确入口的 A 记录。

```shell
ip -4 addr show
sudoedit /etc/vsftpd.conf
sudo systemctl restart vsftpd
sudo systemctl is-active vsftpd
sudo ss -ltnp 'sport = :21'
```

确认监听地址为预期的网卡地址，再从允许的客户端访问。只绑定该地址后，先前的 `127.0.0.1` 测试地址不再适用。

## 六、<a id="client">客户端访问与传输验收</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 6.1、<a id="client-settings">图形客户端怎么填</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

用 [**FileZilla Client**](https://filezilla-project.org/)、[**WinSCP**](https://winscp.net/eng/docs/ftps) 或 [**CuteFTP**](https://kb.globalscape.com/Knowledgebase/10228/CuteFTP-Basic-Connection-Setup-Using-the-Connection-Wizard) 新建站点。不同软件的字段名称略有差异。

| 字段 | 本例填写 |
| --- | --- |
| 主机和端口 | 证书匹配的域名 `ftp.example.com` 和 `21` |
| 协议与加密 | FTP，要求显式 FTP over TLS，禁止失败后退回明文 |
| 传输设置 | 被动模式，二进制传输 |
| 登录 | 用户名 `ftp_client`，连接时询问密码 |
| 远程目录 | 初次打开 `/`，上传时进入 `/upload` |

连接时核对证书。若域名不符、已过期或签发方不可信，先处理证书问题。登录后下载 `/testfile.txt`，再向 `/upload` 上传一个新文件、下载副本并核对内容。按需测试重命名、创建和删除子目录，只清理自己新建的测试项。

### 6.2、<a id="roundtrip">命令行上传、下载和逐字节比较</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在允许直连服务器的**另一台机器**上执行。先用 `curl --version` 确认支持 `ftp`、`ftps`。按 [curl 的显式 FTPS 用法](https://everything.curl.dev/ftp/ftps.html)，地址用 `ftp://`，每次都加 `--ssl-reqd` 强制升级。`ftps://` 会发起隐式握手。私有 CA 请给每次请求补上 [`--cacert`](https://curl.se/docs/sslcerts.html) 和可信 CA 路径，不要跳过证书验证。

把 `host` 换成实际域名，先列目录，确认这台客户端能建立数据连接。下面的直连参数只对本次命令指定的主机生效。在同一个终端中依次执行，任一步失败就先查原因。

```shell
host='ftp.example.com'
base="ftp://$host:21"
curl -q "$base/" \
  --noproxy "$host" \
  --ssl-reqd \
  --user ftp_client \
  --list-only
```

为本次测试生成独立目录和文件名，避免覆盖已有文件。每次请求只在提示时输入密码。

```shell
work_dir=$(mktemp -d)
name="probe-${work_dir##*/}.txt"
printf 'FTPS round trip: %s\n' "$name" > "${work_dir:?}/$name"

curl -q "$base/upload/$name" \
  --noproxy "$host" \
  --ssl-reqd \
  --user ftp_client \
  --upload-file "$work_dir/$name" &&
curl -q "$base/upload/$name" \
  --noproxy "$host" \
  --ssl-reqd \
  --user ftp_client \
  --output "$work_dir/downloaded.txt" &&
cmp "$work_dir/$name" "$work_dir/downloaded.txt" &&
  printf '文件内容一致，远端文件为 /upload/%s\n' "$name"
```

**验收时核对三件事。**

- 能列出根目录，能在 `/upload` 写入，下载副本与原文件逐字节相同。
- 用同一账号上传一个全新文件到 `/` 应被拒绝。尝试从 `/` 返回上级时看不到服务器上的其他用户目录。
- 关闭连接后，服务器的[传输日志](#troubleshooting)能对应到本次文件名。确认完成后，可用图形客户端删除本次测试文件。

## 七、<a id="server-access">用 SSH 管理服务器</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

上传文件和维护服务器是两件事。修改配置、重启服务和查看日志时，用独立的管理账号连接 [**SSH**](https://man.openbsd.org/ssh)。首次连接前通过云控制台或管理员取得主机密钥指纹，核对一致后再接受。若已知主机的密钥突然变化，应先查明原因。

```shell
ssh admin@ftp.example.com
```

<details>
<summary>展开查看 SSH 首次连接提示示例</summary>

```text
The authenticity of host 'ftp.example.com' can't be established.
ED25519 key fingerprint is SHA256:<fingerprint>.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

指纹是服务器身份的核验依据。通过之后，SSH 再按服务器策略使用密钥或口令验证管理员身份。

</details>

### 7.1、<a id="ssh-policy">限制传输账号使用 SSH</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

若现有 SSH 准入策略已排除 `ftp_client`，无需修改。否则先备份 SSH 配置，保留现有管理会话和控制台入口，检查 `/etc/ssh/sshd_config` 是否在全局段包含 `/etc/ssh/sshd_config.d/*.conf`。

在启用了该包含规则、且没有同名文件的 Ubuntu 主机上，用 `sudoedit /etc/ssh/sshd_config.d/60-ftp-client.conf` 加入以下[拒绝规则](https://man.openbsd.org/sshd_config#DenyUsers)。若已有同类规则，按既有策略合并，不覆盖其他账号的限制。

```text
DenyUsers ftp_client
```

先检查语法和实际生效的拒绝名单。只有语法检查通过、输出包含 `ftp_client` 且未排除管理账号，才执行 `sudo systemctl reload ssh`。保留旧会话，用第二个终端确认管理员仍能登录。

```shell
sudo sshd -t
sudo sshd -T | grep '^denyusers '
```

### 7.2、<a id="telnet">Telnet 与 SSH 的区别</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 要点 | 传统 Telnet | SSH |
| --- | --- | --- |
| 默认端口 | TCP `23` | TCP `22` |
| 传输保护 | 常见部署为明文，口令和会话可能被截获 | 加密会话，可核验主机密钥 |
| 身份验证 | 登录程序仍可要求用户名和密码 | 可按服务端策略使用公钥、口令等 |
| 用途 | 排查遗留终端服务 | 远程管理，可按策略提供 SFTP、端口转发等 |

**部署 FTP 或 FTPS 不需要安装 Telnet 服务端。** 检查 FTP 请用[服务监听检查](#restart)和[文件传输测试](#roundtrip)。仅能建立 TCP 连接，无法证明加密、认证或数据通道可用。

<details>
<summary>旧环境排查 · 找不到 telnet.service 怎么判断</summary>

```text
Unit telnet.service could not be found.
```

这条消息只表示没有这个名称的服务单元。旧系统可能由 `openbsd-inetd` 监听端口，再按连接调用 [**telnetd**](https://manpages.ubuntu.com/manpages/noble/man8/telnetd.8.html)。在确有此类遗留服务的机器上，可以只读核对监听进程和启动配置。

```shell
sudo ss -ltnp 'sport = :23'
systemctl status openbsd-inetd --no-pager
sudo grep -E '^[[:space:]]*telnet[[:space:]]' /etc/inetd.conf
```

下面的旧式登录提示说明服务仍会要求认证。若看到 `Connection closed by foreign host`，先查服务日志、访问策略和登录程序，不要为测试启用远程管理员明文登录。

```text
Connected to 127.0.0.1.
Escape character is '^]'.
server login: demo
Password:
```

</details>

## 八、<a id="troubleshooting">按现象排查与回退</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 8.1、<a id="diagnostics">从响应码找到失败环节</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

先看最后一条成功响应，再看下一步。`230` 表示登录成功，`150` 表示准备传输，典型的 `226` 表示服务器已完成本次传输。重要文件仍需比较内容。

| 现象 | 优先检查 |
| --- | --- |
| 连接被拒绝或超时 | 服务是否运行，域名是否指向正确入口，`21` 是否监听在目标地址，客户端来源是否被放行 |
| TLS 握手失败或证书警告 | 核对显式与隐式模式、域名、证书有效期、中间证书和客户端信任链。用[握手检查](#tls)区分证书与口令问题 |
| `530 Login incorrect` | 先确认使用了要求的加密方式，再查[白名单、拒绝名单](#userlist)、口令、账号状态和 [PAM Shell 检查](#login-policy) |
| `500 OOPS` 提示根目录可写 | 检查 `/home/ftp_client` 的属主、权限与 ACL。恢复[只读根目录、可写子目录](#directory)，不要把整棵目录改成 `777` |
| `230` 后列目录卡住，或 `425` | 检查被动模式、返回地址、被动端口和[每一层防火墙](#firewall)。本机成功、外网失败时尤其要查 NAT |
| `522` 且消息提及 `session reuse` | 核对客户端是否支持 FTPS 数据连接复用 TLS 会话，优先更新或更换客户端，保留服务端的复用检查 |
| `550` 或 `553` | 核对相对于登录根目录的路径、`write_enable`、目录写入和遍历权限、文件名限制及磁盘空间 |
| `426`、传输中断或迟迟没有完成响应 | 比对客户端和服务器日志。大文件传输时控制连接可能被中间设备判为空闲，数据连接也可能停滞。重试前核对文件大小和内容 |

<details>
<summary>展开排查 522 · 控制连接正常，列目录时提示 TLS session reuse required</summary>

先确认响应文字提到了会话复用。若双方的安全策略都允许 TLS 1.2，可以临时[限定协议版本](https://everything.curl.dev/usingcurl/tls/versions.html)再比较结果。

- 在[服务器本机](#tls)排查，给原命令加上 `--tlsv1.2` 和 `--tls-max 1.2`，保留 `--resolve` 和已有的 CA 选项。
- 在[远程客户端](#roundtrip)排查，沿用第 6.2 节的 `host` 和 `base`。使用私有 CA 时仍须指定 `--cacert`。

```shell
curl -q "$base/" \
  --noproxy "$host" \
  --ssl-reqd \
  --tlsv1.2 \
  --tls-max 1.2 \
  --user ftp_client \
  --list-only
```

若这次成功，则在相同条件下验证上传和下载，再换用能正确复用会话的新版客户端。诊断结束后去掉这两个版本参数，不要为兼容旧客户端关闭证书校验或把 `require_ssl_reuse` 改为 `NO`。

</details>

服务启动失败先查服务日志。已经登录但上传失败，再查传输日志与目录权限。第一次传输前，日志文件可能尚未生成。

```shell
sudo journalctl -u vsftpd \
  -n 50 \
  --no-pager
sudo tail -n 50 /var/log/vsftpd.log
sudo ls -ld /home/ftp_client /home/ftp_client/upload
sudo passwd -S ftp_client
```

### 8.2、<a id="rollback">恢复修改前的配置</a> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 先用 `sudo systemctl stop vsftpd` 停止服务，撤销本次新增的端口转发、安全组规则和防火墙规则，保留 SSH 管理通道。`sudo ufw status numbered` 可查看规则，用 `sudo ufw delete 编号` 精确删除本次新增项，每删一条都重新核对编号。
- 核对[备份目录](#install)和当前配置的差异。新终端里需要先把 `backup_dir` 设为当时记录的实际路径。`diff` 只比较文件，有差异时返回状态码 `1`。

```shell
sudo diff -u "${backup_dir:?}/vsftpd.conf" /etc/vsftpd.conf
```

**恢复主配置会覆盖当前文件。** 确认差异，先留存仍需保留的修改，再执行恢复。

```shell
sudo cp -a "${backup_dir:?}/vsftpd.conf" /etc/vsftpd.conf
```

- 主配置备份不包含账号、数据、证书和所有访问规则。逐项恢复本次变动的名单和 `/etc/shells` 条目，保留同期其他人的修改。若停用专用账号，先锁定该账号并保留上传文件，再评估是否撤销 SSH 限制。
- 新装后放弃部署时保持服务停用，执行 `sudo systemctl disable vsftpd` 取消自启。恢复既有服务时，先确认旧配置不会暴露明文登录，再恢复原先的启动状态并复查监听、登录和传输。

<details>
<summary>旧版参考资料 · Ubuntu 20.04、命令行客户端与 Telnet</summary>

原笔记基于 Ubuntu 20.04。旧资料用于对照当时的环境，实际配置以目标版本的 `man 5 vsftpd.conf` 和本文各节链接的官方文档为准。

- [Akamai / Linode 的 Ubuntu 20.04 安装示例原稿](https://raw.githubusercontent.com/linode/docs/develop/docs/guides/tools-reference/file-transfer/vsftpd-on-ubuntu-2004-installation-and-configuration/index.md)
- [简书的客户端笔记](https://www.jianshu.com/p/d395a16648e1)和 [SSH 命令速查](https://wangchujiang.com/linux-command/c/ssh.html)
- [简书的旧版 Telnet 服务配置](https://www.jianshu.com/p/1c6d99e078b6)和 [CSDN 的连接关闭案例](https://blog.csdn.net/whbttst/article/details/96428805)

</details>

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
