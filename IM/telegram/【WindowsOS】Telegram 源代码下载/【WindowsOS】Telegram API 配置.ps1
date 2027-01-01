#requires -Version 5.1
<#
.SYNOPSIS
【WindowsOS】Telegram API 配置.ps1 | Jobs
Created by Jobs on 2026年12月27日，星期日.
在 Windows 上配置 Telegram API，从源码编译 Android 模拟器应用或另存供 Mac 导入的 JSON。双击同名 cmd，或使用 -Help。
.DESCRIPTION
经确认打开官方网页，由本人登录和申请应用。只在交互终端读取 API ID 和 API Hash。
配置保存在当前用户的本地应用数据目录。构建需要受信任的官方 Android 工程和本机工具链，安装前另行确认。
#>
[CmdletBinding()]
param([switch]$Help)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:Portal = 'https://my.telegram.org/apps'
$script:Interactive = $Host.Name -eq 'ConsoleHost' -and
    ![Console]::IsInputRedirected -and ![Console]::IsOutputRedirected
$script:Color = $script:Interactive -and !(Test-Path Env:NO_COLOR) -and
    $env:TERM -ne 'dumb' -and $env:PLAIN_OUTPUT -ne '1' -and $env:IS_SOURCETREE_RUNTIME -ne '1'

function Write-Status([string]$Message, [string]$Color = 'Green') {
    Clear-DeviceProgress
    if (!$script:Color) {
        Write-Host $Message
    } elseif ($Message -eq $script:Portal -and $Host.UI.PSObject.Properties['SupportsVirtualTerminal'] -and $Host.UI.SupportsVirtualTerminal) {
        Write-Host ("{0}[32;4m{1}{0}[0m" -f [char]27, $Message)
    } else {
        Write-Host $Message -ForegroundColor $Color
    }
}

function Show-Guide {
    Write-Status 'Telegram API 配置 · Windows'
    Write-Status 'Android 模拟器可从官方源码编译运行。也可以只保存 JSON，交给 Mac 生成 iOS 工程。'
    Write-Status '先体检 Android 工程和工具链。缺少组件时确认后补齐，可能下载数 GB。'
    Write-Status $script:Portal
    Write-Status '在上方应用管理页查看或申请 api_id 和 api_hash。手机号、验证码和密码只填在官网。'
    Write-Status '配置明文另存到 %LOCALAPPDATA%\JobsDocs，限本人读取。请保管好配置、编译缓存和 APK。'
    Write-Status '双击同名 .cmd 开始，-Help 只显示说明。两项凭据都不要放进命令行。'
}

function Confirm-Step([string]$Prompt, [switch]$AllowSkip) {
    while ($true) {
        Write-Status "$Prompt  q 回车或 Ctrl+C 取消。" Red
        $answer = [Console]::ReadLine()
        if ($null -eq $answer -or $answer -eq 'q') { throw [OperationCanceledException]::new() }
        if ($answer.Length -eq 0) { return $true }
        if ($AllowSkip -and $answer -eq 'n') { return $false }
    }
}

function Open-Portal {
    if (Confirm-Step '回车打开 Telegram 应用管理页，已有两项凭据可输入 n 回车跳过。' -AllowSkip) {
        try {
            Start-Process -FilePath $script:Portal -ErrorAction Stop
        } catch {
            Write-Status '未能自动打开浏览器。请在浏览器里手动访问下方地址。' Yellow
            Write-Status $script:Portal
        }
        Write-Status '请先在浏览器操作。找到 App api_id 和 App api_hash 后，再回到这个窗口。'
    }
}

# 用静态正则检查，避免把输入保存到 PowerShell 的 $Matches 自动变量。
function Test-AppValue([string]$Name, [string]$Value) {
    if ($Name -eq 'api_id') {
        return [regex]::IsMatch($Value, '\A[1-9][0-9]{0,9}\z') -and [long]$Value -le 2147483647
    }
    return $Name -eq 'api_hash' -and [regex]::IsMatch($Value, '\A[0-9A-Fa-f]{32}\z') -and $Value -cne ('0' * 32)
}

function Read-AppValue([string]$Name) {
    while ($true) {
        $secret = Read-Host -Prompt "$Name（输入时隐藏，空回车取消）" -AsSecureString
        if ($null -eq $secret) { throw [OperationCanceledException]::new() }
        $ptr = [IntPtr]::Zero
        try {
            if ($secret.Length -eq 0) { throw [OperationCanceledException]::new() }
            $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
            $value = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
            if (Test-AppValue $Name $value) { return $value }
        } finally {
            if ($ptr -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
            $secret.Dispose()
            $value = $null
        }
        if ($Name -eq 'api_id') {
            Write-Status '只粘贴 1 到 2147483647 的数字，不带空格、前导零或字段名。' Yellow
        } else {
            Write-Status '请粘贴 32 位十六进制字符，不带空格、引号或字段名。不能全为零。' Yellow
        }
    }
}

function New-SimulatorJson {
    # 与 Mac 下载器的研读模板保持字段类型一致，其余配置不用于真机签名。
    $settings = [ordered]@{
        bundle_id = 'org.example.telegramreader'
        api_id = Read-AppValue 'api_id'
        api_hash = Read-AppValue 'api_hash'
        team_id = '0000000000'
        is_internal_build = 'true'
        is_appstore_build = 'false'
        appstore_id = '0'
        app_specific_url_scheme = 'tgstudy'
        premium_iap_product_id = ''
        enable_siri = $false
        enable_icloud = $false
    }
    return ConvertTo-Json -InputObject $settings
}

# 输出路径来自系统目录。拒绝链接、挂载点和仓库中的目标，不碰旧文件。
function Get-PrivatePath([string]$Product = 'Telegram-iOS') {
    $base = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)
    if (!$base -or $base -notmatch '^[A-Za-z]:\\') { throw 'local folder' }
    $folder = [IO.Path]::Combine($base, 'JobsDocs', $Product)
    for ($dir = [IO.DirectoryInfo]::new($folder); $null -ne $dir; $dir = $dir.Parent) {
        if (!$dir.Exists) { continue }
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'link' }
        if (Test-Path -LiteralPath ([IO.Path]::Combine($dir.FullName, '.git'))) { throw 'git' }
    }
    $path = [IO.Path]::Combine($folder, 'configuration.json')
    if ($Product -eq 'Telegram-iOS' -and (Test-Path -LiteralPath $path)) {
        $path = [IO.Path]::Combine($folder, ('configuration-' + [guid]::NewGuid().ToString('N') + '.json'))
        Write-Status '已有 configuration.json，保留原文件，这次另存。' Yellow
    }
    return $path
}

function New-PrivateStream([string]$Path) {
    # 创建时即限制访问，避免先写凭据再修改权限的短暂暴露。
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl = [Security.AccessControl.FileSecurity]::new()
    $acl.SetOwner($sid)
    $acl.SetAccessRuleProtection($true, $false)
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new(
        $sid, [Security.AccessControl.FileSystemRights]::FullControl, [Security.AccessControl.AccessControlType]::Allow))
    $access = [Security.AccessControl.FileSystemRights]::Read -bor
        [Security.AccessControl.FileSystemRights]::Write -bor [Security.AccessControl.FileSystemRights]::Synchronize
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        return [IO.FileStream]::new($Path, [IO.FileMode]::CreateNew, $access,
            [IO.FileShare]::None, 4096, [IO.FileOptions]::None, $acl)
    }
    return [IO.FileSystemAclExtensions]::Create([IO.FileInfo]::new($Path),
        [IO.FileMode]::CreateNew, $access, [IO.FileShare]::None, 4096, [IO.FileOptions]::None, $acl)
}

