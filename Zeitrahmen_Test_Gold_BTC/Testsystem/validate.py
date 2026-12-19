# -*- coding: utf-8 -*-
# Runde 2: Gegenprobe auf Daten, die bei der Auswahl (screen.py) KEINE Rolle spielten,
# plus Jahr-fuer-Jahr-Pruefung der Kandidaten.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bt
J = []
def add(tag, tf, von, bis, m, rr, sym="XAUUSD", sp=30):
    J.append((tag, sym, tf, von, bis, {"InpAtrSlMult": m, "InpRiskReward": float(rr)}, sp))
# Gold H4: alle 8 Kombis auf dem unberuehrten Block 2005-2019
for m in (1.0, 1.5):
    for rr in (3, 5, 6, 8):
        add("V-G-H4-OOS-ATR%.1f-RR%d" % (m, rr), "H4", "2005.01.01", "2019.12.31", m, rr)
# Gold H4: Top-Kandidaten Jahr fuer Jahr 2005-2025
for m, rr in ((1.5, 6), (1.0, 8), (1.5, 5), (1.5, 3)):
    for y in range(2005, 2026):
        add("Y-G-H4-ATR%.1f-RR%d-%d" % (m, rr, y), "H4", "%d.01.01" % y, "%d.12.31" % y, m, rr)
# Gold M15: unberuehrter Block 2022.06-2023.05
for m, rr in ((1.5, 8), (1.5, 6), (1.5, 5), (1.0, 6)):
    add("V-G-M15-OOS-ATR%.1f-RR%d" % (m, rr), "M15", "2022.06.01", "2023.05.31", m, rr)
# Gold H1: die zwei positiven Grenzfaelle, unberuehrter Block 2005-2019
for m, rr in ((1.5, 8), (1.0, 8)):
    add("V-G-H1-OOS-ATR%.1f-RR%d" % (m, rr), "H1", "2005.01.01", "2019.12.31", m, rr)
# Bitcoin H1: einziger nicht-negativer Fall, unberuehrter Block 2018.07-2020.12
for m, rr in ((2.0, 2), (2.0, 3)):
    add("V-B-H1-OOS-ATR%.1f-RR%d" % (m, rr), "H1", "2018.07.01", "2020.12.31", m, rr, "BTCUSD", 2000)
# Gold M5 (bisherige Empfehlung): Jahr fuer Jahr 2013-2025
for m, rr in ((1.5, 6), (1.0, 8)):
    for y in range(2013, 2026):
        add("Y-G-M5-ATR%.1f-RR%d-%d" % (m, rr, y), "M5", "%d.01.01" % y, "%d.12.31" % y, m, rr)
bt.parallel(J)
