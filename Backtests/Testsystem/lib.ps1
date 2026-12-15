# Gemeinsame Funktionen fuer den 8EMATC-v16-Backtest (MT4, "Jeder Tick" aus M1-Daten)
$ErrorActionPreference = 'Stop'
$Base      = $PSScriptRoot
$MT4Root   = 'C:\MT4-Test'
$DashPath  = Join-Path $Base '8EMATC-v16-MT4-Backtest-Live.html'
$ArtPath   = Join-Path $Base 'artifact\8EMATC-v16-MT4-Backtest.html'
$DashTitle = '8EMATC v16 MT4 Backtest'
$DashHead  = '8 EMA Trend Continuation EA v16 &ndash; Backtest MT4 (Gold + BTC)'
$Deposit   = 10000
$DE = [cultureinfo]'de-DE'
$IV = [cultureinfo]::InvariantCulture
$L1 = [Text.Encoding]::Latin1

foreach ($d in 'jobs\pending', 'jobs\running', 'jobs\done', 'jobs\failed', 'results', 'reports', 'logs', 'artifact') {
    New-Item -ItemType Directory -Force (Join-Path $Base $d) | Out-Null
}

$SymName = @{ XAUUSD = 'Gold'; BTCUSD = 'BTC' }
$EAName  = @{ XAUUSD = '8EMATC_GOLD_v16_T'; BTCUSD = '8EMATC_BTC_v16_T' }
$Spread  = @{ XAUUSD = 30; BTCUSD = 1500 }          # Punkte: Gold 0,30 $, BTC 15 $
# Testzeitraum: Gold 100 Tage, BTC nur 74 Tage (fuer BTC gibt es erst ab 27.07.2026 M1-Daten)
$Period  = @{ XAUUSD = @('2026.07.01', '2026.10.09'); BTCUSD = @('2026.07.28', '2026.10.10') }

$EntryModes = [ordered]@{
    '0' = 'Rejection'; '1' = 'Close-Cross'; '2' = 'Kerzenmuster'; '3' = 'Rejection oder Cross'
    '4' = 'Rejection und Muster'; '5' = 'Rejection oder Muster'; '6' = 'alle (Rej. oder Cross oder Muster)'
}

function Log([string]$file, [string]$msg) {
    Add-Content -Path (Join-Path $Base "logs\$file") -Value ("{0:yyyy-MM-dd HH:mm:ss} {1}" -f (Get-Date), $msg)
}

# Grundeinstellungen: alle Schalter aus dem gespeicherten Set "v16-GOLD-M5-1-festes-Lot" (Manager-Stufen,
# BE, Trailing, SL-Halter, Ausgleich, Martingale AUS), dazu Risiko 1 %, SL = ATR x 1,5, TP = CRV 1:3.
# Alle Werte werden bei jedem Test ausdruecklich gesetzt.
function Get-BaseInputs {
    $h = [ordered]@{
        InpTestStopEquityPct = '50'
        InpSignalTf = '0'; InpNewBarOnly = '1'; InpDirMode = '1'; InpEntryMode = '6'
        InpPatHammer = '1'; InpPatShootingStar = '1'; InpPatEngulfing = '1'; InpPatInvHammer = '1'; InpPatHangingMan = '1'
        InpPatPiercing = '1'; InpPatStar = '1'; InpPatHarami = '1'; InpPatMarubozu = '1'; InpPatThreeSoldiers = '1'
        InpAllowBuy = '1'; InpAllowSell = '1'
        InpEntrySlMode = '4'; InpAtrPeriod = '14'; InpAtrSlMult = '1.5'; ATRSL_Mult = '1.5'
        InpEntryTpMode = '1'; InpRiskReward = '3'
        InpLotMode = '1'; InpRiskPercent = '1'; InpFixedLots = '0.1'
        InpMaxTrades = '1'; InpOneTradePerDir = '0'; InpMaxDailyLossPct = '0'; InpMaxSpreadPips = '0'
        Stages_Active = '0'; BE_Active = '0'; TS_Active = '0'
        ATRSL_Mode = '0'; ATRSL_StagesFollow = '1'; ATRSL_StagesLiveATR = '1'; ATRTP_Active = '0'
        SL_UseATR = '0'; TP_UseATR = '0'; SL_Pips = '0'; TP_Pips = '0'; ATR_Timeframe = '5'; ATR_Period = '14'
        StrictSL_Enforce = '0'; StrictSL_CatchUpStages = '0'
        Overshoot_Active = '0'; CandleSL_Active = '0'; EmaSL_Active = '0'; StrictMode_Active = '0'; AbsLevels_Active = '0'
        Pin_Active = '0'; Recover_Active = '0'; ProfitMult_Active = '0'; CloseAll_Active = '0'; CloseAll_SL_Active = '0'
        SingleSL_Active = '0'; SingleTP_Active = '0'; TimeFilter_Active = '0'
        MG_Active = '0'; MG_Mode = '1'; MG_ResetOnLast = '1'; MG_TradeOnlyActive = '0'
        MG_F_StartLot = '0.01'; MG_F_StartMoney = '0'; MG_F_Steps = '10'; MG_F_DefaultMult = '2.34'
        ShowDashboard = '0'; Show_Lines = '0'; InpDrawEntryArrows = '0'
    }
    $h
}

function Get-Reihen {
    $p = Join-Path $Base 'reihen.json'
    if (Test-Path $p) { @(Get-Content $p -Raw | ConvertFrom-Json) } else { @() }
}

function Add-Reihe([string]$Id, [string]$Title, [string]$Period) {
    $list = [System.Collections.ArrayList]@(Get-Reihen | Where-Object { $_.id -ne $Id })
    [void]$list.Add([pscustomobject]@{ id = $Id; title = $Title; period = $Period; created = (Get-Date).ToString('s') })
    ConvertTo-Json @($list) -Depth 4 | Set-Content (Join-Path $Base 'reihen.json') -Encoding utf8
}

function New-Job {
    param([string]$Reihe, [int]$Order, [string]$Label, [string]$Symbol, [string]$Tf, [string]$From, [string]$To,
          $Inputs, [int]$Model = 0, [string]$Note = '')
    $id = '{0}-{1:D3}' -f $Reihe, $Order
    $in = Get-BaseInputs
    if ($Inputs) {
        $pairs = if ($Inputs -is [System.Collections.IDictionary]) { $Inputs.GetEnumerator() } else { $Inputs.PSObject.Properties }
        foreach ($p in $pairs) { $in[$p.Name] = [string]$p.Value }
    }
    if (-not $From) { $From = $Period[$Symbol][0]; $To = $Period[$Symbol][1] }
    $job = [ordered]@{ id = $id; reihe = $Reihe; order = $Order; label = $Label; symbol = $Symbol; tf = $Tf
                       from = $From; to = $To; model = $Model; spread = $Spread[$Symbol]; note = $Note; inputs = $in }
    $job | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $Base "jobs\pending\$id.json") -Encoding utf8
}

# MT4: Einstellungen fuer den Tester in tester\<EA>.ini und tester\job.set (Startkapital im <common>-Block),
# Start ueber job.ini. Die Kopie meldet sich mit einem ungueltigen Konto an und bleibt dadurch OFFLINE:
# kein Live-Handel moeglich, und der Server ueberschreibt die ergaenzte Historie nicht.
function Write-JobFiles($job, [string]$kd) {
    $ea = $EAName[$job.symbol]
    $in = Get-BaseInputs
    foreach ($p in $job.inputs.PSObject.Properties) { $in[$p.Name] = [string]$p.Value }
    $set = [System.Collections.Generic.List[string]]::new()
    foreach ($x in '<common>', 'positions=2', "deposit=$Deposit", 'currency=USD', 'fitnes=0', 'genetic=0', '</common>', '<inputs>') { $set.Add($x) }
    foreach ($k in $in.Keys) { $set.Add("$k=$($in[$k])") }
    $set.Add('</inputs>')
    [IO.File]::WriteAllLines((Join-Path $kd "tester\$ea.ini"), $set)
    [IO.File]::WriteAllLines((Join-Path $kd 'tester\job.set'), $set)
    $ini = @('[Common]', 'Login=1', 'Password=offline', 'Server=RoboForex-DemoPro', 'NewsEnable=false',
             '[Experts]', 'AllowLiveTrading=false', 'AllowDllImport=false',
             '[Tester]', "TestExpert=$ea", 'TestExpertParameters=job.set', "TestSymbol=$($job.symbol)", "TestPeriod=$($job.tf)",
             "TestModel=$($job.model)", "TestSpread=$($job.spread)", 'TestOptimization=false', 'TestDateEnable=true',
             "TestFromDate=$($job.from)", "TestToDate=$($job.to)", "TestReport=reports\$($job.id)", 'TestReplaceReport=true',
             'TestShutdownTerminal=true', 'TestVisualEnable=false')
    [IO.File]::WriteAllLines((Join-Path $kd 'job.ini'), $ini)
}

# ---------------------------------------------------------------- Report lesen (MT4, deutsch)
function Get-Num([string]$s) {
    if ([string]::IsNullOrWhiteSpace($s)) { return $null }
    $x = $s -replace '[\s\u00A0]', ''
    if ($x -match '^(-?\d+(\.\d+)?)') { return [double]::Parse($Matches[1], $IV) }
    $null
}
function Get-Cells([string]$html) {
    @(($html -replace '(?s)<[^>]+>', "`u{1}") -split "`u{1}" | ForEach-Object { [System.Net.WebUtility]::HtmlDecode($_).Trim() } | Where-Object { $_ -ne '' })
}
# Wert in der Zelle nach der ersten Zelle, die mit $label beginnt
function Get-After([string[]]$cells, [string]$label, [int]$skip = 0) {
    for ($i = 0; $i -lt [math]::Min($cells.Count - 1, 600); $i++) {
        if ($cells[$i].StartsWith($label)) { if ($skip -eq 0) { return $cells[$i + 1] } else { $skip-- } }
    }
    $null
}

