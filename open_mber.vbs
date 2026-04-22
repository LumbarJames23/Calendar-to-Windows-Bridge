' open_mber.vbs
' Replace YOUR_SCRIPT_PATH with the full path to open_mber.ps1
' Examples:
'   Local:    C:\MBER\open_mber.ps1
'   OneDrive: C:\Users\YOUR_USERNAME\OneDrive\MBER\open_mber.ps1
'   Network:  \\YOUR_SERVER_NAME\MBER\open_mber.ps1

Set objShell = CreateObject("WScript.Shell")

WScript.Sleep 10

objShell.AppActivate "Google Chrome"
WScript.Sleep 50
objShell.SendKeys "^w"

WScript.Sleep 50

objShell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""YOUR_SCRIPT_PATH\open_mber.ps1"" """ & WScript.Arguments(0) & """", 0, False

Set objShell = Nothing
