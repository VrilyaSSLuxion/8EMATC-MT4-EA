# 8 EMA Trend Continuation EA (MetaTrader 4)

Expert Advisor für Gold und BTC. Er steigt in Trendrichtung ein, wenn der Kurs an die EMA 8 zurückläuft und dort abgewiesen wird.

**Erklärung mit Bildern und alle Backtests zum Durchklicken: [vrilyassluxion.github.io/tools/8ematc](https://vrilyassluxion.github.io/tools/8ematc/)**

![Gold M15, Long mit Set Nr. 451](Bilder/gold-long.jpg)

## Was liegt wo?

| Ordner | Inhalt |
|---|---|
| [`EA/`](EA) | aktuelle Version v16 für Gold, BTC und Universal (`.mq4` Quellcode, `.ex4` fertig) |
| [`Versionen/`](Versionen) | alle Versionen v1 bis v18, auch als [Tags](../../tags), Änderungen in [VERSIONS.md](VERSIONS.md) |
| [`Kamikaze_BTCUSD_M15/`](Kamikaze_BTCUSD_M15/BERICHT.md) | 🔥 Kamikaze-Test (nur Demo): 5 Varianten mit hohem Risiko auf Nr. 359, Sets, Trades, Bericht. Ergebnis: keine Variante überzeugt |
| [`Zeitrahmen_Test_Gold_BTC/`](Zeitrahmen_Test_Gold_BTC/BERICHT.md) | 🕒 Zeitrahmen-Test v16 (181 Läufe): Gold M5–H4 und BTC H1/M30, mit Gegenprobe auf älteren Jahren. Ergebnis: kein belastbarer Vorteil, am wenigsten schlecht Gold H4 ATR 1.5 / RR 5 |
| [`Phasenfilter_Test_v18/`](Phasenfilter_Test_v18/BERICHT.md) | 🌊 Phasenfilter-Test v18: 23 Filter auf Gold H4 und die Sets 383, 451, 470 auf älteren Jahren. Ergebnis: ADX über 20 hilft etwas, kein belastbarer Vorteil; Nr. 383 fällt auf älteren Jahren durch |
| [`Sets/`](Sets) | 474 Set-Dateien, eine je Backtest, dazu eine Übersicht als CSV |
| [`Backtests/Berichte/`](Backtests/Berichte) | die Original-Berichte aus dem MT4-Strategietester |
| [`Backtests/Testsystem/`](Backtests/Testsystem) | Skripte, mit denen die Tests liefen |

Die Nummer ist überall dieselbe: Test 470 = Set `470-…set` = Bericht `470.htm` = Magic-Nummer 801**0470**.

## So funktioniert der Einstieg

1. **Richtung:** Kurs über der EMA = nur Long, darunter = nur Short.
2. **Signalkerze:** Der Docht berührt oder durchsticht die EMA, höchstens 25 % des Körpers liegen auf der falschen Seite.
3. **Kerzenmuster:** je nach Set nötig, ausreichend oder egal.
4. **Trade:** Stop = ATR(14) × Faktor, Ziel = Stop-Abstand × CRV, ein Trade gleichzeitig.

## Beste Sets

| Nr. | Markt | Regel | Ergebnis (aus 10.000 $) | Profitfaktor | Rückgang | Trades/Tag | Kontrolle auf anderem Zeitraum |
|---|---|---|---|---|---|---|---|
| [**470**](Sets/470-BTC-M15-RejOderMuster-EMA13-SL3-CRV2-Risiko2Pz.set) | BTC M15 | Rejection oder Muster, EMA 13, Stop 3 × ATR, CRV 1:2, 2 % Risiko | +10.362 $ in 175 Tagen | 1,31 | 26 % | 1,3 | davor +1.020 $ (Nr. 459, 1 % Risiko) |
| [**383**](Sets/383-GOLD-M15-RejUndMuster-Stufen-SL2-CRV3-Risiko1Pz.set) | Gold M15 | Rejection und Muster, EMA 8, Stop 2 × ATR, CRV 1:3, Manager-Stufen (= Nr. 338) | +10.757 $ in 233 Tagen | 1,20 | 28 % | 1,9 | 2025: +1.320 $, nur knapp im Plus (Nr. 380) |
| [**451**](Sets/451-GOLD-M15-RejUndMuster-SL3-CRV3-Risiko1Pz.set) | Gold M15 | Rejection und Muster, EMA 8, Stop 3 × ATR, CRV 1:3 | +14.292 $ in 233 Tagen | 1,35 | 30 % | 0,7 | 2025: +2.429 $, fast nur aus dem Oktober (Nr. 467) |

Von 474 Tests waren 180 im Plus, 96 wurden nach hohem Verlust abgebrochen. Von 31 Kontrolltests auf anderen Zeiträumen waren 10 im Plus. Bei so vielen Versuchen sehen einige Ergebnisse allein durch Zufall gut aus. Martingale- und Leiter-Sets sind als Versuch enthalten und nicht empfohlen.

## Installieren

1. `.ex4` aus [`EA/`](EA) nach `MQL4/Experts` kopieren (MT4: Datei → Datenordner öffnen), im Navigator „Aktualisieren“.
2. EA auf den Chart ziehen: Gold-EA auf XAUUSD, BTC-EA auf BTCUSD, Zeitrahmen wie im Set.
3. Eingaben → Laden → Set-Datei wählen. Zuerst im Demo-Konto testen.

## Wie getestet wurde

MT4-Strategietester Build 1492, „Jeder Tick“ aus M1-Daten, Startkapital 10.000 $, fester Spread 0,30 $ (Gold) und 15 $ (BTC). Gold Juni 2025 bis Oktober 2026, BTC April bis Oktober 2026 (bis 27.07.2026 Ticks aus M5-Daten). Abbruch bei 50 % Verlust, bei elf Martingale-Tests erst bei 90 %.

*Backtests zeigen die Vergangenheit und sind keine Zusage für die Zukunft. Keine Anlageberatung.*