function Read-Report([string]$htm, $job, [double]$seconds, [string]$copy, [string]$stopped) {
    $t = [IO.File]::ReadAllText($htm, $L1)
    $from = [datetime]::ParseExact($job.from, 'yyyy.MM.dd', $IV)
    $to   = [datetime]::ParseExact($job.to, 'yyyy.MM.dd', $IV)
    $head = $t; $ix = $t.IndexOf('<table', $t.IndexOf('</table>') + 1); if ($ix -gt 0) { $head = $t.Substring(0, $ix) }
    $cells = Get-Cells $head

    $ddTxt = Get-After $cells 'Relativer R'
    $dd = if ($ddTxt -match '^([\d.]+)%') { [double]::Parse($Matches[1], $IV) } else { $null }

    # Auftragstabelle -> Kontokurve, Lots, Monatswerte
    $curve = [System.Collections.Generic.List[object]]::new()
    $maxLot = 0.0; $profits = [System.Collections.Generic.List[double]]::new()
    foreach ($r in [regex]::Matches($t, '(?s)<tr[^>]*>(.*?)</tr>')) {
        $c = @([regex]::Matches($r.Groups[1].Value, '(?s)<td[^>]*>(.*?)</td>') | ForEach-Object { ($_.Groups[1].Value -replace '<[^>]+>', '').Trim() })
        if ($c.Count -lt 8 -or $c[1] -notmatch '^\d{4}\.\d\d\.\d\d \d\d:\d\d$') { continue }
        $time = [datetime]::ParseExact($c[1], 'yyyy.MM.dd HH:mm', $IV)
        $typ = $c[2]; $vol = Get-Num $c[4]
        if ($typ -in 'buy', 'sell' -and $vol -gt $maxLot) { $maxLot = $vol }
        if ($c.Count -ge 10 -and $typ -in 's/l', 't/p', 'close', 'close at stop') {
            $curve.Add(@([long]([datetimeoffset]$time).ToUnixTimeSeconds(), (Get-Num $c[9])))
            $profits.Add([double](Get-Num $c[8]))
        }
    }
    $curve0 = @([long]([datetimeoffset]$from).ToUnixTimeSeconds(), [double]$Deposit)
    $full = [System.Collections.Generic.List[object]]::new(); $full.Add($curve0); foreach ($p in $curve) { $full.Add($p) }

    # Gerade: LR-Korrelation der Kontokurve (Kontostand gegen Trade-Nummer, wie im MT5-Bericht)
    $lr = $null
    if ($full.Count -ge 3) {
        $n = $full.Count; $mx = ($n - 1) / 2.0; $my = 0.0; foreach ($p in $full) { $my += [double]$p[1] }; $my /= $n
        $sxy = 0.0; $sxx = 0.0; $syy = 0.0
        for ($i = 0; $i -lt $n; $i++) { $dx = $i - $mx; $dy = [double]$full[$i][1] - $my; $sxy += $dx * $dy; $sxx += $dx * $dx; $syy += $dy * $dy }
        if ($sxx -gt 0 -and $syy -gt 0) { $lr = [math]::Round($sxy / [math]::Sqrt($sxx * $syy), 2) }
    }

    # Monat fuer Monat
    $months = [System.Collections.Generic.List[object]]::new()
    $m0 = Get-Date -Year $from.Year -Month $from.Month -Day 1 -Hour 0 -Minute 0 -Second 0 -Millisecond 0
    while ($m0 -lt $to) {
        $m1 = $m0.AddMonths(1)
        $s0 = ([datetimeoffset]$m0).ToUnixTimeSeconds(); $s1 = ([datetimeoffset]$m1).ToUnixTimeSeconds()
        $startBal = [double]$Deposit; $endBal = $null
        foreach ($p in $full) { if ($p[0] -lt $s0) { $startBal = $p[1] }; if ($p[0] -lt $s1) { $endBal = $p[1] } }
        if ($null -eq $endBal) { $endBal = $startBal }
        $pct = if ($startBal -gt 0) { ($endBal - $startBal) / $startBal * 100 } else { 0 }
        $months.Add([ordered]@{ m = $m0.ToString('yyyy-MM'); pct = [math]::Round($pct, 2) })
        $m0 = $m1
    }

    $step = [math]::Max(1, [math]::Ceiling($full.Count / 200))
    $thin = [System.Collections.Generic.List[object]]::new()
    for ($k = 0; $k -lt $full.Count; $k += $step) { $thin.Add($full[$k]) }
    if ($thin[-1] -ne $full[-1]) { $thin.Add($full[-1]) }

    $sells = Get-Num (Get-After $cells 'Sell-Positionen'); $buys = Get-Num (Get-After $cells 'Buy-Positionen')
    [ordered]@{
        id = $job.id; reihe = $job.reihe; label = $job.label; symbol = $job.symbol; tf = $job.tf
        from = $job.from; to = $job.to; model = $job.model; spread = $job.spread; note = $job.note; inputs = $job.inputs
        days    = [math]::Round(($to - $from).TotalDays, 1)
        quality = Get-After $cells 'Modellierungsqualit'
        ticks   = Get-Num (Get-After $cells 'Modellierte Ticks')
        mismatch = Get-Num (Get-After $cells 'Fehler in Chartanpassung')
        net     = Get-Num (Get-After $cells 'Nettoprofit gesamt')
        pf      = Get-Num (Get-After $cells 'Profitfaktor')
        dd      = $dd
        exp     = Get-Num (Get-After $cells 'Erwartetes Ergebnis')
        trades  = Get-Num (Get-After $cells 'Anzahl an Trades')
        sells   = $sells; buys = $buys
        winTxt  = Get-After $cells 'Gewonne'
        best    = Get-Num (Get-After $cells 'Gewinntrade')
        worst   = Get-Num (Get-After $cells 'Verlusttrade')
        cw      = Get-Num (Get-After $cells 'Gewinntrades in Folge (')
        cl      = Get-Num (Get-After $cells 'Verlusttrades in Folge (')
        lr      = $lr
        maxLot  = $maxLot
        stopped = $stopped
        curve   = $thin
        months  = $months
        seconds = [math]::Round($seconds)
        copy    = $copy
        finished = (Get-Date).ToString('s')
    }
}

