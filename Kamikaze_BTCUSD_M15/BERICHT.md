# Kamikaze-Test 8EMATC – BTCUSD M15 (Grundlage Nr. 359)

> **Nur für Demo und Tests, nie für ein echtes Konto. Keine Anlageberatung.**

## Methode

- **Programm:** MetaTrader 4, Strategietester, Modell **Kontrollpunkte** (nicht „Jeder Tick“), Broker-Daten RoboForex, Konto in USD.
- **EA:** `8EMATC_EA_BTC_v17.00` (Ordner [`Versionen/v17`](../Versionen/v17)). Das ist v16 plus neue Kamikaze-Eingaben (Gruppe 60, `KZ_…`). Alle neuen Eingaben stehen in der Vorgabe auf AUS. Dann rechnet v17 genau wie v16. Das wurde nachgeprüft: Gold Nr. 73 und BTC Nr. 359 kommen mit v16 und v17 auf den Cent gleich heraus (+3.904,70 $ bei 542 Trades bzw. +12.967,87 $ bei 772 Trades).
- **Grundeinstellung:** Nr. 359 (BTC M15, Magic 8010359). Vorher wurden 18 Kandidaten mit 1 % Risiko in beiden Zeiträumen geprüft. Nur Nr. 359 war in beiden im Plus:
  - A: +1.227 $, PF 1,03
  - B: +12.968 $, PF 1,18
  - Alle Gold-Kandidaten lagen in A im Minus.
- **Zwei getrennte Zeiträume:**
  - A = 01.12.2022–01.12.2024
  - B = 01.12.2024–01.12.2026
- **Kamikaze-Regeln:**
  - Jeden Monat (K5: jeden Tag) gibt es neues Spielkapital von 10.000 $. Gewinne darüber gelten als abgehoben.
  - Fällt das Spielkapital unter 20 % (Crash), gibt es bis zur nächsten Periode keine neuen Trades.
  - Höchstens 50 Lots je Trade.
  - Lots unter dem Mindestlot werden auf das Mindestlot aufgerundet.
  - Im Tester liegt ein großes Konto (10 Mio. $) zugrunde, damit der Tester nicht vorher abbricht. Das Spielkapital steuert der EA selbst (`KZ_Capital=10000`).
- **Auswertung:**
  - Alle Zahlen in **Prozent vom Spielkapital**, je Monat aufsummiert (ohne Zinseszins).
  - „Crash-Monat“ heißt: der Monat endet bei −75 % oder schlechter.

## Varianten

| Nr. | Einstellung |
|---|---|
| K1 | 2 % Risiko + Martingale ×2, bis 3 Stufen, Spielkapital jeden Monat neu |
| K2 | 5 % Risiko + Martingale ×2, bis 3 Stufen, Spielkapital jeden Monat neu |
| K3 | 10 % Risiko, Spielkapital jeden Monat neu |
| K4 | 20 % Risiko, Spielkapital jeden Monat neu |
| K5 | 10 % Risiko, Spielkapital **jeden Tag** neu |

## Ergebnisse (Prozent vom Spielkapital, aufsummiert)

| Nr. | Summe A | Summe B | A ohne besten Monat | B ohne besten Monat | Monate im Minus | Crash-Monate | Größter Rückgang | PF A / B | Trades | Größte Position |
|---|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|
| K1 | −88 % | +308 % | −171 % | +191 % | 23 von 48 | 3 | 319 % | 0,97 / 1,09 | 1.473 | 0,7 Mio. $ |
| K2 | −583 % | −484 % | −1.053 % | −755 % | 36 von 48 | 32 | 1.255 % | 0,88 / 0,93 | 931 | 3,0 Mio. $ |
| K3 | −129 % | +1.078 % | −290 % | +815 % | 25 von 48 | 0 | 333 % | 0,97 / 1,18 | 1.485 | 1,1 Mio. $ |
| K4 | −608 % | +1.462 % | −802 % | +769 % | 31 von 48 | 22 | 1.284 % | 0,91 / 1,11 | 1.204 | 4,3 Mio. $ |
| K5 | **+116 %** | **+894 %** | **−21 %** | +752 % | 21 von 48 | 2 | 263 % | 1,03 / 1,19 | 1.485 | 0,4 Mio. $ |

Die Monatswerte stehen in `Monatsergebnisse_Prozent_vom_Spielkapital.csv`, alle Trades in `Export/`, die Sets in `Set-Dateien/`.

## Einschätzung

- **Nur K5 war in beiden Zeiträumen im Plus.** Im Zeitraum A hängt das aber an einem einzigen Monat (Juni 2023, +137 %). Ohne ihn ist auch K5 in A im Minus (−21 %).
- K3 und K4 sehen in B stark aus, verlieren aber in A. Der Gewinn kommt fast nur aus der guten Phase 2025/26.
- Die Martingale-Varianten bringen nichts. K2 verliert in beiden Zeiträumen deutlich und hat 32 Crash-Monate.
- **Fazit: Keine Variante überzeugt.** Die Grundeinstellung hat in 2022–24 nur einen Profitfaktor von 1,03. Mehr Risiko macht daraus keinen stabilen Vorteil, sondern vor allem größere Schwankungen.

## Was nicht geprüft wurde

- Nur **Kontrollpunkte**, kein „Jeder Tick“. Bei dieser EA-Einstellung (nur neue Kerze) liegen beide Modelle meist nur um etwa 1 % auseinander. Bei so großen Lots kann der Unterschied aber größer sein.
- **Hebel und Margin:** Die Positionen sind riesig im Verhältnis zu 10.000 $. Rechnerisch entspricht das einem Hebel von etwa 1:36 bis 1:430. Die Margin-Prüfung im EA nutzt die Broker-Daten des Testers und hat nie gekürzt. Ob ein echter Broker solche Positionen bei BTC erlaubt, ist **nicht** geprüft. Mit üblichem Krypto-Hebel wären viele Trades nicht möglich.
- **Swap** und echte Spreads bzw. Slippage bei großen Lots: Der Tester rechnet mit den hinterlegten Broker-Werten. Das wurde nicht gegen ein echtes Konto geprüft.
- Nur **eine** Grundeinstellung (Nr. 359) und nur BTC.
- **Martingale über den Monatswechsel:** Die Verlustserie zählt über den Monatswechsel weiter. Der neue Monat kann also schon mit einer erhöhten Stufe beginnen.
- Die Sets nutzen die Magic-Nummer 8010359, also dieselbe wie das normale Set Nr. 359. Sie dürfen deshalb **nicht** im selben Konto parallel laufen.
