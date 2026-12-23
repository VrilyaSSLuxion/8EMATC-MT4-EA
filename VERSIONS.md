# Versionsübersicht — 8 EMA Trend Continuation EA

**Regel: Jede Version bleibt erhalten. Neue Versionen bekommen eine neue, aufsteigende Nummer — nie überschreiben.**

Aktuellste Version: **v16.00** (Ordner `EA/`)

| Version | Datei | Status | Inhalt |
|---|---|---|---|
| v1.00 | `EMA8_TrendContinuation_EA_v1.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | Basisversion |
| v2.00 | `EMA8_TrendContinuation_EA_v2.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | Rejection-Logik, Alignment, Trendfilter |
| v3.00 | `8EMA_TC_EA_v3.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | Manager-Grundgerüst |
| v4.00 | `8EMATC_EA_BTC_v4.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | Werte aus Manager Slot 1 (BTCUSD) |
| v4.00 | `8EMATC_EA_GOLD_v4.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | Werte aus Manager Slot 3 (XAUUSD) |
| v4.00 | `8EMATC_EA_UNIVERSAL_v4.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | Werte aus Manager Slot 2 (GBPUSD) |
| v5.00 | `8EMATC_EA_BTC_v5.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | BTCUSD |
| v5.00 | `8EMATC_EA_GOLD_v5.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | XAUUSD |
| v5.00 | `8EMATC_EA_UNIVERSAL_v5.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | universal |
| v6.00 | `8EMATC_EA_BTC_v6.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | BTCUSD |
| v6.00 | `8EMATC_EA_GOLD_v6.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | XAUUSD |
| v6.00 | `8EMATC_EA_UNIVERSAL_v6.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | universal |
| v7.00 | `8EMATC_EA_BTC_v7.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | BTCUSD |
| v7.00 | `8EMATC_EA_GOLD_v7.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | XAUUSD |
| v7.00 | `8EMATC_EA_UNIVERSAL_v7.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | universal |
| v8.00 | `8EMATC_EA_BTC_v8.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | BTCUSD |
| v8.00 | `8EMATC_EA_GOLD_v8.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | XAUUSD |
| v8.00 | `8EMATC_EA_UNIVERSAL_v8.00.mq4` | kompiliert, 0 Fehler / 0 Warnungen | universal |

Ab v4.00 heißt die Datei `8EMATC_EA_<VARIANTE>_vX.YY.mq4`. Die beiden alten Dateien behalten ihren alten Namen und bleiben unverändert liegen.

Grundlage für v3.00: `-21082026-Slot-75-Claude-59-V.134.mq4` (SL/TP-Manager V.134).

---

## v1.00

Erste Fassung.

- Zwei Einstiegslogiken: A) Pullback an die EMA8 + Bestätigungskerze · B) EMA8 Close-Cross · beide gemeinsam
- Trendfilter: EMA8-Steigung, optional langsame EMA (50), optional höherer Timeframe
- Positionsgröße nach Risiko in % oder fest, mit Margin-Prüfung
- SL: Swing / ATR / fest / EMA8 — TP: RR / ATR / fest / keiner
- Break-Even in R, optionaler Teilverkauf, Trailing (fix / ATR / EMA8)
- Spread-Filter, Handelszeiten- und Wochentagsfilter, Tagesverlustlimit
- Einfaches Info-Panel (Symbol, Trend, Spread, offene Trades, Risiko, Equity, Tages-P/L, Status)

## v2.00

Alles aus v1.00 bleibt enthalten. Neu hinzugekommen:

1. **Timeframe-Alignment** — bis zu 4 Timeframes, mindestens N müssen übereinstimmen (Standard M1/M3/M5, min. 2). Höhere Timeframes werden nicht erzwungen.
2. **Synthetische Timeframes** — M2, M3, M4, M6, M10, M12, M20, H2, H3, H6, H8, H12 werden aus dem nächstkleineren Standard-Timeframe selbst aggregiert. Damit funktioniert M1+M3 in MT4.
3. **Rejection-Setup** — Docht darf die EMA8 durchstechen, entscheidend ist die Lage des Körpers (`InpMaxBodyBeyondEmaPct` = 25 %). Die EMA darf diagonal durch den Körper schneiden. `InpInvalidateBodyPct` verwirft das Setup.
4. **Kerzenfarbe als eigener Modus** — egal (Standard) / passend zur Richtung / invertiert. Ein roter Hammer im Long-Setup zählt.
5. **14 Kerzenmuster** — Hammer, Shooting Star, Engulfing, Inverted Hammer, Hanging Man, Piercing Line, Dark Cloud Cover, Morning/Evening Star, Harami, Marubozu, Three White Soldiers / Black Crows. Einzeln schaltbar.
6. **10 Geometrie-Parameter in Prozent** für die Muster.
7. **Marktstruktur HH/HL vs. LH/LL** über Fraktale. Range = kein Trade.
8. **Trendfilter-Block** — Modus Auto / aus / nur Buy / nur Sell, EMA fast 20 und slow 50 auf zwei Timeframes (M15/M15), „Trend unklar = kein Einstieg".
9. **Tagesfilter** — D1 EMA21, Master-Schalter (Standard aus), MA-Methode und Preisbasis als Dropdown.
10. **Zwei neue SL-Modi** — Tief/Hoch der Setup-Kerze und letztes Struktur-Swing.
11. **Chart-Pfeile** — grün für Long, rot für Short, Größe und Farbe einstellbar.
12. **Dashboard in drei Panels** über `Comment()`.

## v3.00 — Manager-Edition

Neue Datei: `8EMA_TC_EA_v3.00.mq4` · 4785 Zeilen · 718 Einstellungen · 40 Gruppen.

**Der Bauplan hat sich umgedreht.** Bis v2.00 war der 8-EMA-EA das Ganze und brachte eine eigene, einfache Verwaltung mit. Ab v3.00 ist der SL/TP-Manager V.134 das Grundgerüst, und die 8-EMA-Logik sitzt als Einstiegsmodul darauf.

Die Arbeitsteilung: **Der 8-EMA-Teil sucht das Setup und öffnet die Order. Ab dem Moment, in dem die Position offen ist, gehört sie dem Manager-Motor.**

### Aus dem Manager übernommen

1. **Echtes Dashboard** statt `Comment()` — Hintergrundfläche (`OBJ_RECTANGLE_LABEL`) mit Rahmen, alle Zeilen als Chart-Objekte. Das alte Panel war nur durchsichtige Schrift ohne Hintergrund.
2. **Kopfzeile**: Datum · Uhrzeit · Broker · Kontowährung · Balance · Hebel, mit Trennlinien.
3. **Button-Leiste** `ON` · `BE` · `TS` · `R` · `[-]` — Power schaltet Einstieg und Verwaltung, BE und TS schalten die Stufen, R setzt die Zähler zurück, `[-]` klappt das Panel ein. Der Zustand überlebt Timeframe-Wechsel und Neustart (GlobalVariables).
4. **BE-Stufen 1–10** mit Auslöser, SL-Ziel und Teil-Schluss je Stufe. Standard 1:1 aus dem Manager: 1.5R/2R/3R/4R/5R mit 25/20/15/15/10 % Teilverkauf, Stufen 6–10 als Reserve aus.
5. **Trailing-Stufen 1–10** mit Start, Abstand und Schrittweite. Standard 5.01R bis 14R, Abstand von 1.00R auf 0.10R enger werdend.
6. **ATR-System** — Rohwert (Timeframe, Periode, Glättung Wilder/SMA/EMA) und daraus `1 R` über `ATRSL_Mult`. Alle Stufen rechnen gegen dasselbe 1 R.
7. **ATR-SL-Modi** 0–3: aus · Anker Einstieg eingefroren · Anker Einstieg laufend · Anker Preis (Trailing).
8. **ATR-TP** als Vielfaches von 1 R (Standard 20×).
9. **Strict Mode und SL-Rückholung** — der beste je erreichte SL wird gemerkt und ein manuelles Aufweiten zurückgeholt.
10. **Nachziehen über Stufen hinweg** — der SL wird auf das Niveau gezogen, das der aktuelle Gewinn rechtfertigt, auch wenn eine Stufe als erledigt markiert ist.
11. **Hand-SL** — ein von Hand verschobener SL kann akzeptiert statt zurückgeholt werden, getrennt für „weiter weg" und „näher heran".
12. **Stufen-Merker an der Position**, nicht nur am Ticket. Nach einem Teil-Schluss hat MT4 eine neue Ticketnummer — ohne den Merker fängt die Restposition wieder bei Stufe 1 an und schließt ein zweites Mal einen Teil.
13. **SL an der Kerze** und **SL an der gleitenden Linie** als nachgelagerte Struktur-Stopps.
14. **Overshoot-Schutz** — Gnadenfrist ohne wirksamen SL plus harte Notbremse, wahlweise in festen Pips oder als ATR-Vielfaches.
15. **Absolute Kursmarken** statt Pips, mit eigener Freigabe für BE- und Trailing-Stufen.
16. **Alle Positionen schließen** bei Gesamtgewinn oder Gesamtverlust, dazu Einzel-Schlüsse je Order.
17. **Timer-Antrieb** — der EA arbeitet auch auf einem Chart ohne Ticks.
18. **Panel bleibt vorne** — kommt ein Indikator dazu, wird das Dashboard neu aufgebaut.

### Neu in v3.00

19. **Zeitfilter je Wochentag** — Hauptschalter (Standard **false**), pro Tag ein/aus und eine eigene Zeile `"HH:MM-HH:MM"` in Serverzeit. Ist die Endzeit kleiner als die Startzeit, läuft das Fenster über Mitternacht. Standard Mo–So `21:59-02:00`.
20. **Einstiegslogik erweitert** um „Rejection ODER Close-Cross" — das ist jetzt der Standard.
21. **Entry-SL- und Entry-TP-Dropdown** zusätzlich zum Manager-System. Standard bei beiden ist **„aus: der Manager rechnet"**, damit ab Werk exakt die Manager-Einstellungen greifen.
22. **Alle Auswahllisten durchnummeriert** (`0 - …`, `1 - …`) wie im Manager.
23. **Timeframe-Matrix und Statistik-Block** aus v2.00, jetzt als Chart-Objekte im Manager-Stil statt als Kommentartext.

### Voreinstellungen nach Vorgabe

| Einstellung | Wert |
|---|---|
| Max. Spread | **1.8 Pips** |
| Einstiegslogik | **3 — Rejection ODER Close-Cross** |
| Positionsgröße | **0 — feste Lotgröße** (0.10) |
| Max. gleichzeitig offene Trades | **10** |
| Max. 1 Trade je Richtung | **false** |
| Max. Tagesverlust | **0 = aus** |
| Zeitfilter | **false** (Fenster Mo–So `21:59-02:00` hinterlegt) |
| SL/TP, BE, Trailing, ATR, Overshoot | **wie im SL/TP-Manager V.134** |

## v4.00 — drei Varianten, Werte aus dem Manager V.134

Neue Namensform ab hier: `8EMATC_EA_<VARIANTE>_vX.YY.mq4`.

| Datei | Werte aus | Magic | Max. Spread |
|---|---|---|---|
| `8EMATC_EA_BTC_v4.00.mq4` | Manager **Slot 1 - BTCUSD** | 8080801 | **1618** |
| `8EMATC_EA_GOLD_v4.00.mq4` | Manager **Slot 3 - XAUUSD** | 8080803 | **33** |
| `8EMATC_EA_UNIVERSAL_v4.00.mq4` | Manager **Slot 2 - GBPUSD** | 8080802 | 3.0 |

Alle drei kompilieren mit 0 Fehlern, 0 Warnungen. Der Code ist in allen drei
Dateien identisch - unterschiedlich sind ausschliesslich die Voreinstellungen.

### Was sich gegenueber v3.00 geaendert hat

1. **Drei Varianten statt einer.** Jede bringt die Pip-Werte des passenden
   Manager-Slots mit: SL/TP, alle zehn BE-Stufen, alle zehn Trailing-Stufen,
   Overshoot-Schwellen, Legacy BE/TS und die absoluten Kursmarken.
2. **Reihenfolge der Einstellungen korrigiert.** Jetzt: Grundschalter -
   **BE-Stufen 1-10 mit Teilprofiten** - **Trailing-Stufen 1-10** - danach erst
   die allgemeinen Teil-Schluss-Optionen (neue Gruppe 15). In v3.00 standen die
   Teil-Schluss-Schalter vor den BE-Stufen.
3. **Gruppen neu nummeriert** - aus 15-40 wurde 16-41.
4. **Eigene Magic Number je Variante**, damit alle drei parallel auf einem
   Konto laufen koennen, ohne sich die Positionen gegenseitig zu verwalten.
5. **Dashboard-Titel und Order-Kommentar** tragen die Variante
   (`-8EMATC-BTC-`, `-8EMATC-GOLD-`, `-8EMATC-UNI-`).

### Die Pip-Werte im Vergleich

| Einstellung | BTC (Slot 1) | GOLD (Slot 3) | UNIVERSAL (Slot 2) |
|---|---|---|---|
| SL_Pips / TP_Pips | 6000 / 120000 | 300 / 6000 | 50 / 1000 |
| BE-Stufe 1 Trigger / SL | 9000 / 60 | 450 / 3 | 75 / 1 |
| BE-Stufe 2 Trigger / SL | 12000 / 6000 | 600 / 300 | 100 / 50 |
| BE-Stufe 3 Trigger / SL | 18000 / 12000 | 900 / 600 | 150 / 100 |
| BE-Stufe 4 Trigger / SL | 24000 / 18000 | 1200 / 900 | 200 / 150 |
| BE-Stufe 5 Trigger / SL | 30000 / 24000 | 1500 / 1200 | 250 / 200 |
| TS-Stufe 1 Start / Abstand / Step | 30001 / 6000 / 60 | 1501 / 300 / 3 | 251 / 50 / 1 |
| TS-Stufe 10 Start / Abstand | 84000 / 600 | 4200 / 30 | 700 / 5 |
| Overshoot Notbremse | 18000 | 900 | 150 |
| Legacy BE Trigger / Shift | 9000 / 60 | 450 / 3 | 75 / 1 |
| Legacy TS Trigger / Abstand / Step | 18000 / 6000 / 60 | 900 / 300 / 10 | 150 / 50 / 1 |
| Kursmarken SL / TP | 50000 / 150000 | 3930 / 5600 | 1.03265 / 2.115 |

Die ATR-Werte sind in allen drei Manager-Slots identisch und daher auch in allen
drei Varianten gleich: ATR M5, Periode 14, Wilder, `ATRSL_Mult = 0.5`
(Anker Einstieg, laufend), `ATRTP_Mult = 20`. Die BE-/TS-Stufen rechnen im
Standard ueber `UseATR = true` - die festen Pip-Werte oben greifen also nur,
wenn man auf feste Pips umschaltet.

## v5.00 — Feinschliff nach Durchsicht

Wieder drei Dateien, gleicher Code, nur andere Voreinstellungen.

### Geaendert

1. **Magic Number dreistellig** — BTC **801**, UNIVERSAL **802**, GOLD **803**.
2. **Einstiegslogik Standard = 4** (Rejection UND Muster, streng). Vorher 3.
3. **Tagesfilter praeziser**: `InpDailyMaSlopeMustAgree` prueft die Steigung jetzt
   ueber `InpDailyMaSlopeBars` Kerzen (Standard 3) und vergleicht sie gegen
   `InpDailyMaSlopeMinPct` — die Mindeststeigung **in Prozent des MA-Werts**.
   Prozent statt Punkte, damit dieselbe Schwelle auf EURUSD bei 1.08 und auf
   BTCUSD bei 95000 dasselbe bedeutet. Standard 0.0 = jede Steigung zaehlt.
4. **Dritter Modus fuer die Positionsgroesse**: `2 - Risiko als fester Geldbetrag
   je Trade`, `InpRiskMoney = 100.0`. Standard bleibt `0 - feste Lotgroesse` (0.10).
5. **Max. Tagesverlust = 33.4 %** (vorher 0 = aus).
6. **Entry-SL**: `InpAtrSlMult` von 1.5 auf **1.0**. `InpSlFixedPips` je Variante
   auf den Manager-Wert: BTC **6000**, GOLD **300**, UNIVERSAL **50**.
7. **Entry-TP**: `InpRiskReward` von 2.0 auf **3.0**. `InpTpFixedPips` je Variante
   auf den Manager-Wert: BTC **120000**, GOLD **6000**, UNIVERSAL **1000**.
8. **Klarere Beschriftungen** bei `InpRequireHHandHL` (gilt symmetrisch fuer
   HH+HL aufwaerts und LH+LL abwaerts) und `InpPatternAsFilter` (Zusatzsieb,
   bei Einstiegsmodus 2/4/6 ueberfluessig).

## v6.00 — Dashboard 1:1 wie im SL/TP-Manager

925 Einstellungen in 47 Gruppen. Das Dashboard wurde komplett neu gebaut:
oben der Manager-Block Zeile fuer Zeile wie in V.134, darunter der 8-EMA-Block
mit allem, was der Manager nicht kennt. **Nichts steht doppelt.**

### Neu im Manager-Block (vorher nicht da)

1. **`-Modus:`** Ganzes Konto / Nur eigene Trades (folgt `ManageForeignTrades`).
2. **`-Suffix:`** zeigt den Broker-Zusatz am Symbolnamen (`.m`, `#`, `pro` ...)
   oder `Off`, wenn keiner da ist.