function Assert-PrivateStream([IO.FileStream]$Stream) {
    $sid = [Security.Principal.SecurityIdentifier]
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        $acl = $Stream.GetAccessControl()
    } else {
        $acl = [IO.FileSystemAclExtensions]::GetAccessControl($Stream)
    }
    $rules = $acl.GetAccessRules($true, $true, $sid)
    $current = [Security.Principal.WindowsIdentity]::GetCurrent().User
    if (!$acl.AreAccessRulesProtected -or $acl.GetOwner($sid) -ne $current -or
        $rules.Count -ne 1 -or $rules[0].IdentityReference -ne $current -or
        $rules[0].AccessControlType -ne [Security.AccessControl.AccessControlType]::Allow) {
        throw 'acl'
    }
}

function Save-PrivateFile([string]$Path, [string]$Json) {
    $dir = [IO.Path]::GetDirectoryName($Path)
    $null = [IO.Directory]::CreateDirectory($dir)
    $stage = [IO.Path]::Combine($dir, ([guid]::NewGuid().ToString('N') + '.tmp'))
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes($Json)
    $stream = $null
    try {
        $stream = New-PrivateStream $stage
        Assert-PrivateStream $stream
        $stream.Write($bytes, 0, $bytes.Length)
        $stream.Flush($true)
        $stream.Position = 0
        foreach ($byte in $bytes) {
            if ($stream.ReadByte() -ne $byte) { throw 'verification' }
        }
        $stream.Dispose()
        # 同目录原子改名，若目标已被其他进程占用则保持原样。
        [IO.File]::Move($stage, $Path)
    } finally {
        [Array]::Clear($bytes, 0, $bytes.Length)
        if ($null -ne $stream) {
            $stream.Dispose()
            if ([IO.File]::Exists($stage)) { [IO.File]::Delete($stage) }
        }
    }
}

# 交互选择只传编号。已有 fzf 时可搜索，未安装时直接输入编号。
function Select-GuideItem([string]$Title, [string[]]$Rows, [switch]$CanGoBack) {
    $items = @(for ($i = 0; $i -lt $Rows.Count; $i++) { "$($i + 1)  $($Rows[$i])" })
    $fzf = Get-Command fzf.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($fzf) {
        $options = @('--sync','--no-sort','--no-multi','--layout=reverse','--border',"--header=$Title",'--prompt=Telegram > ')
        if ($CanGoBack) { $options += '--expect=left' }
        $encoding = [Console]::OutputEncoding
        $defaults = $env:FZF_DEFAULT_OPTS
        $settings = $env:FZF_DEFAULT_OPTS_FILE
        try {
            $env:FZF_DEFAULT_OPTS = $env:FZF_DEFAULT_OPTS_FILE = $null
            $OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
            $choice = @($items | & $fzf.Source @options)
            if ($LASTEXITCODE -ne 0 -or !$choice.Count) { throw [OperationCanceledException]::new() }
            if ($CanGoBack -and $choice[0] -eq 'left') { return -1 }
            $index = [array]::IndexOf($items, $choice[-1])
            if ($index -lt 0) { throw '无法确认所选项目。' }
            return $index
        } finally {
            [Console]::OutputEncoding = $encoding
            $env:FZF_DEFAULT_OPTS = $defaults
            $env:FZF_DEFAULT_OPTS_FILE = $settings
        }
    }
    Write-Status $Title
    foreach ($row in $items) { Write-Status $row }
    if ($CanGoBack) { Write-Status '0  返回上一级' }
    while ($true) {
        Write-Status '输入编号后回车，q 取消。' Red
        $line = [Console]::ReadLine()
        if ($null -eq $line -or $line -eq 'q') { throw [OperationCanceledException]::new() }
        if ($CanGoBack -and $line -eq '0') { return -1 }
        if ($line -match '^[1-9][0-9]{0,5}$' -and [int]$line -le $items.Count) { return ([int]$line - 1) }
    }
}

# 优先使用已体检的 SDK 目录。
function Find-DeviceTool([string[]]$Paths, [string]$Name) {
    foreach ($file in $Paths) {
        if ($file -and [IO.Path]::IsPathRooted($file) -and [IO.Path]::GetExtension($file) -ieq '.exe' -and
            [IO.File]::Exists($file)) { return [IO.Path]::GetFullPath($file) }
    }
    if ($Name) {
        $cmd = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) { return $cmd.Source }
    }
}

# 直接执行 SDK 工具，限制单次等待并分开读取输出，避免原始诊断进入向导。
function Invoke-DeviceTool([string]$Tool, [string[]]$Arguments, [switch]$Optional, [int]$TimeoutSeconds = 15) {
    if ($Arguments -match '["\x00-\x1f]') { throw '设备工具参数无效。' }
    $process = [Diagnostics.Process]::new()
    $info = $process.StartInfo
    $info.FileName = $Tool
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $info.RedirectStandardError = $true
    $info.StandardOutputEncoding = [Text.Encoding]::UTF8
    $info.Arguments = ($Arguments | ForEach-Object { '"' + ($_ -replace '(\\+)$','$1$1') + '"' }) -join ' '
    $started = $false
    try {
        $started = $process.Start()
        $output = $process.StandardOutput.ReadToEndAsync()
        $errors = $process.StandardError.BaseStream.CopyToAsync([IO.Stream]::Null)
        if (!$process.WaitForExit(1000 * $TimeoutSeconds) -or !$output.Wait(2000)) {
            if ($Optional) { return '' }
            throw "$([IO.Path]::GetFileName($Tool)) 响应超时。"
        }
        if ($process.ExitCode -ne 0) {
            if ($Optional) { return '' }
            throw "$([IO.Path]::GetFileName($Tool)) 执行失败，退出码 $($process.ExitCode)。"
        }
        return $output.Result.Trim()
    } finally {
        if ($started -and !$process.HasExited) { $process.Kill() }
        $process.Dispose()
    }
}

# 只操作已核对的窗口，不按相似标题切换到其他实例。
function Show-DeviceWindow([int]$ProcessId) {
    try {
        $handle = (Get-Process -Id $ProcessId -ErrorAction Stop).MainWindowHandle
        if ($handle -eq [IntPtr]::Zero) { return $false }
        if (!('Jobs.TelegramWindow' -as [type])) {
            Add-Type -Namespace Jobs -Name TelegramWindow -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool IsIconic(System.IntPtr h);
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int mode);
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool SetForegroundWindow(System.IntPtr h);
'@
        }
        if ([Jobs.TelegramWindow]::IsIconic($handle)) { $null = [Jobs.TelegramWindow]::ShowWindow($handle, 9) }
        return [Jobs.TelegramWindow]::SetForegroundWindow($handle)
    } catch { return $false }
}

# 不把未知的启动耗时换算成百分比。
function Write-DeviceProgress([string]$Label, [int]$Seconds) {
    if (!$script:Color) { return }
    $spinner = '|/-\'[$Seconds % 4]
    $line = "$Label  $Seconds s  $spinner"
    if ([Console]::WindowWidth -le 2 * $line.Length) { $line = "$Seconds s $spinner" }
    [Console]::Write([string][char]13 + $line.PadRight([Math]::Max($script:ProgressWidth, $line.Length)))
    $script:ProgressWidth = $line.Length
}

