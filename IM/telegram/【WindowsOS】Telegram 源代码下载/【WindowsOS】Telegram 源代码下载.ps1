#requires -Version 5.1
<#
.SYNOPSIS
从 Telegram 官方 Git 仓库获取一份可复用的源码。双击同名 cmd 或用 -Help 查询参数。
.DESCRIPTION
默认在脚本旁浅拉取报告对应的 iOS 版本。可选递归获取子模块和打开对应 IDE 或资源管理器。
按 Ctrl+C 取消。已有目录只能交互确认替换，成功后保留可恢复备份。日志写入系统临时目录。
#>
[CmdletBinding()]
param(
    [ValidateSet('ios','android','android-x','desktop','macos','web-k','web-a','tdlib')]
    [string]$Client = 'ios',
    [switch]$Latest,
    [string]$Dest,
    [switch]$Reuse,
    [switch]$Submodules,
    [switch]$NoProject,
    [switch]$Open,
    [ValidateSet('auto','current')][string]$Network,
    [switch]$Yes,
    [switch]$Help
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:Fixed = '4334a025cfdfcbf10ed5d98d5f07914797e7c19f'
$script:WindowsHost = [Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT
$script:Interactive = ![Console]::IsInputRedirected -and ![Console]::IsOutputRedirected
$script:Color = $script:Interactive -and !(Test-Path Env:NO_COLOR) -and $env:TERM -ne 'dumb' -and
    $env:PLAIN_OUTPUT -ne '1' -and $env:IS_SOURCETREE_RUNTIME -ne '1'
$script:Log = ''
$script:ExitCode = 1
$script:Proxy = ''
$script:ProxyChecked = $false
$script:UseProxy = $false
$script:Mode = $Network
$script:MainMenu = ($PSBoundParameters.Count -eq 0)
$script:Catalog = [ordered]@{
    'ios'       = @('TelegramMessenger/Telegram-iOS','Telegram/Telegram-iOS/main.m','在 Windows 上直接读 main.m。生成 iOS 工程需要 Mac 和 Xcode。')
    'android'   = @('TelegramMessenger/Telegram-Android','settings.gradle','用 Android Studio 打开源码根目录，从 TMessagesProj 模块的 LaunchActivity.java 开始。')
    'android-x' = @('TGX-Android/Telegram-X','settings.gradle.kts','用 Android Studio 打开源码根目录，从 app 模块的 MainActivity.java 开始。')
    'desktop'   = @('telegramdesktop/tdesktop','CMakeLists.txt','在 Visual Studio 中选择“打开文件夹”，选中 CMake 源码根目录，读 Telegram/SourceFiles/main.cpp。')
    'macos'     = @('TelegramMessenger/telegram-macos','Telegram-Mac','在 Windows 上读 Telegram-Mac/app/main.swift。在 Mac 上打开 Telegram-Mac.xcworkspace。')
    'web-k'     = @('morethanwords/tweb','package.json','用 VS Code 打开源码根目录，从 src/index.ts 开始。')
    'web-a'     = @('Ajaxy/telegram-tt','package.json','用 VS Code 打开源码根目录，从 src/index.tsx 开始。')
    'tdlib'     = @('tdlib/td','CMakeLists.txt','在 Visual Studio 中打开 CMake 源码根目录。TDLib 是客户端库，可从 td/telegram/Client.cpp 开始。')
}

function Write-Status([string]$Message, [string]$Color = 'Green') {
    if ($script:Color) {
        if ($Message -match '^https://' -and $Host.UI.PSObject.Properties['SupportsVirtualTerminal'] -and $Host.UI.SupportsVirtualTerminal) {
            Write-Host ("{0}[32;4m{1}{0}[0m" -f [char]27,$Message)
        } else { Write-Host $Message -ForegroundColor $Color }
    } else { Write-Host $Message }
    if ($script:Log) {
        [IO.File]::AppendAllText($script:Log, "$Message`r`n", [Text.UTF8Encoding]::new($false))
    }
}

function Stop-Download([string]$Why, [int]$Code = 1) {
    $script:ExitCode = $Code
    throw $Why
}

function Read-Choice([string]$Prompt, [string[]]$Allowed, [string]$Default) {
    if (!$script:Interactive) { Stop-Download '这一步需要交互终端，已停止。自动化可使用 -Yes 和明确的操作参数。' 2 }
    while ($true) {
        Write-Status "$Prompt  q 或 Ctrl+C 取消" Red
        $answer = [Console]::ReadLine()
        if ($null -eq $answer -or $answer -eq 'q') { Stop-Download '已取消。' 130 }
        if ($answer.Length -eq 0) { return $Default }
        if ($answer -in $Allowed) { return $answer.ToLowerInvariant() }
        Write-Status '请按提示输入。' Yellow
    }
}

function Select-Client {
    $rows = @('ios     4334a025cfdf','ios     latest','android latest','android-x latest',
              'desktop latest','macos   latest','web-k   latest','web-a   latest','tdlib   latest')
    $fzf = Get-Command fzf -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($fzf) {
        Write-Status '选择客户端。输入名称筛选，方向键选择，回车确认，Esc 取消。'
        $row = $rows | & $fzf.Source --sync --no-multi --no-sort --layout=reverse --border --prompt='Telegram > '
        if ($LASTEXITCODE -ne 0 -or $row -notin $rows) { Stop-Download '菜单已取消。' 130 }
    } else {
        for ($i = 0; $i -lt $rows.Count; $i++) { Write-Status "$($i+1)  $($rows[$i])" }
        $index = Read-Choice '输入编号，回车默认选 1。' ([string[]](1..9)) '1'
        $row = $rows[[int]$index - 1]
    }
    return ($row -split '\s+')
}

function Get-LocalProxy([string]$Root) {
    if (!$script:WindowsHost -or $script:Mode -ne 'auto') { return }
    foreach ($key in 'HTTP_PROXY','HTTPS_PROXY','ALL_PROXY','NO_PROXY') {
        if (Test-Path "Env:$key") { return }
    }
    # 已明确配置 Git 代理时，沿用原设置，避免再做地区请求。
    $keys = Invoke-Git @('-C',$Root,'config','--name-only','--list')
    if ($keys -match '(?im)^(http(\..*)?|remote\..*)\.proxy$') { return }
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    $settings = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
    if (!$settings -or !$settings.PSObject.Properties['ProxyEnable'] -or !$settings.ProxyEnable) { return }
    foreach ($property in 'AutoConfigURL','ProxyOverride') {
        if ($settings.PSObject.Properties[$property] -and $settings.$property) { return }
    }
    if ($settings.PSObject.Properties['ProxyServer'] -and
        $settings.ProxyServer -match '^(?:http://)?(127\.0\.0\.1|localhost):(\d{1,5})$') {
        $port = [int]$Matches[2]
        if ($port -gt 0 -and $port -le 65535) { return "http://127.0.0.1:$port" }
    }
}

function Select-Network([string]$Proxy) {
    if (!$Proxy -or $script:ProxyChecked) { return }
    $script:ProxyChecked = $true
    $curl = Get-Command curl.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$curl) { Write-Status '没有可用的 curl.exe，沿用原连接。' Yellow; return }
    $target = 'https://www.cloudflare.com/cdn-cgi/trace'
    Write-Status '正在判断公网出口地区。'
    Write-Status $target
    $ErrorActionPreference = 'Continue'
    $trace = @(& $curl.Source -q --silent --fail --proto '=https' --noproxy '*' --connect-timeout 2 --max-time 3 --max-filesize 4096 --write-out '\n%{http_code}\n' -- $target 2>$null)
    $rc = $LASTEXITCODE
    $regions = @($trace | Where-Object { $_ -cmatch '^loc=' })
    if ($rc -eq 0 -and $trace.Count -gt 0 -and $trace[-1] -ceq '200' -and $regions.Count -eq 1 -and $regions[0] -ceq 'loc=CN') {
        $script:Proxy = $Proxy
        $script:UseProxy = $true
        Write-Status '出口地区 CN，本次仅对 GitHub 传输优先使用本机代理。'
    } else { Write-Status '出口非 CN 或无法确认，沿用原连接。' }
}

# 捕获短查询的结果。长传输只保留分类，避免把远端诊断和代理信息写入日志。
function Invoke-Git([string[]]$Arguments, [switch]$Optional) {
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    $lines = @(& $script:Git @Arguments 2>$null)
    $rc = $LASTEXITCODE
    if ($rc -ne 0) {
        if ($Optional) { return '' }
        Stop-Download "Git 操作 $($Arguments[0]) 失败，退出码 $rc。请检查仓库、路径和权限。" $rc
    }
    return ($lines -join "`n")
}

function Invoke-Transfer([string]$Root, [string]$Step, [string[]]$Command) {
    $keys = Invoke-Git @('-C',$Root,'config','--name-only','--list')
    $canSwitch = $script:Proxy -and $keys -notmatch '(?im)^(http(\..*)?|remote\..*)\.proxy$'
    $delay = 2
    $attempt = 0
    while ($true) {
        $attempt++
        $options = @('-C',$Root,'-c','credential.helper=')
        $route = '原连接'
        if ($canSwitch -and $script:UseProxy) {
            $options += @('-c',"http.https://github.com/.proxy=$script:Proxy")
            $route = '本机代理'
        }
        if ($keys -notmatch '(?im)^http(\..*)?\.version$') { $options += @('-c','http.version=HTTP/1.1') }
        if ($keys -notmatch '(?im)^http(\..*)?\.lowspeed(limit|time)$') {
            if ($canSwitch -and !$script:UseProxy -and $attempt -le 2) {
                $options += @('-c','http.lowSpeedLimit=32768','-c','http.lowSpeedTime=60')
            } else { $options += @('-c','http.lowSpeedLimit=1','-c','http.lowSpeedTime=90') }
        }
        Write-Status "$Step · $route · 第 $attempt 次" Cyan
        $params = $options + $Command
        $retry = $false
        $fatal = $false
        $ErrorActionPreference = 'Continue'
        $PSNativeCommandUseErrorActionPreference = $false
        & $script:Git @params 2>&1 | ForEach-Object {
            $line = "$_"
            if ($line -match 'no space left|disk quota|read-only|permission denied|unable to write|cannot lock ref|authentication failed|could not read username|repository not found|not our ref|certificate|error: 40[1347]') { $fatal = $true }
            if ($line -match 'curl (18|28|5[256]|92)|early EOF|unexpected disconnect|partial file|timed? out|timeout|too slow|could not resolve|connection (reset|refused)|failed to connect|remote end hung up|broken pipe|HTTP (429|5\d\d)|error: (408|429|5\d\d)') { $retry = $true }
            if ($line -match '^(remote: )?(Receiving objects|Resolving deltas|Counting objects|Updating files|Compressing objects):\s+.*') {
                if ($script:Interactive) {
                    $width = [Math]::Max(1,[Console]::WindowWidth - 1)
                    $visible = $line.Substring(0,[Math]::Min($line.Length,$width))
                    Write-Host -NoNewline ("`r" + $visible.PadRight($width))
                }
            }
        }
        $rc = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($script:Interactive) { Write-Host '' }
        if ($rc -eq 0) { Write-Status "$Step 完成。"; return }
        if ($rc -in @(129,130,143,-1073741510)) { Stop-Download '已停止传输。' 130 }
        if ($fatal -or !$retry) { Stop-Download "$Step 失败，Git 退出码 $rc。请检查磁盘、权限和仓库状态。" $rc }
        if ($canSwitch) { $script:UseProxy = !$script:UseProxy }
        Write-Status "$Step 连接中断，退出码 $rc。$delay 秒后重试，Ctrl+C 取消。" Yellow
        Start-Sleep -Seconds $delay
        $delay = [Math]::Min(30, $delay * 2)
    }
}

# 让 Git 自己管理稀疏检出。文件名按 NUL 分隔，避免中文、引号和空格被重新解析。
function Set-CompatibleCheckout([string]$Root, [string]$Revision) {
    if (!$script:WindowsHost) { return }
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $script:Git
    $info.WorkingDirectory = $Root
    $info.Arguments = "ls-tree -rz --name-only $Revision"
    $info.UseShellExecute = $false
    $info.RedirectStandardOutput = $true
    $info.StandardOutputEncoding = [Text.Encoding]::UTF8
    $p = [Diagnostics.Process]::Start($info)
    try {
        $names = $p.StandardOutput.ReadToEnd()
        $p.WaitForExit()
        if ($p.ExitCode -ne 0) { Stop-Download '无法检查 Windows 文件名。' $p.ExitCode }
    } finally { $p.Dispose() }
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $exclude = [Collections.Generic.List[string]]::new()
    foreach ($path in $names.Split([char]0)) {
        if (!$path) { continue }
        $invalid = $path -match '[\x00-\x1f<>:"\\|?*]|[. ](/|$)|(^|/)(con|prn|aux|nul|com[1-9]|lpt[1-9])(\.|/|$)'
        if (!$invalid -and $seen.Add($path)) { continue }
        if ($path -match '[\r\n]') { Stop-Download '此版本含换行文件名，建议在 WSL 的 Linux 文件系统中检出。' }
        $literal = $path -replace '([\\*?\[\] ])','\$1'
        $exclude.Add("!/$literal")
    }
    if (!$exclude.Count) { return }
    $list = Join-Path $Root '.git/info/sparse-checkout'
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($list))
    [IO.File]::WriteAllLines($list, [string[]](@('/*') + $exclude.ToArray()), [Text.UTF8Encoding]::new($false))
    $null = Invoke-Git @('-C',$Root,'config','--local','core.sparseCheckout','true')
    $null = Invoke-Git @('-C',$Root,'config','--local','core.sparseCheckoutCone','false')
    Write-Status "Windows 无法直接还原 $($exclude.Count) 个路径，已做稀疏检出。清单在 .git/info/sparse-checkout。" Yellow
}

