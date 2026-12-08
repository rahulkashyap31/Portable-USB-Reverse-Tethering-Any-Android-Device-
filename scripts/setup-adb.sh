#!/usr/bin/env bash
# Shared portable ADB resolver for Linux and macOS.
# Usage: source scripts/setup-adb.sh

_setup_adb_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$_setup_adb_dir/.." && pwd)"
export PROJECT_ROOT

_try_adb() {
    local candidate="$1"
    if [[ -n "$candidate" && -x "$candidate" ]] && "$candidate" version >/dev/null 2>&1; then
        ADB="$candidate"
        return 0
    fi
    return 1
}

ADB=""
if [[ -n "${ADB:-}" ]]; then
    _try_adb "$ADB" || true
fi

if [[ -z "$ADB" ]]; then
    for candidate in \
        "$PROJECT_ROOT/platform-tools/adb" \
        "$(command -v adb 2>/dev/null || true)" \
        "$HOME/Android/Sdk/platform-tools/adb" \
        "$HOME/Library/Android/sdk/platform-tools/adb" \
        "${ANDROID_HOME:-}/platform-tools/adb" \
        "${ANDROID_SDK_ROOT:-}/platform-tools/adb" \
        "/opt/homebrew/bin/adb" \
        "/usr/local/bin/adb"
    do
        if _try_adb "$candidate"; then
            break
        fi
    done
fi

if [[ -z "$ADB" ]]; then
    echo "[ERROR] 'adb' (Android Platform Tools) was not found." >&2
    echo "        Install it via:" >&2
    echo "          macOS:         brew install android-platform-tools" >&2
    echo "          Debian/Ubuntu: sudo apt install adb" >&2
    echo "          Arch:          sudo pacman -S android-tools" >&2
    echo "        Or place platform-tools inside: $PROJECT_ROOT/platform-tools/" >&2
    return 1 2>/dev/null || exit 1
fi

ADB_DIR="$(dirname "$ADB")"
export ADB
export ADB_DIR
export PATH="$ADB_DIR:$PATH"
