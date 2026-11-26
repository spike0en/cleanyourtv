# RockTek GX1 (Google TV 14) setup guide

Use this guide to restore the RockTek GX1 (`HPR3A1325_4K`, Realtek RTD1325) or push its theme overlay.
Debloat rules and key details live in `examples/rocktek-gx1/debloat.txt`.

## Profile summary

- Model: RockTek GX1 (`HPR3A1325_4K`)
- OS: Google TV 14 (`UTT1.250214.001.C1.0.4_20251128`)
- Active launcher: `com.gathin.tvhome`
- Stock launcher: `com.google.android.apps.tv.launcherx`
- Active theme overlay: `setups\rocktek-gx1\theme-nothing` (Nothing-Slim dark header with `clock_font: nothing`, 6-column frosted dock, Settings keycode 83)
- Alternate theme overlay: `setups\rocktek-gx1\theme` (5-column Apple TV dark glass dock)

## Preserved hardware and remote features

- Google TV mobile remote service (`com.google.android.tv.remote.service`) stays enabled.
- Front panel LED services (`com.sdt.demo.control`, `com.sdt.frontpanelledsservice`) stay enabled.
- Remote pairing (`com.sdt.mecoolrcupair`, `com.sdt.globalkey`) stays enabled.
- Remote Settings gear button (keycode `83`, `KEYCODE_NOTIFICATION`) is mapped in `setups/rocktek-gx1/theme/config.json`.

## Push theme to RockTek GX1

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\theme.ps1 -TvHost <TV_IP> setups\rocktek-gx1\theme-nothing
```

For the 5-column Apple TV style glass dock instead:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\theme.ps1 -TvHost <TV_IP> setups\rocktek-gx1\theme
```

## Re-enable individual apps

```powershell
$env:TV_HOST = "<TV_IP>"

# Google Assistant
.\tools\venv\Scripts\python.exe .\tools\tv.py "pm enable --user 0 com.google.android.katniss"

# Built-in Chromecast
.\tools\venv\Scripts\python.exe .\tools\tv.py "pm enable --user 0 com.google.android.apps.mediashell"

# YouTube / Netflix
.\tools\venv\Scripts\python.exe .\tools\tv.py "pm enable --user 0 com.google.android.youtube.tv; pm enable --user 0 com.netflix.ninja"
```

## Restore stock Google TV

```powershell
# Re-enable the 7 handover packages and restore LauncherX
powershell -ExecutionPolicy Bypass -File .\setups\rocktek-gx1\restore.ps1 -TvHost <TV_IP>

# Also uninstall com.gathin.tvhome
powershell -ExecutionPolicy Bypass -File .\setups\rocktek-gx1\restore.ps1 -TvHost <TV_IP> -UninstallCustomLauncher

# Re-enable all 36 disabled packages and uninstall custom launcher
powershell -ExecutionPolicy Bypass -File .\setups\rocktek-gx1\restore.ps1 -TvHost <TV_IP> -All -UninstallCustomLauncher
```

```bash
TV_HOST=<TV_IP> ./setups/rocktek-gx1/restore.sh --all --uninstall-custom-launcher
```

## Post-setup security check

After you finish setup, switch off USB debugging on the box, revoke authorizations, and verify port 5555 is closed:

```powershell
.\tools\venv\Scripts\python.exe .\tools\adb-closed.py <TV_IP>
```
