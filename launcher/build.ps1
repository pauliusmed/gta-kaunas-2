$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
if (-not (Test-Path $csc)) { throw 'C# compiler (csc.exe) not found.' }

$out = Join-Path $root 'GTA KAUNAS 2.exe'
$source = Join-Path $PSScriptRoot 'GTA-Kaunas.cs'
$icon = Join-Path $root 'assets\gta-kaunas.ico'
$manifest = Join-Path $PSScriptRoot 'app.manifest'

& $csc /nologo /target:winexe /platform:anycpu /optimize+ /out:"$out" `
    /win32icon:"$icon" /win32manifest:"$manifest" `
    /reference:System.dll /reference:System.Core.dll /reference:System.Drawing.dll /reference:System.Windows.Forms.dll `
    "$source"
if ($LASTEXITCODE -ne 0) { throw "csc failed with exit $LASTEXITCODE" }
Get-Item $out | Select-Object Name,Length
(Get-FileHash $out -Algorithm SHA256).Hash
