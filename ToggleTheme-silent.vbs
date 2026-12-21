' ToggleTheme-silent.vbs
' Silent launcher: prefers ToggleTheme.exe, falls back to ToggleTheme.ps1.
' No console window at all. Safe to pin to taskbar / Start.

Option Explicit
Dim shell, fso, base, exePath, ps1Path, cmd

Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
base = fso.GetParentFolderName(WScript.ScriptFullName)
exePath = base & "\ToggleTheme.exe"
ps1Path = base & "\ToggleTheme.ps1"

If fso.FileExists(exePath) Then
    shell.Run """" & exePath & """", 0, False
ElseIf fso.FileExists(ps1Path) Then
    cmd = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1Path & """"
    shell.Run cmd, 0, False
Else
    MsgBox "ToggleTheme.exe / ToggleTheme.ps1 not found next to this file.", 48, "Theme Toggle"
End If