3. **`-1-[ON]-SYMBOL | SL-… | TP-…`** — Slot-Zeile mit Slot-Nummer wie im Manager.
4. **`-Price-SYMBOL: … | -D.-Change: …`** — Kurs und Tagesveraenderung,
   wahlweise in Pips oder Kurswaehrung.
5. **`-YD.-Range: … | -D.-Range: …`** — Spanne von gestern und heute.
6. **`-Sp.: … | -min.: … | -max.: … | -0-Sp.: …`** — Spread mit Tages-Minimum,
   -Maximum und Durchschnitt. Faerbt sich rot, sobald `InpMaxSpreadPips`
   ueberschritten ist.
7. **`-ATR-(M5/14): … -=- … | -SL: … | -M:-2.-E-LIVE-`** samt **[SET]-Button**.
   Ein Klick friert den aktuellen ATR als festen SL ein und der ATR-SL-Modus
   schweigt solange; nochmal geklickt gibt er ihn wieder frei. Die Zeile bricht
   an MT4s 63-Zeichen-Grenze automatisch in ein Anschluss-Label um.
8. **`-1- -Trades: … | -L: … | -W: … | -Profit: …`** — Trades des heutigen Tages.
9. **`-Winrate: … | -BE-RR: … | -O.-RR: …`** — Trefferquote, das CRV das sie
   gerade ausgleicht, und der Aufschlag darauf (`ORR_Multiplier`).
