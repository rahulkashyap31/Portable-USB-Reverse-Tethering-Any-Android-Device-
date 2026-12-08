@echo off
REM Shared portable ADB resolver and optional auto-downloader.
REM Sets ADB (full path to adb.exe), ADB_DIR, and prepends ADB_DIR to PATH.
REM Options:
REM   --no-download   Do not attempt to download platform-tools if missing
REM   --check-only    Only verify if adb.exe is available (no download, quiet)
REM   --silent        Minimize console output (auto-download still runs if needed)

set "OPT_NO_DOWNLOAD=0"
set "OPT_CHECK_ONLY=0"
set "OPT_SILENT=0"

:parse_args
if "%~1"=="" goto args_done
if /i "%~1"=="--no-download" set "OPT_NO_DOWNLOAD=1"
if /i "%~1"=="--check-only" (
    set "OPT_CHECK_ONLY=1"
    set "OPT_NO_DOWNLOAD=1"
    set "OPT_SILENT=1"
)
if /i "%~1"=="--silent" set "OPT_SILENT=1"
shift
goto parse_args

:args_done
for %%I in ("%~dp0..") do set "PROJECT_ROOT=%%~fI"
set "PORTABLE_PT_DIR=%PROJECT_ROOT%\platform-tools"
set "FOUND_ADB="

REM 1. Check already-configured ADB env var
if defined ADB call :try_adb "%ADB%"
if defined FOUND_ADB goto adb_ready

REM 2. Check bundled/portable platform-tools inside project root
call :try_adb "%PORTABLE_PT_DIR%\adb.exe"
if defined FOUND_ADB goto adb_ready

REM 3. Check alongside gnirehtet binary
call :try_adb "%PROJECT_ROOT%\gnirehtet\gnirehtet-rust-win64\adb.exe"
if defined FOUND_ADB goto adb_ready

REM 4. Check system PATH
for /f "delims=" %%P in ('where adb.exe 2^>nul') do (
    if not defined FOUND_ADB call :try_adb "%%~fP"
)
if defined FOUND_ADB goto adb_ready

REM 5. Check common Android SDK and package manager locations on Windows
if defined LOCALAPPDATA call :try_adb "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined USERPROFILE call :try_adb "%USERPROFILE%\AppData\Local\Android\Sdk\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined ANDROID_HOME call :try_adb "%ANDROID_HOME%\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined ANDROID_SDK_ROOT call :try_adb "%ANDROID_SDK_ROOT%\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

call :try_adb "C:\Android\Sdk\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

call :try_adb "C:\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined ProgramFiles call :try_adb "%ProgramFiles%\Android\android-sdk\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined ProgramData call :try_adb "%ProgramData%\chocolatey\bin\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined ProgramData call :try_adb "%ProgramData%\chocolatey\lib\adb\tools\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined USERPROFILE call :try_adb "%USERPROFILE%\scoop\shims\adb.exe"
if defined FOUND_ADB goto adb_ready

if defined USERPROFILE call :try_adb "%USERPROFILE%\scoop\apps\adb\current\platform-tools\adb.exe"
if defined FOUND_ADB goto adb_ready

REM Not found anywhere locally
if "%OPT_NO_DOWNLOAD%"=="1" goto adb_missing

if "%OPT_SILENT%"=="0" (
    echo [INFO] ADB ^(Android Platform Tools^) was not found on this computer.
    echo [INFO] Downloading official Google Android Platform Tools into:
    echo        "%PORTABLE_PT_DIR%"
    echo.
)

set "PT_URL=https://dl.google.com/android/repository/platform-tools-latest-windows.zip"
set "PT_ZIP=%PROJECT_ROOT%\platform-tools-latest-windows.zip"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference = 'Stop'; " ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "Invoke-WebRequest -Uri $env:PT_URL -OutFile $env:PT_ZIP -UseBasicParsing; " ^
    "Expand-Archive -Path $env:PT_ZIP -DestinationPath $env:PROJECT_ROOT -Force; " ^
    "Remove-Item -Path $env:PT_ZIP -Force"

if errorlevel 1 (
    if exist "%PT_ZIP%" del /f /q "%PT_ZIP%" >nul 2>&1
    goto download_failed
)

call :try_adb "%PORTABLE_PT_DIR%\adb.exe"
if defined FOUND_ADB (
    if "%OPT_SILENT%"=="0" echo [OK] Portable ADB installed successfully.
    goto adb_ready
)

:download_failed
if "%OPT_SILENT%"=="0" (
    echo.
    echo [ERROR] Could not download Android Platform Tools automatically.
    echo         Check your internet connection, or manually extract Google's
    echo         platform-tools into:
    echo         "%PORTABLE_PT_DIR%"
)
exit /b 1

:adb_missing
if "%OPT_SILENT%"=="0" (
    echo [ERROR] ADB ^(adb.exe^) was not found on this computer.
)
exit /b 1

:adb_ready
set "ADB=%FOUND_ADB%"
for %%D in ("%FOUND_ADB%") do set "ADB_DIR=%%~dpD"
if "%ADB_DIR:~-1%"=="\" set "ADB_DIR=%ADB_DIR:~0,-1%"
set "PATH=%ADB_DIR%;%PATH%"
if "%OPT_SILENT%"=="0" echo [OK] Using ADB: "%ADB%"
exit /b 0

:try_adb
if "%~1"=="" exit /b 0
if not exist "%~1" exit /b 0
"%~1" version >nul 2>&1
if errorlevel 1 exit /b 0
for %%F in ("%~1") do set "FOUND_ADB=%%~fF"
exit /b 0
