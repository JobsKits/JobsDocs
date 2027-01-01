#!/bin/zsh
# 脚本自述
# 【MacOS】交易所演练.command 演示限价撮合、账本核对、充值确认和流动性池兑换。
# 双击后空回车运行内存现货演示。init 和 dex-init 分别在脚本旁的 .lab 下建立练习库。
# 仅写本机练习库和系统临时日志，不联网、不收付资产。Ctrl+C 可中止，--batch 用于自动化。
# 阅读源码时搜索 run_lab()，其中 place、settle、audit、quote、swap 对应教学步骤。
# shell: zsh

# >>> Jobs terminal style protection v1 >>>
# 临时保护当前终端配色，业务进程自行管理原有退出清理。
jobs_terminal_style_run() {
    # 无法可靠保存原色时，沿用脚本已有的纯文本约定。
    jobs_terminal_style_plain() {
        PLAIN_OUTPUT=1
        NO_COLOR=1
        FORCE_COLOR=0
        CLICOLOR=0
        ANSI_COLORS_DISABLED=1
        npm_config_color=false
        export PLAIN_OUTPUT NO_COLOR FORCE_COLOR CLICOLOR ANSI_COLORS_DISABLED npm_config_color
        if "$@"; then
            jobs_style_exit_status=0
        else
            jobs_style_exit_status=$?
        fi
        exit "$jobs_style_exit_status"
    }
    if [ ! -t 0 ] || [ ! -t 1 ] || [ -z "${TERM:-}" ] ||
       [ "${TERM:-}" = dumb ] || [ "${NO_COLOR+x}" = x ] ||
       [ "${PLAIN_OUTPUT:-0}" = 1 ] || [ "${IS_SOURCETREE_RUNTIME:-0}" = 1 ] ||
       env | LC_ALL=C grep -qiE '^(SOURCETREE|SOURCE_TREE)'; then
        if "$@"; then
            jobs_style_exit_status=0
        else
            jobs_style_exit_status=$?
        fi
        exit "$jobs_style_exit_status"
    fi
    if [ -n "${TMUX:-}${STY:-}" ]; then
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_tty=$(tty 2>/dev/null) || jobs_terminal_style_plain "$@"
    if ! ps -o pgid= -o tpgid= -p "$$" 2>/dev/null |
         LC_ALL=C awk 'NF == 2 && $1 == $2 && $1 > 0 { foreground = 1 } END { exit !foreground }'; then
        jobs_terminal_style_plain "$@"
    fi
    case ${JOBS_TERMINAL_STYLE_OWNER:-} in
        ''|*[!0-9]*) ;;
        *)
            if [ "${JOBS_TERMINAL_STYLE_TTY:-}" = "$jobs_style_tty" ] &&
               kill -0 "$JOBS_TERMINAL_STYLE_OWNER" 2>/dev/null; then
                if "$@"; then
                    jobs_style_exit_status=0
                else
                    jobs_style_exit_status=$?
                fi
                exit "$jobs_style_exit_status"
            fi
            ;;
    esac
    jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || jobs_terminal_style_plain "$@"
    jobs_style_saved=''
    jobs_style_saved_rows=''
    jobs_style_original_rows=''
    jobs_style_applied_rows=''
    jobs_style_changed=0
    jobs_style_applied_complete=0
    jobs_style_query_active=0
    jobs_style_recovery=''
    jobs_style_exit_status=0
    jobs_style_esc=$(printf '\033')
    jobs_style_bel=$(printf '\007')
    # 完整颜色帧有界重发；设置核验与退出恢复容忍帧外回车和明确方向键。
    jobs_terminal_style_query() {
        jobs_style_query_key=$1
        jobs_style_reply=''
        jobs_style_query_buffer=''
        jobs_style_query_target_reply=''
        jobs_style_query_target_normalized=''
        jobs_style_query_target_rgb=''
        jobs_style_query_st="${jobs_style_esc}\\"
        jobs_style_query_stale_count=0
        jobs_style_query_phase=${2:-strict}
        jobs_style_query_cr=$(printf '\r')
        jobs_style_query_lf=$(printf '\n.')
        jobs_style_query_lf=${jobs_style_query_lf%.}
        jobs_style_query_failure='未收到目标颜色的完整答复（最多 3 次查询，每次约 2 秒）'
        for jobs_style_query_round in 1 2 3; do
            printf '\033]%s;?\007' "$jobs_style_query_key" > /dev/tty || {
                jobs_style_query_failure='无法向原终端发送配色查询'
                return 1
            }
            for jobs_style_attempt in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
                # 哨兵保留末尾换行，不能把只有回车的键盘输入误当成无答复。
                jobs_style_piece=$(dd bs=256 count=1 2>/dev/null < /dev/tty; printf '.')
                jobs_style_piece=${jobs_style_piece%.}
                jobs_style_query_buffer=$jobs_style_query_buffer$jobs_style_piece
                while [ -n "$jobs_style_query_buffer" ]; do
                    # 设置核验与退出恢复阶段允许帧外的明确控制键，普通文字仍然失败。
                    if [ "$jobs_style_query_phase" = cleanup ] || [ "$jobs_style_query_phase" = applied ]; then
                        jobs_style_query_control_sequence=''
                        jobs_style_query_control_partial=0
                        case $jobs_style_query_buffer in
                            "$jobs_style_query_cr"*) jobs_style_query_control_sequence=$jobs_style_query_cr ;;
                            "$jobs_style_query_lf"*) jobs_style_query_control_sequence=$jobs_style_query_lf ;;
                        esac
                        if [ -z "$jobs_style_query_control_sequence" ]; then
                            for jobs_style_query_direction in A B C D; do
                                for jobs_style_query_control_candidate in \
                                    "${jobs_style_esc}[${jobs_style_query_direction}" \
                                    "${jobs_style_esc}O${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;2${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;3${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;4${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;5${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;6${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;7${jobs_style_query_direction}" \
                                    "${jobs_style_esc}[1;8${jobs_style_query_direction}"; do
                                    case $jobs_style_query_buffer in
                                        "$jobs_style_query_control_candidate"*)
                                            jobs_style_query_control_sequence=$jobs_style_query_control_candidate
                                            break 2
                                            ;;
                                    esac
                                    case $jobs_style_query_control_candidate in
                                        "$jobs_style_query_buffer"*) jobs_style_query_control_partial=1 ;;
                                    esac
                                done
                            done
                        fi
                        if [ -n "$jobs_style_query_control_sequence" ]; then
                            jobs_style_phase_control_keys=$(( ${jobs_style_phase_control_keys:-0} + 1 ))
                            if [ "$jobs_style_phase_control_keys" -gt 64 ]; then
                                jobs_style_query_failure='本阶段已识别控制键超过 64 个，已停止自动恢复'
                                return 1
                            fi
                            jobs_style_query_buffer=${jobs_style_query_buffer#"$jobs_style_query_control_sequence"}
                            continue
                        fi
                        if [ "$jobs_style_query_control_partial" = 1 ]; then
                            break
                        fi
                    fi
                    case $jobs_style_query_buffer in
                        "$jobs_style_esc"|"$jobs_style_esc]") break ;;
                        "$jobs_style_esc]"*) ;;
                        *) jobs_style_query_failure='收到非配色查询输入，已停止读取'; return 1 ;;
                    esac
                    jobs_style_query_head=''
                    jobs_style_query_terminator=''
                    case $jobs_style_query_buffer in
                        *"$jobs_style_bel"*)
                            jobs_style_query_head=${jobs_style_query_buffer%%"$jobs_style_bel"*}
                            jobs_style_query_terminator=$jobs_style_bel
                            ;;
                    esac
                    case $jobs_style_query_buffer in
                        *"$jobs_style_query_st"*)
                            jobs_style_query_st_head=${jobs_style_query_buffer%%"$jobs_style_query_st"*}
                            if [ -z "$jobs_style_query_terminator" ] ||
                               [ "${#jobs_style_query_st_head}" -lt "${#jobs_style_query_head}" ]; then
                                jobs_style_query_head=$jobs_style_query_st_head
                                jobs_style_query_terminator=$jobs_style_query_st
                            fi
                            ;;
                    esac
                    [ -n "$jobs_style_query_terminator" ] || break
                    jobs_style_query_frame=$jobs_style_query_head$jobs_style_query_terminator
                    jobs_style_query_buffer=${jobs_style_query_buffer#"$jobs_style_query_frame"}
                    jobs_style_query_body=${jobs_style_query_head#"$jobs_style_esc]"}
                    case $jobs_style_query_body in
                        *';rgb:'*) ;;
                        *) jobs_style_query_failure='配色答复格式或 RGB 数据无效'; return 1 ;;
                    esac
                    jobs_style_query_frame_key=${jobs_style_query_body%%';rgb:'*}
                    case $jobs_style_query_frame_key in
                        10|11|12|'4;'[0-9]|'4;1'[0-5]) ;;
                        *) jobs_style_query_failure='收到不属于本次颜色协议的答复'; return 1 ;;
                    esac
                    jobs_style_query_frame_rgb=${jobs_style_query_body#"$jobs_style_query_frame_key;rgb:"}
                    jobs_style_query_frame_normalized=$(printf '%s\n' "$jobs_style_query_frame_rgb" | LC_ALL=C awk -F/ '
                        BEGIN { valid = 1 }
                        NR != 1 || NF != 3 { valid = 0; exit }
                        {
                            for (i = 1; i <= 3; i++) {
                                h = tolower($i)
                                if (length(h) < 1 || length(h) > 4 || h ~ /[^0-9a-f]/) {
                                    valid = 0
                                    exit
                                }
                                n = 0
                                for (j = 1; j <= length(h); j++) n = n * 16 + index("0123456789abcdef", substr(h, j, 1)) - 1
                                value[i] = int(n * 65535 / (16 ^ length(h) - 1) + 0.5)
                            }
                        }
                        END {
                            if (!valid || NR != 1) exit 1
                            printf "%d/%d/%d", value[1], value[2], value[3]
                        }
                    ')
                    if [ -z "$jobs_style_query_frame_normalized" ]; then
                        jobs_style_query_failure='配色答复格式或 RGB 数据无效'
                        return 1
                    fi
                    if [ "$jobs_style_query_frame_key" = "$jobs_style_query_key" ]; then
                        if [ -n "$jobs_style_query_target_reply" ] &&
                           [ "$jobs_style_query_target_normalized" != "$jobs_style_query_frame_normalized" ]; then
                            jobs_style_query_failure='同一颜色的重复答复不一致，已停止自动恢复'
                            return 1
                        fi
                        jobs_style_query_target_reply=$jobs_style_query_frame
                        jobs_style_query_target_normalized=$jobs_style_query_frame_normalized
                        jobs_style_query_target_rgb=$jobs_style_query_frame_rgb
                    else
                        jobs_style_query_stale_count=$((jobs_style_query_stale_count + 1))
                        if [ "$jobs_style_query_stale_count" -gt 128 ]; then
                            jobs_style_query_failure='收到过多旧颜色答复，已停止读取'
                            return 1
                        fi
                    fi
                done
                if [ -n "$jobs_style_query_target_reply" ] && [ -z "$jobs_style_query_buffer" ]; then
                    jobs_style_reply=$jobs_style_query_target_reply
                    jobs_style_normalized=$jobs_style_query_target_normalized
                    jobs_style_rgb=$jobs_style_query_target_rgb
                    return 0
                fi
            done
            # 残缺帧不能通过重发拼成另一个答复，更不能被当成键盘空输入。
            if [ -n "$jobs_style_query_buffer" ]; then
                jobs_style_query_failure='配色答复帧不完整，已停止自动恢复'
                return 1
            fi
        done
        return 1
    }
    # 查询可用不代表终端允许改色，按目标值核对实际生效结果。
    jobs_terminal_style_accepts_target() {
        jobs_style_requested_hex=''
        case $1 in
            10|12) jobs_style_requested_hex=ffffff ;;
            11) jobs_style_requested_hex=000000 ;;
            '4;'*)
                jobs_style_requested_index=0
                for jobs_style_requested_color in 000000 ff5f56 5fd787 ffd75f 5fafff d787ff 5fd7ff eeeeee 9e9e9e ff8787 87ffaf ffff87 87bfff ffafff afffff ffffff; do
                    if [ "4;$jobs_style_requested_index" = "$1" ]; then
                        jobs_style_requested_hex=$jobs_style_requested_color
                        break
                    fi
                    jobs_style_requested_index=$((jobs_style_requested_index + 1))
                done
                ;;
        esac
        [ -n "$jobs_style_requested_hex" ] || return 1
        printf '%s|%s\n' "$jobs_style_normalized" "$jobs_style_requested_hex" | LC_ALL=C awk -F'|' '
            function hexbyte(h) {
                return (index("0123456789abcdef", substr(h, 1, 1)) - 1) * 16 + index("0123456789abcdef", substr(h, 2, 1)) - 1
            }
            {
                if (split($1, actual, "/") != 3 || length($2) != 6) exit 1
                for (i = 1; i <= 3; i++) {
                    difference = actual[i] - hexbyte(substr($2, i * 2 - 1, 2)) * 257
                    if (difference < -255 || difference > 255) exit 1
                }
            }
        '
    }
    # 核验中断时重新读取当前值，只撤回仍等于本轮目标值的颜色。
    jobs_terminal_style_rollback() {
        jobs_style_rollback_issue='无法读取或设置原终端输入模式'
        jobs_style_rollback_safe=''
        jobs_style_rollback_conflicts=''
        jobs_style_phase_control_keys=0
        jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || jobs_style_stty=''
        if [ -n "$jobs_style_stty" ] && stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty; then
            jobs_style_query_active=1
            jobs_style_rollback_ok=1
            while IFS='|' read -r jobs_style_key jobs_style_original_normalized jobs_style_original; do
                [ -n "$jobs_style_key" ] || continue
                if ! jobs_terminal_style_query "$jobs_style_key" cleanup; then
                    jobs_style_rollback_ok=0
                    jobs_style_rollback_issue="回退颜色项 $jobs_style_key：$jobs_style_query_failure"
                    break
                fi
                if [ "$jobs_style_normalized" = "$jobs_style_original_normalized" ]; then
                    continue
                elif jobs_terminal_style_accepts_target "$jobs_style_key"; then
                    jobs_style_rollback_safe=$jobs_style_rollback_safe$jobs_style_original
                else
                    jobs_style_rollback_conflicts="$jobs_style_rollback_conflicts $jobs_style_key"
                fi
            done <<JOBS_STYLE_ROLLBACK
$jobs_style_original_rows
JOBS_STYLE_ROLLBACK
            stty "$jobs_style_stty" 2>/dev/null < /dev/tty || { jobs_style_rollback_ok=0; jobs_style_rollback_issue='无法恢复原终端输入模式'; }
            jobs_style_query_active=0
            if [ "$jobs_style_rollback_ok" = 1 ] && printf '%s\033[0m' "$jobs_style_rollback_safe" > /dev/tty; then
                if [ -z "$jobs_style_rollback_conflicts" ]; then
                    rm -f "$jobs_style_recovery"
                    rmdir "${jobs_style_recovery%/*}" 2>/dev/null || :
                    return 0
                fi
                printf '检测到运行期间的配色变更，已保留这些项：%s\n' "$jobs_style_rollback_conflicts" >&2
                jobs_style_rollback_issue="核验中断后检测到其它配色变更：$jobs_style_rollback_conflicts"
            fi
        fi
        printf '终端配色未能安全自动恢复（%s）；确认覆盖当前配色后可运行：sh "%s"\n' "$jobs_style_rollback_issue" "$jobs_style_recovery" >&2
        return 1
    }
    # 检测到后续改色时只恢复仍由本次保护持有的项，保留独立恢复入口。
    jobs_terminal_style_cleanup() {
        jobs_style_result=$1
        trap '' HUP INT TERM
        if [ "$jobs_style_query_active" = 1 ]; then
            stty "$jobs_style_stty" 2>/dev/null < /dev/tty || :
            jobs_style_query_active=0
        fi
        if [ "$jobs_style_changed" = 1 ] && [ "$jobs_style_applied_complete" != 1 ]; then
            if jobs_terminal_style_rollback; then
                jobs_style_changed=0
            else
                [ "$jobs_style_result" -ne 0 ] || jobs_style_result=1
            fi
            if [ "${2:-}" = continue ]; then
                jobs_style_cleanup_status=$jobs_style_result
                return 0
            fi
            exit "$jobs_style_result"
        fi
        if [ "$jobs_style_changed" = 1 ]; then
            jobs_style_cleanup_ok=0
            jobs_style_cleanup_issue='无法读取或设置原终端输入模式，或临时配色未完成核验'
            jobs_style_conflicts=''
            jobs_style_restore_safe=''
            jobs_style_phase_control_keys=0
            if [ "$jobs_style_applied_complete" = 1 ]; then
                jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || jobs_style_stty=''
                if [ -n "$jobs_style_stty" ] && stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty; then
                    jobs_style_query_active=1
                    jobs_style_cleanup_ok=1
                    while IFS='|' read -r jobs_style_key jobs_style_expected jobs_style_original; do
                        [ -n "$jobs_style_key" ] || continue
                        if ! jobs_terminal_style_query "$jobs_style_key" cleanup; then
                            jobs_style_cleanup_ok=0
                            jobs_style_cleanup_issue="颜色项 $jobs_style_key：$jobs_style_query_failure"
                            break
                        fi
                        if [ "$jobs_style_normalized" = "$jobs_style_expected" ]; then
                            jobs_style_restore_safe=$jobs_style_restore_safe$jobs_style_original
                        else
                            jobs_style_conflicts="$jobs_style_conflicts $jobs_style_key"
                        fi
                    done <<JOBS_STYLE_APPLIED
$jobs_style_applied_rows
JOBS_STYLE_APPLIED
                    stty "$jobs_style_stty" 2>/dev/null < /dev/tty || { jobs_style_cleanup_ok=0; jobs_style_cleanup_issue='无法恢复原终端输入模式'; }
                    jobs_style_query_active=0
                fi
            fi
            if [ "$jobs_style_cleanup_ok" = 1 ] && printf '%s\033[0m' "$jobs_style_restore_safe" > /dev/tty; then
                if [ -z "$jobs_style_conflicts" ]; then
                    rm -f "$jobs_style_recovery"
                    rmdir "${jobs_style_recovery%/*}" 2>/dev/null || :
                else
                    printf '检测到运行期间的配色变更，已保留这些项：%s\n' "$jobs_style_conflicts" >&2
                    printf '确认要覆盖后续改色时才使用恢复入口：sh "%s"\n' "$jobs_style_recovery" >&2
                    [ "$jobs_style_result" -ne 0 ] || jobs_style_result=1
                fi
            else
                printf '终端配色未能安全自动恢复（%s）；确认覆盖当前配色后可运行：sh "%s"\n' "$jobs_style_cleanup_issue" "$jobs_style_recovery" >&2
                [ "$jobs_style_result" -ne 0 ] || jobs_style_result=1
            fi
        fi
        if [ "${2:-}" = continue ]; then
            jobs_style_cleanup_status=$jobs_style_result
            return 0
        fi
        exit "$jobs_style_result"
    }
    trap 'jobs_terminal_style_cleanup "$jobs_style_exit_status"' 0
    trap 'jobs_style_exit_status=129; jobs_terminal_style_cleanup 129 continue; jobs_style_changed=0; exit 129' HUP
    trap 'jobs_style_exit_status=130; jobs_terminal_style_cleanup 130 continue; jobs_style_changed=0; exit 130' INT
    trap 'jobs_style_exit_status=143; jobs_terminal_style_cleanup 143 continue; jobs_style_changed=0; exit 143' TERM
    if ! stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty; then
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_query_active=1
    jobs_style_probe_ok=1
    for jobs_style_key in 10 11 12 '4;0' '4;1' '4;2' '4;3' '4;4' '4;5' '4;6' '4;7' '4;8' '4;9' '4;10' '4;11' '4;12' '4;13' '4;14' '4;15'; do
        if ! jobs_terminal_style_query "$jobs_style_key"; then
            jobs_style_probe_ok=0
            break
        fi
        jobs_style_saved=$jobs_style_saved$jobs_style_reply
        jobs_style_original_rows="$jobs_style_original_rows$jobs_style_key|$jobs_style_normalized|$jobs_style_reply