function Test-Link([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    return ($null -ne $item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0)
}

function Assert-Target([string]$Root) {
    # 同时保护默认目录名与重定向后的实际路径，例如 OneDrive 里的桌面。
    $protectedPaths = @($PSScriptRoot,$HOME,(Get-Location).ProviderPath)
    foreach ($name in 'Desktop','Documents','Downloads','Music','Videos','Pictures') {
        $protectedPaths += Join-Path $HOME $name
    }
    if ($script:WindowsHost) {
        foreach ($special in [Enum]::GetValues([Environment+SpecialFolder])) {
            $protectedPaths += [Environment]::GetFolderPath($special)
        }
        $shellKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
        $folders = Get-ItemProperty -LiteralPath $shellKey -ErrorAction SilentlyContinue
        if ($folders) {
            foreach ($item in $folders.PSObject.Properties) {
                if ($item.Name -notlike 'PS*' -and $item.Value -is [string]) {
                    $protectedPaths += [Environment]::ExpandEnvironmentVariables($item.Value)
                }
            }
        }
        # 拒绝经父目录的 NTFS 联接点绕到别处。主目录的父目录不参与主动创建。
        $cursor = [IO.DirectoryInfo]::new($Root)
        while ($null -ne $cursor) {
            if ($cursor.Name -match '[. ]$' -or (Test-Link $cursor.FullName)) {
                Stop-Download '目标路径包含链接、联接点或尾随空格和句点，请换一个本地路径。' 2
            }
            $cursor = $cursor.Parent
        }
    }
    foreach ($protected in $protectedPaths) {
        if (!$protected) { continue }
        if ($protected -eq $Root -or $protected.StartsWith($Root+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)) {
            Stop-Download '不能直接替换脚本目录、系统目录、桌面、文档、下载或当前工作目录。请使用独立子目录。' 2
        }
    }
}

function Assert-SourceFiles([string]$Root) {
    $paths = @($script:Catalog[$Client][1])
    if ($Client -eq 'ios') { $paths += @('versions.json','build-system/Make/Make.py') }
    if ($Client -eq 'macos') { $paths = @('Telegram-Mac.xcworkspace/contents.xcworkspacedata','Telegram.xcodeproj/project.pbxproj') }
    foreach ($relative in $paths) {
        $file = Join-Path $Root $relative
        if (![IO.File]::Exists($file) -or (Test-Link $file)) {
            Stop-Download "未找到预期的客户端入口 $relative，已保留原目录。请核对上游结构。" 2
        }
        $null = Invoke-Git @('-C',$Root,'cat-file','-e',"HEAD:$relative")
    }
}

function Move-OldSource([string]$Backup) {
    # 文件夹过大时系统回收站有可能降级为永久删除，只在同一固定磁盘上移动旧版。
    if ($script:WindowsHost -and $Backup -match '^[a-z]:\\') {
        try {
            $local = [Environment]::GetFolderPath('LocalApplicationData')
            $volume = [IO.Path]::GetPathRoot($Backup)
            if ($local -and [IO.Path]::GetPathRoot($local) -eq $volume -and
                [IO.DriveInfo]::new($volume).DriveType -eq [IO.DriveType]::Fixed) {
                $archive = Join-Path $local 'Telegram-Source-Downloader\Backups'
                $target = Join-Path $archive ([IO.Path]::GetFileName($Backup))
                Assert-Target $target
                if (Test-Link $Backup) { throw '检测到链接。' }
                [void][IO.Directory]::CreateDirectory($archive)
                Assert-Target $target
                [IO.Directory]::Move($Backup,$target)
                Write-Status "旧版已移入备份区，可从这里恢复 $target" Yellow
                return
            }
        } catch { Write-Status '无法移入同盘备份区，保留原地备份。' Yellow }
    }
    Write-Status "旧版保留在 $Backup" Yellow
}

function Confirm-Repository([string]$Root) {
    $metadata = Join-Path $Root '.git'
    if ((Test-Link $Root) -or (Test-Link $metadata) -or ![IO.Directory]::Exists($metadata)) {
        Stop-Download '此路径不是可复用的独立 Git 源码目录。请用 -Dest 另选新目录。' 2
    }
    $origin = Invoke-Git @('-C',$Root,'remote','get-url','origin')
    $head = Invoke-Git @('-C',$Root,'rev-parse','--verify','HEAD')
    if ($origin -cne $script:Url -or $head -notmatch '^[0-9a-f]{40}$' -or
        ($script:Ref -ne 'HEAD' -and $head -cne $script:Ref)) {
        Stop-Download '仓库来源或版本不符，已保留原目录。' 2
    }
    Assert-SourceFiles $Root
    return $head
}

function New-SourceTree([string]$Root) {
    [void][IO.Directory]::CreateDirectory($Root)
    $null = Invoke-Git @('init','-q','--template=',$Root)
    $null = Invoke-Git @('-C',$Root,'remote','add','origin',$script:Url)
    if ($script:WindowsHost) {
        $null = Invoke-Git @('-C',$Root,'config','--local','core.longpaths','true')
        $null = Invoke-Git @('-C',$Root,'config','--local','core.symlinks','false')
    }
    Invoke-Transfer $Root '获取主仓' @('fetch','--progress','--depth=1','--no-tags','origin',$script:Ref)
    $sha = Invoke-Git @('-C',$Root,'rev-parse','--verify','FETCH_HEAD')
    if ($sha -notmatch '^[0-9a-f]{40}$' -or ($script:Ref -ne 'HEAD' -and $sha -cne $script:Ref)) {
        Stop-Download '收到的提交与目标不一致，已停止。'
    }
    Set-CompatibleCheckout $Root $sha
    $null = Invoke-Git @('-C',$Root,'checkout','--quiet','--detach',$sha)
    if ((Confirm-Repository $Root) -cne $sha) { Stop-Download '检出提交与下载结果不一致。' }
    $null = Invoke-Git @('-C',$Root,'config','--local','jobs.imRevision',$sha)
}

function Publish-Source([string]$Root, $Original) {
    # 替换前先把新树放在同一卷中。发生冲突时两份都保留，禁止覆盖后来出现的文件。
    $stage = "$Root.partial-$([Guid]::NewGuid().ToString('N'))"
    $backup = "$Root.backup-$([Guid]::NewGuid().ToString('N'))"
    try {
        New-SourceTree $stage
        Assert-Target $Root
        if ($null -ne $Original) {
            $now = Get-Item -LiteralPath $Root -Force
            if ((Test-Link $Root) -or !$now.PSIsContainer -or $now.CreationTimeUtc -ne $Original.CreationTimeUtc -or
                $now.LastWriteTimeUtc -ne $Original.LastWriteTimeUtc) { Stop-Download '目标目录已变化，已停止替换。' }
            [IO.Directory]::Move($Root,$backup)
            Write-Status "旧版临时备份 $backup" Yellow
        }
        [IO.Directory]::Move($stage,$Root)
        if ($null -ne $Original) { Move-OldSource $backup }
    } finally {
        if ([IO.Directory]::Exists($backup) -and !(Test-Path -LiteralPath $Root) -and !(Test-Link $Root)) {
            [IO.Directory]::Move($backup,$Root)
            Write-Status '已恢复原目录。' Yellow
        }
        if ([IO.Directory]::Exists($stage) -and !(Test-Link $stage)) {
            Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
            if ([IO.Directory]::Exists($stage)) { Write-Status "临时目录未能清理，请检查 $stage" Yellow }
        }
    }
}

function Find-Editor([string]$Kind) {
    if (!$script:WindowsHost) { return }
    $paths = @()
    switch ($Kind) {
        'Studio' {
            $paths += "$env:ProgramFiles\Android\Android Studio\bin\studio64.exe"
            $name = 'studio64.exe'
        }
        'Visual Studio' {
            $name = 'devenv.exe'
            foreach ($edition in 'Community','Professional','Enterprise') {
                foreach ($version in '18','2022') {
                    $paths += "$env:ProgramFiles\Microsoft Visual Studio\$version\$edition\Common7\IDE\devenv.exe"
                }
            }
        }
        default {
            $name = 'Code.exe'
            $paths += "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
            $paths += "$env:ProgramFiles\Microsoft VS Code\Code.exe"
        }
    }
    foreach ($path in $paths) { if ([IO.File]::Exists($path)) { return $path } }
    $found = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.Source }
}

