Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
sh.Run "cmd /c powershell -NoProfile -ExecutionPolicy Bypass -File """ & dir & "\dashboard.ps1""", 0, False