"
        jobs_style_saved_rows="$jobs_style_saved_rows$jobs_style_key|$jobs_style_reply
"
    done
    stty "$jobs_style_stty" 2>/dev/null < /dev/tty || { jobs_style_exit_status=1; exit 1; }
    jobs_style_query_active=0
    if [ "$jobs_style_probe_ok" != 1 ]; then
        printf '%s\n' '终端不支持完整配色保存，或启动时收到其它输入；保留原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_recovery_dir=$(umask 077; mktemp -d "${TMPDIR:-/tmp}/jobs-terminal-style.XXXXXX") || jobs_terminal_style_plain "$@"
    jobs_style_recovery=$jobs_style_recovery_dir/restore.sh
    if ! (umask 077; {
        printf '#!/bin/sh\n'
        printf '[ -t 0 ] && [ "$(tty)" = '\''%s'\'' ] || { printf '\''请在原终端运行恢复入口。\\n'\'' >&2; exit 1; }\n' "$jobs_style_tty"
        printf 'printf '\''本操作会覆盖此终端当前配色。确认恢复脚本启动前的配色，请输入 YES：'\'' >&2\n'
        printf 'IFS= read -r jobs_restore_choice\n[ "$jobs_restore_choice" = YES ] || exit 1\n'
        printf 'printf '\''%%s\\033[0m'\'' '\''%s'\'' > /dev/tty\n' "$jobs_style_saved"
    } > "$jobs_style_recovery"); then
        printf '%s\n' '无法保存终端配色恢复入口；保留原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    printf '正在准备本次终端临时配色；强退后恢复入口：sh "%s"\n' "$jobs_style_recovery" >&2
    jobs_style_changed=1
    printf '\033]10;#ffffff\007\033]11;#000000\007\033]12;#ffffff\007' > /dev/tty
    jobs_style_index=0
    for jobs_style_color in 000000 ff5f56 5fd787 ffd75f 5fafff d787ff 5fd7ff eeeeee 9e9e9e ff8787 87ffaf ffff87 87bfff ffafff afffff ffffff; do
        printf '\033]4;%s;#%s\007' "$jobs_style_index" "$jobs_style_color" > /dev/tty
        jobs_style_index=$((jobs_style_index + 1))
    done
    printf '\033[0m' > /dev/tty
    jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || { jobs_style_exit_status=1; exit 1; }
    stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty || { jobs_style_exit_status=1; exit 1; }
    jobs_style_query_active=1
    jobs_style_probe_ok=1
    jobs_style_targets_ok=1
    jobs_style_phase_control_keys=0
    while IFS='|' read -r jobs_style_key jobs_style_original; do
        [ -n "$jobs_style_key" ] || continue
        if ! jobs_terminal_style_query "$jobs_style_key" applied; then
            jobs_style_probe_ok=0
            break
        fi
        jobs_style_applied_rows="$jobs_style_applied_rows$jobs_style_key|$jobs_style_normalized|$jobs_style_original
