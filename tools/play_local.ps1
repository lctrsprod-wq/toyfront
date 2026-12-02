# Opens two game windows side by side: one hosts, the other joins it.
# Usage: set GODOT_BIN once, then run tools\play_local.ps1.
param([int]$Port = 24680)
Set-Location (Join-Path $PSScriptRoot "..")
if (-not $env:GODOT_BIN) { Write-Error "GODOT_BIN is not set."; exit 2 }
Start-Process -FilePath $env:GODOT_BIN -ArgumentList @("--path", ".", "--resolution", "960x540", "--position", "0,40", "--", "--host", "--port=$Port")
Start-Sleep -Seconds 2
Start-Process -FilePath $env:GODOT_BIN -ArgumentList @("--path", ".", "--resolution", "960x540", "--position", "960,40", "--", "--connect=127.0.0.1", "--port=$Port")