10. **`-DD-Min.: … | -DD-Max.: … | -0-DD.: …`** — wie weit die heutigen
    GEWINN-Trades zwischenzeitlich ins Minus liefen. Die Zahl zeigt, ob der
    SL zu eng sitzt.
11. **`-Floating: … | -B: … | -S: …`** — schwebender Gewinn, getrennt nach
    Buy und Sell.
12. **`-Est.Loss: … -=- …%`** und **`-Est.Profit: … -=- …%`** — was es kostet,
    wenn alle SL treffen, und was es bringt, wenn alle TP treffen.

### Der 8-EMA-Block darunter

`-Entry:` · `-Trend:` / `-Struktur:` · `-EMA8:` / `-Abstand:` ·
`-Offene Trades:` / `-Risiko:` · `-Equity:` / `-Frei:` · `-Status:` ·
Timeframe-Matrix mit `-Aligned:` · Gesamt-Statistik (Profit Factor,
P/L gesamt, bester/schlechtester Trade, max. Equity-Drawdown).

### Bewusst NICHT doppelt

Spread, ATR, BE/TS, Floating, Trades, Gewinner/Verlierer und Winrate stehen
**nur** im Manager-Block oben. Der 8-EMA-Block zeigt darunter ausschliesslich
Zahlen, die es dort nicht gibt: der Manager rechnet je Tag, die Gesamt-Statistik
unten ueber die ganze Historie.

## v7.00 — Abstaende und ATR-Zeile exakt wie im Manager

Reine Darstellungskorrektur nach dem Vergleich der beiden Screenshots.
Am Handel und an der Verwaltung aendert sich nichts.

1. **ATR-Modus-Kuerzel wird nicht mehr abgeschnitten.** Es hing starr am
   [SET]-Button mit fester Breite `ATRSL_Mode_Width = 62` - zu wenig fuer
   `-M:-2.-E-LIVE-`, deshalb stand da nur `-M:-2.-E-LIV`. Jetzt haengt es wie
   im Manager **direkt hinter der ATR-Zeile**, deren Pixelbreite dafuer
   gemessen wird. Neuer Schalter `ATRSL_Mode_Anchor` mit drei Optionen:
   `0` hinter der ATR-Zeile (Standard, wie im Manager) · `1` vom [SET]-Button
   aus nach links (feste Breite) · `2` von der linken Kante aus.
2. **Strict-Mode-Zeile enger.** `StrictLabelOffset` 105 -> **65**,
   `StrictValueOffset` 190 -> **145** - das sind die Manager-Werte. Vorher
   klafften zwischen `-Suffix:`, `| -Strict Mode:` und dem Wert grosse Luecken.
3. **Panel kuerzer.** `Dashboard_Height` 760 -> **718**. Unter der letzten
   Zeile stand rund eine halbe Handbreit leerer Hintergrund.
4. **Luecken im 8-EMA-Block geschlossen.** `TradesValueOffset` 95 -> 88,
   `RiskLabelOffset` 130 -> 122, `RiskValueOffset` 185 -> 168,
   `FreeMarginLabelOffset` 140 -> 115, `FreeMarginValueOffset` 185 -> 155.
5. **Matrix-Kopfzeile ausgerichtet.** Sie benutzt jetzt dieselben
   Spaltenbreiten wie die Zeilen darunter (`" TF      Struktur EMA8  Gesamt"`).

