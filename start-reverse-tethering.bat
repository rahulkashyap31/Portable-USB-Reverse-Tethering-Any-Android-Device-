@echo off
title Reverse Tethering - iQOO 7
echo =======================================================
echo        Gnirehtet USB Reverse Tethering for iQOO 7
echo =======================================================
echo.
echo Make sure your phone is connected via USB with USB Debugging enabled.
echo Note: Keep Airplane Mode ON on your phone to prevent modem reboots.
echo.

set "PATH=C:\Users\Rahul\AppData\Local\Android\Sdk\platform-tools;%PATH%"
set "ADB=C:\Users\Rahul\AppData\Local\Android\Sdk\platform-tools\adb.exe"

cd /d "D:\Apps\IQOO-7-Reverse-Thetring\gnirehtet\gnirehtet-rust-win64"


echo Starting Reverse Tethering relay...
echo Tap 'OK' on your phone screen if a VPN Connection Request prompt appears.
echo Keep this window open while browsing or using internet on your phone.
echo (Press Ctrl+C to stop).
echo.

gnirehtet.exe run

pause