# ---------------------------------------------------------------- Einen Test ausfuehren
function Stop-CopyProcesses([string]$kd) {
    Get-CimInstance Win32_Process -Filter "Name='terminal.exe'" |
        Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($kd + '\', 'OrdinalIgnoreCase') } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -Confirm:$false -ErrorAction SilentlyContinue }
}

function Invoke-Job([string]$jobFile, [string]$copy) {
    $job = Get-Content $jobFile -Raw | ConvertFrom-Json
    $kd = Join-Path $MT4Root $copy
    Stop-CopyProcesses $kd
    # Globale Variablen der Kopie loeschen: der EA merkt sich darin Zustaende je Ticket, und MT4 behaelt sie
    # ueber Testlaeufe hinweg - ohne Loeschen wuerde ein Test vom vorherigen beeinflusst
    $gv = Join-Path $kd 'profiles\gvariables.dat'; if (Test-Path $gv) { Remove-Item $gv -Force }
    Write-JobFiles $job $kd
    $rep = Join-Path $kd "reports\$($job.id).htm"
    if (Test-Path $rep) { Remove-Item $rep -Force }
    # Tester-Log: nur den Teil ab jetzt lesen (Abbruch-Zeile des EA)
    $tlog = Join-Path $kd ("tester\logs\{0:yyyyMMdd}.log" -f (Get-Date))
    $off = if (Test-Path $tlog) { (Get-Item $tlog).Length } else { 0 }
    $start = Get-Date
    $p = Start-Process (Join-Path $kd 'terminal.exe') -ArgumentList '/portable', (Join-Path $kd 'job.ini') -WindowStyle Minimized -PassThru
    if (-not $p.WaitForExit(12 * 3600 * 1000)) { Log "worker-$copy.log" "TIMEOUT $($job.id)" }
    Stop-CopyProcesses $kd
    $secs = ((Get-Date) - $start).TotalSeconds
    if (-not (Test-Path $rep) -or (Get-Item $rep).LastWriteTime -lt $start) { Log "worker-$copy.log" "kein Bericht fuer $($job.id)"; return $null }
    $stopped = $null; $nohist = $false; $nomoney = $null
    foreach ($lf in @($tlog, (Join-Path $kd ("tester\logs\{0:yyyyMMdd}.log" -f (Get-Date))) | Select-Object -Unique)) {
        if (-not (Test-Path $lf)) { continue }
        $fs = [IO.File]::Open($lf, 'Open', 'Read', 'ReadWrite')
        try {
            $o = if ($lf -eq $tlog) { [math]::Min($off, $fs.Length) } else { 0 }
            [void]$fs.Seek($o, 'Begin'); $txt = [IO.StreamReader]::new($fs, $L1).ReadToEnd()
        } finally { $fs.Dispose() }
        if ($txt -match 'TESTSTOP (\d{4}\.\d\d\.\d\d \d\d:\d\d)') { $stopped = $Matches[1] }
        if ($txt -match 'no history data') { $nohist = $true }
        if (-not $nomoney -and $txt -match '(\d{4}\.\d\d\.\d\d \d\d:\d\d):\d\d\s+Tester: not enough money for \w+ ([\d.]+)') { $nomoney = "$($Matches[1]) ($($Matches[2]) Lot)" }
    }
    Copy-Item $rep (Join-Path $Base 'reports') -Force
    $res = Read-Report $rep $job $secs $copy $stopped
    $res['nomoney'] = $nomoney
    # 0 Ticks oder fehlende Historie = keine Kursdaten, das Ergebnis waere wertlos
    if (-not $res.ticks -or $nohist) { Log "worker-$copy.log" "0 Ticks / keine Historie in $($job.id) - nicht gewertet"; return $null }
    $res | ConvertTo-Json -Depth 6 -Compress | Set-Content (Join-Path $Base "results\$($job.id).json") -Encoding utf8
    $res
}

# ---------------------------------------------------------------- Dashboard
function Esc([string]$s) { [System.Net.WebUtility]::HtmlEncode($s) }
function N0($x) { if ($null -eq $x) { '–' } else { ([double]$x).ToString('N0', $DE) } }
function N2($x) { if ($null -eq $x) { '–' } else { ([double]$x).ToString('N2', $DE) } }
function Pct($x, [int]$d = 1) { if ($null -eq $x) { '–' } else { (([double]$x).ToString("+0.$('0' * $d);-0.$('0' * $d);0", $DE)) + ' %' } }
function Fx($x) { ([double]$x).ToString('0.#', $IV) }
function Dur([double]$s) { $ts = [timespan]::FromSeconds($s); if ($ts.TotalHours -ge 1) { '{0}:{1:D2} h' -f [int][math]::Floor($ts.TotalHours), $ts.Minutes } else { '{0}:{1:D2} min' -f $ts.Minutes, $ts.Seconds } }

function Svg-Spark($r) {
    $w = 120; $h = 34
    $c = @($r.curve)
    if ($c.Count -lt 2) { return '<span class=klein>keine Trades</span>' }
    $t0 = ([datetimeoffset][datetime]::ParseExact($r.from, 'yyyy.MM.dd', $IV)).ToUnixTimeSeconds()
    $t1 = ([datetimeoffset][datetime]::ParseExact($r.to, 'yyyy.MM.dd', $IV)).ToUnixTimeSeconds()
    $vals = $c | ForEach-Object { [double]$_[1] }
    $min = [math]::Min(($vals | Measure-Object -Minimum).Minimum, $Deposit)
    $max = [math]::Max(($vals | Measure-Object -Maximum).Maximum, $Deposit)
    if ($max - $min -lt 1) { $max = $min + 1 }
    $pts = foreach ($p in $c) {
        $x = 1 + ($w - 2) * ([double]$p[0] - $t0) / [math]::Max(1, $t1 - $t0)
        $y = 1 + ($h - 2) * (1 - ([double]$p[1] - $min) / ($max - $min))
        '{0},{1}' -f (Fx $x), (Fx $y)
    }
    $yb = 1 + ($h - 2) * (1 - ($Deposit - $min) / ($max - $min))
    $col = if ($vals[-1] -ge $Deposit) { 'var(--up)' } else { 'var(--neg)' }
    "<svg class=spark width=$w height=$h viewBox='0 0 $w $h'><line x1=0 x2=$w y1=$(Fx $yb) y2=$(Fx $yb) stroke='var(--mut)' stroke-dasharray='2 2' stroke-width=0.6 /><polyline fill=none stroke='$col' stroke-width=1.3 points='$($pts -join ' ')' /></svg>"
}

function Svg-Months($r) {
    $ms = @($r.months); $n = $ms.Count
    if ($n -eq 0) { return '' }
    $bw = 8; $gap = 2; $w = $n * ($bw + $gap) + $gap; $h = 44; $mid = $h / 2; $sc = ($mid - 4) / 50
    $o = "<svg class=mb width=$w height=$h viewBox='0 0 $w $h'><line x1=0 x2=$w y1=$mid y2=$mid stroke='var(--grid)' stroke-width=1 />"
    for ($k = 0; $k -lt $n; $k++) {
        $v = [double]$ms[$k].pct; $cv = [math]::Max(-50, [math]::Min(50, $v))
        $x = $gap + $k * ($bw + $gap); $bh = [math]::Abs($cv) * $sc
        $y = if ($cv -ge 0) { $mid - $bh } else { $mid }
        $col = if ($v -ge 0) { 'var(--up)' } else { 'var(--neg)' }
        $o += "<rect x=$(Fx $x) y=$(Fx $y) width=$bw height=$(Fx ([math]::Max(0.8,$bh))) fill='$col'><title>$($ms[$k].m): $(Pct $v)</title></rect>"
        if ([math]::Abs($v) -gt 50) { $ty = if ($v -gt 0) { 7 } else { $h - 1 }; $o += "<text x=$(Fx ($x + $bw / 2)) y=$ty font-size=6 text-anchor=middle fill='var(--fg)'>$([int][math]::Round($v))</text>" }
    }
    $o + '</svg>'
}

# Gesamt-Score 0-100 und Empfehlung
#   Profitfaktor 30 (voll ab PF 1,6) + Rendite/Drawdown 20 (voll ab 3) + Gerade 20 + Monate im Plus 15 + Anzahl Trades 15 (voll ab 100)
#   Netto <= 0 oder abgebrochen: hoechstens 20 Punkte; mehr als die Haelfte vom Gewinn aus 1 Trade: hoechstens 40
function Test-Aborted($r) { [bool]$r.stopped }
function C01([double]$v) { [math]::Max(0.0, [math]::Min(1.0, $v)) }
function Get-Score($r) {
    $net = [double]$r.net; $pf = [double]$r.pf; $dd = [math]::Max(0.5, [double]$r.dd); $trades = [double]$r.trades
    $ms = @($r.months); $neg = @($ms | Where-Object { $_.pct -lt 0 }).Count
    if ($net -le 0 -or (Test-Aborted $r)) {
        $s = [math]::Round(20 * (C01 $pf))
    } else {
        $ret = $net / $Deposit * 100
        $s = 30 * (C01 (($pf - 1) / 0.6)) + 20 * (C01 (($ret / $dd) / 3)) + 20 * (C01 $r.lr) +
             15 * (1 - $neg / [math]::Max(1, $ms.Count)) + 15 * (C01 ($trades / 100))
        $s = [math]::Round($s)
    }
    $txt = if ($s -ge 70 -and $trades -ge 50) { 'empfehlenswert' } elseif ($s -ge 50) { 'weiter testen' } else { 'nicht empfohlen' }
    $lucky = $net -gt 0 -and [double]$r.best -gt 0.5 * $net
    if ($lucky) { $s = [math]::Min($s, 40); $txt = 'nicht empfohlen' }
    $why = if ($lucky) { ' (Gewinn fast nur aus 1 Trade)' } elseif ($net -gt 0 -and $trades -lt 50) { ' (wenige Trades)' } else { '' }
    # Martingale/Leiter: Ergebnis haengt an wenigen grossen Lots - immer deutlich kennzeichnen
    if ([string]$r.inputs.MG_Active -eq '1') {
        $why += ' · ACHTUNG Martingale/Leiter: Max-Lot {0}, Max-DD {1} %' -f ([double]$r.maxLot).ToString('0.##', $DE), ([double]$r.dd).ToString('0', $DE)
        if ($txt -eq 'empfehlenswert' -and [double]$r.dd -ge 40) { $txt = 'weiter testen' }
    }
    $cls = @{ 'empfehlenswert' = 'lang'; 'weiter testen' = 'hedge'; 'nicht empfohlen' = 'kurz' }[$txt]
    [pscustomobject]@{ score = $s; text = $txt + $why; cls = $cls }
}

function Get-JobsByState {
    $all = @()
    foreach ($st in 'pending', 'running', 'done', 'failed') {
        foreach ($f in Get-ChildItem (Join-Path $Base "jobs\$st") -Filter *.json -ErrorAction SilentlyContinue) {
            $copy = $null; $name = $f.BaseName
            if ($st -eq 'running' -and $name -match '^(K\d+)__(.+)$') { $copy = $Matches[1]; $name = $Matches[2] }
            $all += [pscustomobject]@{ state = $st; id = $name; reihe = ($name -replace '-\d+$', ''); copy = $copy; since = $f.LastWriteTime; file = $f.FullName }
        }
    }
    $all
}

function Update-Dashboard {
    $mtx = [System.Threading.Mutex]::new($false, 'Global\EMATCv16MT4Dash')
    try { [void]$mtx.WaitOne(120000) } catch [System.Threading.AbandonedMutexException] { }
    try {
        $jobs = Get-JobsByState
        $script:NrMap = @{}; try { $script:NrMap = Get-Numbering } catch { }
        $results = @{}
        foreach ($f in Get-ChildItem (Join-Path $Base 'results') -Filter *.json -ErrorAction SilentlyContinue) {
            try { $r = Get-Content $f.FullName -Raw | ConvertFrom-Json; $results[$r.id] = $r } catch { }
        }
        $running = @($jobs | Where-Object state -eq 'running')
        $nCopies = @(Get-ChildItem $MT4Root -Directory -Filter 'K*' | Where-Object Name -match '^K\d+$').Count
        $sb = [System.Text.StringBuilder]::new()
        $css = @'
:root{--grid:rgba(0,0,0,.18);--sep:#d23b3b;--bg:#fbfaf7;--fg:#1f1e1c;--mut:#6b6862;--line:#e3dfd6;--acc:#2f6f5e;--card:#fff;--run:#b7791f;--neg:#d23b3b;--up:#1f9d55;--gelb:#b89500}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--grid:rgba(255,255,255,.28);--sep:#e0474c;--bg:#1b1a18;--fg:#ecebe7;--mut:#a09c94;--line:#34322e;--acc:#6fbfa6;--card:#232220;--run:#e0a64a;--neg:#ef6b6b;--up:#3fcf7d;--gelb:#f2d24b;color-scheme:dark}}
:root[data-theme="dark"]{--grid:rgba(255,255,255,.28);--sep:#e0474c;--bg:#1b1a18;--fg:#ecebe7;--mut:#a09c94;--line:#34322e;--acc:#6fbfa6;--card:#232220;--run:#e0a64a;--neg:#ef6b6b;--up:#3fcf7d;--gelb:#f2d24b;color-scheme:dark}
body{background:var(--bg);color:var(--fg);font:14px/1.45 system-ui,Segoe UI,sans-serif;margin:0;padding:16px}
h1{font-size:20px;margin:0 0 4px}.note{color:var(--mut);font-size:12px;margin:2px 0 6px}
section{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:10px 12px;margin:10px 0}
section.run{border-color:var(--run)}section.wait{opacity:.6}
.kopf{display:flex;gap:8px;align-items:baseline;flex-wrap:wrap}.wo{color:var(--mut);font-size:12px}
.badge{font-size:11px;font-weight:700;padding:1px 6px;border-radius:4px;border:1px solid var(--line)}
section.run .badge{color:var(--run);border-color:var(--run)}section.done .badge{color:var(--acc);border-color:var(--acc)}
.track{height:6px;background:var(--line);border-radius:3px;margin:6px 0 2px}.fill{height:6px;background:var(--acc);border-radius:3px}
section.run .fill{background:var(--run)}
table{width:100%;border-collapse:collapse;font-size:11px;margin-top:4px}
th,td{border-right:1px solid var(--grid);padding:2px 5px;white-space:nowrap;border-bottom:1px solid var(--grid);text-align:left}
.tw{overflow-x:auto}.sp{width:124px;padding:2px 4px}.spark{display:block}.n{text-align:right;font-variant-numeric:tabular-nums}
tr.neg td.n:nth-child(5){color:var(--neg)}
td.gr,th.gr{border-left:2px solid var(--sep)}tr.kopfz th{border-bottom:2px solid var(--sep)}td.sp,th.mi,td.mi{text-align:center}
.zr{font-weight:400;font-size:9px}.klein{font-size:9px;color:var(--mut)}.mb{display:block;margin:0 auto}
th{font-size:10px;color:var(--mut);font-weight:600;vertical-align:bottom}.hedge{color:var(--gelb);font-weight:600}.lang{color:var(--up);font-weight:600}.kurz{color:var(--neg);font-weight:600}
a{color:inherit}ul.lauf{margin:4px 0;padding-left:18px;font-size:12px}
'@
        [void]$sb.Append("<h1>$DashHead</h1>")
        [void]$sb.Append("<p class=note><b>Score</b> 0&ndash;100 = Profitfaktor 30 (voll ab 1,6) + Rendite/Drawdown 20 (voll ab 3) + Gerade 20 + Monate im Plus 15 + Anzahl Trades 15 (voll ab 100); Netto im Minus oder abgebrochen = hoechstens 20; mehr als die Haelfte vom Gewinn aus 1 Trade = hoechstens 40 &middot; <span class=lang>empfehlenswert</span> ab 70 Punkten und mindestens 50 Trades, <span class=hedge>weiter testen</span> ab 50, sonst <span class=kurz>nicht empfohlen</span> &middot; sortiert nach Score &middot; <b>Nr.</b> = feste Testnummer, die Set-Datei heisst genauso (Ordner MQL4\Presets\8EMATC-v16-ALLE-Tests-nummeriert und Projektordner)</p>")
        [void]$sb.Append("<p class=note>Stand $((Get-Date).ToString('dd.MM.yyyy HH:mm:ss')) &middot; laedt jede Minute neu &middot; MT4 Strategietester (Build 1492), Modell &bdquo;Jeder Tick&ldquo; aus M1-Daten (Modellierungsqualitaet 90 %) &middot; Historie: RoboForex-DemoPro, Luecken aus RoboForex-MT5 ergaenzt (gleiche Kurse) &middot; Gold 01.07.&ndash;09.10.2026 (100 Tage), BTC 28.07.&ndash;10.10.2026 (74 Tage, vorher keine M1-Daten) &middot; fester Spread Gold 30 Punkte (0,30 $), BTC 1500 Punkte (15 $) &middot; Startkapital $(N0 $Deposit) $ &middot; Grundeinstellung: Risiko 1 % je Trade, SL = ATR(14) x 1,5, TP = CRV 1:3, max. 1 Trade offen, Richtung nur aus EMA8 (InpDirMode 1), alle 10 Kerzenmuster an, Manager-Stufen/BE/Trailing/SL-Halten/Martingale aus, globale Variablen vor jedem Test geloescht &middot; Abbruch, sobald die Equity unter 50 % vom Startkapital faellt &middot; Gerade = LR-Korrelation der Kontokurve &middot; CL/CW = Verluste/Gewinne in Folge &middot; Monat fuer Monat: Skala fest -50 bis +50 % &middot; Klick auf einen Test = MT4-Originalbericht &middot; bis zu $nCopies Tests laufen gleichzeitig (Kopien K1&ndash;K$nCopies, offline)</p>")
        if ($running.Count -gt 0) {
            [void]$sb.Append("<p class=note><b>Gerade laufen $($running.Count) Tests:</b></p><ul class=lauf>")
            foreach ($rj in $running | Sort-Object copy) {
                $lbl = $rj.id
                try { $lbl = (Get-Content $rj.file -Raw | ConvertFrom-Json).label } catch { }
                [void]$sb.Append("<li>$($rj.copy): $(Esc $lbl) &middot; seit $(Dur ((Get-Date) - $rj.since).TotalSeconds)</li>")
            }
            [void]$sb.Append('</ul>')
        } else { [void]$sb.Append('<p class=note>Gerade laeuft kein Test.</p>') }

        $reihen = @(Get-Reihen); [array]::Reverse($reihen)
        foreach ($rh in $reihen) {
            $rj = @($jobs | Where-Object reihe -eq $rh.id)
            $rr = @($results.Values | Where-Object reihe -eq $rh.id)
            $nRun = @($rj | Where-Object state -eq 'running').Count
            $nPend = @($rj | Where-Object state -eq 'pending').Count
            $nFail = @($rj | Where-Object state -eq 'failed').Count
            $total = $rj.Count; $done = $rr.Count
            $cls = if ($nRun -gt 0) { 'run' } elseif ($nPend -eq 0 -and $total -gt 0) { 'done' } else { 'wait' }
            $badge = @{ run = 'laeuft'; done = 'fertig'; wait = 'wartet' }[$cls]
            $pctDone = if ($total) { [math]::Round(100 * ($done + $nFail) / $total) } else { 0 }
            $eta = ''
            if ($nPend + $nRun -gt 0 -and $done -gt 0) {
                $avg = ($rr | Measure-Object seconds -Average).Average
                $par = [math]::Max(1, [math]::Max($nRun, @($running).Count))
                $eta = " &middot; noch ca. $(Dur ($avg * ($nPend + $nRun * 0.5) / $par))"
            }
            [void]$sb.Append("<section class=$cls><div class=kopf><span class=badge>$badge</span><b>$(Esc $rh.title)</b><span class=wo>$(Esc $rh.period)</span></div>")
            [void]$sb.Append("<div class=track><div class=fill style='width:$pctDone%'></div></div><p class=note>$done von $total fertig")
            if ($nFail) { [void]$sb.Append(" &middot; $nFail fehlgeschlagen") }
            [void]$sb.Append("$eta</p>")
            if ($rr.Count -gt 0) {
                [void]$sb.Append("<div class=tw><table><tr class=kopfz><th>Nr.</th><th>Test</th><th class=gr>Score</th><th>Empfehlung</th><th class=gr>Netto $</th><th>PF</th><th>Max-DD</th><th>Rendite</th><th>je Monat</th><th>$/Tag</th><th>%/Tag</th><th class=gr>Trades</th><th>Trades/Tag</th><th>Richtung</th><th>CL</th><th>CW</th><th>Erw. $/Trade</th><th>Max Lot</th><th>Bester $</th><th>Schlechtester $</th><th>Gerade</th><th class='gr mi'>Verlauf</th><th class='gr mi'>Monat fuer Monat<br><span class=zr>Skala fest -50 bis +50 %</span></th><th class='gr mi'>Monate<br>im Minus</th><th class=gr>Dauer</th></tr>")
                $k = 0
                foreach ($r in $rr | Sort-Object @{ e = { (Get-Score $_).score }; Descending = $true }, @{ e = { [double]$_.net }; Descending = $true }) {
                    $k++
                    $net = [double]$r.net; $days = [math]::Max(1, [double]$r.days)
                    $ret = $net / $Deposit * 100
                    $dir = if ($r.buys -gt 0 -and $r.sells -gt 0) { '<span class=hedge>Hedge</span>' } elseif ($r.buys -gt 0) { '<span class=lang>nur Long</span>' } elseif ($r.sells -gt 0) { '<span class=kurz>nur Short</span>' } else { '–' }
                    $mm = @($r.months); $neg = @($mm | Where-Object { $_.pct -lt 0 }).Count
                    $negCls = if ($neg -eq 0) { 'lang' } else { 'kurz' }
                    $rowCls = if ($net -lt 0) { ' class=neg' } else { '' }
                    $sc = Get-Score $r
                    $lbl = Esc $r.label; if ($r.note) { $lbl += "<br><span class=klein>$(Esc $r.note)</span>" }
                    [void]$sb.Append("<tr$rowCls><td class=n><b>$($NrMap[$r.id])</b></td><td><a href='reports/$($r.id).htm'>$lbl</a></td><td class='n gr'><b>$($sc.score)</b></td><td><span class=$($sc.cls)>$(Esc $sc.text)</span></td>")
                    $sub = "in $([int]$days) Tagen"
                    $cvx = @($r.curve); $toX = ([datetimeoffset][datetime]::ParseExact($r.to, 'yyyy.MM.dd', $IV)).ToUnixTimeSeconds()
                    if (-not $r.stopped -and $cvx.Count -gt 1 -and [long]$cvx[-1][0] -lt $toX - 14 * 86400) {
                        $why2 = if ($r.nomoney) { "kein Geld fuer die naechste Stufe ab $($r.nomoney)" } elseif ([string]$r.inputs.MG_Active -eq '1') { 'vermutlich kein Geld fuer die naechste Martingale-Stufe' } else { 'keine Signale mehr' }
                        $sub = "<b class=kurz>letzter Trade am $([datetimeoffset]::FromUnixTimeSeconds([long]$cvx[-1][0]).ToString('dd.MM.'))</b> ($why2)"
                    }
                    if ($r.stopped) { $sub = "<b class=kurz>abgebrochen am $(([datetime]::ParseExact($r.stopped, 'yyyy.MM.dd HH:mm', $IV)).ToString('dd.MM.'))</b> (Verlust ueber $(if ($r.inputs.InpTestStopEquityPct) { 100 - [double]$r.inputs.InpTestStopEquityPct } else { 50 }) %)" }
                    [void]$sb.Append("<td class='n gr'>$(N0 $net)<br><span class=klein>$sub</span></td><td class=n>$(N2 $r.pf)</td><td class=n>$((([double]$r.dd).ToString('0.0',$DE))) %</td>")
                    [void]$sb.Append("<td class=n>$(Pct $ret)</td><td class=n>$(Pct ($ret / $days * 30))</td><td class=n>$(([double]($net / $days)).ToString('+0;-0;0',$DE))</td><td class=n>$(Pct ($ret / $days) 2)</td>")
                    [void]$sb.Append("<td class='n gr'>$(N0 $r.trades)<br><span class=klein>B $(N0 $r.buys) / S $(N0 $r.sells)</span></td><td class=n><b>$(([double]$r.trades / $days).ToString('0.0', $DE))</b></td><td>$dir</td><td class=n>$(N0 $r.cl)</td><td class=n>$(N0 $r.cw)</td>")
                    [void]$sb.Append("<td class=n>$(N2 $r.exp)</td><td class=n>$(N2 $r.maxLot)</td><td class=n>$(N0 $r.best)</td><td class=n>$(N0 $r.worst)</td><td class=n>$(N2 $r.lr)</td>")
                    [void]$sb.Append("<td class='sp gr'>$(Svg-Spark $r)</td><td class='sp gr'>$(Svg-Months $r)</td><td class='n gr'><span class=$negCls>$neg von $($mm.Count)</span></td><td class='n gr'>$(Dur $r.seconds)<br><span class=klein>$($r.copy) &middot; $(Esc $r.quality)</span></td></tr>")
                }
                [void]$sb.Append('</table></div>')
            }
            [void]$sb.Append('</section>')
        }
        try { [void]$sb.Append((Get-Top5Html)) } catch { }
        $content = $sb.ToString()
        $utf8 = [Text.UTF8Encoding]::new($false)
        $local = "<!doctype html><html lang=de><head><meta charset=utf-8><meta http-equiv=refresh content=60><meta name=viewport content='width=device-width,initial-scale=1'><title>$DashTitle</title><style>$css</style></head><body>" + $content + '</body></html>'
        [IO.File]::WriteAllText("$DashPath.tmp", $local, $utf8)
        Move-Item "$DashPath.tmp" $DashPath -Force
        $art = "<title>$DashTitle</title><style>$css</style>" + ($content -replace "<a href='reports/[^']+'>(.*?)</a>", '$1' -replace 'laedt jede Minute neu', 'wird regelmaessig von Claude aktualisiert' -replace ' &middot; Klick auf einen Test = MT4-Originalbericht', '')
        [IO.File]::WriteAllText($ArtPath, $art, $utf8)
    } finally { $mtx.ReleaseMutex(); $mtx.Dispose() }
}

# ---------------------------------------------------------------- Testreihen anlegen
function New-Stage1 {
    Add-Reihe 'S1' 'Stufe 1: jede Einstiegslogik EINZELN (7 Modi x Gold/BTC x M1/M5/M15/M30/H1)' 'Gold 01.07.-09.10.2026 (100 Tage) / BTC 28.07.-10.10.2026 (74 Tage)'
    $o = 0
    foreach ($tf in 'M5', 'M15', 'M30', 'H1', 'M1') {
        foreach ($m in $EntryModes.Keys) {
            foreach ($sym in 'XAUUSD', 'BTCUSD') {
                $o++
                New-Job -Reihe 'S1' -Order $o -Label "$($SymName[$sym]) $tf · $m $($EntryModes[$m])" -Symbol $sym -Tf $tf -Inputs @{ InpEntryMode = $m }
            }
        }
    }
}

function Get-Results([string]$reihe) {
    @(Get-ChildItem (Join-Path $Base 'results') -Filter "$reihe-*.json" -ErrorAction SilentlyContinue | ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json })
}

# Stufe 2: die 5 besten je Symbol aus Stufe 1 (Score, mind. 40 Trades) mit anderen CRV, Martingale und Leiter
function Get-TopCandidates([string]$sym, [int]$n, [int]$minTrades, [string[]]$reihen) {
    $all = @(); foreach ($rh in $reihen) { $all += Get-Results $rh }
    @($all | Where-Object { $_.symbol -eq $sym -and [double]$_.trades -ge $minTrades } |
        Sort-Object @{ e = { (Get-Score $_).score }; Descending = $true }, @{ e = { [double]$_.net }; Descending = $true } |
        & { begin { $seen = @{} } process { $k = '{0}|{1}|{2}' -f $_.tf, $_.net, $_.trades; if (-not $seen[$k]) { $seen[$k] = 1; $_ } } } | Select-Object -First $n)
}
function New-Stage2 {
    Add-Reihe 'S2' 'Stufe 2: die 5 besten je Symbol aus Stufe 1 (Score, mind. 40 Trades) mit CRV 1:1/1:2/1:5/1:7/1:10, Martingale 10 Stufen x2,34 und x1,618, Leiter 10 und 15 Stufen x1,167 (CRV 1:3 steht in Stufe 1)' 'gleicher Zeitraum wie Stufe 1'
    $o = 0
    $mg = [ordered]@{
        'Martingale 10 St. x2,34'  = @{ InpLotMode = '3'; MG_Active = '1'; MG_Mode = '1'; MG_F_StartLot = '0.05'; MG_F_Steps = '10'; MG_F_DefaultMult = '2.34'; MG_ResetOnLast = '1' }
        'Martingale 10 St. x1,618' = @{ InpLotMode = '3'; MG_Active = '1'; MG_Mode = '1'; MG_F_StartLot = '0.05'; MG_F_Steps = '10'; MG_F_DefaultMult = '1.618'; MG_ResetOnLast = '1' }
        'Leiter 10 St. x1,167'     = @{ InpLotMode = '3'; MG_Active = '1'; MG_Mode = '1'; MG_F_StartLot = '0.2'; MG_F_Steps = '10'; MG_F_DefaultMult = '1.167'; MG_ResetOnLast = '1' }
        'Leiter 15 St. x1,167'     = @{ InpLotMode = '3'; MG_Active = '1'; MG_Mode = '1'; MG_F_StartLot = '0.2'; MG_F_Steps = '15'; MG_F_DefaultMult = '1.167'; MG_ResetOnLast = '1' }
    }
    # Gold zuerst: die Gold-Tests dauern am laengsten
    foreach ($sym in 'XAUUSD', 'BTCUSD') {
        foreach ($c in Get-TopCandidates $sym 5 40 @('S1')) {
            $lbl0 = $c.label
            foreach ($rr in '1', '2', '5', '7', '10') {
                $o++; $in = @{}; foreach ($p in $c.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }; $in['InpRiskReward'] = $rr
                New-Job -Reihe 'S2' -Order $o -Label "$lbl0 · CRV 1:$rr" -Symbol $sym -Tf $c.tf -Inputs $in
            }
            foreach ($k in $mg.Keys) {
                $o++; $in = @{}; foreach ($p in $c.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }; foreach ($x in $mg[$k].Keys) { $in[$x] = $mg[$k][$x] }
                New-Job -Reihe 'S2' -Order $o -Label "$lbl0 · $k (Start $(if ($k -like 'Leiter*') { '0,2' } else { '0,05' }) Lot)" -Symbol $sym -Tf $c.tf -Inputs $in
            }
        }
    }
}

# Stufe 3: Gegenprobe der 10 besten aus Stufe 1+2 (mind. 50 Trades) auf einem Zeitraum, den sie nicht kannten
function New-Stage3 {
    Add-Reihe 'S3' 'Stufe 3: GEGENPROBE der 10 besten aus Stufe 1+2 (Score, mind. 50 Trades) auf einem unbekannten Zeitraum davor' 'Gold 18.02.-29.05.2026 (100 Tage, M1-Daten) / BTC 18.04.-27.07.2026 (100 Tage, Ticks aus M5 - ungenauer)'
    $all = Get-SearchResults
    $top = @($all | Where-Object { [double]$_.trades -ge 50 } | Sort-Object @{ e = { (Get-Score $_).score }; Descending = $true }, @{ e = { [double]$_.net }; Descending = $true } | Select-Object -First 10)
    $o = 0
    foreach ($r in $top) {
        $o++
        if ($r.symbol -eq 'XAUUSD') { New-Job -Reihe 'S3' -Order $o -Label "$($r.label) · Gegenprobe" -Symbol $r.symbol -Tf $r.tf -From '2026.02.18' -To '2026.05.29' -Inputs $r.inputs -Note "vorher ($($r.id)): Netto $(N0 $r.net) $, PF $(N2 $r.pf), Score $((Get-Score $r).score)" }
        else { New-Job -Reihe 'S3' -Order $o -Label "$($r.label) · Gegenprobe" -Symbol $r.symbol -Tf $r.tf -From '2026.04.18' -To '2026.07.27' -Inputs $r.inputs -Note "Ticks aus M5 · vorher ($($r.id)): Netto $(N0 $r.net) $, PF $(N2 $r.pf), Score $((Get-Score $r).score)" }
    }
}


# ---------------------------------------------------------------- Die 5 besten Einstellungen
# Regeln: mind. 50 Trades, nicht abgebrochen, nicht vorzeitig stehen geblieben, Martingale/Leiter nur mit Max-DD unter 40 %,
# identische Ergebnisse nur einmal; Reihenfolge nach Score, dann Netto. Nur Stufe 1+2 (Stufe 3 ist die Gegenprobe).
function Get-Top5 {
    $all = Get-SearchResults
    $seen = @{}
    @($all | Where-Object {
            $cv = @($_.curve); $toX = ([datetimeoffset][datetime]::ParseExact($_.to, 'yyyy.MM.dd', $IV)).ToUnixTimeSeconds()
            [double]$_.trades -ge 50 -and -not $_.stopped -and -not ($cv.Count -gt 1 -and [long]$cv[-1][0] -lt $toX - 14 * 86400) -and
            -not ([string]$_.inputs.MG_Active -eq '1' -and [double]$_.dd -ge 40)
        } | Sort-Object @{ e = { (Get-Score $_).score }; Descending = $true }, @{ e = { [double]$_.net }; Descending = $true } |
        ForEach-Object { $k = '{0}|{1}|{2}|{3}' -f $_.symbol, $_.tf, $_.net, $_.trades; if (-not $seen[$k]) { $seen[$k] = 1; $_ } } | Select-Object -First 5)
}
function Get-SetName($r, [int]$rank) {
    $sym = @{ XAUUSD = 'GOLD'; BTCUSD = 'BTC' }[$r.symbol]
    $mode = @{ '0' = 'Rejection'; '1' = 'Cross'; '2' = 'Kerzenmuster'; '3' = 'RejOderCross'; '4' = 'RejUndMuster'; '5' = 'RejOderMuster'; '6' = 'Alle' }[[string]$r.inputs.InpEntryMode]
    $mm = if ([string]$r.inputs.MG_Active -eq '1') { if ([double]$r.inputs.MG_F_DefaultMult -lt 1.3) { "Leiter$($r.inputs.MG_F_Steps)-Start$($r.inputs.MG_F_StartLot)" } else { "Martingale$($r.inputs.MG_F_Steps)x$($r.inputs.MG_F_DefaultMult)" } } else { 'Risiko1Pz' }
    $ex = ''
    if ([string]$r.inputs.InpDirMode -eq '0') { $ex += '-Filter' }
    if ($r.inputs.PSObject.Properties['InpEmaPeriod'] -and [string]$r.inputs.InpEmaPeriod -ne '8') { $ex += "-EMA$($r.inputs.InpEmaPeriod)" }
    if ([string]$r.inputs.Stages_Active -eq '1') { $ex += '-Stufen' }
    if ($r.inputs.PSObject.Properties['InpRequireBreakConfirm'] -and [string]$r.inputs.InpRequireBreakConfirm -eq '1') { $ex += '-Bestaetigung' }
    $lot = if ([string]$r.inputs.InpLotMode -eq '0') { "Lot$($r.inputs.InpFixedLots)" } elseif ([string]$r.inputs.MG_Active -eq '1') { $mm } else { "Risiko$($r.inputs.InpRiskPercent)Pz" }
    ('{0}-{1}-{2}-{3}{4}-SL{5}-CRV{6}-{7}.set' -f $rank, $sym, $r.tf, $mode, $ex, $r.inputs.InpAtrSlMult, $r.inputs.InpRiskReward, $lot) -replace '[^\w.\-]', '_'
}
# .set fuer den Live-Einsatz: alle Test-Einstellungen ausser der Backtest-Abbruchregel und den Anzeige-Schaltern
function Get-SetLines($r, [int]$nr = 0) {
    $in = Get-BaseInputs
    foreach ($p in $r.inputs.PSObject.Properties) { $in[$p.Name] = [string]$p.Value }
    foreach ($k in 'InpTestStopEquityPct', 'ShowDashboard', 'Show_Lines', 'InpDrawEntryArrows') { $in.Remove($k) }
    # Magic-Nummer endet auf die Set-Nummer (Gold 803xxxx, BTC 801xxxx), damit mehrere Sets parallel auf einem Konto laufen koennen
    if ($nr -gt 0) {
        $baseMagic = @{ XAUUSD = 803; BTCUSD = 801 }[$r.symbol]
        $in['InpMagic'] = [string]($baseMagic * 10000 + $nr)
        $in['InpComment'] = ('8EMATC_{0}_{1}' -f @{ XAUUSD = 'GOLD'; BTCUSD = 'BTC' }[$r.symbol], $nr)
    }
    @($in.Keys | ForEach-Object { "$_=$($in[$_])" })
}
# Hochrechnung auf 30 % in 30 Tagen: Gewinn und Drawdown wachsen bei festem Risiko etwa im gleichen Verhaeltnis wie die Lotgroesse
function Get-Monthly($r) { [double]$r.net / $Deposit * 100 / [math]::Max(1, [double]$r.days) * 30 }
function Get-ScaleCells($r) {
    $m = Get-Monthly $r
    if ($m -le 0) { return "<td class='n gr'>$(Pct $m)</td><td class=n>&ndash;</td><td class=n>&ndash;</td>" }
    $f = 30 / $m
    $dd = [double]$r.dd * $f
    $mg = [string]$r.inputs.MG_Active -eq '1'
    $ddTxt = if ($mg) { "<span class=hedge>nicht linear</span>" } elseif ($dd -ge 50) { "<span class=kurz>ca. $($dd.ToString('0',$DE)) %</span>" } else { "ca. $($dd.ToString('0',$DE)) %" }
    $fTxt = if ($f -le 1) { "<span class=lang>schon erreicht</span>" } else { "x$($f.ToString('0.0',$DE))" + $(if (-not $mg) { "<br><span class=klein>Risiko $(([math]::Max(1,[double]$r.inputs.InpRiskPercent) * $f).ToString('0.0',$DE)) %</span>" } else { '' }) }
    "<td class='n gr'>$(Pct $m)</td><td class=n>$fTxt</td><td class=n>$ddTxt</td>"
}
# Ergebnis der Gegenprobe (S3V/S3) zu einem Such-Ergebnis
function Get-OosCell($r) {
    $o = @(@(Get-Results 'S3V') + @(Get-Results 'S3') | Where-Object { $_.note -match "\($([regex]::Escape($r.id))\)" })
    if ($o.Count -eq 0) { return '<span class=klein>noch nicht geprueft</span>' }
    $x = $o[0]
    $ok = [double]$x.net -gt 0 -and [double]$x.pf -ge 1.1 -and -not $x.stopped
    $txt = if ($x.stopped) { "abgebrochen $(([datetime]::ParseExact($x.stopped,'yyyy.MM.dd HH:mm',$IV)).ToString('dd.MM.'))" } else { "$(N0 $x.net) $, PF $(N2 $x.pf), DD $(([double]$x.dd).ToString('0',$DE)) %" }
    if ($ok) { "<span class=lang>bestanden</span><br><span class=klein>$txt</span>" } else { "<span class=kurz>NICHT bestanden</span><br><span class=klein>$txt</span>" }
}
function Get-Top5Html {
    $top = Get-Top5
    if ($top.Count -eq 0) { return '' }
    $h = "<section class=done><div class=kopf><span class=badge>Top 5</span><b>Die 5 besten Einstellungen (Stufe 1+2)</b><span class=wo>mind. 50 Trades, nicht abgebrochen, Martingale/Leiter nur mit Max-DD unter 40 %, sortiert nach Score &middot; noch NICHT auf unbekanntem Zeitraum geprueft (das macht Stufe 3)</span></div>"
    $h += "<div class=tw><table><tr class=kopfz><th>Rang</th><th>Nr.</th><th>Einstellung</th><th class=gr>Symbol</th><th>TF</th><th>Einstieg</th><th>CRV</th><th>Lot</th><th class=gr>Score</th><th>Netto $</th><th>PF</th><th>Max-DD</th><th>Trades</th><th>Gerade</th><th class=gr>Rendite<br>je 30 Tage</th><th>Faktor fuer<br>30 %/Monat</th><th>Max-DD dann<br>(geschaetzt)</th><th class='gr mi'>Verlauf</th><th class=gr>Gegenprobe<br>(unbekannter Zeitraum)</th><th class=gr>Set-Datei</th></tr>"
    $i = 0
    foreach ($r in $top) {
        $i++
        $lot = if ([string]$r.inputs.MG_Active -eq '1') { "<span class=hedge>$(if ([double]$r.inputs.MG_F_DefaultMult -lt 1.3) { 'Leiter' } else { 'Martingale' }) $($r.inputs.MG_F_Steps) St. x$(([double]$r.inputs.MG_F_DefaultMult).ToString('0.###',$DE)), Start $(([double]$r.inputs.MG_F_StartLot).ToString('0.##',$DE)), max. $(([double]$r.maxLot).ToString('0.##',$DE))</span>" } else { 'Risiko 1 % (mind. 0,1)' }
        $h += "<tr><td class=n>$i</td><td class=n><b>$($NrMap[$r.id])</b></td><td><a href='reports/$($r.id).htm'>$(Esc $r.label)</a></td><td class=gr>$($SymName[$r.symbol])</td><td>$($r.tf)</td><td>$(Esc $EntryModes[[string]$r.inputs.InpEntryMode])</td><td>1:$($r.inputs.InpRiskReward)</td><td>$lot</td>"
        $h += "<td class='n gr'><b>$((Get-Score $r).score)</b></td><td class=n>$(N0 $r.net)</td><td class=n>$(N2 $r.pf)</td><td class=n>$((([double]$r.dd).ToString('0.0',$DE))) %</td><td class=n>$(N0 $r.trades)<br><span class=klein>$(([double]$r.trades / [math]::Max(1,[double]$r.days)).ToString('0.0',$DE))/Tag</span></td><td class=n>$(N2 $r.lr)</td>$(Get-ScaleCells $r)<td class='sp gr'>$(Svg-Spark $r)</td><td class=gr>$(Get-OosCell $r)</td><td class='gr klein'>$(Esc (Get-NrSetName $r $NrMap[$r.id]))</td></tr>"
    }
    $h + "</table></div><p class=note>Gespeichert als .set (Original-EA <b>8EMATC_EA_GOLD_v16.00</b> bzw. <b>_BTC_</b>, ohne die Backtest-Abbruchregel) im MT4-Ordner MQL4\Presets und im Projektordner, jeweils im Unterordner <b>8EMATC-v16-Beste-5-&lt;Datum_Uhrzeit&gt;</b>. Die Tabelle hier ist immer der aktuelle Stand, die Dateien der Stand zum Zeitpunkt des Speicherns.</p></section>"
}

# Stufe 4A: Suche fuer BTC M5/M15 mit dem Ziel 2-5 Trades pro Tag
function New-Stage4A {
    Add-Reihe 'S4' 'Stufe 4A: SUCHE BTC M5/M15 fuer 2-5 Trades/Tag - Richtung (nur EMA8 / volle Filterkette) x Einstieg (Rejection, Muster, Rej.+Muster, Rej. oder Muster) x Stop (1,5 / 3 x ATR) x CRV (1:1,5 / 1:3)' 'BTC 28.07.-10.10.2026 (74 Tage, M1-Daten)'
    $o = 0
    foreach ($tf in 'M15', 'M5') {
        foreach ($dir in '1', '0') {
            foreach ($m in '4', '5', '2', '0') {
                foreach ($sl in '1.5', '3') {
                    foreach ($rr in '1.5', '3') {
                        $o++
                        $dn = @{ '1' = 'nur EMA8'; '0' = 'Filterkette' }[$dir]
                        New-Job -Reihe 'S4' -Order $o -Label ("BTC $tf · $m $($EntryModes[$m]) · $dn · SL {0}xATR · CRV 1:{1}" -f ($sl -replace '\.', ','), ($rr -replace '\.', ',')) -Symbol 'BTCUSD' -Tf $tf `
                            -Inputs @{ InpDirMode = $dir; InpEntryMode = $m; InpAtrSlMult = $sl; ATRSL_Mult = $sl; InpRiskReward = $rr }
                    }
                }
            }
        }
    }
}


# Alle Such-Ergebnisse (alles ausser der Gegenprobe S3)
function Get-SearchResults {
    @(Get-ChildItem (Join-Path $Base 'results') -Filter '*.json' -ErrorAction SilentlyContinue | Where-Object { $_.BaseName -notlike 'S3*' } |
        ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json })
}

# Stufe 4C: einzelne Filter und Einstiegsdetails nacheinander ausprobieren
function Get-S4CVariants([string]$tf) {
    $tfn = @{ M5 = '5'; M15 = '15'; H1 = '60' }[$tf]
    [ordered]@{
        'Basis (nur EMA8)'                 = @{}
        'nur HTF-Filter H4 EMA200'         = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '1'; InpUseHtfFilter = '1'; InpHtfTf = '240'; InpMinAlignedTfs = '1' }
        'nur HTF-Filter H1 EMA200'         = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '1'; InpUseHtfFilter = '1'; InpHtfTf = '60'; InpMinAlignedTfs = '1' }
        'nur Trendfilter H1/H4 EMA20/50'   = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '0'; InpUseHtfFilter = '0'; InpMinAlignedTfs = '1' }
        'nur Marktstruktur HH/HL'          = @{ InpDirMode = '0'; InpUseStructure = '1'; InpTrendFilterMode = '1'; InpUseHtfFilter = '0'; InpMinAlignedTfs = '1' }
        'strenge Ausrichtung 3 TF'         = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '1'; InpUseHtfFilter = '0'; InpMinAlignedTfs = '3' }
        'Bestaetigungskerze abwarten'      = @{ InpRequireBreakConfirm = '1' }
        'Kerzenfarbe passend'              = @{ InpColorMode = '1' }
        'Manager-Stufen (BE/Teilschluss/TS) an' = @{ Stages_Active = '1'; ATR_Timeframe = $tfn; InpRiskReward = '3' }
        'Gegensignal schliesst'            = @{ InpCloseOnOpp = '1' }
        'EMA21 statt EMA8'                 = @{ InpEmaPeriod = '21' }
        'Muster ohne EMA-Beruehrung'       = @{ InpPatternMustTouchEma = '0' }
    }
}
function New-Stage4C {
    Add-Reihe 'S4C' 'Stufe 4C: SUCHE - einzelne Filter und Einstiegsdetails (HTF-, Trend-, Struktur-Filter, Ausrichtung, Bestaetigung, Kerzenfarbe, Manager-Stufen, Gegensignal, EMA21, Muster ohne EMA-Beruehrung) - Grundwerte SL 2 x ATR, CRV 1:2' 'BTC 28.07.-10.10.2026 (74 Tage) / Gold 01.07.-09.10.2026 (100 Tage)'
    $o = 0
    foreach ($tf in 'M15', 'M5') {
        foreach ($m in '5', '4') {
            $vs = Get-S4CVariants $tf
            foreach ($k in $vs.Keys) {
                $o++; $in = @{ InpEntryMode = $m; InpAtrSlMult = '2'; ATRSL_Mult = '2'; InpRiskReward = '2' }; foreach ($x in $vs[$k].Keys) { $in[$x] = $vs[$k][$x] }
                New-Job -Reihe 'S4C' -Order $o -Label "BTC $tf · $m $($EntryModes[$m]) · $k" -Symbol 'BTCUSD' -Tf $tf -Inputs $in
            }
        }
    }
    foreach ($m in '4', '2') {
        $vs = Get-S4CVariants 'M15'
        foreach ($k in 'Basis (nur EMA8)', 'nur HTF-Filter H4 EMA200', 'nur Trendfilter H1/H4 EMA20/50', 'Bestaetigungskerze abwarten', 'Manager-Stufen (BE/Teilschluss/TS) an') {
            $o++; $in = @{ InpEntryMode = $m; InpAtrSlMult = '2'; ATRSL_Mult = '2'; InpRiskReward = '2' }; foreach ($x in $vs[$k].Keys) { $in[$x] = $vs[$k][$x] }
            New-Job -Reihe 'S4C' -Order $o -Label "Gold M15 · $m $($EntryModes[$m]) · $k" -Symbol 'XAUUSD' -Tf 'M15' -Inputs $in
        }
    }
}

# Stufe 2B: Feinsuche Martingale/Leiter auf einem Kandidaten (Standard: BTC M15 Rejection oder Muster, S1-026)
function New-Stage2B([string]$fromId = 'S1-026') {
    $c = Get-Content (Join-Path $Base "results\$fromId.json") -Raw | ConvertFrom-Json
    Add-Reihe 'S2B' "Stufe 2B: FEINSUCHE Martingale/Leiter auf $($c.label) - Faktor x Stufen x Start-Lot, Leiter +10/30/50 %, CRV bei Martingale x1,618" 'gleicher Zeitraum wie Stufe 1'
    $o = 0
    function Add-MG($lbl, $h) {
        $script:o2++
        $in = @{}; foreach ($p in $c.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }
        $in['InpLotMode'] = '3'; $in['MG_Active'] = '1'; $in['MG_Mode'] = '1'; $in['MG_ResetOnLast'] = '1'
        foreach ($x in $h.Keys) { $in[$x] = $h[$x] }
        New-Job -Reihe 'S2B' -Order $script:o2 -Label "$($c.label) · $lbl" -Symbol $c.symbol -Tf $c.tf -Inputs $in
    }
    $script:o2 = 0
    foreach ($mult in '1.3', '1.5', '1.618', '2.0') {
        foreach ($steps in '5', '8', '10') {
            foreach ($start in '0.1', '0.2') {
                Add-MG ("Martingale {0} St. x{1}, Start {2}" -f $steps, ($mult -replace '\.', ','), ($start -replace '\.', ',')) @{ MG_F_Steps = $steps; MG_F_DefaultMult = $mult; MG_F_StartLot = $start }
            }
        }
    }
    foreach ($mult in '1.1', '1.3', '1.5') {
        foreach ($steps in '5', '10', '15') {
            Add-MG ("Leiter {0} St. +{1} %, Start 0,3" -f $steps, [int](([double]::Parse($mult, $IV) - 1) * 100)) @{ MG_F_Steps = $steps; MG_F_DefaultMult = $mult; MG_F_StartLot = '0.3' }
        }
    }
    foreach ($rr in '1', '2', '5') {
        Add-MG "Martingale 10 St. x1,618, Start 0,1 · CRV 1:$rr" @{ MG_F_Steps = '10'; MG_F_DefaultMult = '1.618'; MG_F_StartLot = '0.1'; InpRiskReward = $rr }
    }
}

# Stufe 2C: dieselbe Feinsuche auf einem zweiten Kandidaten
function New-Stage2C([string]$fromId = 'S1-026') {
    $c = Get-Content (Join-Path $Base "results\$fromId.json") -Raw | ConvertFrom-Json
    Add-Reihe 'S2C' "Stufe 2C: FEINSUCHE Martingale/Leiter auf $($c.label) - Faktor x Stufen x Start-Lot, Leiter +10/30/50 %, CRV bei Martingale x1,618" 'gleicher Zeitraum wie Stufe 1'
    $o = 0
    function Add-MG($lbl, $h) {
        $script:o2++
        $in = @{}; foreach ($p in $c.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }
        $in['InpLotMode'] = '3'; $in['MG_Active'] = '1'; $in['MG_Mode'] = '1'; $in['MG_ResetOnLast'] = '1'
        foreach ($x in $h.Keys) { $in[$x] = $h[$x] }
        New-Job -Reihe 'S2C' -Order $script:o2 -Label "$($c.label) · $lbl" -Symbol $c.symbol -Tf $c.tf -Inputs $in
    }
    $script:o2 = 0
    foreach ($mult in '1.3', '1.5', '1.618', '2.0') {
        foreach ($steps in '5', '8', '10') {
            foreach ($start in '0.1', '0.2') {
                Add-MG ("Martingale {0} St. x{1}, Start {2}" -f $steps, ($mult -replace '\.', ','), ($start -replace '\.', ',')) @{ MG_F_Steps = $steps; MG_F_DefaultMult = $mult; MG_F_StartLot = $start }
            }
        }
    }
    foreach ($mult in '1.1', '1.3', '1.5') {
        foreach ($steps in '5', '10', '15') {
            Add-MG ("Leiter {0} St. +{1} %, Start 0,3" -f $steps, [int](([double]::Parse($mult, $IV) - 1) * 100)) @{ MG_F_Steps = $steps; MG_F_DefaultMult = $mult; MG_F_StartLot = '0.3' }
        }
    }
    foreach ($rr in '1', '2', '5') {
        Add-MG "Martingale 10 St. x1,618, Start 0,1 · CRV 1:$rr" @{ MG_F_Steps = '10'; MG_F_DefaultMult = '1.618'; MG_F_StartLot = '0.1'; InpRiskReward = $rr }
    }
}


# Vorgezogene Gegenprobe ausgewaehlter Ergebnisse (Reihe S3V)
function New-Stage3V([string[]]$ids) {
    Add-Reihe 'S3V' 'Vorgezogene GEGENPROBE der aussichtsreichsten Einstellungen auf einem unbekannten Zeitraum davor' 'Gold 18.02.-29.05.2026 (M1-Daten) / BTC 18.04.-27.07.2026 (Ticks aus M5 - ungenauer)'
    # weiterzaehlen: vorhandene Nummern (Ergebnisse und Jobs) nicht ueberschreiben
    $o = (@(Get-ChildItem (Join-Path $Base 'results'), (Join-Path $Base 'jobs') -Recurse -Filter '*S3V-*.json' -ErrorAction SilentlyContinue |
        ForEach-Object { if ($_.BaseName -match 'S3V-(\d+)$') { [int]$Matches[1] } }) + 0 | Measure-Object -Maximum).Maximum
    foreach ($id in $ids) {
        $r = Get-Content (Join-Path $Base "results\$id.json") -Raw | ConvertFrom-Json
        $o++
        $note = "vorher ($id): Netto $(N0 $r.net) $, PF $(N2 $r.pf), Max-DD $(([double]$r.dd).ToString('0',$DE)) %"
        if ($r.symbol -eq 'XAUUSD') { New-Job -Reihe 'S3V' -Order $o -Label "$($r.label) · Gegenprobe" -Symbol $r.symbol -Tf $r.tf -From '2026.02.18' -To '2026.05.29' -Inputs $r.inputs -Note $note }
        else { New-Job -Reihe 'S3V' -Order $o -Label "$($r.label) · Gegenprobe" -Symbol $r.symbol -Tf $r.tf -From '2026.04.18' -To '2026.07.27' -Inputs $r.inputs -Note "Ticks aus M5 · $note" }
    }
}

# Stufe 4D: Feinsuche um BTC M5 Rejection oder Muster / SL 3 x ATR / CRV 1:1,5 (S4-039)
function New-Stage4D {
    Add-Reihe 'S4D' 'Stufe 4D: FEINSUCHE um BTC M5 Rejection oder Muster (nur EMA8, SL 3 x ATR, CRV 1:1,5) - Stop, CRV, Einstieg, Manager-Stufen, HTF- und Trendfilter' 'BTC 28.07.-10.10.2026 (74 Tage)'
    $o = 0
    $b0 = @{ InpDirMode = '1'; InpEntryMode = '5' }
    foreach ($sl in '2.5', '3', '4') {
        foreach ($rr in '1.2', '1.5', '2') {
            if ($sl -eq '3' -and $rr -eq '1.5') { continue }
            $o++; $in = $b0.Clone(); $in['InpAtrSlMult'] = $sl; $in['ATRSL_Mult'] = $sl; $in['InpRiskReward'] = $rr
            New-Job -Reihe 'S4D' -Order $o -Label ("BTC M5 · 5 Rejection oder Muster · SL {0}xATR · CRV 1:{1}" -f ($sl -replace '\.', ','), ($rr -replace '\.', ',')) -Symbol 'BTCUSD' -Tf 'M5' -Inputs $in
        }
    }
    $extra = [ordered]@{
        'Kerzenmuster · SL 3xATR · CRV 1:1,5'              = @{ InpEntryMode = '2' }
        'Rej. oder Muster · Manager-Stufen an'             = @{ Stages_Active = '1'; ATR_Timeframe = '5' }
        'Rej. oder Muster · nur HTF-Filter H4 EMA200'      = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '1'; InpUseHtfFilter = '1'; InpHtfTf = '240'; InpMinAlignedTfs = '1' }
        'Rej. oder Muster · nur HTF-Filter H1 EMA200'      = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '1'; InpUseHtfFilter = '1'; InpHtfTf = '60'; InpMinAlignedTfs = '1' }
        'Rej. oder Muster · nur Trendfilter H1/H4'         = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '0'; InpUseHtfFilter = '0'; InpMinAlignedTfs = '1' }
        'Rej. oder Muster · Bestaetigungskerze'            = @{ InpRequireBreakConfirm = '1' }
    }
    foreach ($k in $extra.Keys) {
        $o++; $in = $b0.Clone(); $in['InpAtrSlMult'] = '3'; $in['ATRSL_Mult'] = '3'; $in['InpRiskReward'] = '1.5'; foreach ($x in $extra[$k].Keys) { $in[$x] = $extra[$k][$x] }
        New-Job -Reihe 'S4D' -Order $o -Label "BTC M5 · $k" -Symbol 'BTCUSD' -Tf 'M5' -Inputs $in
    }
}

# Stufe 4E: EMA-Laenge um BTC M15 Rejection oder Muster (S4C-011: EMA21)
function New-Stage4E {
    Add-Reihe 'S4E' 'Stufe 4E: FEINSUCHE EMA-Laenge BTC M15 Rejection oder Muster - EMA 13/21/34/50 x SL 2/3 x ATR x CRV 1:1,5/1:2' 'BTC 28.07.-10.10.2026 (74 Tage)'
    $o = 0
    foreach ($ema in '13', '21', '34', '50') {
        foreach ($sl in '2', '3') {
            foreach ($rr in '1.5', '2') {
                if ($ema -eq '21' -and $sl -eq '2' -and $rr -eq '2') { continue }
                $o++
                New-Job -Reihe 'S4E' -Order $o -Label ("BTC M15 · 5 Rejection oder Muster · EMA{0} · SL {1}xATR · CRV 1:{2}" -f $ema, $sl, ($rr -replace '\.', ',')) -Symbol 'BTCUSD' -Tf 'M15' `
                    -Inputs @{ InpDirMode = '1'; InpEntryMode = '5'; InpEmaPeriod = $ema; InpAtrSlMult = $sl; ATRSL_Mult = $sl; InpRiskReward = $rr }
            }
        }
    }
}

# Stufe L: Suche auf einem LANGEN Zeitraum (beide Haelften), damit Glueckstreffer eines kurzen Zeitraums auffallen
function New-StageL {
    Add-Reihe 'SL' 'Stufe L: SUCHE AUF LANGEM ZEITRAUM - nur was in BEIDEN Haelften im Plus ist, zaehlt (BTC M15: Einstieg x EMA 8/21 x SL 2/3 x ATR x CRV 1:1,5/2/3 - Gold M15: Muster-Einstiege)' 'BTC 18.04.-10.10.2026 (175 Tage, bis 27.07. Ticks aus M5) / Gold 18.02.-09.10.2026 (233 Tage, M1)'
    $o = 0
    foreach ($m in '5', '2', '4') {
        foreach ($ema in '8', '21') {
            foreach ($sl in '2', '3') {
                foreach ($rr in '1.5', '2', '3') {
                    $o++
                    New-Job -Reihe 'SL' -Order $o -Label ("BTC M15 · $m $($EntryModes[$m]) · EMA{0} · SL {1}xATR · CRV 1:{2} · lang" -f $ema, $sl, ($rr -replace '\.', ',')) -Symbol 'BTCUSD' -Tf 'M15' -From '2026.04.18' -To '2026.10.10' `
                        -Inputs @{ InpDirMode = '1'; InpEntryMode = $m; InpEmaPeriod = $ema; InpAtrSlMult = $sl; ATRSL_Mult = $sl; InpRiskReward = $rr } -Note 'Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10. (M1)'
                }
            }
        }
    }
    foreach ($m in '2', '4') {
        foreach ($ema in '8', '21') {
            foreach ($rr in '1.5', '3') {
                $o++
                New-Job -Reihe 'SL' -Order $o -Label ("Gold M15 · $m $($EntryModes[$m]) · EMA{0} · SL 3xATR · CRV 1:{1} · lang" -f $ema, ($rr -replace '\.', ',')) -Symbol 'XAUUSD' -Tf 'M15' -From '2026.02.18' -To '2026.10.09' `
                    -Inputs @{ InpDirMode = '1'; InpEntryMode = $m; InpEmaPeriod = $ema; InpAtrSlMult = '3'; ATRSL_Mult = '3'; InpRiskReward = $rr } -Note 'Haelfte 1: 18.02.-30.06. / Haelfte 2: 01.07.-09.10.'
            }
        }
    }
}
# Ergebnis je Haelfte aus der Kontokurve (Kontostand am Trennungstag)
function Get-Halves($r, [string]$split) {
    $s = ([datetimeoffset][datetime]::ParseExact($split, 'yyyy.MM.dd', $IV)).ToUnixTimeSeconds()
    $mid = [double]$Deposit; foreach ($p in @($r.curve)) { if ([long]$p[0] -lt $s) { $mid = [double]$p[1] } }
    $end = [double]$Deposit + [double]$r.net
    @(($mid - $Deposit), ($end - $mid))
}


# Ein Such-Ergebnis zusaetzlich auf dem langen Zeitraum testen (Reihe SL, weiterzaehlen)
function Add-LongJob([string]$id) {
    $r = Get-Content (Join-Path $Base "results\$id.json") -Raw | ConvertFrom-Json
    $o = (@(Get-ChildItem (Join-Path $Base 'results'), (Join-Path $Base 'jobs') -Recurse -Filter '*SL-*.json' -ErrorAction SilentlyContinue |
        ForEach-Object { if ($_.BaseName -match 'SL-(\d+)$') { [int]$Matches[1] } }) + 0 | Measure-Object -Maximum).Maximum + 1
    if ($r.symbol -eq 'BTCUSD') { $f = '2026.04.18'; $t = '2026.10.10'; $n = "aus $id · Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10. (M1)" }
    else { $f = '2026.02.18'; $t = '2026.10.09'; $n = "aus $id · Haelfte 1: 18.02.-30.06. / Haelfte 2: 01.07.-09.10." }
    New-Job -Reihe 'SL' -Order $o -Label "$($r.label) · lang" -Symbol $r.symbol -Tf $r.tf -From $f -To $t -Inputs $r.inputs -Note $n
    "SL-{0:D3} <- $id" -f [int]$o
}

# Stufe 5G: alles rund um den ersten Kandidaten, der die Gegenprobe bestanden hat (S4C-053: Gold M15, Rej. und Muster, Manager-Stufen an)
function New-Stage5G {
    $c = Get-Content (Join-Path $Base 'results\S4C-053.json') -Raw | ConvertFrom-Json
    Add-Reihe 'S5G' 'Stufe 5G: der erste Kandidat mit bestandener Gegenprobe (Gold M15, Rejection und Muster, Manager-Stufen an, SL 2 x ATR, CRV 1:3) - langer Zeitraum, Jahr 2025, Varianten, Hochrechnung, dasselbe auf BTC' 'siehe je Test'
    $o = 0
    function J($lbl, $sym, $tf, $from, $to, $h, $note) {
        $script:o5++
        $in = @{}; foreach ($p in $c.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }
        foreach ($x in $h.Keys) { $in[$x] = $h[$x] }
        New-Job -Reihe 'S5G' -Order $script:o5 -Label $lbl -Symbol $sym -Tf $tf -From $from -To $to -Inputs $in -Note $note
    }
    $script:o5 = 0
    $L = 'Gold M15 · Rej. und Muster · Manager-Stufen'
    J "$L · langer Zeitraum" 'XAUUSD' 'M15' '2026.02.18' '2026.10.09' @{} 'Haelfte 1: 18.02.-30.06. / Haelfte 2: 01.07.-09.10.'
    J "$L · Jahr 2025 (Juni-Dez.)" 'XAUUSD' 'M15' '2025.06.02' '2025.12.31' @{} 'dritter, unbekannter Zeitraum'
    J "$L · fest 0,2 Lot · langer Zeitraum" 'XAUUSD' 'M15' '2026.02.18' '2026.10.09' @{ InpLotMode = '0'; InpFixedLots = '0.2' } 'Hochrechnung: doppelte Lotgroesse'
    J "$L · fest 0,3 Lot · langer Zeitraum" 'XAUUSD' 'M15' '2026.02.18' '2026.10.09' @{ InpLotMode = '0'; InpFixedLots = '0.3' } 'Hochrechnung: dreifache Lotgroesse'
    J "Gold M5 · Rej. und Muster · Manager-Stufen" 'XAUUSD' 'M5' '2026.07.01' '2026.10.09' @{ ATR_Timeframe = '5' } 'mehr Trades pro Tag?'
    J "Gold M15 · Kerzenmuster · Manager-Stufen" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpEntryMode = '2' } ''
    J "Gold M15 · Rej. oder Muster · Manager-Stufen" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpEntryMode = '5' } 'mehr Trades pro Tag?'
    J "$L · CRV 1:2" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpRiskReward = '2' } ''
    J "$L · CRV 1:4" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpRiskReward = '4' } ''
    J "$L · SL 1,5xATR" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpAtrSlMult = '1.5'; ATRSL_Mult = '1.5' } ''
    J "$L · SL 3xATR" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpAtrSlMult = '3'; ATRSL_Mult = '3' } ''
    J "$L · EMA21" 'XAUUSD' 'M15' '2026.07.01' '2026.10.09' @{ InpEmaPeriod = '21' } ''
    J "BTC M15 · Rej. und Muster · Manager-Stufen · langer Zeitraum" 'BTCUSD' 'M15' '2026.04.18' '2026.10.10' @{} 'Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10.'
    J "BTC M15 · Rej. oder Muster · Manager-Stufen · langer Zeitraum" 'BTCUSD' 'M15' '2026.04.18' '2026.10.10' @{ InpEntryMode = '5' } 'Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10.'
    J "BTC M15 · Rej. und Muster · Manager-Stufen · SL 3xATR · langer Zeitraum" 'BTCUSD' 'M15' '2026.04.18' '2026.10.10' @{ InpAtrSlMult = '3'; ATRSL_Mult = '3' } 'Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10.'
}