## v8.00 — der komplette Manager als Basis

1056 Einstellungen in 51 Gruppen. Der Manager ist jetzt vollstaendig portiert -
inklusive der beiden Bloecke, die bisher fehlten, und in **seiner** Reihenfolge.

### Reihenfolge jetzt exakt wie im Manager (Slot 1)

```
 1-13  8 EMA Trend Continuation (Einstiegslogik)
 14    Manager - Allgemein
 15    Schliess-Protokoll und Reihenfolge
 16    Strict Mode
 17    SL/TP (feste Pips)          <- Legacy SL/TP
 18    SL-Overshoot-Schutz
 19    ATR Rohwert
 20    ATR als SL  (hier steht 1 R)
 21    ATR als TP
 22    Absolute Kursmarken
 23    Stufen-System (Grundschalter + Teil-Schluesse + SL-Halten)
 24    SL von Hand verschieben (+ Stufen-Merker)
 25    SL an der Kerze
 26    SL an der gleitenden Linie
 27    Legacy BE / TS
       BE-STUFEN 1-10 mit Teilprofiten
       TRAILING-STUFEN 1-10
 28    Einzelne Order schliessen
 29    Alle Positionen schliessen
 30    Verlust-Ausgleich / Profit-Ziel      <- NEU
 31    Martingale allgemein                 <- NEU
 32    Martingale Formel + MG-Stufen 1-20   <- NEU
 33    Zeitfilter
 34-51 Dashboard
```

### Neu: Verlust-Ausgleich / Profit-Ziel (Gruppe 30)

Holt einen frueheren Verlust wieder herein. Standardwerte 1:1 aus dem Manager:

| Einstellung | Wert |
|---|---|
| `Recover_Active` | **true** |
| `Ref_Basis` | **2 - Summe aller Verlust-Trades heute** (9 Modi im Dropdown) |
| `Recover_BufferType` / `BufferValue` | Prozent / **33.34 %** |
| `ProfitMult_Active` / `Value` | false / 2.0 |
| `Recover_MinBEStages` | 0 |
| `Recover_PartialOnly` | **true** |

`PartialOnly` schliesst nur so viele Lots, wie den Zielbetrag decken - der Rest
laeuft mit Stufen und Trailing weiter. Der Schluss laeuft ueber dieselbe Routine
wie die Teil-Schluesse der BE-Stufen, damit die Stufen-Merker auf das
Nachfolge-Ticket uebergehen. `MinBEStages` haelt den Ausgleich zurueck, bis das
Stufensystem seine Teil-Schluesse nehmen durfte.

### Neu: Martingale-Tracking (Gruppen 31/32)

Zaehlt die Verlustserie mit und errechnet daraus die naechste Lotgroesse.
**Steht auf `MG_Active = false`, genau wie im Manager.** Manuelle Tabelle mit
20 Stufen (alle leer) oder Formel-Modus (Start-Lot 0.01, 10 Stufen,
Multiplikator 2.34). Der `R`-Button setzt die Verlustserie zurueck.

**Ein Unterschied zum Manager:** dort ist Martingale reine Anzeige, weil der
Manager keine Orders eroeffnet. Dieser EA tut es - deshalb gibt es in Gruppe 10
den neuen Positionsgroesse-Modus **`3 - Lotgroesse aus dem Martingale-Tracking`**.
Standard bleibt `0 - feste Lotgroesse`; ohne diese Umstellung ist Martingale
genau wie im Manager nur Anzeige.

### Weiter neu

- **Gruppe 28/29** getrennt wie im Manager: Einzel-Schluss je Order und
  Gesamt-Schluss aller Positionen, beide mit den Slot-Standardwerten
  (`false`, 100.00).
- **Dashboard-Gruppe 45**: Martingale-Zeile (`-MG: -Stufe- 1/20 | -Lot: 0.01`),
  standardmaessig ausgeblendet wie im Manager.

---

## v9.00 - HTF-Trendfilter und Richtungs-Diagnose

Dateien: `8EMATC_EA_BTC_v9.00.mq4`, `8EMATC_EA_GOLD_v9.00.mq4`,
`8EMATC_EA_UNIVERSAL_v9.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
**1084 Einstellungen in 52 Gruppen.** v8.00 bleibt unveraendert liegen.

### Anlass

Beim Test auf Gold kamen in der Historie nur Short-Trades. Die Pruefung des
kompletten Richtungspfads hat ergeben: **die Long-Seite ist vollstaendig
gebaut, es gibt keine Unwucht im Code.** Jede richtungsabhaengige Stelle
existiert spiegelbildlich (`OP_BUY`/`OP_SELL`, Rejection `low <= EMA` gegen
`high >= EMA`, Hammer gegen Shooting Star, HH+HL gegen LH+LL, SL/TP mit
`entry -` gegen `entry +`). Auch die absoluten Kursmarken, die Longs auf Gold
haetten sofort schliessen koennen, sind mit `AbsLevels_Active = false` aus.

Die Ursache lag in den Standardwerten: `ResolveDirection()` legt sich auf
**eine** erlaubte Richtung fest, bevor ueberhaupt nach einem Setup gesucht
wird. Der Tagesfilter war aus (`InpUseDailyFilter = false`), und als
"Trendfilter" standen zweimal M15 (`InpTrendTf1 = InpTrendTf2 = TFX_M15`) -
also kein uebergeordneter Trend, sondern zweimal derselbe Kurzfrist-Blick.
Sagte dieser Block "abwaerts", wurde die Long-Seite gar nicht erst angefasst.

### Neu: HTF-Trendfilter (Gruppe 10)

Der grosse Blick von oben, als eigene Gruppe direkt hinter dem Tagesfilter:

| Einstellung | Standard |
|---|---|
| `InpUseHtfFilter` | **true** |
| `InpHtfTf` | **240 - H4** |
| `InpHtfMaPeriod` | **200** |
| `InpHtfMaMethod` / `InpHtfMaPrice` | EMA / Close |
| `InpHtfMode` | `0 - Close ueber/unter dem MA` (1 = Steigung, 2 = beides) |
| `InpHtfSlopeBars` / `InpHtfSlopeMinPct` | 3 / 0.0 |
| `InpHtfUnclearNoEntry` | true |
| `InpHtfLog` | false |

Die Steigung wird in **Prozent des MA-Werts** gemessen, damit dieselbe
Schwelle auf EURUSD bei 1.08 und auf Gold bei 3900 dasselbe bedeutet.

Fehlen dem Broker die Kerzen fuer den MA (H4 MA200 braucht 205 Kerzen), setzt
der EA `g_htfNoData`: **der Filter laesst dann beide Richtungen durch** und
meldet das einmal pro Stunde im Journal. Ein Filter ohne Daten darf den EA
nicht stumm schalten.

Der Filter hat einen eigenen Slot (`SLOT_HTF`) und erscheint damit auch als
achte Zeile in der Timeframe-Matrix.

### Geaendert: Trend-Timeframes entkoppelt (Gruppe 8)

`InpTrendTf1` steht jetzt auf **H1**, `InpTrendTf2` auf **H4** (vorher beide
M15). Damit ist der Trendfilter wirklich uebergeordnet. Das ist strenger als
vorher: bei `InpTrendMethod = 0 - EMA fast/slow` muessen H1 und H4 dieselbe
Richtung zeigen. Weniger streng wird es mit `InpTrendTf2 = 15 - M15` (Zustand
wie v8.00) oder `InpTrendMethod = 3 - eines von beiden reicht`.

### Neu: Richtungs-Diagnose im Dashboard (Gruppe 47)

`ResolveDirection()` prueft ab jetzt **jede Richtung einzeln** - dieselbe
Reihenfolge wie vorher, nur getrennt fuer Long und Short. Das Ergebnis steht
im Dashboard:

```
-HTF:   H4 MA200 BAERISCH | -0.42%
-Long:  HTF-Trend dagegen
-Short: frei
-Frei:  L 0 / S 412 | -Trades: L 0 / S 37
```

Die Zeile `-Frei:` zaehlt, in wie vielen Kerzen seit dem Start des EA jede
Richtung ueberhaupt freigegeben war, und wie viele Trades daraus wurden. Steht
dort `L 0`, war Long nie an der Reihe - dann liegt es an den Filtern und nicht
daran, dass kein Setup kam. Der `R`-Button setzt beide Zaehler zurueck.

Die Status-Zeile nennt jetzt die Seite, die dem Einstieg am naechsten war
(z.B. `Short: Trendfilter dagegen`), statt nur eines Grundes ohne Richtung.

Die Startmeldung im Journal listet zusaetzlich alle Richtungsfilter auf:
Trend-TFs, Tagesfilter, HTF-Filter und die Long/Short-Freigaben.

### Dashboard

Hoehe von 735 auf **820** Pixel (fuenf neue Zeilen: HTF, Long, Short, Zaehler
und die HTF-Zeile in der Matrix). 18 neue Einstellungen in Gruppe 47 fuer
Texte, Farben und Schriftgroessen, alle nach demselben Muster wie der Rest.

### Gruppennummern

Durch die neue Gruppe 10 verschieben sich alle folgenden Gruppen um eins:
aus 10-51 wird 11-52. Die Reihenfolge selbst bleibt unveraendert.

---

## v10.00 - Filter-Uebersicht im Dashboard

Dateien: `8EMATC_EA_BTC_v10.00.mq4`, `8EMATC_EA_GOLD_v10.00.mq4`,
`8EMATC_EA_UNIVERSAL_v10.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
**1115 Einstellungen in 53 Gruppen.** v9.00 bleibt unveraendert liegen.

