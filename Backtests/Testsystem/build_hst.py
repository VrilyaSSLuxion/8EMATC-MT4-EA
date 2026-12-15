# Baut die Historie fuer die MT4-Testkopien:
#  - MT4-Original-Historie (RoboForex-DemoPro) lesen
#  - Luecken in M1 mit den M1-Balken aus MT5 (RoboForex-Pro, gleiche Kurse) fuellen
#  - kleine Timeframes ab 2025 kuerzen (weniger RAM im Tester)
import struct, mmap, os, sys, datetime as dt
import numpy as np
SRC = r"C:\Users\NAME\AppData\Roaming\MetaQuotes\Terminal\<MT4-DATENORDNER>\history\RoboForex-DemoPro"
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(HERE, "hst", "RoboForex-DemoPro")
os.makedirs(OUT, exist_ok=True)
CUT = int(dt.datetime(2025, 1, 1, tzinfo=dt.timezone.utc).timestamp())
REC = struct.Struct('<qddddqiq')  # time, open, high, low, close, tick_volume, spread, real_volume

def read(p):
    with open(p, 'rb') as f:
        hdr = f.read(148); d = f.read()
    n = len(d) // 60
    a = np.frombuffer(d[:n*60], dtype=np.dtype([('t','<i8'),('o','<f8'),('h','<f8'),('l','<f8'),('c','<f8'),('v','<i8'),('s','<i4'),('rv','<i8')]))
    return hdr, a

def write(p, hdr, a):
    with open(p, 'wb') as f:
        f.write(hdr); f.write(a.tobytes())

for sym in ("XAUUSD", "BTCUSD"):
    for tf in (1, 5, 15, 30, 60, 240, 1440, 10080, 43200):
        src = os.path.join(SRC, f"{sym}{tf}.hst")
        if not os.path.exists(src): continue
        hdr, a = read(src)
        a = a.copy()
        mp = os.path.join(HERE, "hst", f"{sym}_mt5_{tf}.npy")
        if tf <= 1440 and os.path.exists(mp):
            m5 = np.load(mp)
            have = set(a['t'].tolist())
            add = [x for x in m5 if int(x['time']) not in have]
            if add:
                b = np.zeros(len(add), dtype=a.dtype)
                b['t'] = [int(x['time']) for x in add]; b['o'] = [x['open'] for x in add]; b['h'] = [x['high'] for x in add]
                b['l'] = [x['low'] for x in add]; b['c'] = [x['close'] for x in add]; b['v'] = [int(x['tick_volume']) for x in add]
                b['s'] = [int(x['spread']) for x in add]; b['rv'] = [int(x['real_volume']) for x in add]
                a = np.concatenate([a, b]); a.sort(order='t')
            print(f"{sym} {tf}: {len(add)} Balken aus MT5 ergaenzt")
        if tf <= 30:
            a = a[a['t'] >= CUT]
        write(os.path.join(OUT, f"{sym}{tf}.hst"), hdr, a)
        print(f"{sym}{tf}: {len(a)} Balken {dt.datetime.utcfromtimestamp(int(a['t'][0]))} -> {dt.datetime.utcfromtimestamp(int(a['t'][-1]))}")
for f in ("symbols.raw", "symgroups.raw", "symbols.sel"):
    with open(os.path.join(SRC, f), 'rb') as i, open(os.path.join(OUT, f), 'wb') as o: o.write(i.read())
