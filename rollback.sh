#!/usr/bin/env bash
# Immediate recovery script for iQOO 7 (vivo I2012) debloating
# Run this script while your device is connected via ADB to restore all uninstalled packages.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/setup-adb.sh
source "$SCRIPT_DIR/scripts/setup-adb.sh"

if ! adb devices | tail -n +2 | grep -q $'\tdevice$'; then
    echo "[ERROR] No authorized Android device detected." >&2
    echo "        Connect your phone via USB with USB Debugging enabled and try again." >&2
    exit 1
fi

echo "Restoring uninstalled packages for user 0..."

# Category A: Trackers & Telemetry
adb shell cmd package install-existing com.facebook.appmanager
adb shell cmd package install-existing com.facebook.services
adb shell cmd package install-existing com.facebook.system
adb shell cmd package install-existing com.vivo.magazine
adb shell cmd package install-existing com.bbk.iqoo.logsystem
adb shell cmd package install-existing com.vivo.Tips
adb shell cmd package install-existing com.vivo.feedback
adb shell cmd package install-existing com.vivo.unionpay
adb shell cmd package install-existing com.netflix.partner.activation

# Category B: Stock Media & Browsers
adb shell cmd package install-existing com.vivo.browser
adb shell cmd package install-existing com.android.browser
adb shell cmd package install-existing com.vivo.musicwidgetmix
adb shell cmd package install-existing com.android.VideoPlayer
adb shell cmd package install-existing com.yozo.vivo.office
adb shell cmd package install-existing com.yozo.vivo.office.overlay

# Category C: Live Wallpapers
adb shell cmd package install-existing com.vlife.vivo.wallpaper
adb shell cmd package install-existing com.vivo.livewallpaper.plant
adb shell cmd package install-existing com.vivo.livewallpaper.behavior
adb shell cmd package install-existing com.vivo.livewallpaper.behavior.resources

# Category D: Gaming & Jovi Cards
adb shell cmd package install-existing com.vivo.gamewatch
adb shell cmd package install-existing com.vivo.card

# Category E: File Sharing
adb shell cmd package install-existing com.vivo.easyshare

# Category F: Google & Streaming Apps
adb shell cmd package install-existing com.google.android.apps.magazines
adb shell cmd package install-existing com.google.android.apps.subscriptions.red
adb shell cmd package install-existing com.netflix.mediaclient

# Reset AppOps for neutralized restricted packages (optional)
echo "Restoring AppOps permissions for neutralized packages..."
adb shell cmd appops set com.vivo.hiboard RUN_IN_BACKGROUND default
adb shell cmd appops set com.vivo.hiboard POST_NOTIFICATION default
adb shell cmd appops set com.vivo.globalsearch RUN_IN_BACKGROUND default
adb shell cmd appops set com.vivo.globalsearch POST_NOTIFICATION default
adb shell cmd appops set com.iqoo.website RUN_IN_BACKGROUND default
adb shell cmd appops set com.iqoo.website POST_NOTIFICATION default
adb shell cmd appops set com.android.bbkmusic RUN_IN_BACKGROUND default
adb shell cmd appops set com.android.bbkmusic POST_NOTIFICATION default
adb shell cmd appops set com.vivo.videoeditor RUN_IN_BACKGROUND default
adb shell cmd appops set com.vivo.videoeditor POST_NOTIFICATION default
adb shell cmd appops set com.vivo.assistant RUN_IN_BACKGROUND default
adb shell cmd appops set com.vivo.assistant POST_NOTIFICATION default
adb shell cmd appops set com.vivo.assistantfunction RUN_IN_BACKGROUND default
adb shell cmd appops set com.vivo.assistantfunction POST_NOTIFICATION default
adb shell cmd appops set com.vivo.livewallpaper.box RUN_IN_BACKGROUND default
adb shell cmd appops set com.vivo.livewallpaper.box POST_NOTIFICATION default

echo "Restoration complete."
