#!/usr/bin/env bash
# Restore script for Sony Bravia KD-43X8000G (BRAVIA_ATV3_4K)
set -e

TV_HOST="${TV_HOST:-}"
UNINSTALL_LAUNCHER=0
RESTORE_ALL=0
BACKUP_FILE=""

for arg in "$@"; do
    case "$arg" in
        --uninstall-launcher|-u) UNINSTALL_LAUNCHER=1 ;;
        --restore-all|-a) RESTORE_ALL=1 ;;
        --help|-h)
            echo "Usage: TV_HOST=<TV_IP> $0 [--restore-all] [--uninstall-launcher] [TV_IP]"
            exit 0
            ;;
        *) TV_HOST="$arg" ;;
    esac
done

if [ -z "$TV_HOST" ]; then
    read -r -p "Enter Sony TV IP address (e.g. 192.168.1.50): " TV_HOST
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

# Keep com.sony.dtv.scrums.action enabled so Action Menu continues to work.
TARGET_PACKAGES=(
    "com.sony.dtv.b2b.noderuntime.normal"
    "com.sony.dtv.b2b.noderuntime.privilege"
    "com.sony.dtv.b2b.frameworkextension"
    "com.sony.dtv.b2b.prosettings"
    "com.sony.dtv.b2b.importexport"
    "com.sony.dtv.b2b.webappruntimedrm"
    "com.sony.dtv.sonyloglevelsettingsys"
    "com.sony.dtv.sonyloglevelsettingvnd"
    "com.mediatek.agent"
    "com.mediatek.dmagent"
    "com.sony.dtv.sonybugreportsys"
    "com.sony.dtv.browser.webappruntimeextension"
    "com.sony.dtv.tuningconfirmation_dvbt"
    "com.sony.dtv.hbbtvlauncher"
    "com.sony.dtv.serviceinformation"
    "android.autoinstalls.config.sony.bravia"
    "com.sony.dtv.tvlaunchercustomizer"
    "com.sony.dtv.tvlaunchercustomizer.overlay.apporder"
    "com.sony.dtv.bivlinfo"
    "com.uei.quicksetsdk.sony"
    "com.google.android.backdrop"
    "com.google.android.tvrecommendations"
    "com.google.android.tvlauncher"
)

if [ "$RESTORE_ALL" -eq 1 ]; then
    for cand in \
        "$REPO_ROOT/backup/sony-kdx8000g/packages-disabled.txt" \
        "$REPO_ROOT/backup/packages-disabled.txt" \
        "$(dirname "$REPO_ROOT")/local-backups/sony-kdx8000g/backup/packages-disabled.txt"; do
        if [ -f "$cand" ]; then
            BACKUP_FILE="$cand"
            break
        fi
    done
    if [ -n "$BACKUP_FILE" ]; then
        echo "Reading backup list from $BACKUP_FILE..."
        EXTRA_PKGS=$(python3 -c "
import sys
for enc in ('utf-16', 'utf-8', 'latin-1'):
    try:
        with open(sys.argv[1], 'r', encoding=enc) as f:
            for line in f:
                p = line.strip().replace('package:', '').strip()
                if p and not p.startswith('#'):
                    print(p)
        break
    except Exception:
        pass
" "$BACKUP_FILE" 2>/dev/null || true)
        for p in $EXTRA_PKGS; do
            TARGET_PACKAGES+=("$p")
        done
    else
        echo "Warning: backup packages-disabled.txt not found. Restoring session packages only." >&2
    fi
fi

echo "Re-enabling ${#TARGET_PACKAGES[@]} packages on $TV_HOST..."
for pkg in "${TARGET_PACKAGES[@]}"; do
    echo "Enabling $pkg..."
    $PY "$REPO_ROOT/tools/tv.py" "pm enable --user 0 $pkg" || true
done

echo "Restoring stock Sony Leanback launcher..."
$PY "$REPO_ROOT/tools/tv.py" "cmd package set-home-activity --user 0 com.google.android.tvlauncher/.MainActivity"

if [ "$UNINSTALL_LAUNCHER" -eq 1 ]; then
    echo "Uninstalling com.gathin.tvhome..."
    $PY "$REPO_ROOT/tools/tv.py" "pm uninstall com.gathin.tvhome" || true
fi

echo "Restore complete."
