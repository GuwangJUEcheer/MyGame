param([string]$Root = (Split-Path -Parent $PSScriptRoot))

# GitHub refuses files over 100 MB, so the few big ones are kept zipped in the repository (<name>.zip beside the missing file).
# This unpacks each of them once, the first time the game is started after a git clone; later runs find the file and do nothing.

$ErrorActionPreference = 'Stop'
$zippedFiles = @(
    'FlashBrowser\Assets\CefSharp\libcef.dll'
)

Add-Type -AssemblyName System.IO.Compression.FileSystem
foreach ($relative in $zippedFiles) {
    $target = Join-Path $Root $relative
    $zip = "$target.zip"
    if ((Test-Path -LiteralPath $target) -or -not (Test-Path -LiteralPath $zip)) { continue }
    Write-Host "Unpacking $relative (first start only)..."
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, (Split-Path -Parent $target))
}