# 执行本机 SDK 和可信工程的构建。Gradle 只显示任务数，不转发参数或诊断原文。
function Invoke-BuildStep([string]$Program, [string[]]$Arguments, [string]$Root, [string]$Label, [switch]$Interactive) {
    Write-Status $Label Cyan
    if ($Interactive) {
        Push-Location -LiteralPath $Root
        try {
            & $Program @Arguments | Out-Host
            if ($LASTEXITCODE -ne 0) { throw "$Label 失败，退出码 $LASTEXITCODE。请检查 SDK 许可及网络。" }
        } finally { Pop-Location }
        return
    }
    if ($Arguments -match '["\x00-\x1f]') { throw '构建参数无效。' }
    $process = [Diagnostics.Process]::new()
    $info = $process.StartInfo
    $info.FileName = $Program
    $info.WorkingDirectory = $Root
    $info.Arguments = ($Arguments | ForEach-Object { '"' + ($_ -replace '(\\+)$','$1$1') + '"' }) -join ' '
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $info.RedirectStandardError = $true
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $started = $false
    $tasks = 0
    $seconds = -1
    try {
        $started = $process.Start()
        $drain = $process.StandardError.BaseStream.CopyToAsync([IO.Stream]::Null)
        $read = $process.StandardOutput.ReadLineAsync()
        while (!$process.HasExited -or $null -ne $read) {
            if ($seconds -ne [int]$timer.Elapsed.TotalSeconds) {
                $seconds = [int]$timer.Elapsed.TotalSeconds
                $text = if ($tasks) { "$Label · 已报告 $tasks 个任务" } else { $Label }
                Write-DeviceProgress $text $seconds
            }
            if ($null -eq $read) { $null = $process.WaitForExit(250); continue }
            if (!$read.Wait(250)) {
                if ($process.HasExited) { break }
                continue
            }
            if ($null -eq $read.Result) { $read = $null; continue }
            if ($read.Result.StartsWith('> Task :')) { $tasks++ }
            $read = $process.StandardOutput.ReadLineAsync()
        }
        if ($process.ExitCode -ne 0) {
            throw "$Label 失败，退出码 $($process.ExitCode)。请核对工程版本、依赖、磁盘空间和工具链。"
        }
    } finally {
        Clear-DeviceProgress
        if ($started -and !$process.HasExited) { $process.Kill() }
        $process.Dispose()
    }
    Write-Status "✔ $Label 完成，用时 $([int]$timer.Elapsed.TotalSeconds) 秒。"
}

function Clear-DeviceProgress {
    if ($script:ProgressWidth -gt 0) {
        [Console]::Write([string][char]13 + (' ' * [Math]::Min($script:ProgressWidth * 2, [Math]::Max(0, [Console]::WindowWidth - 1))) + [char]13)
        $script:ProgressWidth = 0
    }
}

# 先验证工程结构，拒绝 iOS、Telegram X、残缺目录以及目录联接。
function Test-AndroidSource([string]$Root) {
    if (![IO.Directory]::Exists($Root) -or ([IO.File]::GetAttributes($Root) -band [IO.FileAttributes]::ReparsePoint)) { return $false }
    foreach ($part in 'settings.gradle','TMessagesProj/build.gradle','TMessagesProj_App/build.gradle',
        'gradle/wrapper/gradle-wrapper.jar','gradle/wrapper/gradle-wrapper.properties',
        'TMessagesProj/src/main/java/org/telegram/messenger/BuildVars.java') {
        $item = [IO.FileInfo]::new((Join-Path $Root $part))
        if (!$item.Exists -or !$item.Length -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $false }
    }
    return $true
}

# 允许从其他目录拖入，不能在没有对应工程时进入安装或读取凭据。
function Read-AndroidSource {
    $example = Join-Path $PSScriptRoot 'Telegram-Android-latest'
    if (!(Test-AndroidSource $example)) {
        Write-Status '脚本旁没有完整的 Telegram Android 工程。可用同包源码下载器选择 android latest，或指定已有源码。' Yellow
        $example = ''
    }
    while ($true) {
        if ($example) { Write-Status "回车使用 $example" }
        Write-Status '拖入 Telegram Android 源码根目录后回车。q 取消。' Red
        $line = [Console]::ReadLine()
        if ($null -eq $line -or $line -eq 'q') { throw [OperationCanceledException]::new() }
        $candidate = $line.Trim().Trim([char[]]@('"',"'"))
        if (!$line.Length) { $candidate = $example }
        try {
            if ($candidate -match '^[A-Za-z]:[\\/]' -and (Test-AndroidSource $candidate)) {
                return [IO.Path]::GetFullPath($candidate)
            }
        } catch { }
        Write-Status '目录无效。请选择同时含 TMessagesProj、TMessagesProj_App 和 Gradle Wrapper 的 Android 官方工程。' Yellow
        $example = ''
    }
}

# 即使设备在编译或确认期间被关闭重建，也不把新设备当成此前选中的设备。
function Assert-SelectedDevice([string]$Platform, $Device, $Target) {
    if ($Platform -cne 'Android' -or !$Target.Id -or $Target.Id -cne (Get-AndroidSerial $Device)) {
        throw '所选模拟器已离线或身份发生变化，停止安装和启动。'
    }
}

function Select-AndroidDevice([string]$Root) {
    while ($true) {
        $devices = @(Get-AndroidDevices)
        $rows = @($devices | ForEach-Object { $_.Name })
        if (!$rows.Count) { Write-Status '没有可用的 Android 虚拟设备。可创建一台，或刷新列表。' Yellow }
        $rows += '刷新设备','新建模拟器…'
        $index = Select-GuideItem '选择 Android 模拟器，← 返回，Esc 取消。' $rows -CanGoBack
        if ($index -lt 0) { return }
        if ($index -eq $devices.Count) { continue }
        if ($index -gt $devices.Count) { $null = New-AndroidDevice -Root $Root; continue }
        return $devices[$index]
    }
}

# 让本次 Android 临时编译输入、缓存和 APK 继承仅限本人的权限。
function New-AndroidProfilePath {
    $base = [IO.Path]::GetDirectoryName((Get-PrivatePath 'Telegram-Android'))
    $dir = [IO.DirectoryInfo]::new((Join-Path $base ('profile-' + [guid]::NewGuid().ToString('N'))))
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl = [Security.AccessControl.DirectorySecurity]::new()
    $acl.SetAccessRuleProtection($true, $false)
    $acl.SetOwner($sid)
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new(
        $sid, 'FullControl', 'ContainerInherit, ObjectInherit', 'None', 'Allow'))
    $null = [IO.Directory]::CreateDirectory($base)
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        $dir.Create($acl)
        $actual = $dir.GetAccessControl()
    } else {
        [IO.FileSystemAclExtensions]::Create($dir, $acl)
        $actual = [IO.FileSystemAclExtensions]::GetAccessControl($dir)
    }
    $rules = $actual.GetAccessRules($true, $true, [Security.Principal.SecurityIdentifier])
    if (!$actual.AreAccessRulesProtected -or $rules.Count -ne 1 -or $rules[0].IdentityReference -ne $sid -or
        $rules[0].AccessControlType -ne 'Allow' -or ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw '无法确认 Android 私有目录的权限。'
    }
    return Join-Path $dir.FullName 'configuration.json'
}