### Wie viele Richtungsfilter es wirklich gibt

Sieben, nicht zwei. Der EMA-Trendfilter (Gruppe 8) war von Anfang an drin, der
HTF-Filter (Gruppe 10) ist seit v9.00 dazugekommen - dazwischen und daneben
arbeiten noch fuenf weitere Bedingungen an derselben Frage. Alle sieben stehen
jetzt untereinander im Dashboard:

| # | Filter | Gruppe | wovon die Richtung kommt |
|---|---|---|---|
| 1 | TF-Alignment | 2 | Mehrheit der Alignment-Timeframes (Standard M1/M3/M5) |
| 2 | Signal-TF | 2 | Richtung des Signal-Timeframes, wenn `InpSignalTfMustAlign` an ist |
| 3 | Marktstruktur | 7 | HH/HL gegen LH/LL auf dem Signal-Timeframe |
| 4 | Trend-EMA | 8 | EMA fast/slow auf den Trend-TFs (Standard 20/50 auf H1 und H4) |
| 5 | Tagesfilter | 9 | Kurs zur MA auf D1 (Standard aus) |
| 6 | HTF-EMA | 10 | Kurs zur MA 200 auf H4 |
| 7 | Freigabe | 4 | die harten Schalter `InpAllowBuy` / `InpAllowSell` |

### Neu: Gruppe 48 - Filter-Uebersicht

Neun Zeilen ueber der Timeframe-Matrix, direkt unter der HTF-Zeile und noch
vor dem Long/Short-Ergebnis - erst die Liste, dann das Urteil:

```
-----------------------------
 Filter                [Gr.] Status  Richtung
 1 TF-Alignment        [2]   AN      nur Short
 2 Signal-TF M5        [2]   AN      nur Short
 3 Marktstruktur       [7]   AN      nur Long
 4 Trend-EMA H1/H4     [8]   AN      nur Short
 5 Tagesfilter D1 MA21 [9]   AUS     beide
 6 HTF-EMA H4 MA200    [10]  AN      nur Short
 7 Freigabe            [4]   AN      beide
```

**beide** heisst, dass dieser Filter gerade nichts blockiert, **keiner**, dass
er beide Seiten zuhaelt (z.B. Trend unklar bei `InpTrendUnclearNoEntry = true`).
Ausgeschaltete Filter stehen grau, Long gruen, Short rot, "keiner" orange.
Fehlen dem HTF-MA die Kerzen, steht in der Richtungsspalte offen `keine Daten`
statt einer vorgetaeuschten Richtung.

Alles konfigurierbar wie im Rest des Dashboards: Namen, Texte fuer AN/AUS und
die vier Richtungszustaende, Farben, Schriftgroesse und die drei
Spaltenbreiten (`DbFilter_ColName` 22, `ColGrp` 6, `ColState` 8). Mit
`Show_DbFilterTfInfo = false` verschwinden die Timeframe-Angaben hinter den
Namen, mit `Show_DbFilterList = false` der ganze Block.

### Dashboard

Hoehe von 820 auf **973** Pixel (Trennlinie, Kopfzeile und sieben Filterzeilen
a 17 Pixel). Wird es zu hoch: `Show_DbMatrix = false` spart zehn Zeilen
(170 Pixel) - die Matrix und die Uebersicht zeigen zum Teil dasselbe.

### Gruppennummern

Durch die neue Gruppe 48 verschieben sich die Dashboard-Gruppen dahinter um
eins: aus 48-52 wird 49-53. Gespeicherte `.set`-Dateien sind nicht betroffen,
die haengen an den Variablennamen, nicht an den Nummern.

---

## v11.00 - Minus-Stil in der Filter-Uebersicht, Order-Kommentar aus Bausteinen

Dateien: `8EMATC_EA_BTC_v11.00.mq4`, `8EMATC_EA_GOLD_v11.00.mq4`,
`8EMATC_EA_UNIVERSAL_v11.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
**1137 Einstellungen in 54 Gruppen.** v10.00 bleibt unveraendert liegen.

### Filter-Uebersicht im Minus-Stil (Gruppe 48)

Jede Spalte wird jetzt eingefasst, genau wie die uebrigen Manager-Zeilen:

```
 -Filter-                  -Gr.-   -Status- -Richtung-
 -1-TF-Alignment-          -[2]-   -AN-     -nur Short-
 -2-Signal-TF-M5-          -[2]-   -AN-     -nur Short-
 -3-Marktstruktur-         -[7]-   -AN-     -nur Long-
 -4-Trend-EMA-H1/H4-       -[8]-   -AN-     -nur Short-
 -5-Tagesfilter-D1-MA21-   -[9]-   -AUS-    -beide-
 -6-HTF-EMA-H4-MA200-      -[10]-  -AN-     -nur Short-
 -7-Freigabe-              -[4]-   -AN-     -beide-
