@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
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

reg query HKCU\Environment /v LT_HOOK_DELAY_MS >nul 2>&1
if errorlevel 1 (
    setx LT_HOOK_DELAY_MS 12000 >nul
    echo   Nustatytas LT_HOOK_DELAY_MS=12000 Vodka paleidimui.
)

set "FOUND="
set "VODKA_DIR=%LOCALAPPDATA%\AmericasLauncher\sources\vodka\target\release"
if exist "%VODKA_DIR%\vodka.exe" (
    call :install_home "%VODKA_DIR%" "Vodka"
    set "FOUND=1"
    fc /b "%PKG%\packs\lt_ui.bin" "%VODKA_DIR%\lt_ui.bin" >nul 2>&1
    if errorlevel 1 (
        copy /Y "%PKG%\packs\lt_ui.bin" "%VODKA_DIR%\lt_ui.bin" >nul
        echo   [Vodka] Atnaujintas lt_ui.bin prie exe
    )
)
rem Custom Runner / BluTiger drop-in namai (pvz. vodka-legacy, BluTiger RDNA1):
for /d %%D in ("%LOCALAPPDATA%\AmericasLauncher\sources\*") do (
    if exist "%%D\target\release\vodka.exe" if /i not "%%D"=="%LOCALAPPDATA%\AmericasLauncher\sources\vodka" (
        call :install_home "%%D\target\release" "Vodka custom"
        fc /b "%PKG%\packs\lt_ui.bin" "%%D\target\release\lt_ui.bin" >nul 2>&1
        if errorlevel 1 (
            copy /Y "%PKG%\packs\lt_ui.bin" "%%D\target\release\lt_ui.bin" >nul
            echo   [Vodka custom] Atnaujintas lt_ui.bin prie exe
        )
        set "FOUND=1"
    )
)
if exist "%LOCALAPPDATA%\AmericasLauncher\releases\custom\vodka.exe" (
    call :install_home "%LOCALAPPDATA%\AmericasLauncher\releases\custom" "Vodka custom"
    fc /b "%PKG%\packs\lt_ui.bin" "%LOCALAPPDATA%\AmericasLauncher\releases\custom\lt_ui.bin" >nul 2>&1
    if errorlevel 1 (
        copy /Y "%PKG%\packs\lt_ui.bin" "%LOCALAPPDATA%\AmericasLauncher\releases\custom\lt_ui.bin" >nul
        echo   [Vodka custom] Atnaujintas lt_ui.bin prie exe
    )
    set "FOUND=1"
)
set "LARP=%LOCALAPPDATA%\CNF-Larp-Community"
if exist "%LARP%\bin\larp.exe" (
    call :install_home "%LARP%" "CNF LARP"
    set "FOUND=1"
)
if not defined FOUND (
    set "LARP=%LOCALAPPDATA%\CNF-Larp"
    if exist "%LARP%\bin\larp.exe" (
        call :install_home "%LARP%" "CNF LARP"
        set "FOUND=1"
    )
)
if not defined FOUND (
    echo   Nerastas nei CNF LARP, nei Vodka aplankas.
    set /p "LARP=Įveskite LARP arba Vodka aplanko kelią: "
    if exist "%LARP%\vodka.exe" (
        call :install_home "%LARP%" "Vodka"
        fc /b "%PKG%\packs\lt_ui.bin" "%LARP%\lt_ui.bin" >nul 2>&1
        if errorlevel 1 (
            copy /Y "%PKG%\packs\lt_ui.bin" "%LARP%\lt_ui.bin" >nul
            echo   [Vodka] Atnaujintas lt_ui.bin prie exe
        )
        set "FOUND=1"
    )
    if not defined FOUND if exist "%LARP%\bin\larp.exe" (
        call :install_home "%LARP%" "CNF LARP"
        set "FOUND=1"
    )
)
if not defined FOUND (
    echo   KLAIDA: nerastas LARP/Vodka aplankas.
    pause
    exit /b 1
)

echo   Vertimas paruoštas.
echo.
echo   Įdiegta. Dabar paleiskite žaidimą per savo launcherį.
if exist "%PKG%UPDATE_PENDING.txt" (
    del "%PKG%UPDATE_PENDING.txt"
    echo   Modas buvo atnaujintas siame paleidime. Paleiskite GTA KAUNAS 2.cmd dar karta.
)
echo.
pause
exit /b 0

