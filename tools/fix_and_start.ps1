param([switch]$CheckOnly)

# 一键修复并启动：检查游戏文件夹和端口，再打开启动器。
# 用法：双击根目录的「一键修复并启动.bat」。-CheckOnly 只检查、不启动。

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$browser = Join-Path $root 'FlashBrowser\CefFlashBrowser.exe'
$launcherScript = Join-Path $PSScriptRoot 'game_launcher.ps1'
$serverPorts = 843, 19280, 19281, 19284, 19285, 19286
$problems = New-Object System.Collections.Generic.List[string]

function Write-Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Write-Ok($text) { Write-Host "   OK  $text" -ForegroundColor Green }
function Write-Bad($text) { Write-Host "   !!  $text" -ForegroundColor Red; $problems.Add($text) }

Write-Host '火影世界一键端：检查运行环境' -ForegroundColor White
Write-Host "游戏所在文件夹：$root"

Write-Step '1/3 解压位置'
$blockedLocations = '\\AppData\\Local\\Temp\\', '\\Rar\$', '\\7zO', '\\Temp\\'
if ($blockedLocations | Where-Object { $root -match $_ }) {
    Write-Bad '现在是在压缩包预览/临时目录里运行的。请先把压缩包完整解压到一个普通文件夹（如 D:\火影世界），再运行。'
} elseif (-not (Test-Path -LiteralPath $browser)) {
    Write-Bad "找不到 FlashBrowser\CefFlashBrowser.exe，压缩包可能没有解压完整：$root"
} else {
    Write-Ok '位置正常'
}

Write-Step '2/3 必要目录与文件解锁'
foreach ($name in 'logs', 'save') {
    New-Item -ItemType Directory -Path (Join-Path $root $name) -Force | Out-Null
}
Write-Ok 'logs、save 目录就绪'
& (Join-Path $PSScriptRoot 'restore_large_files.ps1') -Root $root
if (-not $CheckOnly) {
    $targets = @(Get-ChildItem -LiteralPath $root -File -Include *.exe, *.dll -ErrorAction SilentlyContinue)
    foreach ($sub in 'FlashBrowser', 'runtime', 'tools') {
        $targets += Get-ChildItem -LiteralPath (Join-Path $root $sub) -Recurse -File -Include *.exe, *.dll, *.ocx -ErrorAction SilentlyContinue
    }
    $targets | Unblock-File -ErrorAction SilentlyContinue
    Write-Ok "已解除下载锁定（$($targets.Count) 个程序文件）"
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

Write-Step '3/3 端口占用'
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

Write-Step '打开启动器'
Start-Process -FilePath 'powershell.exe' -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$launcherScript`""
Write-Host '启动器窗口已打开，点「进入游戏」。' -ForegroundColor Green

