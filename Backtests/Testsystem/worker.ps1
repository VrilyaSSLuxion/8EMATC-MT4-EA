param([Parameter(Mandatory)][string]$Copy)
. "$PSScriptRoot\lib.ps1"
$logf = "worker-$Copy.log"
Log $logf 'Start'
while ($true) {
    if (Test-Path (Join-Path $Base 'STOP')) { Log $logf 'STOP-Datei gefunden'; break }
    $next = Get-ChildItem (Join-Path $Base 'jobs\pending') -Filter *.json | Sort-Object Name | Select-Object -First 1
    if (-not $next) { break }
    $runFile = Join-Path $Base "jobs\running\${Copy}__$($next.Name)"
    try { Move-Item $next.FullName $runFile -ErrorAction Stop } catch { Start-Sleep -Milliseconds 300; continue }
    (Get-Item $runFile).LastWriteTime = Get-Date
    Log $logf "Beginne $($next.BaseName)"
    try { Update-Dashboard } catch { Log $logf "Dashboard-Fehler: $_" }
    $res = $null
    try { $res = Invoke-Job $runFile $Copy } catch { Log $logf "Fehler $($next.BaseName): $_" }
    if ($res) {
        Move-Item $runFile (Join-Path $Base "jobs\done\$($next.Name)") -Force
        Log $logf ("Fertig {0}: Netto {1} PF {2} Trades {3} in {4}s{5}" -f $next.BaseName, $res.net, $res.pf, $res.trades, $res.seconds, $(if ($res.stopped) { " (abgebrochen $($res.stopped))" } else { '' }))
    } else {
        # bis zu 2 neue Versuche, danach endgueltig fehlgeschlagen
        $j = Get-Content $runFile -Raw | ConvertFrom-Json
        $tries = if ($j.PSObject.Properties['retries']) { [int]$j.retries } else { 0 }
        if ($tries -lt 2) {
            $j | Add-Member retries ($tries + 1) -Force
            $j | ConvertTo-Json -Depth 5 | Set-Content $runFile -Encoding utf8
            Move-Item $runFile (Join-Path $Base "jobs\pending\$($next.Name)") -Force
            Log $logf "FEHLGESCHLAGEN $($next.BaseName) - neuer Versuch $($tries + 1)"
            Start-Sleep -Seconds 20
        } else {
            Move-Item $runFile (Join-Path $Base "jobs\failed\$($next.Name)") -Force
            Log $logf "FEHLGESCHLAGEN $($next.BaseName) - endgueltig"
        }
    }
    if (Test-Path (Join-Path $Base "STOP-$Copy")) { Log $logf "STOP-$Copy gefunden"; Move-Item (Join-Path $Base "STOP-$Copy") (Join-Path $Base "logs\STOP-$Copy-erledigt") -Force; break }
    try { Update-Dashboard } catch { Log $logf "Dashboard-Fehler: $_" }
}
Log $logf 'Ende'
