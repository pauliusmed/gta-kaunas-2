param(
    [int]$WaitSeconds = 12,
    [string]$ProcessName = 'larp'
)

$ErrorActionPreference = 'Stop'

$dll = Join-Path $PSScriptRoot 'mods\lt_hook.dll'
$attach = Join-Path $PSScriptRoot 'tools\lt-attach\lt-attach.exe'
foreach ($file in @($dll, $attach)) {
    if (-not (Test-Path -LiteralPath $file)) { throw "Missing required file: $file" }
}

$proc = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Where-Object {
    try { $_.Path -and $_.Path.EndsWith('\bin\larp.exe', [StringComparison]::OrdinalIgnoreCase) } catch { $false }
} | Sort-Object StartTime -Descending | Select-Object -First 1

if (-not $proc) {
    throw 'GTA VI (larp.exe) is not running. Start the game first, then run this file again.'
}

$age = (Get-Date) - $proc.StartTime
if ($age.TotalSeconds -lt $WaitSeconds) {
    $wait = [int]($WaitSeconds - $age.TotalSeconds) + 1
    Write-Host "Waiting $wait s for the game to pass its early startup check..."
    Start-Sleep -Seconds $wait
}

Write-Host "Attaching lt_hook.dll to larp.exe PID $($proc.Id)..."
& $attach $proc.Id $dll
if ($LASTEXITCODE -ne 0) {
    throw "Injection failed (exit $LASTEXITCODE)."
}

Write-Host 'Lithuanian translation loaded. Re-open the menu or phone; text already drawn may stay in English.'
