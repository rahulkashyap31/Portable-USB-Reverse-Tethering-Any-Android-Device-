@echo off
REM Immediate recovery script for iQOO 7 (vivo I2012) debloating
REM Run this script while your device is connected via ADB to restore all uninstalled packages.

for %%I in ("%~dp0.") do set "PROJECT_ROOT=%%~fI"

call "%PROJECT_ROOT%\scripts\setup-adb.bat"
if errorlevel 1 (
    pause
    exit /b 1
)

echo Checking for connected Android device...
set "READY_COUNT=0"
for /f "skip=1 tokens=1,2" %%A in ('adb devices 2^>nul') do (
    if "%%B"=="device" set /a READY_COUNT+=1
)
if %READY_COUNT% EQU 0 (
    echo [ERROR] No authorized Android device detected.
    echo         Connect your phone via USB with USB Debugging enabled and try again.
    pause
    exit /b 1
)

echo Restoring uninstalled packages for user 0...

REM Category A: Trackers & Telemetry
adb shell cmd package install-existing com.facebook.appmanager
adb shell cmd package install-existing com.facebook.services
adb shell cmd package install-existing com.facebook.system
adb shell cmd package install-existing com.vivo.magazine
adb shell cmd package install-existing com.bbk.iqoo.logsystem
adb shell cmd package install-existing com.vivo.Tips
adb shell cmd package install-existing com.vivo.feedback
adb shell cmd package install-existing com.vivo.unionpay
adb shell cmd package install-existing com.netflix.partner.activation

REM Category B: Stock Media & Browsers
adb shell cmd package install-existing com.vivo.browser
adb shell cmd package install-existing com.android.browser
adb shell cmd package install-existing com.vivo.musicwidgetmix
adb shell cmd package install-existing com.android.VideoPlayer
adb shell cmd package install-existing com.yozo.vivo.office
adb shell cmd package install-existing com.yozo.vivo.office.overlay

REM Category C: Live Wallpapers
adb shell cmd package install-existing com.vlife.vivo.wallpaper
adb shell cmd package install-existing com.vivo.livewallpaper.plant
adb shell cmd package install-existing com.vivo.livewallpaper.behavior
adb shell cmd package install-existing com.vivo.livewallpaper.behavior.resources

REM Category D: Gaming & Jovi Cards
adb shell cmd package install-existing com.vivo.gamewatch
adb shell cmd package install-existing com.vivo.card

REM Category E: File Sharing
adb shell cmd package install-existing com.vivo.easyshare

REM Category F: Google & Streaming Apps
adb shell cmd package install-existing com.google.android.apps.magazines
adb shell cmd package install-existing com.google.android.apps.subscriptions.red
adb shell cmd package install-existing com.netflix.mediaclient

REM Reset AppOps for neutralized restricted packages (optional)
echo Restoring AppOps permissions for neutralized packages...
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

echo Restoration complete.
pause
