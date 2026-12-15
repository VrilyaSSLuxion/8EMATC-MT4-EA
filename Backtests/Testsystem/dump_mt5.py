# Liest (nur lesend) Balken aus dem Original-MT5 (RoboForex-Pro) und speichert sie als .npy
import MetaTrader5 as mt5, numpy as np, os, datetime as dt
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TF = {1: mt5.TIMEFRAME_M1, 5: mt5.TIMEFRAME_M5, 15: mt5.TIMEFRAME_M15, 30: mt5.TIMEFRAME_M30,
      60: mt5.TIMEFRAME_H1, 240: mt5.TIMEFRAME_H4, 1440: mt5.TIMEFRAME_D1}
mt5.initialize(path=r"C:\Program Files\RoboForex MT5 Terminal\terminal64.exe")
for s in ("XAUUSD", "BTCUSD"):
    for tf, c in TF.items():
        r = mt5.copy_rates_from_pos(s, c, 0, 99999)
        if r is None: r = mt5.copy_rates_from_pos(s, c, 0, 50000)
        np.save(os.path.join(HERE, "hst", f"{s}_mt5_{tf}.npy"), r)
        print(s, tf, len(r), dt.datetime.utcfromtimestamp(int(r[0]['time'])), '->', dt.datetime.utcfromtimestamp(int(r[-1]['time'])))
mt5.shutdown()
