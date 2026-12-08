param(
    [switch]$SeriesS,
    [switch]$Intro,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

function Get-IniValue {
    param([string]$Path, [string]$Key)
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    foreach ($line in Get-Content -LiteralPath $Path) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if ($t -match ('^\s*' + [regex]::Escape($Key) + '\s*=\s*(.*)$')) {
            return $matches[1].Trim()
        }
    }
    return $null
}

$mod = $PSScriptRoot
$hook = Join-Path $mod 'mods\lt_hook.dll'
$pack = Join-Path $mod 'packs\lt_ui.bin'
$injector = Join-Path $mod 'tools\lt-inject\lt-inject.exe'
$logs = Join-Path $mod 'logs'

foreach ($file in @($hook, $pack, $injector)) {
    if (-not (Test-Path -LiteralPath $file)) { throw "Trūksta būtino failo: $file" }
}

$larp = Join-Path $env:LOCALAPPDATA 'CNF-Larp-Community'
if (-not (Test-Path -LiteralPath (Join-Path $larp 'bin\larp.exe'))) {
    $larp = Join-Path $env:LOCALAPPDATA 'CNF-Larp'
}
if (-not (Test-Path -LiteralPath (Join-Path $larp 'bin\larp.exe'))) {
    $larp = (Read-Host 'Kelias iki LARP aplanko').Trim('"')
}
if (-not (Test-Path -LiteralPath (Join-Path $larp 'bin\larp.exe'))) {
    throw "Nerastas bin\larp.exe: $larp"
}

$gameFile = Join-Path $larp 'game-dir.txt'
$ini = Join-Path $larp 'options.ini'
$gameDir = $null
if (Test-Path -LiteralPath $gameFile) {
    $gameDir = (Get-Content -LiteralPath $gameFile -TotalCount 1).Trim()
}
if (-not $gameDir) {
    $gameDir = Get-IniValue -Path $ini -Key 'game_dir'
}
if (-not $gameDir) {
    throw "Nėra žaidimo aplanko game-dir.txt arba options.ini; pirmiausia paleisk LARP configure.cmd."
}

$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path -LiteralPath $title)) {
    throw "Nerastas žaidimas: $title"
}

$frameRate = Get-IniValue -Path $ini -Key 'frame_rate'
if (-not $frameRate) { $frameRate = '60' }
if ($frameRate -notin @('30', '40', '60')) {
    throw "options.ini: frame_rate turi būti 30, 40 arba 60, o ne $frameRate"
}

$streamBudget = Get-IniValue -Path $ini -Key 'stream_budget'
if (-not $streamBudget) { $streamBudget = 'default' }
if ($streamBudget -notmatch '^(default|[1-9][0-9]{0,6})$') {
    throw "options.ini: stream_budget turi būti default arba skaičius MB, o ne $streamBudget"
}

$resolution = Get-IniValue -Path $ini -Key 'resolution'
$bindings = Join-Path $larp 'bindings.ini'

$env:LARP_CACHE_DIR = Join-Path $larp 'cache'
$env:LARP_DATA_DIR = Join-Path $larp 'data'
$env:LARP_FRAME_RATE = $frameRate
$env:LARP_DLSS_PATH = Join-Path $larp 'bin\dlss'
$env:LARP_FSR_PATH = Join-Path $larp 'bin\fsr'
$env:LARP_DS_TRIGGERS = '1'
$env:LARP_PROMPTS = 'auto'
$env:LARP_TRAINER = '1'
$env:LARP_NO_MODS = '1'
if ($resolution -and $resolution -ne 'default') { $env:LARP_RESOLUTION = $resolution }
if (Test-Path -LiteralPath $bindings) { $env:LARP_MNK_BINDINGS = $bindings }

$env:LT_HOOK_DELAY_MS = '12000'
$env:LT_INJECT_TARGET = Join-Path $larp 'bin\larp.exe'
$env:LT_INJECT_DLL = $hook
$env:VICTORY_ARABIC_PACK = $pack
$env:DARNER_HOME = $mod
$env:VICTORY_ARABIC_REPORT = Join-Path $logs 'arabic_report.json'

$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
if ($streamBudget -ne 'default') { $args_ += @('--stream-budget', $streamBudget) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }

New-Item -ItemType Directory -Force -Path $logs | Out-Null
$log = Join-Path $logs 'play.log'
$err = "$log.err"

if ($DryRun) {
    Write-Host "LARP:       $larp"
    Write-Host "Žaidimas:   $title"
    Write-Host "Injektorius: $injector"
    Write-Host "Hook'as:    $hook"
    Write-Host "Paketas:    $pack"
    Write-Host "Argumentai: $($args_ -join ' ')"
    return
}

Set-Location -LiteralPath $larp
$p = Start-Process -FilePath $injector -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError $err
$null = $p.Handle
$p.WaitForExit()
if (Test-Path -LiteralPath $err) {
    Get-Content -LiteralPath $err | Add-Content -LiteralPath $log
    Remove-Item -LiteralPath $err
}
Write-Host "Baigta, kodas $($p.ExitCode)"
exit $p.ExitCode