# ---------------------------------------------------------------- Feste Testnummern 1..N
# Jeder fertige Test bekommt einmalig eine Nummer (in der Reihenfolge, in der er fertig wurde). Die Nummer aendert sich nie.
function Get-Numbering {
    $p = Join-Path $Base 'nummern.json'
    $map = @{}
    if (Test-Path $p) { (Get-Content $p -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $map[$_.Name] = [int]$_.Value } }
    $all = @(Get-ChildItem (Join-Path $Base 'results') -Filter '*.json' -ErrorAction SilentlyContinue | ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json } |
        Sort-Object { [datetime]$_.finished }, id)
    $next = ($map.Values | Measure-Object -Maximum).Maximum; if (-not $next) { $next = 0 }
    $changed = $false
    foreach ($r in $all) { if (-not $map.ContainsKey($r.id)) { $next++; $map[$r.id] = [int]$next; $changed = $true } }
    if ($changed) { $o = [ordered]@{}; foreach ($k in ($map.Keys | Sort-Object { $map[$_] })) { $o[$k] = $map[$k] }; $o | ConvertTo-Json | Set-Content $p -Encoding utf8 }
    $map
}
$SetDirs = @('C:\Users\NAME\AppData\Roaming\MetaQuotes\Terminal\<MT4-DATENORDNER>\MQL4\Presets\8EMATC-v16-ALLE-Tests-nummeriert',
             'C:\Users\NAME\Downloads\-111-CLAUDE-CODE-6-8EMATCMEA-25082026-\8EMATC-v16-ALLE-Tests-nummeriert')
