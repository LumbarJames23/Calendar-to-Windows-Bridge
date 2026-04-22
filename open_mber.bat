@echo off
REM Replace YOUR_SCRIPT_PATH with the full path to open_mber.ps1
REM Examples:
REM   Local:    C:\MBER\open_mber.ps1
REM   OneDrive: C:\Users\YOUR_USERNAME\OneDrive\MBER\open_mber.ps1
REM   Network:  \\YOUR_SERVER_NAME\MBER\open_mber.ps1

powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "YOUR_SCRIPT_PATH\open_mber.ps1" "%~1"
