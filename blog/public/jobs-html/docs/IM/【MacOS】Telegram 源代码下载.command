#!/bin/zsh
# shell: zsh
# 【MacOS】Telegram 源代码下载.command · 每个版本一份 Git 源码，在原目录准备开发入口。
# 交互依赖 fzf。下载用 Git，只有 iOS 的官方工程生成会用到 Python 和 Bazel。

REVISION="4334a025cfdfcbf10ed5d98d5f07914797e7c19f"
REGION_URL="https://www.cloudflare.com/cdn-cgi/trace"
client=ios
clients=(ios android android-x desktop macos web-k web-a tdlib)
typeset -a ENTRY_POINTS client_choices
dest="" ref="" parent="" stage="" revision="" log_file=""
script_path="${0:A}" approved_dir_id="" recovery_dir=""
script_dir="${script_path:h}"
network_mode="" download_proxy="" source_route=""
automatic=0 colors=0 project_only=0 reuse_source=0 skip_project=0 override_version=0 refresh_project=0
config="" study_config="" project_root="" python_bin=""
repository="" repo="" title_name="" ide="" launch_path=""
menu_mode=0 interactive_session=0 choice=0 response="" fzf_bin=""
typeset -A positions queries
menu_flags=(--sync --no-sort --no-multi --layout=reverse --border --print-query --expect=left
            --prompt='搜索 › ' --bind='up:up,down:down,tab:down,shift-tab:up,esc:abort,ctrl-c:abort')
# 只给交互终端添加颜色，写入文件的内容始终是纯文本。
report() {
    if (( colors )); then
        printf '\033[%sm%s\033[0m\n' "$1" "$2" >&2
    else
        printf '%s\n' "$2" >&2
    fi
    if [[ -n "$log_file" ]]; then
        printf '%s\n' "$2" >> "$log_file"
    fi
}

# 在错误位置退出，保留可用于诊断的返回码。
die() {
    report '1;31' "✖ $1"
    exit "${2:-1}"
}

# 一处维护官方仓库、可验证的入口及推荐工具，菜单与命令行共用。
select_client() {
    local slug
    client="$1"
    launch_path=.
    case "$client" in
        ios)
            title_name='iOS / iPadOS'; slug=TelegramMessenger/Telegram-iOS; ide=Xcode
            launch_path=Telegram/Telegram.xcodeproj
            ENTRY_POINTS=(Telegram/Telegram-iOS/main.m versions.json build-system/Make/Make.py) ;;
        android)
            title_name=Android; slug=TelegramMessenger/Telegram-Android; ide='Android Studio'
            ENTRY_POINTS=(settings.gradle) ;;
        android-x)
            title_name='Telegram X · Android'; slug=TGX-Android/Telegram-X; ide='Android Studio'
            ENTRY_POINTS=(settings.gradle.kts) ;;
        desktop)
            title_name='Desktop · Windows / macOS / Linux'; slug=telegramdesktop/tdesktop; ide=CLion
            ENTRY_POINTS=(CMakeLists.txt) ;;
        macos)
            title_name='原生 macOS'; slug=TelegramMessenger/telegram-macos; ide=Xcode
            launch_path=Telegram-Mac.xcworkspace
            ENTRY_POINTS=("$launch_path/contents.xcworkspacedata" Telegram.xcodeproj/project.pbxproj) ;;
        web-k)
            title_name='Web K'; slug=morethanwords/tweb; ide='Visual Studio Code'
            ENTRY_POINTS=(package.json) ;;
        web-a)
            title_name='Web A'; slug=Ajaxy/telegram-tt; ide='Visual Studio Code'
            ENTRY_POINTS=(package.json) ;;
        tdlib)
            title_name='TDLib · 跨平台客户端库'; slug=tdlib/td; ide=CLion
            ENTRY_POINTS=(CMakeLists.txt) ;;
        *) die "未知客户端 $1，请用 --list 查看可选项。" 2 ;;
    esac
    repo="${slug:t}"
    repository="https://github.com/$slug.git"
}

# 菜单按实际顺序绑定标识符，过滤后仍能选中正确的仓库。
list_clients() {
    local key
    client_choices=()
    for key in "${clients[@]}"; do
        select_client "$key"
        client_choices+=("$title_name  ·  $ide  ·  $client")
        if (( ! menu_mode )); then printf '%-11s %s  ·  %s  ·  %s\n' "$client" "$title_name" "$ide" "$repository"; fi
    done
}

usage() {
    cat <<HELP
zsh "./${script_path:t}" [--client 客户端] [--latest] [--dest 目录] [--network auto|current] [--yes]
  无参数               双击进入 fzf，缺少 fzf 时使用数字菜单。回车确认，← 返回，Esc 取消
  --list               查看客户端、开发工具和官方地址
  --client 标识        ios（默认）、android、android-x、desktop、macos、web-k、web-a、tdlib
  --fixed              只用于 iOS，默认下载报告提交 $REVISION
  --latest             下载默认分支 HEAD，非 iOS 默认使用此选项
  --dest 路径          默认放在脚本旁的 仓库名-版本，显式相对路径以当前终端目录为准
  --generate-project   使用本地源码，确认后准备或打开入口。iOS 首次调用官方 generateProject
  --refresh-project    与 --generate-project --dest --configuration 合用，备份并重新生成 iOS 工程
  --no-project         仅下载主仓，不询问准备工程
  --check-python       单独体检 Python 3 和标准库
  --configuration 文件  iOS 自定义开发 JSON，默认临时使用无账号的研读配置
  --override-xcode-version  仅 iOS，显式放宽版本检查。版本不同时也可在提示风险后回车继续
  --network auto       仅确认中国大陆出口后可使用已启用的本机代理，保留显式配置
  --network current    沿用现有连接，不查地区。交互默认 auto，--yes 默认 current
  --yes                仅跳过下载确认。已有目录覆盖和准备工程仍需交互确认
  --help, -h           显示本说明
HELP
}

# 单个终端会话内临时使用 ZLE，支持粘贴路径和立即返回，不修改用户的按键配置。
telegram_back() {
    nav=back
    zle .accept-line
}
telegram_cancel() {
    nav=cancel
    zle .accept-line
}
enable_input() {
    local key
    zmodload zsh/zle && bindkey -N telegram_input emacs || die '无法初始化 zsh 行编辑器。'
    zle -N telegram_back
    zle -N telegram_cancel
    bindkey -M telegram_input '^[' telegram_cancel
    for key in '^[[D' '^[OD' '^[[1;2D' '^[[1;3D' '^[[1;5D' '^[[1;9D'; do
        bindkey -M telegram_input "$key" telegram_back
    done
    bindkey -M telegram_input '^D' telegram_cancel
}
cancel_run() {
    report '1;33' '已取消，已完成的独立步骤会保留。'
    exit 130
}

# 消费连按的左键与紧随其后的回车，避免在上一页自动确认。
drain_keys() {
    local i key
    for ((i=0; i<64; i++)); do
        read -rsk 1 -t 0.12 key 2>/dev/null || break
    done
}
read_input() {
    local prompt="$1" can_back="$2" nav="" KEYTIMEOUT=18
    if (( can_back )); then prompt+='  ← 返回上一页配置'; fi
    while true; do
        report '1;31' "$prompt  Esc / Ctrl+C 取消"
        response=""
        nav=""
        vared -e -M telegram_input response || cancel_run
        case "$nav" in
            back) drain_keys; (( can_back )) && return 10 ;;
            cancel) cancel_run ;;
            *) return 0 ;;
        esac
    done
}

