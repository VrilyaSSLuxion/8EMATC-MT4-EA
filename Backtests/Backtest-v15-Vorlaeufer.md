# Backtest 8EMATC EA v15.00

Strategy Tester MT4 (Build 1476), Modell *Eroeffnungskurse*, feste 0.10 Lot,
Startkapital 10.000 USD, Spread Gold 30 Punkte / Bitcoin 60 bzw. 1000-2000 Punkte.
Manager-Stufen, Verlust-Ausgleich, Trailing und SL-Halter waren **abgeschaltet**,
damit nur Einstiegslogik und SL/TP-Wahl gemessen werden.

| Lauf | Markt | Stop | Ziel | Trades | Netto | PF | MaxDD | Treffer |
|---|---|---|---|---|---|---|---|---|
| G-RR6-Lang | XAU M5 | ATR x 1.5 | 1:6 | 970 | +27402 | 1.34 | 26.6 % | 17 % |
| D-AlleMuster-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 926 | +27257 | 1.35 | 26.9 % | 18 % |
| C-AlleMuster-RR5 | XAU M5 | ATR x 1.5 | 1:5 | 1059 | +21760 | 1.24 | 20.5 % | 19 % |
| A-RR7-Ges | XAU M5 | ATR x 1.5 | 1:7 | 756 | +20950 | 1.33 | 22.7 % | 14 % |
| WF-Gesamt-RR5 | XAU M5 | ATR x 1.5 | 1:5 | 892 | +20392 | 1.29 | 27.4 % | 19 % |
| A-RR7-H1 | XAU M5 | ATR x 1.5 | 1:7 | 360 | +20209 | 1.58 | 22.7 % | 14 % |
| A-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 817 | +19028 | 1.29 | 37.1 % | 16 % |
| D-AlleMuster-RR6-H1 | XAU M5 | ATR x 1.5 | 1:6 | 433 | +18386 | 1.42 | 26.9 % | 17 % |
| D-AlleMuster-RR5-H1 | XAU M5 | ATR x 1.5 | 1:5 | 523 | +17139 | 1.32 | 20.5 % | 19 % |
| WF5-H1-Dez-Mai | XAU M5 | ATR x 1.5 | 1:5 | 430 | +16358 | 1.40 | 27.4 % | 19 % |
| C-Locker-RR5 | XAU M5 | ATR x 1.5 | 1:5 | 1399 | +15270 | 1.12 | 39.0 % | 17 % |
| WF8-Gesamt-RR8 | XAU M5 | ATR x 1.5 | 1:8 | 694 | +15060 | 1.25 | 25.3 % | 12 % |
| WF-H1-Dez-Mai | XAU M5 | ATR x 1.5 | 1:3 | 592 | +12376 | 1.25 | 21.1 % | 27 % |
| A-RR6-H1 | XAU M5 | ATR x 1.5 | 1:6 | 385 | +12374 | 1.33 | 37.1 % | 15 % |
| WF-Gesamt-Dez-Sep | XAU M5 | ATR x 1.5 | 1:3 | 1209 | +12060 | 1.14 | 20.9 % | 26 % |
| F-BE2R-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 1505 | +11482 | 1.18 | 37.6 % | 50 % |
| F-BE3R-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 1371 | +11469 | 1.17 | 38.3 % | 42 % |
| D-AlleMuster-Leiter | XAU M5 | ATR x 1.5 | 1:5 | 5658 | +11366 | 1.11 | 30.2 % | 81 % |
| E-AlleMuster-RR1-Ges | XAU M5 | ATR x 1.5 | 1:1 | 2463 | +11092 | 1.10 | 31.4 % | 51 % |
| E-AlleMuster-RR3-Ges | XAU M5 | ATR x 1.5 | 1:3 | 1491 | +11020 | 1.10 | 27.3 % | 26 % |
| C-NurMuster-RR5 | XAU M5 | ATR x 1.5 | 1:5 | 1069 | +10604 | 1.11 | 61.2 % | 18 % |
| C-LockerPflicht-RR5 | XAU M5 | ATR x 1.5 | 1:5 | 1069 | +10604 | 1.11 | 61.2 % | 18 % |
| E-AlleMuster-RR2-Ges | XAU M5 | ATR x 1.5 | 1:2 | 1854 | +9961 | 1.08 | 29.0 % | 34 % |
| F-BE3R-halb-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 1978 | +9489 | 1.14 | 16.9 % | 60 % |
| D-AlleMuster-RR6-H2 | XAU M5 | ATR x 1.5 | 1:6 | 493 | +8860 | 1.26 | 23.7 % | 18 % |
| E-AlleMuster-RR4-Ges | XAU M5 | ATR x 1.5 | 1:4 | 1270 | +8737 | 1.08 | 31.2 % | 20 % |
| F-BE3R-RR6-H1 | XAU M5 | ATR x 1.5 | 1:6 | 685 | +8677 | 1.23 | 38.3 % | 44 % |
| F-BE4R-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 1291 | +7792 | 1.10 | 38.9 % | 36 % |
| A-RR6-H2 | XAU M5 | ATR x 1.5 | 1:6 | 432 | +6653 | 1.23 | 28.8 % | 17 % |
| WF-Gesamt-RR2 | XAU M5 | ATR x 1.5 | 1:2 | 1434 | +6598 | 1.07 | 28.4 % | 33 % |
| B-Leiter-RR7-Ges | XAU M5 | ATR x 1.5 | 1:7 | 4019 | +6503 | 1.09 | 18.5 % | 80 % |
| B-Leiter-RR5-H1 | XAU M5 | ATR x 1.5 | 1:5 | 1973 | +6386 | 1.15 | 19.2 % | 80 % |
| WF5F-RR6-Ges | XAU M5 | ATR x 1.5 | 1:6 | 151 | +6309 | 1.63 | 14.0 % | 17 % |
| B-Leiter-RR5-Ges | XAU M5 | ATR x 1.5 | 1:5 | 4008 | +6022 | 1.08 | 19.2 % | 80 % |
| WF5F-H1-Dez-Mai | XAU M5 | ATR x 1.5 | 1:5 | 77 | +5935 | 2.17 | 7.3 % | 23 % |
| WF5-Filter-Ges | XAU M5 | ATR x 1.5 | 1:5 | 152 | +5243 | 1.53 | 11.0 % | 19 % |
| D-AlleMuster-RR5-H2 | XAU M5 | ATR x 1.5 | 1:5 | 536 | +4610 | 1.13 | 32.1 % | 19 % |
| WF5F-RR4-Ges | XAU M5 | ATR x 1.5 | 1:4 | 154 | +4254 | 1.44 | 13.1 % | 23 % |
| WF5-H2-Mai-Sep | XAU M5 | ATR x 1.5 | 1:5 | 462 | +4034 | 1.13 | 39.3 % | 19 % |
| F-BE3R-RR6-H2 | XAU M5 | ATR x 1.5 | 1:6 | 686 | +2739 | 1.09 | 33.0 % | 41 % |
| G-M5-Roh-ATR1.5-RR3-Sp40 | XAU M5 | ATR x 1.5 | 1:3 | 399 | +1435 | 1.06 | 22.5 % | 27 % |
| B-M1-Roh-ATR1.0-RR3 | BTC M1 | ATR x 1.0 | 1:3 | 3313 | +1382 | 1.15 | 2.3 % | 28 % |
| G-M5-Roh-ATR1.5-RR3 | XAU M5 | ATR x 1.5 | 1:3 | 399 | +1292 | 1.06 | 22.2 % | 27 % |
| G-M5-Roh-ATR1.5-RR2 | XAU M5 | ATR x 1.5 | 1:2 | 469 | +1281 | 1.05 | 23.8 % | 34 % |
| C-Filter3TF-RR5 | XAU M5 | ATR x 1.5 | 1:5 | 32 | +1029 | 1.45 | 15.0 % | 22 % |
| B-M1-Roh-ATR1.0-RR2 | BTC M1 | ATR x 1.0 | 1:2 | 3514 | +968 | 1.11 | 3.3 % | 36 % |
| G-M5-Roh-ATR1.5-RR2-Sp40 | XAU M5 | ATR x 1.5 | 1:2 | 471 | +842 | 1.04 | 24.6 % | 34 % |
| G-M1-Roh-M5ATR1.5-RR2 | XAU M1 | M5-ATR x 1.5 | 1:2 | 1266 | +827 | 1.01 | 24.2 % | 33 % |
| A-RR7-H2 | XAU M5 | ATR x 1.5 | 1:7 | 396 | +740 | 1.03 | 27.6 % | 14 % |
| G-M5-Roh-ATR2.0-RR3 | XAU M5 | ATR x 2.0 | 1:3 | 287 | +670 | 1.03 | 32.6 % | 25 % |
| C-Filter3TF-RR7 | XAU M5 | ATR x 1.5 | 1:7 | 32 | +576 | 1.23 | 20.1 % | 16 % |
| B-M1-Filter-ATR1.0-RR2 | BTC M1 | ATR x 1.0 | 1:2 | 174 | +159 | 1.35 | 0.7 % | 39 % |
| B-M1-Filter-ATR1.0-RR3 | BTC M1 | ATR x 1.0 | 1:3 | 170 | +143 | 1.27 | 0.9 % | 31 % |
| B-M1-Filter-ATR1.0-RR1 | BTC M1 | ATR x 1.0 | 1:1 | 189 | -13 | 0.97 | 0.7 % | 51 % |
| G-M1-Filter-ATR1.0-RR3 | XAU M1 | ATR x 1.0 | 1:3 | 163 | -78 | 0.97 | 7.0 % | 27 % |
| G-M5-Filter-ATR1.5-RR3 | XAU M5 | ATR x 1.5 | 1:3 | 41 | -132 | 0.94 | 6.8 % | 27 % |
| B-M1-Filter-ATR1.0-RR2-Sp2000 | BTC M1 | ATR x 1.0 | 1:2 | 185 | -137 | 0.77 | 2.5 % | 21 % |
| B-M1-Roh-ATR1.0-RR1 | BTC M1 | ATR x 1.0 | 1:1 | 3784 | -153 | 0.98 | 3.9 % | 49 % |
| B-M1-Filter-ATR1.0-RR3-Sp2000 | BTC M1 | ATR x 1.0 | 1:3 | 182 | -154 | 0.76 | 2.3 % | 16 % |
| G-M1-Filter-ATR1.5-RR3 | XAU M1 | ATR x 1.5 | 1:3 | 152 | -225 | 0.94 | 7.0 % | 26 % |
| G-M1-Filter-M5ATR1.0-RR2 | XAU M1 | M5-ATR x 1.0 | 1:2 | 147 | -229 | 0.95 | 9.5 % | 37 % |
| WF-H2-Mai-Sep | XAU M5 | ATR x 1.5 | 1:3 | 617 | -316 | 0.99 | 44.0 % | 25 % |
| B-Leiter-RR5-H2 | XAU M5 | ATR x 1.5 | 1:5 | 2035 | -364 | 0.99 | 20.5 % | 80 % |
| G-M1-Filter-ATR1.0-RR1 | XAU M1 | ATR x 1.0 | 1:1 | 177 | -387 | 0.82 | 6.0 % | 44 % |
| G-M1-Filter-ATR1.0-RR2 | XAU M1 | ATR x 1.0 | 1:2 | 169 | -469 | 0.82 | 8.9 % | 31 % |
| G-M1-Filter-ATR1.5-RR1 | XAU M1 | ATR x 1.5 | 1:1 | 166 | -634 | 0.79 | 7.2 % | 43 % |
| G-M1-Filter-ATR1.5-RR2 | XAU M1 | ATR x 1.5 | 1:2 | 155 | -642 | 0.82 | 9.5 % | 31 % |
| WF5F-H2-Mai-Sep | XAU M5 | ATR x 1.5 | 1:5 | 75 | -692 | 0.86 | 13.2 % | 15 % |
| G-M5-Roh-ATR1.0-RR3 | XAU M5 | ATR x 1.0 | 1:3 | 562 | -903 | 0.96 | 25.8 % | 24 % |
| G-M5-Roh-ATR1.5-RR1 | XAU M5 | ATR x 1.5 | 1:1 | 582 | -1112 | 0.95 | 24.0 % | 48 % |
| B-M1-Roh-ATR1.0-RR3-Sp1000 | BTC M1 | ATR x 1.0 | 1:3 | 3497 | -1347 | 0.87 | 15.3 % | 20 % |
| G-M5-Roh-ATR1.0-RR2 | XAU M5 | ATR x 1.0 | 1:2 | 606 | -2351 | 0.89 | 34.6 % | 31 % |
| G-M5-Roh-ATR1.0-RR1 | XAU M5 | ATR x 1.0 | 1:1 | 701 | -2925 | 0.84 | 34.1 % | 45 % |
| G-M1-Roh-M5ATR1.0-RR2 | XAU M1 | M5-ATR x 1.0 | 1:2 | 1908 | -3581 | 0.94 | 48.3 % | 32 % |
| B-M1-Roh-ATR1.0-RR3-Sp2000 | BTC M1 | ATR x 1.0 | 1:3 | 3670 | -5420 | 0.55 | 54.5 % | 12 % |
| B-M1-Roh-ATR1.0-RR2-Sp2000 | BTC M1 | ATR x 1.0 | 1:2 | 3785 | -5579 | 0.52 | 56.0 % | 16 % |
| G-M1-Roh-ATR1.5-RR3 | XAU M1 | ATR x 1.5 | 1:3 | 2278 | -6102 | 0.89 | 67.3 % | 22 % |
| G-M1-Roh-ATR1.5-RR2 | XAU M1 | ATR x 1.5 | 1:2 | 2661 | -6315 | 0.89 | 67.5 % | 30 % |
| G-M1-Roh-ATR1.5-RR1 | XAU M1 | ATR x 1.5 | 1:1 | 3214 | -7819 | 0.85 | 78.7 % | 44 % |
| G-M1-Roh-ATR1.0-RR2 | XAU M1 | ATR x 1.0 | 1:2 | 3322 | -9988 | 0.79 | 99.9 % | 27 % |
| G-M1-Roh-ATR1.0-RR3 | XAU M1 | ATR x 1.0 | 1:3 | 2908 | -9996 | 0.79 | 100.0 % | 20 % |
| G-M1-Roh-ATR1.0-RR1 | XAU M1 | ATR x 1.0 | 1:1 | 3439 | -9997 | 0.75 | 100.0 % | 41 % |
