# -*- coding: utf-8 -*-
# Backtest-Harness fuer den 8EMATC EA - neuer PC, eigene portable Terminals
# C:\MT4-8EMATC-A und -B. Aufrufmuster wie im funktionierenden Lauf:
#   terminal.exe /portable <ini>  aus dem Terminalordner,
#   Bericht als KURZER relativer Pfad ohne Punkt.
import os, re, json, time, html, hashlib, subprocess, threading

TERMS = [r"C:\MT4-8EMATC-A", r"C:\MT4-8EMATC-B", r"C:\MT4-8EMATC-C", r"C:\MT4-8EMATC-D"]
SC  = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(SC, "results.jsonl")
TIMEOUT = 3600
EXPERT = {"XAUUSD": "8EMATC_EA_GOLD_v16", "BTCUSD": "8EMATC_EA_BTC_v16"}
_lock = threading.Lock()

ALLE_MUSTER = dict(InpPatHammer=1, InpPatShootingStar=1, InpPatEngulfing=1,
                   InpPatInvHammer=1, InpPatHangingMan=1, InpPatPiercing=1,
                   InpPatStar=1, InpPatHarami=1, InpPatMarubozu=1, InpPatThreeSoldiers=1)

# Manager-Motor still - gemessen werden nur Einstieg und SL/TP.
# Festes Risiko 100 $ je Trade: Netto / 100 = verdiente R.
BASE = {
    "ShowDashboard": 0, "Show_Lines": 0, "Lines_History": 0,
    "InpDrawEntryArrows": 0, "InpDrawPatterns": 0, "Show_PopupMessage1": 0,
    "Ask_Active": 0,
    "Stages_Active": 0, "BE_Active": 0, "TS_Active": 0,
    "ATRSL_Mode": 0, "ATRTP_Active": 0, "SL_UseATR": 0, "TP_UseATR": 0,
    "SL_Pips": 0, "TP_Pips": 0,
    "Overshoot_Active": 0, "CandleSL_Active": 0, "EmaSL_Active": 0,
    "StrictMode_Active": 0, "AbsLevels_Active": 0,
    "Recover_Active": 0, "ProfitMult_Active": 0, "MG_Active": 0,
    "CloseAll_Active": 0, "CloseAll_SL_Active": 0,
    "SingleSL_Active": 0, "SingleTP_Active": 0,
    "Pin_Active": 0, "TimeFilter_Active": 0,
    "InpLotMode": 2, "InpRiskMoney": 100.0, "InpFixedLots": 0.10,
    "InpMaxTrades": 1, "InpOneTradePerDir": 0, "InpMaxDailyLossPct": 0,
    "InpMaxSpreadPips": 0,
    "InpSignalTf": 0, "InpNewBarOnly": 1, "InpAtrPeriod": 14,
    "InpDirMode": 1, "InpEntryMode": 4,
    "InpEntrySlMode": 4, "InpEntryTpMode": 1,
}
BASE.update(ALLE_MUSTER)


def fmt(v):
    return ("%.8f" % v) if isinstance(v, float) else str(int(v))


def parse(path):
    """Liest den Bericht - englisch oder deutsch, je nach Terminal-Sprache."""
    t = open(path, "rb").read().decode("cp1252", "ignore")
    txt = html.unescape(re.sub(r"<[^>]+>", "\t", t))
    cells = [c.strip() for c in txt.split("\t") if c.strip()]
    def after(*labels):
        for i, c in enumerate(cells):
            if c in labels:
                return cells[i + 1] if i + 1 < len(cells) else None
        return None
    return {"net":    after("Total net profit", "Nettoprofit gesamt"),
            "pf":     after("Profit factor", "Profitfaktor"),
            "payoff": after("Expected payoff", "Erwartetes Ergebnis"),
            "maxdd":  after("Maximal drawdown", "Maximaler R\u00fcckgang"),
            "reldd":  after("Relative drawdown", "Relativer R\u00fcckgang"),
            "trades": after("Total trades", "Anzahl an Trades"),
            "win":    after("Profit trades (% of total)", "Gewonne Trades (in % von Gesamt)",
                            "Gewonnene Trades (in % von Gesamt)"),
            "long":   after("Long positions (won %)", "Buy-Positionen (davon gewonnen %)"),
            "short":  after("Short positions (won %)", "Sell-Positionen (davon gewonnen %)"),
            "best":   after("profit trade", "Gewinntrade"),
            "worst":  after("loss trade", "Verlusttrade"),
            "bars":   after("Bars in test", "Getestete Kerzen")}


