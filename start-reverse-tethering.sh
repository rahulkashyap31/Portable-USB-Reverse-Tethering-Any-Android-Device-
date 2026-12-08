#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/setup-adb.sh
source "$SCRIPT_DIR/scripts/setup-adb.sh"

find_gnirehtet() {
    for candidate in \
        "$(command -v gnirehtet 2>/dev/null || true)" \
        "$SCRIPT_DIR/gnirehtet/gnirehtet-rust-linux64/gnirehtet" \
        "$SCRIPT_DIR/gnirehtet/gnirehtet"
    do
        if [[ -n "$candidate" && -x "$candidate" ]]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

GNIREHTET_BIN="$(find_gnirehtet || true)"
if [[ -z "$GNIREHTET_BIN" ]]; then
    echo "[ERROR] 'gnirehtet' binary not found for this OS." >&2
    echo "        Install it via:" >&2
    echo "          macOS: brew install gnirehtet" >&2
    echo "          Linux: download gnirehtet-rust-linux64 from https://github.com/Genymobile/gnirehtet/releases" >&2
    echo "                 and extract into $SCRIPT_DIR/gnirehtet/gnirehtet-rust-linux64/" >&2
    exit 1
fi

DEFAULT_APK="$SCRIPT_DIR/gnirehtet/gnirehtet-rust-win64/gnirehtet.apk"
if [[ -f "$DEFAULT_APK" && -z "${GNIREHTET_APK:-}" ]]; then
    export GNIREHTET_APK="$DEFAULT_APK"
fi

echo "======================================================="
echo "    Gnirehtet USB Reverse Tethering (Any Android)"
echo "======================================================="
echo "[OK] Using ADB: $ADB"
echo "[OK] Using gnirehtet: $GNIREHTET_BIN"

adb start-server >/dev/null 2>&1 || true

waited_msg=0
while true; do
    ready_devices=()
    unauth_devices=()
    offline_count=0

    while IFS=$'\t ' read -r serial state _; do
        [[ -z "$serial" ]] && continue
        case "$state" in
            device) ready_devices+=("$serial") ;;
            unauthorized) unauth_devices+=("$serial") ;;
            offline) ((offline_count+=1)) ;;
        esac
    done < <(adb devices | tail -n +2)

    if [[ ${#ready_devices[@]} -gt 0 ]]; then
        break
    fi

    if [[ $offline_count -gt 0 ]]; then
        echo "[INFO] Device appears offline. Restarting ADB server..."
        adb kill-server >/dev/null 2>&1 || true
        adb start-server >/dev/null 2>&1 || true
        sleep 2
        continue
    fi

    if [[ ${#unauth_devices[@]} -gt 0 ]]; then
        echo "[ACTION REQUIRED] Device ${unauth_devices[0]} is UNAUTHORIZED. Tap 'Allow USB debugging' on your phone."
        sleep 2
        continue
    fi

    if [[ $waited_msg -eq 0 ]]; then
        waited_msg=1
        echo "[WAITING] Connect any Android phone via USB with USB Debugging enabled..."
    fi
    sleep 2
done

get_prop() {
    adb -s "$1" shell getprop "$2" 2>/dev/null | tr -d '\r' || true
}

prepare_device() {
    local serial="$1"
    local mfr model ver sdk
    mfr="$(get_prop "$serial" ro.product.manufacturer)"
    model="$(get_prop "$serial" ro.product.model)"
    ver="$(get_prop "$serial" ro.build.version.release)"
    sdk="$(get_prop "$serial" ro.build.version.sdk)"
    echo "[OK] Connected: ${mfr:+$mfr }${model:-Android Device} (Android ${ver:-?}, API ${sdk:-?}) [$serial]"

    if [[ "$sdk" =~ ^[0-9]+$ ]] && (( sdk < 21 )); then
        echo "[ERROR] Device $serial runs Android API $sdk. Gnirehtet requires Android 5.0 (API 21) or newer." >&2
        exit 1
    fi

    if ! adb -s "$serial" shell pm list packages com.genymobile.gnirehtet 2>/dev/null | grep -q "com.genymobile.gnirehtet"; then
        if [[ -n "${GNIREHTET_APK:-}" && -f "$GNIREHTET_APK" ]]; then
            echo "[INFO] Installing Gnirehtet VPN client (gnirehtet.apk) on $serial..."
            if ! adb -s "$serial" install -r "$GNIREHTET_APK"; then
                echo "[ERROR] Could not install gnirehtet.apk on $serial." >&2
                echo "        On Xiaomi/MIUI/HyperOS enable 'Install via USB'; on OPPO/realme/OnePlus enable 'Disable permission monitoring'." >&2
                exit 1
            fi
        fi
    fi

    if [[ "${mfr,,} ${model,,}" =~ (vivo|iqoo) ]]; then
        echo "- Tip (iQOO / vivo): Keep Airplane Mode ON if needed to prevent modem reboots."
    fi
}

if [[ ${#ready_devices[@]} -eq 1 ]]; then
    serial="${ready_devices[0]}"
    prepare_device "$serial"
    echo "Starting Reverse Tethering relay (Ctrl+C to stop)..."
    exec "$GNIREHTET_BIN" run "$serial" "$@"
else
    echo "Multiple Android devices detected:"
    for i in "${!ready_devices[@]}"; do
        s="${ready_devices[$i]}"
        mfr="$(get_prop "$s" ro.product.manufacturer)"
        model="$(get_prop "$s" ro.product.model)"
        ver="$(get_prop "$s" ro.build.version.release)"
        echo "  [$((i+1))] ${mfr:+$mfr }${model:-Android Device} (Android ${ver:-?}) [$s]"
    done
    echo "  [A] All devices (autorun)"
    read -r -p "Select device [1-${#ready_devices[@]}] or A: " pick
    if [[ "$pick" == "A" || "$pick" == "a" ]]; then
        exec "$GNIREHTET_BIN" autorun "$@"
    fi
    if [[ "$pick" =~ ^[0-9]+$ ]] && (( pick >= 1 && pick <= ${#ready_devices[@]} )); then
        serial="${ready_devices[$((pick-1))]}"
        prepare_device "$serial"
        exec "$GNIREHTET_BIN" run "$serial" "$@"
    fi
    echo "[ERROR] Invalid selection." >&2
    exit 1
fi
