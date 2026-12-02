# Network smoke test: headless host + headless client on this machine.
# Passes when both instances saw 2 players at once (peak=2) and the client's lever toggle reached everyone (lever=on). Usage:
#   $env:GODOT_BIN = "C:\path\to\Godot_v4.7.2-stable_win64_console.exe"
#   tools\net_smoke.ps1
param([int]$Port = 24690)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
if (-not $env:GODOT_BIN) { Write-Error "GODOT_BIN is not set."; exit 2 }

$logDir = "reports\net_smoke"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$hostLog = Join-Path $logDir "host.log"
$clientLog = Join-Path $logDir "client.log"

$server = Start-Process -FilePath $env:GODOT_BIN -PassThru -NoNewWindow `
    -ArgumentList @("--headless", "--path", ".", "--", "--host", "--port=$Port", "--quit-after-seconds=10") `
    -RedirectStandardOutput $hostLog -RedirectStandardError "$hostLog.err"
Start-Sleep -Seconds 2
$client = Start-Process -FilePath $env:GODOT_BIN -PassThru -NoNewWindow `
    -ArgumentList @("--headless", "--path", ".", "--", "--connect=127.0.0.1", "--port=$Port", "--quit-after-seconds=6", "--smoke-use-lever") `
    -RedirectStandardOutput $clientLog -RedirectStandardError "$clientLog.err"
$client.WaitForExit(30000) | Out-Null
$server.WaitForExit(30000) | Out-Null

$hostLine = Select-String -Path $hostLog -Pattern "^SMOKE" | Select-Object -Last 1
$clientLine = Select-String -Path $clientLog -Pattern "^SMOKE" | Select-Object -Last 1
Write-Host "host:   $($hostLine.Line)"
Write-Host "client: $($clientLine.Line)"
$errors = Select-String -Path "$hostLog.err", "$clientLog.err" -Pattern "SCRIPT ERROR|ERROR:" -ErrorAction SilentlyContinue
if ($errors) { Write-Host "Errors:"; $errors | ForEach-Object { Write-Host "  $($_.Line)" } }

if ($hostLine -and $hostLine.Line -match "role=host .*peak=2.*lever=on" -and $clientLine -and $clientLine.Line -match "role=client .*peak=2.*lever=on") {
    Write-Host "NET SMOKE: PASS"
    exit 0
}
Write-Host "NET SMOKE: FAIL (logs in $logDir)"
exit 1