# 只读工程里的版本字面量，不执行 Gradle 脚本推测 SDK 参数。
function Get-AndroidDeclaration([string]$Text, [string]$Pattern, [string]$Name) {
    $values = @([regex]::Matches($Text, $Pattern, 'Multiline') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    if ($values.Count -ne 1) { throw "无法唯一确定工程声明的 $Name，请检查官方 Telegram Android 源码版本。" }
    return $values[0]
}
# 以工程的 sdk.dir 为准，避免补装到另一套 SDK 后 Gradle 仍找不到。
function Get-AndroidSdkRoot([string]$Root) {
    $file = Join-Path $Root 'local.properties'
    $sdk = ''
    if ([IO.File]::Exists($file)) {
        foreach ($line in [IO.File]::ReadLines($file)) {
            if ($line -match '^\s*sdk\.dir\s*[:=]\s*(.+)$') {
                $sdk = [regex]::Replace($Matches[1].Trim(), '\\(u[0-9a-fA-F]{4}|[:\\ ])', {
                    param($m)
                    if ($m.Value.Length -eq 6) { return [char][Convert]::ToInt32($m.Value.Substring(2), 16) }
                    return $m.Groups[1].Value
                })
            }
        }
    }
    if (!$sdk) { $sdk = $env:ANDROID_HOME }
    if (!$sdk) { $sdk = $env:ANDROID_SDK_ROOT }
    if (!$sdk -and $env:LOCALAPPDATA) { $sdk = Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
    if (!$sdk -or ![IO.Path]::IsPathRooted($sdk) -or $sdk -match '["\x00-\x1f]') {
        throw '请核对 local.properties 的 sdk.dir 或 ANDROID_HOME，指定 Android SDK 的绝对路径。'
    }
    return [IO.Path]::GetFullPath($sdk)
}
# 同时探测 java 与 javac，排除只有运行时、版本太低或新版 Gradle 尚不支持的 JDK。
function Test-AndroidJdk([string]$Folder, [int]$Minimum, [version]$Gradle) {
    if (!$Folder -or ![IO.Path]::IsPathRooted($Folder)) { return }
    $java = Join-Path $Folder 'bin/java.exe'
    $javac = Join-Path $Folder 'bin/javac.exe'
    if (![IO.File]::Exists($java) -or ![IO.File]::Exists($javac)) { return }
    try {
        $runtime = Invoke-DeviceTool -Tool $java -Arguments @('--version') -Optional
        $compiler = Invoke-DeviceTool -Tool $javac -Arguments @('--version') -Optional
    } catch { return }
    if ($runtime -notmatch '(?m)^(?:java|openjdk)\s+(\d+)\b') { return }
    $major = [int]$Matches[1]
    $since = @('7.3','7.5','7.6','8.3','8.5','8.8','8.10','8.14','9.1','9.4','9.8')
    if ($major -ge $Minimum -and $major -lt 17 + $since.Count -and $Gradle -ge [version]$since[$major-17] -and
        $compiler -match "(?m)^javac\s+$major\b") { return $major }
}
# 核实工具文件，不能只检查被中断下载留下的目录。
function Get-MissingAndroidPackages([string]$Sdk, $Packages) {
    foreach ($name in $Packages.Keys) {
        $directory = Join-Path $Sdk $name.Replace(';','/')
        foreach ($relative in $Packages[$name]) {
            $file = [IO.FileInfo]::new((Join-Path $directory $relative))
            if (!$file.Exists -or !$file.Length) { $name; break }
        }
    }
}
# 优先使用 SDK 内的命令行工具，兼容没有 latest 别名的版本目录。
function Find-AndroidSdkManager([string]$Sdk) {
    $tools = Join-Path $Sdk 'cmdline-tools'
    if ([IO.Directory]::Exists($tools)) {
        $folders = @(Join-Path $tools 'latest') + @(Get-ChildItem -LiteralPath $tools -Directory |
            Where-Object { $_.Name -match '^(?:\d+(\.\d+){0,3}|jobs-[a-zA-Z0-9-]+)$' } | Sort-Object LastWriteTime -Descending |
            Select-Object -ExpandProperty FullName)
        foreach ($folder in $folders) {
            $path = Join-Path $folder 'bin/sdkmanager.bat'
            if ([IO.File]::Exists($path)) { return $path }
        }
    }
    $found = Get-Command sdkmanager.bat -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.Source }
}
# 检查 Wrapper、编译环境和模拟器工具，只补齐当前源码声明或本次运行需要的组件。
function Initialize-AndroidBuild([string]$Root) {
    foreach ($file in 'gradle/wrapper/gradle-wrapper.properties','gradle/wrapper/gradle-wrapper.jar','TMessagesProj/build.gradle') {
        $item = [IO.FileInfo]::new((Join-Path $Root $file))
        if (!$item.Exists -or !$item.Length) { throw "官方工程缺少 $file，请补全源码后继续。" }
    }
    $wrapper = [IO.File]::ReadAllText((Join-Path $Root 'gradle/wrapper/gradle-wrapper.properties'))
    $gradle = Get-AndroidDeclaration $wrapper '^\s*distributionUrl\s*=\s*https\\?://(?:services|downloads)\.gradle\.org/distributions/gradle-([\d.]+)-(?:bin|all)\.zip\s*$' 'Gradle Wrapper'
    $module = [IO.File]::ReadAllText((Join-Path $Root 'TMessagesProj/build.gradle')) -replace '(?s)/\*.*?\*/','' -replace '(?m)^\s*//.*$',''
    $api = Get-AndroidDeclaration $module '^\s*compileSdk(?:Version)?\s*=?\s*(\d+)\b' 'compileSdk'
    $tools = Get-AndroidDeclaration $module '^\s*buildToolsVersion\s*=?\s*["''](\d+\.\d+\.\d+)["'']' 'Build Tools'
    $ndk = Get-AndroidDeclaration $module '^\s*ndkVersion\s*=?\s*["''](\d+\.\d+\.\d+)["'']' 'NDK'
    $cmake = Get-AndroidDeclaration $module '^\s*cmake\s*\{[^{}]*?\bversion\s*=?\s*["''](\d+\.\d+\.\d+)["'']' 'CMake'
    $minimum = [Math]::Max(17, [int](Get-AndroidDeclaration $module '^\s*sourceCompatibility\s*=?\s*JavaVersion\.VERSION_(\d+)' 'Java'))
    $sdk = Get-AndroidSdkRoot $Root
    $script:AndroidApi = $api
    Write-Status "Gradle $gradle · Android $api · Build Tools $tools · NDK $ndk · CMake $cmake"
    $candidates = @($env:JAVA_HOME, $env:STUDIO_JDK)
    foreach ($base in @($env:ProgramFiles,$env:LOCALAPPDATA)) {
        if ($base) { $candidates += Join-Path $base 'Android/Android Studio/jbr' }
    }
    $java = Find-DeviceTool -Paths @() -Name 'javac.exe'
    if ($java) { $candidates += Split-Path -Parent (Split-Path -Parent $java) }
    if ($env:LOCALAPPDATA) {
        $cache = Join-Path $env:LOCALAPPDATA 'Jobs/AndroidToolchain/java'
        if ([IO.Directory]::Exists($cache)) {
            $candidates += @(Get-ChildItem -LiteralPath $cache -Directory -Filter 'temurin-21-*' |
                Sort-Object LastWriteTime -Descending | Select-Object -ExpandProperty FullName)
        }
    }
    $major = $null
    foreach ($jdk in ($candidates | Select-Object -Unique)) {
        $major = Test-AndroidJdk $jdk $minimum $gradle
        if ($major) { break }
    }
    if (!$major -and $minimum -le 21 -and [version]$gradle -ge [version]'8.5') {
        $jdk = Install-AndroidJdk
        $major = Test-AndroidJdk $jdk $minimum $gradle
    }
    if (!$major) { throw "未找到兼容 Gradle $gradle 的 JDK $minimum 或更高版本。请将 JAVA_HOME 指向 Android Studio 的 jbr 或完整 JDK。" }
    $env:JAVA_HOME = $jdk
    $env:ANDROID_HOME = $env:ANDROID_SDK_ROOT = $sdk
    $env:ANDROID_NDK_HOME = Join-Path $sdk "ndk/$ndk"
    Write-Status "JDK $major · Android SDK 目录 $sdk"
    $packages = [ordered]@{
        "platforms;android-$api" = @('android.jar')
        "build-tools;$tools" = @('aapt2.exe','zipalign.exe','apksigner.bat')
        "ndk;$ndk" = @('source.properties','build/cmake/android.toolchain.cmake','toolchains/llvm/prebuilt/windows-x86_64/bin/clang.exe')
        "cmake;$cmake" = @('bin/cmake.exe','bin/ninja.exe')
        'platform-tools' = @('adb.exe')
        'emulator' = @('emulator.exe')
    }
    $script:SdkManager = Find-AndroidSdkManager $sdk
    $missing = @(Get-MissingAndroidPackages $sdk $packages)
    if ($missing.Count) {
        Write-Status "需要补齐 $($missing -join '、')" Yellow
        if (!$script:SdkManager) {
            $script:SdkManager = Install-AndroidCommandTools -Sdk $sdk
        }
        if (!$script:SdkManager) { throw '请在 Android Studio → SDK Manager → SDK Tools 安装 Android SDK Command-line Tools (latest)。' }
        if (!(Confirm-Step '回车用 sdkmanager 下载并安装以上组件，按官方提示自行决定是否接受许可。输入 n 取消。' -AllowSkip)) {
            throw [OperationCanceledException]::new()
        }
        Invoke-BuildStep -Program $script:SdkManager -Arguments (@("--sdk_root=$sdk",'--install') + $missing) -Root $Root -Label '安装 Android SDK 组件' -Interactive
        $missing = @(Get-MissingAndroidPackages $sdk $packages)
        if ($missing.Count) { throw "安装后仍缺少 $($missing -join '、')，请检查许可、磁盘空间与 SDK Manager 的安装状态。" }
    }
    Invoke-BuildStep -Program (Join-Path $sdk 'platform-tools/adb.exe') -Arguments @('version') -Root $Root -Label '检查 adb'
    Invoke-BuildStep -Program (Join-Path $sdk 'emulator/emulator.exe') -Arguments @('-version') -Root $Root -Label '检查 Android Emulator'
}

# 仅按官方 HTTPS 地址下载。网络设置和凭据不写入系统或项目。
function Receive-AndroidResource([string]$Uri, [string]$File) {
    $protocol = [Net.ServicePointManager]::SecurityProtocol
    try {
        if ([int]$protocol -ne 0) { [Net.ServicePointManager]::SecurityProtocol = $protocol -bor [Net.SecurityProtocolType]::Tls12 }
        Write-Status $Uri
        Invoke-WebRequest -UseBasicParsing -Uri $Uri -OutFile $File -TimeoutSec 600 -ErrorAction Stop
    } catch [OperationCanceledException] { throw }
    catch { throw '官方工具下载失败，请检查网络和目标目录后重试。' }
    finally { [Net.ServicePointManager]::SecurityProtocol = $protocol }
}
# 在目标卷内验证官方摘要及 ZIP 路径。只移动新目录，保留同名或损坏的旧版本。
function Expand-AndroidTool([string]$Stage, [string]$Uri, [string]$Digest, [string[]]$Required) {
    if ($Digest -notmatch '^(?:[0-9a-f]{40}|[0-9a-f]{64})$') { throw '官方归档未提供可识别的摘要。' }
    $algorithm = if ($Digest.Length -eq 64) { 'SHA256' } else { 'SHA1' }
    $zip = Join-Path $Stage 'archive.zip'
    Receive-AndroidResource $Uri $zip
    if ((Get-FileHash -LiteralPath $zip -Algorithm $algorithm).Hash -ine $Digest) {
        throw "归档 $algorithm 校验未通过，已停止安装。"
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($entry in $archive.Entries) {
            if ($entry.FullName -match '(^[/\\]|(^|[/\\])\.\.([/\\]|$)|:)') { throw '工具包内存在越界路径。' }
        }
    } finally { $archive.Dispose() }
    $out = Join-Path $Stage 'unpacked'
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $out)
    $folders = @(Get-ChildItem -LiteralPath $out -Directory)
    if ($folders.Count -ne 1) { throw '工具包的目录结构异常。' }
    foreach ($file in $Required) {
        $item = [IO.FileInfo]::new((Join-Path $folders[0].FullName $file))
        if (!$item.Exists -or !$item.Length) { throw "工具包缺少 $file。" }
    }
    return $folders[0].FullName
}
# Temurin 使用独立 ZIP，兼容已有 Jobs 工具目录。仅当前向导使用选中的 JAVA_HOME。
function Install-AndroidJdk {
    if (!$env:LOCALAPPDATA -or ![Environment]::Is64BitOperatingSystem) { throw '请在 64 位 Windows 上配置本地 JDK。' }
    $parent = Join-Path $env:LOCALAPPDATA 'Jobs/AndroidToolchain/java'
    $arch = if ('ARM64' -in @($env:PROCESSOR_ARCHITEW6432,$env:PROCESSOR_ARCHITECTURE)) { 'aarch64' } else { 'x64' }
    Write-Status "缺少完整 JDK。可从 Adoptium 下载 Temurin 21（$arch）并校验 SHA-256，保存在 $parent。" Yellow
    if (!(Confirm-Step '回车下载并解压 JDK，输入 n 取消。' -AllowSkip)) { throw [OperationCanceledException]::new() }
    $id = [guid]::NewGuid().ToString('N')
    $stage = Join-Path $parent ".stage-$id"
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        $meta = Join-Path $stage 'temurin.json'
        Receive-AndroidResource "https://api.adoptium.net/v3/assets/latest/21/hotspot?architecture=$arch&image_type=jdk&os=windows&vendor=eclipse" $meta
        $assets = @([IO.File]::ReadAllText($meta) | ConvertFrom-Json)
        if ($assets.Count -ne 1 -or $assets[0].version.major -ne 21 -or $assets[0].binary.architecture -cne $arch -or
            $assets[0].binary.os -cne 'windows' -or $assets[0].binary.image_type -cne 'jdk' -or $assets[0].vendor -cne 'eclipse') {
            throw 'Adoptium 未返回匹配此电脑的唯一 JDK。'
        }
        $package = $assets[0].binary.package
        $pattern = '^https://github\.com/adoptium/temurin21-binaries/releases/download/[^/?#]+/OpenJDK21U-jdk_' + $arch + '_windows_hotspot_[0-9._]+\.zip$'
        if ($package.link -cnotmatch $pattern -or $package.checksum -notmatch '^[0-9a-f]{64}$') { throw 'JDK 官方地址或摘要无效。' }
        $source = Expand-AndroidTool $stage $package.link $package.checksum @('bin/java.exe','bin/javac.exe')
        if ((Test-AndroidJdk $source 21 ([version]'8.5')) -ne 21) { throw '下载的 JDK 未通过 java 与 javac 版本检查。' }
        $destination = Join-Path $parent "temurin-21-$id"
        [IO.Directory]::Move($source, $destination)
        return $destination
    } finally { [IO.Directory]::Delete($stage, $true) }
}
# 使用 Google 官方稳定版清单，许可由本人阅读确认，不代写 SDK 许可文件。
function Install-AndroidCommandTools([string]$Sdk) {
    $parent = Join-Path $Sdk 'cmdline-tools'
    Write-Status "缺少 Android SDK 命令行工具。可从 Google 下载 Windows 版，校验后解压到 $parent。" Yellow
    Write-Status 'https://developer.android.com/studio/terms'
    if (!(Confirm-Step '请先阅读 Android SDK 许可。本人同意后回车下载，输入 n 取消。' -AllowSkip)) {
        throw [OperationCanceledException]::new()
    }
    $id = [guid]::NewGuid().ToString('N')
    $stage = Join-Path $parent ".stage-$id"
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        $base = 'https://dl.google.com/android/repository/'
        $meta = Join-Path $stage 'repository.xml'
        Receive-AndroidResource ($base + 'repository2-3.xml') $meta
        $doc = [Xml.XmlDocument]::new()
        $doc.XmlResolver = $null
        $reader = [Xml.XmlReader]::Create($meta, [Xml.XmlReaderSettings]::new())
        try { $doc.Load($reader) } finally { $reader.Dispose() }
        $files = $doc.SelectNodes("//*[local-name()='remotePackage' and @path='cmdline-tools;latest']/archives/archive[host-os='windows']/complete")
        if ($files.Count -ne 1) { throw 'Google SDK 清单缺少唯一的 Windows 版命令行工具。' }
        $file = $files[0]
        $digest = $file.checksum.InnerText.Trim()
        $algorithm = $file.checksum.GetAttribute('type').Replace('-','')
        if ($file.url -cnotmatch '^commandlinetools-win-[0-9]+_latest\.zip$' -or
            !(($algorithm -eq 'sha1' -and $digest.Length -eq 40) -or ($algorithm -eq 'sha256' -and $digest.Length -eq 64))) {
            throw 'Google SDK 清单中的归档地址或摘要无效。'
        }
        $required = @('bin/sdkmanager.bat','bin/avdmanager.bat','lib/sdkmanager-classpath.jar','lib/avdmanager-classpath.jar')
        $source = Expand-AndroidTool $stage ($base + $file.url) $digest $required
        $destination = Join-Path $parent 'latest'
        if (Test-Path -LiteralPath $destination) { $destination = Join-Path $parent "jobs-$id" }
        [IO.Directory]::Move($source, $destination)
        return Join-Path $destination 'bin/sdkmanager.bat'
    } finally { [IO.Directory]::Delete($stage, $true) }
}