"
        if ! jobs_terminal_style_accepts_target "$jobs_style_key"; then
            jobs_style_targets_ok=0
        fi
    done <<JOBS_STYLE_ORIGINAL
$jobs_style_saved_rows
JOBS_STYLE_ORIGINAL
    stty "$jobs_style_stty" 2>/dev/null < /dev/tty || { jobs_style_exit_status=1; exit 1; }
    jobs_style_query_active=0
    if [ "$jobs_style_probe_ok" != 1 ]; then
        printf '临时配色核验失败（颜色项 %s：%s），正在核对原色恢复。\n' "$jobs_style_key" "$jobs_style_query_failure" >&2
        jobs_terminal_style_cleanup 0 continue
        jobs_style_changed=0
        if [ "$jobs_style_cleanup_status" != 0 ]; then
            jobs_style_exit_status=1
            exit 1
        fi
        trap 'jobs_style_exit_status=129; jobs_terminal_style_cleanup 129 continue; jobs_style_changed=0; exit 129' HUP
        trap 'jobs_style_exit_status=130; jobs_terminal_style_cleanup 130 continue; jobs_style_changed=0; exit 130' INT
        trap 'jobs_style_exit_status=143; jobs_terminal_style_cleanup 143 continue; jobs_style_changed=0; exit 143' TERM
        printf '%s\n' '已恢复原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    if [ "$jobs_style_targets_ok" != 1 ]; then
        jobs_terminal_style_cleanup 0 continue
        jobs_style_changed=0
        if [ "$jobs_style_cleanup_status" != 0 ]; then
            jobs_style_exit_status=1
            exit 1
        fi
        trap 'jobs_style_exit_status=129; jobs_terminal_style_cleanup 129 continue; jobs_style_changed=0; exit 129' HUP
        trap 'jobs_style_exit_status=130; jobs_terminal_style_cleanup 130 continue; jobs_style_changed=0; exit 130' INT
        trap 'jobs_style_exit_status=143; jobs_terminal_style_cleanup 143 continue; jobs_style_changed=0; exit 143' TERM
        printf '%s\n' '终端未接受本次配色，已恢复原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_applied_complete=1
    printf '%s\n' '本次终端已临时使用黑底白字。' >&2
    JOBS_TERMINAL_STYLE_TTY=$jobs_style_tty
    JOBS_TERMINAL_STYLE_OWNER=$$
    export JOBS_TERMINAL_STYLE_TTY JOBS_TERMINAL_STYLE_OWNER
    if "$@"; then
        jobs_style_exit_status=0
    else
        jobs_style_exit_status=$?
    fi
    exit "$jobs_style_exit_status"
}
# 仅监督直接执行的入口；被 source 时不切换配色、不重新执行业务。
jobs_terminal_style_bootstrap() {
    jobs_style_bootstrap_script=$1
    shift
    if [ -n "${ZSH_VERSION:-}" ]; then
        case ${ZSH_EVAL_CONTEXT:-} in
            *:file|*:file:*) return 0 ;;
        esac
    elif [ -n "${BASH_VERSION:-}" ] && [ "${BASH_SOURCE:-$jobs_style_bootstrap_script}" != "$jobs_style_bootstrap_script" ]; then
        return 0
    fi
    if [ "${JOBS_TERMINAL_STYLE_REEXEC:-}" = "$jobs_style_bootstrap_script" ]; then
        unset JOBS_TERMINAL_STYLE_REEXEC
        return 0
    fi
    if [ ! -t 0 ] || [ ! -t 1 ] || [ -z "${TERM:-}" ] ||
       [ "${TERM:-}" = dumb ] || [ "${NO_COLOR+x}" = x ] ||
       [ "${PLAIN_OUTPUT:-0}" = 1 ] || [ "${IS_SOURCETREE_RUNTIME:-0}" = 1 ] ||
       [ -n "${TMUX:-}${STY:-}" ] ||
       env | LC_ALL=C grep -qiE '^(SOURCETREE|SOURCE_TREE)'; then
        return 0
    fi
    case ${JOBS_TERMINAL_STYLE_OWNER:-} in
        ''|*[!0-9]*) ;;
        *)
            if kill -0 "$JOBS_TERMINAL_STYLE_OWNER" 2>/dev/null &&
               [ "${JOBS_TERMINAL_STYLE_TTY:-}" = "$(tty 2>/dev/null)" ]; then
                return 0
            fi
            ;;
    esac
    JOBS_TERMINAL_STYLE_REEXEC=$jobs_style_bootstrap_script
    export JOBS_TERMINAL_STYLE_REEXEC
    jobs_terminal_style_run /bin/zsh "$jobs_style_bootstrap_script" "$@"
    jobs_style_bootstrap_result=$?
    exit "$jobs_style_bootstrap_result"
}
jobs_terminal_style_bootstrap "$0" "$@"
# <<< Jobs terminal style protection v1 <<<

