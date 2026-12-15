# Haelt je Kopie (K1..Kn) einen Worker am Leben, bis die Warteschlange leer ist
param([int]$Workers = 4)
. "$PSScriptRoot\lib.ps1"
function Get-WorkerCopies {
    @(Get-CimInstance Win32_Process -Filter "Name='pwsh.exe'" |
        Where-Object { $_.CommandLine -match '8EMATC-v16-MT4-Backtest.*worker\.ps1.*-Copy\s+(K\d+)' } |
        ForEach-Object { if ($_.CommandLine -match '-Copy\s+(K\d+)') { $Matches[1] } })
}
Log 'master.log' "Start mit $Workers Kopien"
if (@(Get-Reihen).Count -eq 0) { New-Stage1 }
Update-Dashboard
while ($true) {
    if (Test-Path (Join-Path $Base 'STOP')) { Log 'master.log' 'gestoppt'; break }
    $pending = @(Get-ChildItem (Join-Path $Base 'jobs\pending') -Filter *.json).Count
    $running = @(Get-ChildItem (Join-Path $Base 'jobs\running') -Filter *.json).Count
    if ($pending -eq 0 -and $running -eq 0) {
        $ids = @(Get-Reihen | ForEach-Object id)
        if ('S2' -notin $ids) { New-Stage2; Log 'master.log' 'Stufe 2 angelegt'; Update-Dashboard; continue }
        if ('S3' -notin $ids) { New-Stage3; Log 'master.log' 'Stufe 3 angelegt'; Update-Dashboard; continue }
        break
    }
    if ($pending -gt 0) {
        $alive = Get-WorkerCopies
        foreach ($n in 1..$Workers) {
            $k = "K$n"
            if ($k -in $alive) { continue }
            if (Test-Path (Join-Path $Base "HOLD-$k")) { continue }
            Get-ChildItem (Join-Path $Base 'jobs\running') -Filter *.json | Where-Object { $_.Name -like "${k}__*" } | ForEach-Object {
                Move-Item $_.FullName (Join-Path $Base "jobs\pending\$($_.Name -replace '^K\d+__', '')") -Force
                Log 'master.log' "Job von $k zurueckgelegt: $($_.Name)"
            }
            Start-Process pwsh -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $Base 'worker.ps1'), '-Copy', $k -WindowStyle Hidden | Out-Null
            Log 'master.log' "Worker $k gestartet"
            Start-Sleep -Seconds 10
        }
    }
    Start-Sleep -Seconds 30
}
Update-Dashboard
Log 'master.log' 'Warteschlange leer'
