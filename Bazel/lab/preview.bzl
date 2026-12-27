"""为 macOS / Linux 上的演示和测试生成两个小程序。"""

def _program(ctx, files, command):
    # 固定运行时文件名，使程序不依赖工作区路径和主仓名称。
    executable = ctx.actions.declare_file(ctx.label.name)
    ctx.actions.write(
        output = executable,
        content = """#!/bin/sh
set -eu
cd "${TEST_SRCDIR:-${RUNFILES_DIR:-$0.runfiles}}"
""" + command + "\n",
        is_executable = True,
    )
    return [DefaultInfo(
        executable = executable,
        runfiles = ctx.runfiles(root_symlinks = files),
    )]

def _show_impl(ctx):
    return _program(ctx, {"actual.txt": ctx.file.src}, "exec cat actual.txt")

def _test_impl(ctx):
    return _program(ctx, {
        "actual.txt": ctx.file.src,
        "expected.txt": ctx.file.expected,
    }, "exec diff -u expected.txt actual.txt")

show_preview = rule(
    implementation = _show_impl,
    attrs = {"src": attr.label(allow_single_file = True, mandatory = True)},
    executable = True,
)

preview_test = rule(
    implementation = _test_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "expected": attr.label(allow_single_file = True, mandatory = True),
    },
    test = True,
)