# 不执行输入文本。兼容 Finder 拖入的空格转义和手工输入的带引号路径。
ask_path() {
    local value
    local -a tokens
    while true; do
        read_input "$1" 1 || return 10
        value="${response%$'\r'}"
        # 拖入时终端会在路径后补空格。只取单个词，多个词仍按手输的整条路径处理。
        tokens=("${(@z)value}")
        if (( ${#tokens} == 1 )); then value="${tokens[1]}"; fi
        if [[ "$value" == *\\* || "$value" == \"*\" || "$value" == \'*\' ]]; then
            value="${(Q)value}"
        fi
        if [[ "$value" == '~/'* ]]; then value="$HOME/${value#\~/}"; fi
        if [[ -n "$value" && "$value" != *[[:cntrl:]]* ]]; then
            [[ "$value" == /* ]] || value="$PWD/$value"
            response="$value"
            return 0
        fi
        report '1;33' '请指定一个明确的路径。'
    done
}

# 双击启动时 PATH 可能不含 Homebrew 的 bin。只寻找已有 fzf，不安装任何软件。
prepare_menu() {
    local candidate
    for candidate in "$(whence -p fzf)" /opt/homebrew/bin/fzf /usr/local/bin/fzf; do
        if [[ -f "$candidate" && -x "$candidate" ]]; then fzf_bin="$candidate"; break; fi
    done
    unset FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE FZF_DEFAULT_COMMAND
    (( colors )) || menu_flags+=(--no-color)
    if [[ -n "$fzf_bin" ]] && "$fzf_bin" --version >/dev/null 2>&1 &&
        "$fzf_bin" "${menu_flags[@]}" --header=测试 --bind='load:pos(1)' --query='' --filter=probe <<<probe >/dev/null 2>&1; then
        return 0
    fi
    fzf_bin=""
    report '1;33' '没有可用的 fzf，改用数字菜单。输入序号后回车，不会自动安装软件。'
}

# 新电脑上缺少 fzf 时仍可双击使用。只匹配展示过的编号，不把输入当算式解析。
select_by_number() {
    local page="$1" title="$2" index
    shift 2
    local initial="${positions[$page]:-1}"
    report '1;34' "$title"
    for (( index=1; index<=$#; index++ )); do
        report '0;32' "$index  $argv[index]"
    done
    while true; do
        read_input "输入编号，回车默认选择 $initial。" 1 || return 10
        for (( index=1; index<=$#; index++ )); do
            if [[ "${response:-$initial}" == "$index" ]]; then
                choice="$index"
                positions[$page]="$index"
                return 0
            fi
        done
        report '1;33' '请使用上面列出的序号。'
    done
}

# 只有明确的左键能返回上一页。无匹配时 fzf 会返回 1，也要先识别按键。
select_one() {
    if [[ -z "$fzf_bin" ]]; then select_by_number "$@"; return $?; fi
    local page="$1" title="$2" output query key selected rc=0 i pos=1
    shift 2
    query="${queries[$page]:-}"
    if [[ -z "$query" ]]; then pos="${positions[$page]:-1}"; fi
    output=$(printf '%s\n' "$@" | "$fzf_bin" "${menu_flags[@]}" \
        --query="$query" --bind="load:pos($pos)" \
        --header="$title"$'\n''↑/↓ 选择、回车确认   ← 返回上一层   Esc / Ctrl+C 取消') || rc=$?
    query="${output%%$'\n'*}"
    output="${output#*$'\n'}"
    key="${output%%$'\n'*}"
    queries[$page]="$query"
    if [[ "$key" == left ]] && (( rc == 0 || rc == 1 )); then drain_keys; return 10; fi
    case "$rc" in
        0) ;;
        1) die '没有匹配的选项，未执行操作。' 1 ;;
        130) cancel_run ;;
        *) die 'fzf 选择失败，未执行操作。' "$rc" ;;
    esac
    selected="${output#*$'\n'}"
    for ((i=1; i<=$#; i++)); do
        if [[ "$selected" == "${argv[i]}" ]]; then
            positions[$page]="$i"
            choice="$i"
            return 0
        fi
    done
    die '没有有效选项，未执行操作。'
}
show_menu_intro() {
    report '1;32' 'Telegram · 源代码下载'
    report '0;32' '选择客户端后，用 Git 把源码下载到脚本旁。工程入口和源码放在一起。'
    report '0;32' '下载后另行确认是否准备工程。只有 iOS 生成工程需要 Python 3 和完整 Xcode。'
    while true; do
        read_input '直接按回车进入菜单。' 0
        [[ -z "$response" ]] && return 0
    done
}

# 逐页收集下载或生成工程的配置。后退只修改计划，确认前不访问网络、不写文件。
interactive_menu() {
    local page=intro previous="" fixed_dir="$script_dir/Telegram-iOS-${REVISION:0:12}"
    local latest_dir target last_client="" last_action=0
    local -a dirs options
    local dir legacy title custom warning="" last_directory=""
    prepare_menu
    list_clients
    while true; do
        case "$page" in
            intro)
                show_menu_intro
                page=client ;;
            client)
                select_one client '选择想看的 Telegram 源码' "${client_choices[@]}" || { page=intro; continue; }
                select_client "${clients[choice]}"
                if [[ "$last_client" != "$client" ]]; then
                    unset 'queries[action]' 'positions[action]' 'queries[directory]' 'positions[directory]'
                    last_client="$client"
                fi
                latest_dir="$script_dir/$repo-latest"
                page=action ;;
            action)
                project_only=0; reuse_source=0; override_version=0
                dest=""; config=""; ref=HEAD; target="$latest_dir"
                if [[ "$client" == ios ]]; then
                    options=("下载报告对应版本  ·  ${REVISION:0:12}" '检查 Python 环境  ·  仅体检'
                             '生成官方 Xcode 工程  ·  已有工程直接打开' '下载最新版本  ·  HEAD')
                else
                    options=('下载最新版本  ·  HEAD' "准备或打开已有源码  ·  $ide")
                fi
                select_one action "$title_name  ·  选择操作" "${options[@]}" || { page=client; continue; }
                if (( choice != last_action )); then
                    unset 'queries[directory]' 'positions[directory]'
                fi
                last_action="$choice"
                case "$client/$choice" in
                    ios/1) ref="$REVISION"; target="$fixed_dir" ;;
                    ios/2) check_python_environment; exit 0 ;;
                    ios/3|*/2) project_only=1 ;;
                esac
                warning=""
                page=directory ;;
            directory)
                if (( project_only )) && [[ "$client" == ios ]]; then
                    title='请选择已有 iOS 源码的根目录'
                    custom='指定其他源码目录…'
                    dirs=("$fixed_dir" "$latest_dir")
                    options=("报告对应版本  ·  $fixed_dir" "最新版本  ·  $latest_dir")
                else
                    title='请选择下载位置  ·  目录已存在时会询问是否覆盖'
                    if (( project_only )); then title="请选择 $title_name 的源码根目录"; fi
                    custom='指定其他目录…'
                    dirs=("$target")
                    options=("默认目录  ·  $target")
                fi
                # 旧版放在 Downloads。只列出实际存在的 Git 源码，不改变新下载的默认位置。
                for dir in "${dirs[@]}"; do
                    if legacy_source "$dir"; then
                        legacy="$REPLY"
                        dirs+=("$legacy")
                        options+=("旧下载目录  ·  $legacy")
                    fi
                done
                select_one directory "${warning}$title" "${options[@]}" "$custom" || { page=action; continue; }
                warning=""
                if (( choice > ${#dirs} )); then
                    page=custom
                else
                    dest="${dirs[choice]}"
                    previous=directory
                    page=plan
                fi ;;
            custom)
                if (( project_only )); then
                    ask_path '拖入或输入已有源码的根目录，按回车确认。' || { page=directory; continue; }
                else
                    ask_path '拖入或输入完整下载目录路径，按回车确认。' || { page=directory; continue; }
                fi
                dest="$response"
                previous=custom
                page=plan ;;
            plan)
                normalize_destination
                if (( project_only )); then
                    if ! read_existing_revision; then
                        warning="$REPLY"$'\n'
                        report '1;33' "$REPLY"
                        page="$previous"; continue
                    fi
                elif ! confirm_destination; then
                    warning="$response"$'\n'
                    page="$previous"; continue
                elif (( reuse_source )); then
                    offer_project && exit 0
                    page="$previous"; continue
                fi
                if (( project_only )); then
                    if [[ "$dest" != "$last_directory" ]]; then
                        unset 'queries[config]' 'positions[config]'
                        last_directory="$dest"
                    fi
                    if [[ "$client" != ios ]] || project_exists "$dest"; then
                        offer_project || { page="$previous"; continue; }
                    else
                        configure_project || { page="$previous"; continue; }
                    fi
                    exit 0
                fi
                confirm_plan || { page="$previous"; continue; }
                return 0 ;;
        esac
    done
}

# 只在单独生成时选配置，版本风险由所有入口共用的工程确认页说明。
configure_project() {
    local page=config previous=""
    while true; do
        case "$page" in
            config)
                select_one config '官方工程  ·  选择开发配置' \
                    '研读配置  ·  占位值，无需真实账号' \
                    '使用自己的开发配置 JSON…' || return 10
                config=""
                if (( choice == 2 )); then page=json
                else previous=config; page=confirm; fi ;;
            json)
                ask_path '拖入或输入开发配置 JSON 文件，按回车确认。' || { page=config; continue; }
                config="$response"
                previous=json
                page=confirm ;;
            confirm)
                offer_project && return 0
                page="$previous" ;;
        esac
    done
}

# 仅供选择老版本或补做工程时查找，显式 --dest 始终优先。
legacy_source() {
    [[ "${HOME:-}" == /* ]] || return 1
    REPLY="$HOME/Downloads/${1:t}"
    [[ ! "$REPLY" -ef "$1" && ! -L "$REPLY" && -d "$REPLY/.git" && -f "$REPLY/$ENTRY_POINTS[1]" ]]
}

# 显式参数与双击菜单共用目标校验和执行流程。
parse_cli() {
    local suffix="${REVISION:0:12}" fixed=0
    report '1;32' 'Telegram · 源代码下载'
    if [[ "$#" == 1 && "$1" == --check-python ]]; then
        check_python_environment
        exit 0
    fi
    ref="$REVISION"
    while (( $# )); do
        case "$1" in
            --help|-h) usage; exit 0 ;;
            --list) list_clients; exit 0 ;;
            --client) client="${2:-}"; [[ -n "$client" ]] || die '--client 缺少标识。' 2; shift ;;
            --check-python) die '--check-python 需要单独使用。生成工程前会自动进行这项检查。' 2 ;;
            --fixed) fixed=1 ;;
            --network)
                case "${2:-}" in
                    auto|current) network_mode="$2" ;;
                    *) die '--network 只接受 auto 或 current。' 2 ;;
                esac
                shift ;;
            --latest) ref=HEAD; suffix=latest ;;
            --generate-project) project_only=1 ;;
            --refresh-project) refresh_project=1 ;;
            --no-project) skip_project=1 ;;
            --override-xcode-version) override_version=1 ;;
            --configuration)
                [[ $# -ge 2 && -n "$2" && "$2" != --* ]] || die '缺少开发配置文件路径。' 2
                config="$2"
                [[ "$config" == /* ]] || config="$PWD/$config"
                shift ;;
            --yes) automatic=1 ;;
            --dest)
                [[ $# -ge 2 && -n "$2" && "$2" != --* ]] || die '--dest 后需要填写目录。' 2
                dest="$2"
                shift ;;
            *) die "未知选项 $1，请用 --help 查看帮助。" 2 ;;
        esac
        shift
    done
    select_client "$client"
    if (( refresh_project )); then
        [[ "$client" == ios && "$project_only" == 1 && -n "$config" && -n "$dest" ]] ||
            die '--refresh-project 仅用于 iOS，需同时指定 --generate-project、--dest、--configuration。' 2
    fi
    if [[ "$client" != ios ]]; then
        if (( fixed || override_version )) || [[ -n "$config" ]]; then
            die '--fixed、--override-xcode-version 和 --configuration 仅适用于 iOS。' 2
        fi
        ref=HEAD; suffix=latest
    fi
    if (( fixed )) && [[ "$ref" == HEAD ]]; then die '--fixed 与 --latest 不能同用。' 2; fi
    if (( skip_project && (project_only || override_version) )); then
        die '--no-project 不能与 --generate-project 或 --override-xcode-version 同用。' 2
    fi
    if [[ -n "$config" ]] && (( skip_project )); then
        die '仅生成官方工程时才能指定 --configuration。' 2
    fi
    if [[ -z "$dest" ]]; then
        dest="$script_dir/$repo-$suffix"
        if (( project_only )) && [[ ! -e "$dest" && ! -L "$dest" ]] && legacy_source "$dest"; then
            dest="$REPLY"
            report '0;32' "已找到旧下载目录 $dest"
        fi
    fi
    normalize_destination
    if (( ! project_only )); then
        confirm_destination || exit 0
        if (( reuse_source )); then return 0; fi
    fi
    confirm_plan
}
normalize_destination() {
    [[ "$dest" == /* ]] || dest="$PWD/$dest"
    while [[ "$dest" == */ && "$dest" != / ]]; do dest="${dest%/}"; done
    [[ "$dest" != / && "$dest" != */. && "$dest" != */.. && "$dest" != *[[:cntrl:]]* ]] ||
        die '请指定明确的目录名称，不要使用根目录、末尾的 . 或 .. 或控制字符。' 2
}
# 只读取已启用的本机回环代理。显式环境（包括空值）、自动配置与系统排除规则优先。
detect_download_proxy() {
    setopt localoptions extendedglob
    local key host port scheme target_host="${1:-github.com}"
    local -A settings=()
    local -a exceptions=()
    download_proxy=""
    [[ "$OSTYPE" == darwin* && -x /usr/sbin/scutil ]] || return 1
    for key in http_proxy HTTP_PROXY https_proxy HTTPS_PROXY all_proxy ALL_PROXY no_proxy NO_PROXY; do
        (( ${+parameters[$key]} )) && return 1
    done

    local line value in_list=0
    while read -r key line value; do
        [[ "$key" == ExceptionsList ]] && { in_list=1; continue; }
        [[ "$key" == '}' ]] && { in_list=0; continue; }
        [[ "$line" == : ]] || continue
        if (( in_list )); then
            exceptions+=("${(L)value}")
        else
            case "$key" in
                ProxyAutoConfigEnable|ProxyAutoDiscoveryEnable) [[ "$value" == 1 ]] && return 1 ;;
                HTTPSEnable|HTTPSProxy|HTTPSPort|SOCKSEnable|SOCKSProxy|SOCKSPort) settings[$key]="$value" ;;
            esac
        fi
    done < <(/usr/sbin/scutil --proxy 2>/dev/null)
    for value in "${exceptions[@]}"; do
        # 限制通配符的语法，只为系统列出的主机名做匹配。
        [[ "$value" == /* || "$value" == */* ]] && continue
        [[ "$value" == [[:alnum:].*\?-]## ]] || continue
        [[ "$target_host" == ${~value} || "$target_host" == *."${value#.}" ]] && return 1
    done

    for key in HTTPS SOCKS; do
        [[ "${settings[${key}Enable]}" == 1 ]] || continue
        host="${settings[${key}Proxy]}"
        port="${settings[${key}Port]}"
        case "$host" in
            127.0.0.1|localhost) host=127.0.0.1 ;;
            ::1|'[::1]') host='[::1]' ;;
            *) continue ;;
        esac
        [[ "$port" == <1-65535> ]] || continue
        scheme=http
        [[ "$key" == SOCKS ]] && scheme=socks5h
        download_proxy="$scheme://$host:$port"
        return 0
    done
    return 1
}

