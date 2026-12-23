# Phasenfilter-Test 8EMATC v18 (23.12.2026)

> **Nur für Demo und Tests. Keine Anlageberatung.**

## Ergebnis

- **ADX(14) über 20** war im Auswahlzeitraum der beste von 23 Filtern und blieb auch in der Gegenprobe besser als ohne Filter: +12,9 R statt +5,3 R.
- Das sind aber nur gut 1 R im Jahr bei Profitfaktor 1,05. Bei 332 Trades ist das vom Zufall nicht zu unterscheiden. **Ein belastbarer Vorteil ist es nicht.**
- Die Rangfolge der Filter aus dem ersten Zeitraum sagt fast nichts über den zweiten (Rangkorrelation 0,12). Werte wie ADX über 25 (+42,4 R in B) darf man deshalb nicht nachträglich auswählen.
- Stimmig ist nur das Gegenstück: Bei **ADX unter 20** verlor der EA in beiden Zeiträumen. Schwache Trends zu meiden ist also plausibel.

## Methode

- MT4-Strategietester, Modell Kontrollpunkte (gröber als „Jeder Tick“), RoboForex-Daten, Gold H4, Spread 0,30 $.
- Stop 1,5 × ATR, CRV 1:5, 100 $ Risiko je Trade (= 1 R), Rejection und Muster, Roh-Modus EMA 8, Manager aus.
- Konto 100.000 $, damit kein Lauf vorzeitig endet.
- **Regel vorher festgelegt:** Auswahl nur auf A = 2005–2015, Urteil nur auf B = 2016–2025.
- Gleichheitstest: v18 mit Filter AUS ergibt 2005–2019 −1.506,45 $ bei 482 Trades, auf den Cent wie v16.
- Ohne Filter ergibt ein durchgehender Lauf 2005–2025 rund +28 R (A und B zusammen). Die +47 R aus dem Zeitrahmen-Test stammen aus 21 einzelnen Jahresläufen. Schon dieser Unterschied zeigt, wie schwach der Vorteil ist.

## Alle Filter

„Rang“ heißt: Schwelle als Rang unter den letzten 200 Kerzen.

| Filter (H4) | A: R | A: PF | A: Trades | A: Rückgang R | B: R | B: PF | B: Trades | B: Rückgang R |
|---|---|---|---|---|---|---|---|---|
| ADX14 > 20 | +45,0 | 1,18 | 311 | −33,9 | +12,9 | 1,05 | 332 | −29,8 |
| ER20 < 30 | +34,2 | 1,16 | 267 | −39,0 | −1,1 | 1,00 | 293 | −47,2 |
| **ohne Filter** | +22,7 | 1,08 | 346 | −39,6 | +5,3 | 1,02 | 362 | −45,0 |
| BB20-Rang < 50 | +22,7 | 1,10 | 271 | −32,5 | −14,6 | 0,93 | 267 | −55,5 |
| CHOP14 < 61.8 | +22,3 | 1,08 | 331 | −41,3 | +29,0 | 1,10 | 355 | −37,9 |
| ADX14 > 25 | +21,5 | 1,10 | 267 | −38,4 | +42,4 | 1,20 | 280 | −20,6 |
| ER10 > 30 | +10,2 | 1,04 | 289 | −41,6 | +14,7 | 1,07 | 281 | −23,0 |
| ATRV14 < 100 | +7,0 | 1,03 | 279 | −36,4 | −28,8 | 0,87 | 267 | −55,7 |
| ATRV14 > 100 | −0,3 | 1,00 | 215 | −27,7 | +30,5 | 1,17 | 223 | −34,3 |
| CHOP14 > 50 | −0,5 | 1,00 | 247 | −28,5 | −8,0 | 0,96 | 238 | −52,0 |
| ADX14-Rang > 50 | −1,4 | 0,99 | 225 | −38,9 | +26,7 | 1,14 | 241 | −17,2 |
| CHOP14 < 38.2 | −3,0 | 0,96 | 94 | −22,3 | +17,0 | 1,26 | 88 | −21,8 |
| CHOP14 < 50 | −5,8 | 0,97 | 252 | −46,6 | +23,6 | 1,12 | 254 | −35,0 |
| ADX14 > 30 | −9,5 | 0,95 | 209 | −43,0 | +32,9 | 1,20 | 215 | −16,5 |
| AUTO30 > 0 | −10,3 | 0,94 | 221 | −37,2 | +16,1 | 1,09 | 218 | −39,8 |
| CHOP14-Rang < 50 | −13,5 | 0,93 | 226 | −52,3 | −3,1 | 0,98 | 237 | −40,7 |
| R2-20 > 30 | −18,6 | 0,92 | 291 | −57,6 | +14,4 | 1,07 | 277 | −33,0 |
| BB20-Rang > 50 | −20,6 | 0,88 | 210 | −44,3 | −10,3 | 0,95 | 239 | −53,2 |
| STEIG20 > 10 | −21,6 | 0,90 | 264 | −52,7 | +30,4 | 1,15 | 260 | −31,7 |
| KANAL20-Rang > 50 | −32,7 | 0,84 | 234 | −53,6 | +16,3 | 1,09 | 238 | −48,7 |
| R2-20 > 60 | −37,3 | 0,78 | 202 | −50,9 | +10,9 | 1,07 | 200 | −32,2 |
| ADX14 < 20 | −37,6 | 0,65 | 125 | −57,4 | −10,7 | 0,90 | 121 | −50,2 |
| VARV30 > 100 | −42,5 | 0,74 | 191 | −62,5 | +6,2 | 1,05 | 165 | −22,3 |
| ER20 > 30 | −74,4 | 0,64 | 225 | −90,1 | −19,5 | 0,88 | 198 | −50,7 |

