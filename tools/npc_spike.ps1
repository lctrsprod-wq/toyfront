# T-012 spike: host + client on this machine, the host runs N dummy NPCs on the navmesh.
# Runs each sync mode in turn and prints the SPIKE lines (FPS, NPC step cost, traffic).
# Results are also appended to user://perf/npc_spike.csv on each instance. Usage:
#   $env:GODOT_BIN = "C:\path\to\Godot_v4.7.2-stable_win64_console.exe"
#   tools\npc_spike.ps1                       # headless, 32 NPCs, both modes
#   tools\npc_spike.ps1 -Npcs 64 -Windowed    # two windows, real rendering FPS
param(
    [int]$Npcs = 32,
    [string[]]$Sync = @("per_unit", "batched"),
    [int]$Seconds = 25,
    [switch]$Windowed,
    [int]$Port = 24700
)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
if (-not $env:GODOT_BIN) { Write-Error "GODOT_BIN is not set."; exit 2 }

$logDir = "reports\npc_spike"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$failed = $false
foreach ($mode in $Sync) {
    $hostLog = Join-Path $logDir "host_$mode.log"
    $clientLog = Join-Path $logDir "client_$mode.log"
    $common = @("--path", ".")
    if ($Windowed) {
        $hostView = @("--resolution", "960x540", "--position", "0,40")
        $clientView = @("--resolution", "960x540", "--position", "960,40")
    } else {
        $hostView = @("--headless")
        $clientView = @("--headless")
    }
    $spike = @("--spike-npcs=$Npcs", "--spike-sync=$mode", "--port=$Port")
    $server = Start-Process -FilePath $env:GODOT_BIN -PassThru -NoNewWindow `
        -ArgumentList ($common + $hostView + @("--", "--host", "--quit-after-seconds=$($Seconds + 4)") + $spike) `
        -RedirectStandardOutput $hostLog -RedirectStandardError "$hostLog.err"
    Start-Sleep -Seconds 2
    $client = Start-Process -FilePath $env:GODOT_BIN -PassThru -NoNewWindow `
        -ArgumentList ($common + $clientView + @("--", "--connect=127.0.0.1", "--quit-after-seconds=$Seconds") + $spike) `
        -RedirectStandardOutput $clientLog -RedirectStandardError "$clientLog.err"
    $client.WaitForExit(($Seconds + 30) * 1000) | Out-Null
    $server.WaitForExit(($Seconds + 30) * 1000) | Out-Null

    $hostLine = Select-String -Path $hostLog -Pattern "^SPIKE" | Select-Object -Last 1
    $clientLine = Select-String -Path $clientLog -Pattern "^SPIKE" | Select-Object -Last 1
    Write-Host "[$mode] host:   $($hostLine.Line)"
    Write-Host "[$mode] client: $($clientLine.Line)"
    $errors = Select-String -Path "$hostLog.err", "$clientLog.err" -Pattern "SCRIPT ERROR|ERROR:" -ErrorAction SilentlyContinue
    if ($errors) { Write-Host "[$mode] errors:"; $errors | Select-Object -First 10 | ForEach-Object { Write-Host "  $($_.Line)" } }
    if (-not ($hostLine -and $hostLine.Line -match "npcs=$Npcs " -and $clientLine -and $clientLine.Line -match "npcs=$Npcs ")) {
        $failed = $true
    }
    $Port += 1
}
if ($failed) { Write-Host "NPC SPIKE: FAIL (logs in $logDir)"; exit 1 }
Write-Host "NPC SPIKE: DONE"
exit 0