```

Neu einstellbar:

| Einstellung | Standard | wirkt auf |
|---|---|---|
| `Text_DbFilterWrap` | `-` | Zeichen vor und hinter **jeder** Spalte ("" = ohne) |
| `Text_DbFilterSep` | `-` | Trennzeichen innerhalb der Namensspalte |
| `Text_DbFilterGrpL` / `GrpR` | `[` / `]` | Klammern um die Gruppennummer |

Die Namen selbst waren schon seit v10.00 frei: `Text_DbFilter1` bis
`Text_DbFilter7`. Aus `1-TF-Alignment` wird also mit einem Eintrag
`1-Timeframe` oder nur `TF`, aus `3-Marktstruktur` ein `MKST`. Die
Spaltenbreiten stehen jetzt auf 26 / 8 / 9 Zeichen, damit auch die laengste
Zeile (`-5-Tagesfilter-H4-MA200-`) nicht in die naechste Spalte laeuft. Die
laengste Zeile misst 55 Zeichen - unter der Grenze von 63, ab der MT4
Objekttexte abschneidet.

### Neu: Gruppe 15 - Order-Kommentar

Der Kommentar wird aus neun Bausteinen zusammengesetzt, jeder einzeln
abschaltbar; ein leerer Text bedeutet "weglassen":

| Baustein | Einstellung | Standard |
|---|---|---|
| 1 Kurzname | `Comment_Name` | `8EMATC` |
| 2 Version | `Comment_Version` | `v11` |
| 3 Symbolkuerzel | `Comment_Symbol` | BTC: `BTC` · GOLD: `XAU` · UNI: leer = automatisch die ersten 3 Zeichen |
| 4 Richtung | `Comment_DirLong` / `DirShort` | `L` / `S` |
| 5 Magic Number | `Comment_ShowMagic` | an |
| 6 Einstiegskurs | `Comment_ShowPrice` | aus |
| 7 SL in Pips | `Comment_ShowSLPips` | aus |
| 8 TP in Pips | `Comment_ShowTPPips` | aus |
| 9 Freitext | `Comment_Free` | leer |

Dazu `Comment_Sep` (Trennzeichen, Standard `-`), `Comment_Wrap` (Zeichen um
den ganzen Kommentar, Standard leer) und `Comment_Custom = false`, womit
wieder der unveraenderte Text aus Gruppe 1 gilt.

Ergebnis mit den Standardwerten: **`8EMATC-v11-XAU-L-803`** - 20 Zeichen.

**Zur Laenge:** MT4 haelt **31 Zeichen**, nicht 32. Das Feld ist 32 Byte gross,
eines davon gehoert dem Abschluss-Null. Der EA kuerzt selbst auf
`Comment_MaxLen` (Standard 31) und schreibt den vollen Text ins Journal, damit
nichts unbemerkt verschwindet. Kurz halten lohnt sich doppelt: bei einem
Teil-Schluss setzt MT4 `from #<Ticket>` in den Kommentar der Rest-Order, und
dafuer muss Platz bleiben. Die Stufen-Verfolgung sucht nach genau diesem Marker
und haengt nicht an dem, was hier eingestellt ist.

Baustein 7 und 8 greifen nur, wenn der EA den SL/TP beim Oeffnen selbst
eintraegt (Gruppe 12/13 auf einen anderen Modus als "Manager rechnet"). Setzt
sie erst der Manager-Motor, gaebe es beim Oeffnen nichts zu schreiben.

### Gruppennummern

Durch die neue Gruppe 15 rutscht alles dahinter um eins: aus 15-53 wird 16-54.
**Die Gruppen 1-14 bleiben, wo sie sind** - damit stimmen die Gruppennummern
in der Filter-Uebersicht weiterhin. Stehengebliebene Verweise in den
Kommentaren wurden mitgezogen (Martingale 33/34, ATR-SL 22, Stufen-System 25,
Positionsgroesse 11).

---

## v12.00 - Roh-Modus, SL-Auswahl und Chart-Linien

Dateien: `8EMATC_EA_BTC_v12.00.mq4`, `8EMATC_EA_GOLD_v12.00.mq4`,
`8EMATC_EA_UNIVERSAL_v12.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
**1218 Einstellungen in 55 Gruppen.** v11.00 bleibt unveraendert liegen.

### Neu: Roh-Modus (Gruppe 2)

`InpDirMode` mit zwei Stellungen:

- **`0 - Filterkette`** (Standard): alles wie bisher.
- **`1 - nur EMA8`**: uebergeht Alignment, Signal-TF, Struktur, Trendfilter,
  Tagesfilter **und** HTF-Filter. Die Richtung kommt allein aus der Lage des
  Kurses zur Signal-EMA8 - darueber Long, darunter Short. Die Einstiegslogik
  aus Gruppe 4 (Rejection, Cross, Muster) gilt unveraendert weiter.

Ein Schalter statt sechs. Die Filter-Uebersicht zeigt die uebergangenen Filter
dann als `-AUS-` mit der Richtung `-uebergangen-` (Text in
`Text_DbFilterBypass`).

### Neu: zwei Richtungsbestimmungen

- `InpAlignMethod` (Gruppe 2) bekommt **`3 - Kurs ueber/unter der EMA8`**,
  neben Marktstruktur, EMA8-Steigung und "beide".
- `InpTrendMethod` (Gruppe 8) bekommt **`4 - Kurs ueber/unter der schnellen
  Trend-EMA`**, neben EMA fast/slow, Struktur, "beide" und "eines reicht".

### Neu: SL-Auswahl aus mehreren Levels (Gruppe 12)

`InpEntrySlMode` bekommt **`7 - aus den angehakten SL-Levels waehlen`**. Der EA
rechnet dann alle angehakten Kandidaten aus und nimmt einen davon:

| Einstellung | Standard |
|---|---|
| `SLPick_Rule` | `1 - weitester Level` (0 = engster, 2 = Mittelwert) |
| `SLPick_UseSwing` / `UseSetup` / `UseStructure` / `UseATR` | an |
| `SLPick_UseFixed` / `UseEma` | aus |
| `SLPick_Log` | aus |

Ein Level auf der falschen Seite des Einstiegs faellt automatisch raus - das
waere kein Stop, sondern ein Ziel. Bleibt kein Kandidat uebrig, greift der
feste SL.

Nebenbei aufgeraeumt: die Modi 1-6 teilen sich jetzt dieselben Kandidaten-
Funktionen. Liefert ein Modus keinen Kurs (z.B. Struktur-Swing nicht gefunden),
gibt der EA **0 zurueck und ueberlaesst den SL dem Manager**, statt wie bisher
einen Ersatzwert am Mindestabstand zu erfinden.

### Neu: Gruppe 15 - Chart-Linien (Entry / SL / TP / R-Level)

Waagerechte Strecken mit Beschriftung am rechten Ende, wie in dem als Vorbild
gezeigten Chart:

- **Entry** (Standard orange, Strich-Punkt), **SL** (rot), **TP** (hellblau)
- **R-Level 1-10**: je Stufe an/aus, Vielfaches, Farbe und Beschriftung.
  Vorbelegt sind 1R, 1.5R, 2R, 3R, 4R und 5R in den Farben aus dem Vorbild
  (gruen / gruen / weiss / gruen / gold / weiss), 6R bis 10R aus.
- optional die **einzelnen SL-Kandidaten** (`Show_LineSLCand`), damit sichtbar
  wird, woraus Modus 7 waehlt.

1 R ist der Abstand zwischen Einstieg und Stop Loss. `Lines_Source` bestimmt
die Quelle: `0 - nur offene Position`, `1 - nur Vorschau des naechsten
Einstiegs`, `2 - beides` (Standard, Position hat Vorrang). Traegt der EA selbst
keinen SL ein (Gruppe 12 auf Modus 0), leihen sich die Linien den weitesten
SL-Kandidaten, damit ueberhaupt ein R zu sehen ist.

Laenge nach links und rechts, Linienstaerke, Schriftart und -groesse sind
einstellbar. Der EA raeumt in jedem Durchgang auf: was nicht mehr gebraucht
wird, verschwindet vom Chart.

**Hinweis:** der als Vorbild genannte EA (8EMA+VWAP Cross Pro v11) lag nicht im
Ordner - gebaut ist nach dem Screenshot.

### Gruppennummern

Durch die neue Gruppe 15 rutscht alles dahinter um eins: aus 15-54 wird 16-55.
Die Gruppen 1-14 bleiben unveraendert, die Gruppennummern in der
Filter-Uebersicht stimmen weiterhin.

---

## v13.00 - R-Level und SL-Halter nach dem Vorbild-EA

Dateien: `8EMATC_EA_BTC_v13.00.mq4`, `8EMATC_EA_GOLD_v13.00.mq4`,
`8EMATC_EA_UNIVERSAL_v13.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
**1256 Einstellungen in 56 Gruppen.** v12.00 bleibt unveraendert liegen.

