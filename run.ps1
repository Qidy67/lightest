# Opens the loader with one command. Host this file next to
# lightest-loader.exe and lightest-loader.exe.sha256 (ASCII only: old PowerShell garbles the rest).
$base = 'https://raw.githubusercontent.com/Qidy67/lightest/main'
if ($env:LIGHTEST_URL) { $base = $env:LIGHTEST_URL }

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# .NET instead of Get-FileHash: that cmdlet is missing when cmd was started from PowerShell 7.
function Get-Sha($path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($path))).Replace('-', '')
}

$dir = Join-Path $env:LOCALAPPDATA 'LightestLoader'
$exe = Join-Path $dir 'lightest-loader.exe'
$new = "$exe.new"
New-Item -ItemType Directory -Force $dir | Out-Null

$raw = (Invoke-WebRequest "$base/lightest-loader.exe.sha256" -UseBasicParsing).Content
if ($raw -is [byte[]]) { $raw = [Text.Encoding]::ASCII.GetString($raw) }
$want = $raw.Trim().ToUpper()

if (-not (Test-Path $exe) -or (Get-Sha $exe) -ne $want) {
    Write-Host 'Loading Lightest...'
    Invoke-WebRequest "$base/lightest-loader.exe" -OutFile $new -UseBasicParsing
    if ((Get-Sha $new) -ne $want) {
        Remove-Item $new
        throw 'Checksum mismatch, launch cancelled.'
    }
    Move-Item $new $exe -Force
}
Start-Process $exe
