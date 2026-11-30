param([switch]$NoWindow)

# 火影世界启动器：填服务器地址，点「进入游戏」，用自带的 FlashBrowser 打开游戏登录页。
# 地址是本机（127.0.0.1）时，会先把本机服务端拉起来；是别人的服务器时，只负责打开页面。
# -NoWindow：不弹窗口，直接按上次保存的设置进入游戏。

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$browserPath = Join-Path $root 'FlashBrowser\CefFlashBrowser.exe'
$serverScript = Join-Path $PSScriptRoot 'local_package_server.ps1'
$settingsPath = Join-Path $root 'launcher-settings.json'
$defaultAddress = '127.0.0.1:19280'
$gamePage = 'flash-native.html'
$serverReadySeconds = 60

function Read-Settings {
    $settings = [pscustomobject]@{ address = $defaultAddress; publicHost = '' }
    if (Test-Path -LiteralPath $settingsPath) {
        $saved = Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($saved.address) { $settings.address = [string]$saved.address }
        if ($saved.publicHost) { $settings.publicHost = [string]$saved.publicHost }
    }
    return $settings
}

function Save-Settings($address, $publicHost) {
    [pscustomobject]@{ address = $address; publicHost = $publicHost } |
        ConvertTo-Json | Set-Content -LiteralPath $settingsPath -Encoding UTF8
}

function Get-AddressHost([string]$address) {
    return ($address -split ':')[0].Trim()
}

function Test-LocalAddress([string]$address) {
    return (Get-AddressHost $address) -in '127.0.0.1', 'localhost'
}

function Test-ServerUp([string]$address) {
    try {
        return (Invoke-WebRequest -Uri "http://$address/api/runtime/config" -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200
    } catch {
        return $false
    }
}

# 对外地址留空：只监听本机；填了：把它告诉客户端，别人才连得上。
function Set-ServerNetworkMode([string]$publicHost) {
    if ([string]::IsNullOrWhiteSpace($publicHost)) {
        $env:NARUTO_LOCAL_ONLY = '1'
        Remove-Item Env:\NARUTO_PUBLIC_HOST -ErrorAction SilentlyContinue
    } else {
        Remove-Item Env:\NARUTO_LOCAL_ONLY -ErrorAction SilentlyContinue
        $env:NARUTO_PUBLIC_HOST = $publicHost.Trim()
    }
}

function Wait-ServerUp([string]$address, [scriptblock]$onTick) {
    $deadline = (Get-Date).AddSeconds($serverReadySeconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-ServerUp $address) { return $true }
        & $onTick
        Start-Sleep -Milliseconds 500
    }
    return $false
}

function Start-LocalServer([string]$address, [string]$publicHost, [scriptblock]$onTick) {
    if (Test-ServerUp $address) { return $true }
    Set-ServerNetworkMode $publicHost
    & $serverScript -Action Start -Root $root | Out-Null
    return Wait-ServerUp $address $onTick
}

function Stop-LocalServer {
    & $serverScript -Action Stop -Root $root | Out-Null
}

# 返回 $null 表示成功，否则是要告诉用户的失败原因。
function Enter-Game([string]$address, [string]$publicHost, [scriptblock]$onTick) {
    & (Join-Path $PSScriptRoot 'restore_large_files.ps1') -Root $root
    if (-not (Test-Path -LiteralPath $browserPath)) {
        return "找不到 FlashBrowser\CefFlashBrowser.exe，游戏文件夹可能没有解压完整：$root"
    }
    if (Test-LocalAddress $address) {
        if (-not (Start-LocalServer $address $publicHost $onTick)) {
            return '本机服务器没有起来。请把 logs 文件夹里的 local-server.err.log 发给维护者。'
        }
    }
    Start-Process -FilePath $browserPath -ArgumentList "http://$address/$gamePage" -WorkingDirectory (Split-Path -Parent $browserPath)
    return $null
}

function Show-Launcher {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $settings = Read-Settings

    $form = New-Object System.Windows.Forms.Form
    $form.Text = '火影世界 启动器'
    $form.ClientSize = New-Object System.Drawing.Size(460, 250)
    $form.StartPosition = 'CenterScreen'
    $form.FormBorderStyle = 'FixedSingle'
    $form.MaximizeBox = $false
    $form.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 10)

    function Add-Control($control, $x, $y, $width, $height, $text) {
        $control.Location = New-Object System.Drawing.Point($x, $y)
        $control.Size = New-Object System.Drawing.Size($width, $height)
        $control.Text = $text
        $form.Controls.Add($control)
        return $control
    }

    Add-Control (New-Object System.Windows.Forms.Label) 20 18 420 22 '游戏服务器地址（自己玩就用默认的）' | Out-Null
    $addressBox = Add-Control (New-Object System.Windows.Forms.TextBox) 20 44 420 28 $settings.address
    Add-Control (New-Object System.Windows.Forms.Label) 20 84 420 22 '对外地址（想让别人连你时才填，如 1.2.3.4）' | Out-Null
    $publicBox = Add-Control (New-Object System.Windows.Forms.TextBox) 20 110 420 28 $settings.publicHost
    $enterButton = Add-Control (New-Object System.Windows.Forms.Button) 20 156 200 40 '进入游戏'
    $stopButton = Add-Control (New-Object System.Windows.Forms.Button) 240 156 200 40 '停止本机服务'
    $status = Add-Control (New-Object System.Windows.Forms.Label) 20 208 420 30 ''
    $status.ForeColor = [System.Drawing.Color]::DimGray

    $keepWindowResponsive = { [System.Windows.Forms.Application]::DoEvents() }

    $enterButton.Add_Click({
        $address = $addressBox.Text.Trim()
        if (-not $address) { $address = $defaultAddress }
        Save-Settings $address $publicBox.Text.Trim()
        $enterButton.Enabled = $false
        $status.Text = '正在启动，请稍等……'
        $failure = Enter-Game $address $publicBox.Text.Trim() $keepWindowResponsive
        $status.Text = if ($failure) { $failure } else { '已打开游戏窗口。' }
        $enterButton.Enabled = $true
    })
    $stopButton.Add_Click({
        Stop-LocalServer
        $status.Text = '本机服务已停止。'
    })

    [void]$form.ShowDialog()
}

if ($NoWindow) {
    $settings = Read-Settings
    $failure = Enter-Game $settings.address $settings.publicHost {}
    if ($failure) { Write-Host $failure -ForegroundColor Red; exit 1 }
} else {
    Show-Launcher
}

