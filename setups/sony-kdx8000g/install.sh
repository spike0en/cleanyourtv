#!/usr/bin/env bash
# Build and install the unified launcher plus Sony Nothing-Slim theme.
set -e

TV_HOST="${TV_HOST:-$1}"
if [ -z "$TV_HOST" ]; then
    read -r -p "Enter Sony TV IP address (e.g. 192.168.1.50): " TV_HOST
fi
if [ -z "$TV_HOST" ]; then
    echo "No TV IP address provided." >&2
    exit 1
fi
export TV_HOST

THEME_DIR="${2:-setups/sony-kdx8000g/theme}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PY="$REPO_ROOT/tools/venv/bin/python"
if [ ! -f "$PY" ]; then
    PY="python3"
fi

echo "Building release APK..."
(cd "$REPO_ROOT/launcher" && ./gradlew assembleRelease -q --console=plain)

APK="$REPO_ROOT/launcher/app/build/outputs/apk/release/app-release.apk"
echo "Uploading APK to TV ($TV_HOST)..."
$PY "$REPO_ROOT/tools/b64push.py" "$APK" /data/local/tmp/tvhome.apk

echo "Installing APK..."
$PY "$REPO_ROOT/tools/tv.py" "pm install -r /data/local/tmp/tvhome.apk; rm -f /data/local/tmp/tvhome.apk"

echo "Compiling dex in speed mode..."
$PY "$REPO_ROOT/tools/tv.py" "cmd package compile -m speed -f com.gathin.tvhome"

echo "Applying theme $THEME_DIR..."
"$REPO_ROOT/tools/theme.sh" "$REPO_ROOT/$THEME_DIR"

echo "Done."
