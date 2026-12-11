# GTA KAUNAS 2 - pilnas naujinimas is GitHub Releases.
# 1) Jei modas senesnis (pagal version.txt) - atsisiuncia naujausia ZIP'a,
#    pakeicia visus paketo failus (lt_hook, pack'as, skriptai, dokumentacija),
#    o GTA KAUNAS 2.cmd pakeicia po siuo langu uzsidarant (detaliu swapper'iu).
# 2) Jei modas naujausias, bet pack'as skiriasi - atsisiuncia tik lt_ui.bin.
# Isejimo kodai: 0 = naujausia arba atnaujinta; 1 = klaida; 2 = (-CheckOnly) yra naujesnis.
param([switch]$CheckOnly)

$ErrorActionPreference = 'Stop'
$apiUrl = 'https://api.github.com/repos/pauliusmed/gta-kaunas-2/releases/latest'
$pkg = $PSScriptRoot
$pack = Join-Path $pkg 'packs\lt_ui.bin'
$verFile = Join-Path $pkg 'version.txt'
$localVer = $null
if (Test-Path $verFile) { $localVer = (Get-Content $verFile -Raw).Trim() }

try {
    $headers = @{ 'User-Agent' = 'GTA-Kaunas-Atnaujinti' }
    $rel = Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 20
} catch {
    Write-Host "  [Atnaujinimas] Nepavyko pasiekti GitHub: $($_.Exception.Message)"
    Write-Host "  [Atnaujinimas] Bus idiegiamas esamas vertimas. Rankinis naujinimas: https://github.com/pauliusmed/gta-kaunas-2/releases/latest"
    exit 1
}

$tag = $rel.tag_name
$latestVer = $tag.TrimStart('v')
$needsFull = $false
if (-not $localVer) { $needsFull = $true }
else {
    try { if ([version]$latestVer -gt [version]$localVer) { $needsFull = $true } }
    catch { $needsFull = $true }
}

if ($needsFull) {
    Write-Host "  [Atnaujinimas] Rastas naujas GTA KAUNAS 2 leidimas: $tag (vietinis: $(if ($localVer) { $localVer } else { 'senas' }))"
    if ($CheckOnly) { Write-Host "  [Atnaujinimas] (-CheckOnly: nesiunciama)"; exit 2 }

    $zipAsset = $rel.assets | Where-Object { $_.name -like 'gta-kaunas-2-v*.zip' } | Select-Object -First 1
    if (-not $zipAsset) {
        Write-Host "  [Atnaujinimas] Klaida: leidime ($tag) nera ZIP asset'o."
        exit 1
    }
    if ($zipAsset.browser_download_url -notmatch '^https://github\.com/pauliusmed/gta-kaunas-2/releases/download/') {
        Write-Host "  [Atnaujinimas] Klaida: neregistruotas atsisiuntimo adresas, atnaujinimas nutraukiamas."
        exit 1
    }
    $digest = ($zipAsset.digest -replace '^sha256:', '').ToUpperInvariant()
    $zipTmp = Join-Path $env:TEMP ('gta-kaunas-' + $latestVer + '.zip')
    try {
        Invoke-WebRequest -Uri $zipAsset.browser_download_url -OutFile $zipTmp -TimeoutSec 300
    } catch {
        Write-Host "  [Atnaujinimas] Atsisiuntimas nepavyko: $($_.Exception.Message)"
        exit 1
    }
    if ((Get-FileHash $zipTmp -Algorithm SHA256).Hash -ne $digest) {
        Write-Host "  [Atnaujinimas] Klaida: ZIP SHA-256 nesutampa, atnaujinimas nutraukiamas."
        Remove-Item $zipTmp -Force -ErrorAction SilentlyContinue
        exit 1
    }

    $stage = Join-Path $env:TEMP ('gta-kaunas-stage-' + $latestVer)
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
    Expand-Archive $zipTmp -DestinationPath $stage -Force

    # Kopijuojame visus failus, isskyrus veikianti .cmd (jis keiciamas swapper'iu po uzdarymo)
    $count = 0
    Get-ChildItem $stage -Recurse -File | Where-Object { $_.Name -ne 'GTA KAUNAS 2.cmd' } | ForEach-Object {
        $relPath = $_.FullName.Substring($stage.Length).TrimStart('\')
        $dest = Join-Path $pkg $relPath
        $destDir = Split-Path $dest -Parent
        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory $destDir -Force | Out-Null }
        Copy-Item $_.FullName $dest -Force
        $count++
    }
    $newCmd = Join-Path $pkg 'GTA KAUNAS 2.cmd.new'
    Copy-Item (Join-Path $stage 'GTA KAUNAS 2.cmd') $newCmd -Force
    Set-Content (Join-Path $pkg 'UPDATE_PENDING.txt') $tag -Encoding ASCII

    $parentId = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId
    $cmdPath = Join-Path $pkg 'GTA KAUNAS 2.cmd'
    $swapCmd = "while (Get-Process -Id $parentId -ErrorAction SilentlyContinue) { Start-Sleep -Milliseconds 400 }; Move-Item -LiteralPath '$newCmd' -Destination '$cmdPath' -Force"
    Start-Process powershell -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', $swapCmd | Out-Null

    Write-Host "  [Atnaujinimas] Modas atnaujintas i $tag ($count failu). Paleiskite GTA KAUNAS 2.cmd dar karta - naujasis is karto randa ir CNF, ir Vodka namus."
    exit 0
}

