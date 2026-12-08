@echo off
for %%I in ("%~dp0.") do set "PROJECT_ROOT=%%~fI"
set "GNIREHTET_DIR=%PROJECT_ROOT%\gnirehtet\gnirehtet-rust-win64"

echo Stopping Gnirehtet relay server...
tasklist /fi "imagename eq gnirehtet.exe" 2>nul | find /i "gnirehtet.exe" >nul
if errorlevel 1 (
    echo [INFO] Gnirehtet relay server is not running.
) else (
    taskkill /f /im gnirehtet.exe >nul 2>&1
    echo [OK] Gnirehtet relay server stopped.
)

REM Also stop the VPN client on connected Android devices if ADB is already present
call "%PROJECT_ROOT%\scripts\setup-adb.bat" --check-only
if not errorlevel 1 (
    if exist "%GNIREHTET_DIR%\gnirehtet.exe" (
        pushd "%GNIREHTET_DIR%"
        for /f "skip=1 tokens=1,2" %%A in ('adb devices 2^>nul') do (
            if "%%B"=="device" (
                echo Stopping VPN client on device %%A...
                gnirehtet.exe stop "%%A" >nul 2>&1
            )
        )
        popd
    )
)

echo Done.
if /i not "%~1"=="--no-pause" pause
