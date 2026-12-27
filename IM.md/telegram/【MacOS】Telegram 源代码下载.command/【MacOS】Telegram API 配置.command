#!/bin/zsh -f
# shell: zsh
# 用途：在浏览器里申请 Telegram 应用身份，在本机制作私有的 iOS 模拟器配置。
# 可独立配置信息。重新生成时复用同目录下载器的工具链体检和 Xcode 窗口保护。
unsetopt XTRACE VERBOSE ALLEXPORT
SCRIPT_DIR="${0:A:h}"
DOWNLOADER="$SCRIPT_DIR/【MacOS】Telegram 源代码下载.command"
PORTAL='https://my.telegram.org/'
STUDY_REVISION='4334a025cfdfcbf10ed5d98d5f07914797e7c19f'
PROFILE_ROOT="$HOME/Library/Application Support/JobsDocs/Telegram-iOS"
profile="" source_dir="" term_state="" staging="" run_dir=""

say() {
    local color=32
    if [[ -t 2 && "${TERM:-}" != dumb && -z ${NO_COLOR+x} && "${PLAIN_OUTPUT:-0}" != 1 && "${IS_SOURCETREE_RUNTIME:-0}" != 1 ]]; then
        case "$1" in
            ✖*|*回车*|*取消*) color='1;31' ;;
            ✔*|/*) color='1;34' ;;
            *凭据*|*签名*) color='1;33' ;;
        esac
        printf '\033[%sm%s\033[0m\n' "$color" "$1" >&2
    else
        print -ru2 -- "$1"
    fi
}
stop() { say "✖ $1"; exit "${2:-1}"; }
cancel() { say '已取消，已保存的配置予以保留。'; exit 130; }

restore_terminal() {
    if [[ -n "$term_state" ]]; then
        stty "$term_state" < /dev/tty 2>/dev/null || return 1
        term_state=""
    fi
}

TRAPEXIT() {
    local result=$?
    restore_terminal
    if [[ -n "$staging" && -f "$staging" ]]; then
        rm -f -- "$staging"
    fi
    return "$result"
}

# 凭据不经过行编辑器、命令行选项、环境变量或脚本日志。
ask() {
    say "$1"
    REPLY=""
    IFS= read -r REPLY || cancel
    [[ "$REPLY" != *$'\e'* ]] || cancel
}

confirm() {
    while true; do
        ask "$1 [Y/n] 回车继续，n 跳过。"
        case "${(L)REPLY}" in
            ''|y|yes|是) return 0 ;;
            n|no|否) return 1 ;;
            *) say '请按回车或输入 n。' ;;
        esac
    done
}

# 兼容 Finder 拖入的空格转义。只解引用，不执行路径中的表达式。
input_path() {
    local value="${1% }"
    if [[ ! -e "$value" ]]; then value="${(Q)value}"; fi
    if [[ "$value" == '~/'* ]]; then value="$HOME/${value#\~/}"; fi
    [[ "$value" == /* ]] || value="$PWD/$value"
    [[ "$value" != *[[:cntrl:]]* ]] || stop '路径含控制字符。'
    REPLY="$value"
}

valid_id() {
    [[ "$1" =~ ^[1-9][0-9]{0,9}$ ]] && (( $1 <= 2147483647 ))
}
valid_hash() {
    [[ "$1" =~ ^[a-fA-F0-9]{32}$ && "$1" != 00000000000000000000000000000000 ]]
}

# 只接收开发者站的两项应用凭据。浏览器内的验证码和密码始终留在浏览器。
collect_values() {
    term_state=$(stty -g < /dev/tty) || stop '无法读取终端状态。'
    stty -echo < /dev/tty || stop '无法关闭回显，已停止。'
    say '两项输入均不显示字符。每项粘贴后按回车，空行取消。'
    while true; do
        ask '请输入 App api_id（正整数）'
        [[ -n "$REPLY" ]] || cancel
        if valid_id "$REPLY"; then app_id="$REPLY"; break; fi
        say '格式不符。请只复制 api_id 的数字，不能用研读配置的 0。'
    done
    while true; do
        ask '请输入 App api_hash（32 位十六进制）'
        [[ -n "$REPLY" ]] || cancel
        if valid_hash "$REPLY"; then app_hash="$REPLY"; break; fi
        say '格式不符。请核对长度和字符，不能使用全零占位值。'
    done
    REPLY=""
    restore_terminal || stop '无法恢复终端回显，请在新终端重试。'
}

# Windows 文件和以前的私有文件都只读取两个字段，不沿用来源文件中的签名或其他设置。
import_values() {
    local file="$1"
    [[ -f "$file" && -r "$file" && ! -L "$file" ]] || stop '请选择可读的普通 JSON 文件。'
    app_id=$(plutil -extract api_id raw -o - "$file" 2>/dev/null) &&
        app_hash=$(plutil -extract api_hash raw -o - "$file" 2>/dev/null) &&
        valid_id "$app_id" && valid_hash "$app_hash" ||
        stop '文件缺少有效的 api_id 或 api_hash，未写入配置。'
}

# 每次独立保存。配置文件包含明文，绝不放到脚本旁或 Git 工作树中。
save_profile() {
    local part
    [[ "$HOME" == /* && -d "$HOME" ]] || stop '用户主目录不可用。'
    for part in "$HOME/Library" "$HOME/Library/Application Support" "$PROFILE_ROOT:h" "$PROFILE_ROOT"; do
        [[ ! -L "$part" ]] || stop '配置路径中发现符号链接，未写入。'
    done
    mkdir -p "$PROFILE_ROOT" && [[ -O "$PROFILE_ROOT" ]] || stop '无法创建本机私有配置目录。'
    part="$PROFILE_ROOT"
    while [[ "$part" != / ]]; do
        [[ ! -e "$part/.git" && ! -L "$part/.git" ]] || stop '配置目录在 Git 工作树中，已停止。'
        part="${part:h}"
    done
    run_dir=$(mktemp -d "$PROFILE_ROOT/profile.XXXXXXXX") || stop '无法建立单独的配置目录。'
    chmod -N "$run_dir" && chmod 700 "$run_dir" || stop '无法保护私有目录。'
    staging="$run_dir/.pending"
    profile="$run_dir/configuration.json"
    builtin print -r -- "{
    \"bundle_id\": \"org.example.telegramreader\",
    \"api_id\": \"$app_id\",
    \"api_hash\": \"$app_hash\",
    \"team_id\": \"0000000000\",
    \"is_internal_build\": \"true\",
    \"is_appstore_build\": \"false\",
    \"appstore_id\": \"0\",
    \"app_specific_url_scheme\": \"tgstudy\",
    \"premium_iap_product_id\": \"\",
    \"enable_siri\": false,
    \"enable_icloud\": false
}" > "$staging" || stop '写入私有配置失败。'
    # plutil 的 -lint 只检查属性列表，JSON 用与导入相同的读取方式逐项核对。
    chmod 600 "$staging" &&
        [[ "$(plutil -extract api_id raw -o - "$staging" 2>/dev/null)" == "$app_id" &&
           "$(plutil -extract api_hash raw -o - "$staging" 2>/dev/null)" == "$app_hash" ]] &&
        mv "$staging" "$profile" || stop '本地校验或保存失败。'
    staging=""
    say "✔ 模拟器配置已保存（仅当前用户可读写）"
    say "$profile"
    say '只校验了格式，未向 Telegram 发起登录。下次可在第一步拖入此文件。'
}

configure() {
    local app_id="" app_hash=""
    if [[ -n "$1" && "$1" != [nN] ]]; then
        input_path "$1"
        import_values "$REPLY"
    else
        if [[ -z "$1" ]]; then
            open "$PORTAL" >/dev/null 2>&1 || say "浏览器未能自动打开，请手动访问 $PORTAL"
        fi
        say '在官网用自己的 Telegram 账号登录，进入 API development tools。'
        say '有应用就查看现有应用。首次使用请按页面提示创建应用，再回来填写下面两项。'
        collect_values
    fi
    save_profile
}

select_source() {
    local proposed="" folder
    for folder in "$SCRIPT_DIR/Telegram-iOS-latest" "$SCRIPT_DIR/Telegram-iOS-${STUDY_REVISION:0:12}"; do
        if [[ -d "$folder/.git" && -f "$folder/versions.json" ]]; then
            proposed="$folder"
            break
        fi
    done
    if [[ -n "$proposed" ]]; then
        say "找到源码 $proposed"
        ask '回车沿用，或拖入另一份 Telegram iOS 源码根目录。输入 n 仅保存配置。'
        [[ -n "$REPLY" ]] || REPLY="$proposed"
    else
        ask '拖入已有 Telegram iOS 源码根目录。暂时没有请按回车，仅保存配置。'
    fi
    [[ -n "$REPLY" && "$REPLY" != [nN] ]] || return 1
    input_path "$REPLY"
    [[ -d "$REPLY/.git" && -f "$REPLY/versions.json" && ! -L "$REPLY" ]] ||
        stop '请选择含 .git 和 versions.json 的源码根目录。配置已保留。'
    source_dir="${REPLY:A}"
}

# 仅比较实际写入的两个字段，避免上游跳过更新时把旧 App 当成新版本运行。
check_active_config() {
    local vars="$source_dir/build-input/configuration-repository/variables.bzl"
    local line="" wanted_id="" wanted_hash="" id_count=0 hash_count=0
    [[ -s "$vars" && ! -L "$vars" && -O "$vars" ]] || return 1
    chmod 600 "$vars" || return 1
    wanted_id=$(plutil -extract api_id raw -o - "$profile" 2>/dev/null) || return 1
    wanted_hash=$(plutil -extract api_hash raw -o - "$profile" 2>/dev/null) || return 1
    while IFS= read -r line || [[ -n "$line" ]]; do
        case "$line" in
            "telegram_api_id = \""$wanted_id"\"") (( ++id_count )) ;;
            "telegram_api_hash = \""$wanted_hash"\"") (( ++hash_count )) ;;
        esac
    done < "$vars"
    (( id_count == 1 && hash_count == 1 ))
}

refresh_project() {
    local rc=0
    say '将用新应用身份替换本地研读配置。请确认源码和同目录的下载器来自可信来源。'
    say '下游会把应用凭据写入本地构建目录和程序，也可能进入工具缓存与构建记录。请不要分享这些文件。'
    /bin/zsh -f "$DOWNLOADER" --generate-project --refresh-project \
        --configuration "$profile" --dest "$source_dir" --latest || rc=$?
    case "$rc" in
        0) check_active_config || stop '工程生成后未能核对应用身份，未继续安装。' ;;
        3) say '已保留私有配置，没有编译或安装。'; exit 0 ;;
        *) stop '工程未成功刷新，配置已保留。未继续安装。' "$rc" ;;
    esac
    say '✔ 已核对本次生成的两个构建字段，配置生效。'
}

# 只枚举 iOS 模拟器，允许自定义设备名。以 UDID 定位同名设备。
list_simulators() {
    xcrun simctl list devices available | awk '
        /^-- / { on = $2 == "iOS"; version = $3; next }
        on && /\((Booted|Shutdown)\)/ && match($0, /\([0-9A-Fa-f-]{36}\)/) {
            id = substr($0, RSTART + 1, 36)
            device = substr($0, 1, RSTART - 1)
            sub(/^ +/, "", device)
            print id "  iOS " version "  " device substr($0, RSTART + RLENGTH + 1)
        }'
}

is_available() {
    list_simulators | awk -v id="$1" '$1 == id {seen=1} END {exit !seen}'
}

select_simulator() {
    local rows selection rc tool picker=""
    for tool in "$(whence -p fzf)" /opt/homebrew/bin/fzf /usr/local/bin/fzf; do
        if [[ -f "$tool" && -x "$tool" ]]; then picker="$tool"; break; fi
    done
    unset FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE FZF_DEFAULT_COMMAND
    [[ -n "$picker" ]] && "$picker" --version >/dev/null ||
        stop '选择设备需要 fzf。也可在 Xcode 里按教程手动运行，配置已经生效。'
    while true; do
        rows=$(list_simulators) || stop '读取模拟器列表失败，请检查 Xcode 的 iOS 运行时。'
        rc=0
        if [[ -n "$rows" ]]; then rows+=$'\n'; fi
        selection=$(printf '%s\n' "${rows}刷新设备" |
            "$picker" --layout=reverse --no-multi --no-sort --expect=left \
            --header='选择专用 iOS 模拟器 · 回车选择，← 返回，Esc 取消。没有设备请先在 Xcode 创建。') || rc=$?
        case "$rc" in
            130) cancel ;;
            0) ;;
            *) stop '没有选中可用设备，请检查 fzf 或清空筛选条件。' ;;
        esac
        [[ "$selection" != left* ]] || return 1
        selection="${selection##*$'\n'}"
        [[ "$selection" != '刷新设备' ]] || continue
        udid="${selection%% *}"
        [[ "$udid" =~ ^[a-fA-F0-9-]{36}$ ]] && is_available "$udid" ||
            { say '设备列表发生变化，请重新选择。'; continue; }
        say "已选 $selection"
        confirm '编译并安装将更新此模拟器上同标识 App，重新启动它。只操作这台模拟器，是否继续？' && return 0
        return 1
    done
}

# 使用手册中核验过的 Bazel 模拟器路径，避开主工程查询真机描述文件的分支。
build_and_launch() (
    local udid="" bazel=build-input/bazel-9.2.0-darwin-arm64 bundle=org.example.telegramreader
    local app tool app_stage
    cd "$source_dir" || stop '源码目录无法访问。'
    if [[ "$(uname -m)" != arm64 || "$(git rev-parse HEAD)" != "$STUDY_REVISION" ||
          ! -x "$bazel" || -L "$bazel" || ! -s xcodeproj.bazelrc ]]; then
        say '本机或该提交未验证自动安装。请按 Telegram 专题的模拟器步骤，用生成的工程手动构建。'
        return 0
    fi
    confirm '是否继续用 Bazel 编译并运行 iOS 模拟器？首次构建可能很久。' || return 0
    for tool in xcrun unzip plutil; do
        command -v "$tool" >/dev/null || stop "找不到 $tool，请先检查开发环境。"
    done
    select_simulator || return 0
    say '正在编译 Telegram iOS 模拟器版。为保护凭据，不转存或打印底层编译参数。'
    "$bazel" --bazelrc="$PWD/xcodeproj.bazelrc" build //Telegram:Telegram -c dbg \
        --ios_multi_cpus=sim_arm64 --watchos_cpus=arm64_32 \
        --//Telegram:disableProvisioningProfiles --jobs=6 >/dev/null 2>&1 ||
        stop 'Bazel 编译失败，未安装。请核对 Xcode、Bazel 和依赖，按 #tg-cli-simulator 排查。'
    check_active_config || stop '编译期间应用配置发生变化，未安装。'
    # simctl 安装会复制应用，退出时只清理本次临时解包，保留 JSON 和备份。
    app_stage=$(mktemp -d "$run_dir/.simulator.XXXXXXXX") || stop '无法创建解包目录。'
    trap 'if [[ "$app_stage" == "$run_dir"/.simulator.???????? && -d "$app_stage" && ! -L "$app_stage" ]]; then
              /usr/bin/find "$app_stage" -depth -delete || say "临时解包未能清理，请检查 $app_stage"
          fi' EXIT
    unzip -q bazel-bin/Telegram/Telegram.ipa -d "$app_stage" >/dev/null 2>&1 ||
        stop '解包本次编译产物失败。'
    app="$app_stage/Payload/Telegram.app"
    [[ -f "$app/Telegram" && ! -L "$app" && ! -L "$app/Telegram" &&
       "$(plutil -extract CFBundleIdentifier raw -o - "$app/Info.plist" 2>/dev/null)" == "$bundle" ]] &&
        xcrun vtool -show-build "$app/Telegram" 2>/dev/null | grep IOSSIMULATOR >/dev/null ||
        stop '应用标识或模拟器平台核对失败，已停止。'
    is_available "$udid" || stop '选中的模拟器已不可用，未安装。'
    xcrun simctl bootstatus "$udid" -b >/dev/null || stop '模拟器启动失败。'
    xcrun simctl install "$udid" "$app" || stop '安装失败。请核对模拟器可用空间。'
    xcrun simctl launch --terminate-running-process "$udid" "$bundle" >/dev/null || stop '已安装，启动请求失败。'
    open -a Simulator || say '请手动打开 Simulator 查看所选设备。'
    say '✔ 已向模拟器发出启动请求。请在 App 内自行登录，脚本不会读取验证码。'
)

main() {
    if [[ "$#" == 1 && "$1" == --help ]]; then
        say '双击即可。回车打开 https://my.telegram.org/，输入 n 跳过浏览器，或拖入已有 JSON。不要通过参数提供凭据。'
        return 0
    fi
    (( $# == 0 )) || stop '只支持 --help 和无参数交互。请勿把应用凭据放入命令行。' 2
    [[ "$OSTYPE" == darwin* && -t 0 && -t 2 ]] || stop '请在 Mac 的交互终端运行，不能通过管道或日志输入凭据。' 2
    say '【MacOS】Telegram API 配置 · iOS 模拟器'
    say "回车打开 $PORTAL 已有应用凭据可输入 n 跳过浏览器。"
    say '也可直接拖入自己的私有 JSON 后回车，仅读取 api_id 和 api_hash。'
    say '只在官网完成登录。请勿在终端填写手机号、密码或验证码。'
    say '本向导不记录输入。生成工程时下载器会显示临时日志路径，构建文件和 App 中会包含应用凭据。'
    say '通过校验后在个人应用支持目录新建明文配置。生成工程和安装模拟器会另外确认。Ctrl+C 取消。'
    ask '直接回车、输入 n 或拖入配置文件。'
    setopt NO_NOMATCH PIPE_FAIL
    umask 077
    trap 'cancel' INT
    trap 'exit 129' HUP
    trap 'exit 143' TERM
    unset CDPATH GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
    command -v plutil >/dev/null || stop '缺少 macOS 的 plutil。'
    configure "$REPLY"
    if [[ ! -f "$DOWNLOADER" || -L "$DOWNLOADER" ]]; then
        say '如需生成工程，请将配套的 Mac 源代码下载脚本放在同一目录，再拖入刚保存的 JSON。'
        return 0
    fi
    select_source || return 0
    refresh_project
    build_and_launch
}

main "$@"
