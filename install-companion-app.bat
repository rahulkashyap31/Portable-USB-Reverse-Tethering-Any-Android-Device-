@echo off
title Install Reverse Tether Companion App

for %%I in ("%~dp0.") do set "PROJECT_ROOT=%%~fI"
set "APK_PATH=%PROJECT_ROOT%\ReverseTether.apk"

if not exist "%APK_PATH%" (
    echo [ERROR] Missing APK: "%APK_PATH%"
    pause
    exit /b 1
)

call "%PROJECT_ROOT%\scripts\setup-adb.bat"
if errorlevel 1 (
    pause
    exit /b 1
)

echo Checking for connected Android device...
set /a READY_COUNT=0
for /f "skip=1 tokens=1,2" %%A in ('adb devices 2^>nul') do (
    if "%%B"=="device" (
        set /a READY_COUNT+=1
        call set "DEV_%%READY_COUNT%%=%%A"
    )
)

if %READY_COUNT% EQU 0 (
    echo [ERROR] No authorized Android device detected.
    echo         Connect your phone via USB with USB Debugging enabled and try again.
    pause
    exit /b 1
)

if %READY_COUNT% EQU 1 (
    set "TARGET_SERIAL=%DEV_1%"
    goto install_apk
)

echo Multiple Android devices detected:
for /l %%I in (1,1,%READY_COUNT%) do call :show_dev %%I
set "PICK="
set /p "PICK=Select device [1-%READY_COUNT%]: "
set "TARGET_SERIAL="
for /l %%I in (1,1,%READY_COUNT%) do (
    if "%PICK%"=="%%I" call set "TARGET_SERIAL=%%DEV_%%I%%"
)
if not defined TARGET_SERIAL (
    echo [ERROR] Invalid selection.
    pause
    exit /b 1
)

:install_apk
set "DEV_SDK=0"
for /f "delims=" %%S in ('adb -s "%TARGET_SERIAL%" shell getprop ro.build.version.sdk 2^>nul') do set "DEV_SDK=%%S"
set /a DEV_SDK_NUM=0
set /a DEV_SDK_NUM=%DEV_SDK% 2>nul
if %DEV_SDK_NUM% GTR 0 if %DEV_SDK_NUM% LSS 26 (
    echo [ERROR] ReverseTether.apk requires Android 8.0 ^(API 26^) or newer.
    echo         Note: Reverse tethering itself still works via start-reverse-tethering.bat ^(gnirehtet.apk^).
    pause
    exit /b 1
)

echo Installing ReverseTether.apk onto %TARGET_SERIAL%...
adb -s "%TARGET_SERIAL%" install -r "%APK_PATH%"
if errorlevel 1 (
    echo [ERROR] Installation failed.
    pause
    exit /b 1
)

echo.
echo [OK] Companion app installed!
if %DEV_SDK_NUM% GEQ 34 (
    echo [NOTE] On Android 14+, use the app's Start/Stop buttons rather than the Quick Settings tile.
) else (
    echo        You can also add the "USB Tether" Quick Settings tile on your phone.
)
pause
exit /b 0

:show_dev
call set "CUR_SER=%%DEV_%~1%%"
set "CUR_MODEL=Android Device"
for /f "delims=" %%M in ('adb -s "%CUR_SER%" shell getprop ro.product.model 2^>nul') do if not "%%M"=="" set "CUR_MODEL=%%M"
echo   [%~1] %CUR_MODEL% ^(%CUR_SER%^)
exit /b 0
