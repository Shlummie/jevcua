[CmdletBinding()]
param([string]$Python = 'python')
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Set-Location -LiteralPath $PSScriptRoot
$cuaVersion = '0.28.2'
$cuaAsset = "cua-driver-rs-$cuaVersion-windows-x86_64.zip"
$cuaExpectedHash = '3c1fcf10ff9513b94e4af78ad6a216ab62aa95b2c9a3b70dfbdba9f04e021533'
$cuaDestination = Join-Path $PSScriptRoot '.tools\cua-driver'
$cuaBinary = Join-Path $cuaDestination "cua-driver-rs-$cuaVersion-windows-x86_64\cua-driver.exe"
if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64' -and $env:PROCESSOR_ARCHITEW6432 -ne 'AMD64') {
    throw 'This pinned setup targets Windows x64.'
}
New-Item -ItemType Directory -Force -Path '.setup', $cuaDestination | Out-Null
if (-not (Test-Path -LiteralPath $cuaBinary)) {
    $cuaArchive = Join-Path $PSScriptRoot ".setup\$cuaAsset"
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/trycua/cua/releases/download/cua-driver-rs-v$cuaVersion/$cuaAsset" -OutFile $cuaArchive
    if ((Get-FileHash -LiteralPath $cuaArchive -Algorithm SHA256).Hash.ToLowerInvariant() -ne $cuaExpectedHash) {
        throw 'Cua release checksum mismatch. Installation stopped.'
    }
    Expand-Archive -LiteralPath $cuaArchive -DestinationPath $cuaDestination -Force
}
if (-not (Test-Path -LiteralPath '.venv\Scripts\python.exe')) {
    & $Python -c 'import sys; assert sys.version_info >= (3, 10), "Python 3.10 or later is required"'
    if ($LASTEXITCODE -ne 0) { throw 'Python 3.10 or later is required.' }
    & $Python -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw 'Python environment creation failed.' }
}
$cuaRequirements = 'requirements.txt'
if (Test-Path -LiteralPath 'requirements.lock.txt') { $cuaRequirements = 'requirements.lock.txt' }
& '.\.venv\Scripts\python.exe' -m pip install --disable-pip-version-check -r $cuaRequirements
if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' }
if (-not (Test-Path -LiteralPath '.env')) { Copy-Item -LiteralPath '.env.example' -Destination '.env' }
& $cuaBinary --version
Write-Output 'Installed. Set TYPESAFE_API_KEY in .env, then run .\jev.cmd doctor or .\jev.cmd demo.'
