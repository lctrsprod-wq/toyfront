# Runs GdUnit4 tests on Windows. Usage:
#   $env:GODOT_BIN = "C:\Tools\Godot\Godot_v4.7.2-stable_win64.exe"
#   tools\run_tests.ps1                         # all tests
#   tools\run_tests.ps1 res://tests/unit/core   # one folder
#   tools\run_tests.ps1 -Headless               # no window (CI)
param(
    [string]$Target = "res://tests",
    [switch]$Headless
)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

if (-not $env:GODOT_BIN) {
    Write-Error "GODOT_BIN is not set. Point it to the Godot 4.7.2 executable."
    exit 2
}

# Godot prints harmless errors to stderr (e.g. the GdUnit remote debugger port); Windows PowerShell 5.1
# turns native stderr into terminating errors under "Stop", so only the exit code decides from here on.
$ErrorActionPreference = "Continue"

# Make sure the import cache (.godot/) and class_name registry exist on a fresh clone.
& $env:GODOT_BIN --headless --path . --import *> $null

$extra = @()
if ($Headless) { $extra = @("--headless", "--ignoreHeadlessMode") }

& cmd /c "addons\gdUnit4\runtest.cmd" --godot_binary "$env:GODOT_BIN" -a $Target -c @extra
exit $LASTEXITCODE