Vorlage war diesmal die echte Quelle: `-EMA8-VWAP-Cross-Pro-V.17-.mq4`
(11234 Zeilen), Abschnitte 22c "Keep the stop on its line", 23 "Risk / reward
levels" und 24 "R levels (switch + color)".

### R-Level: 10 freie Stufen -> 17 Stufen mit der Tabelle des Vorbilds

Die Standardwerte sind jetzt Zeile fuer Zeile die des Vorbild-EA, inklusive
der **negativen Level auf der Verlustseite**, die in v12.00 noch fehlten:

| Stufe | R | Beschriftung | Farbe | ab Werk |
|---|---|---|---|---|
| 1 | -2.0 | `-2R` | clrMaroon | aus |
| 2 | -1.5 | `-1.5R` | clrFireBrick | aus |
| 3 | -1.0 | `-1R` (liegt auf der SL-Linie) | clrRed | aus |
| 4 | -0.5 | `SL/2` (halber Stop) | clrOrange | aus |
| 5 | 0.5 | `0.5R` | clrGreen | aus |
| 6 | 1.0 | `1R` | clrLimeGreen | **an** |
| 7 | 1.5 | `1.5R` | clrGreen | **an** |
| 8 | 2.0 | `2R` | clrWhite | **an** |
| 9 | 2.5 | `2.5R` | clrDarkGreen | aus |
| 10 | 3.0 | `3R` | clrLimeGreen | **an** |
| 11 | 4.0 | `4R` | clrYellow | **an** |
| 12 | 5.0 | `5R` | clrAqua | **an** |
| 13-17 | 6.0 bis 10.0 | `6R` ... `10R` | | aus |

Anders als im Vorbild ist das Vielfache je Stufe frei einstellbar
(`RL06_Mult` usw.), die Tabelle ist also nur die Vorbelegung.

### Entry-Linie und Laenge

- `Lines_EntryMode`: `0 - aktueller Kurs` (Standard), `1 - Close der
  Setup-Kerze`, `2 - Open`, `3 - Extrem nach Kerzenfarbe`, `4 - Extrem nach
  Richtung`. Dazu `Lines_EntryOffPips` als Versatz.
- `Lines_ExtendMode`: `0 - feste Kerzenzahl ab dem Startpunkt`, `1 - bis zur
  aktuellen Kerze`, `2 - aktuelle Kerze plus X` (Standard).

### 1 R wird eingefroren

Neu ist `g_trkRisk0[]`: der Abstand `|Einstieg - erster SL|` wird beim ersten
Sehen der Position festgehalten und ueber `GlobalVariable` ("R0") einen
Neustart hinweg gerettet. Ohne diesen Anker wanderten alle R-Level jedes Mal
mit, sobald der Manager den SL nachzieht - die 3R-Linie waere nach dem ersten
Trailing-Schritt keine 3R-Linie mehr.

### Neu: Gruppe 16 - SL auf seiner Linie halten

Der Port von "Keep the stop on its line". Wandert der Stop von seiner Linie
weg - von Hand, durch einen zweiten EA auf demselben Konto, oder durch eine
der SL-Quellen des Managers - setzt der Halter ihn zurueck, **in beide
Richtungen**, enger wie weiter.

| Einstellung | Standard |
|---|---|
| `Pin_Active` | **false** |
| `Pin_Mode` | `2 - fester Level` (0 = naechster, 1 = weitester eingeschalteter Minus-Level) |
| `Pin_Level` | -1.0 (die SL-Linie selbst) |
| `Pin_ReleaseRR` | 1.5 |
| `Pin_TolPips` | 0.0 |
| `Pin_Log` | true |

In den Modi 0 und 1 sucht der Halter unter den **eingeschalteten** negativen
R-Levels, sitzt also immer auf einer Linie, die auch auf dem Chart zu sehen
ist. Ist keiner eingeschaltet, faellt er auf -1.0 zurueck.

Er laesst los, sobald der Trade `Pin_ReleaseRR` erreicht **oder** eine
BE-Stufe gefeuert hat. Das zweite ist der Grund, warum das Vorbild diese
Bedingung hat: sonst zoege der Halter den Stop, den BE-Stufe 1 gerade auf
Einstieg gesetzt hat, sofort wieder in den Verlust - und beide streiten sich
endlos.

**Steht ab Werk aus**, anders als im Vorbild. Der Manager-Motor dieses EA hat
mehr SL-Quellen als der Vorlagen-EA (ATR-SL, Overshoot-Notbremse, Kerzen-SL,
EMA-SL); wer den Halter einschaltet, stellt sie unterhalb von `Pin_ReleaseRR`
faktisch still. Das soll eine bewusste Entscheidung sein, keine Ueberraschung.

### Nicht portiert

Die **historischen Level-Sets** (`InpRRHistory` / `InpRRMaxSets`: die Level
der letzten X Signale bleiben auf dem Chart stehen). Dieser EA zeichnet
weiterhin genau einen Satz - fuer die offene Position oder als Vorschau.

### Gruppennummern

Durch die neue Gruppe 16 rutscht alles dahinter um eins: aus 16-55 wird 17-56.
Die Gruppen 1-15 bleiben unveraendert.

---

## v14.00 - Level-Historie, keine doppelte SL-Linie, vierter Pin-Modus

