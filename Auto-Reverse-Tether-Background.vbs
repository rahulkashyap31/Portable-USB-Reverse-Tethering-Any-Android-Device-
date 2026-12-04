Set WshShell = CreateObject("WScript.Shell")
WshShell.CurrentDirectory = "D:\Apps\Android App\DBIQOO 7\gnirehtet\gnirehtet-rust-win64"
WshShell.Environment("PROCESS").Item("PATH") = "C:\Users\HP\AppData\Local\Android\Sdk\platform-tools;" & WshShell.Environment("PROCESS").Item("PATH")
WshShell.Environment("PROCESS").Item("ADB") = "C:\Users\HP\AppData\Local\Android\Sdk\platform-tools\adb.exe"

' Run gnirehtet autorun silently (window style 0 = hidden)
WshShell.Run "gnirehtet.exe autorun", 0, False
