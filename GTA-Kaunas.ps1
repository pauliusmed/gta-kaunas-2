param(
    [int]$WaitSeconds = 12,
    [int]$WaitForGameSeconds = 180,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
try { $Host.UI.RawUI.WindowTitle = 'GTA Kaunas 2 - lietuviu kalba' } catch {}

function Find-Larp {
    Get-Process -Name larp -ErrorAction SilentlyContinue | Where-Object {
        try { $_.Path -and $_.Path.EndsWith('\bin\larp.exe', [StringComparison]::OrdinalIgnoreCase) } catch { $false }
    } | Sort-Object StartTime -Descending | Select-Object -First 1
}

function Show-Header {
    Clear-Host
    Write-Host ''
    Write-Host '   ██████╗ ████████╗ █████╗' -ForegroundColor Cyan
    Write-Host '  ██╔════╝ ╚══██╔══╝██╔══██╗' -ForegroundColor Cyan
    Write-Host '  ██║  ███╗   ██║   ███████║' -ForegroundColor Cyan
    Write-Host '  ██║   ██║   ██║   ██╔══██║' -ForegroundColor Cyan
    Write-Host '  ╚██████╔╝   ██║   ██║  ██║' -ForegroundColor Cyan
    Write-Host '   ╚═════╝    ╚═╝   ╚═╝  ╚═╝' -ForegroundColor Cyan
    Write-Host '        K A U N A S   2' -ForegroundColor Yellow
    Write-Host '  ╔══════════════════════════════════════════╗' -ForegroundColor DarkGray
    Write-Host '  ║   NEOFICIALUS LIETUVIŲ KALBOS VERTIMAS   ║' -ForegroundColor Gray
    Write-Host '  ╚══════════════════════════════════════════╝' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  KAIP NAUDOTI' -ForegroundColor White
    Write-Host '  1. Paleiskite GTA VI kaip įprastai.' -ForegroundColor Gray
    Write-Host '  2. Palaukite, kol pasirodys žaidimo meniu.' -ForegroundColor Gray
    Write-Host '  3. Šis langas pats ras žaidimą ir įkels vertimą.' -ForegroundColor Gray
    Write-Host ''
    Write-Host '  SVARBU: neuždarykite šio lango, kol nepamatysite' -ForegroundColor Yellow
    Write-Host '  „SĖKMĖ“. Kai pamatysite — galite uždaryti.' -ForegroundColor Yellow
    Write-Host ''
}

$here = $PSScriptRoot
$dll = Join-Path $here 'mods\lt_hook.dll'
$attach = Join-Path $here 'tools\lt-attach\lt-attach.exe'

Show-Header

if ($DryRun) {
    Write-Host '[ DRY RUN ] Nieko neįkelsiu.' -ForegroundColor Yellow
    Write-Host "DLL:      $dll"
    Write-Host "Attach:   $attach"
    Write-Host "Laukiau:  $WaitForGameSeconds s žaidimo, tada $WaitSeconds s starto patikrinimui"
    return
}

$exitCode = 0
try {
    foreach ($file in @($dll, $attach)) {
        if (-not (Test-Path -LiteralPath $file)) { throw "Trūksta failo: $file" }
    }

    Write-Host '[ IEŠKAU ] Laukiu, kol bus paleistas žaidimas...' -ForegroundColor Yellow
    $deadline = (Get-Date).AddSeconds($WaitForGameSeconds)
    $proc = Find-Larp
    $lastNotice = Get-Date
    while (-not $proc -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 500
        $proc = Find-Larp
        if (-not $proc -and ((Get-Date) - $lastNotice).TotalSeconds -ge 15) {
            Write-Host '  ... vis dar laukiu žaidimo. Paleiskite GTA VI.' -ForegroundColor DarkYellow
            $lastNotice = Get-Date
        }
    }
    if (-not $proc) { throw 'Nesulaukiau žaidimo. Paleiskite GTA VI ir bandykite dar kartą.' }

    Write-Host "[ RADAU ] larp.exe (PID $($proc.Id))" -ForegroundColor Green
    $age = (Get-Date) - $proc.StartTime
    if ($age.TotalSeconds -lt $WaitSeconds) {
        $wait = [int]($WaitSeconds - $age.TotalSeconds) + 1
        Write-Host "[ LAUKIU ] Dar $wait s, kol žaidimas praeis ankstyvą patikrinimą..." -ForegroundColor Yellow
        Start-Sleep -Seconds $wait
    }

    Write-Host '[ ĮKELIU ] Vertimas...' -ForegroundColor Cyan
    & $attach $proc.Id $dll
    if ($LASTEXITCODE -ne 0) { throw "lt-attach baigėsi klaida (exit $LASTEXITCODE)" }

    Write-Host ''
    Write-Host '  ╔══════════════════════════════════════════╗' -ForegroundColor Green
    Write-Host '  ║           SĖKMĖ! VERTIMAS ĮKELTAS        ║' -ForegroundColor Green
    Write-Host '  ╚══════════════════════════════════════════╝' -ForegroundColor Green
    Write-Host '  Atidarykite žaidimo meniu ar telefoną iš naujo.' -ForegroundColor Gray
    Write-Host '  Jau atvaizduotas tekstas gali likti angliškas.' -ForegroundColor Gray
    Write-Host '  Galite uždaryti šį langą.' -ForegroundColor Green
}
catch {
    $exitCode = 1
    Write-Host ''
    Write-Host '  ╔══════════════════════════════════════════╗' -ForegroundColor Red
    Write-Host '  ║              KLAIDA — NEPAVYKO           ║' -ForegroundColor Red
    Write-Host '  ╚══════════════════════════════════════════╝' -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ''
    Write-Host '  Neuždarykite lango. Palaukite, kol žaidimas bus meniu,' -ForegroundColor Yellow
    Write-Host '  ir paleiskite šį failą dar kartą.' -ForegroundColor Yellow
}
finally {
    Read-Host 'Spauskite Enter, kad uždarytumėte...'
}
exit $exitCode
