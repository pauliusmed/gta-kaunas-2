@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Attach-LT.ps1" %*
pause