SCRIPT_PATH="${0:A}"
SCRIPT_DIR=""
LOG_FILE=""
PYTHON=""
INTRO=""
GREEN=""
RED=""
RESET=""
# 把提示发到标准错误，保留标准输出给命令结果和事件流。
show_script_intro_and_wait() {
  local answer=""
  if [[ -t 0 && -t 1 && -t 2 && -n "$TERM" && "$TERM" != dumb && -z "${NO_COLOR+x}" &&
        "${PLAIN_OUTPUT:-0}" != 1 && "${IS_SOURCETREE_RUNTIME:-0}" != 1 && -n "$JOBS_TERMINAL_STYLE_OWNER" ]]; then
    GREEN=$'\033[1;32m'
    RED=$'\033[1;31m'
    RESET=$'\033[0m'
  fi
  INTRO='【MacOS】交易所演练.command  ·  DEMO / POINT
1、双击演示挂单、撮合和对账。dex-demo 演示池子兑换，deposit-demo 演示充值确认。
2、仅模拟虚构资产，不联网、不安装软件。init 和 dex-init 在脚本旁的 .lab 里分别建库。
3、Ctrl+C 可停止。明确指定 --batch 时直接执行。纯文本日志写入系统临时目录。'
  print -ru2 -- "$GREEN$INTRO$RESET"
  case "$1" in
    --batch|--help|-h) return ;;
  esac
  if [[ ! -t 0 || ! -t 2 ]]; then
    print -ru2 -- "请在终端确认，自动化请显式指定 --batch 和子命令。"
    exit 2
  fi
  while true; do
    printf '%s%s%s' "$RED" '按空回车继续，Ctrl+C 取消。' "$RESET" >&2
    IFS= read -r answer || exit 130
    [[ -z "$answer" ]] && break
  done
}
# 仅在确认后创建本轮私有日志，脚本换目录时练习库随包移动。
initialize_runtime() {
  setopt NO_NOMATCH PIPE_FAIL
  umask 077
  SCRIPT_DIR="${SCRIPT_PATH:h}"
  local base="${TMPDIR:-/tmp}"
  LOG_FILE="$(mktemp "${base%/}/交易所演练.log.XXXXXXXX")" || exit 1
  print -ru2 -- "日志  $LOG_FILE"
  print -r -- "$INTRO" >> "$LOG_FILE" || exit 1
  trap 'exit 130' INT
  trap 'exit 143' TERM
}
# 校验解释器和 SQLite 的实际读写能力，不自动安装，也不触发未配置的开发工具。
find_python() {
  local candidate
  local -a candidates
  candidates=("${(@f)$(whence -pa python3)}" /opt/homebrew/bin/python3 /usr/local/bin/python3 /usr/bin/python3)
  for candidate in "${(@u)candidates}"; do
    [[ -f "$candidate" && -x "$candidate" ]] || continue
    if [[ "${candidate:A}" == /usr/bin/python3 && -x /usr/bin/xcode-select ]]; then
      /usr/bin/xcode-select -p >/dev/null 2>&1 || continue
    fi
    if "$candidate" -I -B -c '
import sqlite3, sys
if sys.version_info < (3, 9):
    sys.exit(1)
db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE probe(n INTEGER)")
db.execute("INSERT INTO probe VALUES (1)")
sys.exit(0 if db.execute("SELECT n FROM probe").fetchone() == (1,) else 1)
' >/dev/null 2>&1; then
      PYTHON="$candidate"
      return
    fi
  done
  print -r -- "找不到含 sqlite3 的 Python 3.9 或更高版本。请先准备 Python 3，再执行 check。" | tee -a "$LOG_FILE" >&2
  exit 1
}
# SQLite 的事务把订单、双向流水和通知一起提交，整套练习可随这个文件复制。
run_lab() {
  "$PYTHON" -I -B -X utf8 - "$SCRIPT_DIR" "$@" <<'PYTHON_LAB'
import argparse
import json
import os
import re
import sqlite3
import sys
from collections import Counter
from contextlib import closing
from pathlib import Path

HOME = Path(sys.argv[1])
APP_ID = 0x4A4C4142
USERS = ("alice", "bob")
ASSETS = ("DEMO", "POINT")
INITIAL = {("alice", "DEMO"): 5, ("bob", "POINT"): 1000}
SCHEMA = (
    """CREATE TABLE orders(
        seq INTEGER PRIMARY KEY, oid TEXT UNIQUE NOT NULL, owner TEXT NOT NULL,
        side TEXT NOT NULL, price INTEGER NOT NULL, quantity INTEGER NOT NULL,
        remaining INTEGER NOT NULL, cancelled INTEGER NOT NULL DEFAULT 0,
        CHECK(side IN ('buy','sell') AND price>0 AND quantity>0),
        CHECK(remaining BETWEEN 0 AND quantity AND cancelled IN (0,1)))""",
    """CREATE TABLE trades(
        tid INTEGER PRIMARY KEY, maker TEXT NOT NULL REFERENCES orders(oid),
        taker TEXT NOT NULL REFERENCES orders(oid), price INTEGER NOT NULL,
        quantity INTEGER NOT NULL CHECK(quantity>0))""",
    """CREATE TABLE ledger(
        seq INTEGER PRIMARY KEY, asset TEXT NOT NULL, quantity INTEGER NOT NULL CHECK(quantity>0),
        src TEXT NOT NULL, dst TEXT NOT NULL, reason TEXT NOT NULL, reference TEXT NOT NULL)""",
    """CREATE TABLE events(
        eid INTEGER PRIMARY KEY, kind TEXT NOT NULL, oid TEXT REFERENCES orders(oid),
        tid INTEGER REFERENCES trades(tid))""",
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def move(db, asset, quantity, src, dst, reason, reference):
    """一行同时记录转出方与转入方，冻结只是同一用户的两个账户之间划转。"""
    db.execute("INSERT INTO ledger VALUES(NULL,?,?,?,?,?,?)",
               (asset, quantity, src, dst, reason, reference))


def initialize(db):
    db.execute(f"PRAGMA application_id={APP_ID}")
    db.execute("PRAGMA user_version=1")
    for sql in SCHEMA:
        db.execute(sql)
    for (owner, asset), amount in INITIAL.items():
        move(db, asset, amount, "教学池", owner, "期初", "init")


def balances(db):
    result = Counter()
    for row in db.execute("SELECT * FROM ledger ORDER BY seq"):
        src = row["src"], row["asset"]
        dst = row["dst"], row["asset"]
        result[src] -= row["quantity"]
        result[dst] += row["quantity"]
        require(row["src"] == "教学池" or result[src] >= 0, f"流水 {row['seq']} 导致负余额")
    return result


def reserved(side, price, quantity):
    if side == "buy":
        return "POINT", price * quantity
    return "DEMO", quantity


def settle(db, old, new, size):
    """以先挂的价格成交，买家限价与成交价之间的差额立即解冻。"""
    price = old["price"]
    bid, ask = (old, new) if old["side"] == "buy" else (new, old)
    buyer, seller = bid["owner"], ask["owner"]
    tid = db.execute("INSERT INTO trades VALUES(NULL,?,?,?,?)",
                     (old["oid"], new["oid"], price, size)).lastrowid
    ref = f"trade-{tid}"
    db.execute("UPDATE orders SET remaining=remaining-? WHERE oid IN (?,?)",
               (size, old["oid"], new["oid"]))
    move(db, "DEMO", size, seller + ".hold", buyer, "交付", ref)
    move(db, "POINT", price * size, buyer + ".hold", seller, "付款", ref)
    refund = (bid["price"] - price) * size
    if refund:
        move(db, "POINT", refund, buyer + ".hold", buyer, "退差价", ref)
    db.execute("INSERT INTO events VALUES(NULL,'trade.executed',NULL,?)", (tid,))
    return f"成交 #{tid}  {size} DEMO × {price} = {size * price} POINT，买方退差价 {refund} POINT"


def place(db, owner, side, price, quantity, oid):
    prior = db.execute("SELECT * FROM orders WHERE oid=?", (oid,)).fetchone()
    if prior:
        expected = (owner, side, price, quantity)
        require(tuple(prior[k] for k in ("owner", "side", "price", "quantity")) == expected,
                "订单号已用于其他参数。请核对原请求或使用新订单号。")
        return [f"订单 {oid} 已受理，重复请求未再次下单。"]
    asset, needed = reserved(side, price, quantity)
    available = balances(db)[owner, asset]
    require(available >= needed, f"{owner} 需要 {needed} {asset}，可用 {available}。")
    db.execute("INSERT INTO orders VALUES(NULL,?,?,?,?,?,?,0)",
               (oid, owner, side, price, quantity, quantity))
    db.execute("INSERT INTO events VALUES(NULL,'order.accepted',?,NULL)", (oid,))
    move(db, asset, needed, owner, owner + ".hold", "冻结", oid)
    lines = [f"受理 {oid}  {owner} 冻结 {needed} {asset}"]
    new = db.execute("SELECT * FROM orders WHERE oid=?", (oid,)).fetchone()

    # 买方先找最低卖价，卖方先找最高买价。同价用本地顺序号排队。
    rank = "price<=? ORDER BY price ASC,seq" if side == "buy" else "price>=? ORDER BY price DESC,seq"
    candidates = db.execute("SELECT * FROM orders WHERE remaining>0 AND cancelled=0 AND side<>? AND "
                            + rank, (side, price)).fetchall()
    remaining = quantity
    for old in candidates:
        require(old["owner"] != owner, "该订单会与自己成交。整笔请求已撤回，请先处理旧挂单。")
        size = min(remaining, old["remaining"])
        lines.append(settle(db, old, new, size))
        remaining -= size
        if not remaining:
            break
    lines.append(f"{oid} 仍挂单 {remaining} DEMO" if remaining else f"{oid} 已全部成交")
    return lines


def cancel(db, owner, oid):
    order = db.execute("SELECT * FROM orders WHERE oid=? AND owner=?", (oid, owner)).fetchone()
    require(order, f"找不到 {owner} 的订单 {oid}。")
    if order["cancelled"]:
        return [f"订单 {oid} 已撤销，未重复解冻。"]
    require(order["remaining"], "该订单已经全部成交，无法撤单。")
    asset, amount = reserved(order["side"], order["price"], order["remaining"])
    db.execute("UPDATE orders SET cancelled=1 WHERE oid=?", (oid,))
    move(db, asset, amount, owner + ".hold", owner, "撤单", oid)
    db.execute("INSERT INTO events VALUES(NULL,'order.cancelled',?,NULL)", (oid,))
    return [f"撤销 {oid} 剩余的 {order['remaining']} DEMO，解冻 {amount} {asset}"]


def audit(db):
    """只凭成交与未撤挂单推算余额，再同逐笔流水独立核对。"""
    expected = Counter(INITIAL)
    for (_, asset), amount in INITIAL.items():
        expected["教学池", asset] -= amount
    orders = {o["oid"]: o for o in db.execute("SELECT * FROM orders")}
    filled, notifications = Counter(), Counter()
    count = 0
    for trade in db.execute("SELECT * FROM trades"):
        count += 1
        old, new = orders[trade["maker"]], orders[trade["taker"]]
        bid, ask = (old, new) if old["side"] == "buy" else (new, old)
        size, price = trade["quantity"], trade["price"]
        require(old["seq"] < new["seq"] and old["owner"] != new["owner"]
                and old["side"] != new["side"] and ask["price"] <= price <= bid["price"]
                and price == old["price"], f"成交 #{trade['tid']} 的顺序、方向或价格有误")
        for order, sign in ((bid, 1), (ask, -1)):
            filled[order["oid"]] += size
            expected[order["owner"], "DEMO"] += sign * size
            expected[order["owner"], "POINT"] -= sign * price * size
        notifications["trade.executed", None, trade["tid"]] += 1

    for oid, order in orders.items():
        require(order["quantity"] - filled[oid] == order["remaining"], f"订单 {oid} 剩余量不符")
        notifications["order.accepted", oid, None] += 1
        if order["cancelled"]:
            notifications["order.cancelled", oid, None] += 1
        else:
            asset, amount = reserved(order["side"], order["price"], order["remaining"])
            expected[order["owner"], asset] -= amount
            expected[order["owner"] + ".hold", asset] += amount
    actual = balances(db)
    require(all(actual[k] == expected[k] for k in actual.keys() | expected.keys()),
            "流水与订单、成交推算的余额不符，请保留练习库检查。")
    events = Counter(tuple(row) for row in db.execute("SELECT kind,oid,tid FROM events"))
    require(events == notifications, "事件与订单、成交记录不符。")
    return f"对账通过  {len(orders)} 笔订单，{count} 笔成交。合计 5 DEMO、1000 POINT，冻结和事件记录一致。"


def show_balances(db):
    amounts = balances(db)
    return [f"{owner}  {asset}  可用 {amounts[owner, asset]}  冻结 {amounts[owner + '.hold', asset]}"
            for owner in USERS for asset in ASSETS]


def events_after(db, lab, cursor):
    rows = db.execute("""SELECT e.*,t.maker,t.taker FROM events e
                         LEFT JOIN trades t ON e.tid=t.tid WHERE eid>? ORDER BY eid""", (cursor,))
    for row in rows:
        event = dict(version=1, lab=lab, event_id=row["eid"], type=row["kind"])
        if row["tid"]:
            event.update(trade_id=row["tid"], maker_order_id=row["maker"], taker_order_id=row["taker"])
        else:
            event["order_id"] = row["oid"]
        yield json.dumps(event, separators=(",", ":"))


def cex_action(db, args):
    command = args.command
    if command == "place":
        return place(db, args.user, args.side, args.price, args.amount, args.oid)
    if command == "cancel":
        return cancel(db, args.user, args.oid)
    if command == "book":
        return [f"{o['side']}  {o['price']} POINT × {o['remaining']} DEMO  {o['owner']}  {o['oid']}"
                for o in db.execute("""SELECT * FROM orders WHERE remaining>0 AND cancelled=0
                                       ORDER BY side, CASE WHEN side='buy' THEN -price ELSE price END,seq""")
                ] or ["当前没有挂单。"]
    if command == "balances":
        return show_balances(db)
    if command == "trades":
        return [f"#{t['tid']}  原挂单 {t['maker']}  新订单 {t['taker']}  {t['price']} POINT × {t['quantity']} DEMO"
                for t in db.execute("SELECT * FROM trades ORDER BY tid")] or ["还没有成交。"]
    if command == "ledger":
        return [f"#{r['seq']}  {r['reason']}  {r['src']} → {r['dst']}  {r['quantity']} {r['asset']}  {r['reference']}"
                for r in db.execute("SELECT * FROM ledger ORDER BY seq")]
    if command == "events":
        return list(events_after(db, args.lab, args.cursor))
    if command == "audit":
        return [audit(db)]
    raise ValueError("未知的现货练习操作。")


def cex_demo(db):
    lines = ["【期初】alice 有 5 DEMO，bob 有 1000 POINT。交易手续费为零。",
             "【挂单】alice 想以每个 100 POINT 的价格卖出 3 DEMO。"]
    lines.extend(place(db, "alice", "sell", 100, 3, "sell-1"))
    lines.extend(show_balances(db))
    lines.append("【成交】bob 愿意出到 105 POINT 买 2 DEMO。按已有卖单的 100 成交。")
    lines.extend(place(db, "bob", "buy", 105, 2, "buy-1"))
    lines.extend(show_balances(db))
    lines.append("【撤单】alice 卖出 2 个后还剩 1 个挂着，现在取消剩余部分。")
    lines.extend(cancel(db, "alice", "sell-1"))
    lines.extend(show_balances(db))
    lines.extend([audit(db), "这轮演示随进程结束。运行 init 可以从头分步练习。"])
    return lines


def deposit_demo(db):
    """同一网络、交易、日志序号只可入账一次。仅用本地事件练习，不读真实区块。"""
    db.execute("""CREATE TABLE deposits(
        network TEXT, tx TEXT, position INTEGER, block TEXT, credited INTEGER,
        PRIMARY KEY(network, tx, position))""")
    lines = ["教学网络演示，到账门槛假设为 3 次确认。这个数值只适用于本例。"]
    key = ("DEMO-NET", "tx-demo", 0)
    for block, confirmations in (("A", 1), ("B", 1), ("B", 3), ("B", 3)):
        old = db.execute("SELECT * FROM deposits WHERE network=? AND tx=? AND position=?", key).fetchone()
        if old and old["credited"]:
            require(old["block"] == block, "已入账事件所在区块变化，暂停并人工核查。")
            lines.append("再次收到同一事件，已入账，不再发放。")
            continue
        if old and old["block"] != block:
            lines.append("模拟链重组，原区块 A 被替换。交易出现在区块 B，重新计数。")
        db.execute("INSERT OR REPLACE INTO deposits VALUES(?,?,?,?,?)", (*key, block, confirmations >= 3))
        if confirmations >= 3:
            move(db, "DEMO", 2, "教学池", "alice", "模拟充值", "DEMO-NET/tx-demo/0")
            lines.append(f"区块 {block} 已有 {confirmations} 次确认，给 alice 记入 2 DEMO。")
        else:
            lines.append(f"区块 {block} 只有 {confirmations} 次确认，2 DEMO 仍待确认。")
    require(balances(db)["alice", "DEMO"] == 7, "重复入账检查失败。")
    return lines + ["alice 的 DEMO 从 5 变成 7。结果只在这次演示中有效。"]


DEX_ID = APP_ID + 1
DEX_COMMANDS = ("dex-init", "quote", "swap", "pool", "receipts")
START_X, START_Y, WALLET = 1000, 100000, 100


def init_dex(db):
    db.execute(f"PRAGMA application_id={DEX_ID}")
    db.execute("PRAGMA user_version=1")
    db.execute("""CREATE TABLE swaps(seq INTEGER PRIMARY KEY, sid TEXT UNIQUE NOT NULL,
                  amount INTEGER NOT NULL, minimum INTEGER NOT NULL, output INTEGER NOT NULL,
                  x INTEGER NOT NULL, y INTEGER NOT NULL)""")


def quote(x, y, amount):
    # 保留整数精度到最后一步，输出向下取整。池子实际收下全部输入。
    return y * amount * 997 // (x * 1000 + amount * 997)


def reserves(db):
    """按回执序号重放，每笔都核对最低到账量、资产总量和储备乘积。"""
    x, y = START_X, START_Y
    for row in db.execute("SELECT * FROM swaps ORDER BY seq"):
        amount = row["amount"]
        require(0 < amount <= START_X + WALLET - x
                and quote(x, y, amount) == row["output"] >= row["minimum"] > 0
                and row["x"] == x + amount and row["y"] == y - row["output"]
                and row["x"] * row["y"] >= x * y, f"模拟回执 {row['sid']} 与池子不符。")
        x, y = row["x"], row["y"]
    return x, y


def pool_view(x, y):
    return [f"池内  {x} DEMO / {y} POINT，储备乘积 {x*y}",
            f"个人  {START_X + WALLET - x} DEMO / {START_Y - y} POINT"]


def receipt(row):
    return (f"模拟回执 #{row['seq']}  {row['sid']}  支付 {row['amount']} DEMO，"
            f"最低 {row['minimum']} POINT，收到 {row['output']} POINT，池内 {row['x']} / {row['y']}")


def swap(db, amount, minimum, sid):
    prior = db.execute("SELECT * FROM swaps WHERE sid=?", (sid,)).fetchone()
    if prior:
        require((prior["amount"], prior["minimum"]) == (amount, minimum), "兑换编号已用于其他参数。")
        return ["重复请求，未再次兑换。", receipt(prior)]
    x, y = reserves(db)
    require(amount <= START_X + WALLET - x, "个人 DEMO 不足。请用 pool 核对余额。")
    output = quote(x, y, amount)
    require(output >= minimum, f"当前只能收到 {output} POINT，低于最低到账量 {minimum}，本次未兑换。")
    db.execute("INSERT INTO swaps VALUES(NULL,?,?,?,?,?,?)",
               (sid, amount, minimum, output, x + amount, y - output))
    return [receipt(db.execute("SELECT * FROM swaps WHERE sid=?", (sid,)).fetchone())]


def dex_action(db, args):
    x, y = reserves(db)
    if args.command == "quote":
        return [f"输入 {args.amount} DEMO，预计收到 {quote(x, y, args.amount)} POINT。费率 0.3%，报价不锁价。"]
    if args.command == "swap":
        return swap(db, args.amount, args.minimum, args.oid)
    if args.command == "receipts":
        return [receipt(row) for row in db.execute("SELECT * FROM swaps ORDER BY seq")] or ["还没有兑换回执。"]
    return pool_view(x, y)


def dex_demo(db):
    lines = ["【起点】本地模拟恒定乘积池。仅练习 DEMO 换 POINT。", *pool_view(*reserves(db))]
    predicted = quote(*reserves(db), 10)
    lines.append(f"【报价】用 10 DEMO 换 POINT，费率 0.3%，向下取整后可得 {predicted} POINT。")
    try:
        swap(db, 10, 988, "too-high")
    except ValueError as error:
        lines.append("【保护】" + str(error))
    require(reserves(db) == (START_X, START_Y), "最低到账保护失效。")
    lines.extend(swap(db, 10, 980, "swap-1"))
    lines.extend(pool_view(*reserves(db)))
    lines.append("手续费留在池中。连续兑换时要按新的储备重新报价。运行 dex-init 可分步练习。")
    return lines


def connect(target=":memory:"):
    db = sqlite3.connect(target, timeout=5, uri=True, isolation_level=None)
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys=ON")
    db.execute("PRAGMA trusted_schema=OFF")
    return db


def persistent_action(args):
    """默认不建库。只有显式初始化才能创建新练习，已有文件先核对归属和结构版本。"""
    dex = args.command in DEX_COMMANDS
    initialization = "dex-init" if dex else "init"
    folder = HOME / ".lab"
    file = folder / (args.lab + (".dex.sqlite3" if dex else ".sqlite3"))
    require(not folder.is_symlink(), "练习目录不能是符号链接。")
    if args.command == initialization:
        folder.mkdir(mode=0o700, exist_ok=True)
    require(folder.is_dir(), f"未找到练习，请先执行 {initialization}。")
    require(folder.stat().st_uid == os.getuid() and not (folder.stat().st_mode & 0o022),
            "请使用自己拥有且仅自己可写的练习目录。")
    for suffix in ("", "-wal", "-journal", "-shm"):
        entry = file.with_name(file.name + suffix)
        require(not entry.is_symlink(), f"{entry.name} 不能是符号链接。")
        if entry.exists():
            info = entry.stat()
            require(entry.is_file() and info.st_nlink == 1 and info.st_uid == os.getuid(),
                    f"不能接管文件 {entry.name}。")
    fresh = False
    if args.command == initialization:
        if not file.exists():
            require(not any(file.with_name(file.name + s).exists() for s in ("-wal", "-journal", "-shm")),
                    "发现旧数据库附属文件，请保留现场并换一个练习名。")
        try:
            with file.open("xb"):
                fresh = True
        except FileExistsError:
            pass
    require(file.exists(), f"未找到该练习，请先执行 {initialization}。")
    write = args.command in (initialization, "place", "cancel", "swap")
    mode = "rw" if write else "ro"
    with closing(connect(file.as_uri() + "?mode=" + mode)) as db, db:
        db.execute("BEGIN IMMEDIATE" if write else "BEGIN")
        if fresh:
            (init_dex if dex else initialize)(db)
        require(db.execute("PRAGMA application_id").fetchone()[0] == (DEX_ID if dex else APP_ID)
                and db.execute("PRAGMA user_version").fetchone()[0] == 1,
                "练习库来源或结构版本不匹配，请保留原文件并另选练习名。")
        validate = reserves if dex else audit
        validate(db)
        if args.command == initialization:
            state = "已建账" if fresh else "已有练习，继续使用，余额未重置"
            return [f"{state}  .lab/{file.name}", *(pool_view(*reserves(db)) if dex else show_balances(db))]
        result = (dex_action if dex else cex_action)(db, args)
        if write:
            validate(db)
        return result


def must_fail(action, message):
    try:
        action()
    except ValueError as error:
        require(message in str(error), f"失败原因不符，预期含 {message}，实际为 {error}")
        return
    raise ValueError(f"应当拒绝却成功了，预期含 {message}")


def self_test():
    """使用独立内存数据库，覆盖两种成交方式及各自的失败分支。"""
    with closing(connect()) as db:
        initialize(db)
        cex_demo(db)
        funds = balances(db)
        require((funds["alice", "DEMO"], funds["alice", "POINT"], funds["bob", "DEMO"],
                 funds["bob", "POINT"]) == (3, 200, 2, 800), "部分成交或退款错误")
        snapshot = list(db.iterdump())
        place(db, "bob", "buy", 105, 2, "buy-1")
        cancel(db, "alice", "sell-1")
        must_fail(lambda: place(db, "bob", "buy", 105, 3, "buy-1"), "订单号")
        must_fail(lambda: place(db, "bob", "buy", 1000, 1, "insufficient"), "可用")
        must_fail(lambda: cancel(db, "bob", "sell-1"), "找不到")
        must_fail(lambda: cancel(db, "bob", "buy-1"), "已经全部成交")
        require(snapshot == list(db.iterdump()), "重复请求或拒绝请求修改了数据")
        events = [json.loads(line) for line in events_after(db, "test", 2)]
        require([e["event_id"] for e in events] == [3, 4], "事件续读错误")
        db.execute("UPDATE ledger SET quantity=9 WHERE reason='退差价'")
        must_fail(lambda: audit(db), "不符")
    with closing(connect()) as db:
        initialize(db)
        place(db, "alice", "sell", 99, 1, "slow")
        place(db, "alice", "sell", 90, 1, "first")
        place(db, "alice", "sell", 90, 1, "second")
        place(db, "bob", "buy", 100, 3, "take")
        ids = [row[0] for row in db.execute("SELECT maker FROM trades ORDER BY tid")]
        require(ids == ["first", "second", "slow"], "多笔撮合的价格或时间顺序错误")
        place(db, "bob", "buy", 80, 2, "bid")
        place(db, "alice", "sell", 75, 1, "hit")
        require(balances(db)["bob.hold", "POINT"] == 80, "买单剩余冻结错误")
        cancel(db, "bob", "bid")
        audit(db)
        with db:
            db.execute("BEGIN IMMEDIATE")
            place(db, "bob", "sell", 100, 1, "own")
        try:
            with db:
                db.execute("BEGIN IMMEDIATE")
                place(db, "bob", "buy", 100, 1, "self")
        except ValueError as error:
            require("自己" in str(error), "自成交错误类型不符")
        else:
            raise ValueError("未拒绝自成交")
        require(not db.execute("SELECT 1 FROM orders WHERE oid='self'").fetchone(), "未回滚自成交")
        audit(db)
    with closing(connect()) as db:
        initialize(db)
        deposit_demo(db)
    with closing(connect()) as db:
        init_dex(db)
        require(quote(*reserves(db), 2) == 199, "初始报价错误")
        dex_demo(db)
        require(reserves(db) == (1010, 99013), "兑换后池子储备错误")
        snapshot = list(db.iterdump())
        swap(db, 10, 980, "swap-1")
        must_fail(lambda: swap(db, 11, 980, "swap-1"), "兑换编号")
        must_fail(lambda: swap(db, 10, 980, "stale"), "低于")
        must_fail(lambda: swap(db, 91, 1, "excess"), "不足")
        require(snapshot == list(db.iterdump()), "兑换重试或失败修改了资金池")
        swap(db, 10, 950, "swap-2")
        reserves(db)
        db.execute("UPDATE swaps SET y=y+1 WHERE sid='swap-1'")
        must_fail(lambda: reserves(db), "不符")
    return ["现货测试通过  成交顺序、剩余冻结、退款、撤单、幂等、余额、自成交回滚、续读、对账。",
            "模拟充值测试通过  重组后重新确认，重复事件只入账一次。",
            "兑换测试通过  整数报价、最低到账保护、幂等、余额、连续兑换与回执复算。"]


def positive(text):
    if not re.fullmatch(r"[1-9][0-9]{0,6}", text) or int(text) > 1000000:
        raise argparse.ArgumentTypeError("请输入 1 至 1000000 的十进制整数，不带前导零。")
    return int(text)


def identifier(text):
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]{0,31}", text):
        raise argparse.ArgumentTypeError("编号须以字母或数字开头，只含英文字母、数字、-、_，最多 32 位。")
    return text


def parse_args(argv):
    parser = argparse.ArgumentParser(prog="交易所演练", allow_abbrev=False,
                                     description="仅本机模拟。无参数时运行 demo。")
    parser.add_argument("--batch", action="store_true", help="放在最前，按给定子命令自动执行")
    parser.add_argument("--lab", help="指定持久练习名，默认 default")
    subs = parser.add_subparsers(dest="command", required=True)
    for name, detail in (
        ("check", "显示本机解释器及 SQLite 版本"), ("test", "运行内存测试"),
        ("demo", "内存现货演示"), ("deposit-demo", "内存充值确认演示"),
        ("init", "初始化现货练习"), ("balances", "显示可用及冻结余额"),
        ("book", "显示未成交挂单"), ("trades", "查询成交"),
        ("ledger", "逐笔查看流水"), ("audit", "重算并核对余额与事件"),
        ("dex-demo", "内存池子兑换演示"), ("dex-init", "初始化兑换练习"),
        ("pool", "查询储备和个人余额"), ("receipts", "查看模拟兑换回执")
    ):
        subs.add_parser(name, help=detail)
    order = subs.add_parser("place", help="挂单，依次填写用户、方向、单价、数量、订单号")
    order.add_argument("user", choices=USERS)
    order.add_argument("side", choices=("sell", "buy"))
    order.add_argument("price", type=positive)
    order.add_argument("amount", type=positive)
    order.add_argument("oid", type=identifier)
    undo = subs.add_parser("cancel", help="撤单，依次填写用户、订单号")
    undo.add_argument("user", choices=USERS)
    undo.add_argument("oid", type=identifier)
    events = subs.add_parser("events", help="输出游标之后的事件，0 从头开始")
    events.add_argument("cursor", type=int)
    pricing = subs.add_parser("quote", help="按 DEMO 的输入量估算可得 POINT")
    pricing.add_argument("amount", type=positive)
    exchange = subs.add_parser("swap", help="兑换，依次填写输入量、最低到账量、兑换编号")
    exchange.add_argument("amount", type=positive)
    exchange.add_argument("minimum", type=positive)
    exchange.add_argument("oid", type=identifier)
    args = parser.parse_args(argv or ["demo"])
    if args.lab is not None:
        require(re.fullmatch(r"[a-z0-9][a-z0-9_-]{0,31}", args.lab),
                "练习名限小写字母、数字、-、_，首位为小写字母或数字，最多 32 位。")
        require(args.command not in ("check", "test", "demo", "deposit-demo", "dex-demo"),
                "演示和测试使用内存，请去掉 --lab。")
    else:
        args.lab = "default"
    if args.command == "events":
        require(0 <= args.cursor < 2**63, "游标须是 0 到 9223372036854775807 之间的整数。")
    return args


def run(args):
    if args.command == "check":
        return [f"环境检查通过  Python {sys.version.split()[0]}  SQLite {sqlite3.sqlite_version}",
                f"解释器  {sys.executable}", "内存数据库读写正常。"]
    if args.command == "test":
        return self_test()
    if args.command in ("demo", "deposit-demo", "dex-demo"):
        with closing(connect()) as db:
            if args.command == "dex-demo":
                init_dex(db)
                return dex_demo(db)
            initialize(db)
            return deposit_demo(db) if args.command == "deposit-demo" else cex_demo(db)
    return persistent_action(args)


try:
    for line in run(parse_args(sys.argv[2:])):
        print(line)
except (ValueError, KeyError, OSError, sqlite3.Error) as error:
    print(f"操作未完成  {error}", file=sys.stderr)
    sys.exit(1)
except KeyboardInterrupt:
    sys.exit(130)
PYTHON_LAB
}
# 用独立日志保留结果，避免将提示混入 JSON 行。
record_lab_output() {
  local code=0 output=""
  output="$(run_lab "$@" 2>&1)" || code=$?
  if [[ -n "$output" ]]; then
    if (( code == 0 )); then
      print -r -- "$output" || exit 1
    else
      print -ru2 -- "$output"
    fi
    print -r -- "$output" >> "$LOG_FILE" || exit 1
  fi
  print -r -- "退出码  $code" >> "$LOG_FILE" || exit 1
  if (( code == 0 )); then
    print -ru2 -- "${GREEN}执行完成  退出码 0${RESET}"
  else
    print -ru2 -- "${RED}请查看本轮日志  退出码 $code${RESET}"
  fi
  return "$code"
}
# 先说明影响，确认或显式选择自动化后再运行。
main() {
  show_script_intro_and_wait "$@" # 说明本地范围和取消方式。
  initialize_runtime # 建立私有日志，确认练习目录基准。
  find_python # 选择已能运行 sqlite3 的解释器。
  record_lab_output "$@" # 传递子命令及真实退出码。
}

main "$@"