function Get-NrSetName($r, [int]$nr) { (Get-SetName $r 0) -replace '^0-', ('{0:D3}-' -f $nr) }
# Alle Tests als .set mit ihrer Nummer exportieren (nur neue/fehlende Dateien schreiben) + Uebersicht
function Export-AllSets {
    $map = Get-Numbering
    $all = @(Get-ChildItem (Join-Path $Base 'results') -Filter '*.json' | ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json })
    $rows = [System.Collections.Generic.List[string]]::new()
    $rows.Add('Nr;Magic;Test;Symbol;TF;Zeitraum;Netto $;PF;Max-DD %;Trades;Trades/Tag;Rendite je 30 Tage %;Monate im Plus;abgebrochen;Set-Datei;interne ID')
    foreach ($r in ($all | Sort-Object { $map[$_.id] })) {
        $nr = $map[$r.id]; $name = Get-NrSetName $r $nr
        foreach ($d in $SetDirs) {
            New-Item -ItemType Directory -Force $d | Out-Null
            $f = Join-Path $d $name
            if (-not (Test-Path $f)) { [IO.File]::WriteAllLines($f, (Get-SetLines $r $nr), [Text.Encoding]::ASCII) }
        }
        $pos = @($r.months | Where-Object { $_.pct -gt 0 }).Count
        $rows.Add(('{0};{17};{1};{2};{3};{4}-{5};{6};{7};{8};{9};{10};{11};{12} von {13};{14};{15};{16}' -f $nr, $r.label, $r.symbol, $r.tf, $r.from, $r.to, ([double]$r.net).ToString('0', $DE), ([double]$r.pf).ToString('0.00', $DE),
            ([double]$r.dd).ToString('0.0', $DE), $r.trades, ([double]$r.trades / [math]::Max(1, [double]$r.days)).ToString('0.0', $DE), (Get-Monthly $r).ToString('0.0', $DE), $pos, @($r.months).Count, $(if ($r.stopped) { $r.stopped } else { '' }), $name, $r.id, (@{ XAUUSD = 803; BTCUSD = 801 }[$r.symbol] * 10000 + $nr)))
    }
    foreach ($d in $SetDirs) { [IO.File]::WriteAllLines((Join-Path $d '000-UEBERSICHT-alle-Tests.csv'), $rows, [Text.UTF8Encoding]::new($true)) }
    $all.Count
}