function Show-Source([string]$Root, [string]$Identifier) {
    $entry = Join-Path $Root $script:Catalog[$Identifier][1]
    Write-Status "源码根目录 $Root" Cyan
    if (Test-Path -LiteralPath $entry) { Write-Status "从这里开始读 $entry" }
    else { Write-Status '上游的入口路径可能已变化，请从根目录 README 开始。' Yellow }
    Write-Status $script:Catalog[$Identifier][2]
    if (!$script:WindowsHost -or (!$Open -and ($Yes -or $NoProject))) { return }
    $kind = 'VS Code'
    if ($Identifier -like 'android*') { $kind = 'Studio' }
    if ($Identifier -in 'desktop','tdlib') { $kind = 'Visual Studio' }
    $editor = Find-Editor $kind
    if ($editor) {
        $label = [IO.Path]::GetFileName($editor)
        Write-Status '打开 IDE 可能提示信任项目或自动加载依赖。请先检查来源和配置。' Yellow
    } else {
        $editor = Join-Path $env:SystemRoot 'explorer.exe'
        $label = '资源管理器'
    }
    if (!$Open -and ((Read-Choice "用 $label 打开目录？[y/N]" @('y','n') 'n') -ne 'y')) { return }
    Start-Process -FilePath $editor -ArgumentList ('"' + $Root + '"') -ErrorAction Stop
    Write-Status "已将路径交给 $label。"
}

