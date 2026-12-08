Set fso = CreateObject("Scripting.FileSystemObject")
Set WshShell = CreateObject("WScript.Shell")

RootDir = fso.GetParentFolderName(WScript.ScriptFullName)
SetupAdb = RootDir & "\scripts\setup-adb.bat"
RunBg = RootDir & "\scripts\run-background.bat"
StartBat = RootDir & "\start-reverse-tethering.bat"

If Not fso.FileExists(RootDir & "\gnirehtet\gnirehtet-rust-win64\gnirehtet.exe") Then
    MsgBox "Missing gnirehtet.exe in:" & vbCrLf & RootDir & "\gnirehtet\gnirehtet-rust-win64", vbCritical, "Reverse Tethering"
    WScript.Quit 1
End If

' Check if gnirehtet.exe is already running
Set objWMIService = GetObject("winmgmts:\\.\root\cimv2")
Set colProcesses = objWMIService.ExecQuery("Select * from Win32_Process Where Name = 'gnirehtet.exe'")
If colProcesses.Count > 0 Then
    WScript.Quit 0
End If

' Check if ADB is available before launching silently
rc = WshShell.Run("cmd /c """ & SetupAdb & """ --check-only", 0, True)
If rc <> 0 Then
    ans = MsgBox("ADB (Android Platform Tools) was not found on this computer." & vbCrLf & vbCrLf & _
                 "Would you like to open start-reverse-tethering.bat to auto-download ADB and start?", _
                 vbYesNo + vbQuestion, "Reverse Tethering - Setup Required")
    If ans = vbYes Then
        WshShell.CurrentDirectory = RootDir
        WshShell.Run "cmd /c """ & StartBat & """", 1, False
    End If
    WScript.Quit rc
End If

' Run gnirehtet autorun silently (window style 0 = hidden)
WshShell.CurrentDirectory = RootDir
WshShell.Run "cmd /c """ & RunBg & """", 0, False