# Stufe 5H: festes CRV (bis 1:5), Trendfilter des EA einzeln, Verlust-Ausgleich - auf den zwei Kandidaten, die gehalten haben, langer Zeitraum
function New-Stage5H {
    Add-Reihe 'S5H' 'Stufe 5H: festes CRV ohne Leiter (bis 1:5), Trendfilter des EA einzeln (Trend H1/H4, Kurs ueber Trend-EMA, Tages-EMA21, HTF EMA200 H4/H1) und Verlust-Ausgleich - auf Nr. 338 (Gold M15) und Nr. 375 (BTC M15), langer Zeitraum' 'Gold 18.02.-09.10.2026 / BTC 18.04.-10.10.2026'
    $gold = Get-Content (Join-Path $Base 'results\S4C-053.json') -Raw | ConvertFrom-Json
    $btc = Get-Content (Join-Path $Base 'results\SL-003.json') -Raw | ConvertFrom-Json
    $script:o6 = 0
    function J5($c, $lbl, $h) {
        $script:o6++
        $in = @{}; foreach ($p in $c.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }; foreach ($x in $h.Keys) { $in[$x] = $h[$x] }
        if ($c.symbol -eq 'XAUUSD') { $f = '2026.02.18'; $t = '2026.10.09'; $n = 'Haelfte 1: 18.02.-30.06. / Haelfte 2: 01.07.-09.10.'; $p = 'Gold M15 · Rej. und Muster · Stufen (wie Nr. 338)' }
        else { $f = '2026.04.18'; $t = '2026.10.10'; $n = 'Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10.'; $p = 'BTC M15 · Rej. oder Muster · SL 2xATR (wie Nr. 375)' }
        New-Job -Reihe 'S5H' -Order $script:o6 -Label "$p · $lbl" -Symbol $c.symbol -Tf $c.tf -From $f -To $t -Inputs $in -Note $n
    }
    $flt = @{ InpDirMode = '0'; InpUseStructure = '0'; InpTrendFilterMode = '1'; InpUseHtfFilter = '0'; InpUseDailyFilter = '0'; InpMinAlignedTfs = '1' }
    $filters = [ordered]@{
        'Trendfilter H1/H4 EMA20/50' = @{ InpTrendFilterMode = '0'; InpTrendMethod = '0' }
        'Trendfilter Kurs ueber Trend-EMA H1/H4' = @{ InpTrendFilterMode = '0'; InpTrendMethod = '4' }
        'Tagesfilter D1 EMA21' = @{ InpUseDailyFilter = '1' }
        'HTF-Filter H4 EMA200' = @{ InpUseHtfFilter = '1'; InpHtfTf = '240' }
        'HTF-Filter H1 EMA200' = @{ InpUseHtfFilter = '1'; InpHtfTf = '60' }
    }
    foreach ($c in $btc, $gold) {
        # festes CRV
        $rrs = if ($c.symbol -eq 'XAUUSD') { '2', '4', '5' } else { '1.5', '4', '5' }
        foreach ($rr in $rrs) { J5 $c ("CRV 1:{0}" -f ($rr -replace '\.', ',')) @{ InpRiskReward = $rr } }
        if ($c.symbol -eq 'XAUUSD') { foreach ($rr in '3', '5') { J5 $c "ohne Manager-Stufen · CRV 1:$rr" @{ Stages_Active = '0'; InpRiskReward = $rr } } }
        # Trendfilter einzeln
        foreach ($k in $filters.Keys) { $h = $flt.Clone(); foreach ($x in $filters[$k].Keys) { $h[$x] = $filters[$k][$x] }; J5 $c $k $h }
        # Verlust-Ausgleich
        J5 $c 'Verlust-Ausgleich (alle Verluste heute +33 %)' @{ Recover_Active = '1'; Ref_Basis = '2'; Recover_BufferType = '0'; Recover_BufferValue = '33.34'; Recover_MinBEStages = '0'; Recover_PartialOnly = '1' }
        J5 $c 'Verlust-Ausgleich (letzter Verlust-Trade +33 %)' @{ Recover_Active = '1'; Ref_Basis = '1'; Recover_BufferType = '0'; Recover_BufferValue = '33.34'; Recover_MinBEStages = '0'; Recover_PartialOnly = '1' }
    }
}