:install_home
set "HOME_DIR=%~1"
set "HOME_LABEL=%~2"
title GTA KAUNAS 2 - VYKSTA, prasome palaukti...
set "GK_TMP=%HOME_DIR%\packs\lt_ui.bin.tmp"
set "GK_DONE=%TEMP%\gk-done-%RANDOM%.txt"
> "%TEMP%\gk-copybg.cmd" echo @echo off
>> "%TEMP%\gk-copybg.cmd" echo copy /Y "%PKG%\packs\lt_ui.bin" "!GK_TMP!" ^>nul 2^>^&1
>> "%TEMP%\gk-copybg.cmd" echo if errorlevel 1 (echo fail^>"!GK_DONE!") else (echo done^>"!GK_DONE!")
if not exist "%HOME_DIR%\mods" mkdir "%HOME_DIR%\mods"
if not exist "%HOME_DIR%\packs" mkdir "%HOME_DIR%\packs"
echo   %HOME_LABEL%: %HOME_DIR%
echo   Tikrinu esama lt_hook.dll...
fc /b "%PKG%\mods\lt_hook.dll" "%HOME_DIR%\mods\lt_hook.dll" >nul 2>&1
if errorlevel 1 (
    echo   [%HOME_LABEL%] Kopijuoju lt_hook.dll...
    if exist "%HOME_DIR%\mods\lt_hook.dll" copy /Y "%HOME_DIR%\mods\lt_hook.dll" "%HOME_DIR%\mods\lt_hook.dll.bak" >nul
    copy /Y "%PKG%\mods\lt_hook.dll" "%HOME_DIR%\mods\lt_hook.dll" >nul
    echo   [%HOME_LABEL%] Atnaujintas lt_hook.dll
)
echo   Tikrinu esama lt_ui.bin...
fc /b "%PKG%\packs\lt_ui.bin" "%HOME_DIR%\packs\lt_ui.bin" >nul 2>&1
if errorlevel 1 (
    echo.
    echo   *** VYKSTA: [%HOME_LABEL%] kopijuoju lt_ui.bin ***
    echo   *** Prasome palaukti ir NEUZDArykite lango - taskai reiskia, kad dirbama ***
    echo   ^(antivirusas kartais ilgai tikrina 28 MB faila^)
    if exist "!GK_TMP!" del "!GK_TMP!" >nul 2>&1
    if exist "!GK_DONE!" del "!GK_DONE!" >nul 2>&1
    start /b cmd /c "%TEMP%\gk-copybg.cmd"
    for /l %%i in (1,1,600) do (
        if not exist "!GK_DONE!" (
            echo | set /p =.
            ping -n 1 -w 100 127.0.0.1 >nul
        )
    )
    echo.
    set "GK_RES="
    if exist "!GK_DONE!" set /p GK_RES=<"!GK_DONE!"
    if "!GK_RES!"=="done" (
        fc /b "%PKG%\packs\lt_ui.bin" "!GK_TMP!" >nul 2>&1
        if errorlevel 1 (
            echo   KLAIDA: nukopijuotas failas nesutampa - paleiskite is naujo.
            del "!GK_TMP!" >nul 2>&1
        ) else (
            move /Y "!GK_TMP!" "%HOME_DIR%\packs\lt_ui.bin" >nul 2>&1
            fc /b "%PKG%\packs\lt_ui.bin" "%HOME_DIR%\packs\lt_ui.bin" >nul 2>&1
            if errorlevel 1 (
                echo   KLAIDA: nepavyko uzbaigti kopijavimo - paleiskite is naujo.
            ) else (
                echo   [%HOME_LABEL%] Atnaujintas lt_ui.bin
            )
        )
    ) else (
        echo   KLAIDA: kopijavimas nepavyko arba per ilgai trunka - paleiskite is naujo.
        del "!GK_TMP!" >nul 2>&1
    )
    if exist "!GK_DONE!" del "!GK_DONE!" >nul 2>&1
)
echo   [OK] Baigta: %HOME_LABEL%
title GTA KAUNAS 2
exit /b 0
