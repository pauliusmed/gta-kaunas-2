@echo off
setlocal EnableExtensions
set "MOD=%~dp0"
set "PACK=%MOD%packs\lt_ui.bin"
set "HOOK=%MOD%mods\lt_hook.dll"

if not exist "%PACK%" (
  echo Missing pack: "%PACK%"
  pause
  exit /b 1
)
if not exist "%HOOK%" (
  echo Missing hook: "%HOOK%"
  pause
  exit /b 1
)

set "LARP=%LOCALAPPDATA%\CNF-Larp-Community"
if not exist "%LARP%\bin\larp.exe" set "LARP=%LOCALAPPDATA%\CNF-Larp"

if not exist "%LARP%\bin\larp.exe" (
  echo LARP was not found in the default locations.
  set /p "LARP=Path to your LARP folder: "
)

if not exist "%LARP%\bin\larp.exe" (
  echo No larp.exe in "%LARP%\bin".
  pause
  exit /b 1
)
if not exist "%LARP%\series-x.cmd" (
  echo No series-x.cmd in "%LARP%".
  pause
  exit /b 1
)

if not exist "%LARP%\mods" mkdir "%LARP%\mods"
if not exist "%MOD%logs" mkdir "%MOD%logs"

if exist "%LARP%\mods\lt_hook.dll" (
  copy /y "%LARP%\mods\lt_hook.dll" "%LARP%\mods\lt_hook.dll.backup-last" >nul
)

copy /y "%HOOK%" "%LARP%\mods\lt_hook.dll" >nul
if errorlevel 1 (
  echo Could not copy lt_hook.dll into "%LARP%\mods".
  pause
  exit /b 1
)

set "LT_HOOK_DELAY_MS=12000"
set "VICTORY_ARABIC_PACK=%PACK%"
set "DARNER_HOME=%MOD%"
set "VICTORY_ARABIC_REPORT=%MOD%logs\arabic_report.json"
set "LARP_NO_MODS="

echo LARP: %LARP%
echo Pack: %PACK%
echo Logs: %MOD%logs
echo Starting series-x.cmd...
call "%LARP%\series-x.cmd"