# Stufe 5M: Martingale/Leiter auf dem LANGEN Zeitraum, Abbruch erst bei 90 % Verlust - wie tief sind die Crashs, erholt sich das Konto?
function New-Stage5M {
    Add-Reihe 'S5M' 'Stufe 5M: Martingale/Leiter auf dem langen Zeitraum - Abbruch erst bei 90 % Verlust (statt 50 %), dazu Tagesverlust-Bremse 10/20 % - wie tief sind die Einbrueche, erholt sich das Konto?' 'BTC 18.04.-10.10.2026 (175 Tage, bis 27.07. Ticks aus M5)'
    $o = 0
    $srcs = [ordered]@{ 'S2B-011' = ''; 'S2-052' = ''; 'S2B-005' = ''; 'S2B-006' = ''; 'S2B-029' = ''; 'S2C-035' = ''; 'S2B-017' = '' }
    foreach ($id in $srcs.Keys) {
        $r = Get-Content (Join-Path $Base "results\$id.json") -Raw | ConvertFrom-Json
        $vars = [ordered]@{ '' = @{} }
        if ($id -in 'S2B-011', 'S2-052') { $vars['Tagesverlust-Bremse 10 %'] = @{ InpMaxDailyLossPct = '10' }; $vars['Tagesverlust-Bremse 20 %'] = @{ InpMaxDailyLossPct = '20' } }
        foreach ($v in $vars.Keys) {
            $o++
            $in = @{}; foreach ($p in $r.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }; $in['InpTestStopEquityPct'] = '10'; foreach ($x in $vars[$v].Keys) { $in[$x] = $vars[$v][$x] }
            $lbl = "$($r.label)" + $(if ($v) { " · $v" } else { '' }) + ' · lang, Abbruch erst bei -90 %'
            New-Job -Reihe 'S5M' -Order $o -Label $lbl -Symbol $r.symbol -Tf $r.tf -From '2026.04.18' -To '2026.10.10' -Inputs $in -Note "aus $id · Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10."
        }
    }
}



