#requires -Version 5.1
# Pereinamasis tiltas 0.4.20 -> 0.4.21+ (vieno failo GTA KAUNAS 2.cmd).
# Senesnis (0.4.20) atnaujintojas pats GTA KAUNAS 2.cmd niekada nekeičia, todėl šis failas:
# 1) nukopijuoja gk-update.cmd (tapatus naujajam GTA KAUNAS 2.cmd) i GTA KAUNAS 2.cmd.gk-new,
# 2) paleidžia ji vaikiniu rezimu tame paciame lange - jis idiegia vertima,
# 3) suplanuoja pakeitima: uzsidarius langui .gk-new tampa GTA KAUNAS 2.cmd,
#    o pats tiltas ir kiti seni failai pasaliniami.
# Tiltas bus pasalintas is paketo nuo 0.4.23. Naujasis diegiklis ji pasalintu ir pats
# pirma paleidimo metu, todel saltinio aplanke (repo saknyje) jo nera - jis tik ZIP'e.
param([switch]$PostUpdate)

$ErrorActionPreference = 'Stop'
$pkg = $PSScriptRoot

function Invoke-ChildCmd {
    param([string]$CmdPath)
    $env:GK_CHILD = '1'
    $env:GK_PACKAGE_DIR = $pkg
    try {
        $proc = Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', "`"$CmdPath`"" -Wait -NoNewWindow -PassThru
        return $proc.ExitCode
    } finally {
        Remove-Item Env:GK_CHILD -ErrorAction SilentlyContinue
        Remove-Item Env:GK_PACKAGE_DIR -ErrorAction SilentlyContinue
    }
}

try {
    $gk = Join-Path $pkg 'gk-update.cmd'
    $newTmp = Join-Path $pkg 'GTA KAUNAS 2.cmd.gk-new'
    $cmdPath = Join-Path $pkg 'GTA KAUNAS 2.cmd'
    if (-not (Test-Path -LiteralPath $gk -PathType Leaf)) { throw "Trūksta gk-update.cmd failo." }

    Copy-Item -LiteralPath $gk -Destination $newTmp -Force
    Write-Host "  Diegiu vertimą naująja versija tame pačiame lange..." -ForegroundColor Cyan
    $code = Invoke-ChildCmd -CmdPath $gk

    if ($code -eq 0) {
        # Laukiame: tiesioginis tevas (visada) + senelis tik jei tai cmd.exe.
        # (Kai tiltas kvieciamas tame paciame powershell procese, tevas yra plonas .cmd;
        #  senelis tada - explorer/harness - jo laukti negalima.)
        $pp = $null; $gp = $null
        try { $pp = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId } catch { }
        $waitIds = New-Object System.Collections.Generic.List[string]
        if ($pp) {
            $waitIds.Add([string]$pp)
            try { $gp = (Get-CimInstance Win32_Process -Filter "ProcessId=$pp").ParentProcessId } catch { }
            if ($gp) {
                try {
                    if ((Get-Process -Id $gp -ErrorAction Stop).ProcessName -ieq 'cmd') { $waitIds.Add([string]$gp) }
                } catch { }
            }
        }
        $ids = @($waitIds)
        $newEsc = $newTmp.Replace("'", "''")
        $cmdEsc = $cmdPath.Replace("'", "''")
        $pkgEsc = $pkg.Replace("'", "''")
        if ($ids) {
            $idList = ($ids -join ',')
            $swap = "while (@($idList) | Where-Object { Get-Process -Id `$_ -ErrorAction SilentlyContinue }) { Start-Sleep -Milliseconds 300 }; " +
                "Move-Item -LiteralPath '$newEsc' -Destination '$cmdEsc' -Force; " +
                "foreach (`$n in @('gk-update.cmd','Atnaujinti.ps1','Diegti.ps1','UPDATE_PENDING.txt','GTA KAUNAS 2.cmd.new')) { `$p = Join-Path '$pkgEsc' `$n; if (Test-Path -LiteralPath `$p) { Remove-Item -LiteralPath `$p -Force -ErrorAction SilentlyContinue } }"
        } else {
            $swap = "Start-Sleep -Seconds 2; Move-Item -LiteralPath '$newEsc' -Destination '$cmdEsc' -Force; " +
                "foreach (`$n in @('gk-update.cmd','Atnaujinti.ps1','Diegti.ps1','UPDATE_PENDING.txt','GTA KAUNAS 2.cmd.new')) { `$p = Join-Path '$pkgEsc' `$n; if (Test-Path -LiteralPath `$p) { Remove-Item -LiteralPath `$p -Force -ErrorAction SilentlyContinue } }"
        }
        Start-Process powershell.exe -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', $swap | Out-Null
        Write-Host "  [OK] Naujasis vieno failo GTA KAUNAS 2.cmd bus įdiegtas uždarius šį langą (diegimas jau baigtas - paleisti iš naujo nereikia)." -ForegroundColor Green
    } else {
        Remove-Item -LiteralPath $newTmp -Force -ErrorAction SilentlyContinue
    }
    exit $code
} catch {
    Write-Host ""
    Write-Host ("  [KLAIDA] " + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
