@echo off
chcp 65001 >nul
setlocal
title GTA KAUNAS 2

for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
color 0B
echo.
echo %ESC%[96m   ╔════════════════════════════════════════╗%ESC%[0m
echo %ESC%[1;95m   ║      ◆ G T A   K A U N A S   2 ◆       ║%ESC%[0m
echo %ESC%[96m   ║          LIETUVIŠKAS VERTIMAS          ║%ESC%[0m
echo %ESC%[96m   ║         ◆ ─────── ◆ ─────── ◆          ║%ESC%[0m
echo %ESC%[96m   ╚════════════════════════════════════════╝%ESC%[0m
echo %ESC%[1;95m       ████            ████  ████████████%ESC%[0m
echo %ESC%[1;95m       ████            ████      ████%ESC%[0m
echo %ESC%[1;95m       ████            ████      ████%ESC%[0m
echo %ESC%[1;95m           ████    ████          ████%ESC%[0m
echo %ESC%[1;95m               ████          ████████████%ESC%[0m
color
echo %ESC%[0m
echo.

set "PKG=%~dp0"
set "LARP=%LOCALAPPDATA%\CNF-Larp-Community"
if not exist "%LARP%\bin\larp.exe" set "LARP=%LOCALAPPDATA%\CNF-Larp"
if not exist "%LARP%\bin\larp.exe" (
    echo   Nerastas LARP aplankas.
    set /p "LARP=Įveskite LARP aplanko kelią: "
)
if not exist "%LARP%\bin\larp.exe" (
    echo   KLAIDA: nerastas "%LARP%\bin\larp.exe".
    pause
    exit /b 1
)

if not exist "%PKG%\mods\lt_hook.dll" (
    echo   KLAIDA: trūksta "%PKG%\mods\lt_hook.dll".
    pause
    exit /b 1
)
if not exist "%PKG%\packs\lt_ui.bin" (
    echo   KLAIDA: trūksta "%PKG%\packs\lt_ui.bin".
    pause
    exit /b 1
)

if exist "%PKG%Atnaujinti.ps1" (
    echo   Tikrinu, ar yra naujesnis vertimas...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%PKG%Atnaujinti.ps1"
    echo.
)

if not exist "%LARP%\mods" mkdir "%LARP%\mods"
if not exist "%LARP%\packs" mkdir "%LARP%\packs"

echo   LARP: %LARP%
echo   Tikrinu vertimo failus...

fc /b "%PKG%\mods\lt_hook.dll" "%LARP%\mods\lt_hook.dll" >nul 2>&1
if errorlevel 1 (
    if exist "%LARP%\mods\lt_hook.dll" copy /Y "%LARP%\mods\lt_hook.dll" "%LARP%\mods\lt_hook.dll.bak" >nul
    copy /Y "%PKG%\mods\lt_hook.dll" "%LARP%\mods\lt_hook.dll" >nul
    echo   Atnaujintas lt_hook.dll
)

fc /b "%PKG%\packs\lt_ui.bin" "%LARP%\packs\lt_ui.bin" >nul 2>&1
if errorlevel 1 (
    if exist "%LARP%\packs\lt_ui.bin" copy /Y "%LARP%\packs\lt_ui.bin" "%LARP%\packs\lt_ui.bin.bak" >nul
    copy /Y "%PKG%\packs\lt_ui.bin" "%LARP%\packs\lt_ui.bin" >nul
    echo   Atnaujintas lt_ui.bin
)

echo   Vertimas paruoštas.
echo.

echo   Įdiegta. Dabar paleiskite žaidimą per savo LARP launcherį.
echo.
pause
exit /b 0