# Laufenden Test einer Kopie zu Ende abholen, wenn der Worker beendet wurde (Terminal laeuft weiter)
function Complete-Orphan([string]$copy, [string]$runFile) {
    $kd = Join-Path $MT4Root $copy
    $job = Get-Content $runFile -Raw | ConvertFrom-Json
    $start = (Get-Item $runFile).LastWriteTime
    Log "worker-$copy.log" "Abholung $($job.id): warte auf das Ende des laufenden Tests"
    while ($true) {
        $p = @(Get-CimInstance Win32_Process -Filter "Name='terminal.exe'" | Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($kd + '\', 'OrdinalIgnoreCase') })
        if ($p.Count -eq 0) { break }
        Start-Sleep -Seconds 60
    }
    $secs = ((Get-Date) - $start).TotalSeconds
    $rep = Join-Path $kd "reports\$($job.id).htm"
    $res = $null
    if ((Test-Path $rep) -and (Get-Item $rep).LastWriteTime -gt $start) {
        # Tester-Log: nur den Teil ab dem letzten Teststart lesen
        $txt = ''
        foreach ($lf in Get-ChildItem (Join-Path $kd 'tester\logs') -Filter '*.log' | Where-Object LastWriteTime -gt $start | Sort-Object Name) { $txt += [IO.File]::ReadAllText($lf.FullName, $L1) }
        $i = $txt.LastIndexOf('start with configuration file'); if ($i -ge 0) { $txt = $txt.Substring($i) }
        $stopped = $null; $nomoney = $null
        if ($txt -match 'TESTSTOP (\d{4}\.\d\d\.\d\d \d\d:\d\d)') { $stopped = $Matches[1] }
        if ($txt -match '(\d{4}\.\d\d\.\d\d \d\d:\d\d):\d\d\s+Tester: not enough money for \w+ ([\d.]+)') { $nomoney = "$($Matches[1]) ($($Matches[2]) Lot)" }
        Copy-Item $rep (Join-Path $Base 'reports') -Force
        $res = Read-Report $rep $job $secs $copy $stopped
        $res['nomoney'] = $nomoney
        if ($res.ticks) { $res | ConvertTo-Json -Depth 6 -Compress | Set-Content (Join-Path $Base "results\$($job.id).json") -Encoding utf8 } else { $res = $null }
    }
    $name = (Split-Path $runFile -Leaf) -replace '^K\d+__', ''
    if ($res) { Move-Item $runFile (Join-Path $Base "jobs\done\$name") -Force; Log "worker-$copy.log" ("Fertig {0}: Netto {1} PF {2} Trades {3} in {4}s (abgeholt)" -f $job.id, $res.net, $res.pf, $res.trades, [math]::Round($secs)) }
    else { Move-Item $runFile (Join-Path $Base "jobs\pending\$name") -Force; Log "worker-$copy.log" "FEHLGESCHLAGEN $($job.id) bei Abholung - wieder eingereiht" }
    $h = Join-Path $Base "HOLD-$copy"; if (Test-Path $h) { Remove-Item $h -Force }
    try { Update-Dashboard } catch { }
}

# Stufe 6: Pruefung der neuen Spitzenreiter vom langen Zeitraum (dritter Zeitraum 2025 + Hochrechnung)
function New-Stage6 {
    Add-Reihe 'S6' 'Stufe 6: die neuen Spitzenreiter vom langen Zeitraum - dritter Zeitraum (Gold Juni-Dez. 2025) und Hochrechnung mit 2 % / 3 % Risiko' 'siehe je Test'
    $map = Get-Numbering
    $o = 0
    $src = @{}; foreach ($f in Get-ChildItem (Join-Path $Base 'results') -Filter 'SL-*.json') { $r = Get-Content $f.FullName -Raw | ConvertFrom-Json; $src[$map[$r.id]] = $r }
    foreach ($nr in 448, 456, 449, 451) {
        $r = $src[$nr]; $o++
        New-Job -Reihe 'S6' -Order $o -Label (($r.label -replace ' · lang', '') + ' · Jahr 2025 (Juni-Dez.)') -Symbol $r.symbol -Tf $r.tf -From '2025.06.02' -To '2025.12.31' -Inputs $r.inputs -Note "dritter Zeitraum fuer Nr. $nr"
    }
    foreach ($nr in 448, 456) {
        $r = $src[$nr]; $o++
        $in = @{}; foreach ($p in $r.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }; $in['InpRiskPercent'] = '2'
        New-Job -Reihe 'S6' -Order $o -Label (($r.label -replace ' · lang', '') + ' · Risiko 2 % · langer Zeitraum') -Symbol $r.symbol -Tf $r.tf -From $r.from -To $r.to -Inputs $in -Note "Hochrechnung von Nr. $nr"
    }
    $r = $src[452]
    foreach ($rk in '2', '3') {
        $o++
        $in = @{}; foreach ($p in $r.inputs.PSObject.Properties) { $in[$p.Name] = $p.Value }; $in['InpRiskPercent'] = $rk
        New-Job -Reihe 'S6' -Order $o -Label (($r.label -replace ' · lang', '') + " · Risiko $rk % · langer Zeitraum") -Symbol $r.symbol -Tf $r.tf -From $r.from -To $r.to -Inputs $in -Note "Hochrechnung von Nr. 452 · Haelfte 1: 18.04.-27.07. (Ticks aus M5) / Haelfte 2: 28.07.-10.10."
    }
}