# 从本机 SDK 枚举已存在的 AVD，忽略诊断行和不能安全传给启动器的参数。
function Get-AndroidDevices {
    $roots = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT)
    if ($env:LOCALAPPDATA) { $roots += Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
    $roots = @($roots | Where-Object { $_ -and [IO.Path]::IsPathRooted($_) } | Select-Object -Unique)
    $emulator = Find-DeviceTool -Paths @($roots | ForEach-Object { Join-Path $_ 'emulator/emulator.exe' }) -Name 'emulator.exe'
    $adb = Find-DeviceTool -Paths @($roots | ForEach-Object { Join-Path $_ 'platform-tools/adb.exe' }) -Name 'adb.exe'
    if (!$emulator -or !$adb) { throw '缺少 Android Emulator 或 adb。请检查 Android SDK 的 Emulator 和 Platform-Tools。' }
    $names = Invoke-DeviceTool -Tool $emulator -Arguments @('-list-avds')
    foreach ($name in @($names -split '\r?\n' | Sort-Object -Unique)) {
        if ($name -cmatch '^[A-Za-z0-9_][A-Za-z0-9_.-]*$') {
            [pscustomobject]@{ Name = $name; Emulator = $emulator; Tool = $adb }
        }
    }
}

# 只接受名称完全一致且唯一的在线模拟器，排除 USB 真机和网络设备。
function Get-AndroidSerial($Device) {
    $devices = Invoke-DeviceTool -Tool $Device.Tool -Arguments @('devices')
    $found = @()
    foreach ($line in ($devices -split '\r?\n')) {
        if ($line -cnotmatch '^(emulator-[0-9]+)\s+device\s*$') { continue }
        $serial = $Matches[1]
        $result = Invoke-DeviceTool -Tool $Device.Tool -Arguments @('-s', $serial, 'emu', 'avd', 'name') -Optional
        if ($result -and ($result -split '\r?\n')[0].Trim() -ceq $Device.Name) { $found += $serial }
    }
    if ($found.Count -gt 1) { throw "同名 AVD 有多个在线实例，无法唯一定位 $($Device.Name)。" }
    if ($found.Count) { return $found[0] }
}

