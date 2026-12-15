# Kontrolle: Fortschritt, Fehler, 0-Tick-Tests, Speicher, Live-Handel der Kopien; aktualisiert das Dashboard
. "$PSScriptRoot\lib.ps1"
$jobs = Get-JobsByState
foreach ($r in Get-Reihen) {
    $rj = @($jobs | Where-Object reihe -eq $r.id)
    "{0}: {1} fertig, {2} laufen, {3} warten, {4} fehlgeschlagen" -f $r.id, @($rj | Where-Object state -eq 'done').Count, @($rj | Where-Object state -eq 'running').Count, @($rj | Where-Object state -eq 'pending').Count, @($rj | Where-Object state -eq 'failed').Count
}
$res = @(Get-ChildItem (Join-Path $Base 'results') -Filter *.json | ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json })
$zero = @($res | Where-Object { -not $_.ticks })
if ($zero) { "ACHTUNG 0 Ticks: " + ($zero.id -join ', ') }
"--- Top 8 nach Score:"
$res | Sort-Object { (Get-Score $_).score } -Descending | Select-Object -First 8 | ForEach-Object { "  {0} | {1} | Score {2} | Netto {3:N0} | PF {4} | DD {5}% | Trades {6} | LR {7}{8}" -f $_.id, $_.label, (Get-Score $_).score, [double]$_.net, $_.pf, $_.dd, $_.trades, $_.lr, $(if ($_.stopped) { " | ABGEBROCHEN $($_.stopped)" } else { '' }) }
"--- Worker: " + ((Get-CimInstance Win32_Process -Filter "Name='pwsh.exe'" | Where-Object { $_.CommandLine -match '8EMATC-v16-MT4-Backtest.*worker\.ps1' } | ForEach-Object { if ($_.CommandLine -match '-Copy\s+(K\d+)') { $Matches[1] } }) -join ',')
"--- Master laeuft: " + [bool](Get-CimInstance Win32_Process -Filter "Name='pwsh.exe'" | Where-Object { $_.CommandLine -match '8EMATC-v16-MT4-Backtest.*master\.ps1' })
$os = Get-CimInstance Win32_OperatingSystem
"--- RAM frei {0:N1} GB" -f ($os.FreePhysicalMemory / 1MB)
# Live-Handel: im Terminal-Log der Kopien (nicht Tester-Log) duerfen keine Order-Zeilen stehen; Login muss fehlschlagen
$today = Get-Date -Format 'yyyyMMdd'
$live = foreach ($k in Get-ChildItem $MT4Root -Directory | Where-Object Name -match '^K\d+$') {
    $l = Join-Path $k.FullName "logs\$today.log"
    if (Test-Path $l) {
        $t = [IO.File]::ReadAllText($l, $L1)
        $n = ([regex]::Matches($t, '(?m)(order #|open #|close #|buy |sell |login on )')).Count
        if ($n) { "$($k.Name)=$n" }
    }
}
"--- Live-Handels-/Login-Zeilen in Kopien heute: " + $(if ($live) { $live -join ' ' } else { 'keine' })
Get-ChildItem (Join-Path $Base 'logs') -Filter 'worker-*.log' | ForEach-Object { Get-Content $_.FullName | Select-String 'FEHL|0 Ticks|TIMEOUT|Fehler|kein Bericht' } | Select-Object -Last 5 | ForEach-Object { "LOG: " + $_.Line }
Update-Dashboard

try { $null = Export-AllSets } catch { 'Set-Export-Fehler: ' + $_ }
