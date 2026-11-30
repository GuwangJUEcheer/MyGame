param(
    [string]$Target,
    [string[]]$SearchRoots,
    [switch]$NoStart
)

# 更新补丁：找到游戏文件夹 → 关掉旧服务器 → 备份并覆盖改动的文件 → 补运行环境并启动。
# 用法：把补丁包解压到任意位置，双击「应用更新.bat」。

$ErrorActionPreference = 'Stop'
$filesDir = Join-Path $PSScriptRoot 'files'

function Write-Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Write-Ok($text) { Write-Host "   OK  $text" -ForegroundColor Green }

function Test-GameDir([string]$dir) {
    (Test-Path -LiteralPath (Join-Path $dir 'tools\fake_flash_server.py')) -and
    (Test-Path -LiteralPath (Join-Path $dir 'tools\start_nya_208_isolated.py'))
}

function Get-RunningGameDirs {
    Get-Process -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -and $_.Path -like '*\runtime\python\python.exe' } |
        ForEach-Object {
            $dir = Split-Path -Parent $_.Path
            if ($_.Path -like '*\runtime\python\python.exe') { $dir = Split-Path -Parent (Split-Path -Parent $dir) }
            $dir
        } | Where-Object { Test-GameDir $_ } | Select-Object -Unique
}

function Get-DefaultSearchRoots {
    $roots = @()
    $roots += [Environment]::GetFolderPath('Desktop')
    $roots += [Environment]::GetFolderPath('MyDocuments')
    $roots += Join-Path $env:USERPROFILE 'Downloads'
    foreach ($drive in Get-PSDrive -PSProvider FileSystem) {
        if ($drive.Root -ne "$env:SystemDrive\") { $roots += $drive.Root }
    }
    $roots | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
}

function Find-GameDirs([string[]]$roots) {
    foreach ($root in $roots) {
        Get-ChildItem -LiteralPath $root -Filter 'start_nya_208_isolated.py' -Recurse -Depth 5 -File -ErrorAction SilentlyContinue |
            ForEach-Object { Split-Path -Parent (Split-Path -Parent $_.FullName) } |
            Where-Object { Test-GameDir $_ }
    }
}

function Select-GameDirByDialog {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = '没有自动找到游戏。请选择里面有 tools 文件夹的那个游戏文件夹'
    if ($dialog.ShowDialog() -ne 'OK') { return $null }
    return $dialog.SelectedPath
}

function Resolve-GameDir {
    # 补丁直接解压在游戏文件夹里（或它的下一级）时，脚本所在的位置就是游戏目录。
    foreach ($candidate in $PSScriptRoot, (Split-Path -Parent $PSScriptRoot)) {
        if ($candidate -and (Test-GameDir $candidate)) { return $candidate }
    }
    $running = @(Get-RunningGameDirs)
    if ($running.Count -ge 1) { return $running[0] }

    $roots = if ($SearchRoots) { $SearchRoots } else { Get-DefaultSearchRoots }
    Write-Host '   正在查找游戏文件夹（可能要半分钟）……'
    $found = @(Find-GameDirs $roots | Select-Object -Unique)
    if ($found.Count -eq 1) { return $found[0] }
    if ($found.Count -gt 1) {
        for ($i = 0; $i -lt $found.Count; $i++) { Write-Host "   [$($i + 1)] $($found[$i])" }
        $answer = Read-Host '找到多份游戏，输入要更新的编号'
        return $found[[int]$answer - 1]
    }
    return Select-GameDirByDialog
}

function Stop-GameProcesses([string]$gameDir) {
    $prefix = $gameDir.TrimEnd('\') + '\'
    $running = Get-Process -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -and $_.Path.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) }
    foreach ($process in $running) {
        Write-Host "   关闭 $($process.ProcessName)（PID $($process.Id)）"
        Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
    }
    if ($running) { Start-Sleep -Seconds 2 }
}

function Copy-Patch([string]$gameDir) {
    $backupDir = Join-Path $gameDir ('update-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
    $count = 0
    foreach ($file in Get-ChildItem -LiteralPath $filesDir -Recurse -File) {
        $relative = $file.FullName.Substring($filesDir.Length).TrimStart('\')
        $destination = Join-Path $gameDir $relative
        if (Test-Path -LiteralPath $destination) {
            $backup = Join-Path $backupDir $relative
            New-Item -ItemType Directory -Path (Split-Path -Parent $backup) -Force | Out-Null
            Copy-Item -LiteralPath $destination -Destination $backup -Force
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
        Copy-Item -LiteralPath $file.FullName -Destination $destination -Force
        $count++
    }
    return $count, $backupDir
}

function Test-PatchAlreadyApplied([string]$gameDir) {
    foreach ($file in Get-ChildItem -LiteralPath $filesDir -Recurse -File) {
        $relative = $file.FullName.Substring($filesDir.Length).TrimStart('\')
        $installed = Join-Path $gameDir $relative
        if (-not (Test-Path -LiteralPath $installed)) { return $false }
        if ((Get-FileHash -LiteralPath $installed).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) { return $false }
    }
    return $true
}

Write-Host '火影世界一键端：安装更新补丁' -ForegroundColor White

Write-Step '1/4 找到游戏文件夹'
if (-not $Target) { $Target = Resolve-GameDir }
if (-not $Target -or -not (Test-GameDir $Target)) {
    Write-Host '没有找到有效的游戏文件夹（里面要有 tools 文件夹，且有 tools\fake_flash_server.py）。更新已取消，没有改动任何东西。' -ForegroundColor Red
    exit 1
}
Write-Ok $Target
if (Test-PatchAlreadyApplied $Target) {
    Write-Host "`n这份补丁已经装过了，游戏已是最新版，什么都没有改动。" -ForegroundColor Green
    exit 0
}

Write-Step '2/4 关闭正在运行的游戏和服务器'
Stop-GameProcesses $Target
Write-Ok '已关闭'

Write-Step '3/4 备份并覆盖更新的文件'
$copied, $backupDir = Copy-Patch $Target
foreach ($name in 'logs', 'save') { New-Item -ItemType Directory -Path (Join-Path $Target $name) -Force | Out-Null }
Write-Ok "已更新 $copied 个文件；被替换的旧文件备份在 $backupDir"

Write-Step '4/4 检查运行环境并启动'
if ($NoStart) {
    Write-Ok '（-NoStart：跳过启动）'
    exit 0
}
& (Join-Path $Target 'tools\fix_and_start.ps1')
