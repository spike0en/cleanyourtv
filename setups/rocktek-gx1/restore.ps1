# Restore script for RockTek GX1 (UHD Google TV STB, Android 14)
param(
    [string]$TvHost = $env:TV_HOST,
    [switch]$All,
    [switch]$UninstallCustomLauncher
)

if (-not $TvHost) {
    $TvHost = Read-Host "Enter RockTek GX1 IP address (e.g. 192.168.1.50)"
}
if (-not $TvHost) {
    Write-Error "No TV IP address provided."
    exit 1
}

$env:TV_HOST = $TvHost
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$py = Join-Path $repoRoot "tools\venv\Scripts\python.exe"
if (-not (Test-Path $py)) { $py = "python" }

$sessionPackages = @(
    "com.google.android.apps.tv.launcherx",
    "com.google.android.tungsten.setupwraith",
    "com.google.android.apps.tv.dreamx",
    "com.google.android.katniss",
    "com.sdt.producttest",
    "com.rtk.partnerinterface",
    "com.realtek.slices"
)

$allPackages = @(
    "com.android.adservices.api",
    "com.android.federatedcompute.services",
    "com.android.ondevicepersonalization.services",
    "com.google.android.feedback",
    "com.android.tv.feedbackconsent",
    "com.android.cts.ctsshim",
    "android.autoinstalls.config.RTKSTBAndroid.device",
    "com.oem.qa",
    "com.oemservice",
    "com.realtek.slices",
    "com.rtk.partnerinterface",
    "com.sdt.customization",
    "com.sdt.producttest",
    "com.android.cameraextensions",
    "com.android.dreams.basic",
    "com.android.healthconnect.controller",
    "com.android.hotspot2.osulogin",
    "com.android.managedprovisioning",
    "com.android.nearby.halfsheet",
    "com.android.providers.calendar",
    "com.android.wallpaperbackup",
    "com.google.android.apps.mediashell",
    "com.google.android.apps.tv.dreamx",
    "com.google.android.katniss",
    "com.google.android.onetimeinitializer",
    "com.google.android.partnersetup",
    "com.google.android.play.games",
    "com.google.android.syncadapters.calendar",
    "com.google.android.tts",
    "com.amazon.amazonvideo.livingroom",
    "com.netflix.ninja",
    "com.google.android.youtube.tv",
    "com.google.android.youtube.tvmusic",
    "com.sdt.ota",
    "com.google.android.tungsten.setupwraith",
    "com.google.android.apps.tv.launcherx"
)

$targetPackages = if ($All) { $allPackages } else { $sessionPackages }

Write-Host "Re-enabling $($targetPackages.Count) packages on RockTek GX1 ($TvHost)..."
foreach ($pkg in $targetPackages) {
    Write-Host "Enabling $pkg..."
    & $py (Join-Path $repoRoot "tools\tv.py") "pm enable --user 0 $pkg"
}

Write-Host "Restoring stock Google TV LauncherX..."
& $py (Join-Path $repoRoot "tools\tv.py") "cmd package set-home-activity --user 0 com.google.android.apps.tv.launcherx/.home.HomeActivity"

Write-Host "Clearing accessibility service mapping..."
& $py (Join-Path $repoRoot "tools\tv.py") "settings put secure enabled_accessibility_services `"`"; settings put secure accessibility_enabled 0"

Write-Host "Removing theme overlay..."
powershell -ExecutionPolicy Bypass -File (Join-Path $repoRoot "tools\theme.ps1") -TvHost $TvHost -Reset

if ($UninstallCustomLauncher) {
    Write-Host "Uninstalling com.gathin.tvhome..."
    & $py (Join-Path $repoRoot "tools\tv.py") "pm uninstall --user 0 com.gathin.tvhome"
}

Write-Host "Starting stock Google TV Home..."
& $py (Join-Path $repoRoot "tools\tv.py") "am start -W -a android.intent.action.MAIN -c android.intent.category.HOME -n com.google.android.apps.tv.launcherx/.home.HomeActivity"

Write-Host "Restore complete."
