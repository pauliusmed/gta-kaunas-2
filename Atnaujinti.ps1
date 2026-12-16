#requires -Version 5.1
# GTA KAUNAS 2 - atnaujinimas ir paleidimas (vienas langas, jokio "paleiskite dar karta").
# Srautas: patikrinti GitHub leidima -> (jei reikia) atsisiusti + SHA-256 + ispakuoti + pakeisti
# paketo failus -> tame paciame lange paleisti nauja Atnaujinti.ps1 -> Diegti.ps1.
# Iseigos kodai: 0 = sekme; 1 = klaida.

[CmdletBinding()]
param(
    [switch]$PostUpdate
)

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

function Invoke-UpdatedScript {
    param([string]$PackageDir)
    $scriptPath = Join-Path $PackageDir 'Atnaujinti.ps1'
    & $scriptPath -PostUpdate
    return $LASTEXITCODE
}

function Invoke-Installer {
    param([string]$PackageDir)
    $diegtiPath = Join-Path $PackageDir 'Diegti.ps1'
    if (-not (Test-Path -LiteralPath $diegtiPath -PathType Leaf)) {
        throw "Trūksta Diegti.ps1 failo. Išpakuokite paketą iš naujo."
    }
    & $diegtiPath
    return $LASTEXITCODE
}

function Invoke-FullUpdate {
    param($Release, [string]$PackageDir, [string]$VersionFile)
    $tag = [string]$Release.tag_name
    $latestVer = $tag.TrimStart('v')
    $localVer = ''
    if (Test-Path -LiteralPath $VersionFile) { $localVer = (Get-Content -LiteralPath $VersionFile -Raw).Trim() }
    Write-Host "  Rastas naujas leidimas: $tag (turima: $(if ($localVer) { $localVer } else { 'senesnė' }))" -ForegroundColor White

    $zipAsset = $Release.assets | Where-Object { $_.name -like 'gta-kaunas-2-v*.zip' } | Select-Object -First 1
    if (-not $zipAsset) { throw "Leidime ($tag) nėra atnaujinimo ZIP failo." }
    if ($zipAsset.browser_download_url -notmatch '^https://github\.com/pauliusmed/gta-kaunas-2/releases/download/') {
        throw "Neregistruotas ZIP atsisiuntimo adresas - atnaujinimas sustabdytas."
    }
    $digest = ([string]$zipAsset.digest -replace '^sha256:', '').ToUpperInvariant()
    if (-not $digest) { throw "GitHub nepateikė ZIP SHA-256 - atnaujinimas sustabdytas." }

    $tmpRoot = Join-Path $env:TEMP ('gta-kaunas-update-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmpRoot -Force | Out-Null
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
            $dest = Join-Path $PackageDir $relPath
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
    } finally {
        Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
    }

    Write-Host "  Tęsiu darbą tame pačiame lange su naująja versija..." -ForegroundColor Cyan
    return (Invoke-UpdatedScript -PackageDir $PackageDir)
}

function Invoke-QuickPackUpdate {
    param($Release, [string]$PackageDir, [string]$PackFile, [string]$Tag)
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

# ---------- main ----------
try {
    Initialize-Console
    $pkg = $PSScriptRoot
    Set-Title 'GTA KAUNAS 2'

    if ($PostUpdate) {
        $ver = ''
        $verFile = Join-Path $pkg 'version.txt'
        if (Test-Path -LiteralPath $verFile) { $ver = (Get-Content -LiteralPath $verFile -Raw).Trim() }
        Write-Ok "Paketas atnaujintas iki v$ver. Diegiu vertimą..."
        $code = Invoke-Installer -PackageDir $pkg
        Set-Title 'GTA KAUNAS 2'
        exit $code
    }

    Write-Banner

    # Senų versijų paliktas žymeklis - tyliai pašalinamas (naujam srautui jis nereikalingas).
    $pending = Join-Path $pkg 'UPDATE_PENDING.txt'
    if (Test-Path -LiteralPath $pending) { Remove-Item -LiteralPath $pending -Force -ErrorAction SilentlyContinue }

    $versionFile = Join-Path $pkg 'version.txt'
    $packFile = Join-Path $pkg 'packs\lt_ui.bin'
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
            $code = Invoke-FullUpdate -Release $rel -PackageDir $pkg -VersionFile $versionFile
            Set-Title 'GTA KAUNAS 2'
            exit $code
        } elseif ($localIsNewer) {
            Write-Warn "Turima versija ($localVer) naujesnė už publikuotą ($latestVer) - nieko neatnaujinu."
        } else {
            Invoke-QuickPackUpdate -Release $rel -PackageDir $pkg -PackFile $packFile -Tag $tag
        }
    }

    Set-Title 'GTA KAUNAS 2 - diegiu...'
    $code = Invoke-Installer -PackageDir $pkg
    Set-Title 'GTA KAUNAS 2'
    exit $code
} catch {
    Set-Title 'GTA KAUNAS 2'
    Write-Host ""
    Write-Err $_.Exception.Message
    Write-Host "  Uždarykite šį langą ir paleiskite GTA KAUNAS 2.cmd dar kartą." -ForegroundColor Yellow
    Write-Host "  Jei klaida kartojasi - nusifotografuokite šį langą ir parodykite." -ForegroundColor Yellow
    exit 1
}
