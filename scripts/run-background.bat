@echo off
REM Runs gnirehtet autorun in the background using portable paths.
for %%I in ("%~dp0..") do set "PROJECT_ROOT=%%~fI"
set "GNIREHTET_DIR=%PROJECT_ROOT%\gnirehtet\gnirehtet-rust-win64"

if not exist "%GNIREHTET_DIR%\gnirehtet.exe" exit /b 1

call "%~dp0setup-adb.bat" --silent
if errorlevel 1 exit /b 1

set "GNIREHTET_APK=%GNIREHTET_DIR%\gnirehtet.apk"
pushd "%GNIREHTET_DIR%"
if errorlevel 1 exit /b 1

gnirehtet.exe autorun
set "EXIT_CODE=%ERRORLEVEL%"
popd
exit /b %EXIT_CODE%
