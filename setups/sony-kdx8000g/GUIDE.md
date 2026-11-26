# Sony Bravia KD-43X8000G setup guide

Use this guide to install the custom launcher, switch themes, and restore the stock Sony setup.
All commands run over ADB on Android TV 9 (`BRAVIA_ATV3_4K_PA`).

## Profile summary

- Model: Sony Bravia KD-43X8000G
- Active launcher: `com.gathin.tvhome`
- Stock launcher: `com.google.android.tvlauncher`
- Active theme overlay: `setups\sony-kdx8000g\theme` (Nothing-Slim dark header with `clock_font: nothing`)
- Alternate theme overlay: `setups\sony-kdx8000g\theme-appletv`
- Dock apps: Hotstar (`in.startv.hotstar`), SmartTube (`org.smarttube.stable`), Nuvio (`com.nuvio.tv.test`), iScope (`com.iintelligas.stb`), LocalSend (`org.localsend.localsend_app`), Play Store (`com.android.vending`)

## Build, install, and push theme

Pass the TV IP address with `-TvHost` (PowerShell) or `TV_HOST` (Bash).
Make sure `JAVA_HOME` points to JDK 17 before running the Windows script.

```powershell
powershell -ExecutionPolicy Bypass -File .\setups\sony-kdx8000g\install.ps1 -TvHost <TV_IP>
```

```bash
TV_HOST=<TV_IP> ./setups/sony-kdx8000g/install.sh
```

To push only the theme without rebuilding:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\theme.ps1 -TvHost <TV_IP> setups\sony-kdx8000g\theme
```

## Remote controls on Home

- Tap **Settings** (top-right gear button) to open Android TV System Settings.
- Hold **OK** on the **Settings** gear button to open the launcher menu for **Launcher settings** or **Reorder**.
- In **Launcher settings**, toggle clock font (`Default` or `Nothing`), clock position (`Top` or `Lower`), clock size (`Standard`, `Large`, or `Huge`), header color (`Light` or `Dark`), date weight (`Normal` or `Bold`), and greeting (`Off` or `On`).
- Hold **OK** on any tile to open **Move**, **Remove from Home**, or **App info**.
- Note: Keep `com.sony.dtv.scrums.action` enabled (`examples/sony-kd-43x8000g/debloat.txt`) so the remote's Action Menu key keeps working.

## Play Store and Play Services toggle

```powershell
$env:TV_HOST = "<TV_IP>"

# Re-enable
.\tools\venv\Scripts\python.exe .\tools\tv.py "pm enable --user 0 com.android.vending; pm enable --user 0 com.google.android.gms"

# Disable to free ~75 MB RAM
.\tools\venv\Scripts\python.exe .\tools\tv.py "pm disable-user --user 0 com.android.vending; pm disable-user --user 0 com.google.android.gms"
```

## Restore stock setup

The restore script re-enables disabled packages, resets stock Home (`com.google.android.tvlauncher`), and keeps `com.sony.dtv.scrums.action` enabled.

```powershell
# Standard restore (re-enables session packages and stock Home)
powershell -ExecutionPolicy Bypass -File .\setups\sony-kdx8000g\restore.ps1 -TvHost <TV_IP>

# Standard restore plus uninstall com.gathin.tvhome
powershell -ExecutionPolicy Bypass -File .\setups\sony-kdx8000g\restore.ps1 -TvHost <TV_IP> -UninstallLauncher

# Full restore from backup\packages-disabled.txt (checks ..\local-backups\sony-kdx8000g\backup too)
powershell -ExecutionPolicy Bypass -File .\setups\sony-kdx8000g\restore.ps1 -TvHost <TV_IP> -RestoreAll -UninstallLauncher
```

```bash
TV_HOST=<TV_IP> ./setups/sony-kdx8000g/restore.sh --restore-all --uninstall-launcher
```

## Post-setup security check

After you finish setup, switch off USB debugging and Network debugging on the TV, revoke authorizations, and verify port 5555 is closed:

```powershell
.\tools\venv\Scripts\python.exe .\tools\adb-closed.py <TV_IP>
```
