# GTA KAUNAS 2 - vertimo paketo (packs\lt_ui.bin) naujinimo tikrinimas is GitHub Releases.
# Palygina vietinio pack'o SHA-256 su naujausio leidimo lt_ui.bin asset'o digest'u.
# Skiriasi -> atsisiuncia, verifikuoja hash'a, pakeicia pack'a (senas -> .bak).
# Isejimo kodai: 0 = naujausias arba atnaujinta; 1 = klaida; 2 = (-CheckOnly) yra naujesnis.
param([switch]$CheckOnly)

$ErrorActionPreference = 'Stop'
$apiUrl = 'https://api.github.com/repos/pauliusmed/gta-kaunas-2/releases/latest'
$downloadGuard = '^https://github\.com/pauliusmed/gta-kaunas-2/releases/download/[^/\s]+/lt_ui\.bin$'
$pack = Join-Path $PSScriptRoot 'packs\lt_ui.bin'

try {
    $headers = @{ 'User-Agent' = 'GTA-Kaunas-Atnaujinti' }
    $rel = Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 20
} catch {
    Write-Host "  [Atnaujinimas] Nepavyko pasiekti GitHub: $($_.Exception.Message)"
    Write-Host "  [Atnaujinimas] Bus idiegiamas esamas vertimas. Rankinis naujinimas: https://github.com/pauliusmed/gta-kaunas-2/releases/latest"
    exit 1
}

$tag = $rel.tag_name
$asset = $rel.assets | Where-Object { $_.name -eq 'lt_ui.bin' } | Select-Object -First 1
if (-not $asset) {
    Write-Host "  [Atnaujinimas] Naujausiame leidime ($tag) nera atskiro lt_ui.bin failo."
    exit 1
}
if ($asset.browser_download_url -notmatch $downloadGuard) {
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
    Write-Host "  [Atnaujinimas] Jau idiegtas naujausias vertimas ($tag)."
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
