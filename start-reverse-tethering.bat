@echo off
title USB Reverse Tethering (Portable)

for %%I in ("%~dp0.") do set "PROJECT_ROOT=%%~fI"
set "GNIREHTET_DIR=%PROJECT_ROOT%\gnirehtet\gnirehtet-rust-win64"
set "GNIREHTET_EXE=%GNIREHTET_DIR%\gnirehtet.exe"
set "GNIREHTET_APK=%GNIREHTET_DIR%\gnirehtet.apk"

echo =======================================================
echo        Gnirehtet USB Reverse Tethering (Portable)
echo =======================================================
echo.

if not exist "%GNIREHTET_EXE%" (
    echo [ERROR] Missing binary: "%GNIREHTET_EXE%"
    echo         Make sure the full project folder was copied/cloned intact.
    pause
    exit /b 1
)

if not exist "%GNIREHTET_APK%" (
    echo [ERROR] Missing APK: "%GNIREHTET_APK%"
    echo         Make sure the full project folder was copied/cloned intact.
    pause
    exit /b 1
)

call "%PROJECT_ROOT%\scripts\setup-adb.bat"
if errorlevel 1 (
    echo.
    pause
    exit /b 1
)

REM Prevent port 31416 conflict if a previous gnirehtet relay is already running
tasklist /fi "imagename eq gnirehtet.exe" 2>nul | find /i "gnirehtet.exe" >nul
if not errorlevel 1 (
    echo.
    echo [WARN] Another gnirehtet.exe process is already running ^(port 31416 may be in use^).
    set /p "KILL_PREV=Stop the existing process and continue? [Y/n]: "
    if /i "%KILL_PREV%"=="n" (
        echo Cancelled.
        pause
        exit /b 0
    )
    taskkill /f /im gnirehtet.exe >nul 2>&1
    timeout /t 1 /nobreak >nul
)

echo.
echo Starting ADB server...
adb start-server >nul 2>&1

set "WAITED_MSG=0"
set "UNAUTH_MSG="

:wait_device
set /a READY_COUNT=0
set /a UNAUTH_COUNT=0
set /a OFFLINE_COUNT=0
set "UNAUTH_SERIAL="

for /f "skip=1 tokens=1,2" %%A in ('adb devices 2^>nul') do (
    call :classify_device "%%A" "%%B"
)

if %READY_COUNT% GEQ 1 goto device_found

if %OFFLINE_COUNT% GEQ 1 (
    echo [INFO] Device appears offline. Restarting ADB server...
    adb kill-server >nul 2>&1
    adb start-server >nul 2>&1
    timeout /t 2 /nobreak >nul
    goto wait_device
)

if %UNAUTH_COUNT% GEQ 1 (
    if not "%UNAUTH_MSG%"=="%UNAUTH_SERIAL%" (
        set "UNAUTH_MSG=%UNAUTH_SERIAL%"
        echo.
        echo [ACTION REQUIRED] Device "%UNAUTH_SERIAL%" is UNAUTHORIZED.
        echo   1. Unlock your phone screen.
        echo   2. Tap "Allow USB debugging" ^(check "Always allow from this computer"^).
        echo   Waiting for authorization...
    )
    timeout /t 2 /nobreak >nul
    goto wait_device
)

if "%WAITED_MSG%"=="0" (
    set "WAITED_MSG=1"
    echo.
    echo [WAITING] No Android device detected yet.
    echo   1. Connect your phone via a data-capable USB cable.
    echo   2. Enable Developer Options ^> USB Debugging on your phone.
    echo   3. If prompted for USB mode, select "File Transfer / MTP".
    echo   Waiting for device... ^(Press Ctrl+C to cancel^)
)
timeout /t 2 /nobreak >nul
goto wait_device

:device_found
echo.
if %READY_COUNT% EQU 1 (
    set "TARGET_SERIAL=%DEV_1%"
    set "RUN_MODE=run"
    call :print_device_info "%DEV_1%"
    goto start_relay
)

echo Multiple Android devices detected:
echo.
set /a IDX=1
:list_loop
if %IDX% GTR %READY_COUNT% goto choose_device
call :show_numbered_device %IDX%
set /a IDX+=1
goto list_loop

:choose_device
echo   [A] All devices ^(autorun^)
echo.
set /p "PICK=Select device number [1-%READY_COUNT%] or A for all: "
if /i "%PICK%"=="A" (
    set "RUN_MODE=autorun"
    set "TARGET_SERIAL="
    goto start_relay
)
call :resolve_pick "%PICK%"
if not defined TARGET_SERIAL (
    echo [ERROR] Invalid selection "%PICK%".
    goto choose_device
)
set "RUN_MODE=run"

:start_relay
echo.
echo Starting Reverse Tethering relay...
echo - Tap "OK" on your phone if a VPN Connection Request prompt appears.
echo - Note for iQOO / vivo devices: keep Airplane Mode ON if needed to prevent modem reboots.
echo - Keep this window open while using internet on your phone ^(Press Ctrl+C to stop^).
echo.

pushd "%GNIREHTET_DIR%"
if "%RUN_MODE%"=="autorun" (
    gnirehtet.exe autorun
) else (
    gnirehtet.exe run "%TARGET_SERIAL%"
)
set "RUN_EXIT=%ERRORLEVEL%"
popd

echo.
if not "%RUN_EXIT%"=="0" (
    echo [INFO] Gnirehtet exited with code %RUN_EXIT%.
) else (
    echo [INFO] Reverse Tethering stopped.
)
pause
exit /b %RUN_EXIT%

:classify_device
if "%~1"=="" exit /b 0
if "%~2"=="device" (
    set /a READY_COUNT+=1
    call set "DEV_%%READY_COUNT%%=%~1"
    exit /b 0
)
if "%~2"=="unauthorized" (
    set /a UNAUTH_COUNT+=1
    set "UNAUTH_SERIAL=%~1"
    exit /b 0
)
if "%~2"=="offline" (
    set /a OFFLINE_COUNT+=1
    exit /b 0
)
exit /b 0

:get_model
set "TMP_MODEL=Android Device"
for /f "delims=" %%M in ('adb -s "%~1" shell getprop ro.product.model 2^>nul') do (
    if not "%%M"=="" set "TMP_MODEL=%%M"
)
exit /b 0

:print_device_info
call :get_model "%~1"
echo [OK] Connected device: %TMP_MODEL% ^(%~1^)
exit /b 0

:show_numbered_device
call set "CUR_SER=%%DEV_%~1%%"
call :get_model "%CUR_SER%"
echo   [%~1] %TMP_MODEL% ^(%CUR_SER%^)
exit /b 0

:resolve_pick
set "TARGET_SERIAL="
for /l %%I in (1,1,%READY_COUNT%) do (
    if "%~1"=="%%I" call set "TARGET_SERIAL=%%DEV_%%I%%"
)
exit /b 0
