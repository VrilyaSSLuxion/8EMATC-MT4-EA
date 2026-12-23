# -*- coding: utf-8 -*-
# v18: Marktphasen-Filter auf Gold H4 (Stop 1.5 ATR, CRV 5, 100 $ Risiko, Konto 100.000 $ damit kein Lauf vorzeitig endet)
# Regel VORHER festgelegt: Auswahl nur auf A = 2005-2015, Urteil auf B = 2016-2025.
# Dazu: Gleichheitstest v18 (Filter aus) gegen v16 und die Website-Sets 383/451/470 auf aelteren Jahren.
import sys,os,glob,shutil,threading,queue; H=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,H)
import bt
bt.EXPERT={"XAUUSD":"8EMATC_EA_GOLD_v18","BTCUSD":"8EMATC_EA_BTC_v18"}
J=[]
def add(tag,sym,tf,von,bis,over,sp=30,dep=100000): J.append((tag,sym,tf,von,bis,over,sp,dep))
G={"InpAtrSlMult":1.5,"InpRiskReward":5.0}
add("P18-GLEICH-H4","XAUUSD","H4","2005.01.01","2019.12.31",G,30,10000)
F={"AUS":None}
def f(n,m,per,cmp,lim,rank=0): F[n]={"Phase_Active":1,"Phase1_Method":m,"Phase1_TF":0,"Phase1_Period":per,"Phase1_Compare":cmp,"Phase1_Limit":float(lim),"Phase_UseRank":rank}
f("ADX14>20",1,14,1,20); f("ADX14>25",1,14,1,25); f("ADX14>30",1,14,1,30); f("ADX14<20",1,14,2,20)
f("CHOP14<38.2",2,14,2,38.2); f("CHOP14<50",2,14,2,50); f("CHOP14<61.8",2,14,2,61.8); f("CHOP14>50",2,14,1,50)
f("ER10>30",3,10,1,30); f("ER20>30",3,20,1,30); f("ER20<30",3,20,2,30)
f("R2-20>30",4,20,1,30); f("R2-20>60",4,20,1,60)
f("ATRV14>100",5,14,1,100); f("ATRV14<100",5,14,2,100)
f("BB20-Rang>50",6,20,1,50,1); f("BB20-Rang<50",6,20,2,50,1)
f("KANAL20-Rang>50",7,20,1,50,1); f("AUTO30>0",8,30,1,0); f("VARV30>100",9,30,1,100); f("STEIG20>10",10,20,1,10)
f("ADX14-Rang>50",1,14,1,50,1); f("CHOP14-Rang<50",2,14,2,50,1)
for n,o in F.items():
    for a,von,bis in (("A","2005.01.01","2015.12.31"),("B","2016.01.01","2025.12.31")):
        d=dict(G); d.update(o or {}); add("P18-%s-%s"%(a,n),"XAUUSD","H4",von,bis,d)
def setlesen(nr):
    p=glob.glob(os.path.join(H,"..","GitHub-8EMATC-MT4-EA","Sets","%d-*.set"%nr))[0]; o={}
    for z in open(p,encoding="cp1252"):
        k,_,v=z.strip().partition("=")
        if "," in k or not v: continue
        try: o[k]=float(v) if "." in v else int(v)
        except ValueError: pass
    o.update({"InpLotMode":2,"InpRiskMoney":100.0,"Ask_Active":0,"ShowDashboard":0,"Show_Lines":0}); o.pop("InpMagic",None)
    for k in ("InpAtrSlMult","InpRiskReward","ATRSL_Mult"): o[k]=float(o[k])
    return o
for nr in (383,451):
    for von,bis in (("2022.07.01","2023.06.30"),("2023.07.01","2024.06.30"),("2024.07.01","2025.05.31"),("2025.06.01","2026.05.28")):
        add("W18-%d-%s"%(nr,von[:7]),"XAUUSD","M15",von,bis,setlesen(nr))
add("W18-470-2022.12","BTCUSD","M15","2022.12.01","2024.01.31",setlesen(470),1500)
add("W18-470-2026.05","BTCUSD","M15","2026.05.01","2026.10.31",setlesen(470),1500)
fertig=bt.erledigt(); q=queue.Queue(); [q.put(j) for j in J if j[0] not in fertig]; print(q.qsize(),"offen",flush=True)
def w(term):
    while True:
        try: tag,sym,tf,von,bis,o,sp,dep=q.get_nowait()
        except queue.Empty: return
        if shutil.disk_usage("C:\\").free<1.5e9: print("STOPP: zu wenig Platz auf C:",flush=True); return
        try: bt.run(tag,sym,tf,von,bis,o,term,spread=sp,deposit=dep)
        except Exception as e: print("FEHLER",tag,e,flush=True)
T=[threading.Thread(target=w,args=(t,)) for t in bt.TERMS]; [t.start() for t in T]; [t.join() for t in T]; print("fertig",flush=True)
