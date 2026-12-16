#requires -Version 5.1
# GTA KAUNAS 2 - vertimo ir hook'o diegimas i rastus LARP / Vodka namus.
# Paleidžiamas iš Atnaujinti.ps1 tame pačiame lange. Iseigos kodai: 0 = sekme; 1 = klaida.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Initialize-Console {
    try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
    try { $OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
}

function Write-Ok([string]$Text) { Write-Host "  [OK] $Text" -ForegroundColor Green }
function Write-Warn([string]$Text) { Write-Host "  [!] $Text" -ForegroundColor Yellow }
function Write-Err([string]$Text) { Write-Host "  [KLAIDA] $Text" -ForegroundColor Red }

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
    $sourcesDir = Join-Path $localApp 'AmericasLauncher\sources'
    if (Test-Path -LiteralPath $sourcesDir -PathType Container) {
        foreach ($dir in @(Get-ChildItem -LiteralPath $sourcesDir -Directory)) {
            if ($dir.Name -ieq 'vodka') { continue }
            $cand = Join-Path $dir.FullName 'target\release'
            if (Test-Path -LiteralPath (Join-Path $cand 'vodka.exe') -PathType Leaf) {
                Add-Home -Path $cand -Label 'Vodka custom' -Vodka $true
            }
        }
    }
    $customDir = Join-Path $localApp 'AmericasLauncher\releases\custom'
    if (Test-Path -LiteralPath (Join-Path $customDir 'vodka.exe') -PathType Leaf) {
        Add-Home -Path $customDir -Label 'Vodka custom' -Vodka $true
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
    Write-Warn "Nerastas nei CNF LARP, nei Vodka aplankas."
    $answer = Read-Host "  Įveskite LARP arba Vodka aplanko kelią (jei nežinote - palikite tuščią ir spauskite Enter)"
    if ([string]::IsNullOrWhiteSpace($answer)) { return }
    $p = $answer.Trim().Trim('"').Trim("'")
    if (Test-Path -LiteralPath (Join-Path $p 'vodka.exe') -PathType Leaf) {
        Add-Home -Path $p -Label 'Vodka' -Vodka $true
    } elseif (Test-Path -LiteralPath (Join-Path $p 'bin\larp.exe') -PathType Leaf) {
        Add-Home -Path $p -Label 'CNF LARP' -Vodka $false
    } else {
        Write-Warn "Nurodytame aplanke nerastas nei vodka.exe, nei bin\larp.exe."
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

# ---------- main ----------
try {
    Initialize-Console
    $pkg = $PSScriptRoot
    $hookPath = Join-Path $pkg 'mods\lt_hook.dll'
    $packPath = Join-Path $pkg 'packs\lt_ui.bin'
    if (-not (Test-Path -LiteralPath $hookPath -PathType Leaf)) { throw "Trūksta mods\lt_hook.dll. Išpakuokite paketą iš naujo." }
    if (-not (Test-Path -LiteralPath $packPath -PathType Leaf)) { throw "Trūksta packs\lt_ui.bin. Išpakuokite paketą iš naujo." }
    $hookSha = Get-FileSha256 $hookPath
    $packSha = Get-FileSha256 $packPath

    Find-Homes
    if ($script:homes.Count -eq 0) { Prompt-Home }
    if ($script:homes.Count -eq 0) {
        Write-Err "Nerastas nei LARP (CNF), nei Vodka aplankas."
        Write-Host "  Įsitikinkite, kad žaidimą paleidžiate per LARP arba Vodka, ir paleiskite GTA KAUNAS 2.cmd dar kartą." -ForegroundColor Yellow
        exit 1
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
        exit 1
    }
    Write-Host "   VISKAS BAIGTA" -ForegroundColor Green
    if ($script:updatedCount -eq 0) {
        Write-Host "   Vertimas jau buvo naujausias visuose rastuose namuose ($($script:homes.Count))." -ForegroundColor White
    } else {
        Write-Host "   Vertimas įdiegtas. Atnaujinta failų kopijų: $($script:updatedCount)." -ForegroundColor White
    }
    Write-Host "   Dabar paleiskite žaidimą per savo LARP/Vodka paleidiklį." -ForegroundColor White
    Write-Host "   Šį langą galima uždaryti." -ForegroundColor Green
    exit 0
} catch {
    Write-Host ""
    Write-Err $_.Exception.Message
    Write-Host "  Uždarykite šį langą ir paleiskite GTA KAUNAS 2.cmd dar kartą." -ForegroundColor Yellow
    Write-Host "  Jei klaida kartojasi - nusifotografuokite šį langą ir parodykite." -ForegroundColor Yellow
    exit 1
}
