#requires -Version 5.1
<#
【WindowsOS】交易所演练.ps1 | Jobs 本地 CEX 与 DEX 教学
Created by Jobs on 2026年12月28日，星期一.
.SYNOPSIS
双击同名 .cmd 进行现货演练，或用 --batch check / test / demo / dex-demo / deposit-demo。
.DESCRIPTION
仅在本机使用虚构的 DEMO 和 POINT。init 和 dex-init 分别在脚本旁的 .lab 建立练习库。
需要带 sqlite3 的 Python 3.9 或更高版本。日志写入系统临时目录。全程无网络和系统安装。
.EXAMPLE
& '.\【WindowsOS】交易所演练.cmd' --batch --lab lesson2 init
#>

# 不用高级参数绑定，原样保留 Python 的 --batch、--lab 和位置参数。
$script:LabArguments = [string[]]@($args)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:WindowsHost = [Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT
$script:Utf8 = [Text.UTF8Encoding]::new($false)
$script:Log = $null
$script:Status = 1
$script:Color = $false
$script:Intro = @'
【WindowsOS】交易所演练.ps1  ·  DEMO / POINT
1、双击演示挂单、撮合和对账。dex-demo 演示池子兑换，deposit-demo 演示充值确认。
2、仅模拟虚构资产，不联网、不安装软件。init 和 dex-init 在脚本旁的 .lab 里分别建库。
3、Ctrl+C 可停止。明确指定 --batch 时直接执行。纯文本日志写入系统临时目录。
'@

# BEGIN JOBS_TERMINAL_STYLE_V1 - session-only colors; no profile or registry changes.
function New-JobsTerminalStyleState {
    if ($PSVersionTable.PSVersion.Major -lt 5) { return @{ JobsTerminalPlainFallback = $true; Before = @{} } }
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or $Host.Name -ne 'ConsoleHost') { return $null }
    if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected -or [Console]::IsErrorRedirected) { return $null }
    if ((Test-Path Env:NO_COLOR) -or $env:TERM -ieq 'dumb' -or $env:PLAIN_OUTPUT -eq '1') { return $null }
    foreach ($key in [Environment]::GetEnvironmentVariables().Keys) {
        if ([string]$key -match '^(?i:SOURCE_?TREE)') { return $null }
    }
    if (-not ('Jobs.TerminalStyleV1.Native' -as [type])) {
        try {
        Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
namespace Jobs.TerminalStyleV1 {
    public static class Native {
        [StructLayout(LayoutKind.Explicit, Size=20, CharSet=CharSet.Unicode)]
        public struct InputRecord {
            [FieldOffset(0)] public ushort Kind;
            [FieldOffset(4)] public int Down;
            [FieldOffset(8)] public ushort Repeat;
            [FieldOffset(10)] public ushort Key;
            [FieldOffset(12)] public ushort Scan;
            [FieldOffset(14)] public char Character;
            [FieldOffset(16)] public uint Modifiers;
        }
        [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n);
        [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
        [DllImport("kernel32.dll")] static extern bool GetConsoleMode(IntPtr h, out uint mode);
        [DllImport("kernel32.dll")] static extern bool SetConsoleMode(IntPtr h, uint mode);
        [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint milliseconds);
        [DllImport("kernel32.dll")] static extern bool GetNumberOfConsoleInputEvents(IntPtr h, out uint count);
        [DllImport("kernel32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)] static extern bool ReadConsoleInputW(IntPtr h, [Out] InputRecord[] records, uint count, out uint read);
        [DllImport("kernel32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)] static extern bool WriteConsoleInputW(IntPtr h, InputRecord[] records, uint count, out uint written);
        const string OwnerName = "JOBS_TERMINAL_STYLE_WINDOWS_OWNER";
        static readonly string[] Keys = { "10", "11", "4;0", "4;1", "4;2", "4;3", "4;4", "4;5", "4;6", "4;7", "4;8", "4;9", "4;10", "4;11", "4;12", "4;13", "4;14", "4;15" };
        static readonly string[] Hex = { "000000", "ff5f56", "5fd787", "ffd75f", "5fafff", "d787ff", "5fd7ff", "eeeeee", "9e9e9e", "ff8787", "87ffaf", "ffff87", "87bfff", "ffafff", "afffff", "ffffff" };
        static readonly Regex Reply = new Regex("\\x1b\\](?<key>10|11|4;[0-9]{1,2});(?<rgb>rgb:[0-9a-f]{1,4}/[0-9a-f]{1,4}/[0-9a-f]{1,4})(?:\\x07|\\x1b\\\\)", RegexOptions.IgnoreCase);
        public sealed class State {
            public IntPtr Input, Output;
            public uint OutputMode;
            public ConsoleColor Foreground, Background;
            public Dictionary<string,string> Original, Applied;
            public string Owner, PreviousOwner, Recovery;
            public bool Active, ModeChanged, Fallback;
            public Dictionary<string,string> EnvironmentBefore = new Dictionary<string,string>();
        }
        static string Escape(string key, string value) { return "\x1b]" + key + ";" + value + "\x07"; }
        static string Rgb(string hex) { return "rgb:" + hex.Substring(0,2) + "/" + hex.Substring(2,2) + "/" + hex.Substring(4,2); }
        static string Normal(string rgb) {
            string[] parts = rgb.Substring(4).Split('/');
            for (int n=0; n<3; n++) {
                int maximum = (1 << (4 * parts[n].Length)) - 1;
                int value = Convert.ToInt32(parts[n],16);
                parts[n] = ((value * 65535L + maximum/2) / maximum).ToString("x4");
            }
            return String.Join("/",parts);
        }
        // Preserve unrelated key/window records instead of consuming user input during color queries.
        static Dictionary<string,string> Query(State state) {
            uint pending;
            if (!GetNumberOfConsoleInputEvents(state.Input,out pending) || pending != 0) { return null; }
            StringBuilder commands = new StringBuilder();
            foreach (string key in Keys) { commands.Append(Escape(key,"?")); }
            Console.Write(commands.ToString());
            List<InputRecord> records = new List<InputRecord>();
            List<int> characterIndices = new List<int>();
            StringBuilder text = new StringBuilder();
            Dictionary<string,string> result = new Dictionary<string,string>();
            Stopwatch timer = Stopwatch.StartNew();
            try {
                while (timer.ElapsedMilliseconds < 600) {
                    if (result.Count == Keys.Length && GetNumberOfConsoleInputEvents(state.Input,out pending) && pending == 0) { break; }
                    if (WaitForSingleObject(state.Input,20) != 0) { continue; }
                    InputRecord[] item = new InputRecord[1]; uint read;
                    if (!ReadConsoleInputW(state.Input,item,1,out read) || read != 1) { break; }
                    int index = -1;
                    if (item[0].Kind == 1 && item[0].Character != '\0') {
                        if (item[0].Down != 0) { index = text.Length; text.Append(item[0].Character); }
                        else if (text.Length != 0 && text[text.Length-1] == item[0].Character) { index = text.Length-1; }
                    }
                    records.Add(item[0]); characterIndices.Add(index);
                    foreach (Match match in Reply.Matches(text.ToString())) {
                        string key = match.Groups["key"].Value;
                        if (Array.IndexOf(Keys,key) >= 0) { result[key] = match.Groups["rgb"].Value; }
                    }
                }
            } finally {
                bool[] used = new bool[text.Length];
                foreach (Match match in Reply.Matches(text.ToString())) {
                    for (int n=match.Index; n<match.Index+match.Length; n++) { used[n] = true; }
                }
                List<InputRecord> replay = new List<InputRecord>();
                for (int n=0; n<records.Count; n++) {
                    int index = characterIndices[n];
                    if (index < 0 || !used[index]) { replay.Add(records[n]); }
                }
                if (replay.Count != 0) {
                    uint written;
                    if (!WriteConsoleInputW(state.Input,replay.ToArray(),(uint)replay.Count,out written) || written != replay.Count) {
                        Console.Error.WriteLine("[Jobs] Could not replay terminal input; color protection is unavailable.");
                        result.Clear();
                    }
                }
            }
            return result.Count == Keys.Length ? result : null;
        }
        static void Plain(State state) {
            foreach (string key in new string[] { "NO_COLOR", "PLAIN_OUTPUT", "FORCE_COLOR", "CLICOLOR", "ANSI_COLORS_DISABLED" }) {
                state.EnvironmentBefore[key] = Environment.GetEnvironmentVariable(key);
                Environment.SetEnvironmentVariable(key, key == "FORCE_COLOR" || key == "CLICOLOR" ? "0" : "1");
            }
            state.Fallback = true;
        }
        public static void Enter(State state) {
            try {
                state.Input = GetStdHandle(-10); state.Output = GetStdHandle(-11);
                uint inputMode;
                if (!GetConsoleMode(state.Input,out inputMode) || !GetConsoleMode(state.Output,out state.OutputMode)) { Plain(state); return; }
                IntPtr window = GetConsoleWindow();
                if (window == IntPtr.Zero) { Plain(state); return; }
                string identity = window.ToInt64().ToString("x");
                state.PreviousOwner = Environment.GetEnvironmentVariable(OwnerName);
                if (!String.IsNullOrEmpty(state.PreviousOwner)) {
                    string[] owner = state.PreviousOwner.Split(':');
                    int pid; long started;
                    if (owner.Length == 3 && owner[0] == identity && Int32.TryParse(owner[1],out pid) && Int64.TryParse(owner[2],out started)) {
                        try { if (Process.GetProcessById(pid).StartTime.ToUniversalTime().Ticks == started) { return; } } catch {}
                    }
                }
                state.Foreground = Console.ForegroundColor; state.Background = Console.BackgroundColor;
                if ((state.OutputMode & 4) == 0) {
                    if (!SetConsoleMode(state.Output,state.OutputMode | 4)) { Plain(state); return; }
                    state.ModeChanged = true;
                }
                state.Original = Query(state);
                if (state.Original == null) { Restore(state); Plain(state); return; }
                state.Applied = new Dictionary<string,string>();
                state.Applied["10"] = "rgb:ff/ff/ff"; state.Applied["11"] = "rgb:00/00/00";
                for (int n=0; n<16; n++) { state.Applied["4;"+n] = Rgb(Hex[n]); }
                StringBuilder restore = new StringBuilder();
                foreach (string key in Keys) { restore.Append(Escape(key,state.Original[key])); }
                string encoded = Convert.ToBase64String(Encoding.UTF8.GetBytes(restore.ToString()));
                state.Recovery = Path.Combine(Path.GetTempPath(),"JobsTerminalStyle-"+Process.GetCurrentProcess().Id+"-"+Guid.NewGuid().ToString("N")+".ps1");
                string manual = "# Restore only the session colors saved by this Jobs script.\r\n"+
                    "if ([Console]::IsOutputRedirected) { throw 'Run in the original console.' }\r\n"+
                    "Add-Type -Namespace Jobs -Name RecoveryConsole -MemberDefinition '[System.Runtime.InteropServices.DllImport(\"kernel32.dll\")] public static extern System.IntPtr GetStdHandle(int n); [System.Runtime.InteropServices.DllImport(\"kernel32.dll\")] public static extern bool GetConsoleMode(System.IntPtr h, out uint m); [System.Runtime.InteropServices.DllImport(\"kernel32.dll\")] public static extern bool SetConsoleMode(System.IntPtr h, uint m);'\r\n"+
                    "$h = [Jobs.RecoveryConsole]::GetStdHandle(-11); [uint32]$m = 0\r\n"+
                    "if (-not [Jobs.RecoveryConsole]::GetConsoleMode($h, [ref]$m)) { throw 'Run in the original console.' }\r\n"+
                    "try {\r\nif (-not [Jobs.RecoveryConsole]::SetConsoleMode($h, ($m -bor 4))) { throw 'Cannot enable terminal recovery.' }\r\n"+
                    "[Console]::Write([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('"+encoded+"')))\r\n"+
                    "[Console]::ForegroundColor = [ConsoleColor]"+((int)state.Foreground)+"\r\n"+
                    "[Console]::BackgroundColor = [ConsoleColor]"+((int)state.Background)+"\r\n"+
                    "[Console]::Write([string][char]27 + '[39;49m')\r\n"+
                    "} finally { [void][Jobs.RecoveryConsole]::SetConsoleMode($h, $m) }\r\n";
                File.WriteAllText(state.Recovery,manual,new UTF8Encoding(false));
                state.Owner = identity+":"+Process.GetCurrentProcess().Id+":"+Process.GetCurrentProcess().StartTime.ToUniversalTime().Ticks;
                Environment.SetEnvironmentVariable(OwnerName,state.Owner);
                state.Active = true;
                foreach (string key in Keys) { Console.Write(Escape(key,state.Applied[key])); }
                Console.ForegroundColor = ConsoleColor.White; Console.BackgroundColor = ConsoleColor.Black;
                Dictionary<string,string> check = Query(state);
                foreach (string key in Keys) {
                    if (check == null || Normal(check[key]) != Normal(state.Applied[key])) { Restore(state); Plain(state); return; }
                }
            } catch (Exception error) {
                Restore(state); Plain(state);
                Console.Error.WriteLine("[Jobs] Terminal style unavailable: " + error.Message);
            }
        }
        public static void Restore(State state) {
            if (state == null) { return; }
            try {
                if (state.Active) {
                    Dictionary<string,string> current = Query(state);
                    bool complete = current != null;
                    if (current != null) {
                        bool restoreForeground = Console.ForegroundColor == ConsoleColor.White && Normal(current["10"]) == Normal(state.Applied["10"]) && Normal(current["4;15"]) == Normal(state.Applied["4;15"]);
                        bool restoreBackground = Console.BackgroundColor == ConsoleColor.Black && Normal(current["11"]) == Normal(state.Applied["11"]) && Normal(current["4;0"]) == Normal(state.Applied["4;0"]);
                        foreach (string key in Keys) {
                            if (Normal(current[key]) == Normal(state.Applied[key])) { Console.Write(Escape(key,state.Original[key])); }
                            else if (Normal(current[key]) != Normal(state.Original[key])) {
                                complete = false; Console.Error.WriteLine("[Jobs] Kept a concurrent color change: " + key);
                            }
                        }
                        if (restoreForeground) { Console.ForegroundColor = state.Foreground; Console.Write("\x1b[39m"); }
                        if (restoreBackground) { Console.BackgroundColor = state.Background; Console.Write("\x1b[49m"); }
                    }
                    if (complete) {
                        Dictionary<string,string> check = Query(state);
                        foreach (string key in Keys) { if (check == null || Normal(check[key]) != Normal(state.Original[key])) { complete = false; } }
                    }
                    if (complete) { File.Delete(state.Recovery); }
                    else { Console.Error.WriteLine("[Jobs] Color restore needs review. Manual recovery: powershell -NoProfile -File \""+state.Recovery+"\""); }
                }
            } catch (Exception error) {
                Console.Error.WriteLine("[Jobs] Color restore failed: "+error.Message+"; recovery: "+state.Recovery);
            } finally {
                if (state.Owner != null && Environment.GetEnvironmentVariable(OwnerName) == state.Owner) { Environment.SetEnvironmentVariable(OwnerName,state.PreviousOwner); }
                state.Active = false;
                uint currentMode;
                if (state.ModeChanged && GetConsoleMode(state.Output,out currentMode) && currentMode == (state.OutputMode | 4)) { SetConsoleMode(state.Output,state.OutputMode); }
                state.ModeChanged = false;
                if (state.Fallback) {
                    foreach (KeyValuePair<string,string> pair in state.EnvironmentBefore) {
                        string applied = pair.Key == "FORCE_COLOR" || pair.Key == "CLICOLOR" ? "0" : "1";
                        if (Environment.GetEnvironmentVariable(pair.Key) == applied) { Environment.SetEnvironmentVariable(pair.Key,pair.Value); }
                    }
                    state.Fallback = false;
                }
            }
        }
    }
}
'@
        } catch {
            [Console]::Error.WriteLine('[Jobs] Terminal style setup failed; using plain output: ' + $_.Exception.Message)
            return @{ JobsTerminalPlainFallback = $true; Before = @{} }
        }
    }
    return New-Object Jobs.TerminalStyleV1.Native+State
}
# Guard setup is optional; failure keeps business behavior and the user's original terminal settings.
function Start-JobsTerminalStyle {
    param($State)
    if ($State -is [Collections.IDictionary] -and $State.Contains('JobsTerminalPlainFallback')) {
        foreach ($key in @('NO_COLOR', 'PLAIN_OUTPUT', 'FORCE_COLOR', 'CLICOLOR', 'ANSI_COLORS_DISABLED')) {
            $State.Before[$key] = [Environment]::GetEnvironmentVariable($key)
            [Environment]::SetEnvironmentVariable($key, $(if (@('FORCE_COLOR', 'CLICOLOR') -contains $key) { '0' } else { '1' }))
        }
        return
    }
    if ($null -ne $State) { [Jobs.TerminalStyleV1.Native]::Enter($State) }
}
# A finally block also runs for script exit and Ctrl+C; direct .NET calls avoid stopped pipelines.
function Stop-JobsTerminalStyle {
    param($State)
    if ($State -is [Collections.IDictionary] -and $State.Contains('JobsTerminalPlainFallback')) {
        foreach ($key in $State.Before.Keys) {
            $applied = if (@('FORCE_COLOR', 'CLICOLOR') -contains $key) { '0' } else { '1' }
            if ([Environment]::GetEnvironmentVariable($key) -ceq $applied) { [Environment]::SetEnvironmentVariable($key, $State.Before[$key]) }
        }
        return
    }
    if ($null -ne $State) { [Jobs.TerminalStyleV1.Native]::Restore($State) }
}
# END JOBS_TERMINAL_STYLE_V1

# 重定向时按 UTF-8 写出原始字节，交互控制台使用宿主的 Unicode 输出。
function Write-LabText {
    param([string]$Text, [switch]$Result, [ConsoleColor]$Color = 'White')
    if ($Text.Length -eq 0) { return }
    $redirected = if ($Result) { [Console]::IsOutputRedirected } else { [Console]::IsErrorRedirected }
    if ($redirected) {
        $stream = if ($Result) { [Console]::OpenStandardOutput() } else { [Console]::OpenStandardError() }
        $bytes = $script:Utf8.GetBytes($Text)
        $stream.Write($bytes, 0, $bytes.Length)
        $stream.Flush()
    } elseif (!$Result -and [Console]::IsOutputRedirected) {
        # 只有 stdout 被重定向时，Host.UI.Write 也会误写入事件文件。
        [Console]::Error.Write($Text)
    } elseif ($script:Color -and !$Result) {
        $Host.UI.Write($Color, [Console]::BackgroundColor, $Text)
    } else {
        $Host.UI.Write($Text)
    }
}

function Write-LabStatus {
    param([string]$Message, [ConsoleColor]$Color = 'Green')
    Write-LabText -Text ($Message + [Environment]::NewLine) -Color $Color
    if ($null -ne $script:Log) { $script:Log.WriteLine($Message) }
}

# 真正的空回车才确认，Ctrl+C 和终端结束键取消。任何退出都恢复原先的按键处理。
function Confirm-LabRun {
    Write-LabStatus $script:Intro
    if ($script:LabArguments.Count -gt 0 -and
        $script:LabArguments[0] -cin @('--batch', '--help', '-h')) { return $true }
    if ([Console]::IsInputRedirected -or [Console]::IsErrorRedirected) {
        $script:Status = 2
        Write-LabStatus '请在终端确认，自动化请显式指定 --batch 和子命令。' Red
        return $false
    }
    $oldControl = [Console]::TreatControlCAsInput
    try {
        [Console]::TreatControlCAsInput = $true
        while ($true) {
            Write-LabStatus '按空回车继续，Ctrl+C 取消。' Red
            $hasText = $false
            while ($true) {
                $key = [Console]::ReadKey($true)
                if ([int]$key.KeyChar -in @(3, 4, 26)) {
                    $script:Status = 130
                    Write-LabStatus '已取消，退出码 130。' Red
                    return $false
                }
                if ($key.Key -eq [ConsoleKey]::Enter) {
                    if (!$hasText) { return $true }
                    break
                }
                $hasText = $true
            }
        }
    } finally {
        [Console]::TreatControlCAsInput = $oldControl
    }
}

# 每次确认后创建一份新日志。控制台的颜色和事件提示不进入业务输出流。
function Start-LabLog {
    $name = '交易所演练.log.' + [Guid]::NewGuid().ToString('N')
    $path = [IO.Path]::Combine([IO.Path]::GetTempPath(), $name)
    $file = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::Read)
    try {
        $script:Log = [IO.StreamWriter]::new($file, $script:Utf8)
        $script:Log.AutoFlush = $true
        $script:Log.WriteLine($script:Intro)
        Write-LabStatus ('日志  ' + $path)
    } catch {
        $file.Dispose()
        $script:Log = $null
        throw
    }
}

# 子进程的启动参数只有固定开关。脚本走 UTF-8 标准输入，用户参数走子进程专属的 JSON。
function Invoke-LabPython {
    param([string]$Program, [string]$Source, [switch]$Probe)
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $Program
    $info.Arguments = '-I -B -X utf8 -'
    if ([IO.Path]::GetFileName($Program) -ieq 'py.exe') { $info.Arguments = '-3 ' + $info.Arguments }
    $info.UseShellExecute = $false
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    if ($info.PSObject.Properties['StandardInputEncoding']) { $info.StandardInputEncoding = $script:Utf8 }
    $info.StandardOutputEncoding = $script:Utf8
    $info.StandardErrorEncoding = $script:Utf8
    $info.EnvironmentVariables.Remove('PYLAUNCHER_ALLOW_INSTALL')
    $info.EnvironmentVariables.Remove('PYLAUNCHER_ALWAYS_INSTALL')
    $info.EnvironmentVariables['PYTHON_MANAGER_AUTOMATIC_INSTALL'] = 'false'
    if (!$Probe) {
        $items = [string[]](@($PSScriptRoot) + $script:LabArguments)
        $info.EnvironmentVariables['JOBS_LAB_ARGUMENTS'] = ConvertTo-Json -InputObject $items -Compress
    }
    $child = [Diagnostics.Process]::new()
    $child.StartInfo = $info
    try {
        if (!$child.Start()) { throw '无法启动解释器。' }
        $output = $child.StandardOutput.ReadToEndAsync()
        $errors = $child.StandardError.ReadToEndAsync()
        $bytes = $script:Utf8.GetBytes($Source + [Environment]::NewLine)
        # Windows PowerShell 5.1 没有 StandardInputEncoding，直接写字节避免使用本机代码页。
        $child.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
        $child.StandardInput.Close()
        if ($Probe -and !$child.WaitForExit(10000)) {
            $child.Kill()
            throw '解释器探测超时。'
        }
        $child.WaitForExit()
        $code = $child.ExitCode
        if ($code -eq -1073741510) { $code = 130 }
        return [pscustomobject]@{ Code = $code; Output = $output.Result; Errors = $errors.Result }
    } finally {
        $child.Dispose()
    }
}

# 跳过 WindowsApps 商店别名，兼顾 PATH、传统 py 启动器和已安装的用户级 Python。
function Get-LabPythonCandidates {
    $names = if ($script:WindowsHost) { @('python.exe', 'python3.exe', 'py.exe') } else { @('python3', 'python') }
    foreach ($name in $names) {
        foreach ($command in Get-Command -Name $name -CommandType Application -All -ErrorAction SilentlyContinue) {
            if ($command.Source -notmatch '(?i)[\\/]WindowsApps[\\/]') { $command.Source }
        }
    }
    if (!$script:WindowsHost) { return }
    foreach ($key in @('HKCU:\Software\Python\PythonCore', 'HKLM:\Software\Python\PythonCore',
                      'HKLM:\Software\WOW6432Node\Python\PythonCore')) {
        foreach ($version in Get-ChildItem -LiteralPath $key -ErrorAction SilentlyContinue) {
            $install = Get-Item -LiteralPath ($version.PSPath + '\InstallPath') -ErrorAction SilentlyContinue
            if ($null -eq $install) { continue }
            $exe = $install.GetValue('ExecutablePath')
            if (!$exe -and $install.GetValue('')) { $exe = [IO.Path]::Combine($install.GetValue(''), 'python.exe') }
            if ($exe) { $exe }
        }
    }
    foreach ($folder in @("$env:LOCALAPPDATA\Programs\Python", "$env:LOCALAPPDATA\Python",
                          $env:ProgramFiles, $env:ProgramW6432)) {
        if (!$folder) { continue }
        foreach ($dir in Get-ChildItem -LiteralPath $folder -Filter 'Python*' -Directory -ErrorAction SilentlyContinue) {
            [IO.Path]::Combine($dir.FullName, 'python.exe')
        }
    }
}

function Find-LabPython {
    $probe = @'
import sys
if sys.version_info < (3, 9):
    sys.exit(7)
import sqlite3
db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE probe(n INTEGER)")
db.execute("INSERT INTO probe VALUES (1)")
if db.execute("SELECT n FROM probe").fetchone() != (1,):
    sys.exit(8)
print(sys.executable)
'@
    $reason = '未找到可用的本机 Python。'
    foreach ($candidate in Get-LabPythonCandidates | Select-Object -Unique) {
        if ($candidate -match '^(?:\\\\|//)' -or $candidate -match '(?i)[\\/]WindowsApps[\\/]' -or
            ![IO.Path]::IsPathRooted($candidate) -or ![IO.File]::Exists($candidate)) { continue }
        try {
            $result = Invoke-LabPython -Program $candidate -Source $probe -Probe
            $exe = $result.Output.TrimEnd()
            if ($result.Code -eq 0 -and [IO.Path]::IsPathRooted($exe) -and [IO.File]::Exists($exe)) {
                return $exe
            }
            if ($result.Code -eq 7) { $reason = '发现的 Python 版本过低。' }
            elseif ($result.Code -eq 8 -or $result.Errors -match 'sqlite3') { $reason = 'SQLite 导入或读写检查失败。' }
            else { $reason = 'Python 未能通过启动检查。' }
        } catch {
            $reason = 'Python 启动失败或探测超时。'
        }
        $script:Log.WriteLine($reason + '  ' + $candidate)
    }
    throw ($reason + '请准备带 sqlite3 的 Python 3.9 或更高版本，再执行 --batch check。')
}

# 与 Mac 版共用相同的撮合、对账和资金池算法，整包可单独复制。
$script:LabSource = @'
import argparse
import json
import os
import re
import sqlite3
import stat
import sys
from collections import Counter
from contextlib import closing
from pathlib import Path

sys.argv = ["-"] + json.loads(os.environ.pop("JOBS_LAB_ARGUMENTS"))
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


def local_path_info(path):
    """不能把账本、日志或练习目录重定向到其他位置。"""
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    require(not stat.S_ISLNK(info.st_mode) and
            not (getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT),
            f"{path.name} 不能是符号链接、目录联接或其他重解析点。")
    return info


def check_location(lab):
    require(not re.fullmatch(r"con|prn|aux|nul|(?:com|lpt)[0-9]", lab),
            "该练习名是 Windows 保留设备名，请改用 lesson2 一类名称。")
    if os.name != "nt":
        return
    import ctypes
    require(re.fullmatch(r"[A-Za-z]:", HOME.drive) and
            ctypes.windll.kernel32.GetDriveTypeW(HOME.anchor) in (2, 3, 6),
            "请在本机可写目录运行，练习库不使用网络路径或映射网络驱动器。")
    for parent in reversed(HOME.parents):
        local_path_info(parent)
    local_path_info(HOME)


def persistent_action(args):
    """默认不建库。只有显式初始化才能创建新练习，已有文件先核对归属和结构版本。"""
    dex = args.command in DEX_COMMANDS
    initialization = "dex-init" if dex else "init"
    check_location(args.lab)
    folder = HOME / ".lab"
    file = folder / (args.lab + (".dex.sqlite3" if dex else ".sqlite3"))
    local_path_info(folder)
    if args.command == initialization:
        folder.mkdir(mode=0o700, exist_ok=True)
    require(folder.is_dir(), f"未找到练习，请先执行 {initialization}。")
    require(os.name == "nt" or (folder.stat().st_uid == os.getuid() and not (folder.stat().st_mode & 0o022)),
            "请使用自己拥有且仅自己可写的练习目录。")
    for suffix in ("", "-wal", "-journal", "-shm"):
        entry = file.with_name(file.name + suffix)
        info = local_path_info(entry)
        if info is not None:
            require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and
                    (os.name == "nt" or info.st_uid == os.getuid()),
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
'@

function Invoke-LabMain {
    if (!(Confirm-LabRun)) { return }
    Start-LabLog
    $program = Find-LabPython
    $result = Invoke-LabPython -Program $program -Source $script:LabSource
    $script:Status = $result.Code
    if ($result.Output) {
        Write-LabText -Text $result.Output -Result
        $script:Log.Write($result.Output)
    }
    if ($result.Errors) {
        Write-LabText -Text $result.Errors -Color Red
        $script:Log.Write($result.Errors)
    }
    if ($script:Status -eq 0) {
        Write-LabStatus '执行完成  退出码 0'
    } else {
        Write-LabStatus ('请查看本轮日志  退出码 ' + $script:Status) Red
    }
}

$style = $null
try {
    if ($MyInvocation.InvocationName -ne '.' -and $env:IS_SOURCETREE_RUNTIME -ne '1' -and $env:TERM) {
        $style = New-JobsTerminalStyleState
        Start-JobsTerminalStyle $style
        $script:Color = $null -ne $style -and $style -isnot [Collections.IDictionary] -and $style.Active
    }
    Invoke-LabMain
} catch [Management.Automation.PipelineStoppedException] {
    $script:Status = 130
} catch {
    if ($script:Status -eq 0) { $script:Status = 1 }
    Write-LabStatus ('操作未完成  ' + $_.Exception.Message + '  退出码 ' + $script:Status) Red
} finally {
    try {
        if ($null -ne $script:Log) { $script:Log.Dispose() }
    } finally {
        Stop-JobsTerminalStyle $style
    }
}
exit $script:Status
