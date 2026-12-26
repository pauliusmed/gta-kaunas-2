@echo off
chcp 65001 >nul
setlocal
title GTA KAUNAS 2
set "GK_SELF=%~f0"
set "GK_PKG=%~dp0"
if defined GK_PACKAGE_DIR set "GK_PKG=%GK_PACKAGE_DIR%"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$m=[Environment]::NewLine+'#GK-PS-START'; $t=[IO.File]::ReadAllText($env:GK_SELF); $i=$t.IndexOf($m); if($i -lt 0){exit 9}; $s=$t.Substring($i+$m.Length).TrimStart([char]13,[char]10); $f=Join-Path $env:TEMP ('gta-kaunas-'+[Guid]::NewGuid().ToString('N')+'.ps1'); [IO.File]::WriteAllText($f,$s,(New-Object Text.UTF8Encoding($true))); $pkg=($env:GK_PKG).TrimEnd([char]92); & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $f -PackageDir $pkg; $c=$LASTEXITCODE; if($c -eq 0){Remove-Item $f -Force -ErrorAction SilentlyContinue}else{Write-Host ('  [KLAIDA] Diagnostinis failas paliktas: '+$f)}; exit $c"
set "GK_EXIT=%ERRORLEVEL%"
if not "%GK_CHILD%"=="1" (
echo.
echo   Spauskite bet kuri klavisa, kad uzdarytumete langa...
pause >nul
)
exit /b %GK_EXIT%
#GK-PS-START
#requires -Version 5.1
# GTA KAUNAS 2 - atnaujinimas ir diegimas (vienas failas, vienas langas).
# Šį PowerShell bloką paleidžia paties GTA KAUNAS 2.cmd bootstrap'as (žr. failo pradžią).
# Srautas: patikrinti GitHub leidimą -> (jei reikia) atsisiųsti + SHA-256 + išpakuoti + pakeisti
# paketo failus, naująjį .cmd įdiegti uždarius langą -> tame pačiame lange įdiegti vertimą.
# Iseigos kodai: 0 = sekme; 1 = klaida.

param(
    [string]$PackageDir
)