Dateien: `8EMATC_EA_BTC_v14.00.mq4`, `8EMATC_EA_GOLD_v14.00.mq4`,
`8EMATC_EA_UNIVERSAL_v14.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
**1263 Einstellungen in 56 Gruppen** (keine neue Gruppe, die Nummern bleiben
diesmal, wo sie sind).

### Neu: die Level bleiben stehen (Gruppe 15)

| Einstellung | Standard | Bedeutung |
|---|---|---|
| `Lines_History` | **true** | Bei jedem Einstieg bleibt ein Satz Level stehen |
| `Lines_HistoryOnSignal` | false | Auch fuer Setups, aus denen kein Trade wurde |
| `Lines_MaxSets` | 10 | So viele Saetze bleiben, der aelteste faellt raus |
| `Lines_HistWidth` | 1 | Linienstaerke der stehengebliebenen Saetze |
| `Lines_HistLabels` | true | Beschriftung der stehengebliebenen Saetze |
| `Lines_HistBarsForward` | 6 | Kerzen nach rechts ab dem Einstieg |

Verankert wird an der **Setup-Kerze**, nicht an der Ausfuehrung. Der Live-Satz
und die Historie sind getrennt: Live-Objekte heissen `EMA8LN_L_...` und werden
in jedem Durchgang neu gesetzt, historische `EMA8LN_H<Ankerzeit>_...` und
bleiben unangetastet.

Nach einem Timeframe-Wechsel startet der EA neu, die Objekte bleiben aber auf
dem Chart. `HistRebuildRegistry()` in `OnInit` liest sie deshalb wieder ein und
sortiert sie nach Alter - sonst waeren es Waisen, die nie jemand wegraeumt.
Der `R`-Button loescht die Historie.

### Behoben: -1 R lag genau auf der SL-Linie

Zwei Linien uebereinander, man sah nur die obere. Jetzt:

- **`Lines_SkipDuplicateSL = true`**: ein R-Level, das rechnerisch auf der
  gezeichneten SL-Linie liegt, wird uebersprungen. Betrifft in der Praxis
  `-1R`, gilt aber fuer jedes Vielfache, das dort landet.
- **`RL03_Text` heisst jetzt `SL (-1R)`** statt `-1R`, und der Klartext an der
  Einstellung sagt: "-1.0 R = GENAU die SL-Linie. Nur einschalten, wenn
  `Show_LineSL` aus ist."

Wer die Beschriftung lieber an der SL-Linie haben will, schaltet also
`Show_LineSL` aus und `RL03_Active` ein - dann steht dort `SL (-1R)`.

### Neu: vierter Pin-Modus (Gruppe 16)

Zu den drei Modi aus dem Vorbild-EA kommt der Mittelwert:

| `Pin_Mode` | Bedeutung |
|---|---|
| 0 | naechster eingeschalteter Minus-Level (engster Stop) |
| 1 | weitester eingeschalteter Minus-Level |
| 2 | fester Level aus `Pin_Level` (Standard, -1.0 = die SL-Linie) |
| **3** | **Mittelwert aller eingeschalteten Minus-Level** |

Bei -1R, -2R und -3R landet der Stop im Modus 3 also auf -2R.

### Behoben: das Pin-Journal log auf Verdacht

Der SL-Halter meldete das Zuruecksetzen, bevor feststand, ob der Broker es
annimmt - und weil `ManagePositions` Aenderungen unter 2 Pips gar nicht erst
schreibt, konnte dieselbe Zeile bei jedem Tick erscheinen, ohne dass sich
etwas bewegte. Gemeldet wird jetzt erst nach einem erfolgreichen
`OrderModify`, mit dem tatsaechlichen Vorher/Nachher.

### Zum Test im Vorbild-EA

Dass der Pin im EMA8-VWAP-Cross-Pro nicht griff, ist dort zu suchen - dieser
EA hat seine eigene Umsetzung. Hier gilt: `Pin_Active` steht ab Werk auf
**false**, das ist der erste Punkt der Checkliste. Danach: der Halter laesst
los, sobald `Pin_ReleaseRR` (1.5 R) erreicht ist oder eine BE-Stufe gefeuert
hat - beides sichtbar an den BE-Zaehlern im Dashboard.

---

## v15.00 - Der Manager loeschte den Take Profit des Einstiegs

Dateien: `8EMATC_EA_BTC_v15.00.mq4`, `8EMATC_EA_GOLD_v15.00.mq4`,
`8EMATC_EA_UNIVERSAL_v15.00.mq4` - alle drei 0 Fehler, 0 Warnungen.
Einstellungen und Gruppen unveraendert gegenueber v14.00.

### Der Fehler

In `ManagePositions()` stand fuer den Stop Loss seit jeher:

```mql4
double finalSL = (curSL > 0.0) ? curSL : initialSL;
```

Also: hat die Order schon einen SL, bleibt er. Fuer den Take Profit stand
daneben:

```mql4
double finalTP = (tpPipsEff > 0.0) ? ... : 0.0;
```

Hat der Manager keinen eigenen TP (ATR-TP aus **und** `TP_Pips = 0`), schrieb
er eine **0** - und loeschte damit bei jedem Tick genau den TP, den der
Einstieg aus Gruppe 13 gerade gesetzt hatte. Das Risk-Reward-Verhaeltnis kam
nie im Markt an.

Aufgefallen ist es beim Aufsetzen der Backtests: ohne diesen Fix haetten alle
Laeufe mit `InpEntryTpMode = 1 (Risk-Reward)` schlicht ohne TP gehandelt.

### Die Korrektur

```mql4
double finalTP = (tpPipsEff > 0.0) ? ... : curTP;
```

SL und TP werden jetzt gleich behandelt. **Nebenwirkung:** `TP_Pips = 0` heisst
ab jetzt "der Manager mischt sich beim TP nicht ein", nicht mehr "kein TP".
Einen TP bewusst wegnehmen geht ueber Gruppe 13, Modus `4 - kein TakeProfit`.

### Noch offen

- Portierung nach MQL5 (MT5).


## v16.00 - Rueckfragen, Magic-Nummer und Rahmen im Dashboard

- **Rueckfrage beim Knopfdruck** (Gruppe 57): Vor dem Abschalten von Handel, BE, TS und vor dem Reset fragt der EA nach. Im Strategietester nie.
- **Magic-Nummer und Order-Kommentar im Dashboard** (Gruppe 58).
- **Rahmen des Dashboards** einstellbar, ATR-Wert steht schon im [SET]-Knopf (Gruppe 59).
- An der Handelslogik wurde gegenueber v15 nichts geaendert. Mit v16 sind alle Backtests in `Backtests/` gemacht.

## v17.00 - Kamikaze-Eingaben (nur für Tests)

- Nur für den Kamikaze-Test, Ordner `Versionen/v17`. Bericht: [`Kamikaze_BTCUSD_M15/BERICHT.md`](Kamikaze_BTCUSD_M15/BERICHT.md).
- v16 plus neue Eingaben in Gruppe 60 (`KZ_…`): Spielkapital je Monat oder Tag, Crash-Stopp, Monatsziel, Martingale, Lot-Obergrenze, Margin-Prüfung.
- Alle neuen Eingaben stehen in der Vorgabe auf AUS. Dann rechnet v17 genau wie v16 (geprüft: Gold Nr. 73 und BTC Nr. 359 auf den Cent gleich).
- Kompiliert: 0 Fehler, 0 Warnungen. Die aktuelle Version für den normalen Einsatz bleibt v16 im Ordner `EA/`.

## v18.00 - Marktphasen-Filter

- Neue Gruppe 61 (`Phase_…`), Vorlage: WealthWarriors V.50, Filter 14. Fragt, ob der Markt läuft oder pendelt, und sperrt in der falschen Phase nur neue Einstiege.
- 10 Methoden: ADX, Choppiness, Kaufman-Effizienz, R-Quadrat, ATR-Verhältnis, Bollinger-Breite, Kanalbreite, Autokorrelation, Varianz-Verhältnis, Regressions-Steigung.
- Bis zu drei Messungen, jede mit eigenem Timeframe, Periode, Vergleich und Schwelle, verknüpft mit UND oder ODER. Schwelle wahlweise als Rang.
- Gilt auch im Roh-Modus. Neue Zeile „8-Marktphase“ in der Filter-Übersicht, der Sperrgrund steht in der Status-Zeile.
- In der Vorgabe AUS. Dann rechnet v18 genau wie v16 (geprüft: Gold H4 2005–2019, 482 Trades, auf den Cent gleich).
- Kompiliert: 0 Fehler, 0 Warnungen. Test: `Phasenfilter_Test_v18/BERICHT.md` im GitHub-Ordner. Ergebnis: ADX über 20 hilft etwas, ist aber kein belastbarer Vorteil.
