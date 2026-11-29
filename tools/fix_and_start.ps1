param([switch]$CheckOnly)

# 一键修复并启动：补齐登录器需要的运行环境，再启动游戏。
# 用法：双击根目录的「一键修复并启动.bat」。-CheckOnly 只检查、不安装、不启动。

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$launcher = Join-Path $root 'Nya本地登录器.exe'
$serverPorts = 843, 19280, 19281, 19284, 19285, 19286
$problems = New-Object System.Collections.Generic.List[string]

function Write-Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Write-Ok($text) { Write-Host "   OK  $text" -ForegroundColor Green }
function Write-Fix($text) { Write-Host "   修复 $text" -ForegroundColor Yellow }
function Write-Bad($text) { Write-Host "   !!  $text" -ForegroundColor Red; $problems.Add($text) }

function Test-Admin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    ([Security.Principal.WindowsPrincipal]$identity).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Save-Download($url, $fileName) {
    $target = Join-Path $env:TEMP $fileName
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $url -OutFile $target -UseBasicParsing
    return $target
}

function Test-WebView2 {
    $key = '{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    $paths = @(
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\$key",
        "HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\$key",
        "HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\$key"
    )
    foreach ($path in $paths) {
        $version = (Get-ItemProperty -Path $path -ErrorAction SilentlyContinue).pv
        if ($version -and $version -ne '0.0.0.0') { return $version }
    }
    return $null
}

function Test-DotNetDesktop8 {
    $dir = Join-Path $env:ProgramFiles 'dotnet\shared\Microsoft.WindowsDesktop.App'
    return [bool](Get-ChildItem -Path $dir -Directory -Filter '8.*' -ErrorAction SilentlyContinue)
}

function Install-Silently($installerPath, $arguments) {
    $process = Start-Process -FilePath $installerPath -ArgumentList $arguments -Wait -PassThru
    return $process.ExitCode
}

# 只有真的要安装东西时才申请管理员权限；提升后的窗口用 -NoExit 保持打开，方便看结果。
function Request-Elevation {
    if (Test-Admin) { return }
    Write-Host '需要管理员权限来安装运行环境，正在请求提升（请在弹出的窗口点“是”）……' -ForegroundColor Yellow
    $arguments = "-NoExit -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    Start-Process -FilePath 'powershell.exe' -ArgumentList $arguments -Verb RunAs
    exit
}