# 只在已选 Git 业务中体检，按官方稳定版补装或升级 Git for Windows。
function Invoke-JobsWindowsGitHealth {
    param([switch]$ProbeOnly)
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { return }
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    $ProgressPreference = 'SilentlyContinue'
    # 版本号第四段为 Windows 打包修订号，不能只比较 Git 主版本。
    function Read-JobsGitVersion([string]$Exe) {
        try {
            $line = & $Exe --version 2>$null
            if ($LASTEXITCODE -eq 0 -and [string]$line -match '^git version (\d+\.\d+\.\d+)\.windows\.(\d+)\s*$') {
                return [version]($Matches[1] + '.' + $Matches[2])
            }
        } catch [Management.Automation.PipelineStoppedException] { throw }
        catch { return $null }
    }
    # 优先保留已有 PATH 和动态代理，另查安装器登记位置及未刷新到本进程的标准目录。
    function Find-JobsWindowsGit([version]$Minimum) {
        $paths = @(Get-Command git.exe -All -CommandType Application -ErrorAction SilentlyContinue |
            ForEach-Object { $_.Source })
        foreach ($key in 'HKCU:\Software\GitForWindows','HKLM:\Software\GitForWindows') {
            $root = Get-ItemPropertyValue -LiteralPath $key -Name InstallPath -ErrorAction SilentlyContinue
            if ($root) { $paths += [IO.Path]::Combine($root,'cmd','git.exe') }
        }
        foreach ($base in $env:ProgramW6432,$env:ProgramFiles,$env:LOCALAPPDATA) {
            if (-not $base) { continue }
            $sub = if ($base -eq $env:LOCALAPPDATA) { 'Programs\Git\cmd\git.exe' } else { 'Git\cmd\git.exe' }
            $paths += [IO.Path]::Combine($base,$sub)
        }
        $seen = @{}
        foreach ($exe in $paths) {
            if ($seen[$exe] -or -not [IO.Path]::IsPathRooted($exe) -or -not [IO.File]::Exists($exe)) { continue }
            $seen[$exe] = $true
            $version = Read-JobsGitVersion $exe
            if ($version -and $version -ge $Minimum) {
                return [pscustomobject]@{ Path = $exe; Version = $version }
            }
        }
    }
    # 同一发行页只允许对应架构的唯一正式安装器，校验后持有只读句柄直至安装结束。
    function Install-JobsWindowsGit($Release, [version]$Target) {
        $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
        $suffix = switch ($arch) {
            'AMD64' { '64-bit' }
            'ARM64' { 'arm64' }
            default { throw "Git for Windows 未支持此架构 $arch。" }
        }
        $number = if ($Target.Revision -eq 1) { $Target.ToString(3) } else { $Target.ToString() }
        $name = "Git-$number-$suffix.exe"
        $url = 'https://github.com/git-for-windows/git/releases/download/' + $Release.tag_name + '/' + $name
        $assets = @($Release.assets | Where-Object { $_.name -ceq $name })
        if ($assets.Count -ne 1 -or $assets[0].browser_download_url -cne $url -or
            $assets[0].size -le 0 -or $assets[0].digest -cnotmatch '^sha256:[a-f0-9]{64}$') {
            throw "Git for Windows 官方安装包或 SHA-256 无法核实，已停止。$name"
        }
        $file = [IO.Path]::Combine([IO.Path]::GetTempPath(),('JobsGit-' + [guid]::NewGuid().ToString('N') + '.exe'))
        Write-Host "Git for Windows 安装或升级至 $Target，使用官方安装器默认位置及已有配置。$url"
        try {
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file -TimeoutSec 300
            $stream = [IO.File]::Open($file,'Open','Read','Read')
            try {
                if ($stream.Length -ne $assets[0].size -or
                    ('sha256:' + (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash) -ine $assets[0].digest) {
                    throw 'Git for Windows 安装包大小或 SHA-256 不符。'
                }
                $options = @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART','/NOCLOSEAPPLICATIONS','/SP-')
                $setup = Start-Process -FilePath $file -ArgumentList $options -PassThru -Wait
                if ($setup.ExitCode -ne 0) { throw "Git for Windows 安装失败，退出码 $($setup.ExitCode)。" }
            } finally { $stream.Dispose() }
        } finally { [IO.File]::Delete($file) }
    }
    $mutex = [Threading.Mutex]::new($false, 'Local\Jobs.GitForWindows.Health')
    $locked = $false
    $tls = [Net.ServicePointManager]::SecurityProtocol
    try {
        try { $locked = $mutex.WaitOne(300000) }
        catch [Threading.AbandonedMutexException] { $locked = $true }
        if (-not $locked) { throw '等待另一项 Git 安装超时，请稍后重试。' }
        $git = Find-JobsWindowsGit ([version]'0.0')
        $release = $null
        $target = [AppDomain]::CurrentDomain.GetData('Jobs.GitForWindows.StableVersion')
        if (-not $target -or -not $git -or $git.Version -lt $target) {
            if ($PSVersionTable.PSVersion.Major -le 5) {
                [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
            }
            try {
                $release = Invoke-RestMethod -UseBasicParsing -TimeoutSec 15 -Uri 'https://api.github.com/repos/git-for-windows/git/releases/latest'
            } catch [Management.Automation.PipelineStoppedException] { throw }
            catch {
                if (-not $git -or ($target -and $git.Version -lt $target)) {
                    throw ('无法获取 Git for Windows 官方稳定版，未继续。' + $_.Exception.Message)
                }
                Write-Warning "未能联网核实 Git 最新版，本次沿用可运行版本 $($git.Version)。"
            }
            if (-not $release -and -not $git) { throw '未取得 Git for Windows 正式版本信息。' }
            if ($release) {
                if ($release.draft -or $release.prerelease -or $release.tag_name -cnotmatch '^v(\d+\.\d+\.\d+)\.windows\.(\d+)$') {
                    throw '无法识别 Git for Windows 官方稳定版。'
                }
                $target = [version]($Matches[1] + '.' + $Matches[2])
                [AppDomain]::CurrentDomain.SetData('Jobs.GitForWindows.StableVersion', $target)
            }
        }
        if ($target -and (-not $git -or $git.Version -lt $target)) {
            $git = Find-JobsWindowsGit $target
            if (-not $git) {
                if ($ProbeOnly) {
                    $needed = [InvalidOperationException]::new("需要安装或升级 Git for Windows 至 $target。")
                    $needed.Data['JobsGitInstallRequired'] = $true
                    throw $needed
                }
                Install-JobsWindowsGit $release $target
                $git = Find-JobsWindowsGit $target
            }
        }
        if (-not $git) { throw "未找到可运行的 Git for Windows $target，请检查安装权限及 PATH。" }
        $current = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $current -or $current.Source -ine $git.Path) {
            $env:Path = [IO.Path]::GetDirectoryName($git.Path) + ';' + $env:Path
        }
        $active = Get-Command git -CommandType Application | Select-Object -First 1
        if ($active.Source -ine $git.Path -or (Read-JobsGitVersion $active.Source) -ne $git.Version) {
            throw '当前进程的 git.exe 复检失败，已停止。'
        }
    } finally {
        if ($PSVersionTable.PSVersion.Major -le 5) { [Net.ServicePointManager]::SecurityProtocol = $tls }
        if ($locked) { $mutex.ReleaseMutex() }
        $mutex.Dispose()
    }
}

# 核对用户选择和本地路径后再进入 Git 工作流。
function Start-Download {
    if ($Help) {
        Write-Status @'
【WindowsOS】Telegram 源代码下载
-Client ios|android|android-x|desktop|macos|web-k|web-a|tdlib
-Latest      iOS 改为默认分支最新提交，其他客户端始终取最新提交
-Dest 路径   自定完整目标目录，默认在脚本旁
-Reuse       复用已核验的工作树，保留本机版本，不更新主仓
-Submodules  获取该提交记录的递归子模块
-NoProject   只读主仓，跳过子模块和打开目录的提问
-Open        同意用对应 IDE 打开目录，缺少 IDE 时用资源管理器
-Network current|auto  沿用原连接，或根据出口地区尝试已启用的本机代理
-Yes         自动模式，不替换已有目录，不主动打开程序
'@
        return
    }
    Write-Status 'Telegram 源代码下载 · Windows'
    Write-Status '使用 Git 浅拉取官方源码，不需要 Telegram 账号。源码默认保存在脚本旁。'
    Write-Status '下载前检查 Git for Windows，缺失会安装，旧版会更新到官方稳定版。'
    Write-Status '已有目录可复用。替换会保留旧版备份。Ctrl+C 停止，运行日志在系统临时目录。'
    if ($NoProject -and $Submodules) { Stop-Download '-NoProject 与 -Submodules 不能同时使用。' 2 }
    if (!$Yes) {
        $null = Read-Choice '按空回车继续。' @() ''
        if ($script:MainMenu) {
            $pick = Select-Client
            $Client = $pick[0]
            $Latest = $pick[1] -eq 'latest'
        }
    }
    $Client = $Client.ToLowerInvariant()
    $repo = $script:Catalog[$Client][0]
    $script:Url = "https://github.com/$repo.git"
    $script:Ref = 'HEAD'
    $suffix = 'latest'
    if ($Client -eq 'ios' -and !$Latest) {
        $script:Ref = $script:Fixed
        $suffix = $script:Fixed.Substring(0,12)
    }
    $root = Join-Path $PSScriptRoot "$($repo.Split('/')[1])-$suffix"
    if ($Dest) { $root = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Dest) }
    $root = [IO.Path]::GetFullPath($root)
    if ($root -eq [IO.Path]::GetPathRoot($root)) { Stop-Download '请为源码指定独立子目录。' 2 }
    $root = $root.TrimEnd([char[]]@('\','/'))
    Assert-Target $root
    Write-Status $script:Url
    Write-Status "目标目录 $root"
    Write-Status "请求版本 $script:Ref"
    $original = Get-Item -LiteralPath $root -Force -ErrorAction SilentlyContinue
    if ((Test-Link $root) -or ($original -and !$original.PSIsContainer)) { Stop-Download '目标是文件或链接，已停止。' 2 }
    $keep = [bool]$Reuse
    if ($original) {
        if (!$keep) {
            if ($Yes) { Stop-Download '目录已存在。请用 -Reuse 复用，或另选空路径。-Yes 不会替换。' 2 }
            Write-Status '新版本检出成功后，原目录会整体移入同盘备份区，不合并本地修改。跨盘时留在同级。' Yellow
            $keep = (Read-Choice '替换现有目录？[Y/n] 回车替换，输入 n 沿用现有源码。' @('y','n') 'y') -eq 'n'
        }
    } elseif ($keep) { Stop-Download '没有可复用的目录。请去掉 -Reuse 下载。' 2 }

    Invoke-JobsWindowsGitHealth
    $tool = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$tool) { Stop-Download 'Git 体检后命令仍不可用，已停止。' 2 }
    $script:Git = $tool.Source
    Write-Status (Invoke-Git @('--version'))
    if ($original -and ($keep -or [IO.Directory]::GetFileSystemEntries($root).Length -gt 0)) {
        $null = Confirm-Repository $root
    }

    if (!$script:Mode) {
        if ($Yes) { $script:Mode = 'current' } else { $script:Mode = 'auto' }
    }
    $proxy = $null
    if (!$keep) { $proxy = Get-LocalProxy $PSScriptRoot }
    elseif ($Submodules -or (!$Yes -and !$NoProject)) { $proxy = Get-LocalProxy $root }
    if ($proxy) {
        Write-Status '自动模式会向 Cloudflare 查询一次出口地区，对方可见出口 IP。仅 CN 出口允许本次 GitHub 传输尝试已启用的本机代理。' Yellow
        Write-Status '代理可见目标，退出即停止使用，不改系统或 Git 配置。输入 d 仅用原连接。' Yellow
    }
    if (!$Yes -and !$keep) {
        $key = Read-Choice '回车下载。输入 d 仅用原连接。' @('d') ''
        if ($key -eq 'd') { $proxy = $null }
    }
    $script:Log = Join-Path ([IO.Path]::GetTempPath()) ("telegram-source-" + [Guid]::NewGuid().ToString('N') + '.log')
    Write-Status "日志 $script:Log"
    Write-Status $script:Url
    if (!$keep) {
        Select-Network $proxy
        Publish-Source $root $original
    } else { Write-Status '沿用本地提交，跳过主仓下载。' }
    $commit = Confirm-Repository $root
    Write-Status "当前提交 $commit"
    $modules = [bool]$Submodules
    if (Test-Path -LiteralPath (Join-Path $root '.gitmodules') -PathType Leaf) {
        if (!$Yes -and !$NoProject -and !$modules) {
            $key = Read-Choice '递归获取该提交的子模块？[Y/n] 只读主仓输入 n，输入 d 沿用原连接。' @('y','n','d') 'y'
            $modules = $key -ne 'n'
            if ($key -eq 'd') { $proxy = $null; $script:Proxy = ''; $script:UseProxy = $false }
        }
        if ($modules) {
            if ((Test-Link (Join-Path $root '.gitmodules'))) { Stop-Download '子模块清单是链接，已停止。' 2 }
            $null = Invoke-Git @('-C',$root,'ls-files','--error-unmatch','--','.gitmodules')
            $null = Invoke-Git @('-C',$root,'diff','--quiet','HEAD','--','.gitmodules')
            Select-Network $proxy
            Invoke-Transfer $root '获取子模块' @('submodule','update','--init','--recursive','--checkout','--progress','--depth=1','--jobs=4')
            $state = Invoke-Git @('-C',$root,'submodule','status','--recursive')
            if ($state -match '(?m)^[+U-]') { Stop-Download '子模块状态未对齐，保留目录，稍后用 -Reuse -Submodules 重试。' }
        } else { Write-Status '仅保留主仓。需要依赖时用 -Reuse -Submodules。' }
    } else { Write-Status '该版本没有 .gitmodules，主仓已就绪。' }
    Show-Source $root $Client
    if ($Client -eq 'android' -and !$Yes) {
        Write-Status '要编译并运行 Android 模拟器，请双击同包的「【WindowsOS】Telegram API 配置.cmd」，选择 Android 并指定上面的源码目录。'
    }
}

# 将 Git 的临时环境限制在本次调用，直接运行 ps1 时同样恢复原值。
$saved = @{}
try {
    foreach ($name in 'GIT_DIR','GIT_WORK_TREE','GIT_INDEX_FILE','GIT_COMMON_DIR','GIT_OBJECT_DIRECTORY','GIT_TERMINAL_PROMPT','GIT_ALLOW_PROTOCOL','LC_ALL') {
        $saved[$name] = [Environment]::GetEnvironmentVariable($name,'Process')
        Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue
    }
    $env:GIT_TERMINAL_PROMPT = '0'
    $env:GIT_ALLOW_PROTOCOL = 'https'
    $env:LC_ALL = 'C'
    Start-Download
    $script:ExitCode = 0
} catch [System.Management.Automation.PipelineStoppedException] {
    $script:ExitCode = 130
} catch {
    Write-Status $_.Exception.Message Red
} finally {
    foreach ($name in $saved.Keys) {
        if ($null -eq $saved[$name]) { Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue }
        else { [Environment]::SetEnvironmentVariable($name,$saved[$name],'Process') }
    }
}
if ($script:ExitCode -eq 0) { Write-Status '退出码 0' } else { Write-Status "退出码 $script:ExitCode" Red }
exit $script:ExitCode