confirm_plan() {
    if (( project_only )); then
        report '0;32' "在原目录准备或打开工程 ${dest}。Ctrl+C 取消。"
        return
    fi
    local prompt='直接按回车继续。'
    if [[ -z "$network_mode" ]]; then
        network_mode=current
        if (( interactive_session && ! automatic )); then network_mode=auto; fi
    fi
    download_proxy=""
    if [[ "$network_mode" == auto ]] && detect_download_proxy; then
        report '1;33' '自动模式会向 Cloudflare 查询公网出口地区，最多 3 秒。对方能看到出口 IP，日志只记地区。'
        report '32;4' "$REGION_URL"
        report '1;33' '仅中国大陆出口会优先使用本机代理，断流时切换连接。境外（含港澳台）或判断失败时只用原连接。'
        report '1;33' '代理可见 GitHub 目标并消耗流量。仅限本次 GitHub 下载和确认的子模块获取，进程退出即失效。不改系统或 Git 配置。'
        prompt='回车自动判断并下载，输入 d 回车沿用原连接并跳过地区查询。'
    fi
    report '0;32' "从官方 Git 仓库浅拉取 $title_name · $ref。Git 接收数据时显示进度和速度。"
    report '32;4' "$repository"
    if [[ -n "$approved_dir_id" ]]; then
        report '1;33' "已确认覆盖，校验通过后替换 $dest"
    else
        report '0;32' "新目录 $dest"
    fi
    report '0;32' "确认后在系统临时目录保留本次日志。Ctrl+C 取消。"
    if (( ! skip_project )) && [[ "$OSTYPE" == darwin* && "$interactive_session" == 1 ]]; then
        report '0;32' '下载后另行询问是否准备或打开入口，源码留在同一目录。'
    fi
    if (( ! automatic )); then
        (( interactive_session )) || die '请在交互终端运行，非交互模式需明确传入 --yes。' 2
        while true; do
            read_input "$prompt" "$menu_mode" || return 10
            if [[ -n "$download_proxy" && "$response" == [dD] ]]; then
                network_mode=current
                download_proxy=""
                break
            fi
            [[ -z "$response" ]] && break
        done
    fi
}