# 模拟器可能正在开机，尚未出现在 adb 中。按完整 AVD 参数识别，避免重复启动。
function Get-AndroidProcesses([string]$Name) {
    $pattern = '(?:^|\s)(?:-avd\s+"?|"?@)' + [regex]::Escape($Name) + '"?(?:\s|$)'
    try {
        Get-CimInstance -ClassName Win32_Process -Filter "Name LIKE 'qemu-system-%.exe' OR Name = 'emulator.exe'" -ErrorAction Stop |
            Where-Object { $_.CommandLine -cmatch $pattern }
    } catch { return }
}

# 复用已启动实例，绑定首次匹配的串号并检查 Android 系统启动标志。
function Start-AndroidDevice($Device) {
    if ($Device.Name -cnotmatch '^[A-Za-z0-9_][A-Za-z0-9_.-]*$') { throw 'Android 模拟器名称无效。' }
    if ($env:ADB_SERVER_SOCKET -or $env:ANDROID_ADB_SERVER_ADDRESS) { throw '检测到自定义 ADB 服务地址，无法确认设备在本机。' }
    $serial = Get-AndroidSerial $Device
    if (!$serial -and !@(Get-AndroidProcesses $Device.Name).Count) {
        Start-Process -FilePath $Device.Emulator -ArgumentList @('-avd', $Device.Name) -ErrorAction Stop
    }
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        Write-DeviceProgress -Label '等待 Android 模拟器' -Seconds ([int]$timer.Elapsed.TotalSeconds)
        $current = Get-AndroidSerial $Device
        if ($current) {
            if ($serial -and $current -cne $serial) { throw '所选 AVD 的设备串号发生变化，请刷新后重新选择。' }
            $serial = $current
            $boot = Invoke-DeviceTool -Tool $Device.Tool -Arguments @('-s', $serial, 'shell', 'getprop', 'sys.boot_completed') -Optional
            if ($boot -and $boot.Trim() -ceq '1') {
                $windows = @(foreach ($item in @(Get-AndroidProcesses $Device.Name)) {
                    $process = Get-Process -Id $item.ProcessId -ErrorAction SilentlyContinue
                    if ($process -and $process.MainWindowHandle -ne [IntPtr]::Zero) { $item.ProcessId }
                })
                if ($windows.Count -ne 1 -or !(Show-DeviceWindow -ProcessId $windows[0])) {
                    Write-Status 'Android 已就绪，未确认独立窗口置前。' Yellow
                }
                return [pscustomobject]@{ Name = $Device.Name; Tool = $Device.Tool; Id = $serial }
            }
        }
        Start-Sleep -Seconds 1
    } while ($timer.Elapsed.TotalSeconds -lt 180)
    throw "等待 Android 模拟器 $($Device.Name) 启动超时，已保留实例。"
}

# 只从已选 SDK 读取手机镜像。创建与启动分开，成功后交回设备列表。
function New-AndroidDevice([string]$Root) {
    $sdk = $env:ANDROID_HOME
    $architecture = $env:PROCESSOR_ARCHITEW6432
    if (!$architecture) { $architecture = $env:PROCESSOR_ARCHITECTURE }
    if ($architecture -ne 'AMD64') {
        Write-Status '此向导仅在 x64 Windows 上新建 Android 模拟器。请检查宿主架构和 Android Emulator 支持情况。' Yellow
        return
    }
    if (!$sdk -or $script:AndroidApi -notmatch '^[1-9][0-9]{1,2}$') {
        throw '请先完成 Android 工程体检，确认 SDK 路径和目标 API。'
    }
    $manager = $script:SdkManager
    $creator = if ($manager) { Join-Path (Split-Path -Parent $manager) 'avdmanager.bat' }
    if (!$creator -or ![IO.File]::Exists($creator)) {
        $script:SdkManager = $manager = Install-AndroidCommandTools -Sdk $sdk
        $creator = Join-Path (Split-Path -Parent $manager) 'avdmanager.bat'
    }
    if (!$creator -or ![IO.File]::Exists($creator)) {
        Write-Status '未找到 avdmanager.bat。请在 Android Studio 的 SDK Manager 中安装 Android SDK Command-line Tools，或通过 Device Manager 创建设备后刷新。' Yellow
        return
    }
    $target = "system-images;android-$script:AndroidApi;google_apis;x86_64"
    $images = @()
    $folder = Join-Path $sdk 'system-images'
    if ([IO.Directory]::Exists($folder)) {
        $levels = Get-ChildItem -LiteralPath $folder -Directory |
            Where-Object { $_.Name -cmatch '^android-[1-9][0-9]{1,2}(?:-ext[0-9]+)?$' } |
            Sort-Object { [int]($_.Name.Split('-')[1]) } -Descending
        foreach ($level in $levels) {
            foreach ($tag in 'google_apis','google_apis_playstore','default') {
                $package = "system-images;$($level.Name);$tag;x86_64"
                $files = @{ $package = @('package.xml','system.img') }
                if (!@(Get-MissingAndroidPackages $sdk $files).Count) { $images += $package }
            }
        }
    }
    $rows = @($images | ForEach-Object { "使用本地镜像  $_" })
    if ($target -notin $images) { $rows += "下载目标镜像  $target" }
    $index = Select-GuideItem -Title '选择 Android 手机系统镜像' -Rows $rows -CanGoBack
    if ($index -lt 0) { return }
    $install = $index -eq $images.Count
    $image = if ($install) { $target } else { $images[$index] }
    $name = 'Telegram_Pixel_' + $image.Split(';')[1].Replace('-','_') + '_' + [guid]::NewGuid().ToString('N').Substring(0,8)
    Write-Status "机型 Pixel · 镜像 $image · 名称 $name"
    if ($install) {
        Write-Status "将在 $sdk 安装镜像，可能下载数 GB。请按 SDK 提示自行决定是否接受许可。" Yellow
    }
    if (!(Confirm-Step '回车按以上方案准备镜像并新建模拟器，输入 n 返回。' -AllowSkip)) { return }
    if ($install) {
        Invoke-BuildStep -Program $manager -Arguments @("--sdk_root=$sdk",'--install',$image) -Root $Root -Label '安装 Android 系统镜像' -Interactive
    }
    $files = @{ $image = @('package.xml','system.img') }
    if (@(Get-MissingAndroidPackages $sdk $files).Count) { throw '系统镜像不完整，请在 SDK Manager 中检查下载状态。' }
    if ($name -in @(Get-AndroidDevices | Select-Object -ExpandProperty Name)) { throw '已存在同名 AVD，未覆盖。' }
    $options = @('create','avd','--name',$name,'--package',$image,'--device','pixel')
    Invoke-BuildStep -Program $creator -Arguments $options -Root $Root -Label '创建 Android 模拟器' -Interactive
    if ($name -cnotin @(Get-AndroidDevices | Select-Object -ExpandProperty Name)) {
        throw '创建后未在 AVD 列表中找到该设备，请在 Android Studio 的 Device Manager 中核对。'
    }
    Write-Status "已创建 $name。请在设备列表中选择它。"
}