$script:pkg = $null
$script:isChild = ($env:GK_CHILD -eq '1')

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Initialize-Console {
    try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
    try { $OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
}

function Write-Banner {
    Write-Host ""
    Write-Host "   ╔════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "   ║      ◆ G T A   K A U N A S   2 ◆       ║" -ForegroundColor Magenta
    Write-Host "   ║          LIETUVIŠKAS VERTIMAS          ║" -ForegroundColor Cyan
    Write-Host "   ║         ◆ ─────── ◆ ─────── ◆          ║" -ForegroundColor Cyan
    Write-Host "   ╚════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host "       ████            ████  ████████████" -ForegroundColor Magenta
    Write-Host "       ████            ████      ████" -ForegroundColor Magenta
    Write-Host "       ████            ████      ████" -ForegroundColor Magenta
    Write-Host "           ████    ████          ████" -ForegroundColor Magenta
    Write-Host "               ████          ████████████" -ForegroundColor Magenta
    Write-Host ""
}

function Write-Ok([string]$Text) { Write-Host "  [OK] $Text" -ForegroundColor Green }
function Write-Warn([string]$Text) { Write-Host "  [!] $Text" -ForegroundColor Yellow }
function Write-Err([string]$Text) { Write-Host "  [KLAIDA] $Text" -ForegroundColor Red }

function Set-Title([string]$Text) {
    try { $Host.UI.RawUI.WindowTitle = $Text } catch { }
}

function Save-UrlToFile {
    param([string]$Url, [string]$Destination, [string]$Label)
    $req = [System.Net.WebRequest]::Create([Uri]$Url)
    $req.UserAgent = 'GTA-Kaunas-Installer'
    $req.Timeout = 30000
    $req.ReadWriteTimeout = 120000
    $resp = $null; $stream = $null; $out = $null
    try {
        $resp = $req.GetResponse()
        $total = $resp.ContentLength
        $stream = $resp.GetResponseStream()
        $out = [System.IO.File]::Open($Destination, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        $buf = New-Object byte[] 131072
        $done = 0; $nextMark = 10; $nextMb = 2
        while (($read = $stream.Read($buf, 0, $buf.Length)) -gt 0) {
            $out.Write($buf, 0, $read)
            $done += $read
            if ($total -gt 0) {
                $pct = [int](($done * 100) / $total)
                if ($pct -ge $nextMark) {
                    Write-Host ("    {0}: {1}% ({2:N1} / {3:N1} MB)" -f $Label, $pct, ($done / 1MB), ($total / 1MB))
                    $nextMark = ([int]($pct / 10) + 1) * 10
                }
            } elseif (($done / 1MB) -ge $nextMb) {
                Write-Host ("    {0}: {1:N1} MB" -f $Label, ($done / 1MB))
                $nextMb = [int][Math]::Floor($done / 1MB) + 2
            }
        }
        if ($total -gt 0 -and $done -ne $total) { throw "Atsisiuntimas nutrūko ($done iš $total baitų)." }
        if ($total -le 0) { Write-Host ("    {0}: {1:N1} MB" -f $Label, ($done / 1MB)) }
    } finally {
        if ($out) { $out.Dispose() }
        if ($stream) { $stream.Dispose() }
        if ($resp) { $resp.Close() }
    }
}

function Copy-FileWithProgress {
    param([string]$Source, [string]$Destination, [string]$Label)
    $size = (Get-Item -LiteralPath $Source).Length
    $tmp = $Destination + '.gk-tmp'
    $showProgress = ($size -ge 1048576)
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
    $in = $null; $out = $null
    try {
        $in = [System.IO.File]::Open($Source, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
        $out = [System.IO.File]::Open($tmp, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        $buf = New-Object byte[] 131072
        $done = 0; $nextMark = 10
        while (($read = $in.Read($buf, 0, $buf.Length)) -gt 0) {
            $out.Write($buf, 0, $read)
            $done += $read
            if ($showProgress) {
                $pct = [int](($done * 100) / $size)
                if ($pct -ge $nextMark) {
                    Write-Host ("    {0}: {1}%" -f $Label, $pct)
                    $nextMark = ([int]($pct / 10) + 1) * 10
                }
            }
        }
    } finally {
        if ($out) { $out.Dispose() }
        if ($in) { $in.Dispose() }
    }
    if ((Get-Item -LiteralPath $tmp).Length -ne $size) {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        throw "Failo kopija nebaigta ($Label)."
    }
    Move-Item -LiteralPath $tmp -Destination $Destination -Force
}


$script:homes = New-Object System.Collections.Generic.List[object]
$script:homeKeys = @{}
$script:updatedCount = 0
$script:failed = New-Object System.Collections.Generic.List[string]

function Get-FileSha256([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    try {
        return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToUpperInvariant()
    } catch {
        throw "Nepavyko perskaityti failo $Path - galbūt jis užimtas (uždarykite žaidimą). $($_.Exception.Message)"
    }
}

function Copy-FileVerified {
    param([string]$Source, [string]$Destination, [string]$Label, [string]$ExpectedSha256)
    $size = (Get-Item -LiteralPath $Source).Length
    $showProgress = ($size -ge 1048576)
    $tmp = $Destination + '.tmp'
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
    $in = $null; $out = $null
    try {
        $in = [System.IO.File]::Open($Source, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
        $out = [System.IO.File]::Open($tmp, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        $buf = New-Object byte[] 131072
        $done = 0; $nextMark = 10
        while (($read = $in.Read($buf, 0, $buf.Length)) -gt 0) {
            $out.Write($buf, 0, $read)
            $done += $read
            if ($showProgress) {
                $pct = [int](($done * 100) / $size)
                if ($pct -ge $nextMark) {
                    Write-Host ("    {0}: {1}%" -f $Label, $pct)
                    $nextMark = ([int]($pct / 10) + 1) * 10
                }
            }
        }
    } finally {
        if ($out) { $out.Dispose() }
        if ($in) { $in.Dispose() }
    }
    if ((Get-FileSha256 $tmp) -ne $ExpectedSha256) {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        throw "Kopija nesutampa su šaltiniu ($Label)."
    }
    try {
        Move-Item -LiteralPath $tmp -Destination $Destination -Force
    } catch {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        throw "Nepavyko pakeisti $Destination. Galbūt žaidimas paleistas ir failas užimtas. $($_.Exception.Message)"
    }
    if ((Get-FileSha256 $Destination) -ne $ExpectedSha256) {
        throw "Įdiegtas failas nepraėjo SHA-256 patikros ($Label)."
    }
}

$script:homes = New-Object System.Collections.Generic.List[object]
$script:homeKeys = @{}
$script:updatedCount = 0
$script:failed = New-Object System.Collections.Generic.List[string]

function Add-Home {
    param([string]$Path, [string]$Label, [bool]$Vodka)
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return }
    $full = ([System.IO.Path]::GetFullPath($Path)).TrimEnd('\')
    $key = $full.ToLowerInvariant()
    if ($script:homeKeys.ContainsKey($key)) { return }
    $script:homeKeys[$key] = $true
    $script:homes.Add([pscustomobject]@{ Path = $full; Label = $Label; Vodka = $Vodka })
}

function Find-Homes {
    $localApp = $env:LOCALAPPDATA
    $vodkaMain = Join-Path $localApp 'AmericasLauncher\sources\vodka\target\release'
    if (Test-Path -LiteralPath (Join-Path $vodkaMain 'vodka.exe') -PathType Leaf) {
        Add-Home -Path $vodkaMain -Label 'Vodka' -Vodka $true
    }
    if (Test-Path -LiteralPath (Join-Path $vodkaMain 'vodka-continued.exe') -PathType Leaf) {
        Add-Home -Path $vodkaMain -Label 'Vodka Continued' -Vodka $true
    }
    $sourcesDir = Join-Path $localApp 'AmericasLauncher\sources'
    if (Test-Path -LiteralPath $sourcesDir -PathType Container) {
        foreach ($dir in @(Get-ChildItem -LiteralPath $sourcesDir -Directory)) {
            if ($dir.Name -ieq 'vodka') { continue }
            $cand = Join-Path $dir.FullName 'target\release'
            if (Test-Path -LiteralPath (Join-Path $cand 'vodka-continued.exe') -PathType Leaf) {
                Add-Home -Path $cand -Label 'Vodka Continued custom' -Vodka $true
            } elseif (Test-Path -LiteralPath (Join-Path $cand 'vodka.exe') -PathType Leaf) {
                Add-Home -Path $cand -Label 'Vodka custom' -Vodka $true
            }
        }
    }
    $customDir = Join-Path $localApp 'AmericasLauncher\releases\custom'
    if (Test-Path -LiteralPath (Join-Path $customDir 'vodka-continued.exe') -PathType Leaf) {
        Add-Home -Path $customDir -Label 'Vodka Continued custom' -Vodka $true
    } elseif (Test-Path -LiteralPath (Join-Path $customDir 'vodka.exe') -PathType Leaf) {
        Add-Home -Path $customDir -Label 'Vodka custom' -Vodka $true
    }
    $vodkaLocal = Join-Path $localApp 'vodka'
    if (Test-Path -LiteralPath (Join-Path $vodkaLocal 'vodka.exe') -PathType Leaf) {
        Add-Home -Path $vodkaLocal -Label 'Vodka naujas' -Vodka $true
    }
    $vodkaContLocal = Join-Path $localApp 'vodka-continued'
    if (Test-Path -LiteralPath (Join-Path $vodkaContLocal 'vodka-continued.exe') -PathType Leaf) {
        Add-Home -Path $vodkaContLocal -Label 'Vodka Continued' -Vodka $true
    }
    $lmbLocal = Join-Path $localApp 'larp-more-better'
    if (Test-Path -LiteralPath (Join-Path $lmbLocal 'bin\larp.exe') -PathType Leaf) {
        Add-Home -Path $lmbLocal -Label 'Larp More Better' -Vodka $false
        $larpShared = Join-Path $localApp 'larp'
        Add-Home -Path $larpShared -Label 'Larp More Better (bendri modai)' -Vodka $false
    }
    $cnfCommunity = Join-Path $localApp 'CNF-Larp-Community'
    if (Test-Path -LiteralPath (Join-Path $cnfCommunity 'bin\larp.exe') -PathType Leaf) {
        Add-Home -Path $cnfCommunity -Label 'CNF LARP' -Vodka $false
    }
    if ($script:homes.Count -eq 0) {
        $cnfLegacy = Join-Path $localApp 'CNF-Larp'
        if (Test-Path -LiteralPath (Join-Path $cnfLegacy 'bin\larp.exe') -PathType Leaf) {
            Add-Home -Path $cnfLegacy -Label 'CNF LARP' -Vodka $false
        }
    }
}

function Prompt-Home {
    Write-Warn "Nerastas nei CNF LARP, nei Vodka / Vodka Continued, nei Larp More Better aplankas."
    $answer = Read-Host "  Įveskite LARP, Vodka, Vodka Continued arba Larp More Better aplanko kelią (jei nežinote - palikite tuščią ir spauskite Enter)"
    if ([string]::IsNullOrWhiteSpace($answer)) { return }
    $p = $answer.Trim().Trim('"').Trim("'")
    if (Test-Path -LiteralPath (Join-Path $p 'vodka-continued.exe') -PathType Leaf) {
        Add-Home -Path $p -Label 'Vodka Continued' -Vodka $true
    } elseif (Test-Path -LiteralPath (Join-Path $p 'vodka.exe') -PathType Leaf) {
        Add-Home -Path $p -Label 'Vodka' -Vodka $true
    } elseif (Test-Path -LiteralPath (Join-Path $p 'bin\larp.exe') -PathType Leaf) {
        if (Test-Path -LiteralPath (Join-Path $p 'larp-launcher.exe') -PathType Leaf) {
            Add-Home -Path $p -Label 'Larp More Better' -Vodka $false
            Add-Home -Path (Join-Path $env:LOCALAPPDATA 'larp') -Label 'Larp More Better (bendri modai)' -Vodka $false
        } else {
            Add-Home -Path $p -Label 'CNF LARP' -Vodka $false
        }
    } else {
        Write-Warn "Nurodytame aplanke nerastas nei vodka.exe, nei vodka-continued.exe, nei bin\larp.exe."
    }
}

function Install-Home {
    param($Target, [string]$HookPath, [string]$PackPath, [string]$HookSha, [string]$PackSha)
    Write-Host ""
    Write-Host ("  [{0}] {1}" -f $Target.Label, $Target.Path) -ForegroundColor Cyan
    $modsDir = Join-Path $Target.Path 'mods'
    $packsDir = Join-Path $Target.Path 'packs'
    $packMb = [Math]::Round((Get-Item -LiteralPath $PackPath).Length / 1MB, 1)
    if (-not (Test-Path -LiteralPath $modsDir -PathType Container)) { New-Item -ItemType Directory -Path $modsDir -Force | Out-Null }
    if (-not (Test-Path -LiteralPath $packsDir -PathType Container)) { New-Item -ItemType Directory -Path $packsDir -Force | Out-Null }

    $hookDest = Join-Path $modsDir 'lt_hook.dll'
    if ((Get-FileSha256 $hookDest) -eq $HookSha) {
        Write-Host "    lt_hook.dll - jau naujausias" -ForegroundColor DarkGray
    } else {
        Write-Host "    Kopijuoju lt_hook.dll..."
        if (Test-Path -LiteralPath $hookDest -PathType Leaf) {
            Copy-Item -LiteralPath $hookDest -Destination ($hookDest + '.bak') -Force
        }
        Copy-FileVerified -Source $HookPath -Destination $hookDest -Label 'lt_hook.dll' -ExpectedSha256 $HookSha
        Write-Host "      [OK] lt_hook.dll įdiegtas" -ForegroundColor Green
        $script:updatedCount++
    }

    $packDest = Join-Path $packsDir 'lt_ui.bin'
    if ((Get-FileSha256 $packDest) -eq $PackSha) {
        Write-Host "    packs\lt_ui.bin - jau naujausias" -ForegroundColor DarkGray
    } else {
        Write-Host "    Kopijuoju packs\lt_ui.bin ($packMb MB; rodomas procentas)..."
        Copy-FileVerified -Source $PackPath -Destination $packDest -Label 'packs\lt_ui.bin' -ExpectedSha256 $PackSha
        Write-Host "      [OK] packs\lt_ui.bin įdiegtas" -ForegroundColor Green
        $script:updatedCount++
    }

    if ($Target.Vodka) {
        $exePack = Join-Path $Target.Path 'lt_ui.bin'
        if ((Get-FileSha256 $exePack) -eq $PackSha) {
            Write-Host "    lt_ui.bin šalia exe - jau naujausias" -ForegroundColor DarkGray
        } else {
            Write-Host "    Kopijuoju lt_ui.bin šalia exe ($packMb MB; rodomas procentas)..."
            Copy-FileVerified -Source $PackPath -Destination $exePack -Label 'lt_ui.bin šalia exe' -ExpectedSha256 $PackSha
            Write-Host "      [OK] lt_ui.bin šalia exe įdiegtas" -ForegroundColor Green
            $script:updatedCount++
        }
    }
    Write-Host "    [OK] $($Target.Label) baigtas" -ForegroundColor Green
}


function Invoke-Install {
    $hookPath = Join-Path $script:pkg 'mods\lt_hook.dll'
    $packPath = Join-Path $script:pkg 'packs\lt_ui.bin'
    if (-not (Test-Path -LiteralPath $hookPath -PathType Leaf)) { throw "Trūksta mods\lt_hook.dll. Išpakuokite paketą iš naujo." }
    if (-not (Test-Path -LiteralPath $packPath -PathType Leaf)) { throw "Trūksta packs\lt_ui.bin. Išpakuokite paketą iš naujo." }
    $hookSha = Get-FileSha256 $hookPath
    $packSha = Get-FileSha256 $packPath

    Find-Homes
    if ($script:homes.Count -eq 0) { Prompt-Home }
    if ($script:homes.Count -eq 0) {
        Write-Err "Nerastas nei LARP (CNF), nei Vodka / Vodka Continued, nei Larp More Better aplankas."
        Write-Host "  Įsitikinkite, kad žaidimą paleidžiate per LARP, Vodka (Vodka Continued) arba Larp More Better, ir paleiskite GTA KAUNAS 2.cmd dar kartą." -ForegroundColor Yellow
        return 1
    }

    Write-Host "  Diegiu vertimą į rastus namus..." -ForegroundColor White
    foreach ($h in $script:homes) {
        try {
            Install-Home -Target $h -HookPath $hookPath -PackPath $packPath -HookSha $hookSha -PackSha $packSha
        } catch {
            $msg = "$($h.Label) ($($h.Path)): $($_.Exception.Message)"
            $script:failed.Add($msg)
            Write-Err $msg
        }
    }

    Write-Host ""
    Write-Host "  ═══════════════════════════════════════════════" -ForegroundColor Cyan
    if ($script:failed.Count -gt 0) {
        Write-Host "   BAIGTA SU KLAIDOMIS" -ForegroundColor Red
        Write-Host "   Nepavyko įdiegti į $($script:failed.Count) namą(-us)." -ForegroundColor Red
        Write-Host "   Jei žaidimas paleistas - jį uždarykite ir paleiskite GTA KAUNAS 2.cmd dar kartą." -ForegroundColor Yellow
        return 1
    }
    Write-Host "   VISKAS BAIGTA" -ForegroundColor Green
    if ($script:updatedCount -eq 0) {
        Write-Host "   Vertimas jau buvo naujausias visuose rastuose namuose ($($script:homes.Count))." -ForegroundColor White
    } else {
        Write-Host "   Vertimas įdiegtas. Atnaujinta failų kopijų: $($script:updatedCount)." -ForegroundColor White
    }
    Write-Host "   Dabar paleiskite žaidimą per savo LARP/Vodka paleidiklį." -ForegroundColor White
    Write-Host "   Šį langą galima uždaryti." -ForegroundColor Green
    return 0
}


function Invoke-StagedCmd {
    param([string]$StagedCmd)
    $hadChild = Test-Path Env:GK_CHILD
    $hadPkg = Test-Path Env:GK_PACKAGE_DIR
    $oldChild = if ($hadChild) { $env:GK_CHILD } else { $null }
    $oldPkg = if ($hadPkg) { $env:GK_PACKAGE_DIR } else { $null }
    $env:GK_CHILD = '1'
    $env:GK_PACKAGE_DIR = $script:pkg
    try {
        # Start-Process: vaiko stdout lieka konsolėje (nepatenka į funkcijos pipeline),
        # grąžinamas tik tikras exit kodas.
        $proc = Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', "`"$StagedCmd`"" -Wait -NoNewWindow -PassThru
        return $proc.ExitCode
    } finally {
        if ($hadChild) { $env:GK_CHILD = $oldChild } else { Remove-Item Env:GK_CHILD -ErrorAction SilentlyContinue }
        if ($hadPkg) { $env:GK_PACKAGE_DIR = $oldPkg } else { Remove-Item Env:GK_PACKAGE_DIR -ErrorAction SilentlyContinue }
    }
}

function Schedule-CmdSwap {
    param([string]$NewCmdPath)
    $cmdPath = Join-Path $script:pkg 'GTA KAUNAS 2.cmd'
    $ids = New-Object System.Collections.Generic.List[string]
    $pp = $null; $gp = $null
    try { $pp = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId } catch { }
    if ($pp) {
        $ids.Add([string]$pp)
        try { $gp = (Get-CimInstance Win32_Process -Filter "ProcessId=$pp").ParentProcessId } catch { }
        if ($gp) {
            try {
                if ((Get-Process -Id $gp -ErrorAction Stop).ProcessName -ieq 'cmd') { $ids.Add([string]$gp) }
            } catch { }
        }
    }
    $newEsc = $NewCmdPath.Replace("'", "''")
    $cmdEsc = $cmdPath.Replace("'", "''")
    $idList = ($ids -join ',')
    $swap = "while (@($idList) | Where-Object { Get-Process -Id `$_ -ErrorAction SilentlyContinue }) { Start-Sleep -Milliseconds 300 }; Move-Item -LiteralPath '$newEsc' -Destination '$cmdEsc' -Force"
    Start-Process powershell.exe -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', $swap | Out-Null
    Write-Ok "Naujasis GTA KAUNAS 2.cmd bus įdiegtas uždarius šį langą (diegimas jau baigtas - paleisti iš naujo nereikia)."
}

function Invoke-FullUpdate {
    param($Release)
    $tag = [string]$Release.tag_name
    $latestVer = $tag.TrimStart('v')
    Write-Host "  Rastas naujas leidimas: $tag" -ForegroundColor White

    $zipAsset = $Release.assets | Where-Object { $_.name -like 'gta-kaunas-2-v*.zip' } | Select-Object -First 1
    if (-not $zipAsset) { throw "Leidime ($tag) nėra atnaujinimo ZIP failo." }
    if ($zipAsset.browser_download_url -notmatch '^https://github\.com/pauliusmed/gta-kaunas-2/releases/download/') {
        throw "Neregistruotas ZIP atsisiuntimo adresas - atnaujinimas sustabdytas."
    }
    $digest = ([string]$zipAsset.digest -replace '^sha256:', '').ToUpperInvariant()
    if (-not $digest) { throw "GitHub nepateikė ZIP SHA-256 - atnaujinimas sustabdytas." }

    $tmpRoot = Join-Path $env:TEMP ('gta-kaunas-update-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmpRoot -Force | Out-Null
    $newCmdPath = Join-Path $script:pkg 'GTA KAUNAS 2.cmd.gk-new'
    $isChild = ($env:GK_CHILD -eq '1')
    try {
        $zipTmp = Join-Path $tmpRoot 'update.zip'
        Write-Host ("  [1/3] Atsiunčiu atnaujinimą ({0:N1} MB)..." -f ($zipAsset.size / 1MB))
        Save-UrlToFile -Url $zipAsset.browser_download_url -Destination $zipTmp -Label 'ZIP'
        $got = (Get-FileHash -LiteralPath $zipTmp -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($got -ne $digest) { throw "ZIP SHA-256 nesutampa - atnaujinimas sustabdytas." }
        Write-Ok "ZIP atsisiųstas, SHA-256 sutampa."

        $stage = Join-Path $tmpRoot 'stage'
        Write-Host "  [2/3] Išpakuoju..."
        Expand-Archive -LiteralPath $zipTmp -DestinationPath $stage -Force

        Write-Host "  [3/3] Keičiu paketo failus..."
        $files = @(Get-ChildItem -LiteralPath $stage -Recurse -File)
        $copied = 0
        foreach ($f in $files) {
            $relPath = $f.FullName.Substring($stage.Length).TrimStart('\')
            if ($relPath -ieq 'GTA KAUNAS 2.cmd') { continue }
            $dest = Join-Path $script:pkg $relPath
            $destDir = [System.IO.Path]::GetDirectoryName($dest)
            if (-not (Test-Path -LiteralPath $destDir -PathType Container)) {
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
            }
            if ($f.Length -ge 1048576) {
                Write-Host ("    {0} ({1:N1} MB)..." -f $relPath, ($f.Length / 1MB))
                Copy-FileWithProgress -Source $f.FullName -Destination $dest -Label $relPath
            } else {
                Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
            }
            $copied++
        }
        Write-Ok "Paketo failai atnaujinti ($copied)."

        $stagedCmd = Join-Path $stage 'GTA KAUNAS 2.cmd'
        if (-not (Test-Path -LiteralPath $stagedCmd -PathType Leaf)) { throw "Atnaujintame pakete trūksta GTA KAUNAS 2.cmd." }
        Copy-Item -LiteralPath $stagedCmd -Destination $newCmdPath -Force
        if ((Get-FileHash -LiteralPath $newCmdPath -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $stagedCmd -Algorithm SHA256).Hash) {
            throw "Naujojo GTA KAUNAS 2.cmd kopija nesutampa."
        }

        if ($isChild) {
            Write-Host "  (vaikinis diegiklis - diegiu šioje sesijoje...)" -ForegroundColor DarkGray
            return (Invoke-Install)
        }

        Write-Host "  Diegiu vertimą naująja versija tame pačiame lange..." -ForegroundColor Cyan
        $code = Invoke-StagedCmd -StagedCmd $stagedCmd
        if ($null -eq $code) {
            Write-Warn "Nepavyko paleisti naujojo diegiklio atskirai - diegiu dabartine versija."
            $code = Invoke-Install
        }
        if ($code -eq 0) {
            Schedule-CmdSwap -NewCmdPath $newCmdPath
        } else {
            Remove-Item -LiteralPath $newCmdPath -Force -ErrorAction SilentlyContinue
        }
        return $code
    } finally {
        Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Invoke-QuickPackUpdate {
    param($Release, [string]$Tag)
    $PackFile = Join-Path $script:pkg 'packs\lt_ui.bin'
    $packAsset = $Release.assets | Where-Object { $_.name -eq 'lt_ui.bin' } | Select-Object -First 1
    if (-not $packAsset) { throw "Leidime ($Tag) nėra lt_ui.bin failo." }
    if ($packAsset.browser_download_url -notmatch '^https://github\.com/pauliusmed/gta-kaunas-2/releases/download/[^/\s]+/lt_ui\.bin$') {
        throw "Neregistruotas lt_ui.bin adresas - atnaujinimas sustabdytas."
    }
    $digest = ([string]$packAsset.digest -replace '^sha256:', '').ToUpperInvariant()
    if (-not $digest) { throw "GitHub nepateikė lt_ui.bin SHA-256." }
    $localHash = ''
    if (Test-Path -LiteralPath $PackFile -PathType Leaf) { $localHash = (Get-FileHash -LiteralPath $PackFile -Algorithm SHA256).Hash.ToUpperInvariant() }
    if ($localHash -eq $digest) {
        Write-Ok "Modas ir vertimas jau naujausi ($Tag)."
        return
    }

    Write-Host "  Randu atnaujintą vertimą ($Tag)..." -ForegroundColor White
    $tmp = Join-Path $env:TEMP ('lt_ui-' + $digest.Substring(0, 8) + '.bin')
    try {
        Save-UrlToFile -Url $packAsset.browser_download_url -Destination $tmp -Label 'lt_ui.bin'
        $got = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($got -ne $digest) { throw "Atsisiųsto lt_ui.bin SHA-256 nesutampa." }
        $packDir = [System.IO.Path]::GetDirectoryName($PackFile)
        if (-not (Test-Path -LiteralPath $packDir -PathType Container)) { New-Item -ItemType Directory -Path $packDir -Force | Out-Null }
        if (Test-Path -LiteralPath $PackFile -PathType Leaf) {
            Copy-Item -LiteralPath $PackFile -Destination ($PackFile + '.bak') -Force
        }
        Move-Item -LiteralPath $tmp -Destination $PackFile -Force
        Write-Ok "Vertimas atnaujintas (senas išsaugotas kaip lt_ui.bin.bak)."
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
    }
}


function Remove-ObsoleteFiles {
    foreach ($name in @('UPDATE_PENDING.txt', 'Atnaujinti.ps1', 'Diegti.ps1', 'GTA KAUNAS 2.cmd.new')) {
        $p = Join-Path $script:pkg $name
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }
    # Vaikiniame rezime (gk-update.cmd pats save paleido) savo failo trinti negalima -
    # ji pasalins swap'eris po sekmes arba kitas paleidimas.
    if ($env:GK_CHILD -ne '1') {
        foreach ($name in @('gk-update.cmd', 'GTA KAUNAS 2.cmd.gk-new')) {
            $p = Join-Path $script:pkg $name
            if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
        }
    }
}

# ---------- main ----------
try {
    Initialize-Console
    if ([string]::IsNullOrWhiteSpace($PackageDir)) { throw "Nenurodytas paketo aplankas." }
    $script:pkg = ([System.IO.Path]::GetFullPath($PackageDir)).TrimEnd('\')
    if (-not (Test-Path -LiteralPath $script:pkg -PathType Container)) { throw "Paketo aplankas nerastas: $script:pkg" }
    Set-Title 'GTA KAUNAS 2'

    if (-not $script:isChild) { Write-Banner }
    Remove-ObsoleteFiles

    $versionFile = Join-Path $script:pkg 'version.txt'
    $apiUrl = 'https://api.github.com/repos/pauliusmed/gta-kaunas-2/releases/latest'
    $rel = $null
    Write-Host "  Tikrinu naujinimus..." -ForegroundColor White
    try {
        $headers = @{ 'User-Agent' = 'GTA-Kaunas-Installer' }
        $rel = Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 20
    } catch {
        Write-Warn "Nepavyko pasiekti GitHub: $($_.Exception.Message)"
        Write-Warn "Bus įdiegta jau turima versija."
    }

    if ($rel) {
        $tag = [string]$rel.tag_name
        $latestVer = $tag.TrimStart('v')
        $localVer = ''
        if (Test-Path -LiteralPath $versionFile) { $localVer = (Get-Content -LiteralPath $versionFile -Raw).Trim() }

        $needsFull = $true
        $localIsNewer = $false
        if ($localVer) {
            try {
                if ([version]$localVer -gt [version]$latestVer) { $needsFull = $false; $localIsNewer = $true }
                elseif ([version]$latestVer -le [version]$localVer) { $needsFull = $false }
            } catch { $needsFull = $true }
        }

        if ($needsFull) {
            Set-Title 'GTA KAUNAS 2 - atnaujinu...'
            $code = Invoke-FullUpdate -Release $rel
            Set-Title 'GTA KAUNAS 2'
            exit $code
        } elseif ($localIsNewer) {
            Write-Warn "Turima versija ($localVer) naujesnė už publikuotą ($latestVer) - nieko neatnaujinu."
        } else {
            Invoke-QuickPackUpdate -Release $rel -Tag $tag
        }
    }

    Set-Title 'GTA KAUNAS 2 - diegiu...'
    $code = Invoke-Install
    Set-Title 'GTA KAUNAS 2'
    exit $code
} catch {
    Set-Title 'GTA KAUNAS 2'
    Write-Host ""
    Write-Err $_.Exception.Message
    if (-not $script:isChild) {
        Write-Host "  Uždarykite šį langą ir paleiskite GTA KAUNAS 2.cmd dar kartą." -ForegroundColor Yellow
    }
    Write-Host "  Jei klaida kartojasi - nusifotografuokite šį langą ir parodykite." -ForegroundColor Yellow
    exit 1
}
