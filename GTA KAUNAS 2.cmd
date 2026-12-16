@echo off
chcp 65001 >nul
setlocal
title GTA KAUNAS 2

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Atnaujinti.ps1"
set "GK_EXIT=%ERRORLEVEL%"

echo.
echo   Spauskite bet kuri klavisa, kad uzdarytumete langa...
pause >nul
exit /b %GK_EXIT%