# Versijos vienodos: tikriname tik pack'a (greitas kelias)
$asset = $rel.assets | Where-Object { $_.name -eq 'lt_ui.bin' } | Select-Object -First 1
if (-not $asset) {
    Write-Host "  [Atnaujinimas] Naujausiame leidime ($tag) nera atskiro lt_ui.bin failo."
    exit 1
}
if ($asset.browser_download_url -notmatch '^https://github\.com/pauliusmed/gta-kaunas-2/releases/download/[^/\s]+/lt_ui\.bin$') {
    Write-Host "  [Atnaujinimas] Klaida: neregistruotas atsisiuntimo adresas, atnaujinimas nutraukiamas."
    exit 1
}
$digest = ($asset.digest -replace '^sha256:', '').ToUpperInvariant()
if (-not $digest) {
    Write-Host "  [Atnaujinimas] Klaida: GitHub nepateike lt_ui.bin SHA-256, atnaujinimas nutraukiamas."
    exit 1
}

$localHash = $null
if (Test-Path $pack) { $localHash = (Get-FileHash $pack -Algorithm SHA256).Hash }

if ($localHash -eq $digest) {
    Write-Host "  [Atnaujinimas] Jau idiegtas naujausias vertimas ir modas ($tag)."
    exit 0
}

Write-Host "  [Atnaujinimas] Rastas naujas vertimas: $tag"
if ($CheckOnly) {
    Write-Host "  [Atnaujinimas] (-CheckOnly: nesiunciama)"
    exit 2
}

$tmp = Join-Path $env:TEMP ('lt_ui-' + $digest.Substring(0, 8) + '.bin')
try {
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $tmp -TimeoutSec 180
} catch {
    Write-Host "  [Atnaujinimas] Atsisiuntimas nepavyko: $($_.Exception.Message)"
    exit 1
}

$newHash = (Get-FileHash $tmp -Algorithm SHA256).Hash
if ($newHash -ne $digest) {
    Write-Host "  [Atnaujinimas] Klaida: atsisiusto failo SHA-256 nesutampa (gauta $newHash), failas ismestas."
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    exit 1
}

if (Test-Path $pack) { Copy-Item $pack ($pack + '.bak') -Force }
Move-Item $tmp $pack -Force
Write-Host "  [Atnaujinimas] Vertimas atnaujintas ($tag), senas issaugotas kaip lt_ui.bin.bak."
exit 0
