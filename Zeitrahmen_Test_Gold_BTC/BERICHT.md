# Zeitrahmen-Test 8EMATC v16 – Gold und BTC (19.12.2026)

> **Nur für Demo und Tests. Keine Anlageberatung.**

## Methode

- MetaTrader 4, Strategietester, Modell Kontrollpunkte, RoboForex-Daten, Start 10.000 $.
- EA `8EMATC_EA_GOLD_v16.00` / `8EMATC_EA_BTC_v16.00`, Manager-Motor aus, Einstieg Modus 4, alle 10 Kerzenmuster, nur in Trendrichtung.
- Festes Risiko 100 $ je Trade: Netto / 100 = verdiente R.
- Runde 1 (Auswahl): jüngerer Teil der Historie. Runde 2 (Gegenprobe): älterer, unberührter Teil, dazu Jahr für Jahr.
- Insgesamt 181 Läufe. Rohdaten: [`results.jsonl`](results.jsonl), Skripte: [`Testsystem/`](Testsystem).

## Runde 1 (Auswahl, 2020–05/2026; M15 ab 06/2023)
- Gold H4: alle 8 Kombis im Plus, beste ATR1.5/RR6 +53R PF 1.35
- Gold M15: gemischt, beste ATR1.5/RR8 +117R, DD 36 %
- Gold H1: um PF 1.0, mehrere Konto leer
- Gold M30: alle 8 Konto leer
- BTC H1/M30: 17 von 18 im Minus, 10 davon Konto leer

## Runde 2 (unberührte ältere Daten + Jahr für Jahr)
- Gold H4 2005–2019: keine Kombi klar im Plus (PF 0.89–1.02)
- Gold H4 Jahre 2005–2025: ATR1.5/RR5 13 von 21 Jahren Plus, Summe +47R, 2020–2025 jedes Jahr Plus
- Gold M15 06/2022–05/2023: alle Minus
- Gold H1 2005–2019: Konto leer
- BTC H1 2018–2020: Konto leer
- Gold M5 ATR1.5/RR6 und ATR1.0/RR8: 2013–2024 JEDES Jahr Konto leer. 2025: ATR1.5/RR6 +34R bei 68 % DD, ATR1.0/RR8 Konto leer.
  Nur 12/2025–09/2026 stark im Plus (+195R / +216R) – der Zeitraum, auf dem die M5-Empfehlung beruhte.

## Fazit
Keine Einstellung hat über die lange Historie einen belastbaren Vorteil. Am wenigsten schlecht: Gold H4 ATR1.5/RR5
([`Set-Dateien/`](Set-Dateien)), nur Demo. M5-Leiter nicht echt handeln.