# 仅在私有目录生成本轮编译输入，上游源码文件始终只读。
function New-AndroidBuildVars([string]$Source, [string]$Profile, [string]$Destination) {
    try {
        $values = [IO.File]::ReadAllText($Profile) | ConvertFrom-Json -ErrorAction Stop
        if (!(Test-AppValue 'api_id' $values.api_id) -or !(Test-AppValue 'api_hash' $values.api_hash)) { throw 'format' }
    } catch { throw '无法校验私有配置里的两项应用凭据，未开始编译。' }
    $text = [IO.File]::ReadAllText($Source)
    $idField = [regex]'(?m)^([ \t]*public\s+static\s+int\s+APP_ID\s*=\s*)[0-9]+(?=\s*;)'
    $hashField = [regex]'(?m)^([ \t]*public\s+static\s+String\s+APP_HASH\s*=\s*)"[^"\r\n]*"(?=\s*;)'
    if ($idField.Matches($text).Count -ne 1 -or $hashField.Matches($text).Count -ne 1) {
        throw '官方 BuildVars.java 的 APP_ID 或 APP_HASH 声明已变化，未写入源码或继续编译。'
    }
    $text = $idField.Replace($text, '${1}' + $values.api_id)
    $text = $hashField.Replace($text, '${1}"' + $values.api_hash + '"')
    Save-PrivateFile $Destination $text
}

