#requires -Version 5.1
<#
.SYNOPSIS
【WindowsOS】Telegram API 配置.ps1 | Jobs
Created by Jobs on 2026年12月27日，星期日.
在 Windows 上准备 Telegram iOS 的模拟器私有 JSON。双击同名 cmd，或使用 -Help。
.DESCRIPTION
经确认打开官方网页，由本人登录和申请应用。只在交互终端读取 API ID 和 API Hash。
保存到当前用户的本地应用数据目录，已有文件保留。脚本不自动登录、不传输配置、不记录日志。
#>
[CmdletBinding()]
param([switch]$Help)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:Portal = 'https://my.telegram.org/'
$script:Interactive = $Host.Name -eq 'ConsoleHost' -and
    ![Console]::IsInputRedirected -and ![Console]::IsOutputRedirected
$script:Color = $script:Interactive -and !(Test-Path Env:NO_COLOR) -and
    $env:TERM -ne 'dumb' -and $env:PLAIN_OUTPUT -ne '1' -and $env:IS_SOURCETREE_RUNTIME -ne '1'

function Write-Status([string]$Message, [string]$Color = 'Green') {
    if (!$script:Color) {
        Write-Host $Message
    } elseif ($Message -eq $script:Portal -and $Host.UI.PSObject.Properties['SupportsVirtualTerminal'] -and $Host.UI.SupportsVirtualTerminal) {
        Write-Host ("{0}[32;4m{1}{0}[0m" -f [char]27, $Message)
    } else {
        Write-Host $Message -ForegroundColor $Color
    }
}

function Show-Guide {
    Write-Status 'Telegram iOS · 准备自己的 API 配置'
    Write-Status '本向导只为 iOS 模拟器准备 JSON。只读源码时不用申请。生成工程、编译和运行需要 Mac 与 Xcode。'
    Write-Status '浏览器中由你登录 Telegram 并进入 API development tools。已有应用可直接查看，没有再创建。'
    Write-Status $script:Portal
    Write-Status '终端只接收 api_id 和 api_hash。不要输入手机号、登录验证码、密码或机器人令牌。'
    Write-Status '配置以明文保存到 %LOCALAPPDATA%\JobsDocs\Telegram-iOS，仅给当前用户授权。已有配置另存，不上传、不写日志。'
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
    if (Confirm-Step '回车打开 Telegram 官方网页，已有两项凭据可输入 n 回车跳过。' -AllowSkip) {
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
function Get-PrivatePath {
    $base = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)
    if (!$base -or $base -notmatch '^[A-Za-z]:\\') { throw 'local folder' }
    $folder = [IO.Path]::Combine($base, 'JobsDocs', 'Telegram-iOS')
    for ($dir = [IO.DirectoryInfo]::new($folder); $null -ne $dir; $dir = $dir.Parent) {
        if (!$dir.Exists) { continue }
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'link' }
        if (Test-Path -LiteralPath ([IO.Path]::Combine($dir.FullName, '.git'))) { throw 'git' }
    }
    $path = [IO.Path]::Combine($folder, 'configuration.json')
    if (Test-Path -LiteralPath $path) {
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

function Start-ApiSetup {
    Show-Guide
    if ($Help) { return 0 }
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or !$script:Interactive) {
        Write-Status '请在 Windows 上双击同名 .cmd 使用交互终端。向导不接受管道或文件中的凭据。' Red
        return 2
    }
    $null = Confirm-Step '回车开始配置。'
    $path = Get-PrivatePath
    Write-Status "将保存到 $path" Cyan
    Open-Portal
    $json = New-SimulatorJson
    if (!(Confirm-Step '格式已通过。回车写入私有文件，输入 n 回车放弃。' -AllowSkip)) { return 130 }
    Save-PrivateFile $path $json
    Write-Status "已保存 $path"
    Write-Status '格式检查不能验证 Telegram 是否接受这组凭据。请勿把配置交给他人或提交到 Git。'
    Write-Status '请通过自己的安全渠道将文件传到 Mac 的私有目录，在「【MacOS】Telegram API 配置.command」中导入。'
    Write-Status '在 Mac 重新生成工程、编译并运行模拟器，旧安装包不会自动更新。'
    return 0
}

try {
    $result = Start-ApiSetup
} catch [OperationCanceledException] {
    $result = 130
} catch [System.Management.Automation.PipelineStoppedException] {
    $result = 130
} catch {
    # 底层异常可能携带参数，仅报告可执行的排查方向。
    Write-Status '配置未完成。请核对终端、目标目录和本机磁盘访问控制权限。原文件不会被覆盖。' Red
    $result = 1
}
if ($result -eq 130) { Write-Status '已取消。' Yellow }
if ($result -eq 0) { Write-Status '退出码 0' } else { Write-Status "退出码 $result" Red }
exit $result