Write-Host '火影世界一键端：检查并修复运行环境' -ForegroundColor White
Write-Host "游戏所在文件夹：$root"
if (-not $CheckOnly) { Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$root`"" }

Write-Step '1/5 解压位置'
$blockedLocations = '\\AppData\\Local\\Temp\\', '\\Rar\$', '\\7zO', '\\Temp\\'
if ($blockedLocations | Where-Object { $root -match $_ }) {
    Write-Bad '现在是在压缩包预览/临时目录里运行的。请先把压缩包完整解压到一个普通文件夹（如 D:\火影世界），再运行。'
} elseif (-not (Test-Path -LiteralPath $launcher)) {
    Write-Bad "找不到 Nya本地登录器.exe，压缩包可能没有解压完整：$root"
} else {
    Write-Ok '位置正常'
}

Write-Step '2/5 必要目录与文件解锁'
foreach ($name in 'logs', 'save') {
    New-Item -ItemType Directory -Path (Join-Path $root $name) -Force | Out-Null
}
Write-Ok 'logs、save 目录就绪'
if (-not $CheckOnly) {
    $targets = @(Get-ChildItem -LiteralPath $root -File -Include *.exe, *.dll -ErrorAction SilentlyContinue)
    foreach ($sub in 'NyaMicroClient', 'runtime', 'tools') {
        $targets += Get-ChildItem -LiteralPath (Join-Path $root $sub) -Recurse -File -Include *.exe, *.dll, *.ocx -ErrorAction SilentlyContinue
    }
    $targets | Unblock-File -ErrorAction SilentlyContinue
    Write-Ok "已解除下载锁定（$($targets.Count) 个程序文件）"
}

Write-Step '3/5 .NET 8 桌面运行时（登录器需要）'
if (Test-DotNetDesktop8) {
    Write-Ok '已安装'
} elseif ($CheckOnly) {
    Write-Bad '未安装 .NET 8 桌面运行时'
} else {
    Request-Elevation
    Write-Fix '正在下载并安装 .NET 8 桌面运行时（约 55MB）……'
    try {
        $installer = Save-Download 'https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe' 'windowsdesktop-runtime-8-x64.exe'
        $exitCode = Install-Silently $installer '/install /quiet /norestart'
        if ($exitCode -in 0, 3010 -and (Test-DotNetDesktop8)) { Write-Ok '安装完成' }
        else { Write-Bad ".NET 8 安装失败（退出码 $exitCode）。请手动安装：https://dotnet.microsoft.com/download/dotnet/8.0 的 Windows Desktop Runtime x64" }
    } catch {
        Write-Bad ".NET 8 下载失败：$($_.Exception.Message)。请手动安装：https://dotnet.microsoft.com/download/dotnet/8.0 的 Windows Desktop Runtime x64"
    }
}

Write-Step '4/5 WebView2 运行时（白屏最常见的原因）'
$webView2Version = Test-WebView2
if ($webView2Version) {
    Write-Ok "已安装 $webView2Version"
} elseif ($CheckOnly) {
    Write-Bad '未安装 WebView2 运行时'
} else {
    Request-Elevation
    Write-Fix '正在下载并安装 WebView2 运行时……'
    try {
        $installer = Save-Download 'https://go.microsoft.com/fwlink/p/?LinkId=2124703' 'MicrosoftEdgeWebview2Setup.exe'
        $exitCode = Install-Silently $installer '/silent /install'
        if (Test-WebView2) { Write-Ok '安装完成' }
        else { Write-Bad "WebView2 安装失败（退出码 $exitCode）。请手动安装：https://developer.microsoft.com/microsoft-edge/webview2/ 的 Evergreen 运行时" }
    } catch {
        Write-Bad "WebView2 下载失败：$($_.Exception.Message)。请手动安装：https://developer.microsoft.com/microsoft-edge/webview2/ 的 Evergreen 运行时"
    }
}

function Get-ForeignPortOwners {
    foreach ($port in $serverPorts) {
        $listener = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $listener) { continue }
        $info = Get-CimInstance Win32_Process -Filter "ProcessId=$($listener.OwningProcess)" -ErrorAction SilentlyContinue
        $location = ("$($info.ExecutablePath) $($info.CommandLine)").Trim()
        if ($location.IndexOf($root, [StringComparison]::OrdinalIgnoreCase) -ge 0) { continue }
        [pscustomobject]@{
            Port = $port
            ProcessId = $listener.OwningProcess
            Name = $info.Name
            Location = $location
        }
    }
}

Write-Step '5/5 端口占用'
$foreign = @(Get-ForeignPortOwners)
if ($foreign.Count -eq 0) {
    Write-Ok '端口空闲，或已是本游戏的服务器在用'
} else {
    foreach ($owner in $foreign) {
        $where = if ($owner.Location) { $owner.Location } else { '（位置读不到）' }
        Write-Host "   端口 $($owner.Port) ← $($owner.Name)（PID $($owner.ProcessId)）$where" -ForegroundColor Yellow
    }
    Write-Bad '这些端口被占用了，多半是上次没关掉的游戏服务器。请【重启一下电脑】，再重新双击运行一次。'
}

if ($problems.Count -gt 0) {
    Write-Host "`n还有 $($problems.Count) 个问题没解决，先处理上面标红的内容再启动。" -ForegroundColor Red
    exit 1
}
if ($CheckOnly) {
    Write-Host "`n检查通过（-CheckOnly，未启动游戏）。" -ForegroundColor Green
    exit 0
}

Write-Step '启动游戏'
Start-Process -FilePath $launcher -WorkingDirectory $root
$serverUrl = 'http://127.0.0.1:19280/api/runtime/config'
$deadline = (Get-Date).AddSeconds(60)
$serverUp = $false
while ((Get-Date) -lt $deadline -and -not $serverUp) {
    Start-Sleep -Seconds 2
    try { $serverUp = (Invoke-WebRequest -Uri $serverUrl -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200 } catch { }
}
if (-not $serverUp) {
    Write-Fix '登录器没有拉起服务器，改为手动启动服务器……'
    $env:NARUTO_LOCAL_ONLY = '1'
    & (Join-Path $PSScriptRoot 'local_package_server.ps1') -Action Start -Root $root
    $deadline = (Get-Date).AddSeconds(40)
    while ((Get-Date) -lt $deadline -and -not $serverUp) {
        Start-Sleep -Seconds 2
        try { $serverUp = (Invoke-WebRequest -Uri $serverUrl -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200 } catch { }
    }
}
if ($serverUp) {
    Write-Host "`n服务器已就绪。如果登录器窗口仍是白的，关掉它再点一次「Nya本地登录器.exe」。" -ForegroundColor Green
} else {
    Write-Host "`n服务器没有起来。请把 logs 文件夹里的 local-server.err.log 发给维护者。" -ForegroundColor Red
    exit 2
}