# 只回收本次启动的任务和 mktemp 生成的私有临时目录。
TRAPEXIT() {
    local rc=$?
    [[ -n "$log_file" ]] || return "$rc"
    trap - HUP INT TERM
    if [[ -n "$study_config" ]]; then rm -f -- "$study_config"; fi
    if [[ -n "$recovery_dir" ]]; then restore_previous; fi
    if [[ -n "$stage" && "$stage" == "$parent"/.tg-???????? && -d "$stage" && ! -L "$stage" ]]; then
        if ! rm -r -- "$stage"; then
            report '1;31' "临时目录清理失败，请检查 $stage"
            (( rc != 0 )) || rc=1
        fi
    fi
    if (( rc == 0 )); then report '1;32' "退出码 0"
    else report '1;31' "退出码 $rc"; fi
    return "$rc"
}

# 确认后建立日志并设置中断清理，不改变宿主环境。
initialize_runtime() {
    umask 077
    set -o pipefail
    unset CDPATH
    log_file=$(mktemp "${${TMPDIR:-/tmp}%/}/download-telegram.log.XXXXXXXX") || die '无法在系统临时目录建立日志。'
    trap 'exit 129' HUP
    trap 'exit 130' INT
    trap 'exit 143' TERM
    report '1;34' "日志 $log_file"
    report '1;34' "源码目录 $dest"
}

# 用设备号和 inode 识别确认过的目录，防止下载期间同名目录被调换。
directory_id() {
    local -A info
    [[ -d "$1" && ! -L "$1" ]] && zstat -H info -- "$1" || return 1
    REPLY="$info[device]:$info[inode]"
}

confirm_destination() {
    local REPLY reason="" physical identity
    approved_dir_id=""
    reuse_source=0
    if [[ -L "$dest" || ( -e "$dest" && ! -d "$dest" ) ]]; then
        reason='目标是文件或符号链接，请另选下载目录。'
    elif [[ ! -d "$dest" ]]; then
        return 0
    else
        physical="${dest:A}"
        if [[ "$physical" == / || "${HOME:A}/" == "$physical/"* || "${PWD:A}/" == "$physical/"* ||
              "$script_path" == "$physical/"* || "$dest" -ef "$HOME/Downloads" ||
              "$dest" -ef "$HOME/Desktop" || "$dest" -ef "$HOME/Documents" ||
              "$dest" -ef "$HOME/Library" || "$dest" -ef "$HOME/Pictures" ||
              "$dest" -ef /Applications || "$dest" -ef /Library || "$dest" -ef /System ]]; then
            reason='请指定单独存放源码的子目录，不能覆盖此位置。'
        fi
    fi
    if [[ -n "$reason" ]]; then
        (( menu_mode )) || die "$reason $dest" 2
        report '1;33' "$reason $dest"
        response="$reason"
        return 10
    fi

    (( interactive_session )) || die "目录已存在，覆盖必须在交互终端确认。请另选 --dest 或在终端运行。$dest" 2
    zmodload -F zsh/stat b:zstat && directory_id "$dest" || die "无法核对目录，已停止。$dest"
    identity="$REPLY"
    report '1;33' "目录已存在：$dest"
    report '1;33' '新源码校验通过后会替换整个目录，本地修改和额外文件不会合并。'
    report '1;33' '旧目录将移到废纸篓，无法移入时保留同级备份。'
    local prompt='是否覆盖此目录？[Y/n] 回车默认是，输入 n 跳过下载。'
    if [[ "$OSTYPE" == darwin* ]] && (( ! skip_project )); then
        prompt='是否覆盖此目录？[Y/n] 回车默认是，输入 n 沿用已有源码，继续询问打开或生成工程。'
    fi
    while true; do
        read_input "$prompt" "$menu_mode" || return 10
        case "${(L)response}" in
            ''|y|yes|是) approved_dir_id="$identity"; return 0 ;;
            n|no|否)
                reuse_source=1
                report '0;32' "已保留原目录，跳过下载。$dest"
                return 0 ;;
            *) report '1;33' '请输入 y 或 n，也可以直接回车。' ;;
        esac
    done
}

check_destination() {
    local REPLY
    if [[ -n "$approved_dir_id" ]]; then
        directory_id "$dest" && [[ "$REPLY" == "$approved_dir_id" ]] ||
            die "确认后目标目录已变化，已停止替换。$dest"
    elif [[ -e "$dest" || -L "$dest" ]]; then
        die "目标已被占用，未覆盖 $dest"
    fi
}

# 下载不依赖包管理器，缺少系统工具时不擅自安装。
prepare_download() {
    local tool
    check_destination
    for tool in git awk grep tee tr df mkdir mv rm; do
        command -v "$tool" >/dev/null || die "找不到 ${tool}，请先安装 Git 和 macOS 命令行工具。"
    done
    git --version >/dev/null || die 'Git 无法运行，请检查 Xcode Command Line Tools。'
    parent="${dest%/*}"
    parent="${parent:-/}"
    mkdir -p -- "$parent" || die "不能创建父目录 $parent"
    stage=$(mktemp -d "$parent/.tg-XXXXXXXX") || die "不能在 $parent 内创建临时目录。"
    mkdir "$stage/ready" || die '无法创建待发布目录。'
}

# 仅在可能使用本机代理时查询。响应含 IP，只提取唯一的地区码，查询失败时不启用代理。
mainland_download_exit() {
    local region
    report '1;34' '正在判断公网出口地区…'
    region=$(curl -q --silent --fail --proto '=https' --noproxy '*' \
        --connect-timeout 2 --max-time 3 --max-filesize 4096 \
        --write-out '\n%{http_code}\n' -- "$REGION_URL" 2>/dev/null |
        LC_ALL=C awk '
            { sub(/\r$/, "") }
            /^loc=/ {
                count++
                if ($0 ~ /^loc=[A-Z][A-Z]$/) code=substr($0,5)
            }
            END { if ($0=="200" && count==1 && code!="XX") print code }
        ') || region=""
    case "$region" in
        CN) report '1;34' '下载出口为中国大陆（CN），优先使用本机代理。'; return 0 ;;
        '') report '1;33' '未能确定下载出口地区，沿用原连接，不测试或切换到本机代理。' ;;
        *)  report '1;34' "下载出口为 $region，沿用原连接，不测试或切换到本机代理。" ;;
    esac
    return 1
}

# 唯一的浅克隆先在目标同一卷检出，校验通过后直接改名。失败不动用户原目录。
download_git_source() {
    local project_root="$stage/checkout" actual
    local git_proxy="$download_proxy" git_route=current git_speed_configured=0
    local -a git_limits=()
    git init --quiet --template= "$project_root" || die 'Git 仓库初始化失败。'
    git -C "$project_root" remote add origin "$repository" || die '设置官方来源失败。'
    revision="$ref"
    select_git_network
    git_transfer 'Git 主仓' fetch --progress --depth=1 --no-tags origin "$ref"
    actual=$(git -C "$project_root" rev-parse --verify 'FETCH_HEAD^{commit}') || die '未取得有效提交。'
    [[ "$actual" =~ ^[0-9a-f]{40}$ && ( "$ref" == HEAD || "$actual" == "$ref" ) ]] ||
        die '下载的提交与选择的版本不符。'
    revision="$actual"
    git -C "$project_root" checkout --quiet --detach "$revision" || die 'Git 检出失败，请检查磁盘空间。'
    if [[ -n "$git_proxy" ]]; then source_route="$git_route"; else source_route=disabled; fi
    report '1;34' "已检出 $revision"
}

