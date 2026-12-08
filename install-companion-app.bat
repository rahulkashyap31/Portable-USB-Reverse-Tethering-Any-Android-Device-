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

echo Installing ReverseTether.apk...
adb install -r "%APK_PATH%"
if errorlevel 1 (
    echo [ERROR] Installation failed.
    pause
    exit /b 1
)

echo.
echo [OK] Companion app installed! You can now add the "USB Tether" Quick Settings tile on your phone.
pause
