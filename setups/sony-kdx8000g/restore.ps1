# Restore script for Sony Bravia KD-43X8000G (BRAVIA_ATV3_4K)
param(
    [string]$TvHost = $env:TV_HOST,
    [switch]$UninstallLauncher,
    [switch]$RestoreAll,
    [string]$BackupFile
)

if (-not $TvHost) {
    $TvHost = Read-Host "Enter Sony TV IP address (e.g. 192.168.1.50)"
}
if (-not $TvHost) {
    Write-Error "No TV IP address provided."
    exit 1
}

$env:TV_HOST = $TvHost
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$py = Join-Path $repoRoot "tools\venv\Scripts\python.exe"
if (-not (Test-Path $py)) { $py = "python" }

# Keep com.sony.dtv.scrums.action enabled so Action Menu continues to work.
$sessionPackages = @(
    "com.sony.dtv.b2b.noderuntime.normal",
    "com.sony.dtv.b2b.noderuntime.privilege",
    "com.sony.dtv.b2b.frameworkextension",
    "com.sony.dtv.b2b.prosettings",
    "com.sony.dtv.b2b.importexport",
    "com.sony.dtv.b2b.webappruntimedrm",
    "com.sony.dtv.sonyloglevelsettingsys",
    "com.sony.dtv.sonyloglevelsettingvnd",
    "com.mediatek.agent",
    "com.mediatek.dmagent",
    "com.sony.dtv.sonybugreportsys",
    "com.sony.dtv.browser.webappruntimeextension",
    "com.sony.dtv.tuningconfirmation_dvbt",
    "com.sony.dtv.hbbtvlauncher",
    "com.sony.dtv.serviceinformation",
    "android.autoinstalls.config.sony.bravia",
    "com.sony.dtv.tvlaunchercustomizer",
    "com.sony.dtv.tvlaunchercustomizer.overlay.apporder",
    "com.sony.dtv.bivlinfo",
    "com.uei.quicksetsdk.sony",
    "com.google.android.backdrop",
    "com.google.android.tvrecommendations",
    "com.google.android.tvlauncher"
)

$targetPackages = [System.Collections.Generic.List[string]]::new()
foreach ($pkg in $sessionPackages) {
    if (-not $targetPackages.Contains($pkg)) {
        $targetPackages.Add($pkg)
    }
}

if ($RestoreAll) {
    if (-not $BackupFile) {
        $candidates = @(
            (Join-Path $repoRoot "backup\sony-kdx8000g\packages-disabled.txt"),
            (Join-Path $repoRoot "backup\packages-disabled.txt"),
            (Join-Path (Split-Path -Parent $repoRoot) "local-backups\sony-kdx8000g\backup\packages-disabled.txt")
        )
        $BackupFile = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    }
    if ($BackupFile -and (Test-Path $BackupFile)) {
        Write-Host "Reading backup list from $BackupFile..."
        foreach ($line in (Get-Content $BackupFile)) {
            $cleanLine = $line.Trim()
            $pkg = if ($cleanLine.StartsWith("package:")) { $cleanLine.Substring(8).Trim() } else { $cleanLine }
            if ($pkg -and -not $pkg.StartsWith("#") -and -not $targetPackages.Contains($pkg)) {
                $targetPackages.Add($pkg)
            }
        }
    } else {
        Write-Warning "Backup packages-disabled.txt not found. Restoring session packages only."
    }
}

Write-Host "Re-enabling $($targetPackages.Count) packages on $TvHost..."
foreach ($pkg in $targetPackages) {
    Write-Host "Enabling $pkg..."
    & $py (Join-Path $repoRoot "tools\tv.py") "pm enable --user 0 $pkg"
}

Write-Host "Restoring stock Sony Leanback launcher..."
& $py (Join-Path $repoRoot "tools\tv.py") "cmd package set-home-activity --user 0 com.google.android.tvlauncher/.MainActivity"

if ($UninstallLauncher) {
    Write-Host "Uninstalling com.gathin.tvhome..."
    & $py (Join-Path $repoRoot "tools\tv.py") "pm uninstall com.gathin.tvhome"
}

Write-Host "Restore complete."