# 替换未完成时，优先将旧版本放回原路径。
restore_previous() {
    local previous="$recovery_dir/${dest:t}"
    if [[ -e "$previous" || -L "$previous" ]]; then
        if [[ ! -e "$dest" && ! -L "$dest" ]] && mv -n "$previous" "$parent/" &&
           [[ ! -e "$previous" && ! -L "$previous" ]]; then
            report '1;33' "已恢复旧目录 $dest"
        else
            report '1;33' "未覆盖其他文件，旧目录保留在 $previous"
        fi
    fi
    rmdir "$recovery_dir" 2>/dev/null || :
}

finish_replacement() {
    local previous="$recovery_dir/${dest:t}" REPLY
    if [[ "$OSTYPE" == darwin* && -x /usr/bin/trash ]] &&
       directory_id "$previous" && [[ "$REPLY" == "$approved_dir_id" ]] &&
       /usr/bin/trash "$previous" 2>>"$log_file" && [[ ! -e "$previous" ]]; then
        report '1;32' '原目录已移到废纸篓。'
        rmdir "$recovery_dir" 2>/dev/null || :
    else
        report '1;33' "旧目录保留在 $previous"
    fi
    recovery_dir=""
}

# 检查核心源码，按目标文件名移入父目录，防止并发目标被当作另一层目录。
publish_source() {
    local file root="$stage/checkout" pending="$stage/ready/${dest:t}" REPLY
    for file in "${ENTRY_POINTS[@]}"; do
        [[ -s "$root/$file" && -f "$root/$file" && ! -L "$root/$file" ]] ||
            die "缺少源码入口 $file，原目录未替换。请核对官方仓库结构。"
    done
    mv "$root" "$pending" || die '无法准备源码目录。'
    check_destination
    if [[ -n "$approved_dir_id" ]]; then
        recovery_dir=$(mktemp -d "$parent/$repo-backup.XXXXXXXX") || die '无法建立旧版备份目录。'
        report '1;34' "正在替换源码，旧版暂存于 $recovery_dir/${dest:t}"
        mv -n "$dest" "$recovery_dir/" || die '无法暂存旧目录，已停止替换。'
        directory_id "$recovery_dir/${dest:t}" && [[ "$REPLY" == "$approved_dir_id" ]] ||
            die '旧目录身份发生变化，已停止替换。'
    fi
    mv -n "$pending" "$parent/" || die "不能将源码移入 $dest"
    [[ ! -e "$pending" && -d "$dest" && ! -L "$dest" ]] || die "目标已被占用，未覆盖 $dest"
    if [[ -n "$recovery_dir" ]]; then finish_replacement; fi
    if rmdir "$stage/ready" "$stage"; then stage=""; fi
    report '1;32' "✔ 源码已保存到 $dest"
    report '1;32' "阅读入口  $dest/$ENTRY_POINTS[1]"

}