# 只接收本轮 afatDebug 单个通用 APK，排除拆分包和其它构建目录。
function Get-AndroidBuildOutput([string]$Run) {
    $folder = Join-Path $Run 'app/outputs/apk/afat/debug'
    if (![IO.File]::Exists((Join-Path $Run 'compiled.ok'))) { throw '没有确认本次构建使用了私有配置，拒绝安装。' }
    $meta = [IO.File]::ReadAllText((Join-Path $folder 'output-metadata.json')) | ConvertFrom-Json -ErrorAction Stop
    if ($meta.variantName -cne 'afatDebug' -or @($meta.elements).Count -ne 1 -or @($meta.elements[0].filters).Count) {
        throw '未找到唯一的 afatDebug 通用 APK，拒绝安装。'
    }
    $file = $meta.elements[0].outputFile
    if ($file -isnot [string] -or $file -cnotmatch '\A[A-Za-z0-9_][A-Za-z0-9_.-]*\.apk\z') { throw 'APK 输出文件名无效。' }
    $apk = [IO.FileInfo]::new((Join-Path $folder $file))
    if (!$apk.Exists -or !$apk.Length -or ($apk.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw '本次 APK 缺失、为空或是链接。' }
    return $apk.FullName
}

# 用上游 Wrapper JAR 直接调用 Gradle，兼容没有 gradlew.bat 的官方检出。
function Build-AndroidApp([string]$Root, [string]$Profile) {
    $java = Join-Path $env:JAVA_HOME 'bin/java.exe'
    $jar = Join-Path $Root 'gradle/wrapper/gradle-wrapper.jar'
    $source = Join-Path $Root 'TMessagesProj/src/main/java/org/telegram/messenger/BuildVars.java'
    $app = Join-Path $Root 'TMessagesProj_App/build.gradle'
    foreach ($file in @($java, $jar, $source, $app)) {
        if (![IO.File]::Exists($file)) { throw "Android 编译缺少文件 $file" }
    }
    $dsl = [IO.File]::ReadAllText($app)
    if ($dsl -cnotmatch '(?m)^\s*afat\s*\{' -or $dsl -cnotmatch '(?m)^\s*debug\s*\{') {
        throw '未识别官方 Android afatDebug 变体，已停止。'
    }
    $base = [IO.Path]::GetDirectoryName($Profile)
    $run = Join-Path $base ('android-' + [guid]::NewGuid().ToString('N'))
    if (Test-Path -LiteralPath $run) { throw '本次私有构建目录已存在，已停止。' }
    $null = [IO.Directory]::CreateDirectory($run)
    $init = Join-Path $run 'jobs-telegram.gradle'
    $overlay = Join-Path $run 'BuildVars.java'
    $scriptText = @'
if (gradle.parent == null) {
    def work = gradle.startParameter.initScripts.find { it.name == 'jobs-telegram.gradle' }.parentFile
    gradle.beforeProject { p ->
        if (p.path == ':') p.layout.buildDirectory.set(new File(work, 'root'))
        if (p.path == ':TMessagesProj') p.layout.buildDirectory.set(new File(work, 'lib'))
        if (p.path == ':TMessagesProj_App') p.layout.buildDirectory.set(new File(work, 'app'))
    }
    gradle.projectsEvaluated { g ->
        def lib = g.rootProject.project(':TMessagesProj')
        def original = lib.file('src/main/java/org/telegram/messenger/BuildVars.java')
        def overlay = new File(work, 'BuildVars.java')
        lib.tasks.named('compileDebugJavaWithJavac', org.gradle.api.tasks.compile.JavaCompile).configure { t ->
            t.exclude { e -> e.file == original }
            t.source(overlay)
            t.options.compilerArgs.add('-XDrawDiagnostics')
            t.doFirst {
                def inputs = t.source.files.findAll { it.name == 'BuildVars.java' }
                if (inputs.size() != 1 || !inputs.contains(overlay)) throw new GradleException('BuildVars source mismatch')
            }
            t.doLast {
                def output = new File(t.destinationDirectory.get().asFile, 'org/telegram/messenger/BuildVars.class')
                if (!output.isFile()) throw new GradleException('BuildVars class missing')
                new File(work, 'compiled.ok').text = 'debug'
            }
        }
    }
}
'@
    Write-Status "本轮 Android 私有构建目录 $run。APK 和编译中间文件包含应用凭据，请勿分享。" Yellow
    try {
        New-AndroidBuildVars $source $Profile $overlay
        Save-PrivateFile $init $scriptText
        $arguments = @('-classpath', $jar, 'org.gradle.wrapper.GradleWrapperMain', '--init-script', $init,
            '--project-cache-dir', (Join-Path $run 'cache'), '--no-daemon', '--no-build-cache',
            '--no-configuration-cache', '--no-problems-report', '--console=plain', ':TMessagesProj_App:assembleAfatDebug')
        Invoke-BuildStep -Program $java -Arguments $arguments -Root $Root -Label '编译 Telegram Android · afatDebug'
        return Get-AndroidBuildOutput $run
    } finally {
        foreach ($file in @($overlay, $init)) {
            if ([IO.File]::Exists($file)) { [IO.File]::Delete($file) }
        }
    }
}

# 从编译出的 APK 获取真实包名和桌面入口，兼容调试变体的 applicationIdSuffix。
function Get-AndroidAppInfo([string]$Adb, [string]$Path) {
    $roots = @((Split-Path -Parent (Split-Path -Parent $Adb)), $env:ANDROID_HOME, $env:ANDROID_SDK_ROOT)
    if ($env:LOCALAPPDATA) { $roots += Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
    $tools = @(foreach ($root in ($roots | Select-Object -Unique)) {
        if (!$root -or ![IO.Path]::IsPathRooted($root)) { continue }
        $buildTools = Join-Path $root 'build-tools'
        if (![IO.Directory]::Exists($buildTools)) { continue }
        Get-ChildItem -LiteralPath $buildTools -Directory | Where-Object { $_.Name -match '^\d{1,4}\.\d{1,4}\.\d{1,4}$' } |
            Sort-Object { [version]$_.Name } -Descending | ForEach-Object { Join-Path $_.FullName 'aapt2.exe' }
    })
    $aapt = Find-DeviceTool -Paths $tools -Name 'aapt2.exe'
    if (!$aapt) { throw '未找到 Android SDK Build-Tools 的 aapt2.exe，无法校验 APK。' }
    $info = Invoke-DeviceTool -Tool $aapt -Arguments @('dump', 'badging', $Path) -TimeoutSeconds 60
    $bundle = [regex]::Match($info, "(?m)^package: name='([^']+)'").Groups[1].Value
    $activity = [regex]::Match($info, "(?m)^launchable-activity: name='([^']+)'").Groups[1].Value
    if ($activity -cmatch '^\.[A-Za-z_]') { $activity = $bundle + $activity }
    return [pscustomobject]@{ Bundle = $bundle; Entry = $activity }
}

# 覆盖安装需单独确认，安装前和启动前都核对本轮选择的设备。
function Install-LocalApp([string]$Platform, $Device, $Target, [string]$Path) {
    if ($Platform -cne 'Android' -or [IO.Path]::GetExtension($Path) -ine '.apk') {
        throw '只支持 Android 模拟器的 APK 产物，未执行安装。'
    }
    $info = Get-AndroidAppInfo $Target.Tool $Path
    $identifier = '\A[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)+\z'
    if ($info.Bundle -cnotmatch $identifier -or $info.Entry -cnotmatch $identifier) {
        throw '未能核对 APK 包名和桌面启动入口，未执行安装。'
    }
    Write-Status "目标设备 $($Target.Name)（$($Target.Id)）"
    Write-Status "安装包 $Path"
    Write-Status "应用 $($info.Bundle) · $($info.Entry)"
    if (!(Confirm-Step '回车安装并启动，将覆盖同包名应用。输入 n 跳过。' -AllowSkip)) { return }
    Assert-SelectedDevice $Platform $Device $Target
    try {
        $result = Invoke-DeviceTool -Tool $Target.Tool -Arguments @('-s', $Target.Id, 'install', '-r', $Path) -TimeoutSeconds 180
        if ($result -cnotmatch '(?m)^Success\s*$') { throw 'adb 未返回安装成功回执。' }
    } catch { throw "安装失败，未启动。$($_.Exception.Message)" }
    Assert-SelectedDevice $Platform $Device $Target
    $arguments = @('-s', $Target.Id, 'shell', 'am', 'start', '-W', '--user', 'current', '-n', "$($info.Bundle)/$($info.Entry)")
    try {
        $result = Invoke-DeviceTool -Tool $Target.Tool -Arguments $arguments -TimeoutSeconds 60
        if ($result -notmatch '(?m)^Status:\s+ok\s*$') { throw '设备未返回启动成功回执。' }
    } catch { throw "已安装，启动失败。$($_.Exception.Message)" }
    Write-Status "已在 $($Target.Name) 上安装并启动 $($info.Bundle)。"
}

# Android 只保存两项凭据。另一个入口保留可交给 Mac 的模拟器模板。
function Save-ApiProfile([bool]$Android) {
    Open-Portal
    if ($Android) {
        $json = ConvertTo-Json -InputObject ([ordered]@{
            api_id = Read-AppValue 'api_id'
            api_hash = Read-AppValue 'api_hash'
        })
    } else { $json = New-SimulatorJson }
    if (!(Confirm-Step '回车将配置另存到当前用户私有目录，输入 n 取消。' -AllowSkip)) {
        throw [OperationCanceledException]::new()
    }
    try {
        $path = if ($Android) { New-AndroidProfilePath } else { Get-PrivatePath }
        Save-PrivateFile $path $json
    } catch { throw '无法安全保存配置，请检查本地应用数据目录、磁盘空间与访问权限。' }
    Write-Status "已保存 $path"
    Write-Status '仅校验格式，未发起登录。配置、构建记录和应用均可能含有凭据，请勿分享。' Yellow
    return $path
}

function Start-ApiSetup {
    Show-Guide
    if ($Help) { return 0 }
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or !$script:Interactive) {
        Write-Status '请在 Windows 上双击同名 .cmd 使用交互终端。向导不接受管道或文件中的凭据。' Red
        return 2
    }
    $null = Confirm-Step '回车继续。'
    while ($true) {
        $mode = Select-GuideItem '选择操作，回车确认，Esc 取消。' @('Android · 从源码编译并运行模拟器','仅保存 API 配置，供 Mac 导入')
        if ($mode -eq 1) {
            $null = Save-ApiProfile $false
            Write-Status '将 JSON 安全传到自己的 Mac，在 Mac API 配置向导中导入。'
            return 0
        }
        $root = Read-AndroidSource
        Write-Status "Android 工程 $root"
        Write-Status '构建会执行该工程的 Gradle 脚本、下载依赖并使用你的应用凭据。请先确认来源可信。' Yellow
        if (!(Confirm-Step '回车体检环境并准备构建，输入 n 返回。' -AllowSkip)) { continue }
        Initialize-AndroidBuild $root
        $device = Select-AndroidDevice -Root $root
        if (!$device) { continue }
        Write-Status "已选 Android 模拟器 $($device.Name)"
        $profilePath = Save-ApiProfile $true
        if (!(Confirm-Step '回车编译并打开所选模拟器。安装前会再确认。输入 n 只保存配置。' -AllowSkip)) { return 0 }
        if (!(Test-AndroidSource $root)) { throw '工程目录已变化，未开始构建。' }
        $apk = Build-AndroidApp $root $profilePath
        Write-Status "正在启动 Android 模拟器 $($device.Name)" Cyan
        try { $target = Start-AndroidDevice $device } finally { Clear-DeviceProgress }
        Install-LocalApp 'Android' $device $target $apk
        return 0
    }
}

# 直接运行 ps1 时也要恢复调用方的开发环境。
$savedEnvironment = @{}
$script:ProgressWidth = 0
try {
    foreach ($name in 'JAVA_HOME','ANDROID_HOME','ANDROID_SDK_ROOT','ANDROID_NDK_HOME') {
        $savedEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
    }
    $result = Start-ApiSetup
} catch [OperationCanceledException] {
    $result = 130
} catch [System.Management.Automation.PipelineStoppedException] {
    $result = 130
} catch {
    Clear-DeviceProgress
    # 只输出向导主动提供的诊断，不打印运行时异常中的参数或源码行。
    if ($_.Exception -is [System.Management.Automation.RuntimeException] -and $_.TargetObject -is [string]) {
        Write-Status $_.Exception.Message Red
    } else {
        Write-Status "操作未完成，请检查上一步的工具和文件权限。脚本行号 $($_.InvocationInfo.ScriptLineNumber)。" Red
    }
    $result = 1
} finally {
    foreach ($name in $savedEnvironment.Keys) { [Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name], 'Process') }
}
if ($result -eq 130) { Write-Status '已取消。' Yellow }
if ($result -eq 0) { Write-Status '退出码 0' } else { Write-Status "退出码 $result" Red }
exit $result
