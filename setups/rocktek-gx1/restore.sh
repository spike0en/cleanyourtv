#!/usr/bin/env bash
# Restore script for RockTek GX1 (UHD Google TV STB, Android 14)
set -e

TV_HOST="${TV_HOST:-}"
UNINSTALL_LAUNCHER=0
RESTORE_ALL=0

for arg in "$@"; do
    case "$arg" in
        --uninstall-custom-launcher|-u) UNINSTALL_LAUNCHER=1 ;;
        --all|-a) RESTORE_ALL=1 ;;
        --help|-h)
            echo "Usage: TV_HOST=<TV_IP> $0 [--all] [--uninstall-custom-launcher] [TV_IP]"
            exit 0
            ;;
        *) TV_HOST="$arg" ;;
    esac
done

if [ -z "$TV_HOST" ]; then
    read -r -p "Enter RockTek GX1 IP address (e.g. 192.168.1.50): " TV_HOST
fi
if [ -z "$TV_HOST" ]; then
    echo "No TV IP address provided." >&2
    exit 1
fi
export TV_HOST

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PY="$REPO_ROOT/tools/venv/bin/python"
if [ ! -f "$PY" ]; then
    PY="python3"
fi

SESSION_PACKAGES=(
    "com.google.android.apps.tv.launcherx"
    "com.google.android.tungsten.setupwraith"
    "com.google.android.apps.tv.dreamx"
    "com.google.android.katniss"
    "com.sdt.producttest"
    "com.rtk.partnerinterface"
    "com.realtek.slices"
)

ALL_PACKAGES=(
    "com.android.adservices.api"
    "com.android.federatedcompute.services"
    "com.android.ondevicepersonalization.services"
    "com.google.android.feedback"
    "com.android.tv.feedbackconsent"
    "com.android.cts.ctsshim"
    "android.autoinstalls.config.RTKSTBAndroid.device"
    "com.oem.qa"
    "com.oemservice"
    "com.realtek.slices"
    "com.rtk.partnerinterface"
    "com.sdt.customization"
    "com.sdt.producttest"
    "com.android.cameraextensions"
    "com.android.dreams.basic"
    "com.android.healthconnect.controller"
    "com.android.hotspot2.osulogin"
    "com.android.managedprovisioning"
    "com.android.nearby.halfsheet"
    "com.android.providers.calendar"
    "com.android.wallpaperbackup"
    "com.google.android.apps.mediashell"
    "com.google.android.apps.tv.dreamx"
    "com.google.android.katniss"
    "com.google.android.onetimeinitializer"
    "com.google.android.partnersetup"
    "com.google.android.play.games"
    "com.google.android.syncadapters.calendar"
    "com.google.android.tts"
    "com.amazon.amazonvideo.livingroom"
    "com.netflix.ninja"
    "com.google.android.youtube.tv"
    "com.google.android.youtube.tvmusic"
    "com.sdt.ota"
    "com.google.android.tungsten.setupwraith"
    "com.google.android.apps.tv.launcherx"
)

TARGET_PACKAGES=("${SESSION_PACKAGES[@]}")
if [ "$RESTORE_ALL" -eq 1 ]; then
    TARGET_PACKAGES=("${ALL_PACKAGES[@]}")
fi

echo "Re-enabling ${#TARGET_PACKAGES[@]} packages on RockTek GX1 ($TV_HOST)..."
for pkg in "${TARGET_PACKAGES[@]}"; do
    echo "Enabling $pkg..."
    $PY "$REPO_ROOT/tools/tv.py" "pm enable --user 0 $pkg" || true
done

echo "Restoring stock Google TV LauncherX..."
$PY "$REPO_ROOT/tools/tv.py" "cmd package set-home-activity --user 0 com.google.android.apps.tv.launcherx/.home.HomeActivity"

echo "Clearing accessibility service mapping..."
$PY "$REPO_ROOT/tools/tv.py" "settings put secure enabled_accessibility_services \"\"; settings put secure accessibility_enabled 0"

echo "Removing theme overlay..."
"$REPO_ROOT/tools/theme.sh" --reset || true

if [ "$UNINSTALL_LAUNCHER" -eq 1 ]; then
    echo "Uninstalling com.gathin.tvhome..."
    $PY "$REPO_ROOT/tools/tv.py" "pm uninstall --user 0 com.gathin.tvhome" || true
fi

echo "Starting stock Google TV Home..."
$PY "$REPO_ROOT/tools/tv.py" "am start -W -a android.intent.action.MAIN -c android.intent.category.HOME -n com.google.android.apps.tv.launcherx/.home.HomeActivity" || true

echo "Restore complete."
