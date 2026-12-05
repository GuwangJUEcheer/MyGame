# 开服给别人玩时，启动器要做的几件事（都是尽力而为，做不到的会返回一句话告诉用户怎么手动做）：
#   Get-PublicIp            查自己的公网 IP（要联网）
#   Get-LanIp               查自己的局域网 IP
#   Get-GmPassword          对外开放时用的随机 GM 密码（第一次生成，存在 save\gm-password.txt）
#   Open-FirewallForServer  给自带的 python.exe 加一条入站放行规则（要管理员权限，会弹 Windows 的确认框）
#   Add-RouterPortMappings  通过路由器的 UPnP 自动转发端口（路由器不支持就跳过）
#   Remove-RouterPortMappings  把上面转发的端口删掉

$friendPorts = @(843, 19280, 19284, 19285, 19286)
$firewallRuleName = '火影世界一键端（对外）'
$publicIpServices = @('https://api.ipify.org', 'https://ifconfig.me/ip', 'https://icanhazip.com')

function Test-Ipv4([string]$text) {
    return $text -match '^(25[0-5]|2[0-4]\d|1?\d?\d)(\.(25[0-5]|2[0-4]\d|1?\d?\d)){3}$'
}

# 返回 $null 表示查不到（没联网或服务都不可用）。
function Get-PublicIp {
    foreach ($service in $publicIpServices) {
        try {
            $answer = (Invoke-WebRequest -Uri $service -UseBasicParsing -TimeoutSec 4).Content.Trim()
            if (Test-Ipv4 $answer) { return $answer }
        } catch { }
    }
    return $null
}

# 走默认路由的那块网卡的 IPv4；找不到返回 $null。
function Get-LanIp {
    $route = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1
    if (-not $route) { return $null }
    $address = Get-NetIPAddress -InterfaceIndex $route.InterfaceIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notlike '169.254.*' } | Select-Object -First 1
    if ($address) { return $address.IPAddress }
    return $null
}

function Get-GmPassword([string]$root) {
    $path = Join-Path $root 'save\gm-password.txt'
    if (Test-Path -LiteralPath $path) { return (Get-Content -LiteralPath $path -Raw).Trim() }
    $characters = [char[]]'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    $password = -join (1..12 | ForEach-Object { $characters[(Get-Random -Maximum $characters.Length)] })
    New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null
    Set-Content -LiteralPath $path -Value $password -Encoding ascii
    return $password
}

function Test-FirewallAllows([string]$programPath) {
    $rules = Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True -ErrorAction SilentlyContinue
    foreach ($rule in $rules) {
        $filter = $rule | Get-NetFirewallApplicationFilter -ErrorAction SilentlyContinue
        if ($filter -and $filter.Program -eq $programPath) { return $true }
    }
    return $false
}

# 返回 $null 表示已经放行（或刚加好），否则是要告诉用户的话。
function Open-FirewallForServer([string]$root) {
    $program = Join-Path $root 'runtime\python\python.exe'
    if (Test-FirewallAllows $program) { return $null }
    $command = "New-NetFirewallRule -DisplayName '$firewallRuleName' -Direction Inbound -Action Allow -Program '$program' -Profile Any | Out-Null"
    try {
        Start-Process -FilePath 'powershell.exe' -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList @('-NoProfile', '-Command', $command)
    } catch {
        return '没有放行防火墙（你点了"否"或没有管理员权限）。别人连不上时，请手动允许 runtime\python\python.exe 通过防火墙。'
    }
    if (Test-FirewallAllows $program) { return $null }
    return '防火墙放行没有成功。别人连不上时，请手动允许 runtime\python\python.exe 通过防火墙。'
}

function Get-UpnpMappings {
    try { return (New-Object -ComObject HNetCfg.NATUPnP).StaticPortMappingCollection } catch { return $null }
}

# 返回 $null 表示端口都转发好了，否则是要告诉用户的话。
function Add-RouterPortMappings([string]$lanIp) {
    $mappings = Get-UpnpMappings
    if (-not $mappings -or -not $lanIp) {
        return "路由器没有开 UPnP，端口没能自动转发。请在路由器里把端口 $($friendPorts -join '、') 转发到 $lanIp（TCP）。"
    }
    try {
        foreach ($port in $friendPorts) {
            [void]$mappings.Add($port, 'TCP', $port, $lanIp, $true, '火影世界一键端')
        }
    } catch {
        return "路由器拒绝了自动转发。请手动把端口 $($friendPorts -join '、') 转发到 $lanIp（TCP）。"
    }
    return $null
}

function Remove-RouterPortMappings {
    $mappings = Get-UpnpMappings
    if (-not $mappings) { return }
    foreach ($port in $friendPorts) {
        try { $mappings.Remove($port, 'TCP') } catch { }
    }
}
