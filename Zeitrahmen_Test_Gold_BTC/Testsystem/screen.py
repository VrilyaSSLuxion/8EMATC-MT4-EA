# -*- coding: utf-8 -*-
# Runde 1 auf dem neuen PC: alle Zeitrahmen, je auf dem JUENGEREN Teil ihrer
# Historie. Der aeltere Teil bleibt unberuehrt und dient spaeter als echte
# Gegenprobe - Daten, die bei der Auswahl keine Rolle gespielt haben.
import sys; import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bt
SCREEN = {
    ("XAUUSD", "H1"):  ("2020.01.01", "2026.05.28"),
    ("XAUUSD", "H4"):  ("2020.01.01", "2026.05.28"),
    ("XAUUSD", "M30"): ("2020.01.01", "2026.05.28"),
    ("XAUUSD", "M15"): ("2023.06.01", "2026.05.28"),
    ("BTCUSD", "H1"):  ("2021.01.01", "2024.01.30"),
    ("BTCUSD", "M30"): ("2021.02.01", "2024.01.30"),
}
JOBS = []
for tf in ("H1", "H4", "M30", "M15"):
    von, bis = SCREEN[("XAUUSD", tf)]
    for m in (1.0, 1.5):
        for rr in (3, 5, 6, 8):
            JOBS.append(("S-G-%s-ATR%.1f-RR%d" % (tf, m, rr), "XAUUSD", tf, von, bis,
                         {"InpAtrSlMult": m, "InpRiskReward": float(rr)}, 30))
for tf in ("H1", "M30"):
    von, bis = SCREEN[("BTCUSD", tf)]
    for m in (1.0, 1.5, 2.0):
        for rr in (2, 3, 5):
            JOBS.append(("S-B-%s-ATR%.1f-RR%d" % (tf, m, rr), "BTCUSD", tf, von, bis,
                         {"InpAtrSlMult": m, "InpRiskReward": float(rr)}, 2000))
bt.parallel(JOBS)
