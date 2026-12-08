#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Stopping Gnirehtet relay server..."
if pkill -x gnirehtet >/dev/null 2>&1; then
    echo "[OK] Gnirehtet relay server stopped."
else
    echo "[INFO] Gnirehtet relay server is not running."
fi

# shellcheck source=scripts/setup-adb.sh
if source "$SCRIPT_DIR/scripts/setup-adb.sh" 2>/dev/null; then
    GNIREHTET_BIN="$(command -v gnirehtet 2>/dev/null || echo "$SCRIPT_DIR/gnirehtet/gnirehtet-rust-linux64/gnirehtet")"
    if [[ -x "$GNIREHTET_BIN" ]]; then
        while IFS=$'\t ' read -r serial state _; do
            if [[ "$state" == "device" ]]; then
                echo "Stopping VPN client on device $serial..."
                "$GNIREHTET_BIN" stop "$serial" >/dev/null 2>&1 || true
            fi
        done < <(adb devices | tail -n +2)
    fi
fi

echo "Done."