def run(tag, sym, period, von, bis, over, term, model=2, spread=30, deposit=10000):
    kurz = "e" + hashlib.md5(tag.encode("utf-8")).hexdigest()[:11]
    p = dict(BASE); p.update(over)
    tdir = os.path.join(term, "tester")
    os.makedirs(tdir, exist_ok=True)
    os.makedirs(os.path.join(term, "reports"), exist_ok=True)
    setp = os.path.join(tdir, kurz + ".set")
    open(setp, "w", encoding="cp1252", newline="").write(
        "\r\n".join("%s=%s" % (k, fmt(v)) for k, v in p.items()) + "\r\n")
    open(os.path.join(tdir, EXPERT[sym] + ".ini"), "w", newline="").write(
        "<common>\r\npositions=2\r\ndeposit=%d\r\ncurrency=USD\r\nfitnes=0\r\ngenetic=0\r\n</common>\r\n" % deposit)
    inip = os.path.join(term, "run_%s.ini" % kurz)
    open(inip, "w", newline="").write(
        "[Tester]\r\nTestExpert=%s\r\nTestExpertParameters=%s.set\r\nTestSymbol=%s\r\n"
        "TestPeriod=%s\r\nTestModel=%d\r\nTestSpread=%d\r\nTestOptimization=false\r\n"
        "TestDateEnable=true\r\nTestFromDate=%s\r\nTestToDate=%s\r\nTestReport=reports\\%s\r\n"
        "TestReplaceReport=true\r\nTestShutdownTerminal=true\r\nTestVisualEnable=false\r\n"
        % (EXPERT[sym], kurz, sym, period, model, spread, von, bis, kurz))
    htm = os.path.join(term, "reports", kurz + ".htm")
    if os.path.exists(htm):
        os.remove(htm)
    gv = os.path.join(term, "profiles", "gvariables.dat")
    if os.path.exists(gv):
        os.remove(gv)

    t0 = time.time()
    proc = subprocess.Popen([os.path.join(term, "terminal.exe"), "/portable", inip], cwd=term)
    try:
        proc.wait(timeout=TIMEOUT)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()
    for _ in range(20):
        if os.path.exists(htm):
            break
        time.sleep(1)

    r = {"tag": tag, "sym": sym, "period": period, "von": von, "bis": bis,
         "model": model, "spread": spread, "over": over, "secs": int(time.time() - t0)}
    if os.path.exists(htm):
        r.update(parse(htm))
        os.remove(htm)
    for f in (inip, setp):
        if os.path.exists(f):
            os.remove(f)
    with _lock:
        with open(RES, "a", encoding="utf-8") as fh:
            fh.write(json.dumps(r, ensure_ascii=False) + "\n")
        print("%-36s net=%-10s PF=%-5s DD=%-18s T=%-5s win=%-14s bars=%-7s %5ds"
              % (tag, r.get("net"), r.get("pf"), r.get("maxdd"), r.get("trades"),
                 r.get("win"), r.get("bars"), r["secs"]), flush=True)
    return r


def erledigt():
    s = set()
    if os.path.exists(RES):
        for z in open(RES, encoding="utf-8"):
            try:
                j = json.loads(z)
                if j.get("net"):
                    s.add(j["tag"])
            except Exception:
                pass
    return s


def parallel(jobs):
    """jobs: Liste von (tag, sym, period, von, bis, over, spread)."""
    import queue
    fertig = erledigt()
    q = queue.Queue()
    for j in jobs:
        if j[0] not in fertig:
            q.put(j)
    print("%d Laeufe offen" % q.qsize(), flush=True)
    def worker(term):
        while True:
            try:
                tag, sym, per, von, bis, over, sp = q.get_nowait()
            except queue.Empty:
                return
            try:
                run(tag, sym, per, von, bis, over, term, spread=sp)
            except Exception as e:
                print("FEHLER %s: %s" % (tag, e), flush=True)
    ts = [threading.Thread(target=worker, args=(t,)) for t in TERMS]
    for t in ts:
        t.start()
    for t in ts:
        t.join()
    print("fertig", flush=True)


if __name__ == "__main__":
    parallel([
        ("PROBE-G-H1", "XAUUSD", "H1", "2025.01.01", "2025.03.31",
         {"InpAtrSlMult": 1.5, "InpRiskReward": 6.0}, 30),
        ("PROBE-B-H1", "BTCUSD", "H1", "2023.01.01", "2023.03.31",
         {"InpAtrSlMult": 1.5, "InpRiskReward": 6.0}, 2000),
    ])