## Die empfohlenen Sets auf anderen Jahren

Set-Dateien Nr. 383, 451 und 470, aber mit festem Risiko von 100 $ je Trade. Spread 0,30 $ bei Gold, 15 $ bei BTC.

| Set | Zeitraum | R | PF | Trades | Rückgang R |
|---|---|---|---|---|---|
| 383 | 2022.07 – 2023.06 | −92,0 | 0,78 | 974 | −98,2 |
| 383 | 2023.07 – 2024.06 | −25,6 | 0,93 | 1001 | −55,5 |
| 383 | 2024.07 – 2025.05 | −15,8 | 0,96 | 906 | −45,3 |
| 383 | 2025.06 – 2026.05 | +8,8 | 1,02 | 844 | −34,4 |
| 451 | 2022.07 – 2023.06 | −21,2 | 0,88 | 235 | −30,9 |
| 451 | 2023.07 – 2024.06 | −7,3 | 0,96 | 243 | −27,5 |
| 451 | 2024.07 – 2025.05 | +34,1 | 1,21 | 251 | −17,1 |
| 451 | 2025.06 – 2026.05 | +22,4 | 1,14 | 243 | −18,0 |
| 470 | 2022.12 – 2024.01 | +9,6 | 1,05 | 325 | −23,1 |
| 470 | 2026.05 – 2026.10 | +45,1 | 1,33 | 233 | −15,2 |

- **Nr. 383 (Gold M15):** in allen drei älteren Zeiträumen im Minus. Teil-Schlüsse zählt MT4 als eigene Trades.
- **Nr. 451 (Gold M15):** 2022 bis Mitte 2024 im Minus, danach im Plus, zusammen etwa +28 R.
- **Nr. 470 (BTC M15):** auch 2022/23 leicht im Plus (+9,6 R, PF 1,05). Das zweite Fenster überschneidet sich mit dem Zeitraum, in dem das Set gefunden wurde, und ist deshalb keine Gegenprobe.

Rohdaten: [`results.jsonl`](results.jsonl), Skripte: [`Testsystem/`](Testsystem), Set: [`Set-Dateien/`](Set-Dateien).
