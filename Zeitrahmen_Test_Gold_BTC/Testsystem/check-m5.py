# Gegencheck: derselbe 9-Monats-Zeitraum wie die alte M5-Empfehlung (alter PC), hier mit 14-Jahres-Daten
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bt
J=[]
for m,rr in ((1.5,6),(1.0,8)):
    J.append(("C-G-M5-ALT9M-ATR%.1f-RR%d"%(m,rr),"XAUUSD","M5","2025.12.10","2026.09.20",{"InpAtrSlMult":m,"InpRiskReward":float(rr)},30))
    J.append(("C-G-M5-2025H2-ATR%.1f-RR%d"%(m,rr),"XAUUSD","M5","2025.07.01","2025.12.31",{"InpAtrSlMult":m,"InpRiskReward":float(rr)},30))
J.append(("Y-G-M5-ATR1.5-RR6-2025b","XAUUSD","M5","2025.01.01","2025.12.31",{"InpAtrSlMult":1.5,"InpRiskReward":6.0},30))
bt.parallel(J)
