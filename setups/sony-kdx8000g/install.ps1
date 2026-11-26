# Build and install the unified launcher plus Sony Nothing-Slim theme.
param(
    [string]$TvHost = $env:TV_HOST,
    [string]$ThemeDir = "setups\sony-kdx8000g\theme"
)

if (-not $TvHost) {
    $TvHost = Read-Host "Enter Sony TV IP address (e.g. 192.168.1.50)"
}
if (-not $TvHost) {
    Write-Error "No TV IP address provided."
    exit 1
}
$env:TV_HOST = $TvHost
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$py = Join-Path $repoRoot "tools\venv\Scripts\python.exe"
if (-not (Test-Path $py)) { $py = "python" }

Write-Host "Building release APK..."
Push-Location (Join-Path $repoRoot "launcher")
try {
    .\gradlew.bat assembleRelease -q --console=plain
} finally {
    Pop-Location
}

$apk = Join-Path $repoRoot "launcher\app\build\outputs\apk\release\app-release.apk"
Write-Host "Uploading APK to TV ($TvHost)..."
& $py (Join-Path $repoRoot "tools\b64push.py") $apk /data/local/tmp/tvhome.apk

Write-Host "Installing APK..."
& $py (Join-Path $repoRoot "tools\tv.py") "pm install -r /data/local/tmp/tvhome.apk; rm -f /data/local/tmp/tvhome.apk"

Write-Host "Compiling dex in speed mode..."
& $py (Join-Path $repoRoot "tools\tv.py") "cmd package compile -m speed -f com.gathin.tvhome"

Write-Host "Applying theme $ThemeDir..."
powershell -ExecutionPolicy Bypass -File (Join-Path $repoRoot "tools\theme.ps1") -TvHost $TvHost (Join-Path $repoRoot $ThemeDir)

Write-Host "Done."