# 只调用解释器自带的命令行工具，不安装软件，也不导入当前目录中的同名模块。
check_python_environment() {
    local version=""
    report '1;34' 'Python 环境体检 · 检查解释器和标准库'
    python_bin=$(whence -p python3) || die '找不到 python3。请检查 PATH，只下载源码无需 Python。'
    [[ "$python_bin" == /* ]] || python_bin="$PWD/$python_bin"
    [[ -f "$python_bin" && -x "$python_bin" ]] || die "Python 解释器不可执行，请检查 $python_bin"
    report '0;32' "解释器 $python_bin"
    version=$("$python_bin" -I -B --version 2>&1) || die 'python3 无法启动，请检查解释器或虚拟环境。'
    [[ "$version" =~ ^Python[[:space:]]3\.[0-9]+ ]] || die '未识别到 Python 3，请检查 PATH 中的 python3。'
    report '0;32' "版本 $version"
    printf '%s\n' '{"ok":true}' | "$python_bin" -I -B -m json.tool >/dev/null 2>&1 ||
        die 'Python 标准库 json.tool 无法解析测试数据，请检查当前解释器。'
    "$python_bin" -I -B -m zipfile --help >/dev/null 2>&1 ||
        die 'Python 标准库 zipfile 无法加载，请检查当前解释器。'
    "$python_bin" -I -B -c 'import ast, runpy, sys; assert hasattr(sys, "addaudithook")' ||
        die '需要支持审计钩子的 Python 3.8 或更高版本，无法安全启动工程生成。'
    report '1;32' '✔ Python 3 基础体检通过，标准库和 Xcode 保护所需功能可用。'
}

# 只在官方 Python 工具的当前进程内过滤窗口操作。上游会重建 PATH，不能靠同名 Shell 命令拦截。
run_make_preserving_xcode() (
    cd "$project_root" || return 1
    "$python_bin" -I -B - build-system/Make/Make.py "$@" <<'PYTHON'
import ast
import os
import runpy
import sys

sys.argv.pop(0)
entry = os.path.abspath(sys.argv[0])
with open(entry, "rb") as source:
    tree = ast.parse(source.read(), filename=entry)

# 确认两个副作用仍由同一个上游入口分发。布局改变时不回退到裸跑 Make.py。
generators = [n for n in tree.body if isinstance(n, ast.FunctionDef) and n.name == "generate_project"]
imports_dispatcher = any(
    isinstance(n, ast.ImportFrom) and n.module == "BuildEnvironment"
    and any(a.name == "call_executable" and not a.asname for a in n.names)
    for n in tree.body
)
if len(generators) != 1 or not imports_dispatcher:
    sys.exit("未识别官方工程生成入口。为保留 Xcode，已停止。")

calls = [n for n in ast.walk(generators[0]) if isinstance(n, ast.Call)
         and isinstance(n.func, ast.Name) and n.func.id == "call_executable"]
expected = [
    "call_executable(['killall', 'Xcode'], check_result=False)",
    "call_executable(['open', xcodeproj_path])",
]
if [ast.dump(n) for n in calls] != [ast.dump(ast.parse(s, mode="eval").body) for s in expected]:
    sys.exit("上游已更改 Xcode 窗口操作。为保留当前窗口，未启动工程生成。")

# 若入口意外绕过分发函数，阻止直接执行这两个程序。
def check_launch(event, args):
    if event in ("subprocess.Popen", "os.posix_spawn", "os.exec") and args[0]:
        if os.path.basename(os.fsdecode(args[0])) in ("killall", "open"):
            sys.exit("检测到未预期的窗口操作，已停止工程生成。")

sys.addaudithook(check_launch)
sys.path.insert(0, os.path.dirname(entry))
import BuildEnvironment

original_call = BuildEnvironment.call_executable

def project_call(arguments, *args, **kwargs):
    if arguments == ["killall", "Xcode"]:
        print("保留当前 Xcode 和所有窗口。", flush=True)
        return
    if arguments == ["open", "Telegram/Telegram.xcodeproj"]:
        print("已跳过自动打开工程。", flush=True)
        return
    return original_call(arguments, *args, **kwargs)

BuildEnvironment.call_executable = project_call
runpy.run_path(entry, run_name="__main__")
PYTHON
)

# 在核对过提交的工作树中验证官方入口及其导入，--help 在解析参数时退出。
check_generator_environment() {
    local help_text=""
    report '1;34' 'Python 环境体检 · 检查官方 Make.py 所需模块和生成参数'
    help_text=$(run_make_preserving_xcode generateProject --help) ||
        die '官方入口加载失败，请按上方报错检查 Python 和源码版本。未开始生成工程。'
    [[ "$help_text" == *--configurationPath* && "$help_text" == *--xcodeManagedCodesigning* ]] ||
        die '上游 generateProject 参数已变化，请对照该提交的 README。未开始生成工程。'
    report '1;32' '✔ 官方入口及参数检查通过。'
}

# 只读探测，无法识别开发工具时不能把缺失当作版本差异。
read_xcode_versions() {
    installed=""
    required=$(plutil -extract xcode raw -o - "$dest/versions.json" 2>/dev/null) || required=""
    developer=$(xcode-select -p 2>/dev/null) || developer=""
    if [[ -n "$developer" ]]; then
        installed=$(plutil -extract CFBundleShortVersionString raw -o - "$developer/../Info.plist" 2>/dev/null) || installed=""
    fi
}

# 只在实际选中的仓库继续，不能在缺少 .git 时误把上级 JobsDocs 当成源码仓库。
is_client_checkout() {
    local root="$1"
    [[ -d "$root/.git" && ! -L "$root" && ! -L "$root/.git" &&
       "$(git -C "$root" config --local --get remote.origin.url)" == "$repository" ]]
}

read_existing_revision() {
    local file
    REPLY="没有找到 $title_name 的官方 Git 源码。旧 ZIP 请先备份本地修改，再选下载并确认原位置替换。"
    is_client_checkout "$dest" || return 1
    for file in "${ENTRY_POINTS[@]}"; do
        [[ -f "$dest/$file" && -s "$dest/$file" && ! -L "$dest/$file" ]] || return 1
    done
    revision=$(git -C "$dest" rev-parse --verify HEAD 2>/dev/null) || return 1
    [[ "$revision" =~ ^[0-9a-f]{40}$ ]] || return 1
    if (( ! menu_mode && ! reuse_source )) && [[ "$ref" != HEAD && "$revision" != "$ref" ]]; then
        REPLY='此目录与报告的固定版本不符。若要沿用该目录的本地版本，请加 --latest。'
        return 1
    fi
    return 0
}

project_exists() {
    local project="$1/Telegram/Telegram.xcodeproj"
    [[ -e "$project" || -L "$project" || -L "$1/Telegram" ]]
}

# 主仓第一次 fetch 时还没有 HEAD。发布后每次执行子模块或上游命令前重核提交。
check_project_source() {
    is_client_checkout "$project_root" || die '仓库来源已变化，请检查选择的目录。'
    if [[ "$project_root" == "$dest" ]]; then
        [[ "$(git -C "$project_root" rev-parse --verify HEAD)" == "$revision" ]] ||
            die '确认后仓库提交已变化，请重新选择本地源码。'
    fi
}

# 已有工程只交给 Xcode 打开，不执行上游工具，也不要求工作树没有本地修改。
offer_existing_project() {
    local project="$project_root/Telegram/Telegram.xcodeproj" rc
    report '1;34' "已找到工程 $project"
    report '0;32' '保留当前窗口。核对本地提交后直接打开，不重新下载、生成或编译。'
    while true; do
        read_input '是否用 Xcode 打开已有工程？[Y/n] 回车打开，输入 n 跳过。' "$(( menu_mode && (project_only || reuse_source) ))" || return 10
        case "${(L)response}" in
            ''|y|yes|是) break ;;
            n|no|否) report '0;32' '已跳过打开，原工程保持不变。'; return 0 ;;
            *) report '1;33' '请输入 y 或 n，也可以直接回车。' ;;
        esac
    done
    if [[ -z "$log_file" ]]; then initialize_runtime; fi
    [[ ! -L "$project_root/Telegram" && -d "$project" && ! -L "$project" &&
       -f "$project/project.pbxproj" && -r "$project/project.pbxproj" &&
       -s "$project/project.pbxproj" && ! -L "$project/project.pbxproj" ]] ||
        die "工程不完整、不可读或路径含符号链接，未打开或覆盖。$project"
    check_project_source
    open -a Xcode "$project" || {
        rc=$?
        die "无法用 Xcode 打开工程，原工程已保留。$project" "$rc"
    }
    report '1;32' "✔ 已交给 Xcode 打开 $project"
    return 0
}

# 只查系统回环代理。单独准备入口时没有主仓的网络选择结果，待用户确认后再查出口。
offer_git_network() {
    local download_proxy=""
    [[ "$network_mode" != current && "$source_route" != disabled ]] || return 0
    if [[ -z "$network_mode" ]] && (( automatic )); then return 0; fi
    detect_download_proxy github.com || return 0
    git_proxy="$download_proxy"
    if [[ -z "$source_route" ]]; then
        report '1;33' '自动模式会向 Cloudflare 查询出口地区（最多 3 秒），对方可见出口 IP。只有确认中国大陆出口才允许本机代理。'
    fi
    report '1;33' '仅本次 GitHub 主仓和子模块可用本机代理，代理可见目标并消耗流量。保留显式配置，不改系统或 Git 设置，进程结束即失效。'
    report '0;32' '输入 d 再回车也表示确认本次操作，但 Git 只用原连接，不新增地区查询。'
}

# 工作树准备好后再检查本地设置。即使显式代理为空，也不能用自动选择覆盖它。
select_git_network() {
    local keys
    keys=$(git -C "$project_root" config --name-only --list) || die '无法检查 Git 的网络配置。'
    if print -r -- "$keys" | grep -Ei '^(http(\..*)?|remote\..*)\.proxy$' >/dev/null; then
        git_proxy=""
        report '0;32' '沿用已有 Git 代理设置，不额外选择代理。'
    fi
    if [[ -n "$git_proxy" && -z "$source_route" ]] && ! mainland_download_exit; then
        git_proxy=""
    fi
    if [[ -n "$git_proxy" && "$source_route" != current ]]; then git_route=system; fi
    if print -r -- "$keys" | grep -Ei '^http(\..*)?\.lowspeed(limit|time)$' >/dev/null; then
        git_speed_configured=1
    fi
    if ! print -r -- "$keys" | grep -Ei '^http(\..*)?\.version$' >/dev/null; then
        git_limits+=(-c http.version=HTTP/1.1)
    fi
}

# 仅重试可重复的获取步骤。Git 自己显示进度，日志只写分类和退出码，不保存原始诊断和代理地址。
git_transfer() {
    local label="$1" attempt=1 delay=2 rc line failure fatal route_name free_kib
    local -a flags
    shift
    while true; do
        check_project_source
        [[ -w "$project_root/.git" ]] || die '工程 Git 目录不可写，无法继续。'
        free_kib=$(df -Pk "$project_root" | awk 'NR==2 {print $4}') || die '无法检查工程所在磁盘。'
        [[ "$free_kib" == <1-> ]] || die '工程所在磁盘空间不足或无法读取。'
        flags=("${git_limits[@]}")
        route_name=原连接
        if [[ "$git_route" == system ]]; then
            flags+=(-c "http.https://github.com/.proxy=$git_proxy")
            route_name=本机代理
        fi
        if (( ! git_speed_configured )); then
            # 原连接持续过慢时给代理一次机会。两边都试过后只检测停滞，允许慢网把大包收完。
            if [[ -n "$git_proxy" && "$git_route" == current ]] && (( attempt <= 2 )); then
                flags+=(-c http.lowSpeedLimit=32768 -c http.lowSpeedTime=60)
            else
                flags+=(-c http.lowSpeedLimit=1 -c http.lowSpeedTime=90)
            fi
        fi
        report '1;34' "$label · $route_name · 第 $attempt 次 · ${revision:0:12}"
        failure=""; fatal=""
        # zsh 在当前 Shell 执行管道末端。逐行分类时也兼容 Git 用回车刷新的进度行。
        LC_ALL=C git -C "$project_root" -c credential.helper= "${flags[@]}" "$@" 2>&1 |
            tee /dev/stderr | LC_ALL=C tr '\r' '\n' |
            while IFS= read -r line; do
                case "${(L)line}" in
                    *'no space left'*|*'disk quota'*|*'read-only file system'*|*'permission denied'*|*'unable to write'*|*'cannot lock ref'*)
                        fatal='磁盘、权限或写入错误' ;;
                    *'authentication failed'*|*'could not read username'*|*'repository not found'*|\
                    *'not our ref'*|*'unadvertised object'*|*"couldn't find remote ref"*|*'certificate problem'*|\
                    *'error: 40'[1347]*|*'http 40'[1347]*)
                        fatal='来源、版本、认证或证书错误' ;;
                    *'curl 18'*) failure='断流（curl 18）' ;;
                    *'early eof'*|*'unexpected disconnect'*|*'transfer closed'*|*'partial file'*) failure=${failure:-断流} ;;
                    *'timed out'*|*'timeout'*|*'operation too slow'*|*'curl 28 '*) failure=超时 ;;
                    *'could not resolve'*|*'unable to access'*'connect'*|*'failed to connect'*|*'connection reset'*|\
                    *'connection refused'*|*'network is unreachable'*|*'broken pipe'*|*'remote end hung up'*|\
                    *'empty reply'*|*'curl '[567]' '*|*'curl '5[256]' '*|*'curl 92 '*|*'http/2 stream'*) failure=连接中断 ;;
                    *'error: 408'*|*'error: 429'*|*'error: 5'[0-9][0-9]*|*'http 5'[0-9][0-9]*|*'http 429'*) failure=服务暂不可用 ;;
                esac
            done
        rc=${pipestatus[1]}
        if (( rc == 0 )); then
            report '1;32' "✔ ${label}获取成功（退出码 0）。"
            return 0
        fi
        case "$rc" in
            129|130|143) die "已中止$label，保留已获取的数据。" "$rc" ;;
        esac
        if [[ -n "$fatal" || -z "$failure" ]]; then
            die "${label}失败（${fatal:-请查看上方 Git 报错}，退出码 $rc）。已有目录保持原样。" "$rc"
        fi
        if [[ -n "$git_proxy" ]]; then
            if [[ "$git_route" == system ]]; then git_route=current; else git_route=system; fi
            failure+='，下次切换连接'
        fi
        report '1;33' "$label$failure（退出码 $rc）。$delay 秒后重试，Ctrl+C 停止。"
        sleep "$delay" || die '已中止等待。' 130
        (( attempt++ ))
        (( delay = delay < 15 ? delay * 2 : 30 ))
    done
}

# 仅在明确刷新时使用。留存自定义工程设置和原来的签名配置，避免从仓库跟踪的位置读写凭据。
backup_generated_project() {
    local item dest_backup base="$HOME/Library/Application Support/JobsDocs/Telegram-iOS"
    [[ "$HOME" == /* && -d "$HOME" ]] || die '用户主目录不可用。'
    local -a generated=(Telegram/Telegram.xcodeproj xcodeproj.bazelrc build-input/configuration-repository)
    for item in Telegram build-input build-input/configuration-repository build-input/configuration-repository-workdir \
                build-input/configuration-repository/{BUILD,MODULE.bazel,WORKSPACE,variables.bzl,provisioning} \
                Telegram/Telegram.xcodeproj Telegram/Telegram.xcodeproj/project.pbxproj xcodeproj.bazelrc; do
        [[ ! -L "$project_root/$item" ]] || die "生成路径是符号链接，已停止。$item"
    done
    if project_exists "$project_root"; then
        [[ -s "$project_root/Telegram/Telegram.xcodeproj/project.pbxproj" ]] || die '原工程不完整，请先检查。'
    fi
    git -C "$project_root" check-ignore -q -- build-input/configuration-repository/variables.bzl ||
        die '构建配置未被 Git 忽略，请先保护本地配置。'
    for item in "$HOME/Library" "$HOME/Library/Application Support" "$base:h" "$base"; do
        [[ ! -L "$item" ]] || die '备份路径是符号链接。'
    done
    item="$base"
    while [[ "$item" != / ]]; do
        [[ ! -e "$item/.git" && ! -L "$item/.git" ]] || die '备份目录在 Git 工作树中。'
        item="${item:h}"
    done
    mkdir -p "$base" && [[ -O "$base" ]] || die '无法准备私有备份目录。'
    dest_backup=$(mktemp -d "$base/backup.XXXXXXXX") || die '无法创建备份。'
    chmod -N "$dest_backup" && chmod 700 "$dest_backup" || die '无法保护备份目录。'
    report '1;34' "本次生成前的备份 $dest_backup"
    for item in "$generated[@]"; do
        [[ -e "$project_root/$item" ]] || continue
        mkdir -p "$dest_backup/${item:h}" &&
            ditto "$project_root/$item" "$dest_backup/$item" || die '备份失败，尚未调用工程生成器。'
    done
}

# 在真正执行上游代码或打开已有工程之前单独确认。--yes 从不代表接受第二步。
offer_project() {
    local required="" installed="" developer="" tool REPLY
    local git_proxy="" git_route=current git_speed_configured=0
    local -a git_limits=()
    local mismatch=0 prompt='是否生成官方 Xcode 工程？[Y/n] 回车执行，输入 n 跳过。'
    if (( skip_project )); then return 0; fi
    if [[ "$OSTYPE" != darwin* ]] || (( ! interactive_session )); then
        if (( project_only )); then die '生成工程需要 macOS 交互终端，不能从管道代答。' 2; fi
        report '0;32' '已保留源码。可在 Mac 交互终端通过 --generate-project 准备工程。'
        return 0
    fi
    if (( project_only || reuse_source )); then
        if ! read_existing_revision; then
            (( menu_mode )) || die "$REPLY" 2
            report '1;33' "$REPLY"
            warning="$REPLY"$'\n'
            return 10
        fi
    fi
    [[ "$revision" =~ ^[0-9a-f]{40}$ ]] || die '无效的提交号。'
    project_root="$dest"
    check_project_source
    if [[ "$client" != ios ]]; then
        offer_client_entry
        return $?
    fi
    if (( ! refresh_project )) && project_exists "$project_root"; then
        offer_existing_project
        return $?
    fi
    read_xcode_versions
    report '1;34' '可选操作 · 运行官方 Make.py generateProject'
    report '32;4' "$repository"
    report '0;32' "在当前源码中补齐子模块，沿用提交 $revision。"
    report '0;32' "工程 $project_root/Telegram/Telegram.xcodeproj"
    report '0;32' "依赖 Git、Python 3、完整 Xcode。上游还会获取 Bazel 和构建依赖，可能耗费数 GB。"
    report '0;32' '确认后先体检 Python 3，再检查官方工具。不自动安装或切换 Python。'
    report '0;32' "缓存 $HOME/telegram-bazel-cache。完成后显示工程路径，不会自动打开工程或运行 App。"
    if [[ -n "$config" ]]; then
        report '1;33' '使用你指定的开发配置。上游会将配置值写进构建目录，请勿分享此目录。'
        if (( refresh_project )); then
            report '1;33' '本次将备份已有主工程、xcodeproj.bazelrc 和本地构建配置，然后原地生成。原签名配置也会切换。'
            report '1;33' '请先保存并关闭此目录的 Telegram 工程窗口，其他 Xcode 窗口可保持打开。'
        fi
    else
        report '0;32' '默认使用本地占位配置，仅供工程研读，不含真实 API 和签名身份。'
    fi
    report '0;32' "Xcode 要求 ${required:-未知}，本机 ${installed:-未检测到}。"
    if [[ -n "$installed" && -n "$required" && "$installed" != "$required" ]]; then
        mismatch=1
        report '1;33' "版本不一致。继续将使用本机 Xcode $installed，本次添加 --overrideXcodeVersion。"
        report '1;33' '这只跳过版本检查，不安装或切换 Xcode。SDK 和编译器差异可能导致工程生成、编译或运行失败。'
        prompt="是否生成官方 Xcode 工程？[Y/n] 回车接受上述风险，用 Xcode $installed 继续，输入 n 跳过。"
    elif (( override_version )); then
        report '1;33' '已指定 --overrideXcodeVersion，仅本次放宽版本检查。'
    fi
    report '1;32' '可以保持 Xcode 打开。脚本会跳过关闭和自动打开工程的操作，原有窗口不受影响。'
    report '0;32' '如果上游窗口操作发生变化，脚本会停止生成，保留源码和当前窗口。'
    report '0;32' 'Git 断流会自动重试当前步骤。Ctrl+C 可停止，下次选原目录继续。'
    offer_git_network
    while true; do
        read_input "$prompt" "$(( menu_mode && (project_only || reuse_source) ))" || return 10
        case "${(L)response}" in
            ''|y|yes|是) break ;;
            d) if [[ -n "$git_proxy" ]]; then git_proxy=""; break; fi ;;
            n|no|否)
                report '0;32' '已跳过工程生成，保留源码。'
                # 配置向导必须区分跳过和成功，不能直接运行之前的占位版本。
                if (( refresh_project )); then return 3; fi
                return 0 ;;
            *) report '1;33' '请输入 y 或 n，也可以直接回车。' ;;
        esac
    done
    if [[ -z "$log_file" ]]; then initialize_runtime; fi
    if (( mismatch )); then
        override_version=1
        report '1;33' "已确认使用 Xcode $installed 尝试生成（要求 $required），仅本次传入 --overrideXcodeVersion。"
    fi
    check_python_environment
    for tool in git plutil xcode-select; do
        command -v "$tool" >/dev/null || die "生成工程需要 ${tool}，源码已保留。"
    done
    [[ -n "$installed" && -n "$required" && -d "$developer/Platforms/iPhoneOS.platform" ]] ||
        die '请确认 xcode-select 选中完整 Xcode，并检查 versions.json。'
    if [[ -n "$config" ]]; then
        [[ -f "$config" && -r "$config" ]] || die '指定的开发配置不可读。'
        "$python_bin" -I -B -m json.tool "$config" >/dev/null 2>&1 || die '无法解析开发配置，请检查 JSON 格式。'
    fi
    report '1;34' '生成工程时保留正在运行的 Xcode，不自动打开新工程。'
    prepare_project_tree
    if (( refresh_project )); then backup_generated_project; fi
    run_official_generator
}

# 只拉取 Git 已登记的依赖，拒绝在用户变更过构建文件后直接运行上游工具。
prepare_project_tree() {
    local actual
    check_project_source
    git -C "$project_root" diff --quiet --ignore-submodules=all HEAD -- ||
        die '有已跟踪文件改动，已保留现场。请先检查 git status，再准备工程。'
    if [[ "$client" == ios ]]; then
        if (( ! refresh_project )) && project_exists "$project_root"; then
            die '确认后已出现工程，未覆盖。请重新选择打开。'
        fi
        check_generator_environment
    fi
    [[ -s "$project_root/.gitmodules" ]] || return 0
    select_git_network
    git_transfer 'Git 子模块' submodule update --init --recursive --progress --depth=1 --jobs=4
    actual=$(git -C "$project_root" submodule status --recursive) || die '读取子模块状态失败。'
    if grep -q '^[+U-]' <<< "$actual"; then die '子模块版本未就绪。'; fi
}

# 非 iOS 仓库直接使用随源码提供的工程。打开 IDE 前允许只阅读、不联网补依赖。
offer_client_entry() {
    local target="$project_root" app="$ide" prompt
    if [[ "$launch_path" != . ]]; then target="$project_root/$launch_path"; fi
    if [[ "$client" == desktop && -s "$project_root/out/Telegram.xcodeproj/project.pbxproj" ]]; then
        app=Xcode; target="$project_root/out/Telegram.xcodeproj"
    fi
    report '1;34' "$title_name · $app 入口  $target"
    report '0;32' "可先读 $project_root/$ENTRY_POINTS[1]"
    case "$client" in
        android|android-x) report '0;32' 'Android Studio 导入根目录。同步 Gradle 时可能下载依赖并执行项目脚本。' ;;
        desktop|tdlib) report '0;32' '用 CMake 工程阅读代码。IDE 可能自动配置依赖，本脚本不编译或写入 API 密钥。' ;;
        macos) report '0;32' '使用仓库自带的 Xcode 工作区，构建前请按上游 README 检查工具链。' ;;
        web-*) report '0;32' '直接阅读 src 和 package.json，不安装 npm 包或启动服务。' ;;
    esac
    local back=$(( menu_mode && (project_only || reuse_source) ))
    if [[ -s "$project_root/.gitmodules" ]]; then
        report '1;33' '当前仓库声明了子模块。补齐依赖会访问上游仓库并额外占用空间。'
        offer_git_network
        while true; do
            read_input '是否在原目录补齐 Git 子模块？[Y/n] 输入 n 直接进入打开选项。' "$back" || return 10
            case "${(L)response}" in
                n|no|否) break ;;
                d) [[ -n "$git_proxy" ]] || continue; git_proxy="" ;;
                ''|y|yes|是) ;;
                *) continue ;;
            esac
            [[ -n "$log_file" ]] || initialize_runtime
            prepare_project_tree
            back=0
            break
        done
    fi
    prompt="是否用 $app 打开？[Y/n] 未安装时尝试 VS Code 或在访达定位。"
    while true; do
        read_input "$prompt" "$back" || return 10
        case "${(L)response}" in
            ''|y|yes|是) break ;;
            n|no|否) report '0;32' '已保留源码，跳过打开。'; return 0 ;;
        esac
    done
    [[ -n "$log_file" ]] || initialize_runtime
    check_project_source
    [[ "${target:A}/" == "${project_root:A}/"* && ! -L "$target" ]] || die '入口路径指向仓库外，未打开。'
    if open -a "$app" "$target" 2>/dev/null; then
        report '1;32' "✔ 已交给 $app 打开。"
    elif [[ "$app" != 'Visual Studio Code' ]] && open -a 'Visual Studio Code' "$project_root" 2>/dev/null; then
        report '1;32' '已使用 VS Code 打开源码根目录。'
    else
        open -R "$project_root/$ENTRY_POINTS[1]" || die "无法打开访达。请手动查看 $project_root"
        report '0;32' '已在访达定位阅读入口。'
    fi
}

# 未指定 JSON 时使用研读模板，有私有配置时只把文件路径传给生成器。
run_official_generator() {
    local -a generator_args=()
    if (( override_version )); then generator_args+=(--overrideXcodeVersion); fi
    generator_args+=(--cacheDir="$HOME/telegram-bazel-cache" generateProject)
    if [[ -z "$config" ]]; then
        config=$(mktemp "${TMPDIR:-/tmp}/telegram-study.XXXXXXXX") || die '无法创建本地研读配置。'
        study_config="$config"
        cat > "$config" <<'STUDY_JSON' || die '写入研读配置失败。'
{
    "bundle_id": "org.example.telegramreader",
    "api_id": "0",
    "api_hash": "00000000000000000000000000000000",
    "team_id": "0000000000",
    "is_internal_build": "true",
    "is_appstore_build": "false",
    "appstore_id": "0",
    "app_specific_url_scheme": "tgstudy",
    "premium_iap_product_id": "",
    "enable_siri": false,
    "enable_icloud": false
}
STUDY_JSON
    fi
    report '1;34' "运行官方 python3 build-system/Make/Make.py ${generator_args[*]} --xcodeManagedCodesigning"
    if [[ -z "$study_config" ]]; then
        # 上游构建失败可能直接输出含有凭据的编译参数。
        run_make_preserving_xcode "${generator_args[@]}" --configurationPath="$config" --xcodeManagedCodesigning >/dev/null 2>&1 ||
            die '官方 generateProject 未成功。已隐藏含配置的工具输出。请核对网络、工具链与备份后重试。'
    else
        run_make_preserving_xcode "${generator_args[@]}" --configurationPath="$config" --xcodeManagedCodesigning ||
            die '官方 generateProject 未成功。请查看终端中首个错误。源码已保留，可在原目录重试。'
    fi
    [[ -s "$project_root/Telegram/Telegram.xcodeproj/project.pbxproj" ]] ||
        die '上游命令结束，但没有找到非空 project.pbxproj。'
    report '1;32' "✔ 已生成 $project_root/Telegram/Telegram.xcodeproj"
    report '0;32' '需要查看时，再用 Xcode 打开上面的工程文件。'
}

# 双击与命令行共用下载流程，工程生成单独确认。
main() {
    setopt NO_NOMATCH PIPE_FAIL
    export GIT_TERMINAL_PROMPT=0 GIT_ALLOW_PROTOCOL=https
    unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ASKPASS CDPATH
    if [[ -t 0 && -t 2 && "${IS_SOURCETREE_RUNTIME:-0}" != 1 ]]; then
        interactive_session=1
        if [[ -n "${TERM:-}" && "$TERM" != dumb && -z "${NO_COLOR+x}" && "${PLAIN_OUTPUT:-0}" != 1 ]]; then
            colors=1
        fi
        enable_input
    fi
    if (( $# == 0 )); then
        (( interactive_session )) || die '菜单需要交互终端。请用 --help 查看命令行参数，自动下载请明确传 --yes。' 2
        menu_mode=1
        interactive_menu
    else
        parse_cli "$@"
    fi
    if (( project_only || reuse_source )); then offer_project; return; fi
    initialize_runtime # 确认后建立日志与退出清理。
    prepare_download # 检查工具和目标并建立私有暂存区。
    download_git_source # 只获取一份官方 Git 主仓。
    publish_source # 核验关键源码后才移入目标。
    offer_project # 用户另外确认后才执行上游代码。
}

main "$@"
