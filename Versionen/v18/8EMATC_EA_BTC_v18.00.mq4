//+------------------------------------------------------------------+
//|                                        8EMATC_EA_BTC_v18.00.mq4  |
//|                     8 EMA Trend Continuation EA (MT4) - BITCOIN  |
//|                                                            v18.00 |
//|                                                                  |
//|  Grundgeruest: SL/TP-Manager V.134 (Dashboard, Button-Leiste,    |
//|  BE-Stufen 1-10, TS-Stufen 1-10, Teil-Schluesse, ATR-SL, Strict- |
//|  SL, Hand-SL, Kerzen-SL, EMA-SL, Overshoot-Schutz).              |
//|                                                                  |
//|  Darauf gesetzt: die Einstiegslogik des 8 EMA Trend Continuation |
//|  EA v2.00 (Rejection an der EMA8, Kerzenmuster, Marktstruktur,   |
//|  Timeframe-Alignment, Trendfilter, Tagesfilter, Chart-Pfeile).   |
//|                                                                  |
//|  Aufteilung der Arbeit:                                          |
//|    EINSTIEG  -> 8-EMA-Logik. Sucht das Setup, oeffnet die Order. |
//|    VERWALTUNG-> Manager-Motor. Ab dem Moment, in dem die Position |
//|                 offen ist, gehoert der SL ihm.                    |
//+------------------------------------------------------------------+
#property copyright "8 EMA Trend Continuation EA - Manager-Edition"
#property version   "18.00"
#property description "-8EMATC-EA-V.1800-BITCOIN-"
#property description "-Grundgeruest SL/TP-Manager V.134 Slot 1 (BTCUSD)-"
#property strict

//+------------------------------------------------------------------+
//| ============================ ENUMS ============================= |
//| Alle Auswahllisten sind durchnummeriert - die Zahl vor dem Text  |
//| ist der Wert, den das Terminal speichert.                        |
//+------------------------------------------------------------------+

//--- Erweiterte Timeframe-Auswahl. Der Wert entspricht den Minuten.
//--- Nicht-Standard-Timeframes (M2, M3, M4, M6, M10, M12, M20, H2,
//--- H3, H6, H8, H12) kennt MT4 nicht - der EA baut sie sich aus dem
//--- naechstkleineren Standard-Timeframe selbst zusammen.
enum ENUM_TF_EXT
  {
   TFX_CURRENT =     0, // 0 - Chart-Timeframe
   TFX_M1      =     1, // 1 - M1
   TFX_M2      =     2, // 2 - M2  (synthetisch)
   TFX_M3      =     3, // 3 - M3  (synthetisch)
   TFX_M4      =     4, // 4 - M4  (synthetisch)
   TFX_M5      =     5, // 5 - M5
   TFX_M6      =     6, // 6 - M6  (synthetisch)
   TFX_M10     =    10, // 10 - M10 (synthetisch)
   TFX_M12     =    12, // 12 - M12 (synthetisch)
   TFX_M15     =    15, // 15 - M15
   TFX_M20     =    20, // 20 - M20 (synthetisch)
   TFX_M30     =    30, // 30 - M30
   TFX_H1      =    60, // 60 - H1
   TFX_H2      =   120, // 120 - H2  (synthetisch)
   TFX_H3      =   180, // 180 - H3  (synthetisch)
   TFX_H4      =   240, // 240 - H4
   TFX_H6      =   360, // 360 - H6  (synthetisch)
   TFX_H8      =   480, // 480 - H8  (synthetisch)
   TFX_H12     =   720, // 720 - H12 (synthetisch)
   TFX_D1      =  1440, // 1440 - D1
   TFX_W1      = 10080, // 10080 - W1
   TFX_MN1     = 43200, // 43200 - MN1
   TFX_OFF     =    -1  // -1 - Slot aus
  };

enum ENUM_HTF_MODE
  {
   HTF_PRICE = 0, // 0 - Close ueber / unter dem MA
   HTF_SLOPE = 1, // 1 - Steigung des MA
   HTF_BOTH  = 2  // 2 - beides muss uebereinstimmen
  };

enum ENUM_DIR_MODE
  {
   DIRMODE_FILTERS = 0, // 0 - Filterkette: Alignment, Struktur, Trend, Tag, HTF
   DIRMODE_EMA8    = 1  // 1 - nur EMA8: Kurs ueber/unter der Signal-EMA8 (alle Filter uebergangen)
  };

enum ENUM_SLPICK_RULE
  {
   SLPICK_NEAREST  = 0, // 0 - engster Level (kleinster Abstand zum Einstieg)
   SLPICK_FARTHEST = 1, // 1 - weitester Level (groesster Abstand)
   SLPICK_AVERAGE  = 2  // 2 - Mittelwert aller aktiven Level
  };

enum ENUM_LINE_SOURCE
  {
   LSRC_POSITION = 0, // 0 - nur bei offener Position
   LSRC_PREVIEW  = 1, // 1 - nur als Vorschau des naechsten Einstiegs
   LSRC_BOTH     = 2  // 2 - beides (Position hat Vorrang)
  };

enum ENUM_LINE_ENTRY
  {
   LENT_PRICE  = 0, // 0 - aktueller Kurs bzw. Einstiegskurs der Position
   LENT_CLOSE  = 1, // 1 - Close der Setup-Kerze
   LENT_OPEN   = 2, // 2 - Open der Setup-Kerze
   LENT_COLOR  = 3, // 3 - Extrem nach Kerzenfarbe (rot = Tief, gruen = Hoch)
   LENT_DIR    = 4  // 4 - Extrem nach Richtung (Long = Hoch, Short = Tief)
  };

enum ENUM_LINE_EXTEND
  {
   LEXT_FIXED = 0, // 0 - feste Kerzenzahl ab dem Startpunkt
   LEXT_LIVE  = 1, // 1 - bis zur aktuellen Kerze
   LEXT_PLUS  = 2  // 2 - aktuelle Kerze plus X Kerzen
  };

enum ENUM_PIN_MODE
  {
   PINM_NEAREST  = 0, // 0 - naechster eingeschalteter Minus-Level (engster Stop)
   PINM_FARTHEST = 1, // 1 - weitester eingeschalteter Minus-Level
   PINM_FIXED    = 2, // 2 - fester Level aus Pin_Level
   PINM_AVERAGE  = 3  // 3 - Mittelwert aller eingeschalteten Minus-Level
  };

enum ENUM_ENTRY_MODE
  {
   ENTRY_REJECTION    = 0, // 0 - nur EMA8-Rejection (Pullback)
   ENTRY_CROSS        = 1, // 1 - nur EMA8 Close-Cross
   ENTRY_PATTERN      = 2, // 2 - nur Kerzenmuster
   ENTRY_REJ_OR_CROSS = 3, // 3 - Rejection ODER Close-Cross
   ENTRY_REJ_AND_PAT  = 4, // 4 - Rejection UND Muster (streng)
   ENTRY_REJ_OR_PAT   = 5, // 5 - Rejection ODER Muster
   ENTRY_ALL          = 6  // 6 - Rejection ODER Cross ODER Muster
  };

enum ENUM_COLOR_MODE
  {
   COLOR_ANY     = 0, // 0 - Farbe egal (nur die Rejection zaehlt)
   COLOR_MATCH   = 1, // 1 - passend: Long = bullische Kerze
   COLOR_INVERSE = 2  // 2 - invertiert: Long = baerische Kerze
  };

enum ENUM_TREND_MODE
  {
   TRENDMODE_AUTO     = 0, // 0 - Auto: Buy bei Uptrend, Sell bei Downtrend
   TRENDMODE_OFF      = 1, // 1 - EA unveraendert (Buy und Sell erlaubt)
   TRENDMODE_BUYONLY  = 2, // 2 - Nur Buy
   TRENDMODE_SELLONLY = 3  // 3 - Nur Sell
  };

enum ENUM_TREND_METHOD
  {
   TMETH_EMA       = 0, // 0 - EMA fast/slow
   TMETH_STRUCTURE = 1, // 1 - Marktstruktur HH/HL
   TMETH_BOTH      = 2, // 2 - beide muessen uebereinstimmen
   TMETH_EITHER    = 3, // 3 - eines von beiden reicht
   TMETH_PRICE     = 4  // 4 - Kurs ueber/unter der schnellen Trend-EMA
  };

enum ENUM_ALIGN_METHOD
  {
   ALIGNM_STRUCTURE = 0, // 0 - Marktstruktur
   ALIGNM_EMA       = 1, // 1 - EMA8-Steigung
   ALIGNM_BOTH      = 2, // 2 - beide muessen uebereinstimmen
   ALIGNM_PRICE     = 3  // 3 - Kurs ueber/unter der EMA8 (ohne Struktur, ohne Steigung)
  };

//--- SL beim EINSTIEG. Modus 0 laesst dem Manager-Motor den Vortritt:
//--- der SL kommt dann aus ATRSL_Mode / SL_Pips wie im SL/TP-Manager.
enum ENUM_ENTRY_SL_MODE
  {
   ESL_MANAGER   = 0, // 0 - aus: der Manager rechnet den SL (ATR-SL / SL_Pips)
   ESL_SWING     = 1, // 1 - Swing High/Low + Puffer
   ESL_PATTERN   = 2, // 2 - Tief/Hoch der Setup-Kerze + Puffer
   ESL_STRUCTURE = 3, // 3 - letztes Struktur-Swing + Puffer
   ESL_ATR       = 4, // 4 - ATR x Faktor
   ESL_FIXED     = 5, // 5 - feste Pips
   ESL_EMA       = 6, // 6 - EMA8 +/- Puffer
   ESL_PICK      = 7  // 7 - aus den angehakten SL-Levels waehlen (Regel unten)
  };

//--- TP beim EINSTIEG. Modus 0 laesst dem Manager-Motor den Vortritt.
enum ENUM_ENTRY_TP_MODE
  {
   ETP_MANAGER = 0, // 0 - aus: der Manager rechnet den TP (ATR-TP / TP_Pips)
   ETP_RR      = 1, // 1 - Risk-Reward: Vielfaches vom SL
   ETP_ATR     = 2, // 2 - ATR x Faktor
   ETP_FIXED   = 3, // 3 - feste Pips
   ETP_NONE    = 4  // 4 - kein TakeProfit
  };

enum ENUM_LOT_MODE
  {
   LOT_FIXED      = 0, // 0 - feste Lotgroesse
   LOT_RISK       = 1, // 1 - Risiko in % vom Kontostand
   LOT_MONEY      = 2, // 2 - Risiko als fester Geldbetrag je Trade
   LOT_MARTINGALE = 3  // 3 - Lotgroesse aus dem Martingale-Tracking (Gruppe 35/36)
  };

//--- Martingale (aus dem Manager)
enum ENUM_MG_MODE
  {
   MG_MANUAL  = 0, // 0 - manuelle Stufen-Tabelle (20 einzeln definierte Stufen)
   MG_FORMULA = 1  // 1 - Formel-Modus (Start-Lot/Betrag + Multiplikator je Stufe)
  };

enum ENUM_MG_STEP_MODE
  {
   MG_STEP_LOT   = 0, // 0 - diese Stufe nutzt den festen Lot-Wert
   MG_STEP_MONEY = 1  // 1 - diese Stufe rechnet die Lotgroesse aus dem Geldbetrag
  };

enum ENUM_MG_BUFFER_TYPE
  {
   BUF_PERCENT = 0, // 0 - Puffer in Prozent auf den Verlust (z.B. 10 = +10%)
   BUF_FIXED   = 1  // 1 - fixer Pufferbetrag in Kontowaehrung
  };

//--- Referenzbasis des Verlust-Ausgleichs: welcher vergangene Wert
//--- gilt als der Betrag, der wieder hereingeholt werden soll.
enum ENUM_REF_BASIS
  {
   REF_LAST_TRADE        = 0, // 0 - letzter Trade dieses Symbols (Gewinn oder Verlust)
   REF_LAST_LOSS_TRADE   = 1, // 1 - letzter Verlust-Trade dieses Symbols
   REF_ALL_LOSS_TODAY    = 2, // 2 - Summe aller Verlust-Trades heute (dieses Symbol)
   REF_ALL_TRADES_TODAY  = 3, // 3 - Tagessaldo NUR dieses Symbols
   REF_GLOBAL_DAILY      = 4, // 4 - globaler Tagessaldo (alle Symbole des Kontos)
   REF_LAST_WIN_TRADE    = 5, // 5 - letzter Gewinn-Trade dieses Symbols
   REF_ALL_WIN_TODAY     = 6, // 6 - Summe aller Gewinn-Trades heute (dieses Symbol)
   REF_GLOBAL_LOSS_TODAY = 7, // 7 - Summe aller Verlust-Trades heute (global)
   REF_GLOBAL_WIN_TODAY  = 8  // 8 - Summe aller Gewinn-Trades heute (global)
  };

//--- Timeframe-Auswahl des Manager-Teils. Bewusst nur die Standard-
//--- Timeframes: ATR, Kerzen-SL und EMA-SL greifen direkt auf die
//--- Kerzen des Terminals zu, und die kennt MT4 nur fuer diese neun.
enum ENUM_ATR_TF2
  {
   ATRTF_M1  =     1, // 1 - M1 (1 Minute)
   ATRTF_M5  =     5, // 5 - M5 (5 Minuten)
   ATRTF_M15 =    15, // 15 - M15 (15 Minuten)
   ATRTF_M30 =    30, // 30 - M30 (30 Minuten)
   ATRTF_H1  =    60, // 60 - H1 (1 Stunde)
   ATRTF_H4  =   240, // 240 - H4 (4 Stunden)
   ATRTF_D1  =  1440, // 1440 - D1 (1 Tag)
   ATRTF_W1  = 10080, // 10080 - W1 (1 Woche)
   ATRTF_MN1 = 43200  // 43200 - MN1 (1 Monat)
  };

//--- ATR-Glaettung (aus dem Manager)
enum ENUM_ATR_SMOOTH2
  {
   ATR2_WILDER = 0, // 0 - Wilder (Standard-ATR / RMA)
   ATR2_SMA    = 1, // 1 - Einfacher Durchschnitt (SMA)
   ATR2_EMA    = 2  // 2 - Exponentieller Durchschnitt (EMA)
  };

//--- Ankerpunkt des ATR-Stop-Loss (aus dem Manager)
enum ENUM_ATRSL_MODE
  {
   ATRSL_OFF         = 0, // 0 - Aus (es gelten SL_Pips bzw. der Entry-SL)
   ATRSL_ENTRY_OPEN  = 1, // 1 - Anker EINSTIEG, ATR eingefroren: SL steht fest
   ATRSL_ENTRY_LIVE  = 2, // 2 - Anker EINSTIEG, ATR laufend: SL folgt dem ATR
   ATRSL_PRICE_LIVE  = 3  // 3 - Anker AKTUELLER PREIS, ATR laufend: Trailing
  };

//--- Woran das ATR-Modus-Kuerzel haengt. Der SL/TP-Manager nutzt
//--- Modus 0: das Kuerzel steht direkt hinter der ATR-Zeile, deren
//--- Pixelbreite dafuer gemessen wird. Modus 1 haengt es starr an den
//--- [SET]-Button - dabei schneidet eine zu kleine Breite den Text ab.
enum ENUM_ATRSL_MODEPOS
  {
   MODEPOS_AFTER_TEXT  = 0, // 0 - direkt hinter der ATR-Zeile (Breite wird gemessen)
   MODEPOS_BEFORE_BTN  = 1, // 1 - vom [SET]-Button aus nach links (feste Breite)
   MODEPOS_FROM_LEFT   = 2  // 2 - von der linken Dashboard-Kante aus
  };

enum ENUM_PARTIAL_TYPE2
  {
   PART2_PERCENT = 0, // 0 - Prozent der Position (z.B. 20 = 20%)
   PART2_LOT     = 1  // 1 - feste Lotgroesse (z.B. 0.02)
  };

enum ENUM_CANDLE_ANCHOR
  {
   CANDLE_WICK = 0, // 0 - Docht (Tief/Hoch)
   CANDLE_BODY = 1  // 1 - Kerzenkoerper (Open/Close)
  };

enum ENUM_OS_HARDREF
  {
   OSHARD_FIXED = 0, // 0 - feste Pips (Overshoot_HardMax_Pips)
   OSHARD_ATR   = 1  // 1 - Vielfaches des ATR
  };

enum ENUM_OS_SLREF
  {
   OSREF_SLOT_SL   = 0, // 0 - feste SL-Pips (SL_Pips) - kein ATR
   OSREF_HARDMAX   = 1, // 1 - Notbremse-Schwelle - kein ATR
   OSREF_OWN       = 2, // 2 - eigener Wert (Overshoot_SLPips) - kein ATR
   OSREF_EFFECTIVE = 3  // 3 - effektiver SL, folgt dem ATR-SL-Modus
  };

enum ENUM_STM_POSKEY
  {
   STMKEY_TIME_PRICE = 0, // 0 - Eroeffnungszeit UND Eroeffnungspreis
   STMKEY_TIME_ONLY  = 1  // 1 - nur Eroeffnungszeit (Broker aendert den Preis)
  };

enum ENUM_ABS_STAGES
  {
   ABSST_ALL = 0,  // 0 - alle Stufen
   ABSST_1   = 1,  // 1 - bis Stufe 1
   ABSST_2   = 2,  // 2 - bis Stufe 2
   ABSST_3   = 3,  // 3 - bis Stufe 3
   ABSST_4   = 4,  // 4 - bis Stufe 4
   ABSST_5   = 5,  // 5 - bis Stufe 5
   ABSST_6   = 6,  // 6 - bis Stufe 6
   ABSST_7   = 7,  // 7 - bis Stufe 7
   ABSST_8   = 8,  // 8 - bis Stufe 8
   ABSST_9   = 9,  // 9 - bis Stufe 9
   ABSST_10  = 10  // 10 - bis Stufe 10
  };

enum ENUM_POPUP_STYLE
  {
   POPUP_MODAL = 0, // 0 - Blockiert: Fenster muss weggeklickt werden
   POPUP_ALERT = 1  // 1 - Blockiert nicht: Alert, der EA laeuft sofort weiter
  };

//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   TEIL 1  -  8 EMA TREND CONTINUATION (EINSTIEGSLOGIK)           #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

input string Note_01 = "  ===== 1. 8EMA - ALLGEMEIN =====  ";       // ------------------------------
input int              InpMagic          = 801;                 // [8EMA] Magic Number
input string           InpComment        = "8EMATC_BTC";               // [8EMA] Order-Kommentar
input ENUM_TF_EXT      InpSignalTf       = TFX_CURRENT;             // [8EMA] Signal-Timeframe
input int              InpSlippage       = 30;                      // [8EMA] Slippage (Points)
input double           InpMaxSpreadPips  = 1618.0;                     // [8EMA] Max. Spread in Pips (0 = aus)
input bool             InpNewBarOnly     = true;                    // [8EMA] Signale nur bei neuer Kerze pruefen

input string Note_02 = "  ===== 2. 8EMA - TIMEFRAME-ALIGNMENT =====  "; // ------------------------------
input ENUM_TF_EXT      InpAlignTf1       = TFX_M1;                  // [ALIGN] Alignment-Timeframe 1
input ENUM_TF_EXT      InpAlignTf2       = TFX_M3;                  // [ALIGN] Alignment-Timeframe 2
input ENUM_TF_EXT      InpAlignTf3       = TFX_M5;                  // [ALIGN] Alignment-Timeframe 3
input ENUM_TF_EXT      InpAlignTf4       = TFX_OFF;                 // [ALIGN] Alignment-Timeframe 4
input int              InpMinAlignedTfs  = 2;                       // [ALIGN] Min. uebereinstimmende Timeframes
input ENUM_ALIGN_METHOD InpAlignMethod   = ALIGNM_BOTH;             // [ALIGN] Richtungsbestimmung je Timeframe
input bool             InpSignalTfMustAlign = true;                 // [ALIGN] Signal-Timeframe muss mit ausrichten
//--- Der Roh-Modus ist der Not-Aus fuer saemtliche Richtungsfilter: er
//--- uebergeht Alignment, Signal-TF, Struktur, Trend, Tagesfilter UND
//--- HTF-Filter und fragt nur noch, ob der Kurs ueber oder unter der
//--- Signal-EMA8 steht. Die Einstiegslogik aus Gruppe 4 gilt weiter.
input ENUM_DIR_MODE    InpDirMode        = DIRMODE_FILTERS;         // [ALIGN] Woher kommt die erlaubte Richtung?

input string Note_03 = "  ===== 3. 8EMA - EMA8 / REJECTION =====  "; // ------------------------------
input int              InpEmaPeriod      = 8;                       // [EMA8] Periode der Signal-EMA
input ENUM_APPLIED_PRICE InpEmaPrice     = PRICE_CLOSE;             // [EMA8] Preisbasis der Signal-EMA
input int              InpSlopeBars      = 3;                       // [EMA8] Kerzen fuer die Steigungsmessung
input double           InpMinSlopePips   = 0.0;                     // [EMA8] Min. EMA-Steigung in Pips (0 = aus)
input double           InpTouchTolPips   = 0.0;                     // [EMA8] Toleranz beim EMA-Touch in Pips
input double           InpMaxBodyBeyondEmaPct = 25.0;               // [EMA8] Max. % des Koerpers auf der falschen Seite
input double           InpInvalidateBodyPct   = 50.0;               // [EMA8] Setup verworfen ab % Koerper falsche Seite
input double           InpMaxWickPierceAtr    = 0.0;                // [EMA8] Max. Docht-Durchstich in x ATR (0 = frei)
input bool             InpRequireCloseBeyondEma = false;            // [EMA8] Close muss zwingend jenseits der EMA8 liegen

input string Note_04 = "  ===== 4. 8EMA - EINSTIEG =====  ";        // ------------------------------
input ENUM_ENTRY_MODE  InpEntryMode      = ENTRY_REJ_AND_PAT;       // [ENTRY] Einstiegslogik
input ENUM_COLOR_MODE  InpColorMode      = COLOR_ANY;               // [ENTRY] Kerzenfarbe der Rejection-Kerze
input bool             InpPatternAsFilter= false;                   // [ENTRY] Zusatzsieb: ohne Muster kein Trade (bei Modus 2/4/6 ueberfluessig)
input bool             InpRequireBreakConfirm = false;              // [ENTRY] Bestaetigungskerze abwarten (Ausbruch)
input int              InpMaxWaitBars    = 3;                       // [ENTRY] Max. Kerzen bis zur Bestaetigung
input bool             InpAllowBuy       = true;                    // [ENTRY] Long-Trades erlauben
input bool             InpAllowSell      = true;                    // [ENTRY] Short-Trades erlauben
input bool             InpCloseOnOpp     = false;                   // [ENTRY] Gegensignal schliesst offene Position

input string Note_05 = "  ===== 5. 8EMA - KERZENMUSTER: AUSWAHL =====  "; // ------------------------------
input bool             InpPatHammer      = true;                    // [MUSTER] Hammer (bullisch)
input bool             InpPatShootingStar= true;                    // [MUSTER] Shooting Star (baerisch)
input bool             InpPatEngulfing   = true;                    // [MUSTER] Engulfing
input bool             InpPatInvHammer   = false;                   // [MUSTER] Inverted Hammer (bullisch)
input bool             InpPatHangingMan  = false;                   // [MUSTER] Hanging Man (baerisch)
input bool             InpPatPiercing    = false;                   // [MUSTER] Piercing Line / Dark Cloud Cover
input bool             InpPatStar        = false;                   // [MUSTER] Morning Star / Evening Star
input bool             InpPatHarami      = false;                   // [MUSTER] Harami
input bool             InpPatMarubozu    = false;                   // [MUSTER] Marubozu
input bool             InpPatThreeSoldiers = false;                 // [MUSTER] Three White Soldiers / Black Crows

input string Note_06 = "  ===== 6. 8EMA - KERZENMUSTER: GEOMETRIE (% DER KERZE) =====  "; // ------------------------------
input double           InpMinLowerWickPct= 60.0;                    // [GEOMETRIE] Hammer: Docht mind. % der Kerze
input double           InpMaxUpperWickPct= 15.0;                    // [GEOMETRIE] Hammer: Gegendocht max. % der Kerze
input double           InpMaxBodyPct     = 35.0;                    // [GEOMETRIE] Hammer/Star: Koerper max. % der Kerze
input double           InpMinBodyPct     = 55.0;                    // [GEOMETRIE] Engulfing/Marubozu: Koerper mind. %
input double           InpMarubozuMaxWickPct = 8.0;                 // [GEOMETRIE] Marubozu: Docht je Seite max. %
input double           InpDojiMaxBodyPct = 10.0;                    // [GEOMETRIE] Star: Mittelkerze Koerper max. %
input double           InpEngulfMinPct   = 100.0;                   // [GEOMETRIE] Engulfing: Koerper >= % des Vorgaengers
input double           InpHaramiMaxBodyPct = 60.0;                  // [GEOMETRIE] Harami: Koerper <= % des Vorgaengers
input double           InpMinRangeAtrRatio = 0.5;                   // [GEOMETRIE] Musterkerze mind. x ATR gross (0 = aus)
input bool             InpPatternMustTouchEma = true;               // [GEOMETRIE] Muster muss die EMA8 beruehrt haben

input string Note_07 = "  ===== 7. 8EMA - MARKTSTRUKTUR (HH/HL) =====  "; // ------------------------------
input bool             InpUseStructure   = true;                    // [STRUKTUR] Struktur-Filter auf dem Signal-Timeframe
input int              InpFractalStrength= 2;                       // [STRUKTUR] Kerzen links/rechts fuer ein Swing
input int              InpStructureLookback = 120;                  // [STRUKTUR] Kerzen Rueckschau
input bool             InpRequireHHandHL = true;                    // [STRUKTUR] beide Bedingungen noetig: HH+HL aufwaerts bzw. LH+LL abwaerts
input double           InpMinSwingPips   = 0.0;                     // [STRUKTUR] Min. Swing-Abstand in Pips (Rauschfilter)

input string Note_08 = "  ===== 8. 8EMA - TRENDFILTER =====  ";     // ------------------------------
input ENUM_TREND_MODE  InpTrendFilterMode= TRENDMODE_AUTO;          // [TREND] Trendfilter Modus
input ENUM_TREND_METHOD InpTrendMethod   = TMETH_EMA;               // [TREND] Trendbestimmung
input int              InpTrendEmaFast   = 20;                      // [TREND] Trend EMA fast
input int              InpTrendEmaSlow   = 50;                      // [TREND] Trend EMA slow
input ENUM_TF_EXT      InpTrendTf1       = TFX_H1;                  // [TREND] Trend Timeframe 1
input ENUM_TF_EXT      InpTrendTf2       = TFX_H4;                  // [TREND] Trend Timeframe 2
input bool             InpTrendUnclearNoEntry = true;               // [TREND] Bei unklarem Trend keine neuen Einstiege

input string Note_09 = "  ===== 9. 8EMA - TAGESFILTER =====  ";     // ------------------------------
input bool             InpUseDailyFilter = false;                   // [TAGESFILTER] Master-Schalter
input ENUM_TF_EXT      InpDailyTf        = TFX_D1;                  // [TAGESFILTER] Timeframe
input int              InpDailyMaPeriod  = 21;                      // [TAGESFILTER] Periode
input ENUM_MA_METHOD   InpDailyMaMethod  = MODE_EMA;                // [TAGESFILTER] MA-Methode
input ENUM_APPLIED_PRICE InpDailyMaPrice = PRICE_CLOSE;             // [TAGESFILTER] Preisbasis
input bool             InpDailyMaSlopeMustAgree = false;            // [TAGESFILTER] MA muss zusaetzlich in Trendrichtung steigen/fallen
input int              InpDailyMaSlopeBars = 3;                     // [TAGESFILTER] Messstrecke der Steigung in Kerzen
input double           InpDailyMaSlopeMinPct = 0.0;                 // [TAGESFILTER] Mindeststeigung in % des MA-Werts (0 = jede Steigung zaehlt)

//+------------------------------------------------------------------+
//| HTF-TRENDFILTER                                                   |
//|                                                                   |
//| Der grosse Blick von oben: ein gleitender Durchschnitt auf einem   |
//| hoeheren Timeframe. Standard ist die MA 200 auf H4, gemessen am    |
//| Close. Liegt der Kurs darueber, sind nur Longs erlaubt, darunter   |
//| nur Shorts. Modus 1 fragt statt der Lage die Steigung ab, Modus 2  |
//| verlangt beides.                                                   |
//|                                                                   |
//| Fehlen dem Broker die Kerzen fuer den MA, laesst der Filter beide  |
//| Richtungen durch und meldet das im Journal. Ein Filter ohne Daten  |
//| darf den EA nicht stumm schalten.                                  |
//+------------------------------------------------------------------+
input string Note_HTF = "  ===== 10. 8EMA - HTF-TRENDFILTER (HOEHERER TIMEFRAME) =====  "; // ------------------------------
input bool             InpUseHtfFilter   = true;                    // [HTF] Master-Schalter: HTF-Trendfilter anwenden?
input ENUM_TF_EXT      InpHtfTf          = TFX_H4;                  // [HTF] Timeframe des Filters
input int              InpHtfMaPeriod    = 200;                     // [HTF] Periode des gleitenden Durchschnitts
input ENUM_MA_METHOD   InpHtfMaMethod    = MODE_EMA;                // [HTF] MA-Methode
input ENUM_APPLIED_PRICE InpHtfMaPrice   = PRICE_CLOSE;             // [HTF] Preisbasis des MA
input ENUM_HTF_MODE    InpHtfMode        = HTF_PRICE;               // [HTF] Richtungsbestimmung
input int              InpHtfSlopeBars   = 3;                       // [HTF] Messstrecke der Steigung in Kerzen
input double           InpHtfSlopeMinPct = 0.0;                     // [HTF] Mindeststeigung in % des MA-Werts (0 = jede Steigung zaehlt)
input bool             InpHtfUnclearNoEntry = true;                 // [HTF] Bei unklarer HTF-Richtung keine neuen Einstiege?
input bool             InpHtfLog         = false;                   // [HTF] Richtungswechsel des HTF-Filters ins Journal schreiben?

input string Note_10 = "  ===== 11. 8EMA - POSITIONSGROESSE =====  "; // ------------------------------
input ENUM_LOT_MODE    InpLotMode        = LOT_FIXED;               // [LOT] Berechnung der Positionsgroesse
input double           InpFixedLots      = 0.10;                    // [LOT] Feste Lotgroesse (nur bei Modus 0)
input double           InpRiskPercent    = 1.0;                     // [LOT] Risiko in % vom Kontostand (nur bei Modus 1)
input double           InpRiskMoney      = 100.0;                   // [LOT] Risiko als fester Geldbetrag je Trade (nur bei Modus 2)
                                                                    // Modus 3 nimmt die Lotgroesse aus dem Martingale-Tracking (Gruppe 35/36)
input int              InpMaxTrades      = 10;                      // [LOT] Max. gleichzeitig offene Trades
input bool             InpOneTradePerDir = false;                   // [LOT] Max. 1 Trade je Richtung
input double           InpMaxDailyLossPct= 33.4;                    // [LOT] Max. Tagesverlust in % (0 = aus)

input string Note_11 = "  ===== 12. 8EMA - STOP LOSS BEIM EINSTIEG =====  "; // ------------------------------
//--- Modus 0 heisst: der EA traegt beim Oeffnen keinen eigenen SL ein,
//--- der Manager-Motor unten setzt ihn. Alle anderen Modi rechnen den SL
//--- aus dem Setup - der Manager verwaltet ihn danach trotzdem weiter.
input ENUM_ENTRY_SL_MODE InpEntrySlMode  = ESL_MANAGER;             // [ENTRY-SL] SL-Berechnung beim Einstieg
input int              InpSwingLookback  = 10;                      // [ENTRY-SL] Kerzen fuer Swing High/Low
input double           InpSlBufferPips   = 1.5;                     // [ENTRY-SL] SL-Puffer in Pips
input double           InpAtrSlMult      = 1.0;                     // [ENTRY-SL] ATR-Faktor fuer den SL
input double           InpSlFixedPips    = 6000;                    // [ENTRY-SL] Fester SL in Pips
input int              InpAtrPeriod      = 14;                      // [ENTRY-SL] ATR-Periode der Einstiegsrechnung
//--- Die naechsten Schalter gelten nur fuer Modus 7. Angehakt wird, welche
//--- Level ueberhaupt mitspielen duerfen; die Regel sucht daraus einen aus.
//--- Ein Level auf der falschen Seite des Einstiegs faellt automatisch raus.
input ENUM_SLPICK_RULE SLPick_Rule       = SLPICK_FARTHEST;         // [SL-AUSWAHL] Welcher der aktiven Level wird genommen?
input bool             SLPick_UseSwing   = true;                    // [SL-AUSWAHL] Swing High/Low mitrechnen?
input bool             SLPick_UseSetup   = true;                    // [SL-AUSWAHL] Tief/Hoch der Setup-Kerze mitrechnen?
input bool             SLPick_UseStructure = true;                  // [SL-AUSWAHL] letztes Struktur-Swing mitrechnen?
input bool             SLPick_UseATR     = true;                    // [SL-AUSWAHL] ATR x Faktor mitrechnen?
input bool             SLPick_UseFixed   = false;                   // [SL-AUSWAHL] feste Pips mitrechnen?
input bool             SLPick_UseEma     = false;                   // [SL-AUSWAHL] EMA8 +/- Puffer mitrechnen?
input bool             SLPick_Log        = false;                   // [SL-AUSWAHL] gewaehlten Level ins Journal schreiben?

input string Note_12 = "  ===== 13. 8EMA - TAKE PROFIT BEIM EINSTIEG =====  "; // ------------------------------
input ENUM_ENTRY_TP_MODE InpEntryTpMode  = ETP_MANAGER;             // [ENTRY-TP] TP-Berechnung beim Einstieg
input double           InpRiskReward     = 3.0;                     // [ENTRY-TP] Risk-Reward-Verhaeltnis
input double           InpAtrTpMult      = 3.0;                     // [ENTRY-TP] ATR-Faktor fuer den TP
input double           InpTpFixedPips    = 120000;                    // [ENTRY-TP] Fester TP in Pips

input string Note_13 = "  ===== 14. 8EMA - CHART-PFEILE =====  ";   // ------------------------------
input bool             InpDrawEntryArrows= true;                    // [PFEILE] Einstiegspfeile zeichnen
input int              InpArrowSize      = 2;                       // [PFEILE] Pfeilgroesse (1-5)
input color            InpArrowColorBuy  = clrLime;                 // [PFEILE] Pfeilfarbe Long
input color            InpArrowColorSell = clrRed;                  // [PFEILE] Pfeilfarbe Short
input double           InpArrowOffsetPips= 2.0;                     // [PFEILE] Abstand des Pfeils zur Kerze
input bool             InpDrawPatterns   = true;                    // [PFEILE] Musternamen am Pfeil anzeigen
input int              InpPatternFontSize= 8;                       // [PFEILE] Schriftgroesse der Musternamen

//+------------------------------------------------------------------+
//| ORDER-KOMMENTAR                                                   |
//|                                                                   |
//| Der Kommentar wird aus Bausteinen zusammengesetzt. Jeder Baustein |
//| laesst sich einzeln abschalten oder umbenennen; ein leerer Text   |
//| bedeutet "weglassen".                                             |
//|                                                                   |
//| MT4 haelt im Kommentarfeld 31 Zeichen: das Feld ist 32 Byte gross,|
//| eines davon gehoert dem Abschluss-Null. Was darueber hinausgeht,  |
//| schneidet der Server ab - deshalb kuerzt der EA vorher selbst und |
//| schreibt den vollen Text ins Journal.                             |
//|                                                                   |
//| Kurz halten lohnt sich doppelt: bei einem Teil-Schluss setzt MT4  |
//| "from #<Ticket>" in den Kommentar der Rest-Order, und dafuer muss |
//| Platz bleiben. Die Stufen-Verfolgung sucht genau nach diesem      |
//| Marker und haengt nicht an dem, was hier eingestellt ist.         |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| CHART-LINIEN                                                      |
//|                                                                   |
//| Zeichnet Einstieg, Stop Loss, Take Profit und die R-Level als     |
//| waagerechte Linien mit Beschriftung am rechten Ende.              |
//|                                                                   |
//| 1 R ist der Abstand zwischen Einstieg und Stop Loss. 2R liegt     |
//| also doppelt so weit auf der Gewinnseite wie der SL auf der       |
//| Verlustseite - das ist dasselbe R, mit dem auch die BE- und       |
//| Trailing-Stufen des Managers rechnen, sofern dort die ATR-Variante|
//| laeuft.                                                            |
//|                                                                   |
//| Quelle ist entweder eine offene Position (Einstiegskurs und SL    |
//| des Tickets) oder eine Vorschau: was waere der naechste Einstieg, |
//| wenn jetzt ein Setup kaeme. Traegt der EA selbst keinen SL ein    |
//| (Gruppe 12 auf Modus 0), nehmen die Linien ersatzweise den        |
//| weitesten SL-Kandidaten, damit ueberhaupt ein R zu sehen ist.     |
//+------------------------------------------------------------------+
input string Note_Lines = "  ===== 15. 8EMA - CHART-LINIEN (ENTRY / SL / R-LEVEL) =====  "; // ------------------------------
input bool   Show_Lines = true;                       // [LINIEN] Linien ueberhaupt zeichnen?
input ENUM_LINE_SOURCE Lines_Source = LSRC_BOTH;      // [LINIEN] Woraus werden die Linien gebaut?
input int    Lines_BarsBack    = 10;                  // [LINIEN] Vorschau: Startpunkt so viele Kerzen links
input ENUM_LINE_ENTRY  Lines_EntryMode   = LENT_PRICE;// [LINIEN] Wo sitzt die Einstiegslinie in der Vorschau?
input double Lines_EntryOffPips = 0.0;                // [LINIEN] zusaetzlicher Versatz der Einstiegslinie in Pips
input ENUM_LINE_EXTEND Lines_ExtendMode  = LEXT_PLUS; // [LINIEN] Wie weit laufen die Linien nach rechts?
input int    Lines_BarsForward = 12;                  // [LINIEN] Kerzen nach rechts (Modus 0 und 2)
input int    Lines_Width       = 1;                   // [LINIEN] Linienstaerke
input string Lines_Font        = "Arial";             // [LINIEN] Schriftart der Beschriftung
input int    Lines_FontSize    = 8;                   // [LINIEN] Schriftgroesse der Beschriftung
input bool   Show_LineEntry = true;                   // [LINIEN] Einstiegslinie zeigen?
input color  Color_LineEntry = clrOrange;             // [LINIEN] Farbe der Einstiegslinie
input ENUM_LINE_STYLE Style_LineEntry = STYLE_DASHDOT;// [LINIEN] Stil der Einstiegslinie
input string Text_LineEntry = "Entry";                // [LINIEN] Beschriftung der Einstiegslinie
input bool   Show_LineSL = true;                      // [LINIEN] SL-Linie zeigen?
input color  Color_LineSL = clrRed;                   // [LINIEN] Farbe der SL-Linie
input ENUM_LINE_STYLE Style_LineSL = STYLE_SOLID;     // [LINIEN] Stil der SL-Linie
input string Text_LineSL = "SL";                      // [LINIEN] Beschriftung der SL-Linie
input bool   Show_LineTP = true;                      // [LINIEN] TP-Linie zeigen (nur wenn ein TP gesetzt ist)?
input color  Color_LineTP = clrDeepSkyBlue;           // [LINIEN] Farbe der TP-Linie
input ENUM_LINE_STYLE Style_LineTP = STYLE_SOLID;     // [LINIEN] Stil der TP-Linie
input string Text_LineTP = "TP";                      // [LINIEN] Beschriftung der TP-Linie
input bool   Show_LineSLCand = false;                 // [LINIEN] die einzelnen SL-Level aus Gruppe 12 zeigen?
input color  Color_LineSLCand = clrDimGray;           // [LINIEN] Farbe der SL-Level
input ENUM_LINE_STYLE Style_LineSLCand = STYLE_DOT;   // [LINIEN] Stil der SL-Level
input string Text_SlCandSwing     = "SL Swing";       // [LINIEN] Name des Swing-Levels
input string Text_SlCandSetup     = "SL Setup-Kerze"; // [LINIEN] Name des Setup-Kerzen-Levels
input string Text_SlCandStructure = "SL Struktur";    // [LINIEN] Name des Struktur-Levels
input string Text_SlCandATR       = "SL ATR";         // [LINIEN] Name des ATR-Levels
input string Text_SlCandFixed     = "SL fest";        // [LINIEN] Name des festen Levels
input string Text_SlCandEma       = "SL EMA8";        // [LINIEN] Name des EMA8-Levels
input bool   Lines_SkipDuplicateSL = true;            // [LINIEN] R-Level ueberspringen, die genau auf der SL-Linie liegen?
input bool   Lines_History = true;                    // [HISTORIE] Level vergangener Einstiege stehen lassen?
input bool   Lines_HistoryOnSignal = false;           // [HISTORIE] auch fuer Setups, aus denen kein Trade wurde?
input int    Lines_MaxSets = 10;                      // [HISTORIE] wie viele Saetze auf dem Chart bleiben (aeltester faellt raus)
input int    Lines_HistWidth = 1;                     // [HISTORIE] Linienstaerke der stehengebliebenen Saetze
input bool   Lines_HistLabels = true;                 // [HISTORIE] die stehengebliebenen Saetze beschriften?
input int    Lines_HistBarsForward = 6;               // [HISTORIE] Kerzen nach rechts ab dem Einstieg
input bool   Show_LineR = true;                       // [R-LEVEL] R-Level zeigen?
input ENUM_LINE_STYLE Style_LineR = STYLE_SOLID;      // [R-LEVEL] Stil der R-Level

input bool   RL01_Active = false;   // [R-LEVEL] Stufe 1: -2.0 R einblenden?
input double RL01_Mult   = -2.0;   // [R-LEVEL] Stufe 1: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL01_Color  = clrMaroon;   // [R-LEVEL] Stufe 1: Linienfarbe
input string RL01_Text   = "-2R";   // [R-LEVEL] Stufe 1: Beschriftung am rechten Ende

input bool   RL02_Active = false;   // [R-LEVEL] Stufe 2: -1.5 R einblenden?
input double RL02_Mult   = -1.5;   // [R-LEVEL] Stufe 2: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL02_Color  = clrFireBrick;   // [R-LEVEL] Stufe 2: Linienfarbe
input string RL02_Text   = "-1.5R";   // [R-LEVEL] Stufe 2: Beschriftung am rechten Ende

input bool   RL03_Active = false;   // [R-LEVEL] Stufe 3: -1.0 R = GENAU die SL-Linie. Nur einschalten, wenn Show_LineSL aus ist
input double RL03_Mult   = -1.0;   // [R-LEVEL] Stufe 3: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL03_Color  = clrRed;   // [R-LEVEL] Stufe 3: Linienfarbe
input string RL03_Text   = "SL (-1R)";   // [R-LEVEL] Stufe 3: Beschriftung am rechten Ende

input bool   RL04_Active = false;   // [R-LEVEL] Stufe 4: -0.5 R einblenden? (halber Stop)
input double RL04_Mult   = -0.5;   // [R-LEVEL] Stufe 4: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL04_Color  = clrOrange;   // [R-LEVEL] Stufe 4: Linienfarbe
input string RL04_Text   = "SL/2";   // [R-LEVEL] Stufe 4: Beschriftung am rechten Ende

input bool   RL05_Active = false;   // [R-LEVEL] Stufe 5: 0.5 R einblenden?
input double RL05_Mult   = 0.5;   // [R-LEVEL] Stufe 5: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL05_Color  = clrGreen;   // [R-LEVEL] Stufe 5: Linienfarbe
input string RL05_Text   = "0.5R";   // [R-LEVEL] Stufe 5: Beschriftung am rechten Ende

input bool   RL06_Active = true;   // [R-LEVEL] Stufe 6: 1.0 R einblenden?
input double RL06_Mult   = 1.0;   // [R-LEVEL] Stufe 6: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL06_Color  = clrLimeGreen;   // [R-LEVEL] Stufe 6: Linienfarbe
input string RL06_Text   = "1R";   // [R-LEVEL] Stufe 6: Beschriftung am rechten Ende

input bool   RL07_Active = true;   // [R-LEVEL] Stufe 7: 1.5 R einblenden?
input double RL07_Mult   = 1.5;   // [R-LEVEL] Stufe 7: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL07_Color  = clrGreen;   // [R-LEVEL] Stufe 7: Linienfarbe
input string RL07_Text   = "1.5R";   // [R-LEVEL] Stufe 7: Beschriftung am rechten Ende

input bool   RL08_Active = true;   // [R-LEVEL] Stufe 8: 2.0 R einblenden?
input double RL08_Mult   = 2.0;   // [R-LEVEL] Stufe 8: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL08_Color  = clrWhite;   // [R-LEVEL] Stufe 8: Linienfarbe
input string RL08_Text   = "2R";   // [R-LEVEL] Stufe 8: Beschriftung am rechten Ende

input bool   RL09_Active = false;   // [R-LEVEL] Stufe 9: 2.5 R einblenden?
input double RL09_Mult   = 2.5;   // [R-LEVEL] Stufe 9: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL09_Color  = clrDarkGreen;   // [R-LEVEL] Stufe 9: Linienfarbe
input string RL09_Text   = "2.5R";   // [R-LEVEL] Stufe 9: Beschriftung am rechten Ende

input bool   RL10_Active = true;   // [R-LEVEL] Stufe 10: 3.0 R einblenden?
input double RL10_Mult   = 3.0;   // [R-LEVEL] Stufe 10: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL10_Color  = clrLimeGreen;   // [R-LEVEL] Stufe 10: Linienfarbe
input string RL10_Text   = "3R";   // [R-LEVEL] Stufe 10: Beschriftung am rechten Ende

input bool   RL11_Active = true;   // [R-LEVEL] Stufe 11: 4.0 R einblenden?
input double RL11_Mult   = 4.0;   // [R-LEVEL] Stufe 11: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL11_Color  = clrYellow;   // [R-LEVEL] Stufe 11: Linienfarbe
input string RL11_Text   = "4R";   // [R-LEVEL] Stufe 11: Beschriftung am rechten Ende

input bool   RL12_Active = true;   // [R-LEVEL] Stufe 12: 5.0 R einblenden?
input double RL12_Mult   = 5.0;   // [R-LEVEL] Stufe 12: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL12_Color  = clrAqua;   // [R-LEVEL] Stufe 12: Linienfarbe
input string RL12_Text   = "5R";   // [R-LEVEL] Stufe 12: Beschriftung am rechten Ende

input bool   RL13_Active = false;   // [R-LEVEL] Stufe 13: 6.0 R einblenden?
input double RL13_Mult   = 6.0;   // [R-LEVEL] Stufe 13: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL13_Color  = clrDarkTurquoise;   // [R-LEVEL] Stufe 13: Linienfarbe
input string RL13_Text   = "6R";   // [R-LEVEL] Stufe 13: Beschriftung am rechten Ende

input bool   RL14_Active = false;   // [R-LEVEL] Stufe 14: 7.0 R einblenden?
input double RL14_Mult   = 7.0;   // [R-LEVEL] Stufe 14: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL14_Color  = clrOrange;   // [R-LEVEL] Stufe 14: Linienfarbe
input string RL14_Text   = "7R";   // [R-LEVEL] Stufe 14: Beschriftung am rechten Ende

input bool   RL15_Active = false;   // [R-LEVEL] Stufe 15: 8.0 R einblenden?
input double RL15_Mult   = 8.0;   // [R-LEVEL] Stufe 15: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL15_Color  = clrDeepPink;   // [R-LEVEL] Stufe 15: Linienfarbe
input string RL15_Text   = "8R";   // [R-LEVEL] Stufe 15: Beschriftung am rechten Ende

input bool   RL16_Active = false;   // [R-LEVEL] Stufe 16: 9.0 R einblenden?
input double RL16_Mult   = 9.0;   // [R-LEVEL] Stufe 16: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL16_Color  = clrMediumOrchid;   // [R-LEVEL] Stufe 16: Linienfarbe
input string RL16_Text   = "9R";   // [R-LEVEL] Stufe 16: Beschriftung am rechten Ende

input bool   RL17_Active = false;   // [R-LEVEL] Stufe 17: 10.0 R einblenden?
input double RL17_Mult   = 10.0;   // [R-LEVEL] Stufe 17: Vielfaches von 1 R (negativ = Verlustseite)
input color  RL17_Color  = clrWhite;   // [R-LEVEL] Stufe 17: Linienfarbe
input string RL17_Text   = "10R";   // [R-LEVEL] Stufe 17: Beschriftung am rechten Ende

//+------------------------------------------------------------------+
//| SL AUF SEINER LINIE HALTEN                                        |
//|                                                                   |
//| Der Chart zeigt die SL-Linie und die Minus-Level darunter. Der    |
//| Stop der Order kann davon wegwandern - von Hand, durch einen      |
//| zweiten EA auf demselben Konto, oder weil eine der SL-Quellen des |
//| Managers ihn verschiebt. Dieser Schalter setzt ihn zurueck auf    |
//| die Linie, und zwar in BEIDE Richtungen: enger und weiter.        |
//|                                                                   |
//| Er laesst wieder los, sobald eines von beidem eintritt:           |
//|   - der Trade hat Pin_ReleaseRR erreicht                          |
//|   - eine BE-Stufe hat gefeuert                                    |
//| Das zweite ist wichtig: sonst zoege der Halter den Stop, den      |
//| BE-Stufe 1 gerade auf Einstieg gesetzt hat, sofort wieder in den  |
//| Verlust zurueck - und beide wuerden sich ewig streiten.           |
//|                                                                   |
//| Steht ab Werk AUS. Der Manager-Motor dieses EA hat mehr           |
//| SL-Quellen als der Vorlagen-EA (ATR-SL, Overshoot, Kerzen-SL,     |
//| EMA-SL); wer den Halter einschaltet, stellt sie unterhalb von     |
//| Pin_ReleaseRR faktisch still.                                     |
//+------------------------------------------------------------------+
input string Note_Pin = "  ===== 16. 8EMA - SL AUF SEINER LINIE HALTEN =====  "; // ------------------------------
input bool   Pin_Active     = false;  // [SL-HALTER] Stop zurueck auf seine Linie setzen?
input ENUM_PIN_MODE Pin_Mode  = PINM_FIXED;  // [SL-HALTER] Auf welcher Linie wird der Stop gehalten?
input double Pin_Level      = -1.0;   // [SL-HALTER] fester Level in R (nur bei Modus 2 | -1.0 = die SL-Linie)
input double Pin_ReleaseRR  = 1.5;    // [SL-HALTER] loslassen, sobald der Trade so viel R erreicht (0 = nie loslassen)
input double Pin_TolPips    = 0.0;    // [SL-HALTER] Toleranz in Pips, bevor zurueckgesetzt wird (0 = sofort)
input bool   Pin_Log        = true;   // [SL-HALTER] jedes Zurueckssetzen ins Journal schreiben?

input string Note_14 = "  ===== 17. 8EMA - ORDER-KOMMENTAR =====  "; // ------------------------------
input bool   Comment_Custom     = true;      // [KOMMENTAR] Kommentar aus Bausteinen bauen? false = Text aus Gruppe 1
input string Comment_Sep        = "-";       // [KOMMENTAR] Trennzeichen zwischen den Bausteinen
input string Comment_Wrap       = "";        // [KOMMENTAR] Zeichen vor und hinter dem ganzen Kommentar ("" = ohne)
input string Comment_Name       = "8EMATC";  // [KOMMENTAR] Baustein 1: Kurzname des EA ("" = weglassen)
input string Comment_Version    = "v16";     // [KOMMENTAR] Baustein 2: Version ("" = weglassen)
input bool   Comment_ShowSymbol = true;      // [KOMMENTAR] Baustein 3: Symbolkuerzel anzeigen?
input string Comment_Symbol     = "BTC";       // [KOMMENTAR] Baustein 3: Kuerzel ("" = automatisch die ersten 3 Zeichen des Symbols)
input bool   Comment_ShowDir    = true;      // [KOMMENTAR] Baustein 4: Richtung anzeigen?
input string Comment_DirLong    = "L";       // [KOMMENTAR] Baustein 4: Text fuer Long
input string Comment_DirShort   = "S";       // [KOMMENTAR] Baustein 4: Text fuer Short
input bool   Comment_ShowMagic  = true;      // [KOMMENTAR] Baustein 5: Magic Number anzeigen?
input bool   Comment_ShowPrice  = false;     // [KOMMENTAR] Baustein 6: Einstiegskurs anzeigen?
input bool   Comment_ShowSLPips = false;     // [KOMMENTAR] Baustein 7: SL-Abstand in Pips anzeigen (nur wenn der EA selbst einen SL setzt)
input bool   Comment_ShowTPPips = false;     // [KOMMENTAR] Baustein 8: TP-Abstand in Pips anzeigen (nur wenn der EA selbst einen TP setzt)
input string Comment_Free       = "";        // [KOMMENTAR] Baustein 9: eigener Zusatztext ("" = weglassen)
input int    Comment_MaxLen     = 31;        // [KOMMENTAR] Obergrenze in Zeichen - mehr als 31 kann MT4 nicht
input bool   Comment_LogCut     = true;      // [KOMMENTAR] Meldung ins Journal, wenn gekuerzt werden musste?
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   TEIL 2  -  DER SL/TP-MANAGER V.134 ALS GRUNDGERUEST            #
//| #                                                                  #
//| #   Ab hier steht alles in DERSELBEN REIHENFOLGE wie im Manager:   #
//| #     Allgemein - SL/TP fest - Overshoot - ATR - ATR-SL - ATR-TP - #
//| #     Kursmarken - Stufen-System - Hand-SL - Kerzen-SL - EMA-SL -  #
//| #     Legacy BE/TS - BE-Stufen 1-10 - Trailing-Stufen 1-10 -       #
//| #     Einzel-Schluss - Alle schliessen - Verlust-Ausgleich -       #
//| #     Martingale.                                                  #
//| #                                                                  #
//| #   Der 8-EMA-Teil oben sucht das Setup und oeffnet die Order -    #
//| #   ab diesem Moment gehoert die Position dem Motor hier.          #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

input string Note_Base = "  ===== 18. MANAGER - ALLGEMEIN =====  "; // ------------------------------
input bool   ManageForeignTrades = false;  // [MANAGER] auch Positionen ohne die Magic dieses EA verwalten? (nur auf diesem Symbol)
input int    CheckIntervalSec    = 3;      // [MANAGER] Pruefintervall des Timers in Sekunden
input bool   DebugLog            = false;  // [MANAGER] detailliertes Logging
input int    CleanupIntervalSec  = 300;    // [MANAGER] Abstand der Aufraeumlaeufe in Sekunden

input string Note_CloseReason = "  ===== 19. MANAGER - SCHLIESS-PROTOKOLL UND REIHENFOLGE =====  "; // ------------------------------
input bool   CloseReason_Log        = true;  // [MANAGER] jeden Voll-Schluss mit Grund, Ticket und ausloesendem Wert ins Journal schreiben?
input bool   CycleOrder_StagesFirst = false; // [MANAGER] false = Geld-Schluesse VOR den Stufen | true = BE-/TS-Stufen zuerst

input string Note_Strict = "  ===== 20. MANAGER - STRICT MODE =====  "; // ------------------------------
input bool   StrictMode_Active = true;  // [STRICT] SL/TP-Werte erzwingen: von Hand verschobene Marken werden zurueckgeholt

input string Note_SLTP = "  ===== 21. MANAGER - SL/TP (FESTE PIPS) =====  "; // ------------------------------
input double SL_Pips      = 6000;   // [ALT-SL] fester SL in Pips. Gilt nur bei ATRSL_Mode = 0 und SL_UseATR = false
input bool   SL_UseATR    = false;  // [ALT-SL] SL aus dem ATR. Wird ignoriert, solange ATRSL_Mode ungleich 0 ist
input double SL_ATR_Mult  = 1.0;    // [ALT-SL] Faktor dazu. Nur wirksam bei SL_UseATR = true UND ATRSL_Mode = 0
input double TP_Pips      = 120000; // [ALT-TP] fester TP in Pips. Gilt nur bei ATRTP_Active = false und TP_UseATR = false
input bool   TP_UseATR    = false;  // [ALT-TP] TP aus dem ATR. Wird ignoriert, solange ATRTP_Active greift
input double TP_ATR_Mult  = 20.0;   // [ALT-TP] Faktor dazu. Nur wirksam bei TP_UseATR = true UND ATRSL_Mode = 0

input string Note_Overshoot = "  ===== 22. MANAGER - SL-OVERSHOOT-SCHUTZ =====  "; // ------------------------------
input bool   Overshoot_Active         = true;  // [OVERSHOOT] Schutz aktiv? Market-Schluss, wenn kein wirksamer SL da ist
input int    Overshoot_GraceSeconds   = 180;   // [OVERSHOOT] Gnadenfrist in Sekunden ohne wirksamen SL
input bool   Overshoot_HardMax_Active = true;  // [OVERSHOOT] harte Notbremse aktiv? (sofort)
input double Overshoot_HardMax_Pips   = 18000; // [OVERSHOOT] Notbremse-Schwelle in Pips Verlust
input ENUM_OS_SLREF   Overshoot_SLRef   = OSREF_EFFECTIVE; // [OVERSHOOT] Bezugswert der Gnadenfrist
input ENUM_OS_HARDREF Overshoot_HardRef = OSHARD_ATR;      // [OVERSHOOT] Bezugswert der Notbremse
input double Overshoot_HardMax_ATR    = 3.0;   // [OVERSHOOT] Notbremse als Vielfaches des ATR (nur bei HardRef = 1)
input double Overshoot_SLPips         = 6000;  // [OVERSHOOT] eigener Bezugswert in Pips (nur bei SLRef = 2)
input bool   Overshoot_DebugLog       = false; // [OVERSHOOT] detailliertes Logging

input string Note_ATR = "  ===== 23. MANAGER - ATR ROHWERT (SCHRITT 1 VON 2) =====  "; // ------------------------------
input bool   ATR_Enabled  = true;             // [ATR] ATR-Berechnung aktiv? Basis fuer SL, TP und alle BE-/TS-Stufen
input ENUM_ATR_TF2 ATR_Timeframe = ATRTF_M5;  // [ATR] Timeframe des ATR. Dieser Rohwert steht im Dashboard als erste Zahl
input int    ATR_Period   = 14;               // [ATR] Periode des ATR (Standard 14)
input ENUM_ATR_SMOOTH2 ATR_Smoothing = ATR2_WILDER; // [ATR] Glaettung: 0 = Wilder (wie iATR) | 1 = SMA | 2 = EMA
input double ATR_Multiplier = 1.0;            // [ATR] ALTER Faktor. Wirkt NUR bei ATRSL_Mode = 0 oder ATRSL_UseSlotMult = true

input string Note_ATRSL = "  ===== 24. MANAGER - ATR ALS SL (SCHRITT 2 VON 2, HIER STEHT 1 R) =====  "; // ------------------------------
input ENUM_ATRSL_MODE ATRSL_Mode = ATRSL_ENTRY_LIVE; // [ATR-SL] Ankerpunkt des SL: 0 = aus | 1+2 am EINSTIEG | 3 am PREIS (Trailing)
input double ATRSL_Mult        = 0.5;   // [ATR-SL] >> HAUPTFAKTOR << 1 R = dieser Wert x ATR. Gilt fuer SL, TP und alle Stufen
input bool   ATRSL_UseSlotMult = false; // [ATR-SL] ATR_Multiplier zusaetzlich draufrechnen? false = nur ATRSL_Mult zaehlt (empfohlen)
input bool   ATRSL_AllowWiden  = true;  // [ATR-SL] SL darf sich wieder vom Preis entfernen - nur im Verlust, ab Break-Even gesperrt
input bool   ATRSL_OnlyIfNoSL  = false; // [ATR-SL] nur eintragen, wenn die Position noch gar keinen SL hat
input double ATRSL_MinPips     = 0;     // [ATR-SL] Untergrenze fuer 1 R in Pips (0 = keine)
input double ATRSL_MaxPips     = 0;     // [ATR-SL] Obergrenze fuer 1 R in Pips (0 = keine)
input bool   ATRSL_StagesFollow  = true; // [ATR-SL] BE-/TS-Stufen mit UseATR = true gegen dasselbe 1 R rechnen? (empfohlen true)
input bool   ATRSL_StagesLiveATR = true; // [ATR-SL] Stufen mit dem LAUFENDEN ATR rechnen? false = ATR vom Eroeffnungsmoment
input bool   ATRSL_DebugLog      = false; // [ATR-SL] jeden Rechenschritt des SL ins Journal schreiben?

input string Note_ATRTP = "  ===== 25. MANAGER - ATR ALS TP (VIELFACHES VON 1 R) =====  "; // ------------------------------
input bool   ATRTP_Active = true;  // [ATR-TP] TP aus 1 R rechnen? Greift nur, solange ATRSL_Mode ungleich 0 ist
input double ATRTP_Mult   = 20.0;  // [ATR-TP] TP = dieser Faktor x 1 R (20 = TP liegt 20x so weit weg wie der SL)

input string Note_AbsLevels = "  ===== 26. MANAGER - ABSOLUTE KURSMARKEN STATT PIPS =====  "; // ------------------------------
input bool   AbsLevels_Active   = false;  // [KURSMARKEN] SL/TP als festen Kurs setzen? Ueberschreibt ATR-SL, Stufen, Kerzen- und EMA-SL
input double AbsLevels_SL_Price = 50000;      // [KURSMARKEN] absoluter SL-Kurs (0 = aus)
input double AbsLevels_TP_Price = 150000;      // [KURSMARKEN] absoluter TP-Kurs (0 = aus)
input bool   AbsLevels_UseBE    = false;  // [KURSMARKEN] BE-Stufen samt Teil-Schluessen weiterlaufen lassen?
input ENUM_ABS_STAGES AbsLevels_MaxBEStages = ABSST_5;  // [KURSMARKEN] bis zu welcher BE-Stufe darf gearbeitet werden? 0 = alle
input bool   AbsLevels_UseTS    = false;  // [KURSMARKEN] Trailing-Stufen weiterlaufen lassen?
input ENUM_ABS_STAGES AbsLevels_MaxTSStages = ABSST_10; // [KURSMARKEN] bis zu welcher Trailing-Stufe darf gearbeitet werden? 0 = alle
input bool   AbsLevels_Log      = true;   // [KURSMARKEN] gesetzte und verworfene Marken ins Journal schreiben?
input bool   AbsLevels_SuspendOvershoot = true; // [KURSMARKEN] Overshoot-Schutz aussetzen, solange eine SL-Marke gesetzt ist?

input string Note_Stages = "  ===== 27. MANAGER - STUFEN-SYSTEM =====  "; // ------------------------------
input bool   Stages_Active = true;            // [STUFEN] 10 BE-/10 TS-Stufen aktiv? (false = nur Legacy BE/TS)
input bool   Partial_RoundUpToMinLot = false; // [TEILSCHLUSS] Teil unter der Mindest-Lotgroesse: false = faellt aus | true = aufrunden
input bool   Partial_LogSkipped      = false; // [TEILSCHLUSS] ausgefallene und aufgerundete Teil-Schluesse ins Journal schreiben?
input int    Partial_CooldownSec     = 0;     // [TEILSCHLUSS] Sperrzeit in Sekunden nach einem Teil-Schluss (0 = aus)
input bool   StrictSL_Enforce        = true;  // [SL-HALTEN] besten je erreichten SL merken und manuelles Aufweiten zurueckholen?
input double StrictSL_TolerancePips  = 0;     // [SL-HALTEN] Toleranz in Pips, bevor zurueckgeholt wird (0 = sofort)
input bool   StrictSL_LogRestore     = true;  // [SL-HALTEN] jede Rueckholung ins Journal schreiben?
input bool   StrictSL_CatchUpStages  = true;  // [SL-HALTEN] SL immer auf das Niveau ziehen, das der aktuelle Gewinn rechtfertigt
input bool   StrictSL_LogCatchUp     = true;  // [SL-HALTEN] Nachziehen und blockierte Stufen ins Journal schreiben?

input string Note_ManualSL = "  ===== 28. MANAGER - SL VON HAND VERSCHIEBEN =====  "; // ------------------------------
input bool   ManualSL_Allow      = false; // [HAND-SL] von Hand gesetzten SL akzeptieren statt ihn zurueckzuholen?
input bool   ManualSL_AllowWider = true;  // [HAND-SL] darf der SL von Hand WEITER weg vom Kurs geschoben werden?
input bool   ManualSL_AllowCloser= true;  // [HAND-SL] darf der SL von Hand NAEHER an den Kurs geschoben werden?
input double ManualSL_TolerancePips = 0;  // [HAND-SL] ab wie vielen Pips Abweichung gilt es als Handeingriff (0 = 2 Pips)
input bool   ManualSL_KeepAgainstStages = false; // [HAND-SL] false = Stufen duerfen weiter nachziehen | true = EA laesst den SL in Ruhe
input bool   ManualSL_Log        = true;  // [HAND-SL] erkannte Handeingriffe ins Journal schreiben?
input bool   StageState_PositionKeyed = true; // [MERKER] Erledigt-Markierung auch an der POSITION festmachen, nicht nur am Ticket
input ENUM_STM_POSKEY StageState_KeyMode = STMKEY_TIME_PRICE; // [MERKER] Woran der Merker haengt
input bool   StageState_Log = true;      // [MERKER] wiederhergestellte Merker ins Journal schreiben?

input string Note_CandleSL = "  ===== 29. MANAGER - SL AN DER KERZE =====  "; // ------------------------------
input bool   CandleSL_Active     = false;  // [KERZEN-SL] SL an die letzte Gegenkerze legen? Long = Tief der roten Kerze
input ENUM_ATR_TF2 CandleSL_Timeframe = ATRTF_M5; // [KERZEN-SL] Timeframe der Kerzen (unabhaengig vom ATR-Timeframe)
input int    CandleSL_Count      = 1;      // [KERZEN-SL] 1 = naechste Gegenkerze | 2 = die vorletzte | usw.
input int    CandleSL_MinGap     = 0;      // [KERZEN-SL] Mindestabstand in Kerzen zur laufenden Kerze
input ENUM_CANDLE_ANCHOR CandleSL_Anchor = CANDLE_WICK; // [KERZEN-SL] Ankerpunkt: 0 = Docht | 1 = Kerzenkoerper
input double CandleSL_BufferPips = 0;      // [KERZEN-SL] zusaetzlicher Abstand in Pips unter/ueber dem Ankerpunkt
input double CandleSL_MinDistPips= 0;      // [KERZEN-SL] Mindestabstand des fertigen SL zum aktuellen Kurs (0 = aus)
input int    CandleSL_MaxBars    = 200;    // [KERZEN-SL] so viele Kerzen wird zurueckgesucht, dann Abbruch
input bool   CandleSL_OnlyTighten= true;   // [KERZEN-SL] SL darf nur enger werden. false = Modus fuehrt und darf aufweiten
input bool   CandleSL_Log        = false;  // [KERZEN-SL] jede Verschiebung ins Journal schreiben?

input string Note_EmaSL = "  ===== 30. MANAGER - SL AN DER GLEITENDEN LINIE =====  "; // ------------------------------
input bool   EmaSL_Active        = false;  // [EMA-SL] SL permanent auf dem Wert der gleitenden Linie halten?
input ENUM_ATR_TF2 EmaSL_Timeframe = ATRTF_M1; // [EMA-SL] Timeframe der Linie (z.B. M1)
input int    EmaSL_Period        = 8;      // [EMA-SL] Periode der Linie (z.B. 8)
input ENUM_MA_METHOD EmaSL_Method = MODE_EMA; // [EMA-SL] Berechnungsart: 0 = SMA | 1 = EMA | 2 = SMMA | 3 = LWMA
input ENUM_APPLIED_PRICE EmaSL_AppliedPrice = PRICE_CLOSE; // [EMA-SL] Preisbasis der Linie
input int    EmaSL_Shift         = 1;      // [EMA-SL] 1 = Wert der letzten fertigen Kerze | 0 = laufende Kerze
input double EmaSL_BufferPips    = 0;      // [EMA-SL] zusaetzlicher Abstand in Pips unter/ueber der Linie
input bool   EmaSL_OnlyTighten   = true;   // [EMA-SL] SL darf nur enger werden. false = SL haelt die Linie exakt
input bool   EmaSL_Log           = false;  // [EMA-SL] jede Verschiebung ins Journal schreiben?

input string Note_Legacy = "  ===== 31. MANAGER - LEGACY BE / TS (nur wenn Stufen aus) =====  "; // ------------------------------
input bool   BE_Active    = true;   // [LEGACY] einfaches Break-Even (nur wenn Stages_Active = false)
input int    BE_Trigger   = 9000;   // [LEGACY] BE-Ausloeser in Pips
input int    BE_Shift     = 60;     // [LEGACY] BE-Verschiebung in Pips
input bool   TS_Active    = true;   // [LEGACY] einfacher Trailing Stop (nur wenn Stages_Active = false)
input int    TS_Trigger   = 18000;  // [LEGACY] TS-Ausloeser in Pips
input int    TS_Distance  = 6000;   // [LEGACY] TS-Abstand in Pips
input int    TS_Step      = 60;     // [LEGACY] TS-Schrittweite in Pips
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   BREAK-EVEN-STUFEN 1-10 MIT TEILPROFITEN                        #
//| #                                                                  #
//| #   Jede Stufe hat einen Ausloeser (Gewinn) und ein SL-Ziel.       #
//| #   Beides entweder als feste Pips oder als Vielfaches von 1 R.    #
//| #   1 R kommt aus dem ATR - siehe Gruppe 24, ATRSL_Mult.           #
//| #   Beim Ausloesen wird optional ein Teil der Position geschlossen.#
//| #   Der Grundschalter dazu steht in Gruppe 27.                     #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

input string Note_BE01 = "  === BE-STUFE 1 (1.5R -> SL 1% vom SL, 25% Teil-Schluss) ===  "; // ------------------------------
input bool   BE01_Enabled     = true;   // [BE1] Stufe aktivieren?
input bool   BE01_UseATR      = true;   // [BE1] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE01_TrigFixed   = 9000;   // [BE1] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE01_TrigATR     = 1.50;   // [BE1] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE01_SLFixed     = 60;   // [BE1] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE01_SLATR       = 0.01;   // [BE1] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE01_PartialOn   = true;   // [BE1] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE01_PartialType = PART2_PERCENT; // [BE1] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE01_PartialVal  = 25;   // [BE1] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE02 = "  === BE-STUFE 2 (2R -> SL 1R, 20% Teil-Schluss) ===  "; // ------------------------------
input bool   BE02_Enabled     = true;   // [BE2] Stufe aktivieren?
input bool   BE02_UseATR      = true;   // [BE2] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE02_TrigFixed   = 12000;   // [BE2] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE02_TrigATR     = 2.00;   // [BE2] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE02_SLFixed     = 6000;   // [BE2] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE02_SLATR       = 1.00;   // [BE2] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE02_PartialOn   = true;   // [BE2] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE02_PartialType = PART2_PERCENT; // [BE2] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE02_PartialVal  = 20;   // [BE2] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE03 = "  === BE-STUFE 3 (3R -> SL 2R, 15% Teil-Schluss) ===  "; // ------------------------------
input bool   BE03_Enabled     = true;   // [BE3] Stufe aktivieren?
input bool   BE03_UseATR      = true;   // [BE3] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE03_TrigFixed   = 18000;   // [BE3] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE03_TrigATR     = 3.00;   // [BE3] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE03_SLFixed     = 12000;   // [BE3] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE03_SLATR       = 2.00;   // [BE3] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE03_PartialOn   = true;   // [BE3] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE03_PartialType = PART2_PERCENT; // [BE3] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE03_PartialVal  = 15;   // [BE3] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE04 = "  === BE-STUFE 4 (4R -> SL 3R, 15% Teil-Schluss) ===  "; // ------------------------------
input bool   BE04_Enabled     = true;   // [BE4] Stufe aktivieren?
input bool   BE04_UseATR      = true;   // [BE4] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE04_TrigFixed   = 24000;   // [BE4] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE04_TrigATR     = 4.00;   // [BE4] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE04_SLFixed     = 18000;   // [BE4] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE04_SLATR       = 3.00;   // [BE4] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE04_PartialOn   = true;   // [BE4] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE04_PartialType = PART2_PERCENT; // [BE4] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE04_PartialVal  = 15;   // [BE4] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE05 = "  === BE-STUFE 5 (5R -> SL 4R, 10% Teil-Schluss) ===  "; // ------------------------------
input bool   BE05_Enabled     = true;   // [BE5] Stufe aktivieren?
input bool   BE05_UseATR      = true;   // [BE5] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE05_TrigFixed   = 30000;   // [BE5] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE05_TrigATR     = 5.00;   // [BE5] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE05_SLFixed     = 24000;   // [BE5] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE05_SLATR       = 4.00;   // [BE5] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE05_PartialOn   = true;   // [BE5] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE05_PartialType = PART2_PERCENT; // [BE5] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE05_PartialVal  = 10;   // [BE5] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE06 = "  === BE-STUFE 6 (Reserve) ===  "; // ------------------------------
input bool   BE06_Enabled     = false;   // [BE6] Stufe aktivieren?
input bool   BE06_UseATR      = true;   // [BE6] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE06_TrigFixed   = 0;   // [BE6] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE06_TrigATR     = 6.00;   // [BE6] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE06_SLFixed     = 0;   // [BE6] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE06_SLATR       = 5.00;   // [BE6] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE06_PartialOn   = false;   // [BE6] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE06_PartialType = PART2_PERCENT; // [BE6] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE06_PartialVal  = 5;   // [BE6] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE07 = "  === BE-STUFE 7 (Reserve) ===  "; // ------------------------------
input bool   BE07_Enabled     = false;   // [BE7] Stufe aktivieren?
input bool   BE07_UseATR      = true;   // [BE7] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE07_TrigFixed   = 0;   // [BE7] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE07_TrigATR     = 7.00;   // [BE7] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE07_SLFixed     = 0;   // [BE7] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE07_SLATR       = 6.00;   // [BE7] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE07_PartialOn   = false;   // [BE7] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE07_PartialType = PART2_PERCENT; // [BE7] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE07_PartialVal  = 5;   // [BE7] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE08 = "  === BE-STUFE 8 (Reserve) ===  "; // ------------------------------
input bool   BE08_Enabled     = false;   // [BE8] Stufe aktivieren?
input bool   BE08_UseATR      = true;   // [BE8] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE08_TrigFixed   = 0;   // [BE8] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE08_TrigATR     = 8.00;   // [BE8] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE08_SLFixed     = 0;   // [BE8] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE08_SLATR       = 7.00;   // [BE8] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE08_PartialOn   = false;   // [BE8] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE08_PartialType = PART2_PERCENT; // [BE8] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE08_PartialVal  = 20;   // [BE8] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE09 = "  === BE-STUFE 9 (Reserve) ===  "; // ------------------------------
input bool   BE09_Enabled     = false;   // [BE9] Stufe aktivieren?
input bool   BE09_UseATR      = true;   // [BE9] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE09_TrigFixed   = 0;   // [BE9] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE09_TrigATR     = 9.00;   // [BE9] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE09_SLFixed     = 0;   // [BE9] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE09_SLATR       = 8.00;   // [BE9] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE09_PartialOn   = false;   // [BE9] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE09_PartialType = PART2_PERCENT; // [BE9] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE09_PartialVal  = 20;   // [BE9] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

input string Note_BE10 = "  === BE-STUFE 10 (Reserve) ===  "; // ------------------------------
input bool   BE10_Enabled     = false;   // [BE10] Stufe aktivieren?
input bool   BE10_UseATR      = true;   // [BE10] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double BE10_TrigFixed   = 0;   // [BE10] Ausloeser in Pips Gewinn (nur bei UseATR = false)
input double BE10_TrigATR     = 10.00;   // [BE10] Ausloeser als Vielfaches von 1 R (nur bei UseATR = true)
input double BE10_SLFixed     = 0;   // [BE10] SL-Ziel in Pips Gewinn, 0 = Einstieg (nur bei UseATR = false)
input double BE10_SLATR       = 9.00;   // [BE10] SL-Ziel als Vielfaches von 1 R (nur bei UseATR = true)
input bool   BE10_PartialOn   = false;   // [BE10] Teil-Schluss beim Ausloesen?
input ENUM_PARTIAL_TYPE2 BE10_PartialType = PART2_PERCENT; // [BE10] Teil-Schluss in Prozent oder feste Lotgroesse?
input double BE10_PartialVal  = 20;   // [BE10] Teil-Schluss-Wert (Prozent: 20 = 20% | Lot: 0.02 = 0.02 Lots)

//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   TRAILING-STUFEN 1-10                                           #
//| #                                                                  #
//| #   Start   = ab wie viel Gewinn die Stufe uebernimmt.             #
//| #   Abstand = wie weit der SL hinter dem Preis herlaeuft.          #
//| #   Step    = wie weit sich der Preis bewegen muss, bevor der SL   #
//| #             ueberhaupt nachgezogen wird (Ruhe im Journal).       #
//| #   Es gilt immer die ENGSTE bisher erreichte Stufe.               #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

input string Note_TS01 = "  === TRAILING-STUFE 1 ===  "; // ------------------------------
input bool   TS01_Enabled    = true;   // [TS1] Stufe aktivieren?
input bool   TS01_UseATR     = true;   // [TS1] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS01_StartFixed = 30001;   // [TS1] Start in Pips Gewinn (nur bei UseATR = false)
input double TS01_StartATR   = 5.01;   // [TS1] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS01_GapFixed   = 6000;   // [TS1] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS01_GapATR     = 1.00;   // [TS1] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS01_StepFixed  = 60;   // [TS1] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS01_StepATR    = 0.01;   // [TS1] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS02 = "  === TRAILING-STUFE 2 ===  "; // ------------------------------
input bool   TS02_Enabled    = true;   // [TS2] Stufe aktivieren?
input bool   TS02_UseATR     = true;   // [TS2] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS02_StartFixed = 36000;   // [TS2] Start in Pips Gewinn (nur bei UseATR = false)
input double TS02_StartATR   = 6.00;   // [TS2] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS02_GapFixed   = 4800;   // [TS2] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS02_GapATR     = 0.80;   // [TS2] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS02_StepFixed  = 60;   // [TS2] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS02_StepATR    = 0.01;   // [TS2] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS03 = "  === TRAILING-STUFE 3 ===  "; // ------------------------------
input bool   TS03_Enabled    = true;   // [TS3] Stufe aktivieren?
input bool   TS03_UseATR     = true;   // [TS3] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS03_StartFixed = 42000;   // [TS3] Start in Pips Gewinn (nur bei UseATR = false)
input double TS03_StartATR   = 7.00;   // [TS3] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS03_GapFixed   = 3600;   // [TS3] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS03_GapATR     = 0.60;   // [TS3] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS03_StepFixed  = 60;   // [TS3] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS03_StepATR    = 0.01;   // [TS3] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS04 = "  === TRAILING-STUFE 4 ===  "; // ------------------------------
input bool   TS04_Enabled    = true;   // [TS4] Stufe aktivieren?
input bool   TS04_UseATR     = true;   // [TS4] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS04_StartFixed = 48000;   // [TS4] Start in Pips Gewinn (nur bei UseATR = false)
input double TS04_StartATR   = 8.00;   // [TS4] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS04_GapFixed   = 2400;   // [TS4] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS04_GapATR     = 0.40;   // [TS4] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS04_StepFixed  = 60;   // [TS4] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS04_StepATR    = 0.01;   // [TS4] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS05 = "  === TRAILING-STUFE 5 ===  "; // ------------------------------
input bool   TS05_Enabled    = true;   // [TS5] Stufe aktivieren?
input bool   TS05_UseATR     = true;   // [TS5] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS05_StartFixed = 54000;   // [TS5] Start in Pips Gewinn (nur bei UseATR = false)
input double TS05_StartATR   = 9.00;   // [TS5] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS05_GapFixed   = 1200;   // [TS5] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS05_GapATR     = 0.20;   // [TS5] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS05_StepFixed  = 60;   // [TS5] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS05_StepATR    = 0.01;   // [TS5] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS06 = "  === TRAILING-STUFE 6 ===  "; // ------------------------------
input bool   TS06_Enabled    = true;   // [TS6] Stufe aktivieren?
input bool   TS06_UseATR     = true;   // [TS6] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS06_StartFixed = 60000;   // [TS6] Start in Pips Gewinn (nur bei UseATR = false)
input double TS06_StartATR   = 10.00;   // [TS6] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS06_GapFixed   = 1080;   // [TS6] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS06_GapATR     = 0.18;   // [TS6] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS06_StepFixed  = 60;   // [TS6] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS06_StepATR    = 0.01;   // [TS6] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS07 = "  === TRAILING-STUFE 7 ===  "; // ------------------------------
input bool   TS07_Enabled    = true;   // [TS7] Stufe aktivieren?
input bool   TS07_UseATR     = true;   // [TS7] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS07_StartFixed = 66000;   // [TS7] Start in Pips Gewinn (nur bei UseATR = false)
input double TS07_StartATR   = 11.00;   // [TS7] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS07_GapFixed   = 960;   // [TS7] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS07_GapATR     = 0.16;   // [TS7] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS07_StepFixed  = 60;   // [TS7] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS07_StepATR    = 0.01;   // [TS7] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS08 = "  === TRAILING-STUFE 8 ===  "; // ------------------------------
input bool   TS08_Enabled    = true;   // [TS8] Stufe aktivieren?
input bool   TS08_UseATR     = true;   // [TS8] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS08_StartFixed = 72000;   // [TS8] Start in Pips Gewinn (nur bei UseATR = false)
input double TS08_StartATR   = 12.00;   // [TS8] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS08_GapFixed   = 840;   // [TS8] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS08_GapATR     = 0.14;   // [TS8] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS08_StepFixed  = 60;   // [TS8] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS08_StepATR    = 0.01;   // [TS8] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS09 = "  === TRAILING-STUFE 9 ===  "; // ------------------------------
input bool   TS09_Enabled    = true;   // [TS9] Stufe aktivieren?
input bool   TS09_UseATR     = true;   // [TS9] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS09_StartFixed = 78000;   // [TS9] Start in Pips Gewinn (nur bei UseATR = false)
input double TS09_StartATR   = 13.00;   // [TS9] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS09_GapFixed   = 720;   // [TS9] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS09_GapATR     = 0.12;   // [TS9] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS09_StepFixed  = 60;   // [TS9] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS09_StepATR    = 0.01;   // [TS9] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_TS10 = "  === TRAILING-STUFE 10 ===  "; // ------------------------------
input bool   TS10_Enabled    = true;   // [TS10] Stufe aktivieren?
input bool   TS10_UseATR     = true;   // [TS10] true = Werte als ATR-Vielfache (1 R) | false = feste Pips
input double TS10_StartFixed = 84000;   // [TS10] Start in Pips Gewinn (nur bei UseATR = false)
input double TS10_StartATR   = 14.00;   // [TS10] Start als Vielfaches von 1 R (nur bei UseATR = true)
input double TS10_GapFixed   = 600;   // [TS10] SL-Abstand zum Preis in Pips (nur bei UseATR = false)
input double TS10_GapATR     = 0.10;   // [TS10] SL-Abstand als Vielfaches von 1 R (nur bei UseATR = true)
input double TS10_StepFixed  = 60;   // [TS10] Mindestbewegung in Pips vor dem SL-Nachzug (nur bei UseATR = false)
input double TS10_StepATR    = 0.01;   // [TS10] Mindestbewegung als Vielfaches von 1 R (nur bei UseATR = true)

input string Note_Single = "  ===== 32. MANAGER - EINZELNE ORDER SCHLIESSEN =====  "; // ------------------------------
input bool   SingleSL_Active = false;  // [EINZEL] einzelne Order bei Maximalverlust schliessen?
input double SingleSL_Loss   = 100.0;  // [EINZEL] max. Verlust je Order in Kontowaehrung (positiv eintragen)
input bool   SingleTP_Active = false;  // [EINZEL] einzelne Order bei Zielgewinn schliessen?
input double SingleTP_Target = 100.0;  // [EINZEL] Ziel-Gewinn je Order in Kontowaehrung

input string Note_CloseAll = "  ===== 33. MANAGER - ALLE POSITIONEN SCHLIESSEN =====  "; // ------------------------------
input bool   CloseAll_SL_Active = false;  // [SCHLIESSEN] alle Positionen dieses Symbols bei Gesamtverlust schliessen?
input double CloseAll_SL_Loss   = 100.0;  // [SCHLIESSEN] max. Gesamtverlust in Kontowaehrung (positiv eintragen)
input bool   CloseAll_Active    = false;  // [SCHLIESSEN] alle Positionen dieses Symbols bei Gesamtgewinn schliessen?
input double CloseAll_Profit    = 100.0;  // [SCHLIESSEN] Ziel-Gewinn in Kontowaehrung fuer alle Positionen zusammen

//+------------------------------------------------------------------+
//| VERLUST-AUSGLEICH / PROFIT-ZIEL                                   |
//|                                                                   |
//| Holt einen frueheren Verlust wieder herein: sobald der schwebende |
//| Gewinn den Referenzverlust plus Puffer deckt, wird geschlossen.   |
//| Mit PartialOnly = true nur so viele Lots, wie den Zielbetrag      |
//| decken - der Rest laeuft mit Stufen und Trailing weiter.          |
//| MinBEStages haelt den Ausgleich zurueck, bis das Stufensystem     |
//| seine Teil-Schluesse nehmen durfte.                               |
//+------------------------------------------------------------------+
input string Note_Recover = "  ===== 34. MANAGER - VERLUST-AUSGLEICH / PROFIT-ZIEL =====  "; // ------------------------------
input bool   Recover_Active = true;   // [AUSGLEICH] Verlust-Ausgleich aktivieren? (schliesst bei Referenzverlust + Puffer)
input ENUM_REF_BASIS Ref_Basis = REF_ALL_LOSS_TODAY; // [AUSGLEICH] Referenzbasis: welcher vergangene Wert gilt als Bezug?
input ENUM_MG_BUFFER_TYPE Recover_BufferType = BUF_PERCENT; // [AUSGLEICH] Pufferart: Prozent auf den Verlust oder fester Betrag
input double Recover_BufferValue = 33.34; // [AUSGLEICH] Pufferwert (Prozent: 10 = +10% | Fixbetrag: 10 = +10 Kontowaehrung)
input bool   ProfitMult_Active = false;   // [AUSGLEICH] Profit-Multiplikator aktivieren? (schliesst beim Vielfachen des Referenzwerts)
input double ProfitMult_Value  = 2.0;     // [AUSGLEICH] Multiplikator fuer das Profit-Ziel (2.0 = doppelter Referenzwert)
input int    Recover_MinBEStages = 0;     // [AUSGLEICH] erst schliessen, wenn so viele BE-Stufen gelaufen sind. 0 = sofort
input bool   Recover_PartialOnly = true;  // [AUSGLEICH] nur so viele Lots schliessen, wie den Zielbetrag decken? false = alles zu

//+------------------------------------------------------------------+
//| MARTINGALE-TRACKING                                               |
//|                                                                   |
//| Zaehlt die Verlustserie mit und errechnet daraus die naechste     |
//| Lotgroesse. Steht standardmaessig AUS - genau wie im Manager.     |
//| Im Manager ist das reine Anzeige; hier kann die errechnete        |
//| Lotgroesse zusaetzlich den Einstieg steuern, wenn in Gruppe 11    |
//| die Positionsgroesse auf Modus 3 gestellt wird.                   |
//+------------------------------------------------------------------+
input string Note_MG = "  ===== 35. MANAGER - MARTINGALE ALLGEMEIN =====  "; // ------------------------------
input bool   MG_Active = false;              // [MG] MG-Tracking aktivieren?
input ENUM_MG_MODE MG_Mode = MG_MANUAL;      // [MG] manuelle Stufen-Tabelle oder Formel-Modus verwenden?
input bool   MG_ResetOnLast = true;          // [MG] nach der letzten aktiven Stufe auf Stufe 1 zuruecksetzen?
input bool   MG_TradeOnlyActive = false;     // [MG] Trade-Only: nur eine feste Stufe nutzen (Verlustserie ignorieren)
input int    MG_TradeOnlyStage  = 1;         // [MG] welche Stufe (1-20) bei Trade-Only?

input string Note_MG_Formula = "  ===== 36. MANAGER - MARTINGALE FORMEL =====  "; // ------------------------------
input double MG_F_StartLot    = 0.01;        // [MG-FORMEL] Start-Lot Stufe 1 (wird genutzt wenn > 0)
input double MG_F_StartMoney  = 10;// [MG-FORMEL] Start-Betrag Stufe 1 (nur wenn StartLot = 0)
input int    MG_F_Steps       = 10;          // [MG-FORMEL] Anzahl genutzter Stufen (1-20)
input double MG_F_DefaultMult = 2.34;        // [MG-FORMEL] Standard-Multiplikator je Stufe
input double MG_F_Mult01 = 0;                 // [MG-FORMEL] St.1: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult02 = 0;                 // [MG-FORMEL] St.2: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult03 = 0;                 // [MG-FORMEL] St.3: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult04 = 0;                 // [MG-FORMEL] St.4: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult05 = 0;                 // [MG-FORMEL] St.5: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult06 = 0;                 // [MG-FORMEL] St.6: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult07 = 0;                 // [MG-FORMEL] St.7: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult08 = 0;                 // [MG-FORMEL] St.8: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult09 = 0;                 // [MG-FORMEL] St.9: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult10 = 0;                 // [MG-FORMEL] St.10: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult11 = 0;                 // [MG-FORMEL] St.11: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult12 = 0;                 // [MG-FORMEL] St.12: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult13 = 0;                 // [MG-FORMEL] St.13: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult14 = 0;                 // [MG-FORMEL] St.14: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult15 = 0;                 // [MG-FORMEL] St.15: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult16 = 0;                 // [MG-FORMEL] St.16: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult17 = 0;                 // [MG-FORMEL] St.17: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult18 = 0;                 // [MG-FORMEL] St.18: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult19 = 0;                 // [MG-FORMEL] St.19: eigener Multiplikator (0 = Standard nutzen)
input double MG_F_Mult20 = 0;                 // [MG-FORMEL] St.20: eigener Multiplikator (0 = Standard nutzen)

input string Note_MG01 = "  === MG-STUFE 1 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG01_Mode = MG_STEP_LOT; // [MG1] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG01_Lot   = 0;   // [MG1] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG01_Money = 0;   // [MG1] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG02 = "  === MG-STUFE 2 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG02_Mode = MG_STEP_LOT; // [MG2] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG02_Lot   = 0;   // [MG2] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG02_Money = 0;   // [MG2] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG03 = "  === MG-STUFE 3 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG03_Mode = MG_STEP_LOT; // [MG3] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG03_Lot   = 0;   // [MG3] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG03_Money = 0;   // [MG3] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG04 = "  === MG-STUFE 4 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG04_Mode = MG_STEP_LOT; // [MG4] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG04_Lot   = 0;   // [MG4] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG04_Money = 0;   // [MG4] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG05 = "  === MG-STUFE 5 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG05_Mode = MG_STEP_LOT; // [MG5] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG05_Lot   = 0;   // [MG5] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG05_Money = 0;   // [MG5] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG06 = "  === MG-STUFE 6 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG06_Mode = MG_STEP_LOT; // [MG6] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG06_Lot   = 0;   // [MG6] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG06_Money = 0;   // [MG6] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG07 = "  === MG-STUFE 7 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG07_Mode = MG_STEP_LOT; // [MG7] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG07_Lot   = 0;   // [MG7] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG07_Money = 0;   // [MG7] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG08 = "  === MG-STUFE 8 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG08_Mode = MG_STEP_LOT; // [MG8] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG08_Lot   = 0;   // [MG8] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG08_Money = 0;   // [MG8] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG09 = "  === MG-STUFE 9 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG09_Mode = MG_STEP_LOT; // [MG9] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG09_Lot   = 0;   // [MG9] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG09_Money = 0;   // [MG9] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG10 = "  === MG-STUFE 10 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG10_Mode = MG_STEP_LOT; // [MG10] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG10_Lot   = 0;   // [MG10] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG10_Money = 0;   // [MG10] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG11 = "  === MG-STUFE 11 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG11_Mode = MG_STEP_LOT; // [MG11] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG11_Lot   = 0;   // [MG11] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG11_Money = 0;   // [MG11] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG12 = "  === MG-STUFE 12 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG12_Mode = MG_STEP_LOT; // [MG12] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG12_Lot   = 0;   // [MG12] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG12_Money = 0;   // [MG12] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG13 = "  === MG-STUFE 13 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG13_Mode = MG_STEP_LOT; // [MG13] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG13_Lot   = 0;   // [MG13] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG13_Money = 0;   // [MG13] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG14 = "  === MG-STUFE 14 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG14_Mode = MG_STEP_LOT; // [MG14] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG14_Lot   = 0;   // [MG14] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG14_Money = 0;   // [MG14] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG15 = "  === MG-STUFE 15 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG15_Mode = MG_STEP_LOT; // [MG15] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG15_Lot   = 0;   // [MG15] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG15_Money = 0;   // [MG15] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG16 = "  === MG-STUFE 16 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG16_Mode = MG_STEP_LOT; // [MG16] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG16_Lot   = 0;   // [MG16] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG16_Money = 0;   // [MG16] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG17 = "  === MG-STUFE 17 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG17_Mode = MG_STEP_LOT; // [MG17] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG17_Lot   = 0;   // [MG17] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG17_Money = 0;   // [MG17] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG18 = "  === MG-STUFE 18 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG18_Mode = MG_STEP_LOT; // [MG18] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG18_Lot   = 0;   // [MG18] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG18_Money = 0;   // [MG18] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG19 = "  === MG-STUFE 19 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG19_Mode = MG_STEP_LOT; // [MG19] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG19_Lot   = 0;   // [MG19] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG19_Money = 0;   // [MG19] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

input string Note_MG20 = "  === MG-STUFE 20 ===  "; // ------------------------------
input ENUM_MG_STEP_MODE MG20_Mode = MG_STEP_LOT; // [MG20] Lot-Wert oder Berechnung aus dem Geldbetrag?
input double MG20_Lot   = 0;   // [MG20] feste Lotgroesse (0 = Stufe uebersprungen)
input double MG20_Money = 0;   // [MG20] Risikobetrag in Kontowaehrung (0 = Stufe uebersprungen)

//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   TEIL 3  -  ZEITFILTER                                          #
//| #                                                                  #
//| #   Der Hauptschalter steht auf false: ohne ihn wird rund um die   #
//| #   Uhr gehandelt. Steht er auf true, gilt fuer jeden Wochentag    #
//| #   die eigene Zeile - Format "HH:MM-HH:MM", Serverzeit.           #
//| #   Ist die Endzeit KLEINER als die Startzeit, laeuft das Fenster  #
//| #   ueber Mitternacht (z.B. 21:59-02:00 = abends bis nachts).      #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

input string Note_Time = "  ===== 37. ZEITFILTER =====  "; // ------------------------------
input bool   TimeFilter_Active = false;             // [ZEIT] Hauptschalter: Zeitfilter ueberhaupt anwenden?
input bool   Time_Mon_Active   = true;              // [ZEIT] Montag handeln?
input string Time_Mon_Window   = "21:59-02:00";     // [ZEIT] Montag: Handelsfenster "HH:MM-HH:MM"
input bool   Time_Tue_Active   = true;              // [ZEIT] Dienstag handeln?
input string Time_Tue_Window   = "21:59-02:00";     // [ZEIT] Dienstag: Handelsfenster "HH:MM-HH:MM"
input bool   Time_Wed_Active   = true;              // [ZEIT] Mittwoch handeln?
input string Time_Wed_Window   = "21:59-02:00";     // [ZEIT] Mittwoch: Handelsfenster "HH:MM-HH:MM"
input bool   Time_Thu_Active   = true;              // [ZEIT] Donnerstag handeln?
input string Time_Thu_Window   = "21:59-02:00";     // [ZEIT] Donnerstag: Handelsfenster "HH:MM-HH:MM"
input bool   Time_Fri_Active   = true;              // [ZEIT] Freitag handeln?
input string Time_Fri_Window   = "21:59-02:00";     // [ZEIT] Freitag: Handelsfenster "HH:MM-HH:MM"
input bool   Time_Sat_Active   = true;              // [ZEIT] Samstag handeln?
input string Time_Sat_Window   = "21:59-02:00";     // [ZEIT] Samstag: Handelsfenster "HH:MM-HH:MM"
input bool   Time_Sun_Active   = true;              // [ZEIT] Sonntag handeln?
input string Time_Sun_Window   = "21:59-02:00";     // [ZEIT] Sonntag: Handelsfenster "HH:MM-HH:MM"
input bool   TimeFilter_Log    = false;             // [ZEIT] abgelehnte Einstiege wegen der Uhrzeit ins Journal schreiben?
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   TEIL 6  -  DASHBOARD                                           #
//| #                                                                  #
//| #   Der obere Block ist 1:1 der SL/TP-Manager V.134: Kopfzeile,    #
//| #   Button-Leiste, Slot-Zeile, BE/TS, Price, Range, Spread, ATR    #
//| #   mit [SET], Trade-Stats, Winrate, Drawdown, Floating, Est.Loss  #
//| #   und Est.Profit.                                                #
//| #                                                                  #
//| #   Darunter der 8-EMA-Block mit allem, was der Manager NICHT      #
//| #   kennt: Entry-Modus, Trend, EMA8, Status, Timeframe-Matrix und  #
//| #   die Gesamt-Statistik. Bewusst ohne Doppelungen - Spread, ATR,  #
//| #   BE/TS, Floating und Trade-Stats stehen nur oben.               #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

input string Note_DbGeneral = "  ===== 38. DASHBOARD - ALLGEMEIN =====  "; // ------------------------------
input bool   ShowDashboard      = true;      // [DASHBOARD] Dashboard ueberhaupt anzeigen?
input bool   Dashboard_KeepOnTop= true;      // [DASHBOARD] Panel im Vordergrund halten, wenn Indikatoren dazukommen?
input int    Dashboard_TopCheckSec = 3;      // [DASHBOARD] wie oft auf neue Chart-Objekte geprueft wird (Sekunden)
input bool   Dashboard_LogKeepOnTop = false; // [DASHBOARD] jedes Neuaufbauen ins Journal schreiben?
input int    Dashboard_X        = 20;        // [DASHBOARD] X-Position (Pixel von links)
input int    Dashboard_Y        = 20;        // [DASHBOARD] Y-Position (Pixel von oben)
input int    Dashboard_Width    = 405;       // [DASHBOARD] Breite in Pixeln
input int    Dashboard_Height   = 990;       // [DASHBOARD] Hoehe in Pixeln
input int    Dashboard_Height_Min = 28;      // [DASHBOARD] Hoehe im eingeklappten Zustand
input color  Dashboard_BGColor  = clrBlack;  // [DASHBOARD] Hintergrundfarbe
input color  Dashboard_BorderColor = clrGold;// [DASHBOARD] Rahmenfarbe
input color  Color_Active       = clrLime;   // [DASHBOARD] Standardfarbe wenn der EA handelt
input color  Color_Inactive     = clrGray;   // [DASHBOARD] Standardfarbe wenn der EA pausiert
input int    Dashboard_MaxChars = 63;        // [DASHBOARD] Zeichen je Chart-Objekt, die MT4 darstellt
input bool   Dashboard_AutoWrap = true;      // [DASHBOARD] ueberlaufenden Teil der ATR-Zeile in einem Anschluss-Label weiterfuehren?
input bool   Dashboard_WarnTooLong = true;   // [DASHBOARD] Journal-Warnung, wenn eine Zeile an MT4s Zeichengrenze stoesst?

input string Note_DbTitle = "  ===== 39. DASHBOARD - TITEL =====  "; // ------------------------------
input bool   Show_DashboardTitle = true;                 // [TITEL] Dashboard-Titel einblenden?
input string Text_DashboardTitle = "-8EMATC-BTC-";       // [TITEL] Beschriftung
input color  Color_DashboardTitle = clrGold;             // [TITEL] Farbe
input int    Size_DashboardTitle = 13;                   // [TITEL] Schriftgroesse

input string Note_DbButtons = "  ===== 40. DASHBOARD - BUTTON-LEISTE =====  "; // ------------------------------
input int    Button_Height      = 18;   // [BUTTONS] Hoehe aller Buttons (Pixel)
input int    Button_Y_Offset    = 0;    // [BUTTONS] Y-Abstand von der Dashboard-Oberkante
input int    Button_Gap         = 3;    // [BUTTONS] horizontaler Abstand zwischen den Buttons
input int    Button_RightMargin = 6;    // [BUTTONS] Abstand des rechten Buttons zum Dashboard-Rand

input string Note_BtnPower = "  === BUTTON 1: POWER (schaltet Einstieg UND Verwaltung) ===  "; // ------------------------------
input bool   Button_Power_Show      = true;         // [BTN POWER] Button anzeigen?
input bool   Button_Power_DefaultOn = true;         // [BTN POWER] Startzustand beim allerersten Start (true = Handel an)
input int    Button_Width_Power     = 32;           // [BTN POWER] Breite
input int    Button_Font_Power      = 9;            // [BTN POWER] Schriftgroesse
input string Text_ButtonPowerOn     = "ON";         // [BTN POWER] Text wenn EIN
input string Text_ButtonPowerOff    = "OFF";        // [BTN POWER] Text wenn AUS
input color  Color_ButtonPowerOn    = clrDarkGreen; // [BTN POWER] Hintergrund wenn EIN
input color  Color_ButtonPowerOff   = clrDarkRed;   // [BTN POWER] Hintergrund wenn AUS
input color  ColorTxt_ButtonPowerOn = clrWhite;     // [BTN POWER] Textfarbe wenn EIN
input color  ColorTxt_ButtonPowerOff= clrWhite;     // [BTN POWER] Textfarbe wenn AUS

input string Note_BtnBE = "  === BUTTON 2: BREAK-EVEN ===  "; // ------------------------------
input bool   Button_BE_Show       = true;         // [BTN BE] Button anzeigen?
input bool   Button_BE_DefaultOn  = true;         // [BTN BE] Startzustand beim allerersten Start
input int    Button_Width_BE      = 30;           // [BTN BE] Breite
input int    Button_Font_BE       = 9;            // [BTN BE] Schriftgroesse
input string Text_ButtonBEOn      = "BE";         // [BTN BE] Text wenn EIN
input string Text_ButtonBEOff     = "BE";         // [BTN BE] Text wenn AUS
input color  Color_ButtonBEOn     = clrDarkGreen; // [BTN BE] Hintergrund wenn EIN
input color  Color_ButtonBEOff    = clrDarkRed;   // [BTN BE] Hintergrund wenn AUS
input color  ColorTxt_ButtonBEOn  = clrWhite;     // [BTN BE] Textfarbe wenn EIN
input color  ColorTxt_ButtonBEOff = clrSilver;    // [BTN BE] Textfarbe wenn AUS

input string Note_BtnTS = "  === BUTTON 3: TRAILING STOP ===  "; // ------------------------------
input bool   Button_TS_Show       = true;         // [BTN TS] Button anzeigen?
input bool   Button_TS_DefaultOn  = true;         // [BTN TS] Startzustand beim allerersten Start
input int    Button_Width_TS      = 30;           // [BTN TS] Breite
input int    Button_Font_TS       = 9;            // [BTN TS] Schriftgroesse
input string Text_ButtonTSOn      = "TS";         // [BTN TS] Text wenn EIN
input string Text_ButtonTSOff     = "TS";         // [BTN TS] Text wenn AUS
input color  Color_ButtonTSOn     = clrDarkGreen; // [BTN TS] Hintergrund wenn EIN
input color  Color_ButtonTSOff    = clrDarkRed;   // [BTN TS] Hintergrund wenn AUS
input color  ColorTxt_ButtonTSOn  = clrWhite;     // [BTN TS] Textfarbe wenn EIN
input color  ColorTxt_ButtonTSOff = clrSilver;    // [BTN TS] Textfarbe wenn AUS

input string Note_BtnReset = "  === BUTTON 4: RESET (Taster) ===  "; // ------------------------------
input bool   Button_Reset_Show    = true;          // [BTN RESET] Button anzeigen?
input int    Button_Width_Reset   = 28;            // [BTN RESET] Breite
input int    Button_Font_Reset    = 9;             // [BTN RESET] Schriftgroesse
input int    Button_Reset_FlashSeconds = 3;        // [BTN RESET] Sekunden, die der Button nach dem Klick leuchtet
input string Text_ButtonResetOn   = "R";           // [BTN RESET] Text direkt nach dem Klick
input string Text_ButtonResetOff  = "R";           // [BTN RESET] Text im Ruhezustand
input color  Color_ButtonResetOn  = clrOrangeRed;  // [BTN RESET] Hintergrund nach dem Klick
input color  Color_ButtonResetOff = clrDarkOrange; // [BTN RESET] Hintergrund im Ruhezustand
input color  ColorTxt_ButtonResetOn  = clrWhite;   // [BTN RESET] Textfarbe nach dem Klick
input color  ColorTxt_ButtonResetOff = clrWhite;   // [BTN RESET] Textfarbe im Ruhezustand

input string Note_BtnMin = "  === BUTTON 5: MINIMIEREN ===  "; // ------------------------------
input bool   Button_Min_Show      = true;        // [BTN MIN] Button anzeigen?
input bool   Button_Min_DefaultOn = false;       // [BTN MIN] Startzustand (true = eingeklappt)
input int    Button_Width_Minimize= 28;          // [BTN MIN] Breite
input int    Button_Font_Minimize = 9;           // [BTN MIN] Schriftgroesse
input string Text_ButtonMinOpen   = "[-]";       // [BTN MIN] Text wenn ausgeklappt
input string Text_ButtonMinClosed = "[+]";       // [BTN MIN] Text wenn eingeklappt
input color  Color_ButtonMinimize = clrDimGray;  // [BTN MIN] Hintergrund wenn ausgeklappt
input color  ColorTxt_ButtonMin   = clrWhite;    // [BTN MIN] Textfarbe wenn ausgeklappt
input color  Color_ButtonMinClosed = clrDimGray; // [BTN MIN] Hintergrund wenn eingeklappt
input color  ColorTxt_ButtonMinClosed = clrWhite;// [BTN MIN] Textfarbe wenn eingeklappt

input string Note_DbHeader = "  ===== 41. DASHBOARD - KOPFZEILE =====  "; // ------------------------------
input bool   Show_DashboardTitleSepTop = true;                            // [KOPF] Trennlinie unter dem Titel?
input string Text_DashboardTitleSepTop = "-----------------------------"; // [KOPF] Trennlinie unter dem Titel
input color  Color_DashboardTitleSepTop = clrDimGray;                     // [KOPF] Farbe der oberen Trennlinie
input int    Size_DashboardTitleSepTop = 8;                               // [KOPF] Schriftgroesse der oberen Trennlinie
input bool   Show_DashboardDateTime = true;                               // [KOPF] Datum/Zeit-Zeile einblenden?
input string Text_DashboardDateLabel = "-Date:";                          // [KOPF] Beschriftung Datum
input color  Color_DashboardDateLabel = clrWhite;                         // [KOPF] Farbe Beschriftung Datum
input color  Color_DashboardDateValue = clrWhite;                         // [KOPF] Farbe Datum-Wert
input string Text_DashboardTimeLabel = " | -Time:";                       // [KOPF] Beschriftung Zeit
input color  Color_DashboardTimeLabel = clrWhite;                         // [KOPF] Farbe Beschriftung Zeit
input color  Color_DashboardTimeValue = clrWhite;                         // [KOPF] Farbe Uhrzeit-Wert
input int    Size_DashboardDateTime = 9;                                  // [KOPF] Schriftgroesse Datum/Zeit
input bool   Show_DashboardBrokerInfo = true;                             // [KOPF] Broker/Currency-Zeile einblenden?
input string Text_DashboardBrokerLabel = "-Broker:";                      // [KOPF] Beschriftung Broker
input color  Color_DashboardBrokerLabel = clrWhite;                       // [KOPF] Farbe Beschriftung Broker
input color  Color_DashboardBrokerValue = clrWhite;                       // [KOPF] Farbe Broker-Name
input string Text_DashboardCurrencyLabel = " | -Currency:";               // [KOPF] Beschriftung Currency
input color  Color_DashboardCurrencyLabel = clrWhite;                     // [KOPF] Farbe Beschriftung Currency
input color  Color_DashboardCurrencyValue = clrWhite;                     // [KOPF] Farbe Kontowaehrung
input int    Size_DashboardBrokerInfo = 9;                                // [KOPF] Schriftgroesse Broker/Currency
input bool   Dashboard_ShowCurrencySymbol = true;                         // [KOPF] Einheit hinter der Waehrung anzeigen?
input string Dashboard_CurrencySymbol = "-$";                             // [KOPF] Waehrungs-Einheit
input bool   Show_DashboardBalanceInfo = true;                            // [KOPF] Balance/Leverage-Zeile einblenden?
input string Text_DashboardBalanceLabel = "-Balance:";                    // [KOPF] Beschriftung Balance
input color  Color_DashboardBalanceLabel = clrWhite;                      // [KOPF] Farbe Beschriftung Balance
input color  Color_DashboardBalanceValue = clrWhite;                      // [KOPF] Farbe Kontostand
input string Text_DashboardLeverageLabel = " | -Leverage:";               // [KOPF] Beschriftung Leverage
input color  Color_DashboardLeverageLabel = clrWhite;                     // [KOPF] Farbe Beschriftung Leverage
input color  Color_DashboardLeverageValue = clrWhite;                     // [KOPF] Farbe Hebel-Wert
input int    Size_DashboardBalanceInfo = 9;                               // [KOPF] Schriftgroesse Balance/Leverage
input bool   Dashboard_ShowBalanceSymbol = true;                          // [KOPF] Einheit hinter dem Kontostand anzeigen?
input string Dashboard_BalanceSymbol = "-$";                              // [KOPF] Kontostand-Einheit
input bool   Show_DashboardTitleSep = true;                               // [KOPF] Trennlinie unter dem Header?
input string Text_DashboardTitleSep = "-----------------------------";    // [KOPF] Trennlinie unter dem Header
input color  Color_DashboardTitleSep = clrDimGray;                        // [KOPF] Farbe der Header-Trennlinie
input int    Size_DashboardTitleSep = 8;                                  // [KOPF] Schriftgroesse der Header-Trennlinie

input string Note_DbTrade = "  ===== 42. DASHBOARD - HANDEL / MODUS / SUFFIX / STRICT =====  "; // ------------------------------
input bool   Show_DashboardTrade = true;              // [HANDEL] "-Handel: On/Off" anzeigen?
input string Text_DashboardTradeLabel = "-Handel:";   // [HANDEL] Beschriftung vor dem Zustand
input color  Color_DashboardTradeLabel = clrWhite;    // [HANDEL] Farbe der Beschriftung
input int    Size_DashboardTradeLabel = 9;            // [HANDEL] Schriftgroesse der Beschriftung
input string Text_DashboardTradeOn  = "On";           // [HANDEL] Text wenn der Power-Button EIN ist
input string Text_DashboardTradeOff = "Off";          // [HANDEL] Text wenn der Power-Button AUS ist
input color  Color_DashboardTradeOn  = clrLime;       // [HANDEL] Farbe wenn EIN
input color  Color_DashboardTradeOff = clrRed;        // [HANDEL] Farbe wenn AUS
input int    Size_DashboardTradeValue = 9;            // [HANDEL] Schriftgroesse des Zustands
input bool   Show_DashboardMode = true;                              // [MODUS] Modus-Anzeige einblenden?
input string Text_DashboardModeFull = " | -Modus: Ganzes Konto";     // [MODUS] Text wenn auch fremde Positionen verwaltet werden
input string Text_DashboardModeList = " | -Modus: Nur eigene Trades";// [MODUS] Text wenn nur die eigene Magic verwaltet wird
input color  Color_DashboardMode = clrWhite;                         // [MODUS] Textfarbe
input int    Size_DashboardMode = 9;                                 // [MODUS] Schriftgroesse
input bool   Show_DashboardSuffix = true;                            // [SUFFIX] Suffix-Zeile einblenden?
input string Text_DashboardSuffixLabel = "-Suffix:";                 // [SUFFIX] Beschriftung
input color  Color_DashboardSuffixLabel = clrWhite;                  // [SUFFIX] Farbe der Beschriftung
input int    Size_DashboardSuffixLabel = 9;                          // [SUFFIX] Schriftgroesse der Beschriftung
input string Text_DashboardSuffixOff = "Off";                        // [SUFFIX] Text wenn das Symbol keinen Broker-Zusatz hat
input color  Color_DashboardSuffixOn = clrLime;                      // [SUFFIX] Farbe wenn ein Zusatz erkannt wurde
input color  Color_DashboardSuffixOff = clrRed;                      // [SUFFIX] Farbe wenn kein Zusatz da ist
input int    Size_DashboardSuffixValue = 9;                          // [SUFFIX] Schriftgroesse des Werts
input bool   Show_DashboardStrict = true;                            // [STRICT] Strict-Mode-Anzeige einblenden?
input string Text_DashboardStrictLabel = " | -Strict Mode:";         // [STRICT] Beschriftung
input color  Color_DashboardStrictLabel = clrWhite;                  // [STRICT] Farbe der Beschriftung
input int    Size_DashboardStrictLabel = 9;                          // [STRICT] Schriftgroesse der Beschriftung
input string Text_DashboardStrictOn  = "On";                         // [STRICT] Text wenn aktiv
input string Text_DashboardStrictOff = "Off";                        // [STRICT] Text wenn inaktiv
input color  Color_DashboardStrictOn  = clrLime;                     // [STRICT] Farbe wenn aktiv
input color  Color_DashboardStrictOff = clrRed;                      // [STRICT] Farbe wenn inaktiv
input int    Size_DashboardStrictValue = 9;                          // [STRICT] Schriftgroesse des Werts
input bool   Show_DashboardSep1 = true;                                   // [TRENNER] Trennlinie vor dem Slot-Block?
input string Text_DashboardSep1 = "-----------------------------";        // [TRENNER] Trennlinie vor dem Slot-Block
input color  Color_DashboardSep1 = clrDimGray;                            // [TRENNER] Farbe dieser Trennlinie
input int    Size_DashboardSep1 = 8;                                      // [TRENNER] Schriftgroesse dieser Trennlinie

input string Note_DbSlot = "  ===== 43. DASHBOARD - SLOT-ZEILE (SYMBOL / SL / TP) =====  "; // ------------------------------
input bool   Show_DashboardSlot = true;               // [SLOT] Slot-Zeile einblenden?
input string Text_SlotPrefix    = "-";                // [SLOT] Zeichen vor der Slot-Nummer
input string Text_AssetPrefix   = "-";                // [SLOT] Zeichen vor dem Symbolnamen
input string Text_SlotSeparator = " | SL-";           // [SLOT] Trennzeichen vor dem SL-Wert
input string Text_SlotTPSeparator = " | TP-";         // [SLOT] Trennzeichen vor dem TP-Wert
input string Text_SlotON        = "ON";               // [SLOT] Text wenn der EA handelt
input string Text_SlotOFF       = "OFF";              // [SLOT] Text wenn der EA pausiert
input int    Size_DashboardSlots = 9;                 // [SLOT] Schriftgroesse der Slot-Zeile

input string Note_DbBETS = "  ===== 44. DASHBOARD - BE/TS ANZEIGE =====  "; // ------------------------------
input bool   Show_DashboardBETS = true;                  // [BE/TS] BE/TS-Zeile einblenden?
input int    Size_DashboardBE = 8;                       // [BE-ANZEIGE] Schriftgroesse
input string Text_DashboardBELabel = "-BE:";             // [BE-ANZEIGE] Beschriftung am Zeilenanfang
input string Text_DashboardBE_Prefix1 = "-";             // [BE-ANZEIGE] Zeichen direkt vor der oeffnenden Klammer
input string Text_DashboardBE_BracketOpen = "(";         // [BE-ANZEIGE] Oeffnende Klammer
input string Text_DashboardBE_Prefix2 = "-";             // [BE-ANZEIGE] Zeichen vor dem ersten Wert
input string Text_DashboardBE_Suffix1 = "-";             // [BE-ANZEIGE] Zeichen nach dem ersten Wert
input string Text_DashboardBE_Separator = "/";           // [BE-ANZEIGE] Trennzeichen zwischen den Werten
input string Text_DashboardBE_Prefix3 = "-";             // [BE-ANZEIGE] Zeichen vor dem zweiten Wert
input string Text_DashboardBE_Suffix2 = "-";             // [BE-ANZEIGE] Zeichen nach dem zweiten Wert
input string Text_DashboardBE_BracketClose = ")";        // [BE-ANZEIGE] Schliessende Klammer
input string Text_DashboardBE_Suffix3 = "-";             // [BE-ANZEIGE] Zeichen nach der schliessenden Klammer
input color  Color_DashboardBE_Active = clrYellowGreen;  // [BE-ANZEIGE] Farbe wenn aktiv
input color  Color_DashboardBE_Inactive = clrGray;       // [BE-ANZEIGE] Farbe wenn aus
input string Text_DashboardBE_ButtonOff = " -AUS-";      // [BE-ANZEIGE] Marker wenn der BE-Button aus ist
input int    Size_DashboardTS = 8;                       // [TS-ANZEIGE] Schriftgroesse
input string Text_DashboardTSLabel = " | -TS:";          // [TS-ANZEIGE] Beschriftung am Zeilenanfang
input string Text_DashboardTS_Prefix1 = "-";             // [TS-ANZEIGE] Zeichen direkt vor der oeffnenden Klammer
input string Text_DashboardTS_BracketOpen = "(";         // [TS-ANZEIGE] Oeffnende Klammer
input string Text_DashboardTS_Prefix2 = "-";             // [TS-ANZEIGE] Zeichen vor dem ersten Wert
input string Text_DashboardTS_Sep1 = "/";                // [TS-ANZEIGE] Trennzeichen zwischen den Werten
input string Text_DashboardTS_Suffix3 = "-";             // [TS-ANZEIGE] Zeichen nach dem zweiten Wert
input string Text_DashboardTS_BracketClose = ")";        // [TS-ANZEIGE] Schliessende Klammer
input string Text_DashboardTS_Suffix4 = "-";             // [TS-ANZEIGE] Zeichen nach der schliessenden Klammer
input color  Color_DashboardTS_Active = clrYellowGreen;  // [TS-ANZEIGE] Farbe wenn aktiv
input color  Color_DashboardTS_Inactive = clrGray;       // [TS-ANZEIGE] Farbe wenn aus
input string Text_DashboardTS_ButtonOff = " -AUS-";      // [TS-ANZEIGE] Marker wenn der TS-Button aus ist

input string Note_DbPrice = "  ===== 45. DASHBOARD - PRICE, RANGE, SPREAD =====  "; // ------------------------------
input bool   Dashboard_PriceInPips = false;              // [PRICE] Preis-Zeile: true = in Pips | false = in Kurswaehrung
input bool   Dashboard_DChangeInPips = false;            // [PRICE] Tagesveraenderung: true = in Pips | false = in Kurswaehrung
input bool   Dashboard_YDRangeInPips = true;             // [RANGE] Gestern-Range: true = in Pips | false = in Kurswaehrung
input bool   Dashboard_DRangeInPips = true;              // [RANGE] Heute-Range: true = in Pips | false = in Kurswaehrung
input bool   Dashboard_ShowRangeUnit = true;             // [RANGE] Einheit hinter den Range-Werten anzeigen?
input string Text_DashboardRangePipsUnit = "";           // [RANGE] eigene Range-Einheit in Pips (leer = wie die Preis-Zeile)
input string Text_DashboardRangeMoneyUnit = "";          // [RANGE] eigene Range-Einheit in Kurswaehrung (leer = wie die Preis-Zeile)
input bool   Dashboard_ShowPriceUnit = true;             // [PRICE] Einheit hinter dem Preis anzeigen?
input bool   Dashboard_ShowDailyChangeUnit = true;       // [PRICE] Einheit hinter der Tagesveraenderung anzeigen?
input string Text_DashboardPriceMoneyUnit = "-$ ";       // [PRICE] Einheit in Kurswaehrung
input string Text_DashboardPricePipsUnit = "-P ";        // [PRICE] Einheit in Pips
input bool   Show_DashboardPrice = true;                 // [PRICE] Preis-Zeile einblenden?
input string Text_DashboardPriceLabel = "-Price-";       // [PRICE] Beschriftung vor dem Symbolnamen
input string Text_DashboardDailyChangeLabel = " | -D.-Change:"; // [PRICE] Beschriftung der Tagesveraenderung
input color  Color_DashboardPrice = clrWhite;            // [PRICE] Farbe der Preis-Zeile
input int    Size_DashboardPrice = 8;                    // [PRICE] Schriftgroesse der Preis-Zeile
input bool   Show_DashboardRange = true;                 // [RANGE] Range-Zeile einblenden?
input string Text_DashboardYDRangeLabel = "-YD.-Range:"; // [RANGE] Beschriftung Gestern-Range
input string Text_DashboardDRangeLabel = " | -D.-Range:";// [RANGE] Beschriftung Heute-Range
input color  Color_DashboardRange = clrWhite;            // [RANGE] Farbe der Range-Zeile
input int    Size_DashboardRange = 8;                    // [RANGE] Schriftgroesse der Range-Zeile
input bool   Show_DashboardSpread = true;                // [SPREAD] Spread-Zeile anzeigen?
input string Text_DashboardSpreadLabel = "-Sp.:";        // [SPREAD] Beschriftung fuer den aktuellen Spread
input string Text_DashboardSpreadMinLabel = " | -min.:"; // [SPREAD] Beschriftung fuer den kleinsten Spread des Tages
input string Text_DashboardSpreadMaxLabel = " | -max.:"; // [SPREAD] Beschriftung fuer den groessten Spread des Tages
input string Text_DashboardSpreadAvgLabel = " | -0-Sp.:";// [SPREAD] Beschriftung fuer den Durchschnitts-Spread
input bool   Show_DashboardSpreadUnit = false;           // [SPREAD] Einheit hinter jedem Spread-Wert anzeigen?
input string Text_DashboardSpreadUnit = "-P";            // [SPREAD] Einheit hinter den Spread-Werten
input color  Color_DashboardSpread = clrWhite;           // [SPREAD] Textfarbe der Spread-Zeile
input color  Color_DashboardSpreadHigh = clrOrangeRed;   // [SPREAD] Textfarbe wenn der Spread ueber InpMaxSpreadPips liegt
input int    Size_DashboardSpread = 8;                   // [SPREAD] Schriftgroesse der Spread-Zeile

input string Note_DbATR = "  ===== 46. DASHBOARD - ATR-ZEILE MIT [SET] =====  "; // ------------------------------
input bool   Show_DashboardATR = true;                   // [ATR-ANZEIGE] ATR-Zeile einblenden?
input string Text_DashboardATRLabel = "-ATR";            // [ATR-ANZEIGE] Beschriftung am Zeilenanfang
input bool   ATR_Show_Value1   = true;                   // [ATR-ANZEIGE] ersten Wert anzeigen?
input bool   ATR_Value1_InPips = true;                   // [ATR-ANZEIGE] erster Wert in Pips (false = in Kurswaehrung)
input bool   ATR_Show_Unit1    = true;                   // [ATR-ANZEIGE] Einheit hinter dem ersten Wert?
input string ATR_Unit1_Pips    = "-P";                   // [ATR-ANZEIGE] Einheit des ersten Werts in Pips
input string ATR_Unit1_Money   = "-$";                   // [ATR-ANZEIGE] Einheit des ersten Werts in Kurswaehrung
input int    ATR_Decimals1     = 0;                      // [ATR-ANZEIGE] Nachkommastellen des ersten Werts
input string Text_DashboardATRSep = " -=- ";             // [ATR-ANZEIGE] Trennzeichen zwischen erstem und zweitem Wert
input bool   ATR_Show_Value2   = true;                   // [ATR-ANZEIGE] zweiten Wert anzeigen?
input bool   ATR_Value2_InPips = false;                  // [ATR-ANZEIGE] zweiter Wert in Pips (false = in Kurswaehrung)
input bool   ATR_Show_Unit2    = true;                   // [ATR-ANZEIGE] Einheit hinter dem zweiten Wert?
input string ATR_Unit2_Pips    = "-P ";                  // [ATR-ANZEIGE] Einheit des zweiten Werts in Pips
input string ATR_Unit2_Money   = "-$ ";                  // [ATR-ANZEIGE] Einheit des zweiten Werts in Kurswaehrung
input int    ATR_Decimals2     = 2;                      // [ATR-ANZEIGE] Nachkommastellen des zweiten Werts
input string Text_DashboardATRSLLabel = " | -SL:";       // [ATR-ANZEIGE] Beschriftung vor dem empfohlenen Stop-Loss
input bool   ATR_Show_Value3   = true;                   // [ATR-ANZEIGE] dritten Wert (empfohlener SL) anzeigen?
input bool   ATR_Value3_InPips = true;                   // [ATR-ANZEIGE] dritter Wert in Pips (false = in Kurswaehrung)
input bool   ATR_Show_Unit3    = true;                   // [ATR-ANZEIGE] Einheit hinter dem dritten Wert?
input string ATR_Unit3_Pips    = "-P ";                  // [ATR-ANZEIGE] Einheit des dritten Werts in Pips
input string ATR_Unit3_Money   = "-$ ";                  // [ATR-ANZEIGE] Einheit des dritten Werts in Kurswaehrung
input int    ATR_Decimals3     = 0;                      // [ATR-ANZEIGE] Nachkommastellen des dritten Werts
input bool   ATR_SLValue_FollowMode = true;              // [ATR-ANZEIGE] SL-Wert dem aktiven ATR-SL-Modus folgen lassen?
input bool   Show_DashboardATRSLMode = true;             // [ATR-ANZEIGE] ATR-SL-Modus hinter der ATR-Zeile anzeigen?
input string Text_DashboardATRSLMode = " | -M:";         // [ATR-ANZEIGE] Beschriftung vor dem Modus
input string Text_ATRSLMode_Off   = "OFF";               // [ATR-ANZEIGE] Anzeige bei Modus 0
input string Text_ATRSLMode_Open  = "-1.-E-FIX-";        // [ATR-ANZEIGE] Anzeige bei Modus 1
input string Text_ATRSLMode_Live  = "-2.-E-LIVE-";       // [ATR-ANZEIGE] Anzeige bei Modus 2
input string Text_ATRSLMode_Price = "-3.-P-TRAIL-";      // [ATR-ANZEIGE] Anzeige bei Modus 3
input color  Color_DashboardATR = clrDeepSkyBlue;        // [ATR-ANZEIGE] Farbe der ATR-Zeile
input color  Color_DashboardATRSLOn = clrLime;           // [ATR-ANZEIGE] Farbe wenn ein ATR-SL-Modus aktiv ist
input int    Size_DashboardATR = 8;                      // [ATR-ANZEIGE] Schriftgroesse
input bool   ATR_AllowSLApply = true;                    // [ATR-ANZEIGE] [SET]-Button erlauben: uebernimmt den ATR-Wert als festen SL
input string Text_DashboardATRApply = "[SET]";           // [ATR-ANZEIGE] Beschriftung des Buttons
input color  Color_DashboardATRApply = clrGold;          // [ATR-ANZEIGE] Farbe des Buttons
input color  Color_DashboardATRApplyOn = clrLime;        // [ATR-ANZEIGE] Farbe des Buttons wenn uebernommen
input bool   ATRSL_Mode_OwnLabel = true;                 // [ATR-ANZEIGE] Modus-Kuerzel in eigenem Label? (umgeht MT4s Zeichengrenze)
input ENUM_ATRSL_MODEPOS ATRSL_Mode_Anchor = MODEPOS_AFTER_TEXT; // [ATR-ANZEIGE] Woran das Modus-Kuerzel haengt
input int    ATRSL_Mode_Width    = 62;                   // [ATR-ANZEIGE] Breite des Modus-Labels in Pixeln
input int    ATRSL_Mode_X_Offset = 0;                    // [ATR-ANZEIGE] Modus-Label horizontal verschieben
input int    ATRSL_Mode_Y_Offset = 0;                    // [ATR-ANZEIGE] Modus-Label vertikal verschieben

input string Note_DbStats = "  ===== 47. DASHBOARD - TRADE-STATS, WINRATE, DRAWDOWN =====  "; // ------------------------------
input bool   Show_DashboardTradeStats = true;                     // [STATS] Trade-Statistik-Zeile einblenden?
input string Text_DashboardTradeStatsLabel = "-Trades:";          // [STATS] Beschriftung Trades
input string Text_DashboardLossesLabel = " | -L:";                // [STATS] Beschriftung Verlierer
input string Text_DashboardWinsLabel = " | -W:";                  // [STATS] Beschriftung Gewinner
input string Text_DashboardTradeStatsProfitLabel = " | -Profit:"; // [STATS] Beschriftung Profit
input string Text_DashboardCurrency = "-$ ";                      // [STATS] Waehrungszeichen hinter Geldwerten
input color  Color_DashboardTradeStats = clrWhite;                // [STATS] Farbe der Statistik-Zeile
input int    Size_DashboardTradeStats = 8;                        // [STATS] Schriftgroesse
input color  TradeStatsProfitColorPlus = clrLime;                 // [STATS] Farbe des Profits wenn positiv
input color  TradeStatsProfitColorMinus = clrRed;                 // [STATS] Farbe des Profits wenn negativ
input bool   Show_DashboardWinrate = true;                        // [WINRATE] Winrate-Zeile einblenden?
input string Text_DashboardWinrateLabel = "-Winrate:";            // [WINRATE] Beschriftung
input string Text_DashboardWinrateSymbol = "-%";                  // [WINRATE] Prozentzeichen
input color  Color_DashboardWinrate = clrGreenYellow;             // [WINRATE] Farbe
input int    Size_DashboardWinrate = 8;                           // [WINRATE] Schriftgroesse
input string Text_DashboardBERRLabel = " | -BE-RR:";              // [BE-RR] Beschriftung des Break-Even-RR
input color  Color_DashboardBERR = clrOrange;                     // [BE-RR] Farbe
input int    Size_DashboardBERR = 8;                              // [BE-RR] Schriftgroesse
input string Text_DashboardORRLabel = " | -O.-RR:";               // [O-RR] Beschriftung des Optimal-RR
input color  Color_DashboardORR = clrGold;                        // [O-RR] Farbe
input int    Size_DashboardORR = 8;                               // [O-RR] Schriftgroesse
input double ORR_Multiplier = 2.34;                               // [O-RR] Multiplikator fuer den Optimal-RR-Wert
input bool   Show_DashboardDrawdown = true;                       // [DRAWDOWN] Drawdown-Zeile einblenden?
input string Text_DashboardMinDDLabel = "-DD-Min.:";              // [DRAWDOWN] Beschriftung kleinster Drawdown
input string Text_DashboardMaxDDLabel = " | -DD-Max.:";           // [DRAWDOWN] Beschriftung groesster Drawdown
input string Text_DashboardAvgDDLabel = " | -0-DD.:";             // [DRAWDOWN] Beschriftung durchschnittlicher Drawdown
input string Text_DashboardDDPipsUnit = "-P ";                    // [DRAWDOWN] Einheit in Pips
input string Text_DashboardDDMoneyUnit = "-$ ";                   // [DRAWDOWN] Einheit in Kontowaehrung
input color  Color_DashboardDrawdown = clrViolet;                 // [DRAWDOWN] Farbe
input int    Size_DashboardDrawdown = 8;                          // [DRAWDOWN] Schriftgroesse
input int    Drawdown_Timeframe = 15;                             // [DRAWDOWN] Timeframe der Drawdown-Berechnung (Minuten)
input int    Drawdown_CalcInterval = 5;                           // [DRAWDOWN] wie oft neu gerechnet wird (Sekunden)
input bool   Drawdown_ShowInPips = true;                          // [DRAWDOWN] true = in Pips | false = in Kontowaehrung
input bool   Dashboard_ShowDrawdownUnit = true;                   // [DRAWDOWN] Einheit hinter den Werten anzeigen?

input string Note_DbFloating = "  ===== 48. DASHBOARD - FLOATING, EST.LOSS, EST.PROFIT =====  "; // ------------------------------
input bool   Show_DashboardFloating = true;                    // [FLOATING] Floating-Zeile einblenden?
input string Text_DashboardFloatingLabel = "-Floating:";       // [FLOATING] Beschriftung
input color  Color_DashboardFloatingLabel = clrWhite;          // [FLOATING] Farbe der Beschriftung
input int    Size_DashboardFloatingLabel = 8;                  // [FLOATING] Schriftgroesse der Beschriftung
input bool   Dashboard_FloatingInPips = false;                 // [FLOATING] true = in Pips | false = in Kontowaehrung
input bool   Dashboard_ShowFloatingUnit = true;                // [FLOATING] Einheit anzeigen?
input string Text_DashboardFloatingPipsUnit = "-P ";           // [FLOATING] Einheit in Pips
input string Text_DashboardFloatingMoneyUnit = "-$ ";          // [FLOATING] Einheit in Kontowaehrung
input int    Size_DashboardFloatingValue = 8;                  // [FLOATING] Schriftgroesse des Werts
input color  FloatingColorPlus = clrLime;                      // [FLOATING] Farbe wenn positiv
input color  FloatingColorMinus = clrRed;                      // [FLOATING] Farbe wenn negativ
input bool   Show_DashboardBuySellFloating = true;             // [BUY/SELL] Buy/Sell-Aufteilung einblenden?
input string Text_DashboardBuyLabel = " | -B:";                // [BUY/SELL] Beschriftung Buy
input string Text_DashboardSellLabel = " | -S:";               // [BUY/SELL] Beschriftung Sell
input color  Color_DashboardBuySellLabel = clrWhite;           // [BUY/SELL] Farbe der Beschriftungen
input int    Size_DashboardBuySellFloating = 8;                // [BUY/SELL] Schriftgroesse
input bool   Dashboard_BuySellInPips = false;                  // [BUY/SELL] true = in Pips | false = in Kontowaehrung
input bool   Dashboard_ShowBuySellUnit = true;                 // [BUY/SELL] Einheit anzeigen?
input string Text_DashboardBuySellPipsUnit = "-P ";            // [BUY/SELL] Einheit in Pips
input string Text_DashboardBuySellMoneyUnit = "-$ ";           // [BUY/SELL] Einheit in Kontowaehrung
input color  BuySellColorPlus = clrLime;                       // [BUY/SELL] Farbe wenn positiv
input color  BuySellColorMinus = clrRed;                       // [BUY/SELL] Farbe wenn negativ
input bool   Show_DashboardEstLoss = true;                     // [EST.LOSS] Est.Loss-Zeile einblenden?
input bool   Show_DashboardEstLossPct = true;                  // [EST.LOSS] Prozentwert einblenden?
input string Text_DashboardEstLossLabel = "-Est.Loss:";        // [EST.LOSS] Beschriftung
input color  Color_DashboardEstLossLabel = clrWhite;           // [EST.LOSS] Farbe der Beschriftung
input int    Size_DashboardEstLossLabel = 8;                   // [EST.LOSS] Schriftgroesse der Beschriftung
input bool   Dashboard_EstLossInPips = false;                  // [EST.LOSS] true = in Pips | false = in Kontowaehrung
input bool   Dashboard_ShowEstLossUnit = true;                 // [EST.LOSS] Einheit anzeigen?
input string Text_DashboardEstLossMoneyUnit = "-$ ";           // [EST.LOSS] Einheit in Kontowaehrung
input string Text_DashboardEstLossPipsUnit = "-P ";            // [EST.LOSS] Einheit in Pips
input int    Size_DashboardEstLossValue = 8;                   // [EST.LOSS] Schriftgroesse des Werts
input color  EstLossColorPlus = clrLime;                       // [EST.LOSS] Farbe wenn positiv
input color  EstLossColorMinus = clrRed;                       // [EST.LOSS] Farbe wenn negativ
input string Text_DashboardEstLossPctLabel = " -=-";           // [EST.LOSS] Trennzeichen vor dem Prozentwert
input color  Color_DashboardEstLossPctLabel = clrWhite;        // [EST.LOSS] Farbe des Trennzeichens
input int    Size_DashboardEstLossPctLabel = 8;                // [EST.LOSS] Schriftgroesse des Trennzeichens
input int    Size_DashboardEstLossPctValue = 8;                // [EST.LOSS] Schriftgroesse des Prozentwerts
input string Text_DashboardEstLossPctSymbol = "-%";            // [EST.LOSS] Prozentzeichen
input bool   Show_DashboardEstProfit = true;                   // [EST.PROFIT] Est.Profit-Zeile einblenden?
input bool   Show_DashboardEstProfitPct = true;                // [EST.PROFIT] Prozentwert einblenden?
input string Text_DashboardEstProfitLabel = "-Est.Profit:";    // [EST.PROFIT] Beschriftung
input color  Color_DashboardEstProfitLabel = clrWhite;         // [EST.PROFIT] Farbe der Beschriftung
input int    Size_DashboardEstProfitLabel = 8;                 // [EST.PROFIT] Schriftgroesse der Beschriftung
input bool   Dashboard_EstProfitInPips = false;                // [EST.PROFIT] true = in Pips | false = in Kontowaehrung
input bool   Dashboard_ShowEstProfitUnit = true;               // [EST.PROFIT] Einheit anzeigen?
input string Text_DashboardEstProfitMoneyUnit = "-$ ";         // [EST.PROFIT] Einheit in Kontowaehrung
input string Text_DashboardEstProfitPipsUnit = "-P ";          // [EST.PROFIT] Einheit in Pips
input int    Size_DashboardEstProfitValue = 8;                 // [EST.PROFIT] Schriftgroesse des Werts
input color  EstProfitColorPlus = clrLime;                     // [EST.PROFIT] Farbe wenn positiv
input color  EstProfitColorMinus = clrRed;                     // [EST.PROFIT] Farbe wenn negativ
input string Text_DashboardEstProfitPctLabel = " -=-";         // [EST.PROFIT] Trennzeichen vor dem Prozentwert
input color  Color_DashboardEstProfitPctLabel = clrWhite;      // [EST.PROFIT] Farbe des Trennzeichens
input int    Size_DashboardEstProfitPctLabel = 8;              // [EST.PROFIT] Schriftgroesse des Trennzeichens
input int    Size_DashboardEstProfitPctValue = 8;              // [EST.PROFIT] Schriftgroesse des Prozentwerts
input string Text_DashboardEstProfitPctSymbol = "-%";          // [EST.PROFIT] Prozentzeichen

//+------------------------------------------------------------------+
//| Ab hier: der 8-EMA-Block. Alles, was der Manager nicht kennt.     |
//| Spread, ATR, BE/TS, Floating und Trade-Stats stehen bewusst NUR   |
//| oben im Manager-Block - hier kommt nichts davon ein zweites Mal.  |
//+------------------------------------------------------------------+

input string Note_DbMG = "  ===== 49. DASHBOARD - MARTINGALE-ANZEIGE =====  "; // ------------------------------
input bool   Show_DashboardMG = false;                  // [MG-ANZEIGE] Martingale-Zeile einblenden?
input string Text_DashboardMGLabel = "-MG:";            // [MG-ANZEIGE] Beschriftung am Zeilenanfang
input string Text_DashboardMGStageSep = "-Stufe-";      // [MG-ANZEIGE] Trenner vor der Stufennummer
input string Text_DashboardMGLotSep = " | -Lot:";       // [MG-ANZEIGE] Trenner vor der Lotgroesse
input string Text_DashboardMGOff = " inaktiv";          // [MG-ANZEIGE] Text wenn das Tracking aus ist
input color  Color_DashboardMG_Active = clrOrange;      // [MG-ANZEIGE] Farbe wenn aktiv
input color  Color_DashboardMG_Inactive = clrGray;      // [MG-ANZEIGE] Farbe wenn inaktiv
input int    Size_DashboardMG = 8;                      // [MG-ANZEIGE] Schriftgroesse
input int    Dashboard_MG_Decimals = 2;                 // [MG-ANZEIGE] Nachkommastellen der Lotgroesse

input string Note_Db8Ema = "  ===== 50. DASHBOARD - 8EMA-BLOCK =====  "; // ------------------------------
input bool   Show_DashboardSep2 = true;                                 // [8EMA] Trennlinie vor dem 8EMA-Block?
input string Text_DashboardSep2 = "-----------------------------";      // [8EMA] Trennlinie vor dem 8EMA-Block
input color  Color_DashboardSep2 = clrDimGray;                          // [8EMA] Farbe dieser Trennlinie
input int    Size_DashboardSep2 = 8;                                    // [8EMA] Schriftgroesse dieser Trennlinie
input bool   Show_DbEntryMode = true;                 // [8EMA] Entry-Modus-Zeile einblenden?
input string Text_DbEntryModeLabel = "-Entry:";       // [8EMA] Beschriftung Entry-Modus
input string Text_DbColorModeLabel = " | -Farbe:";    // [8EMA] Beschriftung Farbmodus
input color  Color_DbEntryMode = clrLightSkyBlue;     // [8EMA] Farbe der Entry-Modus-Zeile
input int    Size_DbEntryMode = 8;                    // [8EMA] Schriftgroesse der Entry-Modus-Zeile
input bool   Show_DbTrend = true;                     // [8EMA] Trend-Zeile einblenden?
input string Text_DbTrendLabel     = "-Trend:";       // [8EMA] Beschriftung Trend
input string Text_DbStructureLabel = " | -Struktur:"; // [8EMA] Beschriftung Marktstruktur
input string Text_DbTrendBull = "BULLISCH";           // [8EMA] Text bei bullischem Trend
input string Text_DbTrendBear = "BAERISCH";           // [8EMA] Text bei baerischem Trend
input string Text_DbTrendFlat = "neutral";            // [8EMA] Text bei unklarem Trend
input color  Color_DbTrendBull = clrLime;             // [8EMA] Farbe bei bullischem Trend
input color  Color_DbTrendBear = clrRed;              // [8EMA] Farbe bei baerischem Trend
input color  Color_DbTrendFlat = clrGray;             // [8EMA] Farbe bei unklarem Trend
input int    Size_DbTrend = 8;                        // [8EMA] Schriftgroesse der Trend-Zeile
input bool   Show_DbEma = true;                       // [8EMA] EMA8-Zeile einblenden?
input string Text_DbEmaLabel  = "-EMA8:";             // [8EMA] Beschriftung EMA8
input string Text_DbEmaDistLabel = " | -Abstand:";    // [8EMA] Beschriftung Abstand zur EMA8
input string Text_DbEmaDistUnit  = "-P";              // [8EMA] Einheit hinter dem Abstand
input color  Color_DbEma = clrGold;                   // [8EMA] Farbe der EMA8-Zeile
input int    Size_DbEma = 8;                          // [8EMA] Schriftgroesse der EMA8-Zeile
input bool   Show_DbTrades = true;                    // [8EMA] Zeile "offene Trades / Risiko" einblenden?
input string Text_DbTradesLabel = "-Offene Trades:";  // [8EMA] Beschriftung offene Trades
input string Text_DbRiskLabel   = " | -Risiko:";      // [8EMA] Beschriftung Risiko
input color  Color_DbTrades = clrWhite;               // [8EMA] Farbe der Trades-Zeile
input int    Size_DbTrades = 8;                       // [8EMA] Schriftgroesse der Trades-Zeile
input bool   Show_DbEquity = true;                    // [8EMA] Equity-Zeile einblenden?
input string Text_DbEquityLabel = "-Equity:";         // [8EMA] Beschriftung Equity
input string Text_DbFreeMarginLabel = " | -Frei:";    // [8EMA] Beschriftung freie Margin
input color  Color_DbEquity = clrWhite;               // [8EMA] Farbe der Equity-Zeile
input int    Size_DbEquity = 8;                       // [8EMA] Schriftgroesse der Equity-Zeile
input bool   Show_DbStatus = true;                    // [8EMA] Status-Zeile (Ablehnungsgrund) einblenden?
input string Text_DbStatusLabel = "-Status:";         // [8EMA] Beschriftung Status
input string Text_DbStatusReady = "bereit";           // [8EMA] Text wenn nichts blockiert
input color  Color_DbStatusOk    = clrLime;           // [8EMA] Farbe wenn bereit
input color  Color_DbStatusBlock = clrOrange;         // [8EMA] Farbe wenn etwas blockiert
input int    Size_DbStatus = 8;                       // [8EMA] Schriftgroesse der Status-Zeile

input bool   Show_DbHtf = true;                        // [8EMA] HTF-Trendfilter-Zeile einblenden?
input string Text_DbHtfLabel  = "-HTF:";              // [8EMA] Beschriftung der HTF-Zeile
input string Text_DbHtfOff    = "aus";                // [8EMA] Text wenn der HTF-Filter aus ist
input string Text_DbHtfNoData = "keine Daten";        // [8EMA] Text wenn dem MA die Kerzen fehlen
input int    Size_DbHtf = 8;                          // [8EMA] Schriftgroesse der HTF-Zeile
input bool   Show_DbDirDiag = true;                   // [8EMA] Zeilen "Long / Short" mit dem Blockiergrund einblenden?
input string Text_DbDirLongLabel  = "-Long: ";        // [8EMA] Beschriftung der Long-Zeile
input string Text_DbDirShortLabel = "-Short:";        // [8EMA] Beschriftung der Short-Zeile
input string Text_DbDirFree = "frei";                 // [8EMA] Text wenn die Richtung frei ist
input color  Color_DbDirFree  = clrLime;              // [8EMA] Farbe wenn die Richtung frei ist
input color  Color_DbDirBlock = clrOrange;            // [8EMA] Farbe wenn die Richtung blockiert ist
input int    Size_DbDirDiag = 8;                      // [8EMA] Schriftgroesse der Richtungs-Zeilen
input bool   Show_DbDirCount = true;                  // [8EMA] Zaehlzeile (freie Kerzen und Trades je Richtung)?
input string Text_DbDirCountLabel = "-Frei:";         // [8EMA] Beschriftung der Zaehlzeile (Kerzen seit Start)
input string Text_DbDirTradeLabel = " | -Trades:";    // [8EMA] Beschriftung der Trade-Zaehler
input color  Color_DbDirCount = clrSilver;            // [8EMA] Farbe der Zaehlzeile
input int    Size_DbDirCount = 8;                     // [8EMA] Schriftgroesse der Zaehlzeile

//+------------------------------------------------------------------+
//| FILTER-UEBERSICHT                                                 |
//|                                                                   |
//| Eine Zeile je Richtungsfilter: welche Gruppe ihn einstellt, ob er  |
//| ueberhaupt an ist, und welche Richtung er im Moment durchlaesst.   |
//| "beide" heisst, dass dieser Filter gerade nichts blockiert -       |
//| "keiner", dass er beide Seiten zuhaelt.                            |
//|                                                                   |
//| Die Spalten werden mit Leerzeichen gesetzt. In der proportionalen  |
//| Schrift stehen sie damit nahe beieinander, aber nicht pixelgenau.  |
//+------------------------------------------------------------------+
input string Note_DbFilters = "  ===== 51. DASHBOARD - FILTER-UEBERSICHT =====  "; // ------------------------------
input bool   Show_DbFilterList = true;                // [FILTER] Filter-Uebersicht einblenden?
input bool   Show_DashboardSepF = true;               // [FILTER] Trennlinie vor der Uebersicht?
input string Text_DashboardSepF = "-----------------------------"; // [FILTER] Trennlinie vor der Uebersicht
input color  Color_DashboardSepF = clrDimGray;        // [FILTER] Farbe dieser Trennlinie
input int    Size_DashboardSepF = 8;                  // [FILTER] Schriftgroesse dieser Trennlinie
input bool   Show_DbFilterHead = true;                // [FILTER] Kopfzeile der Uebersicht einblenden?
input string Text_DbFilterHeadName  = "Filter";       // [FILTER] Kopfzeile: Spalte Name
input string Text_DbFilterHeadGrp   = "Gr.";          // [FILTER] Kopfzeile: Spalte Gruppe
input string Text_DbFilterHeadState = "Status";       // [FILTER] Kopfzeile: Spalte Status
input string Text_DbFilterHeadDir   = "Richtung";     // [FILTER] Kopfzeile: Spalte Richtung
input color  Color_DbFilterHead = clrSilver;          // [FILTER] Farbe der Kopfzeile
input string Text_DbFilter1 = "1-TF-Alignment";       // [FILTER] Name von Filter 1 (Timeframe-Alignment)
input string Text_DbFilter2 = "2-Signal-TF";          // [FILTER] Name von Filter 2 (Signal-TF muss mitlaufen)
input string Text_DbFilter3 = "3-Marktstruktur";      // [FILTER] Name von Filter 3 (HH/HL auf dem Signal-TF)
input string Text_DbFilter4 = "4-Trend-EMA";          // [FILTER] Name von Filter 4 (Trendfilter, Gruppe 8)
input string Text_DbFilter5 = "5-Tagesfilter";        // [FILTER] Name von Filter 5 (Tagesfilter, Gruppe 9)
input string Text_DbFilter6 = "6-HTF-EMA";            // [FILTER] Name von Filter 6 (HTF-Trendfilter, Gruppe 10)
input string Text_DbFilter7 = "7-Freigabe";           // [FILTER] Name von Filter 7 (Long/Short-Freigabe, Gruppe 4)
input bool   Show_DbFilterTfInfo = true;              // [FILTER] Timeframe und Periode hinter dem Namen zeigen?
input string Text_DbFilterWrap = "-";                 // [FILTER] Zeichen vor und hinter jeder Spalte ("" = ohne)
input string Text_DbFilterSep  = "-";                 // [FILTER] Trennzeichen innerhalb einer Spalte (Name / Timeframe / Periode)
input string Text_DbFilterGrpL = "[";                 // [FILTER] Zeichen vor der Gruppennummer
input string Text_DbFilterGrpR = "]";                 // [FILTER] Zeichen hinter der Gruppennummer
input string Text_DbFilterOn  = "AN";                 // [FILTER] Text wenn der Filter aktiv ist
input string Text_DbFilterOff = "AUS";                // [FILTER] Text wenn der Filter aus ist
input string Text_DbFilterLong  = "nur Long";         // [FILTER] Richtung: nur Long erlaubt
input string Text_DbFilterShort = "nur Short";        // [FILTER] Richtung: nur Short erlaubt
input string Text_DbFilterBoth  = "beide";            // [FILTER] Richtung: beide erlaubt (Filter blockiert nichts)
input string Text_DbFilterNone  = "keiner";           // [FILTER] Richtung: beide Seiten zu
input string Text_DbFilterBypass = "uebergangen";     // [FILTER] Richtung: Filter wird im Roh-Modus gar nicht gefragt
input color  Color_DbFilterOff = clrGray;             // [FILTER] Farbe einer ausgeschalteten Zeile
input int    Size_DbFilter = 8;                       // [FILTER] Schriftgroesse der Uebersicht
input int    DbFilter_ColName  = 26;                  // [FILTER] Spaltenbreite Name (in Zeichen)
input int    DbFilter_ColGrp   = 8;                   // [FILTER] Spaltenbreite Gruppe (in Zeichen)
input int    DbFilter_ColState = 9;                   // [FILTER] Spaltenbreite Status (in Zeichen)

input string Note_DbMatrix = "  ===== 52. DASHBOARD - TIMEFRAME-MATRIX =====  "; // ------------------------------
input bool   Show_DashboardSep3 = true;                                 // [MATRIX] Trennlinie vor der Matrix?
input string Text_DashboardSep3 = "-----------------------------";      // [MATRIX] Trennlinie vor der Matrix
input color  Color_DashboardSep3 = clrDimGray;                          // [MATRIX] Farbe dieser Trennlinie
input int    Size_DashboardSep3 = 8;                                    // [MATRIX] Schriftgroesse dieser Trennlinie
input bool   Show_DbMatrix = true;                    // [MATRIX] Timeframe-Matrix einblenden?
input string Text_DbMatrixHead = " TF      Struktur EMA8  Gesamt";      // [MATRIX] Kopfzeile (Spaltenbreiten wie die Zeilen darunter)
input color  Color_DbMatrixHead = clrSilver;          // [MATRIX] Farbe der Kopfzeile
input int    Size_DbMatrix = 8;                       // [MATRIX] Schriftgroesse der Matrix
input string Text_DbMatrixSyntheticMark = "*";        // [MATRIX] Zeichen hinter synthetischen Timeframes
input bool   Show_DbAlignSummary = true;              // [MATRIX] Zusammenfassungszeile einblenden?
input string Text_DbAlignLabel = "-Aligned:";         // [MATRIX] Beschriftung der Zusammenfassung
input string Text_DbAlignMinLabel = " / min. ";       // [MATRIX] Trennzeichen vor dem Mindestwert
input string Text_DbAlignLong  = "  ->  LONG erlaubt";  // [MATRIX] Text wenn Long erlaubt ist
input string Text_DbAlignShort = "  ->  SHORT erlaubt"; // [MATRIX] Text wenn Short erlaubt ist
input string Text_DbAlignNone  = "  ->  kein Einstieg"; // [MATRIX] Text wenn nichts erlaubt ist
input color  Color_DbAlign = clrWhite;                // [MATRIX] Farbe der Zusammenfassung
input int    Size_DbAlign = 8;                        // [MATRIX] Schriftgroesse der Zusammenfassung

input string Note_DbTotal = "  ===== 53. DASHBOARD - GESAMT-STATISTIK (Historie) =====  "; // ------------------------------
input bool   Show_DashboardSep4 = true;                                 // [GESAMT] Trennlinie vor der Gesamt-Statistik?
input string Text_DashboardSep4 = "-----------------------------";      // [GESAMT] Trennlinie vor der Gesamt-Statistik
input color  Color_DashboardSep4 = clrDimGray;                          // [GESAMT] Farbe dieser Trennlinie
input int    Size_DashboardSep4 = 8;                                    // [GESAMT] Schriftgroesse dieser Trennlinie
input bool   Show_DbTotalStats = true;                // [GESAMT] Gesamt-Statistik einblenden? (Historie, nicht nur heute)
input int    StatsRefreshSec = 5;                     // [GESAMT] Aktualisierung der Historie in Sekunden
input string Text_DbStPfLabel     = "-Profit Factor:";// [GESAMT] Beschriftung Profit Factor
input string Text_DbStPlTotalLabel= " | -P/L gesamt:";// [GESAMT] Beschriftung P/L gesamt
input string Text_DbStBestLabel   = "-Bester:";       // [GESAMT] Beschriftung bester Trade
input string Text_DbStWorstLabel  = " | -Schlechtester:"; // [GESAMT] Beschriftung schlechtester Trade
input string Text_DbStDdLabel     = "-Max. DD (Equity):"; // [GESAMT] Beschriftung maximaler Equity-Drawdown
input color  Color_DbStatsLabel = clrWhite;           // [GESAMT] Farbe der Beschriftungen
input color  Color_DbStatsPlus  = clrLime;            // [GESAMT] Farbe positiver Werte
input color  Color_DbStatsMinus = clrRed;             // [GESAMT] Farbe negativer Werte
input int    Size_DbStats = 8;                        // [GESAMT] Schriftgroesse

input string Note_DbOffsets = "  ===== 54. DASHBOARD - OFFSETS (PIXEL) =====  "; // ------------------------------
input int    DB_LineHeight        = 17;   // [OFFSET] Zeilenhoehe des Dashboards
input int    DateValueOffset      = 60;   // [OFFSET] Datum-Wert
input int    TimeLabelOffset      = 150;  // [OFFSET] Zeit-Beschriftung
input int    TimeValueOffset      = 225;  // [OFFSET] Uhrzeit-Wert
input int    BrokerValueOffset    = 60;   // [OFFSET] Broker-Wert
input int    CurrencyLabelOffset  = 150;  // [OFFSET] Currency-Beschriftung
input int    CurrencyValueOffset  = 225;  // [OFFSET] Currency-Wert
input int    BalanceValueOffset   = 60;   // [OFFSET] Balance-Wert
input int    LeverageLabelOffset  = 150;  // [OFFSET] Leverage-Beschriftung
input int    LeverageValueOffset  = 225;  // [OFFSET] Leverage-Wert
input int    TradeValueOffset     = 50;   // [OFFSET] Handel-Zustand (On/Off)
input int    ModeLabelOffset      = 70;   // [OFFSET] Modus-Label
input int    SuffixValueOffset    = 40;   // [OFFSET] Suffix-Wert
input int    StrictLabelOffset    = 65;   // [OFFSET] Strict-Mode-Beschriftung
input int    StrictValueOffset    = 145;  // [OFFSET] Strict-Mode-Wert
input int    TSLabelOffset        = 115;  // [OFFSET] TS-Label in der BE/TS-Zeile
input int    StatsProfitOffset    = 215;  // [OFFSET] Profit-Wert in der Trade-Stats-Zeile
input int    BERRLabelOffset      = 90;   // [OFFSET] BE-RR-Label
input int    ORRLabelOffset       = 170;  // [OFFSET] O.-RR-Label
input int    FloatingValueOffset  = 55;   // [OFFSET] Floating-Wert
input int    BuyLabelOffset       = 115;  // [OFFSET] Buy-Label
input int    BuyValueOffset       = 140;  // [OFFSET] Buy-Wert
input int    SellLabelOffset      = 200;  // [OFFSET] Sell-Label
input int    SellValueOffset      = 225;  // [OFFSET] Sell-Wert
input int    EstLossValueOffset   = 55;   // [OFFSET] Est.Loss-Geldwert
input int    EstLossPctLabelOffset= 135;  // [OFFSET] Est.Loss-Prozent-Label
input int    EstLossPctValueOffset= 165;  // [OFFSET] Est.Loss-Prozent-Wert
input int    EstProfitValueOffset = 55;   // [OFFSET] Est.Profit-Geldwert
input int    EstProfitPctLabelOffset = 135; // [OFFSET] Est.Profit-Prozent-Label
input int    EstProfitPctValueOffset = 165; // [OFFSET] Est.Profit-Prozent-Wert
input int    TradesValueOffset    = 88;   // [OFFSET] Wert "offene Trades"
input int    RiskLabelOffset      = 122;  // [OFFSET] Risiko-Beschriftung
input int    RiskValueOffset      = 168;  // [OFFSET] Risiko-Wert
input int    EquityValueOffset    = 55;   // [OFFSET] Equity-Wert
input int    FreeMarginLabelOffset= 115;  // [OFFSET] Beschriftung freie Margin
input int    FreeMarginValueOffset= 155;  // [OFFSET] Wert freie Margin
input int    StatusValueOffset    = 55;   // [OFFSET] Status-Wert
input int    ATR_Button_Width     = 64;   // [OFFSET] Breite des [SET]-Buttons
input int    ATR_Button_RightGap  = 14;   // [OFFSET] Abstand des [SET]-Buttons zum rechten Rand

input string Note_DbDecimals = "  ===== 55. DASHBOARD - DEZIMALSTELLEN (-1 = automatisch) =====  "; // ------------------------------
input int    Dashboard_Balance_Decimals = 2;  // [DEZIMAL] Balance
input int    Dashboard_SLTP_Decimals    = 0;  // [DEZIMAL] SL-/TP-Pips in der Slot-Zeile und auf dem [SET]-Button
input int    Dashboard_Pips_Decimals    = 1;  // [DEZIMAL] Pip-Werte (EMA-Abstand)
input int    Dashboard_Price_Decimals   = -1; // [DEZIMAL] Kurswerte (-1 = Nachkommastellen des Symbols)
input int    Dashboard_Dchange_Decimals = 2;  // [DEZIMAL] Tagesveraenderung
input int    Dashboard_YDRange_Decimals = 0;  // [DEZIMAL] Gestern-Range
input int    Dashboard_DRange_Decimals  = 0;  // [DEZIMAL] Heute-Range
input int    Dashboard_Winrate_Decimals = 2;  // [DEZIMAL] Winrate
input int    Dashboard_RR_Decimals      = 2;  // [DEZIMAL] BE-RR und O.-RR
input int    Dashboard_DD_Decimals      = 0;  // [DEZIMAL] Drawdown
input int    Dashboard_Float_Decimals   = 2;  // [DEZIMAL] Floating, Buy, Sell
input int    Dashboard_EstSlot_Decimals = 2;  // [DEZIMAL] Est.Loss und Est.Profit
input int    Dashboard_Money_Decimals   = 2;  // [DEZIMAL] uebrige Geldwerte
input int    Dashboard_Pct_Decimals     = 2;  // [DEZIMAL] Prozentwerte
input int    Dashboard_SlotProfit_Decimals = 2; // [DEZIMAL] Profit in der Trade-Stats-Zeile

input string Note_Popup = "  ===== 56. START-POPUPS =====  "; // ------------------------------
input bool   Show_PopupMessage1 = false;                 // [POPUP] Meldung 1 beim Start zeigen?
input string PopupMessage1_Title = "8EMATC EA BITCOIN";         // [POPUP] Titel der Meldung 1
input string PopupMessage1_Text  = "EA gestartet.";      // [POPUP] Text der Meldung 1
input ENUM_POPUP_STYLE PopupMessage1_Style = POPUP_ALERT;// [POPUP] Art der Meldung 1
input bool   PopupMessage1_ShowOnTFChange = false;       // [POPUP] auch nach einem Timeframe-Wechsel zeigen?

//+------------------------------------------------------------------+
//| RUECKFRAGEN BEIM KNOPFDRUCK                                       |
//|                                                                   |
//| Ein Fehlklick auf AUS kostet im Zweifel Geld. Deshalb fragt der   |
//| EA vorher nach - nach dem Vorbild des Managers V.241 und des      |
//| WealthWarriors V.49.                                              |
//|                                                                   |
//| Im Strategietester und im visuellen Modus wird NICHT gefragt,     |
//| sonst bliebe der Testlauf an der ersten Abfrage stehen.           |
//+------------------------------------------------------------------+
input string Note_Ask = "  ===== 57. RUECKFRAGEN BEIM KNOPFDRUCK =====  "; // ------------------------------
input bool   Ask_Active      = true;   // [RUECKFRAGE] Rueckfragen ueberhaupt stellen?
input bool   Ask_OnlyWhenOff = true;   // [RUECKFRAGE] nur fragen, wenn etwas AUSgeschaltet wird? false = immer
input bool   Ask_Power       = true;   // [RUECKFRAGE] beim ON/OFF-Knopf fragen?
input bool   Ask_BE          = true;   // [RUECKFRAGE] beim BE-Knopf fragen?
input bool   Ask_TS          = true;   // [RUECKFRAGE] beim TS-Knopf fragen?
input bool   Ask_Reset       = true;   // [RUECKFRAGE] beim R-Knopf fragen?
input bool   Ask_AtrSet      = false;  // [RUECKFRAGE] beim [SET]-Knopf der ATR-Zeile fragen?
input string Ask_Title       = "8EMATC EA"; // [RUECKFRAGE] Titel des Fensters
input string Ask_PowerOff    = "Handel wirklich AUSSCHALTEN?\n\nDer EA eroeffnet dann keine neuen Positionen mehr.\nOffene Positionen werden weiter verwaltet."; // [RUECKFRAGE] Text beim Ausschalten des Handels
input string Ask_PowerOn     = "Handel wieder einschalten?"; // [RUECKFRAGE] Text beim Einschalten des Handels
input string Ask_BEOff       = "Break-Even wirklich abschalten?\n\nDie BE-Stufen ziehen den Stop dann nicht mehr nach.\nOffene Positionen behalten ihren jetzigen Stop."; // [RUECKFRAGE] Text beim Abschalten von BE
input string Ask_BEOn        = "Break-Even wieder einschalten?"; // [RUECKFRAGE] Text beim Einschalten von BE
input string Ask_TSOff       = "Trailing-Stop wirklich abschalten?\n\nDer Stop laeuft dann nicht mehr mit dem Kurs mit."; // [RUECKFRAGE] Text beim Abschalten des Trailings
input string Ask_TSOn        = "Trailing-Stop wieder einschalten?"; // [RUECKFRAGE] Text beim Einschalten des Trailings
input string Ask_ResetText   = "Reset ausfuehren?\n\nZurueckgesetzt werden: ATR-Uebernahme, Spread-Statistik,\nZaehler, Martingale-Serie und die Linien-Historie.\nOffene Positionen bleiben unberuehrt."; // [RUECKFRAGE] Text beim Reset
input string Ask_AtrSetText  = "Den aktuellen ATR-Wert als festen SL uebernehmen?"; // [RUECKFRAGE] Text beim [SET]-Knopf

input string Note_DbMagic = "  ===== 58. DASHBOARD - MAGIC NUMBER =====  "; // ------------------------------
input bool   Show_DashboardMagic = true;                  // [MAGIC] Magic-Number-Zeile einblenden?
input string Text_DashboardMagicLabel = "-Magic:";        // [MAGIC] Beschriftung
input color  Color_DashboardMagicLabel = clrSilver;       // [MAGIC] Farbe der Beschriftung
input color  Color_DashboardMagicValue = clrWhite;        // [MAGIC] Farbe des Wertes
input int    Size_DashboardMagic = 8;                     // [MAGIC] Schriftgroesse
input int    MagicValueOffset = 65;                       // [MAGIC] X-Versatz des Wertes
input string Text_DashboardCommentLabel = " | -Kommentar:"; // [MAGIC] Beschriftung des Order-Kommentars
input bool   Show_DashboardComment = true;                // [MAGIC] den fertigen Order-Kommentar mitzeigen?
input int    CommentLabelOffset = 130;                    // [MAGIC] X-Versatz der Kommentar-Beschriftung
input int    CommentValueOffset = 205;                    // [MAGIC] X-Versatz des Kommentar-Wertes

input string Note_DbFrame = "  ===== 59. DASHBOARD - RAHMEN =====  "; // ------------------------------
input bool   Dashboard_BorderOn    = true;   // [RAHMEN] Rahmen ueberhaupt zeichnen?
input int    Dashboard_BorderWidth = 1;      // [RAHMEN] Staerke des Rahmens in Pixeln
input bool   ATR_Button_ShowValue  = true;   // [RAHMEN] ATR-Wert auch dann im [SET]-Knopf zeigen, wenn nichts uebernommen ist?
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   GLOBALE DATENHALTUNG                                           #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

//--- Ein "Slot" ist ein Timeframe, den der EA im Blick hat. Slot 0 ist
//--- der Signal-Timeframe, 1-4 sind die Alignment-Timeframes, 5-6 die
//--- Trend-Timeframes, 7 der Tagesfilter, 8 der HTF-Trendfilter.
#define MAX_SLOTS    9
#define SLOT_BARS  500

#define SLOT_SIGNAL  0
#define SLOT_ALIGN1  1
#define SLOT_ALIGN2  2
#define SLOT_ALIGN3  3
#define SLOT_ALIGN4  4
#define SLOT_TREND1  5
#define SLOT_TREND2  6
#define SLOT_DAILY   7
#define SLOT_HTF     8

#define ARROW_PREFIX "EMA8TC_"
#define DB_PREFIX    "EMA8DB_"
#define LINE_PREFIX  "EMA8LN_"
#define STM_MAX_TRACK 400
#define MATRIX_ROWS   8

double   g_open [MAX_SLOTS][SLOT_BARS];
double   g_high [MAX_SLOTS][SLOT_BARS];
double   g_low  [MAX_SLOTS][SLOT_BARS];
double   g_close[MAX_SLOTS][SLOT_BARS];
datetime g_time [MAX_SLOTS][SLOT_BARS];
int      g_bars [MAX_SLOTS];
int      g_min  [MAX_SLOTS];

//--- Marktbild (Cache, wird bei neuer Kerze neu berechnet) ---------
int      g_slotDir[MAX_SLOTS];
int      g_slotStruct[MAX_SLOTS];
int      g_slotEma[MAX_SLOTS];
int      g_alignUp      = 0;
int      g_alignDown    = 0;
int      g_alignDir     = 0;
int      g_structDir    = 0;
int      g_trendDir     = 0;
int      g_dailyDir     = 0;
double   g_dailySlopePct= 0.0;
int      g_htfDir       = 0;
double   g_htfMa        = 0.0;
double   g_htfSlopePct  = 0.0;
bool     g_htfNoData    = false;
datetime g_LastHtfWarn  = 0;

//--- Richtungs-Diagnose: was haelt Long auf, was haelt Short auf.
//--- Leerstring heisst frei. Die Zaehler laufen ab dem Start des EA
//--- und beantworten die Frage "war die andere Seite ueberhaupt je frei?".
string   g_blockLong    = "";
string   g_blockShort   = "";
int      g_barsLongFree = 0;
int      g_barsShortFree= 0;
int      g_cntTradeLong = 0;
int      g_cntTradeShort= 0;
int      g_allowedDir   = 0;
string   g_rejectReason = "";
string   g_lastPattern  = "-";
int      g_setupBar     = 1;

//--- Laufzeit ------------------------------------------------------
double   g_pip            = 0.0001;
int      g_digits         = 5;
datetime g_lastBarTime    = 0;
datetime g_lastTradeBar   = 0;
int      g_dayOfYear      = -1;
double   g_dayStartEquity = 0.0;
bool     g_dayBlocked     = false;

//--- Gesamt-Statistik ueber die ganze Historie ---------------------
datetime g_statsLast   = 0;
int      g_stTotal     = 0;
int      g_stWins      = 0;
int      g_stLosses    = 0;
double   g_stPl        = 0.0;
double   g_stGrossWin  = 0.0;
double   g_stGrossLoss = 0.0;
double   g_stBest      = 0.0;
double   g_stWorst     = 0.0;
double   g_stPeakEquity= 0.0;
double   g_stMaxDd     = 0.0;

//--- Kennzahlen des HEUTIGEN Tages (Manager-Block im Dashboard) ----
int      g_DailyTrades = 0;
int      g_DailyWins   = 0;
int      g_DailyLosses = 0;
double   g_DailyProfit = 0.0;

//--- Spread-Mitschrift, wird zu jedem Tageswechsel zurueckgesetzt --
int      g_CurrentSpread  = 0;
int      g_MinSpread      = 999999;
int      g_MaxSpread      = 0;
double   g_SumSpread      = 0.0;
int      g_SpreadCount    = 0;
datetime g_LastSpreadReset= 0;

//--- Drawdown der heutigen Gewinn-Trades ---------------------------
double   g_MinDrawdown    = 0.0;
double   g_AvgDrawdown    = 0.0;
double   g_MaxDrawdown    = 0.0;
datetime g_LastDrawdownCalc = 0;

//--- Schwebender Gewinn, getrennt nach Buy und Sell ----------------
double   g_FloatingMoney     = 0.0;
double   g_FloatingPips      = 0.0;
double   g_FloatingMoneyBuy  = 0.0;
double   g_FloatingMoneySell = 0.0;
double   g_FloatingPipsBuy   = 0.0;
double   g_FloatingPipsSell  = 0.0;

//--- Was kostet es, wenn alle SL treffen - was bringt es bei allen TP
double   g_EstLossMoney   = 0.0;
double   g_EstProfitMoney = 0.0;
double   g_EstLossPips    = 0.0;
double   g_EstProfitPips  = 0.0;

//--- Dashboard / Buttons -------------------------------------------
bool     g_Minimized     = false;
bool     g_Powered       = true;
bool     g_BE_On         = true;
bool     g_TS_On         = true;
datetime g_ResetClickTime= 0;
int      g_TotalModified = 0;
int      g_TotalSkipped  = 0;
int      g_LastForeignObj= -1;
datetime g_LastTopCheck  = 0;
datetime g_LastCleanupTime = 0;
datetime g_LastAbsWarn   = 0;
datetime g_LastCatchUpWarn = 0;
datetime g_LastDataWarn  = 0;
datetime g_LastCommentWarn = 0;

//--- Welche Linien in diesem Durchgang gebraucht wurden. Alles, was
//--- nicht darin steht, raeumt LinesSweep() vom Chart.
string   g_lineUsed      = "";

//--- Ankerzeiten der stehengebliebenen Level-Saetze, aeltester zuerst,
//--- damit beim Ueberlauf der aelteste als erster vom Chart faellt.
#define  LINE_MAX_SETS 200
datetime g_lineSet[LINE_MAX_SETS];
int      g_lineSetN      = 0;

//--- Timer ---------------------------------------------------------
bool     g_TimerOK       = false;

//--- ATR-Cache -----------------------------------------------------
double   g_AtrPriceCache = 0.0;
double   g_AtrPipsCache  = 0.0;

//--- Vom [SET]-Button eingefrorener SL in Pips. Solange er ueber 0
//--- steht, hat er Vorrang vor dem ATR-SL-Modus.
double   g_AtrSLOverride = 0.0;

//--- Martingale-Tracking: aktuelle Stufe (0-basiert) und die daraus
//--- errechnete naechste Lotgroesse. g_MG_ResetTime schneidet die
//--- Verlustserie ab - alles davor zaehlt nicht mehr mit.
int      g_MG_Stage     = 0;
double   g_MG_NextLot   = 0.0;
datetime g_MG_ResetTime = 0;

//--- Positions-Tracking (aus dem Manager) --------------------------
//--- g_trkR       : 1 R in Pips, beim ersten Erfassen eingefroren
//--- g_trkBE/TS   : Bitmaske der bereits erledigten Stufen
//--- g_trkGap/Step: der Trailing-Abstand der zuletzt gezogenen Stufe
//--- g_trkBestSL  : der beste je gesetzte SL - Grundlage der Rueckholung
//--- g_trkLastSL  : der SL, den der EA zuletzt SELBST geschrieben hat
int      g_trkTicket[STM_MAX_TRACK];
double   g_trkR[STM_MAX_TRACK];
int      g_trkBE[STM_MAX_TRACK];
int      g_trkTS[STM_MAX_TRACK];
double   g_trkGap[STM_MAX_TRACK];
double   g_trkStep[STM_MAX_TRACK];
datetime g_trkOpenTime[STM_MAX_TRACK];
double   g_trkOpenPrice[STM_MAX_TRACK];
double   g_trkBestSL[STM_MAX_TRACK];
double   g_trkLastSL[STM_MAX_TRACK];
int      g_trkManual[STM_MAX_TRACK];
//--- Das eingefrorene 1 R der Position in Kurs-Einheiten: |Einstieg - erster SL|.
//--- Muss eingefroren sein, sonst wandern die R-Level mit dem nachgezogenen SL.
double   g_trkRisk0[STM_MAX_TRACK];
int      g_trkCount = 0;

//+------------------------------------------------------------------+
//| Kleine Helfer                                                    |
//+------------------------------------------------------------------+
int GetDec(const int v, const int autoV) { return((v >= 0) ? v : autoV); }

double GetPipSize()
  {
   int d = (int)MarketInfo(_Symbol, MODE_DIGITS);
   double p = MarketInfo(_Symbol, MODE_POINT);
   if(p <= 0.0) p = Point;
   return((d == 5 || d == 3) ? p * 10.0 : p);
  }

string MoneyStr(const double v)
  {
   return(((v >= 0.0) ? "+" : "") + DoubleToString(v, GetDec(Dashboard_Money_Decimals, 2)) + Text_DashboardCurrency);
  }

string PipStr(const double v)
  {
   return(DoubleToString(v, GetDec(Dashboard_Pips_Decimals, 1)));
  }
//| ===================== TIMEFRAME-ENGINE ======================== |
//+------------------------------------------------------------------+
int TfxMinutes(const ENUM_TF_EXT tfx)
  {
   if(tfx == TFX_OFF)      return(0);
   if(tfx == TFX_CURRENT)  return((int)Period());
   return((int)tfx);
  }

bool IsStandardMinutes(const int m)
  {
   return(m == 1 || m == 5 || m == 15 || m == 30 || m == 60 ||
          m == 240 || m == 1440 || m == 10080 || m == 43200);
  }

ENUM_TIMEFRAMES MinutesToTf(const int m)
  {
   switch(m)
     {
      case 1:     return(PERIOD_M1);
      case 5:     return(PERIOD_M5);
      case 15:    return(PERIOD_M15);
      case 30:    return(PERIOD_M30);
      case 60:    return(PERIOD_H1);
      case 240:   return(PERIOD_H4);
      case 1440:  return(PERIOD_D1);
      case 10080: return(PERIOD_W1);
      case 43200: return(PERIOD_MN1);
     }
   return(PERIOD_M1);
  }

//--- groesster Standard-TF, der m ganzzahlig teilt -----------------
int SourceMinutes(const int m)
  {
   int cand[7] = {240, 60, 30, 15, 5, 1, 1};
   for(int i = 0; i < 6; i++)
      if(cand[i] < m && (m % cand[i]) == 0)
         return(cand[i]);
   return(1);
  }

string TfName(const int m)
  {
   if(m <= 0)      return("aus");
   if(m < 60)      return("M" + IntegerToString(m));
   if(m < 1440)    return("H" + IntegerToString(m / 60));
   if(m == 1440)   return("D1");
   if(m == 10080)  return("W1");
   if(m == 43200)  return("MN1");
   return("M" + IntegerToString(m));
  }

//+------------------------------------------------------------------+
//| Slot-Daten aufbauen (nativ oder synthetisch aus kleinerem TF)    |
//+------------------------------------------------------------------+
bool BuildSlot(const int slot)
  {
   int m = g_min[slot];
   g_bars[slot] = 0;
   if(m <= 0)
      return(false);

   //--- Standard-Timeframe: direkt uebernehmen ---------------------
   if(IsStandardMinutes(m))
     {
      ENUM_TIMEFRAMES tf = MinutesToTf(m);
      int avail = iBars(_Symbol, tf);
      int n = MathMin(avail, SLOT_BARS);
      for(int i = 0; i < n; i++)
        {
         g_open [slot][i] = iOpen (_Symbol, tf, i);
         g_high [slot][i] = iHigh (_Symbol, tf, i);
         g_low  [slot][i] = iLow  (_Symbol, tf, i);
         g_close[slot][i] = iClose(_Symbol, tf, i);
         g_time [slot][i] = iTime (_Symbol, tf, i);
        }
      g_bars[slot] = n;
      return(n > 0);
     }

   //--- synthetischer Timeframe: aus Quell-TF aggregieren ----------
   int src = SourceMinutes(m);
   ENUM_TIMEFRAMES stf = MinutesToTf(src);
   int factor  = m / src;
   int avail   = iBars(_Symbol, stf);
   int needSrc = MathMin(avail, SLOT_BARS * factor + factor);
   int period  = m * 60;
   int out     = 0;

   for(int i = 0; i < needSrc && out < SLOT_BARS; i++)
     {
      datetime t  = iTime(_Symbol, stf, i);
      if(t == 0)
         break;
      datetime bs = (datetime)(t - (t % period));

      if(out == 0 || bs != g_time[slot][out - 1])
        {
         g_time [slot][out] = bs;
         g_open [slot][out] = iOpen (_Symbol, stf, i);
         g_high [slot][out] = iHigh (_Symbol, stf, i);
         g_low  [slot][out] = iLow  (_Symbol, stf, i);
         g_close[slot][out] = iClose(_Symbol, stf, i);
         out++;
        }
      else
        {
         int k = out - 1;
         double hi = iHigh(_Symbol, stf, i);
         double lo = iLow (_Symbol, stf, i);
         if(hi > g_high[slot][k]) g_high[slot][k] = hi;
         if(lo < g_low [slot][k]) g_low [slot][k] = lo;
         g_open[slot][k] = iOpen(_Symbol, stf, i);   // aeltester Bar der Gruppe
        }
     }

   g_bars[slot] = out;
   return(out > 0);
  }

void BuildAllSlots()
  {
   for(int s = 0; s < MAX_SLOTS; s++)
      BuildSlot(s);
  }

datetime SlotTime(const int slot, const int i)
  {
   if(i < 0 || i >= g_bars[slot]) return(0);
   return(g_time[slot][i]);
  }

//+------------------------------------------------------------------+
//| Preisreihe / gleitender Durchschnitt auf Slot-Daten              |
//+------------------------------------------------------------------+
double SlotPrice(const int slot, const int i, const ENUM_APPLIED_PRICE p)
  {
   if(i < 0 || i >= g_bars[slot]) return(0.0);
   double o = g_open[slot][i], h = g_high[slot][i];
   double l = g_low [slot][i], c = g_close[slot][i];
   switch(p)
     {
      case PRICE_OPEN:     return(o);
      case PRICE_HIGH:     return(h);
      case PRICE_LOW:      return(l);
      case PRICE_MEDIAN:   return((h + l) / 2.0);
      case PRICE_TYPICAL:  return((h + l + c) / 3.0);
      case PRICE_WEIGHTED: return((h + l + c + c) / 4.0);
     }
   return(c);
  }

double SlotMa(const int slot, const int period, const ENUM_MA_METHOD method,
              const ENUM_APPLIED_PRICE price, const int shift)
  {
   int total = g_bars[slot];
   if(period < 1 || total < period + shift + 1)
      return(0.0);

   if(method == MODE_SMA)
     {
      double sum = 0.0;
      for(int i = shift; i < shift + period; i++)
         sum += SlotPrice(slot, i, price);
      return(sum / period);
     }

   if(method == MODE_LWMA)
     {
      double sum = 0.0, wsum = 0.0;
      int w = period;
      for(int i = shift; i < shift + period; i++)
        {
         sum  += SlotPrice(slot, i, price) * w;
         wsum += w;
         w--;
        }
      return((wsum > 0.0) ? sum / wsum : 0.0);
     }

   //--- EMA / SMMA: von alt nach neu iterieren ---------------------
   int oldest = total - 1;
   double seed = 0.0;
   for(int i = oldest; i > oldest - period; i--)
      seed += SlotPrice(slot, i, price);
   seed /= period;

   double k = (method == MODE_SMMA) ? (1.0 / period) : (2.0 / (period + 1.0));
   double ma = seed;
   for(int i = oldest - period; i >= shift; i--)
      ma = SlotPrice(slot, i, price) * k + ma * (1.0 - k);

   return(ma);
  }

double SlotAtr(const int slot, const int period, const int shift)
  {
   int total = g_bars[slot];
   if(period < 1 || total < period + shift + 2)
      return(0.0);

   double sum = 0.0;
   for(int i = shift; i < shift + period; i++)
     {
      double pc = g_close[slot][i + 1];
      double tr = MathMax(g_high[slot][i] - g_low[slot][i],
                  MathMax(MathAbs(g_high[slot][i] - pc),
                          MathAbs(g_low [slot][i] - pc)));
      sum += tr;
     }
   return(sum / period);
  }

//+------------------------------------------------------------------+
//| ===================== MARKTSTRUKTUR =========================== |
//+------------------------------------------------------------------+
int SlotStructure(const int slot)
  {
   double sh[2] = {0.0, 0.0};
   double sl[2] = {0.0, 0.0};
   int nh = 0, nl = 0;
   int total = g_bars[slot];
   int str   = InpFractalStrength;
   int maxI  = MathMin(total - str - 2, InpStructureLookback);
   double minSwing = InpMinSwingPips * g_pip;

   for(int i = str + 1; i <= maxI && (nh < 2 || nl < 2); i++)
     {
      //--- Swing High ----------------------------------------------
      if(nh < 2)
        {
         bool isHigh = true;
         for(int j = 1; j <= str; j++)
            if(g_high[slot][i] <= g_high[slot][i - j] ||
               g_high[slot][i] <= g_high[slot][i + j])
              { isHigh = false; break; }
         if(isHigh)
           {
            if(nh == 0 || MathAbs(g_high[slot][i] - sh[nh - 1]) >= minSwing)
              { sh[nh] = g_high[slot][i]; nh++; }
           }
        }
      //--- Swing Low -----------------------------------------------
      if(nl < 2)
        {
         bool isLow = true;
         for(int j = 1; j <= str; j++)
            if(g_low[slot][i] >= g_low[slot][i - j] ||
               g_low[slot][i] >= g_low[slot][i + j])
              { isLow = false; break; }
         if(isLow)
           {
            if(nl == 0 || MathAbs(g_low[slot][i] - sl[nl - 1]) >= minSwing)
              { sl[nl] = g_low[slot][i]; nl++; }
           }
        }
     }

   if(nh < 2 || nl < 2)
      return(0);

   bool hh = (sh[0] > sh[1]);
   bool hl = (sl[0] > sl[1]);
   bool lh = (sh[0] < sh[1]);
   bool ll = (sl[0] < sl[1]);

   if(InpRequireHHandHL)
     {
      if(hh && hl) return(1);
      if(lh && ll) return(-1);
      return(0);
     }

   if((hh || hl) && !(lh && ll)) return(1);
   if((lh || ll) && !(hh && hl)) return(-1);
   return(0);
  }

//--- letztes bestaetigtes Swing-Tief / -Hoch (fuer SL) -------------
double LastSwingLevel(const int slot, const int dir)
  {
   int total = g_bars[slot];
   int str   = InpFractalStrength;
   int maxI  = MathMin(total - str - 2, InpStructureLookback);

   for(int i = str + 1; i <= maxI; i++)
     {
      bool ok = true;
      for(int j = 1; j <= str; j++)
        {
         if(dir > 0)
           {
            if(g_low[slot][i] >= g_low[slot][i - j] ||
               g_low[slot][i] >= g_low[slot][i + j]) { ok = false; break; }
           }
         else
           {
            if(g_high[slot][i] <= g_high[slot][i - j] ||
               g_high[slot][i] <= g_high[slot][i + j]) { ok = false; break; }
           }
        }
      if(ok)
         return(dir > 0 ? g_low[slot][i] : g_high[slot][i]);
     }
   return(0.0);
  }

//+------------------------------------------------------------------+
//| ============== RICHTUNGSFILTER / MARKTBILD ==================== |
//+------------------------------------------------------------------+
int SlotEmaDir(const int slot)
  {
   double e1 = SlotMa(slot, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
   double e2 = SlotMa(slot, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1 + InpSlopeBars);
   if(e1 <= 0.0 || e2 <= 0.0)
      return(0);

   double slopePips = (e1 - e2) / g_pip;
   if(InpMinSlopePips > 0.0)
     {
      if(slopePips >=  InpMinSlopePips) return(1);
      if(slopePips <= -InpMinSlopePips) return(-1);
      return(0);
     }
   if(e1 > e2) return(1);
   if(e1 < e2) return(-1);
   return(0);
  }

//--- Lage des Kurses zur EMA8 dieses Slots - das einfachste Richtungsmass,
//--- das es gibt: darueber long, darunter short, sonst nichts.
int SlotPriceVsEma(const int slot)
  {
   if(g_min[slot] <= 0 || g_bars[slot] < InpEmaPeriod + 2) return(0);
   double e = SlotMa(slot, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
   if(e <= 0.0) return(0);
   double c = g_close[slot][1];
   if(c > e) return(1);
   if(c < e) return(-1);
   return(0);
  }

//--- Dasselbe fuer die schnelle Trend-EMA aus Gruppe 8.
int TrendPriceDir(const int slot)
  {
   if(g_min[slot] <= 0) return(0);
   double f = SlotMa(slot, InpTrendEmaFast, MODE_EMA, PRICE_CLOSE, 1);
   if(f <= 0.0) return(0);
   double c = g_close[slot][1];
   if(c > f) return(1);
   if(c < f) return(-1);
   return(0);
  }

int SlotDirection(const int slot)
  {
   if(g_min[slot] <= 0 || g_bars[slot] < 10)
      return(0);

   int emaDir = SlotEmaDir(slot);
   int stDir  = SlotStructure(slot);
   g_slotEma[slot]    = emaDir;
   g_slotStruct[slot] = stDir;

   switch(InpAlignMethod)
     {
      case ALIGNM_STRUCTURE: return(stDir);
      case ALIGNM_EMA:       return(emaDir);
      case ALIGNM_BOTH:      return((stDir == emaDir) ? stDir : 0);
      case ALIGNM_PRICE:     return(SlotPriceVsEma(slot));
     }
   return(0);
  }

int TrendEmaDir(const int slot)
  {
   if(g_min[slot] <= 0) return(0);
   double f = SlotMa(slot, InpTrendEmaFast, MODE_EMA, PRICE_CLOSE, 1);
   double s = SlotMa(slot, InpTrendEmaSlow, MODE_EMA, PRICE_CLOSE, 1);
   if(f <= 0.0 || s <= 0.0) return(0);
   if(f > s) return(1);
   if(f < s) return(-1);
   return(0);
  }

int ComputeTrendDir()
  {
   int e1 = TrendEmaDir(SLOT_TREND1);
   int e2 = TrendEmaDir(SLOT_TREND2);
   int emaDir = (e1 == e2) ? e1 : 0;

   int s1 = (g_min[SLOT_TREND1] > 0) ? SlotStructure(SLOT_TREND1) : 0;
   int s2 = (g_min[SLOT_TREND2] > 0) ? SlotStructure(SLOT_TREND2) : 0;
   int stDir = (s1 == s2) ? s1 : 0;

   switch(InpTrendMethod)
     {
      case TMETH_EMA:       return(emaDir);
      case TMETH_STRUCTURE: return(stDir);
      case TMETH_BOTH:      return((emaDir == stDir) ? emaDir : 0);
      case TMETH_EITHER:    return((emaDir != 0) ? emaDir : stDir);
      case TMETH_PRICE:
        {
         int p1 = TrendPriceDir(SLOT_TREND1);
         int p2 = TrendPriceDir(SLOT_TREND2);
         return((p1 == p2) ? p1 : 0);
        }
     }
   return(0);
  }

int ComputeDailyDir()
  {
   if(!InpUseDailyFilter || g_min[SLOT_DAILY] <= 0)
      return(0);

   int bars = InpDailyMaSlopeBars; if(bars < 1) bars = 1;

   double ma  = SlotMa(SLOT_DAILY, InpDailyMaPeriod, InpDailyMaMethod, InpDailyMaPrice, 1);
   double ma2 = SlotMa(SLOT_DAILY, InpDailyMaPeriod, InpDailyMaMethod, InpDailyMaPrice, 1 + bars);
   if(ma <= 0.0 || g_bars[SLOT_DAILY] < bars + 2)
      return(0);

   double c = g_close[SLOT_DAILY][1];
   int d = (c > ma) ? 1 : ((c < ma) ? -1 : 0);

   //--- Die Steigung wird ueber InpDailyMaSlopeBars Kerzen gemessen und in
   //--- PROZENT des MA-Werts ausgedrueckt. Nur so bedeutet dieselbe Schwelle
   //--- auf EURUSD bei 1.08 und auf BTCUSD bei 95000 dasselbe.
   g_dailySlopePct = 0.0;
   if(ma2 > 0.0) g_dailySlopePct = (ma - ma2) / ma2 * 100.0;

   if(InpDailyMaSlopeMustAgree && ma2 > 0.0)
     {
      double need = MathAbs(InpDailyMaSlopeMinPct);
      if(d > 0 && g_dailySlopePct <  need) d = 0;
      if(d < 0 && g_dailySlopePct > -need) d = 0;
     }
   return(d);
  }

//+------------------------------------------------------------------+
//| Richtung des uebergeordneten Timeframes (Standard H4 / MA 200)   |
//|                                                                   |
//| Liefert +1, -1 oder 0. Reichen die Kerzen fuer den MA nicht, wird |
//| g_htfNoData gesetzt - der Filter haelt dann nichts auf. Ein       |
//| Filter ohne Daten darf den EA nicht stumm schalten.               |
//+------------------------------------------------------------------+
int ComputeHtfDir()
  {
   g_htfNoData   = false;
   g_htfMa       = 0.0;
   g_htfSlopePct = 0.0;

   if(!InpUseHtfFilter || g_min[SLOT_HTF] <= 0)
      return(0);

   int bars = InpHtfSlopeBars; if(bars < 1) bars = 1;
   int need = InpHtfMaPeriod + bars + 2;

   double ma  = SlotMa(SLOT_HTF, InpHtfMaPeriod, InpHtfMaMethod, InpHtfMaPrice, 1);
   double ma2 = SlotMa(SLOT_HTF, InpHtfMaPeriod, InpHtfMaMethod, InpHtfMaPrice, 1 + bars);
   if(ma <= 0.0 || g_bars[SLOT_HTF] < need)
     {
      g_htfNoData = true;
      if(TimeCurrent() - g_LastHtfWarn >= 3600)
        {
         g_LastHtfWarn = TimeCurrent();
         PrintFormat("HTF-FILTER: auf %s fehlen die Kerzen fuer MA%d (%d von %d da). "
                     "Der Filter laesst solange beide Richtungen durch.",
                     TfName(g_min[SLOT_HTF]), InpHtfMaPeriod, g_bars[SLOT_HTF], need);
        }
      return(0);
     }

   g_htfMa = ma;
   if(ma2 > 0.0) g_htfSlopePct = (ma - ma2) / ma2 * 100.0;

   //--- Lage des Kurses zum MA ...
   double c  = g_close[SLOT_HTF][1];
   int    dp = (c > ma) ? 1 : ((c < ma) ? -1 : 0);

   //--- ... und die Steigung, in PROZENT des MA-Werts. Nur so bedeutet
   //--- dieselbe Schwelle auf EURUSD bei 1.08 und auf Gold bei 3900 dasselbe.
   double lim = MathAbs(InpHtfSlopeMinPct);
   int    ds  = 0;
   if(g_htfSlopePct >  lim) ds =  1;
   else if(g_htfSlopePct < -lim) ds = -1;

   int res = 0;
   switch(InpHtfMode)
     {
      case HTF_PRICE: res = dp; break;
      case HTF_SLOPE: res = ds; break;
      case HTF_BOTH:  res = (dp == ds) ? dp : 0; break;
     }

   if(InpHtfLog && res != g_htfDir)
      PrintFormat("HTF-FILTER: %s MA%d -> %s (Kurs %s / MA %s, Steigung %.3f%%)",
                  TfName(g_min[SLOT_HTF]), InpHtfMaPeriod,
                  (res > 0 ? "LONG" : (res < 0 ? "SHORT" : "unklar")),
                  DoubleToString(c, g_digits), DoubleToString(ma, g_digits), g_htfSlopePct);

   return(res);
  }

//+------------------------------------------------------------------+
//| Marktbild neu berechnen (Cache fuer Signal + Dashboard)          |
//+------------------------------------------------------------------+
void RefreshMarketView()
  {
   g_rejectReason = "";

   for(int s = 0; s < MAX_SLOTS; s++)
     {
      g_slotDir[s]    = 0;
      g_slotEma[s]    = 0;
      g_slotStruct[s] = 0;
     }

   for(int s2 = SLOT_SIGNAL; s2 <= SLOT_ALIGN4; s2++)
      g_slotDir[s2] = SlotDirection(s2);

   g_slotStruct[SLOT_TREND1] = (g_min[SLOT_TREND1] > 0) ? SlotStructure(SLOT_TREND1) : 0;
   g_slotStruct[SLOT_TREND2] = (g_min[SLOT_TREND2] > 0) ? SlotStructure(SLOT_TREND2) : 0;
   g_slotEma[SLOT_TREND1]    = TrendEmaDir(SLOT_TREND1);
   g_slotEma[SLOT_TREND2]    = TrendEmaDir(SLOT_TREND2);

   for(int tsl = SLOT_TREND1; tsl <= SLOT_TREND2; tsl++)
     {
      if(g_min[tsl] <= 0) continue;
      switch(InpTrendMethod)
        {
         case TMETH_EMA:       g_slotDir[tsl] = g_slotEma[tsl]; break;
         case TMETH_STRUCTURE: g_slotDir[tsl] = g_slotStruct[tsl]; break;
         case TMETH_BOTH:      g_slotDir[tsl] = (g_slotEma[tsl] == g_slotStruct[tsl]) ? g_slotEma[tsl] : 0; break;
         case TMETH_EITHER:    g_slotDir[tsl] = (g_slotEma[tsl] != 0) ? g_slotEma[tsl] : g_slotStruct[tsl]; break;
         case TMETH_PRICE:     g_slotDir[tsl] = TrendPriceDir(tsl); break;
        }
     }

   //--- Alignment ---------------------------------------------------
   g_alignUp = 0; g_alignDown = 0;
   for(int a = SLOT_ALIGN1; a <= SLOT_ALIGN4; a++)
     {
      if(g_min[a] <= 0) continue;
      if(g_slotDir[a] > 0) g_alignUp++;
      else if(g_slotDir[a] < 0) g_alignDown++;
     }

   g_alignDir = 0;
   if(g_alignUp >= InpMinAlignedTfs && g_alignUp > g_alignDown)        g_alignDir =  1;
   else if(g_alignDown >= InpMinAlignedTfs && g_alignDown > g_alignUp) g_alignDir = -1;

   g_structDir = SlotStructure(SLOT_SIGNAL);
   g_trendDir  = ComputeTrendDir();
   g_dailyDir  = ComputeDailyDir();

   //--- Der HTF-Filter hat einen eigenen Slot, damit er auch als Zeile
   //--- in der Timeframe-Matrix erscheinen kann.
   g_htfDir = ComputeHtfDir();
   if(g_min[SLOT_HTF] > 0)
     {
      g_slotStruct[SLOT_HTF] = SlotStructure(SLOT_HTF);
      g_slotEma[SLOT_HTF]    = (g_htfSlopePct > 0.0) ? 1 : ((g_htfSlopePct < 0.0) ? -1 : 0);
      g_slotDir[SLOT_HTF]    = g_htfDir;
     }

   g_allowedDir = ResolveDirection();
  }

//+------------------------------------------------------------------+
//| Was haelt eine Richtung auf?                                     |
//|                                                                   |
//| Leerstring = die Richtung ist frei. Geprueft wird in genau der    |
//| Reihenfolge, in der frueher ResolveDirection gearbeitet hat - nur |
//| eben getrennt fuer Long und Short. Damit steht im Dashboard nicht |
//| mehr nur, dass nichts geht, sondern woran welche Seite haengt.    |
//+------------------------------------------------------------------+
string DirBlockReason(const int dir)
  {
   if(dir > 0 && !InpAllowBuy)  return("gesperrt (Gruppe 4)");
   if(dir < 0 && !InpAllowSell) return("gesperrt (Gruppe 4)");

   //--- Roh-Modus: alle sechs Filter sind uebergangen, es zaehlt nur noch
   //--- die Lage des Kurses zur Signal-EMA8. Gedacht zum Nachpruefen, ob
   //--- die Einstiegslogik selbst beide Richtungen bedient.
   if(InpDirMode == DIRMODE_EMA8)
     {
      int pd = SlotPriceVsEma(SLOT_SIGNAL);
      if(pd == 0)   return("Kurs genau auf der EMA8");
      if(pd != dir) return("Kurs auf der anderen Seite der EMA8");
      return("");
     }

   int mine  = (dir > 0) ? g_alignUp   : g_alignDown;
   int other = (dir > 0) ? g_alignDown : g_alignUp;
   if(mine < InpMinAlignedTfs)
      return("Alignment " + IntegerToString(mine) + " von " + IntegerToString(InpMinAlignedTfs));
   if(mine <= other)
      return("Alignment uneins " + IntegerToString(mine) + ":" + IntegerToString(other));

   if(InpSignalTfMustAlign && g_slotDir[SLOT_SIGNAL] != dir)
      return("Signal-TF laeuft nicht mit");

   if(InpUseStructure && g_structDir != dir)
      return((g_structDir == 0) ? "Struktur = Range" : "Struktur dagegen");

   if(InpTrendFilterMode == TRENDMODE_BUYONLY  && dir != 1)  return("nur Buy erlaubt");
   if(InpTrendFilterMode == TRENDMODE_SELLONLY && dir != -1) return("nur Sell erlaubt");
   if(InpTrendFilterMode == TRENDMODE_AUTO)
     {
      if(g_trendDir == 0)
        { if(InpTrendUnclearNoEntry) return("Trend unklar"); }
      else if(g_trendDir != dir)
         return("Trendfilter dagegen");
     }

   if(InpUseDailyFilter)
     {
      if(g_dailyDir == 0)   return("Tagesfilter unklar");
      if(g_dailyDir != dir) return("Tagesfilter dagegen");
     }

   //--- Der HTF-Filter schweigt, solange ihm die Kerzen fehlen.
   if(InpUseHtfFilter && !g_htfNoData)
     {
      if(g_htfDir == 0)
        { if(InpHtfUnclearNoEntry) return("HTF-Trend unklar"); }
      else if(g_htfDir != dir)
         return("HTF-Trend dagegen");
     }

   return("");
  }

//+------------------------------------------------------------------+
//| Alle Richtungsfilter kombinieren                                 |
//+------------------------------------------------------------------+
int ResolveDirection()
  {
   g_blockLong  = DirBlockReason(1);
   g_blockShort = DirBlockReason(-1);

   //--- Beide Seiten koennen nie gleichzeitig frei sein: das Alignment
   //--- verlangt fuer jede Richtung eine echte Mehrheit der Timeframes.
   if(g_blockLong  == "") { g_rejectReason = ""; return(1);  }
   if(g_blockShort == "") { g_rejectReason = ""; return(-1); }

   //--- Fuer die Status-Zeile den Grund der Seite nehmen, die dem Einstieg
   //--- am naechsten war - sonst steht dort etwas voellig Belangloses.
   g_rejectReason = (g_alignUp >= g_alignDown)
                    ? ("Long: "  + g_blockLong)
                    : ("Short: " + g_blockShort);
   return(0);
  }

//+------------------------------------------------------------------+
//| ==================== KERZEN-GEOMETRIE ========================= |
//+------------------------------------------------------------------+
double PRange (const int i) { return(g_high[0][i] - g_low[0][i]); }
double PBody  (const int i) { return(MathAbs(g_close[0][i] - g_open[0][i])); }
double PUpWick(const int i) { return(g_high[0][i] - MathMax(g_open[0][i], g_close[0][i])); }
double PLoWick(const int i) { return(MathMin(g_open[0][i], g_close[0][i]) - g_low[0][i]); }
bool   PBull  (const int i) { return(g_close[0][i] > g_open[0][i]); }
bool   PBear  (const int i) { return(g_close[0][i] < g_open[0][i]); }

double PctOf(const double part, const double whole)
  {
   if(whole <= 0.0) return(0.0);
   return(part / whole * 100.0);
  }

bool ColorOk(const int i, const int dir)
  {
   switch(InpColorMode)
     {
      case COLOR_ANY:     return(true);
      case COLOR_MATCH:   return(dir > 0 ? PBull(i) : PBear(i));
      case COLOR_INVERSE: return(dir > 0 ? PBear(i) : PBull(i));
     }
   return(true);
  }

//--- Anteil des Koerpers auf der falschen Seite der EMA in %  ------
double BodyBeyondEmaPct(const int dir, const int i, const double ema)
  {
   double bt  = MathMax(g_open[0][i], g_close[0][i]);
   double bb  = MathMin(g_open[0][i], g_close[0][i]);
   double len = bt - bb;

   if(len <= 0.0)   // Doji: nur Lage des Close zaehlt
     {
      if(dir > 0) return(g_close[0][i] < ema ? 100.0 : 0.0);
      return(g_close[0][i] > ema ? 100.0 : 0.0);
     }

   double part = (dir > 0) ? (ema - bb) : (bt - ema);
   if(part <= 0.0)  return(0.0);
   if(part >= len)  return(100.0);
   return(part / len * 100.0);
  }

bool TouchesEma(const int dir, const int i)
  {
   double ema = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, i);
   if(ema <= 0.0) return(false);
   double tol = InpTouchTolPips * g_pip;
   if(dir > 0) return(g_low [0][i] <= ema + tol);
   return(g_high[0][i] >= ema - tol);
  }

bool RangeBigEnough(const int i)
  {
   if(InpMinRangeAtrRatio <= 0.0) return(true);
   double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, i);
   if(atr <= 0.0) return(true);
   return(PRange(i) >= atr * InpMinRangeAtrRatio);
  }

//+------------------------------------------------------------------+
//| ==================== KERZENMUSTER ============================= |
//+------------------------------------------------------------------+
bool IsHammerShape(const int i)
  {
   double r = PRange(i);
   if(r <= 0.0) return(false);
   return(PctOf(PLoWick(i), r) >= InpMinLowerWickPct &&
          PctOf(PUpWick(i), r) <= InpMaxUpperWickPct &&
          PctOf(PBody(i),   r) <= InpMaxBodyPct);
  }

bool IsStarShape(const int i)
  {
   double r = PRange(i);
   if(r <= 0.0) return(false);
   return(PctOf(PUpWick(i), r) >= InpMinLowerWickPct &&
          PctOf(PLoWick(i), r) <= InpMaxUpperWickPct &&
          PctOf(PBody(i),   r) <= InpMaxBodyPct);
  }

bool IsBullEngulfing(const int i)
  {
   if(!PBull(i) || !PBear(i + 1)) return(false);
   if(PctOf(PBody(i), PRange(i)) < InpMinBodyPct) return(false);
   if(PBody(i) < PBody(i + 1) * InpEngulfMinPct / 100.0) return(false);
   return(g_close[0][i] >= g_open[0][i + 1] && g_open[0][i] <= g_close[0][i + 1]);
  }

bool IsBearEngulfing(const int i)
  {
   if(!PBear(i) || !PBull(i + 1)) return(false);
   if(PctOf(PBody(i), PRange(i)) < InpMinBodyPct) return(false);
   if(PBody(i) < PBody(i + 1) * InpEngulfMinPct / 100.0) return(false);
   return(g_close[0][i] <= g_open[0][i + 1] && g_open[0][i] >= g_close[0][i + 1]);
  }

bool IsPiercingLine(const int i)
  {
   if(!PBear(i + 1) || !PBull(i)) return(false);
   if(PctOf(PBody(i + 1), PRange(i + 1)) < InpMinBodyPct) return(false);
   double mid = (g_open[0][i + 1] + g_close[0][i + 1]) / 2.0;
   return(g_open[0][i] < g_close[0][i + 1] &&
          g_close[0][i] > mid &&
          g_close[0][i] < g_open[0][i + 1]);
  }

bool IsDarkCloud(const int i)
  {
   if(!PBull(i + 1) || !PBear(i)) return(false);
   if(PctOf(PBody(i + 1), PRange(i + 1)) < InpMinBodyPct) return(false);
   double mid = (g_open[0][i + 1] + g_close[0][i + 1]) / 2.0;
   return(g_open[0][i] > g_close[0][i + 1] &&
          g_close[0][i] < mid &&
          g_close[0][i] > g_open[0][i + 1]);
  }

bool IsMorningStar(const int i)
  {
   if(!PBear(i + 2) || !PBull(i)) return(false);
   if(PctOf(PBody(i + 2), PRange(i + 2)) < InpMinBodyPct) return(false);
   if(PctOf(PBody(i + 1), PRange(i + 1)) > InpDojiMaxBodyPct) return(false);
   double mid = (g_open[0][i + 2] + g_close[0][i + 2]) / 2.0;
   return(g_close[0][i] > mid);
  }

bool IsEveningStar(const int i)
  {
   if(!PBull(i + 2) || !PBear(i)) return(false);
   if(PctOf(PBody(i + 2), PRange(i + 2)) < InpMinBodyPct) return(false);
   if(PctOf(PBody(i + 1), PRange(i + 1)) > InpDojiMaxBodyPct) return(false);
   double mid = (g_open[0][i + 2] + g_close[0][i + 2]) / 2.0;
   return(g_close[0][i] < mid);
  }

bool IsBullHarami(const int i)
  {
   if(!PBear(i + 1) || !PBull(i)) return(false);
   if(PctOf(PBody(i + 1), PRange(i + 1)) < InpMinBodyPct) return(false);
   if(PBody(i) > PBody(i + 1) * InpHaramiMaxBodyPct / 100.0) return(false);
   double pt = MathMax(g_open[0][i + 1], g_close[0][i + 1]);
   double pb = MathMin(g_open[0][i + 1], g_close[0][i + 1]);
   return(MathMax(g_open[0][i], g_close[0][i]) <= pt &&
          MathMin(g_open[0][i], g_close[0][i]) >= pb);
  }

bool IsBearHarami(const int i)
  {
   if(!PBull(i + 1) || !PBear(i)) return(false);
   if(PctOf(PBody(i + 1), PRange(i + 1)) < InpMinBodyPct) return(false);
   if(PBody(i) > PBody(i + 1) * InpHaramiMaxBodyPct / 100.0) return(false);
   double pt = MathMax(g_open[0][i + 1], g_close[0][i + 1]);
   double pb = MathMin(g_open[0][i + 1], g_close[0][i + 1]);
   return(MathMax(g_open[0][i], g_close[0][i]) <= pt &&
          MathMin(g_open[0][i], g_close[0][i]) >= pb);
  }

bool IsMarubozu(const int i, const int dir)
  {
   double r = PRange(i);
   if(r <= 0.0) return(false);
   if(dir > 0 && !PBull(i)) return(false);
   if(dir < 0 && !PBear(i)) return(false);
   return(PctOf(PBody(i),   r) >= InpMinBodyPct &&
          PctOf(PUpWick(i), r) <= InpMarubozuMaxWickPct &&
          PctOf(PLoWick(i), r) <= InpMarubozuMaxWickPct);
  }

bool IsThreeSoldiers(const int i, const int dir)
  {
   for(int k = 0; k < 3; k++)
     {
      int b = i + k;
      if(dir > 0 && !PBull(b)) return(false);
      if(dir < 0 && !PBear(b)) return(false);
      if(PctOf(PBody(b), PRange(b)) < InpMinBodyPct) return(false);
     }
   if(dir > 0)
      return(g_close[0][i] > g_close[0][i + 1] && g_close[0][i + 1] > g_close[0][i + 2]);
   return(g_close[0][i] < g_close[0][i + 1] && g_close[0][i + 1] < g_close[0][i + 2]);
  }

//+------------------------------------------------------------------+
//| Mustererkennung an Kerze i in Richtung dir                       |
//+------------------------------------------------------------------+
bool DetectPattern(const int dir, const int i, string &name)
  {
   name = "";
   if(i + 3 >= g_bars[SLOT_SIGNAL])
      return(false);
   if(!RangeBigEnough(i))
      return(false);
   if(InpPatternMustTouchEma && !TouchesEma(dir, i))
      return(false);

   if(dir > 0)
     {
      if(InpPatHammer       && IsHammerShape(i) && ColorOk(i, dir)) { name = "Hammer";              return(true); }
      if(InpPatInvHammer    && IsStarShape(i)   && ColorOk(i, dir)) { name = "Inverted Hammer";     return(true); }
      if(InpPatEngulfing    && IsBullEngulfing(i))                  { name = "Bullish Engulfing";   return(true); }
      if(InpPatPiercing     && IsPiercingLine(i))                   { name = "Piercing Line";       return(true); }
      if(InpPatStar         && IsMorningStar(i))                    { name = "Morning Star";        return(true); }
      if(InpPatHarami       && IsBullHarami(i))                     { name = "Bullish Harami";      return(true); }
      if(InpPatMarubozu     && IsMarubozu(i, dir))                  { name = "Bullish Marubozu";    return(true); }
      if(InpPatThreeSoldiers&& IsThreeSoldiers(i, dir))             { name = "Three White Soldiers";return(true); }
      return(false);
     }

   if(InpPatShootingStar  && IsStarShape(i)   && ColorOk(i, dir)) { name = "Shooting Star";       return(true); }
   if(InpPatHangingMan    && IsHammerShape(i) && ColorOk(i, dir)) { name = "Hanging Man";         return(true); }
   if(InpPatEngulfing     && IsBearEngulfing(i))                  { name = "Bearish Engulfing";   return(true); }
   if(InpPatPiercing      && IsDarkCloud(i))                      { name = "Dark Cloud Cover";    return(true); }
   if(InpPatStar          && IsEveningStar(i))                    { name = "Evening Star";        return(true); }
   if(InpPatHarami        && IsBearHarami(i))                     { name = "Bearish Harami";      return(true); }
   if(InpPatMarubozu      && IsMarubozu(i, dir))                  { name = "Bearish Marubozu";    return(true); }
   if(InpPatThreeSoldiers && IsThreeSoldiers(i, dir))             { name = "Three Black Crows";   return(true); }
   return(false);
  }

//+------------------------------------------------------------------+
//| ===================== SETUP-ERKENNUNG ========================= |
//+------------------------------------------------------------------+
//--- A) Rejection an der EMA8 --------------------------------------
bool RejectionSetup(const int dir, const int i)
  {
   double ema = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, i);
   if(ema <= 0.0) return(false);

   if(!TouchesEma(dir, i))
      return(false);

   if(InpMaxWickPierceAtr > 0.0)
     {
      double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, i);
      if(atr > 0.0)
        {
         double pierce = (dir > 0) ? (ema - g_low[0][i]) : (g_high[0][i] - ema);
         if(pierce > atr * InpMaxWickPierceAtr)
            return(false);
        }
     }

   if(BodyBeyondEmaPct(dir, i, ema) > InpMaxBodyBeyondEmaPct)
      return(false);

   if(InpRequireCloseBeyondEma)
     {
      if(dir > 0 && g_close[0][i] <= ema) return(false);
      if(dir < 0 && g_close[0][i] >= ema) return(false);
     }

   if(!ColorOk(i, dir))
      return(false);

   if(!RangeBigEnough(i))
      return(false);

   return(true);
  }

//--- B) EMA8 Close-Cross -------------------------------------------
bool CrossSetup(const int dir, const int i)
  {
   double e1 = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, i);
   double e2 = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, i + 1);
   if(e1 <= 0.0 || e2 <= 0.0) return(false);
   if(dir > 0) return(g_close[0][i + 1] < e2 && g_close[0][i] > e1);
   return(g_close[0][i + 1] > e2 && g_close[0][i] < e1);
  }

//--- Setup an Kerze i gueltig? -------------------------------------
bool SetupValidAt(const int dir, const int i, string &name)
  {
   name = "";
   bool rej   = RejectionSetup(dir, i);
   bool cross = CrossSetup(dir, i);
   string pn  = "";
   bool pat   = DetectPattern(dir, i, pn);

   bool ok = false;
   switch(InpEntryMode)
     {
      case ENTRY_REJECTION:   ok = rej;                  break;
      case ENTRY_CROSS:       ok = cross;                break;
      case ENTRY_PATTERN:     ok = pat;                  break;
      case ENTRY_REJ_OR_CROSS: ok = (rej || cross);       break;
      case ENTRY_REJ_AND_PAT: ok = (rej && pat);         break;
      case ENTRY_REJ_OR_PAT:  ok = (rej || pat);         break;
      case ENTRY_ALL:         ok = (rej || cross || pat);break;
     }

   if(ok && InpPatternAsFilter && !pat)
      ok = false;

   if(ok)
      name = pn;

   return(ok);
  }

//--- Setup-Kerze suchen (mit oder ohne Bestaetigung) ---------------
int FindSetupBar(const int dir, string &name)
  {
   name = "";

   if(!InpRequireBreakConfirm)
      return(SetupValidAt(dir, 1, name) ? 1 : -1);

   for(int k = 2; k <= InpMaxWaitBars + 1; k++)
     {
      string pn = "";
      if(!SetupValidAt(dir, k, pn))
         continue;

      //--- Invalidierung: Koerper zu weit auf der falschen Seite ----
      bool ok = true;
      for(int j = k - 1; j >= 1; j--)
        {
         double emaj = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, j);
         if(emaj <= 0.0) continue;
         if(BodyBeyondEmaPct(dir, j, emaj) > InpInvalidateBodyPct)
           { ok = false; break; }
        }
      if(!ok)
         continue;

      //--- Ausbruch ueber Hoch / unter Tief der Setup-Kerze ---------
      if(dir > 0 && g_close[0][1] > g_high[0][k]) { name = pn; return(k); }
      if(dir < 0 && g_close[0][1] < g_low [0][k]) { name = pn; return(k); }
     }

   return(-1);
  }

//+------------------------------------------------------------------+
//| ===================== TRADE-AUSFUEHRUNG ======================= |
//+------------------------------------------------------------------+
bool IsNewBar()
  {
   datetime t = iTime(_Symbol, PERIOD_M1, 0);
   if(g_min[SLOT_SIGNAL] > 0 && IsStandardMinutes(g_min[SLOT_SIGNAL]))
      t = iTime(_Symbol, MinutesToTf(g_min[SLOT_SIGNAL]), 0);
   else if(g_min[SLOT_SIGNAL] > 0)
     {
      datetime m1 = iTime(_Symbol, PERIOD_M1, 0);
      int per = g_min[SLOT_SIGNAL] * 60;
      t = (datetime)(m1 - (m1 % per));
     }

   if(t == 0) return(false);
   if(t != g_lastBarTime)
     {
      g_lastBarTime = t;
      return(true);
     }
   return(false);
  }
int CountTrades(const int dir)
  {
   int cnt = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderMagicNumber() != InpMagic)              continue;
      if(OrderSymbol() != _Symbol)                    continue;
      if(OrderType() > OP_SELL)                       continue;

      if(dir == 0) cnt++;
      else if(dir > 0 && OrderType() == OP_BUY)  cnt++;
      else if(dir < 0 && OrderType() == OP_SELL) cnt++;
     }
   return(cnt);
  }

void CloseOppositeTrades(const int dir)
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderMagicNumber() != InpMagic)              continue;
      if(OrderSymbol() != _Symbol)                    continue;
      if(dir > 0 && OrderType() == OP_SELL) ClosePosition(OrderTicket(), OrderLots());
      if(dir < 0 && OrderType() == OP_BUY)  ClosePosition(OrderTicket(), OrderLots());
     }
  }

//+------------------------------------------------------------------+
//| Stop Loss                                                        |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| ================= EINSTIEG: FILTER UND ORDER =================== |
//+------------------------------------------------------------------+

//--- Zeitfenster einer Tageszeile lesen. Format "HH:MM-HH:MM".
//--- Rueckgabe false = die Zeile ist unbrauchbar; dann wird der Tag
//--- freigegeben statt still gesperrt - eine vertippte Zeile soll den
//--- EA nicht heimlich stilllegen.
bool ParseWindow(const string s, int &startMin, int &endMin)
  {
   startMin = -1; endMin = -1;
   int dash = StringFind(s, "-");
   if(dash <= 0) return(false);

   string a = StringSubstr(s, 0, dash);
   string b = StringSubstr(s, dash + 1);

   int ca = StringFind(a, ":");
   int cb = StringFind(b, ":");
   if(ca <= 0 || cb <= 0) return(false);

   int ah = (int)StringToInteger(StringSubstr(a, 0, ca));
   int am = (int)StringToInteger(StringSubstr(a, ca + 1));
   int bh = (int)StringToInteger(StringSubstr(b, 0, cb));
   int bm = (int)StringToInteger(StringSubstr(b, cb + 1));

   if(ah < 0 || ah > 23 || bh < 0 || bh > 23) return(false);
   if(am < 0 || am > 59 || bm < 0 || bm > 59) return(false);

   startMin = ah * 60 + am;
   endMin   = bh * 60 + bm;
   return(true);
  }

//--- Wochentag heraussuchen und das Fenster pruefen.
//--- Ist die Endzeit kleiner als die Startzeit, laeuft das Fenster ueber
//--- Mitternacht: 21:59-02:00 heisst abends um 21:59 auf, nachts um 2 zu.
bool TimeFilterOk()
  {
   if(!TimeFilter_Active) return(true);

   datetime now = TimeCurrent();
   int dow = TimeDayOfWeek(now);

   bool   dayOn = true;
   string win   = "";
   switch(dow)
     {
      case 0: dayOn = Time_Sun_Active; win = Time_Sun_Window; break;
      case 1: dayOn = Time_Mon_Active; win = Time_Mon_Window; break;
      case 2: dayOn = Time_Tue_Active; win = Time_Tue_Window; break;
      case 3: dayOn = Time_Wed_Active; win = Time_Wed_Window; break;
      case 4: dayOn = Time_Thu_Active; win = Time_Thu_Window; break;
      case 5: dayOn = Time_Fri_Active; win = Time_Fri_Window; break;
      case 6: dayOn = Time_Sat_Active; win = Time_Sat_Window; break;
     }

   if(!dayOn)
     {
      if(TimeFilter_Log) Print("ZEITFILTER: heute (Wochentag ", dow, ") ist der Handel abgeschaltet.");
      return(false);
     }

   int s = -1, e = -1;
   if(!ParseWindow(win, s, e))
     {
      //--- Unlesbare Zeile: sagen statt schweigend sperren.
      static datetime lastWarn = 0;
      if(TimeCurrent() - lastWarn >= 300)
        {
         lastWarn = TimeCurrent();
         Print("ZEITFILTER: die Zeile \"", win, "\" ist kein gueltiges Fenster (erwartet \"HH:MM-HH:MM\"). ",
               "Der Tag bleibt solange freigegeben.");
        }
      return(true);
     }

   int cur = TimeHour(now) * 60 + TimeMinute(now);
   bool ok;
   if(s == e)      ok = true;              // gleiche Zeit = ganzer Tag
   else if(s < e)  ok = (cur >= s && cur < e);
   else            ok = (cur >= s || cur < e); // ueber Mitternacht

   if(!ok && TimeFilter_Log)
      Print("ZEITFILTER: ", TimeToString(now, TIME_MINUTES), " liegt ausserhalb von ", win, ".");

   return(ok);
  }

bool TradingAllowed(const int dir)
  {
   if(!g_Powered)
     { g_rejectReason = "Power-Button ist AUS"; return(false); }
   if(!IsTradeAllowed())
     { g_rejectReason = "Handel vom Terminal nicht erlaubt"; return(false); }
   if(IsTradeContextBusy())
     { g_rejectReason = "Trade-Kontext belegt"; return(false); }
   if(g_dayBlocked)
     { g_rejectReason = "Tagesverlustlimit erreicht"; return(false); }
   KzUpdate();
   if(g_kzBlocked)
     { g_rejectReason = "Kamikaze-Pause: " + g_kzReason; return(false); }
   if(!TimeFilterOk())
     { g_rejectReason = "Ausserhalb der Handelszeit"; return(false); }

   if(InpMaxSpreadPips > 0.0)
     {
      double spread = (Ask - Bid) / g_pip;
      if(spread > InpMaxSpreadPips)
        {
         g_rejectReason = "Spread zu hoch (" + DoubleToString(spread, 1) + ")";
         return(false);
        }
     }
   if(CountTrades(0) >= InpMaxTrades)
     { g_rejectReason = "Max. Trades erreicht"; return(false); }
   if(InpOneTradePerDir && CountTrades(dir) > 0)
     { g_rejectReason = "Richtung bereits im Markt"; return(false); }
   if(!PhaseFilterOk())
     { g_phBlocked++; g_rejectReason = "Marktphase: " + g_phReason; return(false); }

   g_rejectReason = "";
   return(true);
  }

//+------------------------------------------------------------------+
//| Zugriff auf die 17 R-Level                                       |
//|                                                                   |
//| MQL4 kennt keine Arrays aus input-Variablen, deshalb diese vier   |
//| Schalttafeln. Sie stehen hier oben, weil sowohl der Manager-Motor |
//| (SL-Halter) als auch die Zeichenroutine sie brauchen.             |
//+------------------------------------------------------------------+
bool RLevelActive(const int i)
  {
   switch(i)
     {
      case  1: return(RL01_Active);
      case  2: return(RL02_Active);
      case  3: return(RL03_Active);
      case  4: return(RL04_Active);
      case  5: return(RL05_Active);
      case  6: return(RL06_Active);
      case  7: return(RL07_Active);
      case  8: return(RL08_Active);
      case  9: return(RL09_Active);
      case 10: return(RL10_Active);
      case 11: return(RL11_Active);
      case 12: return(RL12_Active);
      case 13: return(RL13_Active);
      case 14: return(RL14_Active);
      case 15: return(RL15_Active);
      case 16: return(RL16_Active);
      case 17: return(RL17_Active);
     }
   return(false);
  }

double RLevelMult(const int i)
  {
   switch(i)
     {
      case  1: return(RL01_Mult);
      case  2: return(RL02_Mult);
      case  3: return(RL03_Mult);
      case  4: return(RL04_Mult);
      case  5: return(RL05_Mult);
      case  6: return(RL06_Mult);
      case  7: return(RL07_Mult);
      case  8: return(RL08_Mult);
      case  9: return(RL09_Mult);
      case 10: return(RL10_Mult);
      case 11: return(RL11_Mult);
      case 12: return(RL12_Mult);
      case 13: return(RL13_Mult);
      case 14: return(RL14_Mult);
      case 15: return(RL15_Mult);
      case 16: return(RL16_Mult);
      case 17: return(RL17_Mult);
     }
   return(0.0);
  }

color RLevelColor(const int i)
  {
   switch(i)
     {
      case  1: return(RL01_Color);
      case  2: return(RL02_Color);
      case  3: return(RL03_Color);
      case  4: return(RL04_Color);
      case  5: return(RL05_Color);
      case  6: return(RL06_Color);
      case  7: return(RL07_Color);
      case  8: return(RL08_Color);
      case  9: return(RL09_Color);
      case 10: return(RL10_Color);
      case 11: return(RL11_Color);
      case 12: return(RL12_Color);
      case 13: return(RL13_Color);
      case 14: return(RL14_Color);
      case 15: return(RL15_Color);
      case 16: return(RL16_Color);
      case 17: return(RL17_Color);
     }
   return(clrGray);
  }

string RLevelText(const int i)
  {
   switch(i)
     {
      case  1: return(RL01_Text);
      case  2: return(RL02_Text);
      case  3: return(RL03_Text);
      case  4: return(RL04_Text);
      case  5: return(RL05_Text);
      case  6: return(RL06_Text);
      case  7: return(RL07_Text);
      case  8: return(RL08_Text);
      case  9: return(RL09_Text);
      case 10: return(RL10_Text);
      case 11: return(RL11_Text);
      case 12: return(RL12_Text);
      case 13: return(RL13_Text);
      case 14: return(RL14_Text);
      case 15: return(RL15_Text);
      case 16: return(RL16_Text);
      case 17: return(RL17_Text);
     }
   return("");
  }

//+------------------------------------------------------------------+
//| Die einzelnen SL-Kandidaten                                       |
//|                                                                   |
//| Jede Funktion liefert einen Kurs oder 0.0, wenn sie gerade nichts |
//| beisteuern kann. Die Modi 1-6 nehmen genau einen davon, Modus 7   |
//| sammelt alle angehakten ein und waehlt nach SLPick_Rule aus.      |
//+------------------------------------------------------------------+
double SlCandSwing(const int dir)
  {
   int lb = MathMin(InpSwingLookback, g_bars[SLOT_SIGNAL] - 2);
   if(lb < 2) return(0.0);
   double buf = InpSlBufferPips * g_pip;
   double lvl = (dir > 0) ? g_low[0][1] : g_high[0][1];
   for(int i = 1; i <= lb; i++)
     {
      if(dir > 0 && g_low [0][i] < lvl) lvl = g_low [0][i];
      if(dir < 0 && g_high[0][i] > lvl) lvl = g_high[0][i];
     }
   return((dir > 0) ? lvl - buf : lvl + buf);
  }

double SlCandSetup(const int dir)
  {
   int b = MathMax(1, MathMin(g_setupBar, g_bars[SLOT_SIGNAL] - 2));
   if(b < 1 || b >= g_bars[SLOT_SIGNAL]) return(0.0);
   double buf = InpSlBufferPips * g_pip;
   return((dir > 0) ? g_low[0][b] - buf : g_high[0][b] + buf);
  }

double SlCandStructure(const int dir)
  {
   double lvl = LastSwingLevel(SLOT_SIGNAL, dir);
   if(lvl <= 0.0) return(0.0);
   double buf = InpSlBufferPips * g_pip;
   return((dir > 0) ? lvl - buf : lvl + buf);
  }

double SlCandAtr(const int dir, const double entry)
  {
   double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, 1);
   if(atr <= 0.0 || entry <= 0.0) return(0.0);
   double buf = InpSlBufferPips * g_pip;
   return((dir > 0) ? entry - atr * InpAtrSlMult - buf : entry + atr * InpAtrSlMult + buf);
  }

double SlCandFixed(const int dir, const double entry)
  {
   if(InpSlFixedPips <= 0.0 || entry <= 0.0) return(0.0);
   return((dir > 0) ? entry - InpSlFixedPips * g_pip : entry + InpSlFixedPips * g_pip);
  }

double SlCandEma(const int dir)
  {
   double e = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
   if(e <= 0.0) return(0.0);
   double buf = InpSlBufferPips * g_pip;
   return((dir > 0) ? e - buf : e + buf);
  }

//--- Alle in Gruppe 12 angehakten Level einsammeln. Ein Level auf der
//--- falschen Seite des Einstiegs waere kein Stop, sondern ein Ziel -
//--- das fliegt raus, sonst wuerde die Position sofort geschlossen.
int CollectSlCandidates(const int dir, const double entry, double &lv[], string &nm[])
  {
   double v;
   int n = 0;
   if(SLPick_UseSwing)     { v = SlCandSwing(dir);        if(v > 0.0) { lv[n] = v; nm[n] = Text_SlCandSwing;     n++; } }
   if(SLPick_UseSetup)     { v = SlCandSetup(dir);        if(v > 0.0) { lv[n] = v; nm[n] = Text_SlCandSetup;     n++; } }
   if(SLPick_UseStructure) { v = SlCandStructure(dir);    if(v > 0.0) { lv[n] = v; nm[n] = Text_SlCandStructure; n++; } }
   if(SLPick_UseATR)       { v = SlCandAtr(dir, entry);   if(v > 0.0) { lv[n] = v; nm[n] = Text_SlCandATR;       n++; } }
   if(SLPick_UseFixed)     { v = SlCandFixed(dir, entry); if(v > 0.0) { lv[n] = v; nm[n] = Text_SlCandFixed;     n++; } }
   if(SLPick_UseEma)       { v = SlCandEma(dir);          if(v > 0.0) { lv[n] = v; nm[n] = Text_SlCandEma;       n++; } }

   int k = 0;
   for(int i = 0; i < n; i++)
     {
      bool ok = (dir > 0) ? (lv[i] < entry) : (lv[i] > entry);
      if(!ok) continue;
      lv[k] = lv[i]; nm[k] = nm[i]; k++;
     }
   return(k);
  }

//+------------------------------------------------------------------+
//| Stop Loss beim Einstieg                                          |
//| Modus 0 gibt bewusst 0 zurueck: dann traegt der EA beim Oeffnen   |
//| keinen SL ein und der Manager-Motor setzt ihn im ersten Zyklus.   |
//| Liefert ein gewaehlter Modus keinen Kurs, gilt dasselbe - lieber  |
//| dem Manager ueberlassen als eine Zahl erfinden.                   |
//+------------------------------------------------------------------+
double ComputeStopLoss(const int dir, const double entry)
  {
   if(InpEntrySlMode == ESL_MANAGER) return(0.0);

   double sl = 0.0;
   switch(InpEntrySlMode)
     {
      case ESL_SWING:     sl = SlCandSwing(dir);        break;
      case ESL_PATTERN:   sl = SlCandSetup(dir);        break;
      case ESL_STRUCTURE: sl = SlCandStructure(dir);    break;
      case ESL_ATR:       sl = SlCandAtr(dir, entry);   break;
      case ESL_FIXED:     sl = SlCandFixed(dir, entry); break;
      case ESL_EMA:       sl = SlCandEma(dir);          break;
      case ESL_PICK:
        {
         double lv[8]; string nm[8];
         int n = CollectSlCandidates(dir, entry, lv, nm);
         if(n <= 0)
           {
            if(SLPick_Log)
               Print("SL-AUSWAHL: kein Level brauchbar - es gilt ersatzweise der feste SL.");
            sl = SlCandFixed(dir, entry);
            break;
           }
         int    best = 0;
         double sum  = lv[0];
         for(int i = 1; i < n; i++)
           {
            sum += lv[i];
            double di = MathAbs(entry - lv[i]);
            double db = MathAbs(entry - lv[best]);
            if(SLPick_Rule == SLPICK_NEAREST  && di < db) best = i;
            if(SLPick_Rule == SLPICK_FARTHEST && di > db) best = i;
           }
         sl = (SLPick_Rule == SLPICK_AVERAGE) ? (sum / n) : lv[best];
         if(SLPick_Log)
            PrintFormat("SL-AUSWAHL: %d Level im Rennen, genommen wird %s bei %s (%.1f Pips).",
                        n, (SLPick_Rule == SLPICK_AVERAGE ? "der Mittelwert" : nm[best]),
                        DoubleToString(sl, g_digits),
                        (g_pip > 0.0 ? MathAbs(entry - sl) / g_pip : 0.0));
         break;
        }
     }

   if(sl <= 0.0) return(0.0);
   return(EnforceStopDistance(dir, entry, sl));
  }

double EnforceStopDistance(const int dir, const double entry, const double sl)
  {
   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   double spread  = Ask - Bid;
   if(minDist < spread) minDist = spread;
   if(minDist <= 0.0)   minDist = 2 * Point;

   double res = sl;
   if(dir > 0) { if(entry - res < minDist) res = entry - minDist; }
   else        { if(res - entry < minDist) res = entry + minDist; }
   return(NormalizeDouble(res, g_digits));
  }

//+------------------------------------------------------------------+
//| Take Profit beim Einstieg                                        |
//+------------------------------------------------------------------+
double ComputeTakeProfit(const int dir, const double entry, const double sl)
  {
   if(InpEntryTpMode == ETP_MANAGER) return(0.0);
   if(InpEntryTpMode == ETP_NONE)    return(0.0);

   double risk = MathAbs(entry - sl);
   double tp   = 0.0;

   switch(InpEntryTpMode)
     {
      case ETP_RR:
         //--- Ohne eigenen Einstiegs-SL gibt es kein R, an dem sich ein
         //--- Risk-Reward messen liesse. Dann bleibt der TP dem Manager.
         if(risk <= 0.0) return(0.0);
         tp = (dir > 0) ? entry + risk * InpRiskReward : entry - risk * InpRiskReward;
         break;
      case ETP_ATR:
        {
         double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, 1);
         if(atr <= 0.0) atr = InpTpFixedPips * g_pip;
         tp = (dir > 0) ? entry + atr * InpAtrTpMult : entry - atr * InpAtrTpMult;
         break;
        }
      case ETP_FIXED:
         tp = (dir > 0) ? entry + InpTpFixedPips * g_pip : entry - InpTpFixedPips * g_pip;
         break;
     }

   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   if(minDist <= 0.0) minDist = 2 * Point;
   if(dir > 0 && tp - entry < minDist) tp = entry + minDist;
   if(dir < 0 && entry - tp < minDist) tp = entry - minDist;

   return(NormalizeDouble(tp, g_digits));
  }

//--- KAMIKAZE (neu in v17): sehr hohes Risiko mit festem Spielkapital je Monat oder Tag.
//--- NUR FUER DEMO UND TESTS. In der Vorgabe ist alles AUS, dann handelt der EA genau wie v16.
enum ENUM_KZ_PERIOD
  {
   KZ_MONTH = 0, // 0 - Monat
   KZ_DAY   = 1  // 1 - Tag
  };
input string         Note_KZ         = "  ===== 60. KAMIKAZE - NUR DEMO UND TESTS =====  "; // ------------------------------
input double         KZ_Capital      = 0.0;      // [KAMIKAZE] Spielkapital je Periode (0 = aus, ganzes Konto)
input ENUM_KZ_PERIOD KZ_Period       = KZ_MONTH; // [KAMIKAZE] Periode: Monat oder Tag
input bool           KZ_StopActive   = false;    // [KAMIKAZE] Crash-Stopp: Pause bis zur naechsten Periode?
input double         KZ_StopBelowPct = 20.0;     // [KAMIKAZE] Crash-Stopp unter so viel % des Periodenstarts
input double         KZ_TargetPct    = 0.0;      // [KAMIKAZE] Periodenziel in %: danach Pause (0 = aus)
input bool           KZ_Martingale   = false;    // [KAMIKAZE] Risiko nach Verlust erhoehen? (nur Lot-Modus 1)
input double         KZ_MgFactor     = 2.0;      // [KAMIKAZE] Faktor je Verlust in Folge
input int            KZ_MgSteps      = 3;        // [KAMIKAZE] Hoechste Zahl der Stufen (3 = bis x8)
input double         KZ_MaxLots      = 0.0;      // [KAMIKAZE] Lot-Obergrenze (0 = aus)

datetime g_kzStart   = 0;      // Beginn der laufenden Periode
double   g_kzBalance = 0.0;    // Kontostand zu Periodenbeginn
bool     g_kzBlocked = false;
string   g_kzReason  = "";
int      g_kzCutMargin = 0, g_kzCutMax = 0, g_kzMinUp = 0;   // wie oft Lots gekuerzt / angehoben

bool KzActive() { return(KZ_Capital > 0.0 || KZ_StopActive || KZ_TargetPct > 0.0); }

datetime KzPeriodStart(const datetime t)
  {
   MqlDateTime dt; TimeToStruct(t, dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   if(KZ_Period == KZ_MONTH) dt.day = 1;
   return(StructToTime(dt));
  }

//--- Periodenkapital zu Beginn: Spielkapital, oder der Kontostand, wenn der kleiner ist
double KzRef()
  {
   if(KZ_Capital > 0.0 && g_kzBalance > KZ_Capital) return(KZ_Capital);
   return(g_kzBalance);
  }

//--- Spielkapital plus Ergebnis der laufenden Periode (geschlossene Trades)
double KzCapital() { return(KzRef() + AccountBalance() - g_kzBalance); }

string KzGv(const string what) { return("8EMATC_KZ_" + IntegerToString(InpMagic) + "_" + _Symbol + "_" + what); }

//--- Periodenwechsel und Grenzen pruefen: bei jedem Tick und vor jedem Einstieg
void KzUpdate()
  {
   if(!KzActive()) return;
   datetime ps = KzPeriodStart(TimeCurrent());
   if(ps != g_kzStart)
     {
      g_kzStart   = ps;
      g_kzBalance = AccountBalance();
      g_kzBlocked = false;
      g_kzReason  = "";
      if(!IsTesting())
        {
         //--- Neustart in derselben Periode: gespeicherten Stand weiterverwenden
         if(GlobalVariableCheck(KzGv("Start")) && (datetime)GlobalVariableGet(KzGv("Start")) == ps)
            g_kzBalance = GlobalVariableGet(KzGv("Balance"));
         else
           {
            GlobalVariableSet(KzGv("Start"), (double)ps);
            GlobalVariableSet(KzGv("Balance"), g_kzBalance);
           }
        }
      if(KZ_Period == KZ_MONTH)
         Print("KZ-PERIODE ", TimeToString(ps, TIME_DATE), " Kontostand ", DoubleToString(g_kzBalance, 2), " Spielkapital ", DoubleToString(KzRef(), 2));
     }
   if(g_kzBlocked) return;
   double ref = KzRef(), cur = KzCapital();
   if(ref <= 0.0) return;
   if(KZ_StopActive && KZ_StopBelowPct > 0.0 && cur < ref * KZ_StopBelowPct / 100.0)
     { g_kzBlocked = true; g_kzReason = "Crash-Stopp"; }
   else if(KZ_TargetPct > 0.0 && cur >= ref * (1.0 + KZ_TargetPct / 100.0))
     { g_kzBlocked = true; g_kzReason = "Periodenziel erreicht"; }
   if(g_kzBlocked)
      Print("KZ-STOPP ", g_kzReason, " ", TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES), " Periodenkapital ", DoubleToString(cur, 2));
  }

//--- Verluste in Folge (eigene Trades seit dem letzten Gewinn), auch ueber den Periodenwechsel hinweg
int KzLossStreak()
  {
   datetime lastWin = 0; int lastWinTicket = 0;
   for(int i = OrdersHistoryTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderType() > OP_SELL || OrderSymbol() != _Symbol || OrderMagicNumber() != InpMagic) continue;
      if(OrderProfit() + OrderSwap() + OrderCommission() <= 0.0) continue;
      if(OrderCloseTime() > lastWin || (OrderCloseTime() == lastWin && OrderTicket() > lastWinTicket))
        { lastWin = OrderCloseTime(); lastWinTicket = OrderTicket(); }
     }
   int n = 0;
   for(int k = OrdersHistoryTotal() - 1; k >= 0; k--)
     {
      if(!OrderSelect(k, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderType() > OP_SELL || OrderSymbol() != _Symbol || OrderMagicNumber() != InpMagic) continue;
      if(OrderProfit() + OrderSwap() + OrderCommission() >= 0.0) continue;
      if(OrderCloseTime() > lastWin || (OrderCloseTime() == lastWin && OrderTicket() > lastWinTicket)) n++;
     }
   return(n);
  }

//--- Geldbetrag, den der naechste Trade riskieren darf (Lot-Modus 1)
double KzRiskMoney()
  {
   double base = (KZ_Capital > 0.0) ? MathMax(KzCapital(), 0.0) : AccountBalance();
   double mult = 1.0;
   if(KZ_Martingale && KZ_MgFactor > 0.0)
      mult = MathPow(KZ_MgFactor, MathMin(KzLossStreak(), MathMax(KZ_MgSteps, 0)));
   return(base * InpRiskPercent / 100.0 * mult);
  }

//--- Obergrenze und Margin: gerechnet wird nur mit dem Periodenkapital, die Reserve zaehlt nicht mit.
double KzLimitLots(double lots)
  {
   if(KZ_MaxLots > 0.0 && lots > KZ_MaxLots)
     {
      g_kzCutMax++;
      Print("KZ-MAXLOT ", DoubleToString(lots, 2), " -> ", DoubleToString(KZ_MaxLots, 2));
      lots = KZ_MaxLots;
     }
   if(KZ_Capital > 0.0)
     {
      double perLot = MarketInfo(_Symbol, MODE_MARGINREQUIRED);
      double freeCap = KzCapital() + (AccountEquity() - AccountBalance()) - AccountMargin();
      double maxByMargin = (perLot > 0.0) ? MathMax(freeCap, 0.0) * 0.95 / perLot : lots;
      if(lots > maxByMargin)
        {
         g_kzCutMargin++;
         Print("KZ-MARGIN ", DoubleToString(lots, 2), " -> ", DoubleToString(maxByMargin, 2), " Kapital ", DoubleToString(KzCapital(), 2));
         lots = maxByMargin;
         if(lots < MarketInfo(_Symbol, MODE_MINLOT)) return(0.0);
        }
      if(lots < MarketInfo(_Symbol, MODE_MINLOT)) { g_kzMinUp++; Print("KZ-MINLOT ", DoubleToString(lots, 4)); }
     }
   return(lots);
  }

//+------------------------------------------------------------------+
//| MARKTPHASE (neu in v18)                                           |
//|                                                                   |
//| Fragt nicht nach der Richtung, sondern ob der Markt LAEUFT oder    |
//| PENDELT. Bis zu drei Messungen, verknuepft mit UND oder ODER.      |
//| Sperrt nur neue Einstiege, offene Trades bleiben unberuehrt.       |
//| Gilt auch im Roh-Modus. In der Vorgabe AUS: dann wie v17.          |
//|                                                                   |
//| Uebliche Schwellen: ADX 20-25 | Choppiness 38.2 / 61.8 |           |
//| Kaufman 30-50 | R-Quadrat 30-60 | ATR-Verh. 100 | Var.-Verh. 100   |
//| Gerechnet wird nur mit geschlossenen Kerzen, einmal je Kerze.      |
//| Vorlage: WealthWarriors V.50, Filter 14.                           |
//+------------------------------------------------------------------+
enum ENUM_PHASE_METHOD
  {
   PM_KEINE     = 0,  // 0 - keine (diese Messung aus)
   PM_ADX       = 1,  // 1 - ADX Trendstaerke (Wilder)
   PM_CHOP      = 2,  // 2 - Choppiness Index (hoch = seitwaerts)
   PM_ER        = 3,  // 3 - Effizienz-Verhaeltnis (Kaufman, 0-100)
   PM_R2        = 4,  // 4 - R-Quadrat der Regression (0-100)
   PM_ATRVERH   = 5,  // 5 - ATR kurz gegen ATR lang in %
   PM_BBBREITE  = 6,  // 6 - Bollinger-Bandbreite in % vom Kurs
   PM_KANAL     = 7,  // 7 - Kanalbreite (Hoch-Tief) in ATR
   PM_AUTOKORR  = 8,  // 8 - Autokorrelation der Kursschritte (-100 bis +100)
   PM_VARVERH   = 9,  // 9 - Varianz-Verhaeltnis in % (Hurst-Verwandter)
   PM_STEIGUNG  = 10  // 10 - Steigung der Regression in % ATR je Kerze
  };
enum ENUM_PHASE_CMP
  {
   PV_MEHR    = 1, // 1 - Messwert MEHR als die Schwelle
   PV_WENIGER = 2  // 2 - Messwert WENIGER als die Schwelle
  };
enum ENUM_PHASE_LINK
  {
   PL_UND  = 1, // 1 - UND: alle benutzten Messungen muessen passen
   PL_ODER = 2  // 2 - ODER: eine passende Messung reicht
  };
enum ENUM_PHASE_TF
  {
   PHTF_CHART = 0,    // 0 - Chart-Timeframe
   PHTF_M1    = 1,    // 1 - M1
   PHTF_M5    = 5,    // 5 - M5
   PHTF_M15   = 15,   // 15 - M15
   PHTF_M30   = 30,   // 30 - M30
   PHTF_H1    = 60,   // 60 - H1
   PHTF_H4    = 240,  // 240 - H4
   PHTF_D1    = 1440, // 1440 - D1
   PHTF_W1    = 10080 // 10080 - W1
  };
input string          Note_Phase       = "  ===== 61. MARKTPHASE - TREND ODER SEITWAERTS =====  "; // ------------------------------
input bool            Phase_Active     = false;  // [PHASE] Master-Schalter: Marktphasen-Filter anwenden?
input ENUM_PHASE_LINK Phase_Link       = PL_UND; // [PHASE] Mehrere Messungen verknuepfen mit
input bool            Phase_UseRank    = false;  // [PHASE] Schwelle als RANG? (80 = nur die obersten 20 % der letzten Kerzen)
input int             Phase_RankWindow = 200;    // [PHASE] Nur bei Rang: Zahl der Vergleichskerzen (20-500)
input int             Phase_LongFactor = 4;      // [PHASE] Methode 5: langer ATR = Periode x Faktor | Methode 9: Schrittweite k (2-20)
input int             Phase_AtrPeriod  = 14;     // [PHASE] Methode 7 und 10: Periode des ATR
input bool            Phase_NoDataBlocks = false; // [PHASE] Einstiege sperren, wenn Kerzen fuer die Messung fehlen?
input ENUM_PHASE_METHOD Phase1_Method = PM_ADX; // [PHASE] Messung 1: Methode (0 = diese Messung aus)
input ENUM_PHASE_TF     Phase1_TF     = PHTF_CHART; // [PHASE] Messung 1: Timeframe (0 = wie der Chart)
input int               Phase1_Period = 14; // [PHASE] Messung 1: Periode in Kerzen
input ENUM_PHASE_CMP    Phase1_Compare = PV_MEHR; // [PHASE] Messung 1: Messwert MEHR oder WENIGER als die Schwelle verlangen?
input double            Phase1_Limit  = 22.0; // [PHASE] Messung 1: Schwelle (bei Rang: 0-100)
input ENUM_PHASE_METHOD Phase2_Method = PM_KEINE; // [PHASE] Messung 2: Methode (0 = diese Messung aus)
input ENUM_PHASE_TF     Phase2_TF     = PHTF_CHART; // [PHASE] Messung 2: Timeframe (0 = wie der Chart)
input int               Phase2_Period = 14; // [PHASE] Messung 2: Periode in Kerzen
input ENUM_PHASE_CMP    Phase2_Compare = PV_WENIGER; // [PHASE] Messung 2: Messwert MEHR oder WENIGER als die Schwelle verlangen?
input double            Phase2_Limit  = 61.8; // [PHASE] Messung 2: Schwelle (bei Rang: 0-100)
input ENUM_PHASE_METHOD Phase3_Method = PM_KEINE; // [PHASE] Messung 3: Methode (0 = diese Messung aus)
input ENUM_PHASE_TF     Phase3_TF     = PHTF_CHART; // [PHASE] Messung 3: Timeframe (0 = wie der Chart)
input int               Phase3_Period = 30; // [PHASE] Messung 3: Periode in Kerzen
input ENUM_PHASE_CMP    Phase3_Compare = PV_MEHR; // [PHASE] Messung 3: Messwert MEHR oder WENIGER als die Schwelle verlangen?
input double            Phase3_Limit  = 30.0; // [PHASE] Messung 3: Schwelle (bei Rang: 0-100)
input bool   Show_DbPhase  = true;                    // [PHASE] Zeile in der Filter-Uebersicht zeigen?
input string Text_DbFilter8 = "8-Marktphase";         // [PHASE] Name dieser Zeile
input string Text_DbPhaseNoData = "keine Daten";      // [PHASE] Text wenn die Kerzen fehlen

datetime g_phTime[3]  = {0, 0, 0};
double   g_phValue[3] = {0.0, 0.0, 0.0};
double   g_phLimit[3] = {0.0, 0.0, 0.0};
bool     g_phOk[3]    = {false, false, false};
bool     g_phNoData   = false;
string   g_phReason   = "";
int      g_phBlocked  = 0;      // wie viele Einstiegsversuche gesperrt wurden

//--- Hoechstes Hoch / tiefstes Tief von n Kerzen ab Schicht ab.
double PhaseHoch(int tf, int ab, int n)
  {
   double h = iHigh(_Symbol, tf, ab);
   for(int i = ab + 1; i < ab + n; i++)
     {
      double x = iHigh(_Symbol, tf, i);
      if(x > h) h = x;
     }
   return h;
  }

double PhaseTief(int tf, int ab, int n)
  {
   double l = iLow(_Symbol, tf, ab);
   for(int i = ab + 1; i < ab + n; i++)
     {
      double x = iLow(_Symbol, tf, i);
      if(x > 0.0 && x < l) l = x;
     }
   return l;
  }

//--- Methode 2: Choppiness Index. 100 * log(Summe der echten Spannen /
//--- Gesamtspanne) / log(n). Viel Weg auf wenig Strecke = hoher Wert.
bool PhaseChop(int tf, int ab, int n, double &wert)
  {
   double summe = 0.0;
   for(int i = ab; i < ab + n; i++)
     {
      double h = iHigh(_Symbol, tf, i), l = iLow(_Symbol, tf, i), cv = iClose(_Symbol, tf, i + 1);
      if(h <= 0.0 || cv <= 0.0) return false;
      summe += MathMax(h, cv) - MathMin(l, cv);
     }
   double spanne = PhaseHoch(tf, ab, n) - PhaseTief(tf, ab, n);
   if(spanne <= 0.0 || summe <= 0.0 || n < 2) return false;
   wert = 100.0 * MathLog(summe / spanne) / MathLog((double)n);
   return true;
  }

//--- Methode 3: Kaufman-Effizienz. Netto-Strecke gegen zurueckgelegten Weg.
bool PhaseER(int tf, int ab, int n, double &wert)
  {
   double a = iClose(_Symbol, tf, ab), b = iClose(_Symbol, tf, ab + n);
   if(a <= 0.0 || b <= 0.0) return false;
   double weg = 0.0;
   for(int i = ab; i < ab + n; i++)
      weg += MathAbs(iClose(_Symbol, tf, i) - iClose(_Symbol, tf, i + 1));
   if(weg <= 0.0) return false;
   wert = 100.0 * MathAbs(a - b) / weg;
   return true;
  }

//--- Regressionsgerade durch n Schlusskurse: R-Quadrat in % und Steigung
//--- je Kerze in Kurspunkten. x laeuft von alt nach neu, das Vorzeichen
//--- der Steigung ist also die Trendrichtung.
bool PhaseRegression(int tf, int ab, int n, double &r2, double &steigung)
  {
   if(n < 3) return false;
   double sx = 0.0, sy = 0.0, sxx = 0.0, sxy = 0.0, syy = 0.0;
   for(int k = 0; k < n; k++)
     {
      double x = (double)k;
      double y = iClose(_Symbol, tf, ab + n - 1 - k);
      if(y <= 0.0) return false;
      sx += x; sy += y; sxx += x * x; sxy += x * y; syy += y * y;
     }
   double nn = (double)n;
   double nenX = nn * sxx - sx * sx;
   if(nenX <= 0.0) return false;
   steigung = (nn * sxy - sx * sy) / nenX;
   double nenY = nn * syy - sy * sy;
   if(nenY <= 0.0) { r2 = 0.0; return true; }     // waagerechte Linie
   double r = (nn * sxy - sx * sy) / MathSqrt(nenX * nenY);
   r2 = 100.0 * r * r;
   return true;
  }

//--- Methode 8: Autokorrelation der Kursschritte, -100 bis +100.
//--- Plus = auf einen Schritt folgt meist ein gleichgerichteter (Trend),
//--- Minus = es folgt meist ein Gegenschritt (Pendeln).
bool PhaseAutokorr(int tf, int ab, int n, double &wert)
  {
   double sx = 0.0, sy = 0.0, sxx = 0.0, syy = 0.0, sxy = 0.0;
   int m = 0;
   for(int i = ab; i < ab + n; i++)
     {
      double c0 = iClose(_Symbol, tf, i), c1 = iClose(_Symbol, tf, i + 1), c2 = iClose(_Symbol, tf, i + 2);
      if(c0 <= 0.0 || c1 <= 0.0 || c2 <= 0.0) return false;
      double a = c0 - c1, b = c1 - c2;
      sx += a; sy += b; sxx += a * a; syy += b * b; sxy += a * b;
      m++;
     }
   if(m < 5) return false;
   double mm = (double)m;
   double nen = (mm * sxx - sx * sx) * (mm * syy - sy * sy);
   if(nen <= 0.0) return false;
   wert = 100.0 * (mm * sxy - sx * sy) / MathSqrt(nen);
   return true;
  }

//--- Methode 9: Varianz-Verhaeltnis nach Lo/MacKinlay. Streuung der
//--- k-Kerzen-Schritte gegen die k-fache Streuung der Ein-Kerzen-Schritte.
//--- Ueber 100 % laeuft der Markt, unter 100 % holt er sich zurueck.
bool PhaseVarVerh(int tf, int ab, int n, int k, double &wert)
  {
   if(k < 2) k = 2;
   if(n < k + 5) return false;
   double s1 = 0.0, q1 = 0.0, sk = 0.0, qk = 0.0;
   for(int i = ab; i < ab + n; i++)
     {
      double c0 = iClose(_Symbol, tf, i), c1 = iClose(_Symbol, tf, i + 1), ck = iClose(_Symbol, tf, i + k);
      if(c0 <= 0.0 || c1 <= 0.0 || ck <= 0.0) return false;
      double r1 = c0 - c1, rk = c0 - ck;
      s1 += r1; q1 += r1 * r1;
      sk += rk; qk += rk * rk;
     }
   double nn = (double)n;
   double var1 = (q1 - s1 * s1 / nn) / (nn - 1.0);
   double vark = (qk - sk * sk / nn) / (nn - 1.0);
   if(var1 <= 0.0) return false;
   wert = 100.0 * vark / ((double)k * var1);
   return true;
  }

//--- Wieviele Kerzen die Methode braucht. Ohne das wuerde eine Methode,
//--- die mit 30 Kerzen auskommt, an der Geschichte fuer eine andere
//--- scheitern.
int PhaseBraucht(ENUM_PHASE_METHOD m, int n, int fak, int ab)
  {
   switch(m)
     {
      case PM_ADX:      return ab + 2 * n + 5;
      case PM_ATRVERH:  return ab + n * fak + 5;
      case PM_VARVERH:  return ab + n + fak + 5;
      case PM_AUTOKORR: return ab + n + 5;
     }
   return ab + n + 5;
  }

//--- EIN Messwert einer Methode, Schicht ab (1 = letzte geschlossene
//--- Kerze). false = nicht messbar, dann sperrt der Filter nicht wegen
//--- fehlender Daten, sondern meldet es.
bool PhaseMessung(ENUM_PHASE_METHOD m, int tf, int per, int ab, double &wert)
  {
   wert = 0.0;
   int n = per; if(n < 3) n = 14;
   int fak = Phase_LongFactor; if(fak < 2) fak = 2; if(fak > 20) fak = 20;
   int atrP = Phase_AtrPeriod; if(atrP < 2) atrP = 14;
   if(iBars(_Symbol, tf) < PhaseBraucht(m, n, fak, ab)) return false;
   double r2 = 0.0, steig = 0.0;
   switch(m)
     {
      case PM_ADX:
        {
         wert = iADX(_Symbol, tf, n, PRICE_CLOSE, MODE_MAIN, ab);
         return (wert > 0.0);
        }
      case PM_CHOP:  return PhaseChop(tf, ab, n, wert);
      case PM_ER:    return PhaseER(tf, ab, n, wert);
      case PM_R2:
        {
         if(!PhaseRegression(tf, ab, n, r2, steig)) return false;
         wert = r2; return true;
        }
      case PM_ATRVERH:
        {
         double ak = iATR(_Symbol, tf, n, ab);
         double al = iATR(_Symbol, tf, n * fak, ab);
         if(ak <= 0.0 || al <= 0.0) return false;
         wert = 100.0 * ak / al; return true;
        }
      case PM_BBBREITE:
        {
         double ma = iMA(_Symbol, tf, n, 0, MODE_SMA, PRICE_CLOSE, ab);
         double sd = iStdDev(_Symbol, tf, n, 0, MODE_SMA, PRICE_CLOSE, ab);
         if(ma <= 0.0 || sd <= 0.0) return false;
         wert = 100.0 * 4.0 * sd / ma; return true;      // (oben - unten) / Mitte
        }
      case PM_KANAL:
        {
         double atr = iATR(_Symbol, tf, atrP, ab);
         double sp  = PhaseHoch(tf, ab, n) - PhaseTief(tf, ab, n);
         if(atr <= 0.0 || sp <= 0.0) return false;
         wert = sp / atr; return true;
        }
      case PM_AUTOKORR: return PhaseAutokorr(tf, ab, n, wert);
      case PM_VARVERH:  return PhaseVarVerh(tf, ab, n, fak, wert);
      case PM_STEIGUNG:
        {
         double atr2 = iATR(_Symbol, tf, atrP, ab);
         if(atr2 <= 0.0) return false;
         if(!PhaseRegression(tf, ab, n, r2, steig)) return false;
         wert = 100.0 * MathAbs(steig) / atr2; return true;
        }
     }
   return false;
  }

//--- Die Schwelle als Rang: der Wert, unter dem p Prozent der letzten
//--- Kerzen lagen. Eigene Messung je Kerze, darum nur einmal je Kerze
//--- aufgerufen.
bool PhaseRang(ENUM_PHASE_METHOD m, int tf, int per, double p, double &schwelle)
  {
   int w = Phase_RankWindow;
   if(w < 20) w = 20;
   if(w > 500) w = 500;
   double liste[];
   ArrayResize(liste, w);
   int z = 0;
   for(int ab = 1; ab <= w; ab++)
     {
      double v = 0.0;
      if(PhaseMessung(m, tf, per, ab, v)) { liste[z] = v; z++; }
     }
   if(z < 20) return false;
   ArrayResize(liste, z);
   ArraySort(liste, WHOLE_ARRAY, 0, MODE_ASCEND);
   if(p < 0.0)   p = 0.0;
   if(p > 100.0) p = 100.0;
   int idx = (int)MathRound((p / 100.0) * (double)(z - 1));
   if(idx < 0)  idx = 0;
   if(idx >= z) idx = z - 1;
   schwelle = liste[idx];
   return true;
  }

//--- Kurzname einer Methode fuer das Dashboard.
string PhaseName(ENUM_PHASE_METHOD m)
  {
   switch(m)
     {
      case PM_ADX:      return "ADX";
      case PM_CHOP:     return "Choppiness";
      case PM_ER:       return "Effizienz";
      case PM_R2:       return "R-Quadrat";
      case PM_ATRVERH:  return "ATR-Verh.";
      case PM_BBBREITE: return "BB-Breite";
      case PM_KANAL:    return "Kanal/ATR";
      case PM_AUTOKORR: return "Autokorr.";
      case PM_VARVERH:  return "Varianz-Verh.";
      case PM_STEIGUNG: return "Steigung/ATR";
     }
   return "keine";
  }

//--- Eine Messung pruefen. Gerechnet wird einmal je Kerze, dann gemerkt.
bool PhaseTestOk(const int nr, const ENUM_PHASE_METHOD m, const ENUM_PHASE_TF zeit, const int per,
                 const ENUM_PHASE_CMP cmp, const double limitIn, string &text)
  {
   int tf = (zeit == PHTF_CHART) ? _Period : (int)zeit;
   datetime jetzt = iTime(_Symbol, tf, 0);
   if(g_phTime[nr] != jetzt || jetzt == 0)
     {
      double v = 0.0, s = limitIn;
      bool ok = PhaseMessung(m, tf, per, 1, v);
      if(ok && Phase_UseRank) ok = PhaseRang(m, tf, per, limitIn, s);
      g_phOk[nr] = ok; g_phValue[nr] = v; g_phLimit[nr] = s; g_phTime[nr] = jetzt;
     }
   if(!g_phOk[nr])
     {
      g_phNoData = true;
      text = PhaseName(m) + " " + TfName(tf) + " nicht messbar";
      return(!Phase_NoDataBlocks);
     }
   text = PhaseName(m) + " " + TfName(tf) + " " + DoubleToString(g_phValue[nr], 1) +
          ((cmp == PV_MEHR) ? ", noetig >" : ", noetig <") + DoubleToString(g_phLimit[nr], 1);
   return((cmp == PV_MEHR) ? (g_phValue[nr] > g_phLimit[nr]) : (g_phValue[nr] < g_phLimit[nr]));
  }

//--- true = Einstieg erlaubt. Der Grund einer Sperre steht in g_phReason.
bool PhaseFilterOk()
  {
   g_phNoData = false; g_phReason = "";
   if(!Phase_Active) return(true);
   int used = 0, good = 0;
   string txt = "";
   for(int i = 0; i < 3; i++)
     {
      ENUM_PHASE_METHOD m = (i == 0) ? Phase1_Method : ((i == 1) ? Phase2_Method : Phase3_Method);
      if(m == PM_KEINE) continue;
      ENUM_PHASE_TF  z = (i == 0) ? Phase1_TF      : ((i == 1) ? Phase2_TF      : Phase3_TF);
      int            p = (i == 0) ? Phase1_Period  : ((i == 1) ? Phase2_Period  : Phase3_Period);
      ENUM_PHASE_CMP c = (i == 0) ? Phase1_Compare : ((i == 1) ? Phase2_Compare : Phase3_Compare);
      double         s = (i == 0) ? Phase1_Limit   : ((i == 1) ? Phase2_Limit   : Phase3_Limit);
      used++;
      if(PhaseTestOk(i, m, z, p, c, s, txt)) good++;
      else if(g_phReason == "") g_phReason = txt;
     }
   if(used == 0) return(true);
   bool ok = (Phase_Link == PL_ODER) ? (good > 0) : (good == used);
   if(ok) g_phReason = "";
   return(ok);
  }


//+------------------------------------------------------------------+
//| Positionsgroesse                                                 |
//| Bei Risiko-Modus ohne eigenen Einstiegs-SL wird der SL genommen,  |
//| den der Manager gleich setzen wird - sonst gaebe es keine Distanz,|
//| gegen die sich das Risiko rechnen liesse.                         |
//+------------------------------------------------------------------+
double ComputeLots(const int dir, const double entry, const double sl)
  {
   double lots = InpFixedLots;

   //--- Modus 3: die Lotgroesse kommt aus dem Martingale-Tracking. Steht
   //--- das Tracking aus oder liefert es 0, bleibt es bei der festen Lot-
   //--- groesse - lieber klein handeln als gar nicht.
   if(InpLotMode == LOT_MARTINGALE)
     {
      double mgLot = g_MG_NextLot;
      if(mgLot > 0.0) lots = mgLot;
      else if(MG_Active)
         Print("MARTINGALE: keine Lotgroesse aus der Stufen-Tabelle - es gilt die feste Lotgroesse.");
      return(NormalizeLots(lots, dir));
     }

   if(InpLotMode == LOT_RISK || InpLotMode == LOT_MONEY)
     {
      double tickValue = MarketInfo(_Symbol, MODE_TICKVALUE);
      double tickSize  = MarketInfo(_Symbol, MODE_TICKSIZE);
      double slDist    = MathAbs(entry - sl);

      if(sl <= 0.0)
        {
         double mgrPips = GetEffectiveInitialSLPips();
         if(mgrPips > 0.0) slDist = mgrPips * g_pip;
        }

      //--- Wie viel Geld darf dieser Trade kosten? Modus 1 rechnet den Betrag
      //--- aus dem Kontostand, Modus 2 nimmt den festen Betrag - alles danach
      //--- ist identisch.
      double riskMoney = (InpLotMode == LOT_RISK)
                         ? KzRiskMoney()
                         : InpRiskMoney;

      if(tickValue > 0.0 && tickSize > 0.0 && slDist > 0.0 && riskMoney > 0.0)
        {
         double lossPerLot = (slDist / tickSize) * tickValue;
         if(lossPerLot > 0.0)
            lots = riskMoney / lossPerLot;
        }
      else
        {
         Print("WARNUNG: kein SL-Abstand fuer die Risikorechnung - es gilt die feste Lotgroesse.");
         lots = InpFixedLots;
        }
     }

   if(KZ_MaxLots > 0.0 || KZ_Capital > 0.0)
     {
      lots = KzLimitLots(lots);
      if(lots <= 0.0) return(0.0);
     }
   return(NormalizeLots(lots, dir));
  }

double NormalizeLots(double lots, const int dir)
  {
   double minLot  = MarketInfo(_Symbol, MODE_MINLOT);
   double maxLot  = MarketInfo(_Symbol, MODE_MAXLOT);
   double lotStep = MarketInfo(_Symbol, MODE_LOTSTEP);

   if(lotStep <= 0.0) lotStep = 0.01;
   if(minLot  <= 0.0) minLot  = 0.01;
   if(maxLot  <= 0.0) maxLot  = 100.0;

   lots = MathFloor(lots / lotStep + 0.0000001) * lotStep;
   if(lots < minLot) lots = minLot;
   if(lots > maxLot) lots = maxLot;

   int lotDigits = 2;
   if(lotStep >= 1.0)      lotDigits = 0;
   else if(lotStep >= 0.1) lotDigits = 1;
   lots = NormalizeDouble(lots, lotDigits);

   int cmd   = (dir > 0) ? OP_BUY : OP_SELL;
   int guard = 0;
   while(lots >= minLot && guard < 200)
     {
      ResetLastError();
      double freeAfter = AccountFreeMarginCheck(_Symbol, cmd, lots);
      if(freeAfter > 0.0 && GetLastError() != 134)
         break;
      lots = NormalizeDouble(lots - lotStep, lotDigits);
      guard++;
     }

   if(lots < minLot) return(0.0);
   return(lots);
  }

//+------------------------------------------------------------------+
//| Order oeffnen                                                    |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Order-Kommentar aus den Bausteinen der Gruppe 15                 |
//|                                                                   |
//| Ist Comment_Custom aus, bleibt es beim Text aus Gruppe 1. Sonst   |
//| werden alle eingeschalteten Bausteine mit Comment_Sep verbunden   |
//| und auf Comment_MaxLen gekuerzt - MT4 kann nicht mehr als 31      |
//| Zeichen halten, der Rest faellt sonst beim Server weg.            |
//+------------------------------------------------------------------+
string BuildOrderComment(const int dir, const double entry, const double sl, const double tp)
  {
   if(!Comment_Custom) return(InpComment);

   string parts[9];
   int    n = 0;

   if(Comment_Name    != "") { parts[n] = Comment_Name;    n++; }
   if(Comment_Version != "") { parts[n] = Comment_Version; n++; }

   if(Comment_ShowSymbol)
     {
      //--- Leeres Kuerzel heisst: die ersten drei Zeichen des Chart-Symbols.
      string sym = Comment_Symbol;
      if(sym == "") sym = StringSubstr(_Symbol, 0, 3);
      if(sym != "") { parts[n] = sym; n++; }
     }

   if(Comment_ShowDir)
     { parts[n] = (dir > 0) ? Comment_DirLong : Comment_DirShort; n++; }

   if(Comment_ShowMagic)
     { parts[n] = IntegerToString(InpMagic); n++; }

   if(Comment_ShowPrice && entry > 0.0)
     { parts[n] = DoubleToString(entry, g_digits); n++; }

   //--- SL und TP nur, wenn der EA sie selbst eintraegt. Setzt sie erst der
   //--- Manager-Motor, gaebe es hier nichts zu schreiben ausser einer Null.
   if(Comment_ShowSLPips && sl > 0.0 && entry > 0.0 && g_pip > 0.0)
     { parts[n] = "SL" + DoubleToString(MathAbs(entry - sl) / g_pip, 0); n++; }

   if(Comment_ShowTPPips && tp > 0.0 && entry > 0.0 && g_pip > 0.0)
     { parts[n] = "TP" + DoubleToString(MathAbs(tp - entry) / g_pip, 0); n++; }

   if(Comment_Free != "") { parts[n] = Comment_Free; n++; }

   string res = "";
   for(int i = 0; i < n; i++)
     {
      if(i > 0) res = res + Comment_Sep;
      res = res + parts[i];
     }
   if(Comment_Wrap != "") res = Comment_Wrap + res + Comment_Wrap;

   int lim = (Comment_MaxLen > 0 && Comment_MaxLen < 31) ? Comment_MaxLen : 31;
   if(StringLen(res) > lim)
     {
      if(Comment_LogCut && TimeCurrent() - g_LastCommentWarn >= 300)
        {
         g_LastCommentWarn = TimeCurrent();
         Print("ORDER-KOMMENTAR: \"", res, "\" hat ", StringLen(res),
               " Zeichen und wird auf ", lim, " gekuerzt. Mehr haelt MT4 nicht.");
        }
      res = StringSubstr(res, 0, lim);
     }
   return(res);
  }

bool OpenTrade(const int dir)
  {
   RefreshRates();

   double entry = (dir > 0) ? Ask : Bid;
   double sl    = ComputeStopLoss(dir, entry);
   double tp    = ComputeTakeProfit(dir, entry, sl);
   double lots  = ComputeLots(dir, entry, sl);

   if(lots <= 0.0)
     {
      Print("FEHLER: Lotgroesse 0 - zu wenig freie Margin oder ungueltige Berechnung.");
      return(false);
     }

   double slPips = (sl > 0.0) ? MathAbs(entry - sl) / g_pip : 0.0;

   int   cmd = (dir > 0) ? OP_BUY : OP_SELL;
   color clr = (dir > 0) ? InpArrowColorBuy : InpArrowColorSell;

   for(int attempt = 0; attempt < 3; attempt++)
     {
      RefreshRates();
      entry = (dir > 0) ? Ask : Bid;
      string ocomment = BuildOrderComment(dir, entry, sl, tp);

      int ticket = OrderSend(_Symbol, cmd, lots, NormalizeDouble(entry, g_digits),
                             InpSlippage,
                             (sl > 0.0 ? NormalizeDouble(sl, g_digits) : 0.0),
                             (tp > 0.0 ? NormalizeDouble(tp, g_digits) : 0.0),
                             ocomment, InpMagic, 0, clr);

      if(ticket > 0)
        {
         if(dir > 0) g_cntTradeLong++; else g_cntTradeShort++;
         //--- Einen Satz Level am Einstieg festnageln, der stehen bleibt.
         //--- Anker ist die Setup-Kerze, sonst die laufende.
         datetime hkey = SlotTime(SLOT_SIGNAL, g_setupBar);
         if(hkey <= 0) hkey = iTime(_Symbol, PERIOD_CURRENT, 0);
         DrawHistorySet(dir, entry, sl, hkey);
         PrintFormat("TRADE OPEN #%d %s %.2f Lots @ %s | SL %s%s | TP %s | Setup: %s",
                     ticket, (dir > 0 ? "BUY" : "SELL"), lots,
                     DoubleToString(entry, g_digits),
                     (sl > 0.0 ? DoubleToString(sl, g_digits) : "Manager setzt"),
                     (sl > 0.0 ? " (" + DoubleToString(slPips, 1) + " Pips)" : ""),
                     (tp > 0.0 ? DoubleToString(tp, g_digits) : "Manager setzt"),
                     g_lastPattern);
         return(true);
        }

      int err = GetLastError();
      PrintFormat("OrderSend Fehler %d (Versuch %d/3)", err, attempt + 1);
      if(err == 130 || err == 131 || err == 133 || err == 134) break;
      Sleep(300);
     }

   return(false);
  }
void DrawSignalArrow(const int dir, const int bar, const string patName)
  {
   if(!InpDrawEntryArrows) return;
   if(bar < 0 || bar >= g_bars[SLOT_SIGNAL]) return;

   datetime t   = g_time[SLOT_SIGNAL][bar];
   double   off = InpArrowOffsetPips * g_pip;
   double   px  = (dir > 0) ? g_low[0][bar] - off : g_high[0][bar] + off;

   string name = ARROW_PREFIX + "A" + IntegerToString((int)t) + (dir > 0 ? "B" : "S");
   if(ObjectFind(0, name) < 0)
     {
      if(ObjectCreate(0, name, OBJ_ARROW, 0, t, px))
        {
         ObjectSetInteger(0, name, OBJPROP_ARROWCODE, dir > 0 ? 233 : 234);
         ObjectSetInteger(0, name, OBJPROP_COLOR, dir > 0 ? InpArrowColorBuy : InpArrowColorSell);
         ObjectSetInteger(0, name, OBJPROP_WIDTH, MathMax(1, MathMin(5, InpArrowSize)));
         ObjectSetInteger(0, name, OBJPROP_ANCHOR, dir > 0 ? ANCHOR_TOP : ANCHOR_BOTTOM);
         ObjectSetInteger(0, name, OBJPROP_BACK, false);
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
        }
     }

   if(!InpDrawPatterns || patName == "") return;

   string tname = ARROW_PREFIX + "T" + IntegerToString((int)t) + (dir > 0 ? "B" : "S");
   double tpx   = (dir > 0) ? px - off * 2.0 : px + off * 2.0;
   if(ObjectFind(0, tname) < 0)
     {
      if(ObjectCreate(0, tname, OBJ_TEXT, 0, t, tpx))
        {
         ObjectSetString (0, tname, OBJPROP_TEXT, patName);
         ObjectSetString (0, tname, OBJPROP_FONT, "Arial");
         ObjectSetInteger(0, tname, OBJPROP_FONTSIZE, MathMax(6, InpPatternFontSize));
         ObjectSetInteger(0, tname, OBJPROP_COLOR, dir > 0 ? InpArrowColorBuy : InpArrowColorSell);
         ObjectSetInteger(0, tname, OBJPROP_ANCHOR, dir > 0 ? ANCHOR_UPPER : ANCHOR_LOWER);
         ObjectSetInteger(0, tname, OBJPROP_SELECTABLE, false);
        }
     }
  }


//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   CHART-LINIEN: ENTRY / SL / TP / R-LEVEL                        #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

void LineMark(const string id) { g_lineUsed = g_lineUsed + "|" + id + "|"; }

//--- Raeumt nur den LIVE-Satz auf. Die stehengebliebenen Saetze tragen ein
//--- "H" vor der Ankerzeit und bleiben davon unberuehrt.
void LinesSweep()
  {
   string pre  = LINE_PREFIX + "L_";
   int    plen = StringLen(pre);
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, pre) != 0) continue;
      string id = StringSubstr(n, plen);
      //--- Beschriftungen haengen ein "_T" hinten an.
      int tp = StringLen(id) - 2;
      if(tp > 0 && StringSubstr(id, tp) == "_T") id = StringSubstr(id, 0, tp);
      if(StringFind(g_lineUsed, "|" + id + "|") < 0) ObjectDelete(0, n);
     }
  }

void LinesClear() { g_lineUsed = ""; LinesSweep(); }

//--- Eine waagerechte Strecke plus Beschriftung am rechten Ende.
//--- base ist der vollstaendige Objektname ohne das "_T" der Beschriftung.
void DrawLineObj(const string base, const double price, const color col,
                 const ENUM_LINE_STYLE style, const int width, const string label,
                 const datetime t1, const datetime t2)
  {
   if(price <= 0.0) return;

   if(ObjectFind(0, base) < 0)
      ObjectCreate(0, base, OBJ_TREND, 0, t1, price, t2, price);
   ObjectMove(0, base, 0, t1, price);
   ObjectMove(0, base, 1, t2, price);
   ObjectSetInteger(0, base, OBJPROP_COLOR,      col);
   ObjectSetInteger(0, base, OBJPROP_STYLE,      style);
   ObjectSetInteger(0, base, OBJPROP_WIDTH,      MathMax(1, MathMin(5, width)));
   ObjectSetInteger(0, base, OBJPROP_RAY_RIGHT,  false);
   ObjectSetInteger(0, base, OBJPROP_BACK,       false);
   ObjectSetInteger(0, base, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, base, OBJPROP_HIDDEN,     true);

   if(label == "") return;
   string tn = base + "_T";
   if(ObjectFind(0, tn) < 0)
      ObjectCreate(0, tn, OBJ_TEXT, 0, t2, price);
   ObjectMove(0, tn, 0, t2, price);
   ObjectSetString (0, tn, OBJPROP_TEXT,     " " + label);
   ObjectSetString (0, tn, OBJPROP_FONT,     Lines_Font);
   ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, MathMax(6, Lines_FontSize));
   ObjectSetInteger(0, tn, OBJPROP_COLOR,    col);
   ObjectSetInteger(0, tn, OBJPROP_ANCHOR,   ANCHOR_LEFT);
   ObjectSetInteger(0, tn, OBJPROP_BACK,     false);
   ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, tn, OBJPROP_HIDDEN,   true);
  }

//--- Eine Linie des LIVE-Satzes: wird gemerkt, damit sie beim naechsten
//--- Durchgang nicht weggeraeumt wird.
void DrawOneLine(const string id, const double price, const color col,
                 const ENUM_LINE_STYLE style, const string label,
                 const datetime t1, const datetime t2)
  {
   if(price <= 0.0) return;
   DrawLineObj(LINE_PREFIX + "L_" + id, price, col, style, Lines_Width, label, t1, t2);
   LineMark(id);
  }

//+------------------------------------------------------------------+
//| Stehengebliebene Saetze                                           |
//+------------------------------------------------------------------+
string HistPrefix(const datetime key)
  { return(LINE_PREFIX + "H" + IntegerToString((int)key) + "_"); }

void HistDeleteSet(const datetime key)
  {
   string pre = HistPrefix(key);
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, pre) == 0) ObjectDelete(0, n);
     }
  }

bool HistHasSet(const datetime key)
  {
   for(int i = 0; i < g_lineSetN; i++)
      if(g_lineSet[i] == key) return(true);
   return(false);
  }

//--- Neuen Satz eintragen und den aeltesten wegwerfen, sobald es mehr als
//--- Lines_MaxSets sind. Ohne Deckel wuerde der Chart mit der Zeit zulaufen.
void HistRegister(const datetime key)
  {
   if(HistHasSet(key)) return;
   if(g_lineSetN < LINE_MAX_SETS) { g_lineSet[g_lineSetN] = key; g_lineSetN++; }

   int limit = (Lines_MaxSets > 0) ? Lines_MaxSets : LINE_MAX_SETS;
   if(limit > LINE_MAX_SETS) limit = LINE_MAX_SETS;

   while(g_lineSetN > limit)
     {
      HistDeleteSet(g_lineSet[0]);
      for(int k = 1; k < g_lineSetN; k++) g_lineSet[k - 1] = g_lineSet[k];
      g_lineSetN--;
     }
  }

//--- Nach einem Timeframe- oder Symbolwechsel startet der EA neu, die
//--- Objekte auf dem Chart bleiben aber stehen. Ohne diesen Abgleich waeren
//--- sie Waisen: die Registry waere leer und niemand raeumte sie je weg.
void HistRebuildRegistry()
  {
   g_lineSetN = 0;
   string pre  = LINE_PREFIX + "H";
   int    plen = StringLen(pre);

   for(int i = 0; i < ObjectsTotal(0, -1, -1); i++)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, pre) != 0) continue;
      int us = StringFind(n, "_", plen);
      if(us <= plen) continue;
      datetime key = (datetime)StringToInteger(StringSubstr(n, plen, us - plen));
      if(key <= 0 || HistHasSet(key)) continue;
      if(g_lineSetN >= LINE_MAX_SETS) break;
      g_lineSet[g_lineSetN] = key;
      g_lineSetN++;
     }

   //--- aelteste zuerst, damit HistRegister spaeter richtig herum wegwirft
   for(int a = 0; a < g_lineSetN - 1; a++)
      for(int b = a + 1; b < g_lineSetN; b++)
         if(g_lineSet[b] < g_lineSet[a])
           {
            datetime tmp = g_lineSet[a];
            g_lineSet[a] = g_lineSet[b];
            g_lineSet[b] = tmp;
           }

   int limit = (Lines_MaxSets > 0) ? Lines_MaxSets : LINE_MAX_SETS;
   if(limit > LINE_MAX_SETS) limit = LINE_MAX_SETS;
   while(g_lineSetN > limit)
     {
      HistDeleteSet(g_lineSet[0]);
      for(int k = 1; k < g_lineSetN; k++) g_lineSet[k - 1] = g_lineSet[k];
      g_lineSetN--;
     }
  }

void HistClearAll()
  {
   for(int i = g_lineSetN - 1; i >= 0; i--) HistDeleteSet(g_lineSet[i]);
   g_lineSetN = 0;
  }

//+------------------------------------------------------------------+
//| Wo sitzt die Einstiegslinie in der Vorschau?                     |
//|                                                                   |
//| Modus 0 nimmt den Kurs, zu dem jetzt eingestiegen wuerde. Die     |
//| anderen setzen sie auf die Setup-Kerze - dieselben Varianten wie  |
//| im EMA8-VWAP-Cross-Pro: Close, Open, Extrem nach Kerzenfarbe oder |
//| Extrem nach Richtung.                                             |
//+------------------------------------------------------------------+
double LineEntryPrice(const int dir, const int bar, const double livePrice)
  {
   if(Lines_EntryMode == LENT_PRICE) return(livePrice);
   if(bar < 0 || bar >= g_bars[SLOT_SIGNAL]) return(livePrice);

   double o = g_open [0][bar], c = g_close[0][bar];
   double h = g_high [0][bar], l = g_low  [0][bar];
   double px   = c;
   int    away = 0;

   switch(Lines_EntryMode)
     {
      case LENT_CLOSE: px = c; break;
      case LENT_OPEN:  px = o; break;
      case LENT_COLOR:
         if(c >= o) { px = h; away =  1; }
         else       { px = l; away = -1; }
         break;
      case LENT_DIR:
         if(dir > 0) { px = h; away =  1; }
         else        { px = l; away = -1; }
         break;
     }

   if(away != 0 && Lines_EntryOffPips != 0.0)
      px += away * Lines_EntryOffPips * g_pip;
   return(px);
  }

//--- Fehlt der SL, leiht sich die Zeichnung den weitesten SL-Kandidaten,
//--- sonst gaebe es kein R und damit keine Level.
double LinesFallbackSL(const int dir, const double entry)
  {
   double lv[8]; string nm[8];
   int n = CollectSlCandidates(dir, entry, lv, nm);
   if(n > 0)
     {
      double pick = lv[0];
      for(int i = 1; i < n; i++)
         if(MathAbs(entry - lv[i]) > MathAbs(entry - pick)) pick = lv[i];
      return(pick);
     }
   return(SlCandFixed(dir, entry));
  }

//+------------------------------------------------------------------+
//| Ein Satz, der stehen bleibt - verankert am Einstieg                |
//+------------------------------------------------------------------+
void DrawHistorySet(const int dir, const double entryIn, const double slIn, const datetime anchor)
  {
   if(!Show_Lines || !Lines_History) return;
   if(anchor <= 0 || dir == 0) return;
   if(HistHasSet(anchor)) return;

   double entry = entryIn;
   double sl    = slIn;
   if(entry <= 0.0) return;
   if(sl <= 0.0) sl = LinesFallbackSL(dir, entry);
   if(sl <= 0.0) return;

   double risk = MathAbs(entry - sl);
   if(risk <= 0.0) return;

   long     per = (long)PeriodSeconds();
   datetime t2  = (datetime)(anchor + per * MathMax(1, Lines_HistBarsForward));
   string   pre = HistPrefix(anchor);
   string   lbl = Lines_HistLabels ? Text_LineEntry : "";

   if(Show_LineEntry)
      DrawLineObj(pre + "ENTRY", entry, Color_LineEntry, Style_LineEntry, Lines_HistWidth, lbl, anchor, t2);
   if(Show_LineSL)
      DrawLineObj(pre + "SL", sl, Color_LineSL, Style_LineSL, Lines_HistWidth,
                  (Lines_HistLabels ? Text_LineSL : ""), anchor, t2);

   if(Show_LineR)
     {
      bool slDrawn = Show_LineSL;
      for(int i = 1; i <= 17; i++)
        {
         if(!RLevelActive(i)) continue;
         double m = RLevelMult(i);
         if(m == 0.0) continue;
         double px = entry + dir * risk * m;
         if(Lines_SkipDuplicateSL && slDrawn && MathAbs(px - sl) <= g_pip) continue;
         DrawLineObj(pre + "R" + IntegerToString(i), px, RLevelColor(i), Style_LineR,
                     Lines_HistWidth, (Lines_HistLabels ? RLevelText(i) : ""), anchor, t2);
        }
     }

   HistRegister(anchor);
  }

//+------------------------------------------------------------------+
//| Linien fuer die laufende oder die naechste Position               |
//+------------------------------------------------------------------+
void DrawTradeLines()
  {
   if(!Show_Lines) { LinesClear(); HistClearAll(); return; }

   g_lineUsed = "";

   int      dir   = 0;
   double   entry = 0.0, sl = 0.0, tp = 0.0, risk = 0.0;
   datetime t1    = 0;
   int      anchorBar = MathMax(1, MathMin(Lines_BarsBack, Bars - 2));
   bool     have  = false;

   //--- Eine offene Position hat Vorrang: sie ist das, was wirklich laeuft.
   if(Lines_Source != LSRC_PREVIEW)
     {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
         if(OrderMagicNumber() != InpMagic)              continue;
         if(OrderSymbol() != _Symbol)                    continue;
         if(OrderType() > OP_SELL)                       continue;
         dir   = (OrderType() == OP_BUY) ? 1 : -1;
         entry = OrderOpenPrice();
         sl    = OrderStopLoss();
         tp    = OrderTakeProfit();
         t1    = OrderOpenTime();
         //--- Das eingefrorene 1 R, damit die Level nicht mitwandern, sobald
         //--- der Manager den SL nachzieht.
         int tk = TrackIndex(OrderTicket());
         risk = InitialRisk(tk, OrderTicket(), OrderType(), entry, sl);
         have = true;
         break;
        }
     }

   //--- Sonst die Vorschau: was waere der naechste Einstieg?
   if(!have && Lines_Source != LSRC_POSITION && g_allowedDir != 0)
     {
      dir   = g_allowedDir;
      double live = (dir > 0) ? Ask : Bid;
      int    sb   = (g_setupBar >= 1 && g_setupBar < g_bars[SLOT_SIGNAL]) ? g_setupBar : 1;
      entry = LineEntryPrice(dir, sb, live);
      sl    = ComputeStopLoss(dir, entry);
      tp    = ComputeTakeProfit(dir, entry, sl);
      if(Lines_EntryMode != LENT_PRICE) anchorBar = MathMax(anchorBar, sb);
      have  = true;
     }

   if(!have) { LinesClear(); return; }

   if(sl <= 0.0) sl = LinesFallbackSL(dir, entry);
   if(risk <= 0.0 && sl > 0.0) risk = MathAbs(entry - sl);

   if(t1 <= 0) t1 = iTime(_Symbol, PERIOD_CURRENT, anchorBar);

   //--- Laenge nach rechts: feste Kerzenzahl ab dem Startpunkt, bis zur
   //--- aktuellen Kerze, oder aktuelle Kerze plus X.
   int      fwd = MathMax(1, Lines_BarsForward);
   long     per = (long)PeriodSeconds();
   datetime now = iTime(_Symbol, PERIOD_CURRENT, 0);
   datetime t2;
   if(Lines_ExtendMode == LEXT_FIXED)     t2 = (datetime)(t1  + per * fwd);
   else if(Lines_ExtendMode == LEXT_LIVE) t2 = now;
   else                                   t2 = (datetime)(now + per * fwd);
   if(t2 <= t1) t2 = (datetime)(now + per * fwd);

   if(Show_LineEntry) DrawOneLine("ENTRY", entry, Color_LineEntry, Style_LineEntry, Text_LineEntry, t1, t2);
   if(Show_LineSL && sl > 0.0) DrawOneLine("SL", sl, Color_LineSL, Style_LineSL, Text_LineSL, t1, t2);
   if(Show_LineTP && tp > 0.0) DrawOneLine("TP", tp, Color_LineTP, Style_LineTP, Text_LineTP, t1, t2);

   //--- Die einzelnen SL-Level, damit man sieht, woraus Modus 7 waehlt.
   if(Show_LineSLCand)
     {
      double lv2[8]; string nm2[8];
      int n2 = CollectSlCandidates(dir, entry, lv2, nm2);
      for(int i = 0; i < n2; i++)
         DrawOneLine("SLC" + IntegerToString(i), lv2[i], Color_LineSLCand,
                     Style_LineSLCand, nm2[i], t1, t2);
     }

   //--- Die R-Level. Negative Vielfache landen auf der Verlustseite - genau
   //--- die Linien, auf denen der SL-Halter aus Gruppe 16 den Stop festhaelt.
   //--- Was rechnerisch auf der SL-Linie liegt (-1 R), wird uebersprungen,
   //--- solange die SL-Linie selbst gezeichnet wird. Sonst laegen zwei
   //--- Linien uebereinander und man saehe nur die obere.
   if(Show_LineR && risk > 0.0)
     {
      bool slDrawn = (Show_LineSL && sl > 0.0);
      for(int i = 1; i <= 17; i++)
        {
         if(!RLevelActive(i)) continue;
         double m = RLevelMult(i);
         if(m == 0.0) continue;
         double px = entry + dir * risk * m;
         if(Lines_SkipDuplicateSL && slDrawn && MathAbs(px - sl) <= g_pip) continue;
         DrawOneLine("R" + IntegerToString(i), px, RLevelColor(i),
                     Style_LineR, RLevelText(i), t1, t2);
        }
     }

   LinesSweep();
  }

void DeleteAllObjects()
  {
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, ARROW_PREFIX) == 0 || StringFind(n, LINE_PREFIX) == 0)
         ObjectDelete(0, n);
     }
  }
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   MANAGER-MOTOR                                                  #
//| #                                                                  #
//| #   Ab dem Moment, in dem eine Position offen ist, gehoert sie     #
//| #   diesem Abschnitt. Der 8-EMA-Teil oben fasst sie nicht mehr an. #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| ATR - Rohwert                                                    |
//+------------------------------------------------------------------+
double ATR_TrueRange(const int tf, const int shift)
  {
   double h  = iHigh (_Symbol, tf, shift);
   double l  = iLow  (_Symbol, tf, shift);
   double pc = iClose(_Symbol, tf, shift + 1);
   return(MathMax(h - l, MathMax(MathAbs(h - pc), MathAbs(l - pc))));
  }

double ATR_GetPrice()
  {
   if(!ATR_Enabled) return(0.0);

   int tf  = (int)ATR_Timeframe;
   int per = ATR_Period; if(per < 1) per = 1;

   if(iBars(_Symbol, tf) < per + 2) return(0.0);

   double v = 0.0;
   if(ATR_Smoothing == ATR2_SMA)
     {
      for(int i = 1; i <= per; i++) v += ATR_TrueRange(tf, i);
      v /= per;
     }
   else if(ATR_Smoothing == ATR2_EMA)
     {
      double k = 2.0 / (per + 1.0);
      v = ATR_TrueRange(tf, per);
      for(int i = per - 1; i >= 1; i--)
         v = ATR_TrueRange(tf, i) * k + v * (1.0 - k);
     }
   else
     {
      //--- Wilder: genau das, was iATR rechnet.
      double sum = 0.0;
      for(int i = per; i >= 1; i--) sum += ATR_TrueRange(tf, i);
      v = sum / per;
     }

   g_AtrPriceCache = v;
   return(v);
  }

double ATR_GetPips()
  {
   double p = GetPipSize();
   if(p <= 0.0) return(0.0);
   double v = ATR_GetPrice() / p;
   g_AtrPipsCache = v;
   return(v);
  }

string ATR_TfToString(const int tf)
  {
   switch(tf)
     {
      case 1:     return("M1");
      case 5:     return("M5");
      case 15:    return("M15");
      case 30:    return("M30");
      case 60:    return("H1");
      case 240:   return("H4");
      case 1440:  return("D1");
      case 10080: return("W1");
      case 43200: return("MN1");
     }
   return("TF" + IntegerToString(tf));
  }

//+------------------------------------------------------------------+
//| 1 R - der Abstand, gegen den ALLE Stufen rechnen                 |
//+------------------------------------------------------------------+
double ATRSL_DistancePips(const double atrFrozenPips)
  {
   if(ATRSL_Mode == ATRSL_OFF) return(0.0);

   double atrPips = (ATRSL_Mode == ATRSL_ENTRY_OPEN && atrFrozenPips > 0.0)
                    ? atrFrozenPips : ATR_GetPips();
   if(atrPips <= 0.0) return(0.0);

   double d = atrPips * ATRSL_Mult;
   if(ATRSL_UseSlotMult) d *= ATR_Multiplier;

   if(ATRSL_MinPips > 0.0 && d < ATRSL_MinPips) d = ATRSL_MinPips;
   if(ATRSL_MaxPips > 0.0 && d > ATRSL_MaxPips) d = ATRSL_MaxPips;
   return(d);
  }

//--- Basis fuer die Stufen. StagesFollow = true heisst: dasselbe 1 R wie
//--- der SL. false laesst die Stufen gegen den blanken ATR rechnen.
double ATRSL_StageBasisPips(const double frozenAtrPips)
  {
   double atrPips = ATRSL_StagesLiveATR ? ATR_GetPips()
                                        : (frozenAtrPips > 0.0 ? frozenAtrPips : ATR_GetPips());
   if(atrPips <= 0.0) return(0.0);

   if(!ATRSL_StagesFollow) return(atrPips);

   double d = atrPips * ATRSL_Mult;
   if(ATRSL_UseSlotMult) d *= ATR_Multiplier;
   if(ATRSL_MinPips > 0.0 && d < ATRSL_MinPips) d = ATRSL_MinPips;
   if(ATRSL_MaxPips > 0.0 && d > ATRSL_MaxPips) d = ATRSL_MaxPips;
   return(d);
  }

double GetEffectiveInitialSLPipsEx(const double atrFrozenPips)
  {
   //--- Der [SET]-Button im Dashboard schlaegt alles: solange ein Wert
   //--- uebernommen ist, gilt er, und der ATR-SL-Modus schweigt.
   if(g_AtrSLOverride > 0.0) return(g_AtrSLOverride);

   if(ATRSL_Mode != ATRSL_OFF)
     {
      double d = ATRSL_DistancePips(atrFrozenPips);
      if(d > 0.0) return(d);
     }
   if(SL_UseATR)
     {
      double a = ATR_GetPips();
      if(a > 0.0) return(a * SL_ATR_Mult * ATR_Multiplier);
     }
   return(SL_Pips);
  }

double GetEffectiveInitialSLPips() { return(GetEffectiveInitialSLPipsEx(0.0)); }

double GetEffectiveInitialTPPipsEx(const double atrFrozenPips)
  {
   if(ATRTP_Active && ATRSL_Mode != ATRSL_OFF)
     {
      double r = ATRSL_DistancePips(atrFrozenPips);
      if(r > 0.0) return(r * ATRTP_Mult);
     }
   if(TP_UseATR)
     {
      double a = ATR_GetPips();
      if(a > 0.0) return(a * TP_ATR_Mult * ATR_Multiplier);
     }
   return(TP_Pips);
  }

double GetEffectiveInitialTPPips() { return(GetEffectiveInitialTPPipsEx(0.0)); }

//+------------------------------------------------------------------+
//| Stufen-Tabellen                                                  |
//+------------------------------------------------------------------+
bool GetBEStage(const int id, bool &useATR, double &trigFix, double &trigATR,
                double &slFix, double &slATR, bool &pEnab, int &pType, double &pVal)
  {
   switch(id)
     {
      case 1: if(!BE01_Enabled)return(false); useATR=BE01_UseATR;trigFix=BE01_TrigFixed;trigATR=BE01_TrigATR;slFix=BE01_SLFixed;slATR=BE01_SLATR;pEnab=BE01_PartialOn;pType=(int)BE01_PartialType;pVal=BE01_PartialVal;return(true);
      case 2: if(!BE02_Enabled)return(false); useATR=BE02_UseATR;trigFix=BE02_TrigFixed;trigATR=BE02_TrigATR;slFix=BE02_SLFixed;slATR=BE02_SLATR;pEnab=BE02_PartialOn;pType=(int)BE02_PartialType;pVal=BE02_PartialVal;return(true);
      case 3: if(!BE03_Enabled)return(false); useATR=BE03_UseATR;trigFix=BE03_TrigFixed;trigATR=BE03_TrigATR;slFix=BE03_SLFixed;slATR=BE03_SLATR;pEnab=BE03_PartialOn;pType=(int)BE03_PartialType;pVal=BE03_PartialVal;return(true);
      case 4: if(!BE04_Enabled)return(false); useATR=BE04_UseATR;trigFix=BE04_TrigFixed;trigATR=BE04_TrigATR;slFix=BE04_SLFixed;slATR=BE04_SLATR;pEnab=BE04_PartialOn;pType=(int)BE04_PartialType;pVal=BE04_PartialVal;return(true);
      case 5: if(!BE05_Enabled)return(false); useATR=BE05_UseATR;trigFix=BE05_TrigFixed;trigATR=BE05_TrigATR;slFix=BE05_SLFixed;slATR=BE05_SLATR;pEnab=BE05_PartialOn;pType=(int)BE05_PartialType;pVal=BE05_PartialVal;return(true);
      case 6: if(!BE06_Enabled)return(false); useATR=BE06_UseATR;trigFix=BE06_TrigFixed;trigATR=BE06_TrigATR;slFix=BE06_SLFixed;slATR=BE06_SLATR;pEnab=BE06_PartialOn;pType=(int)BE06_PartialType;pVal=BE06_PartialVal;return(true);
      case 7: if(!BE07_Enabled)return(false); useATR=BE07_UseATR;trigFix=BE07_TrigFixed;trigATR=BE07_TrigATR;slFix=BE07_SLFixed;slATR=BE07_SLATR;pEnab=BE07_PartialOn;pType=(int)BE07_PartialType;pVal=BE07_PartialVal;return(true);
      case 8: if(!BE08_Enabled)return(false); useATR=BE08_UseATR;trigFix=BE08_TrigFixed;trigATR=BE08_TrigATR;slFix=BE08_SLFixed;slATR=BE08_SLATR;pEnab=BE08_PartialOn;pType=(int)BE08_PartialType;pVal=BE08_PartialVal;return(true);
      case 9: if(!BE09_Enabled)return(false); useATR=BE09_UseATR;trigFix=BE09_TrigFixed;trigATR=BE09_TrigATR;slFix=BE09_SLFixed;slATR=BE09_SLATR;pEnab=BE09_PartialOn;pType=(int)BE09_PartialType;pVal=BE09_PartialVal;return(true);
      case 10:if(!BE10_Enabled)return(false); useATR=BE10_UseATR;trigFix=BE10_TrigFixed;trigATR=BE10_TrigATR;slFix=BE10_SLFixed;slATR=BE10_SLATR;pEnab=BE10_PartialOn;pType=(int)BE10_PartialType;pVal=BE10_PartialVal;return(true);
     }
   return(false);
  }

bool GetTSStage(const int id, bool &useATR, double &sF, double &sA,
                double &gF, double &gA, double &stF, double &stA)
  {
   switch(id)
     {
      case 1: if(!TS01_Enabled)return(false); useATR=TS01_UseATR;sF=TS01_StartFixed;sA=TS01_StartATR;gF=TS01_GapFixed;gA=TS01_GapATR;stF=TS01_StepFixed;stA=TS01_StepATR;return(true);
      case 2: if(!TS02_Enabled)return(false); useATR=TS02_UseATR;sF=TS02_StartFixed;sA=TS02_StartATR;gF=TS02_GapFixed;gA=TS02_GapATR;stF=TS02_StepFixed;stA=TS02_StepATR;return(true);
      case 3: if(!TS03_Enabled)return(false); useATR=TS03_UseATR;sF=TS03_StartFixed;sA=TS03_StartATR;gF=TS03_GapFixed;gA=TS03_GapATR;stF=TS03_StepFixed;stA=TS03_StepATR;return(true);
      case 4: if(!TS04_Enabled)return(false); useATR=TS04_UseATR;sF=TS04_StartFixed;sA=TS04_StartATR;gF=TS04_GapFixed;gA=TS04_GapATR;stF=TS04_StepFixed;stA=TS04_StepATR;return(true);
      case 5: if(!TS05_Enabled)return(false); useATR=TS05_UseATR;sF=TS05_StartFixed;sA=TS05_StartATR;gF=TS05_GapFixed;gA=TS05_GapATR;stF=TS05_StepFixed;stA=TS05_StepATR;return(true);
      case 6: if(!TS06_Enabled)return(false); useATR=TS06_UseATR;sF=TS06_StartFixed;sA=TS06_StartATR;gF=TS06_GapFixed;gA=TS06_GapATR;stF=TS06_StepFixed;stA=TS06_StepATR;return(true);
      case 7: if(!TS07_Enabled)return(false); useATR=TS07_UseATR;sF=TS07_StartFixed;sA=TS07_StartATR;gF=TS07_GapFixed;gA=TS07_GapATR;stF=TS07_StepFixed;stA=TS07_StepATR;return(true);
      case 8: if(!TS08_Enabled)return(false); useATR=TS08_UseATR;sF=TS08_StartFixed;sA=TS08_StartATR;gF=TS08_GapFixed;gA=TS08_GapATR;stF=TS08_StepFixed;stA=TS08_StepATR;return(true);
      case 9: if(!TS09_Enabled)return(false); useATR=TS09_UseATR;sF=TS09_StartFixed;sA=TS09_StartATR;gF=TS09_GapFixed;gA=TS09_GapATR;stF=TS09_StepFixed;stA=TS09_StepATR;return(true);
      case 10:if(!TS10_Enabled)return(false); useATR=TS10_UseATR;sF=TS10_StartFixed;sA=TS10_StartATR;gF=TS10_GapFixed;gA=TS10_GapATR;stF=TS10_StepFixed;stA=TS10_StepATR;return(true);
     }
   return(false);
  }

int CountActiveBEStages()
  {
   int c = 0;
   bool u, p; int t; double a, b, cc, d, e;
   for(int i = 1; i <= 10; i++) if(GetBEStage(i, u, a, b, cc, d, p, t, e)) c++;
   return(c);
  }

int CountActiveTSStages()
  {
   int c = 0;
   bool u; double a, b, cc, d, e, f;
   for(int i = 1; i <= 10; i++) if(GetTSStage(i, u, a, b, cc, d, e, f)) c++;
   return(c);
  }

int AbsMaxBEOf() { return(AbsLevels_Active ? (int)AbsLevels_MaxBEStages : 0); }
int AbsMaxTSOf() { return(AbsLevels_Active ? (int)AbsLevels_MaxTSStages : 0); }
bool AbsBEAllowed() { return(!(AbsLevels_Active && AbsLevels_SL_Price > 0.0) || AbsLevels_UseBE); }
bool AbsTSAllowed() { return(!(AbsLevels_Active && AbsLevels_SL_Price > 0.0) || AbsLevels_UseTS); }

//+------------------------------------------------------------------+
//| Positions-Tracking                                               |
//| Der Zustand liegt in GlobalVariables, damit er einen Neustart des |
//| Terminals ueberlebt. Ohne das faengt jede Position nach einem     |
//| Neustart wieder bei Stufe 1 an - und schliesst ein zweites Mal    |
//| einen Teil.                                                       |
//+------------------------------------------------------------------+
string STM_GV(const int ticket, const string what)
  { return("E8TC_" + IntegerToString(ticket) + "_" + what); }

string STM_PosKey(const datetime openTime, const double openPrice, const string what)
  {
   string k = "E8TC_P_" + _Symbol + "_" + IntegerToString((int)openTime);
   if(StageState_KeyMode == STMKEY_TIME_PRICE)
      k += "_" + DoubleToString(openPrice, g_digits);
   return(k + "_" + what);
  }

int TrackIndex(const int ticket)
  {
   for(int i = 0; i < g_trkCount; i++)
      if(g_trkTicket[i] == ticket) return(i);
   return(-1);
  }

void TrackSave(const int t)
  {
   if(t < 0 || t >= g_trkCount) return;
   int tk = g_trkTicket[t];
   GlobalVariableSet(STM_GV(tk, "R"),   g_trkR[t]);
   GlobalVariableSet(STM_GV(tk, "BE"),  (double)g_trkBE[t]);
   GlobalVariableSet(STM_GV(tk, "TS"),  (double)g_trkTS[t]);
   GlobalVariableSet(STM_GV(tk, "GAP"), g_trkGap[t]);
   GlobalVariableSet(STM_GV(tk, "STP"), g_trkStep[t]);
   GlobalVariableSet(STM_GV(tk, "BSL"), g_trkBestSL[t]);
   GlobalVariableSet(STM_GV(tk, "LSL"), g_trkLastSL[t]);
   GlobalVariableSet(STM_GV(tk, "MAN"), (double)g_trkManual[t]);

   if(StageState_PositionKeyed)
     {
      GlobalVariableSet(STM_PosKey(g_trkOpenTime[t], g_trkOpenPrice[t], "BE"), (double)g_trkBE[t]);
      GlobalVariableSet(STM_PosKey(g_trkOpenTime[t], g_trkOpenPrice[t], "TS"), (double)g_trkTS[t]);
     }
  }

void TrackDeleteGV(const int ticket)
  {
   GlobalVariableDel(STM_GV(ticket, "R"));
   GlobalVariableDel(STM_GV(ticket, "BE"));
   GlobalVariableDel(STM_GV(ticket, "TS"));
   GlobalVariableDel(STM_GV(ticket, "GAP"));
   GlobalVariableDel(STM_GV(ticket, "STP"));
   GlobalVariableDel(STM_GV(ticket, "BSL"));
   GlobalVariableDel(STM_GV(ticket, "LSL"));
   GlobalVariableDel(STM_GV(ticket, "MAN"));
  }

void TrackRemove(const int t)
  {
   if(t < 0 || t >= g_trkCount) return;
   TrackDeleteGV(g_trkTicket[t]);
   for(int i = t; i < g_trkCount - 1; i++)
     {
      g_trkTicket[i]    = g_trkTicket[i+1];
      g_trkR[i]         = g_trkR[i+1];
      g_trkBE[i]        = g_trkBE[i+1];
      g_trkTS[i]        = g_trkTS[i+1];
      g_trkGap[i]       = g_trkGap[i+1];
      g_trkStep[i]      = g_trkStep[i+1];
      g_trkOpenTime[i]  = g_trkOpenTime[i+1];
      g_trkOpenPrice[i] = g_trkOpenPrice[i+1];
      g_trkBestSL[i]    = g_trkBestSL[i+1];
      g_trkLastSL[i]    = g_trkLastSL[i+1];
      g_trkManual[i]    = g_trkManual[i+1];
     }
   g_trkCount--;
  }

int TrackEnsure(const int ticket, const datetime openTime, const double openPrice)
  {
   int t = TrackIndex(ticket);
   if(t >= 0) return(t);
   if(g_trkCount >= STM_MAX_TRACK) return(-1);

   t = g_trkCount;
   g_trkCount++;
   g_trkTicket[t]    = ticket;
   g_trkOpenTime[t]  = openTime;
   g_trkOpenPrice[t] = openPrice;
   g_trkBE[t]        = 0;
   g_trkTS[t]        = 0;
   g_trkGap[t]       = 0.0;
   g_trkStep[t]      = 0.0;
   g_trkBestSL[t]    = 0.0;
   g_trkLastSL[t]    = 0.0;
   g_trkManual[t]    = 0;
   g_trkR[t]         = ATR_GetPips();
   g_trkRisk0[t]     = 0.0;

   //--- Zustand aus einem frueheren Lauf zurueckholen
   if(GlobalVariableCheck(STM_GV(ticket, "R")))
     {
      double r = GlobalVariableGet(STM_GV(ticket, "R"));
      if(r > 0.0) g_trkR[t] = r;
      g_trkBE[t]     = (int)GlobalVariableGet(STM_GV(ticket, "BE"));
      g_trkTS[t]     = (int)GlobalVariableGet(STM_GV(ticket, "TS"));
      g_trkGap[t]    = GlobalVariableGet(STM_GV(ticket, "GAP"));
      g_trkStep[t]   = GlobalVariableGet(STM_GV(ticket, "STP"));
      g_trkBestSL[t] = GlobalVariableGet(STM_GV(ticket, "BSL"));
      g_trkLastSL[t] = GlobalVariableGet(STM_GV(ticket, "LSL"));
      if(GlobalVariableCheck(STM_GV(ticket, "R0")))
         g_trkRisk0[t] = GlobalVariableGet(STM_GV(ticket, "R0"));
      g_trkManual[t] = (int)GlobalVariableGet(STM_GV(ticket, "MAN"));
     }
   //--- Nach einem Teil-Schluss hat die Position eine NEUE Ticketnummer.
   //--- Der Merker an der Position selbst faengt genau diesen Fall ab.
   else if(StageState_PositionKeyed)
     {
      string kBE = STM_PosKey(openTime, openPrice, "BE");
      string kTS = STM_PosKey(openTime, openPrice, "TS");
      if(GlobalVariableCheck(kBE))
        {
         g_trkBE[t] = (int)GlobalVariableGet(kBE);
         g_trkTS[t] = (int)GlobalVariableGet(kTS);
         if(StageState_Log)
            Print("STUFEN-MERKER: Ticket ", ticket, " uebernimmt den Stand der Position ",
                  "(BE-Maske ", g_trkBE[t], ", TS-Maske ", g_trkTS[t], ").");
        }
     }

   TrackSave(t);
   return(t);
  }

void TrackCleanup()
  {
   for(int i = g_trkCount - 1; i >= 0; i--)
     {
      if(!OrderSelect(g_trkTicket[i], SELECT_BY_TICKET))
        { TrackRemove(i); continue; }
      if(OrderCloseTime() > 0) TrackRemove(i);
     }
  }

//--- Teil-Schluss: das alte Ticket verschwindet, ein neues entsteht.
//--- Der Stand wandert mit, sonst faengt die Restposition bei Stufe 1 an.
void TransferTrack(const int t, const int oldTicket, const int otype,
                   const double open, const double remaining)
  {
   if(t < 0) return;
   int newTicket = -1;
   datetime oldOpenTime = g_trkOpenTime[t];

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderSymbol() != _Symbol)                    continue;
      if(OrderType() != otype)                        continue;
      if(OrderTicket() == oldTicket)                  continue;
      if(MathAbs(OrderLots() - remaining) > 0.0000001) continue;
      //--- MT4 setzt beim Teil-Schluss "from #<alte Nummer>" in den Kommentar
      if(StringFind(OrderComment(), "from #" + IntegerToString(oldTicket)) >= 0)
        { newTicket = OrderTicket(); break; }
      if(OrderOpenTime() == oldOpenTime) newTicket = OrderTicket();
     }

   if(newTicket <= 0)
     {
      //--- Nicht gefunden: den alten Eintrag stehen lassen waere schlimmer,
      //--- also weg damit. Der Merker an der Position rettet den Stand.
      TrackRemove(t);
      return;
     }

   TrackDeleteGV(g_trkTicket[t]);
   g_trkTicket[t] = newTicket;
   TrackSave(t);
  }

void CleanupStageStateGVs()
  {
   //--- Positions-Merker aufraeumen, deren Position es nicht mehr gibt.
   for(int i = GlobalVariablesTotal() - 1; i >= 0; i--)
     {
      string n = GlobalVariableName(i);
      if(StringFind(n, "E8TC_P_" + _Symbol) != 0) continue;
      if(TimeCurrent() - (datetime)GlobalVariableTime(n) > 7 * 24 * 3600)
         GlobalVariableDel(n);
     }
  }

//+------------------------------------------------------------------+
//| Sperrzeit nach einem Teil-Schluss                                |
//+------------------------------------------------------------------+
string PartialCooldownGV() { return("E8TC_CD_" + _Symbol); }

bool PartialCooldownActive(int &restSec)
  {
   restSec = 0;
   if(Partial_CooldownSec <= 0) return(false);
   if(!GlobalVariableCheck(PartialCooldownGV())) return(false);
   int past = (int)(TimeCurrent() - (datetime)GlobalVariableGet(PartialCooldownGV()));
   if(past >= Partial_CooldownSec) return(false);
   restSec = Partial_CooldownSec - past;
   return(true);
  }

void PartialCooldownStamp()
  { GlobalVariableSet(PartialCooldownGV(), (double)TimeCurrent()); }

//+------------------------------------------------------------------+
//| Teil-Schluss                                                     |
//+------------------------------------------------------------------+
bool DoPartialClose(const int ticket, const int otype, const double open, const double lots,
                    double closeLots, const double newSL, const double curTP, const int t)
  {
   double lotStep = MarketInfo(_Symbol, MODE_LOTSTEP); if(lotStep <= 0.0) lotStep = 0.01;
   double minLot  = MarketInfo(_Symbol, MODE_MINLOT);  if(minLot  <= 0.0) minLot  = 0.01;
   int lotDig = 2;
   if(lotStep >= 1.0) lotDig = 0; else if(lotStep >= 0.1) lotDig = 1;

   if(closeLots > lots) closeLots = lots;
   closeLots = NormalizeDouble(MathFloor(closeLots / lotStep) * lotStep, lotDig);

   //--- Der Teil liegt unter der Mindest-Lotgroesse des Brokers.
   if(closeLots < minLot)
     {
      if(!Partial_RoundUpToMinLot)
        {
         if(Partial_LogSkipped)
            Print("TEIL-SCHLUSS Ticket ", ticket, " faellt aus - ", DoubleToString(closeLots, lotDig),
                  " Lot liegt unter der Mindest-Lotgroesse ", DoubleToString(minLot, lotDig), ".");
         return(false);
        }
      //--- Aufrunden nur, wenn danach eine handelbare Restposition bleibt.
      if(lots - minLot < minLot - lotStep * 0.5)
        {
         if(Partial_LogSkipped)
            Print("TEIL-SCHLUSS Ticket ", ticket, " faellt aus - Aufrunden auf ",
                  DoubleToString(minLot, lotDig), " Lot liesse keine handelbare Restposition.");
         return(false);
        }
      closeLots = NormalizeDouble(minLot, lotDig);
     }

   if(lots - closeLots < minLot - lotStep * 0.5)
      closeLots = NormalizeDouble(lots, lotDig);

   if(newSL > 0.0 && MathAbs(newSL - OrderStopLoss()) > MarketInfo(_Symbol, MODE_POINT))
     {
      if(!OrderModify(ticket, open, newSL, curTP, 0, clrNONE))
        { if(DebugLog) Print("SL-Anpassung vor dem Teil-Schluss fehlgeschlagen, Ticket ", ticket); }
      else if(t >= 0) g_trkLastSL[t] = newSL;
     }

   double px = (otype == OP_BUY) ? MarketInfo(_Symbol, MODE_BID) : MarketInfo(_Symbol, MODE_ASK);
   if(!OrderClose(ticket, closeLots, px, InpSlippage, clrOrange))
     { Print("TEIL-SCHLUSS fehlgeschlagen, Ticket ", ticket, ", Fehler ", GetLastError()); return(false); }

   if(CloseReason_Log)
      Print("TEIL-SCHLUSS: Ticket ", ticket, " ", DoubleToString(closeLots, lotDig),
            " von ", DoubleToString(lots, lotDig), " Lot geschlossen.");

   PartialCooldownStamp();
   TransferTrack(t, ticket, otype, open, NormalizeDouble(lots - closeLots, lotDig));
   return(true);
  }

//+------------------------------------------------------------------+
//| Sicherheitsnetz: welches SL-Niveau rechtfertigt der Gewinn?      |
//| Bewusst ohne Blick auf die Erledigt-Markierung - genau die kann   |
//| nach einem verlorenen Tracking danebenliegen, und dann fehlt der  |
//| Schutz still. Teil-Schluesse loest das hier NICHT aus.            |
//+------------------------------------------------------------------+
double StageCatchUpSL(const int otype, const double open, const double profitPips,
                      const double pip, const double Rbe, int &dueStage)
  {
   dueStage = 0;
   double best = 0.0;
   int cap = AbsMaxBEOf();

   for(int id = 1; id <= 10; id++)
     {
      if(cap > 0 && id > cap) break;
      bool useATR = false, pEnab = false; int pType = 0;
      double trigFix = 0, trigATR = 0, slFix = 0, slATR = 0, pVal = 0;
      if(!GetBEStage(id, useATR, trigFix, trigATR, slFix, slATR, pEnab, pType, pVal)) continue;

      double trig = useATR ? (trigATR * Rbe) : trigFix;
      if(trig <= 0.0 || profitPips < trig) continue;
      dueStage = id;

      double slPips = useATR ? (slATR * Rbe) : slFix;
      double lvl = NormalizeDouble(open + (otype == OP_BUY ? slPips : -slPips) * pip, g_digits);
      if(otype == OP_BUY) { if(lvl > best) best = lvl; }
      else                { if(best <= 0.0 || lvl < best) best = lvl; }
     }
   return(best);
  }

//+------------------------------------------------------------------+
//| BE-/TS-Stufen abarbeiten                                         |
//| Rueckgabe true = es wurde ein Teil geschlossen; der Aufrufer muss |
//| die Position dann in diesem Zyklus in Ruhe lassen.                |
//+------------------------------------------------------------------+
bool ProcessStages(const int ticket, const int otype, const double open, const double price,
                   const double lots, const double profitPips, const double pip,
                   const double curTP, double &finalSL)
  {
   int t = TrackEnsure(ticket, OrderOpenTime(), open);
   if(t < 0) return(false);

   double R = g_trkR[t];
   //--- Selbstheilung: war beim ersten Erfassen kein ATR da, steht hier 0 -
   //--- und das legt saemtliche ATR-Stufen dieses Tickets dauerhaft stumm.
   if(R <= 0.0)
     {
      double liveR = ATR_GetPips();
      if(liveR > 0.0)
        {
         R = liveR; g_trkR[t] = liveR; TrackSave(t);
         Print("ATR-SL: Ticket ", ticket, " hatte keinen ATR-Startwert (0) - auf ",
               DoubleToString(liveR, 1), " P nachgetragen. ATR-Stufen laufen ab jetzt.");
        }
     }

   double Rbe = ATRSL_StageBasisPips(R);
   if(Rbe <= 0.0)
      Print("ATR-SL WARNUNG: Ticket ", ticket, " 1 R = 0 - alle ATR-Stufen werden uebersprungen. ",
            "ATR_Enabled, Historie des ATR-Timeframes und ATRSL_Mult pruefen.");

   if(ATRSL_DebugLog)
      Print("STUFEN T", ticket, " 1R=", DoubleToString(Rbe, 1), "P",
            " Gewinn=", DoubleToString(profitPips, 1), "P",
            " BE-erledigt=", g_trkBE[t], " TS-erledigt=", g_trkTS[t],
            " BE-Button=", (g_BE_On ? "an" : "AUS"), " TS-Button=", (g_TS_On ? "an" : "AUS"));

   int beCap = AbsMaxBEOf();
   if(g_BE_On && AbsBEAllowed())
      for(int id = 1; id <= 10; id++)
        {
         if(beCap > 0 && id > beCap) break;
         bool useATR = false, pEnab = false; int pType = 0;
         double trigFix = 0, trigATR = 0, slFix = 0, slATR = 0, pVal = 0;
         if(!GetBEStage(id, useATR, trigFix, trigATR, slFix, slATR, pEnab, pType, pVal)) continue;
         if((g_trkBE[t] & (1 << (id - 1))) != 0) continue;

         double trig = useATR ? (trigATR * Rbe) : trigFix;
         if(trig <= 0.0 || profitPips < trig) continue;

         double slPips = useATR ? (slATR * Rbe) : slFix;
         double newSL = NormalizeDouble(open + (otype == OP_BUY ? slPips : -slPips) * pip, g_digits);
         if(otype == OP_BUY) { if(newSL > finalSL) finalSL = newSL; }
         else                { if(finalSL <= 0.0 || newSL < finalSL) finalSL = newSL; }

         //--- Sperrzeit laeuft noch: die Stufe wird bewusst NICHT als erledigt
         //--- markiert, sie kommt danach erneut dran. Der SL steht oben schon,
         //--- es geht also kein Schutz verloren - nur der Teil-Schluss wartet.
         if(pEnab && pVal > 0.0)
           {
            int cdRest = 0;
            if(PartialCooldownActive(cdRest))
              {
               if(Partial_LogSkipped)
                  Print("TEIL-SCHLUSS der BE-Stufe ", id, " fuer Ticket ", ticket, " wartet noch ",
                        cdRest, " Sek. (Sperrzeit). Die Stufe bleibt offen.");
               break;
              }
           }

         g_trkBE[t] |= (1 << (id - 1));
         TrackSave(t);

         if(pEnab && pVal > 0.0)
           {
            double cl = (pType == 0) ? (lots * pVal / 100.0) : pVal;
            if(DoPartialClose(ticket, otype, open, lots, cl, finalSL, curTP, t)) return(true);
           }
        }

   int tsCap = AbsMaxTSOf();
   if(g_TS_On && AbsTSAllowed())
      for(int id2 = 1; id2 <= 10; id2++)
        {
         if(tsCap > 0 && id2 > tsCap) break;
         bool useATR2 = false;
         double sF = 0, sA = 0, gF = 0, gA = 0, stF = 0, stA = 0;
         if(!GetTSStage(id2, useATR2, sF, sA, gF, gA, stF, stA)) continue;
         if((g_trkTS[t] & (1 << (id2 - 1))) != 0) continue;

         double start = useATR2 ? (sA * Rbe) : sF;
         if(start <= 0.0 || profitPips < start) continue;

         double gap  = useATR2 ? (gA  * Rbe) : gF;
         double step = useATR2 ? (stA * Rbe) : stF;
         g_trkTS[t] |= (1 << (id2 - 1));
         //--- Es gilt immer der ENGSTE Abstand, den eine Stufe je gefordert hat.
         if(gap > 0.0 && (g_trkGap[t] <= 0.0 || gap < g_trkGap[t]))
           { g_trkGap[t] = gap; g_trkStep[t] = step; }
         TrackSave(t);
        }

   if(g_TS_On && g_trkGap[t] > 0.0 && AbsTSAllowed())
     {
      double trailSL = NormalizeDouble((otype == OP_BUY) ? price - g_trkGap[t] * pip
                                                         : price + g_trkGap[t] * pip, g_digits);
      double st = g_trkStep[t]; if(st < 0.0) st = 0.0;
      if(otype == OP_BUY)
        { if(finalSL <= 0.0 || (trailSL > finalSL && (trailSL - finalSL) >= st * pip)) finalSL = trailSL; }
      else
        { if(finalSL <= 0.0 || (trailSL < finalSL && (finalSL - trailSL) >= st * pip)) finalSL = trailSL; }
     }

   return(false);
  }

//+------------------------------------------------------------------+
//| SL an der Kerze                                                  |
//+------------------------------------------------------------------+
double CandleSL_Level(const int otype, const double price, const double pip, int &usedShift)
  {
   usedShift = -1;
   if(!CandleSL_Active) return(0.0);

   int tf   = (int)CandleSL_Timeframe;
   int need = CandleSL_Count; if(need < 1) need = 1;
   int gap  = CandleSL_MinGap; if(gap < 0) gap = 0;
   int maxB = CandleSL_MaxBars; if(maxB < 5) maxB = 5;

   int found = 0;
   for(int i = 1 + gap; i <= maxB; i++)
     {
      double o = iOpen (_Symbol, tf, i);
      double c = iClose(_Symbol, tf, i);
      if(o == 0.0 && c == 0.0) break;

      //--- Gegenkerze: im Long die rote, im Short die gruene
      bool counter = (otype == OP_BUY) ? (c < o) : (c > o);
      if(!counter) continue;

      found++;
      if(found < need) continue;

      double anchor;
      if(CandleSL_Anchor == CANDLE_BODY)
         anchor = (otype == OP_BUY) ? MathMin(o, c) : MathMax(o, c);
      else
         anchor = (otype == OP_BUY) ? iLow(_Symbol, tf, i) : iHigh(_Symbol, tf, i);

      double lvl = (otype == OP_BUY) ? anchor - CandleSL_BufferPips * pip
                                     : anchor + CandleSL_BufferPips * pip;

      if(CandleSL_MinDistPips > 0.0)
        {
         double dist = (otype == OP_BUY) ? (price - lvl) : (lvl - price);
         if(dist < CandleSL_MinDistPips * pip) { found = need - 1; continue; }
        }

      usedShift = i;
      return(NormalizeDouble(lvl, g_digits));
     }
   return(0.0);
  }

//+------------------------------------------------------------------+
//| SL an der gleitenden Linie                                       |
//+------------------------------------------------------------------+
double EmaSL_Value()
  {
   if(!EmaSL_Active) return(0.0);
   int per = EmaSL_Period; if(per < 1) per = 1;
   return(iMA(_Symbol, (int)EmaSL_Timeframe, per, 0, EmaSL_Method, EmaSL_AppliedPrice, EmaSL_Shift));
  }

double EmaSL_Level(const int otype, const double pip)
  {
   double v = EmaSL_Value();
   if(v <= 0.0) return(0.0);
   double lvl = (otype == OP_BUY) ? v - EmaSL_BufferPips * pip : v + EmaSL_BufferPips * pip;
   return(NormalizeDouble(lvl, g_digits));
  }

//+------------------------------------------------------------------+
//| Positionen schliessen                                            |
//+------------------------------------------------------------------+
bool ClosePosition(const int ticket, const double lots)
  {
   if(!OrderSelect(ticket, SELECT_BY_TICKET)) return(false);
   RefreshRates();
   double px = (OrderType() == OP_BUY) ? Bid : Ask;
   bool ok = OrderClose(ticket, lots, NormalizeDouble(px, g_digits), InpSlippage, clrWhite);
   if(!ok) Print("OrderClose Fehler ", GetLastError(), " bei Ticket ", ticket);
   return(ok);
  }

void ForceCloseOrder(const int ticket, const int otype, const string reason)
  {
   if(!OrderSelect(ticket, SELECT_BY_TICKET)) return;
   RefreshRates();
   double px = (otype == OP_BUY) ? MarketInfo(_Symbol, MODE_BID) : MarketInfo(_Symbol, MODE_ASK);
   if(OrderClose(ticket, OrderLots(), px, InpSlippage, clrRed))
     {
      if(CloseReason_Log)
         Print("VOLL-SCHLUSS (", reason, "): Ticket ", ticket, " ",
               DoubleToString(OrderLots(), 2), " Lot.");
     }
   else
      Print("VOLL-SCHLUSS fehlgeschlagen (", reason, "), Ticket ", ticket, ", Fehler ", GetLastError());
  }

//--- Gehoert diese Order dem EA?
bool OrderIsOurs()
  {
   if(OrderSymbol() != _Symbol) return(false);
   if(OrderType() != OP_BUY && OrderType() != OP_SELL) return(false);
   if(ManageForeignTrades) return(true);
   return(OrderMagicNumber() == InpMagic);
  }

double TotalOpenProfit()
  {
   double sum = 0.0;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;
      sum += OrderProfit() + OrderSwap() + OrderCommission();
     }
   return(sum);
  }

void CheckCloseAll()
  {
   double tot = TotalOpenProfit();

   if(CloseAll_Active && CloseAll_Profit > 0.0 && tot >= CloseAll_Profit)
     {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
         if(!OrderIsOurs()) continue;
         ForceCloseOrder(OrderTicket(), OrderType(),
                         "Gesamtgewinn " + DoubleToString(tot, 2));
        }
      return;
     }

   if(CloseAll_SL_Active && CloseAll_SL_Loss > 0.0 && tot <= -CloseAll_SL_Loss)
     {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
         if(!OrderIsOurs()) continue;
         ForceCloseOrder(OrderTicket(), OrderType(),
                         "Gesamtverlust " + DoubleToString(tot, 2));
        }
     }
  }

//+------------------------------------------------------------------+
//| Overshoot-Schutz                                                 |
//| Eine Position ohne wirksamen SL ist ein offenes Konto. Nach der   |
//| Gnadenfrist wird sie geschlossen, die Notbremse sogar sofort.     |
//+------------------------------------------------------------------+
double Overshoot_RefPips()
  {
   switch(Overshoot_SLRef)
     {
      case OSREF_SLOT_SL:   return(SL_Pips);
      case OSREF_HARDMAX:   return(Overshoot_HardMax_Pips);
      case OSREF_OWN:       return(Overshoot_SLPips);
      case OSREF_EFFECTIVE: return(GetEffectiveInitialSLPips());
     }
   return(SL_Pips);
  }

void CheckSLOvershoot()
  {
   if(!Overshoot_Active) return;
   if(AbsLevels_Active && AbsLevels_SL_Price > 0.0 && AbsLevels_SuspendOvershoot) return;

   double pip = GetPipSize(); if(pip <= 0.0) return;

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;

      int    otype = OrderType();
      double open  = OrderOpenPrice();
      double price = (otype == OP_BUY) ? MarketInfo(_Symbol, MODE_BID) : MarketInfo(_Symbol, MODE_ASK);
      if(price <= 0.0) continue;

      double lossPips = (otype == OP_BUY) ? (open - price) / pip : (price - open) / pip;
      if(lossPips <= 0.0) continue;

      //--- Notbremse: greift sofort, unabhaengig von der Gnadenfrist.
      if(Overshoot_HardMax_Active)
        {
         double hard = Overshoot_HardMax_Pips;
         if(Overshoot_HardRef == OSHARD_ATR)
           {
            double base = GetEffectiveInitialSLPips();
            if(base > 0.0) hard = base * Overshoot_HardMax_ATR;
           }
         if(hard > 0.0 && lossPips >= hard)
           {
            ForceCloseOrder(OrderTicket(), otype,
                            "Overshoot-Notbremse " + DoubleToString(lossPips, 0) + " P");
            continue;
           }
        }

      //--- Gnadenfrist: nur wenn tatsaechlich kein wirksamer SL da ist.
      if(OrderStopLoss() > 0.0) continue;
      double refPips = Overshoot_RefPips();
      if(refPips <= 0.0 || lossPips < refPips) continue;
      if(TimeCurrent() - OrderOpenTime() < Overshoot_GraceSeconds)
        {
         if(Overshoot_DebugLog)
            Print("OVERSHOOT: Ticket ", OrderTicket(), " ohne SL bei ",
                  DoubleToString(lossPips, 0), " P Verlust - Gnadenfrist laeuft noch.");
         continue;
        }
      ForceCloseOrder(OrderTicket(), otype,
                      "Overshoot ohne SL, " + DoubleToString(lossPips, 0) + " P");
     }
  }


//+------------------------------------------------------------------+
//| ##################################################################
//| #   MARTINGALE-TRACKING                                          #
//| #                                                                #
//| #   Zaehlt die Verlustserie mit und errechnet daraus die         #
//| #   naechste Lotgroesse. Im Manager ist das reine Anzeige; hier  #
//| #   kann Positionsgroesse-Modus 3 sie zusaetzlich verwenden.     #
//| ##################################################################
//+------------------------------------------------------------------+
double NormalizeLotSimple(double lot)
  {
   double minLot  = MarketInfo(_Symbol, MODE_MINLOT);  if(minLot  <= 0.0) minLot  = 0.01;
   double maxLot  = MarketInfo(_Symbol, MODE_MAXLOT);  if(maxLot  <= 0.0) maxLot  = 100.0;
   double lotStep = MarketInfo(_Symbol, MODE_LOTSTEP); if(lotStep <= 0.0) lotStep = 0.01;
   int lotDig = 2; if(lotStep >= 1.0) lotDig = 0; else if(lotStep >= 0.1) lotDig = 1;
   lot = MathFloor(lot / lotStep + 0.0000001) * lotStep;
   if(lot < minLot) lot = minLot;
   if(lot > maxLot) lot = maxLot;
   return(NormalizeDouble(lot, lotDig));
  }

//--- Geldbetrag in Lots umrechnen, gemessen am SL-Abstand.
double MoneyToLot(const double money, const double slPips)
  {
   if(money <= 0.0 || slPips <= 0.0) return(0.0);
   double tickValue = MarketInfo(_Symbol, MODE_TICKVALUE);
   double tickSize  = MarketInfo(_Symbol, MODE_TICKSIZE);
   double pip       = GetPipSize();
   if(tickValue <= 0.0 || tickSize <= 0.0 || pip <= 0.0) return(0.0);
   double lossPerLot = ((slPips * pip) / tickSize) * tickValue;
   if(lossPerLot <= 0.0) return(0.0);
   return(NormalizeLotSimple(money / lossPerLot));
  }

void GetMGManualStep(const int id, int &mode, double &lot, double &money)
  {
   mode = 0; lot = 0.0; money = 0.0;
   switch(id)
     {
      case 1:  mode=(int)MG01_Mode; lot=MG01_Lot; money=MG01_Money; break;
      case 2:  mode=(int)MG02_Mode; lot=MG02_Lot; money=MG02_Money; break;
      case 3:  mode=(int)MG03_Mode; lot=MG03_Lot; money=MG03_Money; break;
      case 4:  mode=(int)MG04_Mode; lot=MG04_Lot; money=MG04_Money; break;
      case 5:  mode=(int)MG05_Mode; lot=MG05_Lot; money=MG05_Money; break;
      case 6:  mode=(int)MG06_Mode; lot=MG06_Lot; money=MG06_Money; break;
      case 7:  mode=(int)MG07_Mode; lot=MG07_Lot; money=MG07_Money; break;
      case 8:  mode=(int)MG08_Mode; lot=MG08_Lot; money=MG08_Money; break;
      case 9:  mode=(int)MG09_Mode; lot=MG09_Lot; money=MG09_Money; break;
      case 10: mode=(int)MG10_Mode; lot=MG10_Lot; money=MG10_Money; break;
      case 11: mode=(int)MG11_Mode; lot=MG11_Lot; money=MG11_Money; break;
      case 12: mode=(int)MG12_Mode; lot=MG12_Lot; money=MG12_Money; break;
      case 13: mode=(int)MG13_Mode; lot=MG13_Lot; money=MG13_Money; break;
      case 14: mode=(int)MG14_Mode; lot=MG14_Lot; money=MG14_Money; break;
      case 15: mode=(int)MG15_Mode; lot=MG15_Lot; money=MG15_Money; break;
      case 16: mode=(int)MG16_Mode; lot=MG16_Lot; money=MG16_Money; break;
      case 17: mode=(int)MG17_Mode; lot=MG17_Lot; money=MG17_Money; break;
      case 18: mode=(int)MG18_Mode; lot=MG18_Lot; money=MG18_Money; break;
      case 19: mode=(int)MG19_Mode; lot=MG19_Lot; money=MG19_Money; break;
      case 20: mode=(int)MG20_Mode; lot=MG20_Lot; money=MG20_Money; break;
     }
  }

double GetMGFormulaMult(const int id)
  {
   switch(id)
     {
      case 1:  return(MG_F_Mult01);  case 2:  return(MG_F_Mult02);
      case 3:  return(MG_F_Mult03);  case 4:  return(MG_F_Mult04);
      case 5:  return(MG_F_Mult05);  case 6:  return(MG_F_Mult06);
      case 7:  return(MG_F_Mult07);  case 8:  return(MG_F_Mult08);
      case 9:  return(MG_F_Mult09);  case 10: return(MG_F_Mult10);
      case 11: return(MG_F_Mult11);  case 12: return(MG_F_Mult12);
      case 13: return(MG_F_Mult13);  case 14: return(MG_F_Mult14);
      case 15: return(MG_F_Mult15);  case 16: return(MG_F_Mult16);
      case 17: return(MG_F_Mult17);  case 18: return(MG_F_Mult18);
      case 19: return(MG_F_Mult19);  case 20: return(MG_F_Mult20);
     }
   return(0.0);
  }

double GetMartingaleLot(const int stage)
  {
   if(!MG_Active) return(0.0);

   double slPipsEff = GetEffectiveInitialSLPips();
   if(slPipsEff <= 0.0) slPipsEff = 100.0;

   if(MG_Mode == MG_FORMULA)
     {
      int steps = MG_F_Steps; if(steps < 1) steps = 1; if(steps > 20) steps = 20;
      int eff = stage; if(eff > steps - 1) eff = steps - 1; if(eff < 0) eff = 0;
      double baseLot = (MG_F_StartLot > 0.0) ? MG_F_StartLot : MoneyToLot(MG_F_StartMoney, slPipsEff);
      double lot = baseLot;
      for(int s = 1; s <= eff; s++)
        {
         double mult = GetMGFormulaMult(s);
         if(mult <= 0.0) mult = MG_F_DefaultMult;
         lot *= mult;
        }
      return(NormalizeLotSimple(lot));
     }

   //--- Manuelle Tabelle: ab der faelligen Stufe nach vorne suchen, leere
   //--- Stufen werden uebersprungen.
   int startStep = stage + 1;
   if(startStep < 1) startStep = 1;
   if(startStep > 20) startStep = 20;

   for(int attempt = 0; attempt < 20; attempt++)
     {
      int checkStep = startStep + attempt;
      if(checkStep > 20)
        {
         if(!MG_ResetOnLast) break;
         checkStep = ((checkStep - 1) % 20) + 1;
        }
      int stepMode; double stepLot, stepMoney;
      GetMGManualStep(checkStep, stepMode, stepLot, stepMoney);
      if(stepLot > 0.0 || stepMoney > 0.0)
        {
         if(stepMode == 0) return(NormalizeLotSimple(stepLot));
         return(MoneyToLot(stepMoney, slPipsEff));
        }
     }
   return(MarketInfo(_Symbol, MODE_MINLOT));
  }

//--- Wie viele Verlust-Trades liegen ununterbrochen hinter uns?
int ComputeMartingaleStage()
  {
   if(!MG_Active) return(0);
   if(MG_TradeOnlyActive)
     {
      int st = MG_TradeOnlyStage - 1;
      if(st < 0) st = 0;
      if(st > 19) st = 19;
      return(st);
     }

   int raw = 0;
   for(int i = OrdersHistoryTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderType() != OP_BUY && OrderType() != OP_SELL) continue;
      if(OrderSymbol() != _Symbol)                        continue;
      if(!ManageForeignTrades && OrderMagicNumber() != InpMagic) continue;
      if(OrderCloseTime() <= g_MG_ResetTime) break;
      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      if(profit < 0.0) raw++;
      else break;
     }

   int totalStages = 20;
   if(MG_Mode == MG_FORMULA)
     {
      totalStages = MG_F_Steps;
      if(totalStages < 1) totalStages = 1;
      if(totalStages > 20) totalStages = 20;
     }
   if(raw >= totalStages)
     {
      if(MG_ResetOnLast) raw = raw % totalStages;
      else               raw = totalStages - 1;
     }
   return(raw);
  }

void UpdateMartingaleTracking()
  {
   if(!MG_Active) { g_MG_Stage = 0; g_MG_NextLot = 0.0; return; }
   g_MG_Stage   = ComputeMartingaleStage();
   g_MG_NextLot = GetMartingaleLot(g_MG_Stage);
  }

//+------------------------------------------------------------------+
//| ##################################################################
//| #   VERLUST-AUSGLEICH / PROFIT-ZIEL                              #
//| #                                                                #
//| #   Sobald der schwebende Gewinn den Referenzverlust plus Puffer #
//| #   deckt, wird geschlossen. Mit PartialOnly nur so viele Lots,  #
//| #   wie den Zielbetrag decken - der Rest laeuft weiter.          #
//| ##################################################################
//+------------------------------------------------------------------+
int BitCountBE(const int v)
  {
   int c = 0;
   for(int i = 0; i < 10; i++) if((v & (1 << i)) != 0) c++;
   return(c);
  }

//--- Erst schliessen, wenn auf JEDER offenen Position genug Stufen gelaufen
//--- sind. Fehlt zu einer Position der Merker, gilt sie als nicht fertig.
bool RecoverStagesDone()
  {
   if(Recover_MinBEStages <= 0) return(true);
   for(int i = 0; i < OrdersTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;
      int t = TrackIndex(OrderTicket());
      if(t < 0) return(false);
      if(BitCountBE(g_trkBE[t]) < Recover_MinBEStages) return(false);
     }
   return(true);
  }

//--- Welcher vergangene Betrag gilt als Bezug? Neun Modi, genau wie
//--- im Manager. Rueckgabe ist VORZEICHENBEHAFTET: ein Verlust kommt
//--- als negative Zahl zurueck.
double GetReferenceSignedValue()
  {
   if(Ref_Basis == REF_ALL_TRADES_TODAY) return(g_DailyProfit);

   datetime todayStart = StringToTime(TimeToString(TimeCurrent(), TIME_DATE));
   double sumLossToday = 0.0, sumWinToday = 0.0;
   double sumLossGlobal = 0.0, sumWinGlobal = 0.0, sumGlobalDaily = 0.0;

   for(int i = OrdersHistoryTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderType() != OP_BUY && OrderType() != OP_SELL) continue;
      if(!ManageForeignTrades && OrderMagicNumber() != InpMagic) continue;

      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      bool   today  = (OrderCloseTime() >= todayStart);

      //--- Globale Modi: alle Symbole des Kontos zusammen
      if(Ref_Basis == REF_GLOBAL_DAILY || Ref_Basis == REF_GLOBAL_LOSS_TODAY ||
         Ref_Basis == REF_GLOBAL_WIN_TODAY)
        {
         if(today)
           {
            sumGlobalDaily += profit;
            if(profit < 0.0) sumLossGlobal += profit;
            if(profit > 0.0) sumWinGlobal  += profit;
           }
         continue;
        }

      //--- Symbol-bezogene Modi
      if(OrderSymbol() != _Symbol) continue;
      if(Ref_Basis == REF_LAST_TRADE)      return(profit);
      if(Ref_Basis == REF_LAST_LOSS_TRADE) { if(profit < 0.0) return(profit); continue; }
      if(Ref_Basis == REF_LAST_WIN_TRADE)  { if(profit > 0.0) return(profit); continue; }
      if(Ref_Basis == REF_ALL_LOSS_TODAY)  { if(today && profit < 0.0) sumLossToday += profit; continue; }
      if(Ref_Basis == REF_ALL_WIN_TODAY)   { if(today && profit > 0.0) sumWinToday  += profit; continue; }
     }

   if(Ref_Basis == REF_ALL_LOSS_TODAY)    return(sumLossToday);
   if(Ref_Basis == REF_ALL_WIN_TODAY)     return(sumWinToday);
   if(Ref_Basis == REF_GLOBAL_DAILY)      return(sumGlobalDaily);
   if(Ref_Basis == REF_GLOBAL_LOSS_TODAY) return(sumLossGlobal);
   if(Ref_Basis == REF_GLOBAL_WIN_TODAY)  return(sumWinGlobal);
   return(0.0);
  }

//--- Schliesst nur so viele Lots, wie den Zielbetrag decken. Ein Schluss je
//--- Zyklus, wie bei den Stufen - bleibt etwas offen, kommt der naechste
//--- Zyklus wieder her. Laeuft bewusst ueber DoPartialClose, damit die
//--- Stufen-Merker auf das Nachfolge-Ticket uebergehen.
void RecoverPartialClose(const double target)
  {
   double totalLots = 0.0, totalProfit = 0.0, bigLots = 0.0;
   int bigTicket = -1;

   for(int i = 0; i < OrdersTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;
      totalLots   += OrderLots();
      totalProfit += OrderProfit() + OrderSwap() + OrderCommission();
      if(OrderLots() > bigLots) { bigLots = OrderLots(); bigTicket = OrderTicket(); }
     }

   if(totalLots <= 0.0 || totalProfit <= 0.0 || bigTicket < 0) return;

   double perLot = totalProfit / totalLots;
   if(perLot <= 0.0) return;

   double lotStep = MarketInfo(_Symbol, MODE_LOTSTEP); if(lotStep <= 0.0) lotStep = 0.01;
   int lotDig = 2; if(lotStep >= 1.0) lotDig = 0; else if(lotStep >= 0.1) lotDig = 1;

   //--- Aufrunden: lieber einen Schritt zu viel schliessen als das Ziel verfehlen.
   double needLots = NormalizeDouble(MathCeil((target / perLot) / lotStep) * lotStep, lotDig);
   if(needLots <= 0.0) return;

   if(!OrderSelect(bigTicket, SELECT_BY_TICKET)) return;
   int t = TrackEnsure(bigTicket, OrderOpenTime(), OrderOpenPrice());
   if(t < 0) return;

   double cl = MathMin(needLots, OrderLots());
   if(CloseReason_Log)
      Print("VERLUST-AUSGLEICH (Teil): schwebend ", DoubleToString(g_FloatingMoney, 2),
            " >= Ziel ", DoubleToString(target, 2), ". ", DoubleToString(perLot, 2),
            " je Lot -> ", DoubleToString(cl, lotDig), " von ", DoubleToString(OrderLots(), lotDig),
            " Lot (Ticket ", bigTicket, ") werden geschlossen, der Rest laeuft weiter.");

   DoPartialClose(bigTicket, OrderType(), OrderOpenPrice(), OrderLots(), cl,
                  OrderStopLoss(), OrderTakeProfit(), t);
  }

void CloseAllPositions(const string reason)
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;
      ForceCloseOrder(OrderTicket(), OrderType(), reason);
     }
  }

void CheckProfitTargetClose()
  {
   if(!Recover_Active && !ProfitMult_Active) return;

   double signedRef = GetReferenceSignedValue();
   double target = 0.0;
   bool   haveTarget = false;

   if(Recover_Active && signedRef < 0.0)
     {
      double absLoss = MathAbs(signedRef);
      double t = (Recover_BufferType == BUF_PERCENT)
                 ? absLoss * (1.0 + Recover_BufferValue / 100.0)
                 : absLoss + Recover_BufferValue;
      if(!haveTarget || t > target) { target = t; haveTarget = true; }
     }
   if(ProfitMult_Active)
     {
      double t2 = MathAbs(signedRef) * ProfitMult_Value;
      if(t2 > 0.0 && (!haveTarget || t2 > target)) { target = t2; haveTarget = true; }
     }

   if(!haveTarget || target <= 0.0) return;
   if(g_FloatingMoney < target) return;

   //--- Mindeststufe: solange nicht genug BE-Stufen gelaufen sind, bleibt die
   //--- Position offen und das Stufensystem behaelt seine Teil-Schluesse.
   if(!RecoverStagesDone())
     {
      if(CloseReason_Log)
         Print("VERLUST-AUSGLEICH: Ziel ", DoubleToString(target, 2), " waere erreicht, aber es sind ",
               "noch nicht ", Recover_MinBEStages, " BE-Stufen gelaufen. Wird zurueckgestellt.");
      return;
     }

   if(Recover_PartialOnly) { RecoverPartialClose(target); return; }
   CloseAllPositions("Verlust-Ausgleich, Ziel " + DoubleToString(target, 2) + " erreicht");
  }

//+------------------------------------------------------------------+
//| Der Hauptmotor: alle Positionen dieses Symbols verwalten         |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| SL AUF SEINER LINIE HALTEN                                        |
//+------------------------------------------------------------------+
//--- Das 1 R der Position, einmal eingefroren. Ohne diesen Anker wuerden
//--- die R-Level jedes Mal wandern, wenn der SL nachgezogen wird.
double InitialRisk(const int t, const int ticket, const int otype,
                   const double open, const double curSL)
  {
   if(t >= 0 && g_trkRisk0[t] > 0.0) return(g_trkRisk0[t]);

   double pip = GetPipSize();
   double d = 0.0;
   if(curSL > 0.0)
      d = (otype == OP_BUY) ? (open - curSL) : (curSL - open);

   //--- Noch kein SL eingetragen: der Wert, den der Manager gleich setzen wird.
   if(d <= 0.0)
     {
      double p = GetEffectiveInitialSLPips();
      if(p > 0.0) d = p * pip;
     }
   if(d <= 0.0) return(0.0);

   if(t >= 0)
     {
      g_trkRisk0[t] = d;
      GlobalVariableSet(STM_GV(ticket, "R0"), d);
     }
   return(d);
  }

//--- Auf welchem Level haelt der Halter den Stop? In den beiden
//--- automatischen Modi sucht er unter den eingeschalteten Minus-Levels,
//--- damit der Stop immer auf einer Linie sitzt, die auch zu sehen ist.
double PinLevelValue()
  {
   if(Pin_Mode == PINM_FIXED) return(Pin_Level);

   //--- Mittelwert: alle eingeschalteten Minus-Level zusammen geteilt
   //--- durch ihre Anzahl. Bei -1, -2 und -3 landet der Stop also auf -2.
   if(Pin_Mode == PINM_AVERAGE)
     {
      double sum = 0.0; int cnt = 0;
      for(int a = 1; a <= 17; a++)
        {
         if(!RLevelActive(a)) continue;
         double ma = RLevelMult(a);
         if(ma >= 0.0) continue;
         sum += ma; cnt++;
        }
      return((cnt > 0) ? sum / cnt : -1.0);
     }

   double best = 0.0;
   for(int i = 1; i <= 17; i++)
     {
      if(!RLevelActive(i)) continue;
      double m = RLevelMult(i);
      if(m >= 0.0) continue;
      if(best == 0.0) { best = m; continue; }
      if(Pin_Mode == PINM_NEAREST) { if(m > best) best = m; }
      else                           { if(m < best) best = m; }
     }
   //--- Kein Minus-Level eingeschaltet: dann eben die SL-Linie selbst.
   return(best == 0.0 ? -1.0 : best);
  }

bool PinIsActive(const int t, const int otype, const double open, const double risk)
  {
   if(!Pin_Active || risk <= 0.0) return(false);

   //--- Sobald eine BE-Stufe gefeuert hat, gehoert der Stop ihr.
   if(t >= 0 && g_trkBE[t] != 0) return(false);

   if(Pin_ReleaseRR > 0.0)
     {
      double px = (otype == OP_BUY) ? MarketInfo(_Symbol, MODE_BID)
                                    : MarketInfo(_Symbol, MODE_ASK);
      double profit = (otype == OP_BUY) ? (px - open) : (open - px);
      if(profit >= risk * Pin_ReleaseRR) return(false);
     }
   return(true);
  }

void ManagePositions()
  {
   int modified = 0, skipped = 0;
   double pip = GetPipSize();
   if(pip <= 0.0) return;

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;

      int    ticket = OrderTicket();
      int    otype  = OrderType();
      double open   = OrderOpenPrice();
      double curSL  = OrderStopLoss();
      double curTP  = OrderTakeProfit();
      double lots   = OrderLots();
      double price  = (otype == OP_BUY) ? MarketInfo(_Symbol, MODE_BID) : MarketInfo(_Symbol, MODE_ASK);

      if(price <= 0.0)
        {
         if(TimeCurrent() - g_LastDataWarn >= 60)
           {
            g_LastDataWarn = TimeCurrent();
            Print("KEIN KURS: das Terminal liefert fuer ", _Symbol, " gerade kein Bid/Ask - ",
                  "die Position wird solange nicht verwaltet.");
           }
         skipped++; continue;
        }

      double orderProfit = OrderProfit() + OrderSwap() + OrderCommission();

      //--- Einzel-Schluesse nach Geldbetrag
      if(SingleTP_Active && SingleTP_Target > 0.0 && orderProfit >= SingleTP_Target)
        { ForceCloseOrder(ticket, otype, "Single TP " + DoubleToString(SingleTP_Target, 2)); continue; }
      if(SingleSL_Active && SingleSL_Loss > 0.0 && orderProfit <= -SingleSL_Loss)
        { ForceCloseOrder(ticket, otype, "Single SL " + DoubleToString(SingleSL_Loss, 2)); continue; }

      double profit = (otype == OP_BUY) ? (price - open) / pip : (open - price) / pip;

      //--- Eingefrorener ATR fuer Modus 1
      int tTrk = TrackEnsure(ticket, OrderOpenTime(), open);
      double atrslFrozen = (ATRSL_Mode == ATRSL_ENTRY_OPEN && tTrk >= 0) ? g_trkR[tTrk] : 0.0;

      //--- Absolute Kursmarken pruefen: eine Marke auf der falschen Preisseite
      //--- waere unbrauchbar. Sie wird verworfen, aber gemeldet.
      bool absSLOn = (AbsLevels_Active && AbsLevels_SL_Price > 0.0);
      bool absTPOn = (AbsLevels_Active && AbsLevels_TP_Price > 0.0);
      if(absSLOn && ((otype == OP_BUY && AbsLevels_SL_Price >= price) ||
                     (otype == OP_SELL && AbsLevels_SL_Price <= price)))
        {
         absSLOn = false;
         if(AbsLevels_Log && TimeCurrent() - g_LastAbsWarn >= 60)
           {
            g_LastAbsWarn = TimeCurrent();
            Print("KURSMARKEN: SL-Marke ", DoubleToString(AbsLevels_SL_Price, g_digits),
                  " liegt auf der falschen Seite des Kurses - wird ignoriert.");
           }
        }
      if(absTPOn && ((otype == OP_BUY && AbsLevels_TP_Price <= price) ||
                     (otype == OP_SELL && AbsLevels_TP_Price >= price)))
        {
         absTPOn = false;
         if(AbsLevels_Log && TimeCurrent() - g_LastAbsWarn >= 60)
           {
            g_LastAbsWarn = TimeCurrent();
            Print("KURSMARKEN: TP-Marke ", DoubleToString(AbsLevels_TP_Price, g_digits),
                  " liegt auf der falschen Seite des Kurses - wird ignoriert.");
           }
        }

      //--- HANDEINGRIFF ERKENNEN: weicht der Broker-SL von dem ab, was der EA
      //--- zuletzt selbst geschrieben hat, hat ihn ein Mensch verschoben.
      bool manualHold = false;
      if(ManualSL_Allow && tTrk >= 0)
        {
         double prevEaSL = g_trkLastSL[tTrk];
         if(curSL > 0.0 && prevEaSL > 0.0)
           {
            double tolPr = ManualSL_TolerancePips * pip;
            if(tolPr < pip * 2.0) tolPr = pip * 2.0;
            if(MathAbs(curSL - prevEaSL) > tolPr)
              {
               bool movedWider = (otype == OP_BUY) ? (curSL < prevEaSL) : (curSL > prevEaSL);
               if((movedWider && ManualSL_AllowWider) || (!movedWider && ManualSL_AllowCloser))
                 {
                  g_trkManual[tTrk] = 1;
                  g_trkBestSL[tTrk] = curSL;
                  g_trkLastSL[tTrk] = curSL;
                  TrackSave(tTrk);
                  if(ManualSL_Log)
                     Print("HAND-SL: Ticket ", ticket, " SL wurde von Hand ",
                           (movedWider ? "weiter weg" : "naeher heran"), " auf ",
                           DoubleToString(curSL, g_digits), " gesetzt. Wird uebernommen.");
                 }
               else if(ManualSL_Log)
                  Print("HAND-SL: Ticket ", ticket, " Verschiebung ",
                        (movedWider ? "weiter weg" : "naeher heran"),
                        " ist gesperrt - der EA holt den SL zurueck.");
              }
           }
         manualHold = (g_trkManual[tTrk] == 1);
        }

      double slPipsEff = GetEffectiveInitialSLPipsEx(atrslFrozen);
      double tpPipsEff = GetEffectiveInitialTPPipsEx(atrslFrozen);

      bool atrslOn = (ATRSL_Mode != ATRSL_OFF && slPipsEff > 0.0);
      if(atrslOn && ATRSL_OnlyIfNoSL && curSL > 0.0) atrslOn = false;

      double initialSL = 0.0;
      if(slPipsEff > 0.0)
         initialSL = NormalizeDouble((otype == OP_BUY) ? open - slPipsEff * pip
                                                       : open + slPipsEff * pip, g_digits);

      double finalSL = (curSL > 0.0) ? curSL : initialSL;
      //--- Hat der Manager keinen eigenen TP (ATR-TP aus und TP_Pips = 0),
      //--- bleibt der TP stehen, der schon an der Order haengt. Vorher schrieb
      //--- er hier eine 0 und loeschte damit bei jedem Tick genau den TP, den
      //--- der Einstieg aus Gruppe 13 gerade gesetzt hatte. Der SL wird zwei
      //--- Zeilen darueber schon immer so behandelt.
      //--- Einen TP bewusst WEGNEHMEN geht ueber Gruppe 13, Modus 4.
      double finalTP = (tpPipsEff > 0.0)
                       ? NormalizeDouble((otype == OP_BUY) ? open + tpPipsEff * pip
                                                           : open - tpPipsEff * pip, g_digits)
                       : curTP;

      //--- Ziel-SL des Modus: 3 haengt am aktuellen Preis, 1 und 2 am Einstieg
      double atrslTarget = 0.0;
      if(atrslOn)
        {
         if(ATRSL_Mode == ATRSL_PRICE_LIVE)
            atrslTarget = NormalizeDouble((otype == OP_BUY) ? price - slPipsEff * pip
                                                            : price + slPipsEff * pip, g_digits);
         else
            atrslTarget = initialSL;
        }

      //--- Aufweiten nur, solange der SL noch auf der Verlustseite steht
      bool atrslWiden = false;
      if(atrslOn && ATRSL_AllowWiden && atrslTarget > 0.0)
        {
         if(curSL <= 0.0) atrslWiden = true;
         else if(otype == OP_BUY  && curSL < open) atrslWiden = true;
         else if(otype == OP_SELL && curSL > open) atrslWiden = true;
        }
      if(atrslWiden && ATRSL_Mode == ATRSL_PRICE_LIVE && initialSL > 0.0)
        {
         if(otype == OP_BUY  && atrslTarget < initialSL) atrslTarget = initialSL;
         if(otype == OP_SELL && atrslTarget > initialSL) atrslTarget = initialSL;
        }

      bool strictSL = (StrictMode_Active && slPipsEff > 0.0);
      if(absSLOn)     strictSL = false;
      if(ATRSL_Mode != ATRSL_OFF && ATRSL_OnlyIfNoSL && curSL > 0.0) strictSL = false;
      if(manualHold)  strictSL = false;

      if(strictSL)
        {
         double expectedSL = NormalizeDouble((otype == OP_BUY) ? open - slPipsEff * pip
                                                                : open + slPipsEff * pip, g_digits);
         if((otype == OP_BUY && expectedSL > curSL) || (otype == OP_SELL && expectedSL < curSL))
            if(MathAbs(curSL - expectedSL) > pip) finalSL = expectedSL;
        }

      if(atrslTarget > 0.0 && !manualHold && !absSLOn)
        {
         if(atrslWiden) finalSL = atrslTarget;
         else if(otype == OP_BUY  && (finalSL <= 0.0 || atrslTarget > finalSL)) finalSL = atrslTarget;
         else if(otype == OP_SELL && (finalSL <= 0.0 || atrslTarget < finalSL)) finalSL = atrslTarget;
        }

      if(StrictMode_Active && tpPipsEff > 0.0 && !absTPOn)
        {
         double expectedTP = NormalizeDouble((otype == OP_BUY) ? open + tpPipsEff * pip
                                                                : open - tpPipsEff * pip, g_digits);
         if(MathAbs(curTP - expectedTP) > pip) finalTP = expectedTP;
        }

      //--- Stufen oder Legacy BE/TS
      if(!Stages_Active)
        {
         double beSL = 0.0;
         if(g_BE_On && BE_Active && profit >= BE_Trigger && AbsBEAllowed())
            beSL = NormalizeDouble(open + (otype == OP_BUY ? BE_Shift : -BE_Shift) * pip, g_digits);

         double trailSL = 0.0;
         if(g_TS_On && TS_Active && profit >= TS_Trigger && AbsTSAllowed())
            trailSL = NormalizeDouble((otype == OP_BUY) ? price - TS_Distance * pip
                                                        : price + TS_Distance * pip, g_digits);

         if(beSL > 0.0)
           { if((otype == OP_BUY && beSL > finalSL) || (otype == OP_SELL && beSL < finalSL)) finalSL = beSL; }

         if(trailSL > 0.0)
           {
            bool move = false;
            if(otype == OP_BUY  && trailSL > finalSL && (trailSL - finalSL) >= TS_Step * pip) move = true;
            if(otype == OP_SELL && trailSL < finalSL && (finalSL - trailSL) >= TS_Step * pip) move = true;
            if(move) finalSL = trailSL;
           }
        }
      else
        {
         if(ProcessStages(ticket, otype, open, price, lots, profit, pip, finalTP, finalSL))
           { modified++; g_TotalModified++; continue; }
        }

      if(curSL > 0.0 && !atrslWiden)
        {
         if(otype == OP_BUY  && finalSL < curSL) finalSL = curSL;
         if(otype == OP_SELL && finalSL > curSL) finalSL = curSL;
        }
      if(finalSL == 0.0) finalSL = curSL;

      //--- NACHZIEHEN, unabhaengig von der Erledigt-Markierung
      if(StrictSL_CatchUpStages && Stages_Active && tTrk >= 0 && !absSLOn && AbsBEAllowed())
        {
         double RbeChk = ATRSL_StageBasisPips(g_trkR[tTrk]);
         if(RbeChk > 0.0)
           {
            int dueStage = 0;
            double catchUp = StageCatchUpSL(otype, open, profit, pip, RbeChk, dueStage);
            if(catchUp > 0.0)
              {
               if(!g_BE_On)
                 {
                  //--- Der BE-Button ist eine bewusste Entscheidung. Sie wird
                  //--- respektiert - aber nicht mehr stillschweigend.
                  if(StrictSL_LogCatchUp && TimeCurrent() - g_LastCatchUpWarn >= 60)
                    {
                     g_LastCatchUpWarn = TimeCurrent();
                     Print("ACHTUNG: BE-Stufe ", dueStage, " waere faellig (Gewinn ",
                           DoubleToString(profit, 0), "P = ", DoubleToString(profit / RbeChk, 2),
                           "R), aber der BE-Button im Dashboard ist AUS.");
                    }
                 }
               else
                 {
                  bool needCatch = (otype == OP_BUY) ? (catchUp > finalSL)
                                                     : (finalSL <= 0.0 || catchUp < finalSL);
                  if(needCatch)
                    {
                     if(StrictSL_LogCatchUp)
                        Print("NACHGEZOGEN: Ticket ", ticket, " Gewinn ", DoubleToString(profit, 0),
                              "P = ", DoubleToString(profit / RbeChk, 2), "R -> BE-Stufe ", dueStage,
                              " verlangt SL ", DoubleToString(catchUp, g_digits), ".");
                     finalSL = catchUp;
                    }
                 }
              }
           }
        }

      //--- STRUKTUR-SL: Kerze und gleitende Linie. Beide sitzen HINTER den
      //--- Stufen und ziehen den SL im Normalfall nur enger.
      bool structWiden = false;
      int csShift = -1;
      double csLvl = CandleSL_Level(otype, price, pip, csShift);
      if(csLvl > 0.0 && !absSLOn)
        {
         bool tighter = (otype == OP_BUY) ? (csLvl > finalSL) : (finalSL <= 0.0 || csLvl < finalSL);
         if(tighter || !CandleSL_OnlyTighten)
           {
            if(!tighter) structWiden = true;
            if(CandleSL_Log)
               Print("KERZEN-SL: Ticket ", ticket, " ", ATR_TfToString((int)CandleSL_Timeframe),
                     " Kerze ", csShift, " -> SL ", DoubleToString(csLvl, g_digits),
                     " (vorher ", DoubleToString(finalSL, g_digits), ")");
            finalSL = csLvl;
           }
        }

      double emLvl = EmaSL_Level(otype, pip);
      if(emLvl > 0.0 && !absSLOn)
        {
         bool tighter = (otype == OP_BUY) ? (emLvl > finalSL) : (finalSL <= 0.0 || emLvl < finalSL);
         if(tighter || !EmaSL_OnlyTighten)
           {
            if(!tighter) structWiden = true;
            if(EmaSL_Log)
               Print("EMA-SL: Ticket ", ticket, " Linie ", DoubleToString(EmaSL_Value(), g_digits),
                     " -> SL ", DoubleToString(emLvl, g_digits),
                     " (vorher ", DoubleToString(finalSL, g_digits), ")");
            finalSL = emLvl;
           }
        }

      if(manualHold && ManualSL_KeepAgainstStages) finalSL = curSL;

      //--- SL-RUECKHOLUNG
      if(StrictSL_Enforce && tTrk >= 0 && !absSLOn)
        {
         double bestSL = g_trkBestSL[tTrk];
         double tolPr  = StrictSL_TolerancePips * pip; if(tolPr < 0.0) tolPr = 0.0;

         if(atrslWiden || structWiden)
           {
            //--- der EA weitet hier bewusst auf: gemerkten Stand mitziehen,
            //--- sonst liefe der Modus gegen die eigene Rueckholung.
            if(MathAbs(bestSL - finalSL) > pip) { g_trkBestSL[tTrk] = finalSL; TrackSave(tTrk); }
           }
         else if(bestSL > 0.0 && !manualHold)
           {
            bool pullBack = false;
            if(otype == OP_BUY  && finalSL < bestSL - tolPr) pullBack = true;
            if(otype == OP_SELL && finalSL > bestSL + tolPr) pullBack = true;
            if(pullBack)
              {
               if(StrictSL_LogRestore)
                  Print("STRICT-SL: Ticket ", ticket, " SL steht auf ", DoubleToString(curSL, g_digits),
                        " - erreicht war ", DoubleToString(bestSL, g_digits), ". Wird zurueckgeholt.");
               finalSL = bestSL;
              }
           }

         if(finalSL > 0.0)
           {
            bool better = (otype == OP_BUY) ? (finalSL > g_trkBestSL[tTrk])
                                            : (g_trkBestSL[tTrk] <= 0.0 || finalSL < g_trkBestSL[tTrk]);
            if(better) { g_trkBestSL[tTrk] = finalSL; TrackSave(tTrk); }
           }
        }

      //--- SL-HALTER: solange er greift, setzt er den Stop auf seine Linie -
      //--- auch weiter weg. Er steht vor den Kursmarken, damit eine gesetzte
      //--- Marke weiterhin das letzte Wort behaelt.
      double pinRisk = InitialRisk(tTrk, ticket, otype, open, curSL);
      bool   pinHit  = false;
      double pinLvl  = 0.0;
      if(PinIsActive(tTrk, otype, open, pinRisk))
        {
         pinLvl = PinLevelValue();
         double pinWant = NormalizeDouble((otype == OP_BUY) ? open + pinRisk * pinLvl
                                                            : open - pinRisk * pinLvl, g_digits);
         double pinTol = Pin_TolPips * pip; if(pinTol < Point) pinTol = Point;
         if(curSL <= 0.0 || MathAbs(curSL - pinWant) > pinTol)
           { finalSL = pinWant; pinHit = true; }
         else
            finalSL = curSL;
        }

      //--- ABSOLUTE KURSMARKEN haben das letzte Wort. Bewusst hier ganz am
      //--- Ende: alle anderen Quellen haben schon gerechnet, keine kann die
      //--- Marke mehr verschieben. Genau darum steht sie dann auch still.
      if(absSLOn) finalSL = NormalizeDouble(AbsLevels_SL_Price, g_digits);
      if(absTPOn) finalTP = NormalizeDouble(AbsLevels_TP_Price, g_digits);

      if(MathAbs(finalTP) < pip) finalTP = 0.0;

      bool needSL = (curSL == 0.0) || (MathAbs(curSL - finalSL) > pip * 2.0);
      bool needTP = (MathAbs(curTP - finalTP) > pip * 2.0);
      if(!needSL && !needTP) { skipped++; continue; }

      double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * pip;
      bool ok = true;
      if(finalSL > 0.0)
        {
         if(otype == OP_BUY  && (price - finalSL) < minDist) ok = false;
         if(otype == OP_SELL && (finalSL - price) < minDist) ok = false;
        }
      if(finalTP > 0.0)
        {
         if(otype == OP_BUY  && (finalTP - price) < minDist) ok = false;
         if(otype == OP_SELL && (price - finalTP) < minDist) ok = false;
        }
      if(!ok) { skipped++; continue; }

      if(OrderModify(ticket, open, finalSL, finalTP, 0, clrNONE))
        {
         if(tTrk >= 0) { g_trkLastSL[tTrk] = finalSL; TrackSave(tTrk); }
         modified++; g_TotalModified++;
         //--- Erst jetzt melden. Vorher waere es eine Absichtserklaerung,
         //--- keine Tatsache - und bei jedem Tick eine neue Zeile.
         if(pinHit && Pin_Log)
            Print("SL-HALTER: Ticket ", ticket, "  ", DoubleToString(curSL, g_digits),
                  " -> ", DoubleToString(finalSL, g_digits),
                  "  (", DoubleToString(pinLvl, 2), " R)");
        }
      else
        {
         skipped++;
         if(DebugLog) Print("OrderModify Fehler ", GetLastError(), " bei Ticket ", ticket);
        }
     }

   g_TotalSkipped = skipped;
  }
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   TAGESWECHSEL, KENNZAHLEN UND STATISTIK                         #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+
void CheckNewDay()
  {
   int doy = TimeDayOfYear(TimeCurrent());
   if(doy != g_dayOfYear)
     {
      g_dayOfYear      = doy;
      g_dayStartEquity = AccountEquity();
      g_dayBlocked     = false;
     }

   double eq = AccountEquity();
   if(eq > g_stPeakEquity) g_stPeakEquity = eq;
   double dd = g_stPeakEquity - eq;
   if(dd > g_stMaxDd) g_stMaxDd = dd;

   if(InpMaxDailyLossPct <= 0.0 || g_dayStartEquity <= 0.0) return;

   double lossPct = (g_dayStartEquity - eq) / g_dayStartEquity * 100.0;
   if(lossPct >= InpMaxDailyLossPct && !g_dayBlocked)
     {
      g_dayBlocked = true;
      PrintFormat("TAGESVERLUSTLIMIT erreicht (%.2f%%) - heute keine neuen Trades.", lossPct);
     }
  }

//--- Trades des HEUTIGEN Tages. Genau wie im Manager: was heute
//--- geschlossen wurde, zaehlt - alles davor nicht.
void CountDailyTrades()
  {
   g_DailyTrades = 0; g_DailyWins = 0; g_DailyLosses = 0; g_DailyProfit = 0.0;
   datetime todayStart = StringToTime(TimeToString(TimeCurrent(), TIME_DATE));

   for(int i = 0; i < OrdersHistoryTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderType() != OP_BUY && OrderType() != OP_SELL) continue;
      if(OrderSymbol() != _Symbol)                        continue;
      if(OrderCloseTime() < todayStart)                   continue;
      if(!ManageForeignTrades && OrderMagicNumber() != InpMagic) continue;

      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      g_DailyTrades++;
      g_DailyProfit += profit;
      if(profit > 0.0)      g_DailyWins++;
      else if(profit < 0.0) g_DailyLosses++;
     }
  }

//--- Drawdown der heutigen GEWINN-Trades: wie weit lief die Position ins
//--- Minus, bevor sie im Plus geschlossen wurde. Das ist die Zahl, an der
//--- man sieht, ob der SL zu eng sitzt.
void CalculateDrawdown()
  {
   if(!Show_DashboardDrawdown) return;
   if(TimeCurrent() - g_LastDrawdownCalc < Drawdown_CalcInterval) return;

   g_MinDrawdown = 999999.0; g_AvgDrawdown = 0.0; g_MaxDrawdown = 0.0;
   double sumDD = 0.0; int winCount = 0;
   datetime todayStart = StringToTime(TimeToString(TimeCurrent(), TIME_DATE));

   double tickValue = MarketInfo(_Symbol, MODE_TICKVALUE);
   double tickSize  = MarketInfo(_Symbol, MODE_TICKSIZE);
   double pipSize   = GetPipSize();
   if(tickValue <= 0.0 || tickSize <= 0.0 || pipSize <= 0.0) { g_LastDrawdownCalc = TimeCurrent(); return; }

   for(int i = 0; i < OrdersHistoryTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderType() != OP_BUY && OrderType() != OP_SELL) continue;
      if(OrderSymbol() != _Symbol)                        continue;
      if(OrderCloseTime() < todayStart)                   continue;
      if(!ManageForeignTrades && OrderMagicNumber() != InpMagic) continue;

      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      if(profit <= 0.0) continue;

      datetime openTime = OrderOpenTime(), closeTime = OrderCloseTime();
      double   openPrice = OrderOpenPrice(), lots = OrderLots();
      int      otype = OrderType();

      int startBar = iBarShift(_Symbol, Drawdown_Timeframe, openTime,  false);
      int endBar   = iBarShift(_Symbol, Drawdown_Timeframe, closeTime, false);
      if(startBar < 0 || endBar < 0) continue;

      double maxDDMoney = 0.0, maxDDPips = 0.0;
      for(int bar = startBar; bar >= endBar; bar--)
        {
         double barPrice = (otype == OP_BUY) ? iLow(_Symbol, Drawdown_Timeframe, bar)
                                             : iHigh(_Symbol, Drawdown_Timeframe, bar);
         double diff = (otype == OP_BUY) ? (openPrice - barPrice) : (barPrice - openPrice);
         if(diff > 0.0)
           {
            double dm = (diff / tickSize) * tickValue * lots;
            if(dm > maxDDMoney) { maxDDMoney = dm; maxDDPips = diff / pipSize; }
           }
        }

      double maxDD = Drawdown_ShowInPips ? maxDDPips : maxDDMoney;
      sumDD += maxDD; winCount++;
      if(maxDD < g_MinDrawdown) g_MinDrawdown = maxDD;
      if(maxDD > g_MaxDrawdown) g_MaxDrawdown = maxDD;
     }

   if(winCount > 0) g_AvgDrawdown = sumDD / winCount;
   else             { g_MinDrawdown = 0.0; g_MaxDrawdown = 0.0; }
   g_LastDrawdownCalc = TimeCurrent();
  }

//--- Was kostet es, wenn ALLE offenen SL treffen - und was bringt es,
//--- wenn alle TP treffen. Beides in Geld und in Pips.
void CalculateEstimatedLossProfit()
  {
   g_EstLossMoney = 0.0; g_EstProfitMoney = 0.0;
   g_EstLossPips  = 0.0; g_EstProfitPips  = 0.0;

   double pip       = GetPipSize();
   double tickValue = MarketInfo(_Symbol, MODE_TICKVALUE);
   double tickSize  = MarketInfo(_Symbol, MODE_TICKSIZE);
   if(pip <= 0.0 || tickValue <= 0.0 || tickSize <= 0.0) return;

   for(int j = 0; j < OrdersTotal(); j++)
     {
      if(!OrderSelect(j, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;

      double sl = OrderStopLoss(), tp = OrderTakeProfit();
      double open = OrderOpenPrice(), lots = OrderLots();
      int    otype = OrderType();

      if(sl > 0.0)
        {
         double pd = (otype == OP_BUY) ? (open - sl) : (sl - open);
         if(pd > 0.0) { g_EstLossMoney -= (pd / tickSize) * tickValue * lots; g_EstLossPips -= pd / pip; }
        }
      if(tp > 0.0)
        {
         double pd2 = (otype == OP_BUY) ? (tp - open) : (open - tp);
         if(pd2 > 0.0) { g_EstProfitMoney += (pd2 / tickSize) * tickValue * lots; g_EstProfitPips += pd2 / pip; }
        }
     }
  }

void CalculateFloating()
  {
   g_FloatingMoney = 0.0; g_FloatingPips = 0.0;
   g_FloatingMoneyBuy = 0.0; g_FloatingMoneySell = 0.0;
   g_FloatingPipsBuy  = 0.0; g_FloatingPipsSell  = 0.0;

   double pip = GetPipSize();

   for(int j = 0; j < OrdersTotal(); j++)
     {
      if(!OrderSelect(j, SELECT_BY_POS, MODE_TRADES)) continue;
      if(!OrderIsOurs()) continue;

      double profit = OrderProfit() + OrderSwap() + OrderCommission();
      g_FloatingMoney += profit;
      if(pip <= 0.0) continue;

      double open  = OrderOpenPrice();
      double price = (OrderType() == OP_BUY) ? MarketInfo(_Symbol, MODE_BID) : MarketInfo(_Symbol, MODE_ASK);
      double pips  = (OrderType() == OP_BUY) ? (price - open) / pip : (open - price) / pip;
      g_FloatingPips += pips;

      if(OrderType() == OP_BUY) { g_FloatingMoneyBuy  += profit; g_FloatingPipsBuy  += pips; }
      else                      { g_FloatingMoneySell += profit; g_FloatingPipsSell += pips; }
     }
  }

//--- Spread mitschreiben: aktuell, kleinster, groesster, Durchschnitt.
//--- Wird zu jedem Tageswechsel zurueckgesetzt.
void TrackSpreads()
  {
   datetime todayStart = StringToTime(TimeToString(TimeCurrent(), TIME_DATE));
   if(todayStart != g_LastSpreadReset)
     {
      g_MinSpread = 999999; g_MaxSpread = 0; g_SumSpread = 0.0; g_SpreadCount = 0;
      g_LastSpreadReset = todayStart;
     }

   int spread = (int)MarketInfo(_Symbol, MODE_SPREAD);
   if(spread <= 0) return;

   g_CurrentSpread = spread;
   if(spread < g_MinSpread) g_MinSpread = spread;
   if(spread > g_MaxSpread) g_MaxSpread = spread;
   g_SumSpread += spread;
   g_SpreadCount++;
  }

int GetAvgSpread()
  {
   if(g_SpreadCount == 0) return(0);
   return((int)(g_SumSpread / g_SpreadCount));
  }

//--- Gesamt-Historie (nicht nur heute) fuer den unteren Statistik-Block.
void RefreshStats(const bool force)
  {
   if(!force && TimeCurrent() - g_statsLast < StatsRefreshSec) return;
   g_statsLast = TimeCurrent();

   g_stTotal = 0; g_stWins = 0; g_stLosses = 0;
   g_stPl = 0.0; g_stGrossWin = 0.0; g_stGrossLoss = 0.0;
   g_stBest = 0.0; g_stWorst = 0.0;

   for(int i = 0; i < OrdersHistoryTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderSymbol() != _Symbol)                     continue;
      if(OrderType() > OP_SELL)                        continue;
      if(!ManageForeignTrades && OrderMagicNumber() != InpMagic) continue;

      double pl = OrderProfit() + OrderSwap() + OrderCommission();
      g_stTotal++;
      g_stPl += pl;

      if(pl >= 0.0) { g_stWins++;   g_stGrossWin  += pl; }
      else          { g_stLosses++; g_stGrossLoss += -pl; }

      if(pl > g_stBest)  g_stBest  = pl;
      if(pl < g_stWorst) g_stWorst = pl;
     }
  }

//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   DASHBOARD                                                      #
//| #                                                                  #
//| #   Oben 1:1 der SL/TP-Manager, darunter der 8-EMA-Block.          #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+
string DirText(const int d)
  {
   if(d > 0) return(Text_DbTrendBull);
   if(d < 0) return(Text_DbTrendBear);
   return(Text_DbTrendFlat);
  }

color DirColor(const int d)
  {
   if(d > 0) return(Color_DbTrendBull);
   if(d < 0) return(Color_DbTrendBear);
   return(Color_DbTrendFlat);
  }

string DirArrow(const int d)
  {
   if(d > 0) return("^");
   if(d < 0) return("v");
   return("-");
  }

string StructText(const int d)
  {
   if(d > 0) return("HH/HL");
   if(d < 0) return("LH/LL");
   return("Range");
  }

string Pad(const string s, const int len)
  {
   string r = s;
   while(StringLen(r) < len) r = r + " ";
   return(r);
  }

//+------------------------------------------------------------------+
//| Filter-Uebersicht: was laesst ein einzelner Filter durch?        |
//|                                                                   |
//| Maske: Bit 1 = Long erlaubt, Bit 2 = Short erlaubt. 3 heisst also |
//| "dieser Filter blockiert nichts", 0 heisst "beide Seiten zu".     |
//+------------------------------------------------------------------+
int DirMask(const int d)
  {
   if(d > 0) return(1);
   if(d < 0) return(2);
   return(0);
  }

string FilterMaskText(const int mask)
  {
   if(mask == 3) return(Text_DbFilterBoth);
   if(mask == 1) return(Text_DbFilterLong);
   if(mask == 2) return(Text_DbFilterShort);
   return(Text_DbFilterNone);
  }

color FilterMaskColor(const bool active, const int mask)
  {
   if(!active)   return(Color_DbFilterOff);
   if(mask == 1) return(Color_DbTrendBull);
   if(mask == 2) return(Color_DbTrendBear);
   if(mask == 3) return(Color_DbTrendFlat);
   return(Color_DbDirBlock);
  }

//--- Jede Spalte wird eingefasst - im Minus-Stil des Managers also "-AN-".
string FiltCell(const string s) { return(Text_DbFilterWrap + s + Text_DbFilterWrap); }

//--- Eine Zeile der Uebersicht. dirText leer = aus der Maske ableiten.
string FilterRowText(const string name, const string info, const string grp,
                     const bool active, const int mask, const string dirText)
  {
   string label = name;
   if(Show_DbFilterTfInfo && info != "") label = label + Text_DbFilterSep + info;
   return(" " + Pad(FiltCell(label), DbFilter_ColName) +
          Pad(FiltCell(Text_DbFilterGrpL + grp + Text_DbFilterGrpR), DbFilter_ColGrp) +
          Pad(FiltCell(active ? Text_DbFilterOn : Text_DbFilterOff), DbFilter_ColState) +
          FiltCell((dirText != "") ? dirText : FilterMaskText(mask)));
  }


string EntryModeText()
  {
   switch(InpEntryMode)
     {
      case ENTRY_REJECTION:    return("0 Rejection");
      case ENTRY_CROSS:        return("1 Close-Cross");
      case ENTRY_PATTERN:      return("2 Muster");
      case ENTRY_REJ_OR_CROSS: return("3 Rej. ODER Cross");
      case ENTRY_REJ_AND_PAT:  return("4 Rej. UND Muster");
      case ENTRY_REJ_OR_PAT:   return("5 Rej. ODER Muster");
      case ENTRY_ALL:          return("6 Alles");
     }
   return("?");
  }

string ColorModeText()
  {
   switch(InpColorMode)
     {
      case COLOR_ANY:     return("0 egal");
      case COLOR_MATCH:   return("1 passend");
      case COLOR_INVERSE: return("2 invertiert");
     }
   return("?");
  }

//--- Broker-Zusatz am Symbolnamen erkennen (".m", "#", "pro" ...).
//--- Das ist die Zeile, die im Manager "Suffix" heisst.
string SymbolSuffix()
  {
   string s = _Symbol;
   int len = StringLen(s);
   if(len <= 6) return("");
   //--- Die ersten sechs Zeichen sind der Basisname, alles danach ist Zusatz.
   return(StringSubstr(s, 6));
  }

//+------------------------------------------------------------------+
//| Objekt-Helfer                                                    |
//+------------------------------------------------------------------+
int DashboardMaxChars()
  {
   int m = Dashboard_MaxChars;
   if(m < 10) m = 10;
   if(m > 63) m = 63;
   return(m);
  }

void WarnIfTooLong(const string what, const string text)
  {
   if(!Dashboard_WarnTooLong) return;
   if(StringLen(text) <= DashboardMaxChars()) return;
   Print("DASHBOARD: ", what, " ist ", StringLen(text), " Zeichen lang - MT4 zeigt nur ",
         DashboardMaxChars(), ". Dashboard_AutoWrap einschalten oder Texte kuerzen.");
  }

//--- Pixelbreite eines Textes in der Dashboard-Schrift.
int DashboardTextWidth(const string text, const int fontSize)
  {
   uint w = 0, h = 0;
   TextSetFont("Arial Bold", -fontSize * 10);
   if(!TextGetSize(text, w, h)) return((int)(StringLen(text) * fontSize * 0.62));
   return((int)w);
  }

void SetLabel(const string key, const int x, const int y, const string text,
              const color clr, const int fs)
  {
   string name = DB_PREFIX + key;
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetText(name, text, fs, "Arial Bold", clr);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
  }

void SetText(const string key, const string text, const color clr, const int fs)
  {
   string name = DB_PREFIX + key;
   if(ObjectFind(0, name) < 0) return;
   ObjectSetText(name, text, fs, "Arial Bold", clr);
  }

void CreateBtn(const string key, const string text, const int x, const int y,
               const int w, const int h, const color bgClr, const color txtClr, const int fontSize)
  {
   string name = DB_PREFIX + key;
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetString (0, name, OBJPROP_TEXT, text);
   ObjectSetString (0, name, OBJPROP_FONT, "Arial Bold");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, txtClr);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bgClr);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, false);
   ObjectSetInteger(0, name, OBJPROP_STATE, false);
  }

//+------------------------------------------------------------------+
//| Button-Zustaende ueberleben Timeframe-Wechsel und Neustart        |
//+------------------------------------------------------------------+
string BtnStateKey(const string what) { return("E8TC_BTN_" + _Symbol + "_" + what); }

void SaveButtonStates()
  {
   GlobalVariableSet(BtnStateKey("PWR"), g_Powered   ? 1.0 : 0.0);
   GlobalVariableSet(BtnStateKey("BE"),  g_BE_On     ? 1.0 : 0.0);
   GlobalVariableSet(BtnStateKey("TS"),  g_TS_On     ? 1.0 : 0.0);
   GlobalVariableSet(BtnStateKey("MIN"), g_Minimized ? 1.0 : 0.0);
  }

void LoadButtonStates()
  {
   if(GlobalVariableCheck(BtnStateKey("PWR"))) g_Powered   = (GlobalVariableGet(BtnStateKey("PWR")) > 0.5);
   else                                        g_Powered   = Button_Power_DefaultOn;
   if(GlobalVariableCheck(BtnStateKey("BE")))  g_BE_On     = (GlobalVariableGet(BtnStateKey("BE"))  > 0.5);
   else                                        g_BE_On     = Button_BE_DefaultOn;
   if(GlobalVariableCheck(BtnStateKey("TS")))  g_TS_On     = (GlobalVariableGet(BtnStateKey("TS"))  > 0.5);
   else                                        g_TS_On     = Button_TS_DefaultOn;
   if(GlobalVariableCheck(BtnStateKey("MIN"))) g_Minimized = (GlobalVariableGet(BtnStateKey("MIN")) > 0.5);
   else                                        g_Minimized = Button_Min_DefaultOn;

   //--- Ohne sichtbaren Button gaebe es keinen Weg zurueck aus dem
   //--- eingeklappten Zustand.
   if(!Button_Min_Show) g_Minimized = false;

   //--- Dasselbe beim Power-Button, nur folgenschwerer: ein gespeichertes AUS
   //--- wuerde den Handel stilllegen, ohne dass es einen Knopf gaebe, der ihn
   //--- wieder anschaltet. Ohne Button entscheidet daher der Input.
   if(!Button_Power_Show)
     {
      g_Powered = Button_Power_DefaultOn;
      Print("BUTTONS: Power-Button ist ausgeblendet - der Handel folgt fest ",
            "Button_Power_DefaultOn = ", (Button_Power_DefaultOn ? "AN" : "AUS"), ".");
     }
  }

//--- Reihenfolge von links nach rechts: ON | BE | TS | R | [-]
void DrawButtons()
  {
   int x = Dashboard_X, y = Dashboard_Y, w = Dashboard_Width;
   int by = y + Button_Y_Offset;
   int bgRight = x + w - 6;

   int wBE  = Button_BE_Show    ? Button_Width_BE       : 0;
   int wTS  = Button_TS_Show    ? Button_Width_TS       : 0;
   int gBE  = Button_BE_Show    ? Button_Gap            : 0;
   int gTS  = Button_TS_Show    ? Button_Gap            : 0;
   int wMin = Button_Min_Show   ? Button_Width_Minimize : 0;
   int gMin = Button_Min_Show   ? Button_Gap            : 0;
   int wRst = Button_Reset_Show ? Button_Width_Reset    : 0;

   int xMin   = bgRight - Button_RightMargin - wMin;
   int xReset = xMin   - gMin - wRst;
   int xTS    = xReset - gTS  - wTS;
   int xBE    = xTS    - gBE  - wBE;
   int xPower = xBE    - Button_Gap - Button_Width_Power;

   if(Button_Power_Show)
      CreateBtn("PWRBTN", g_Powered ? Text_ButtonPowerOn : Text_ButtonPowerOff,
                xPower, by, Button_Width_Power, Button_Height,
                g_Powered ? Color_ButtonPowerOn : Color_ButtonPowerOff,
                g_Powered ? ColorTxt_ButtonPowerOn : ColorTxt_ButtonPowerOff, Button_Font_Power);
   else ObjectDelete(0, DB_PREFIX + "PWRBTN");

   if(Button_BE_Show)
      CreateBtn("BEBTN", g_BE_On ? Text_ButtonBEOn : Text_ButtonBEOff,
                xBE, by, Button_Width_BE, Button_Height,
                g_BE_On ? Color_ButtonBEOn : Color_ButtonBEOff,
                g_BE_On ? ColorTxt_ButtonBEOn : ColorTxt_ButtonBEOff, Button_Font_BE);
   else ObjectDelete(0, DB_PREFIX + "BEBTN");

   if(Button_TS_Show)
      CreateBtn("TSBTN", g_TS_On ? Text_ButtonTSOn : Text_ButtonTSOff,
                xTS, by, Button_Width_TS, Button_Height,
                g_TS_On ? Color_ButtonTSOn : Color_ButtonTSOff,
                g_TS_On ? ColorTxt_ButtonTSOn : ColorTxt_ButtonTSOff, Button_Font_TS);
   else ObjectDelete(0, DB_PREFIX + "TSBTN");

   bool resetOn = (g_ResetClickTime > 0 && TimeCurrent() - g_ResetClickTime < Button_Reset_FlashSeconds);
   if(Button_Reset_Show)
      CreateBtn("RESETBTN", resetOn ? Text_ButtonResetOn : Text_ButtonResetOff,
                xReset, by, Button_Width_Reset, Button_Height,
                resetOn ? Color_ButtonResetOn : Color_ButtonResetOff,
                resetOn ? ColorTxt_ButtonResetOn : ColorTxt_ButtonResetOff, Button_Font_Reset);
   else ObjectDelete(0, DB_PREFIX + "RESETBTN");

   if(Button_Min_Show)
      CreateBtn("MINBTN", g_Minimized ? Text_ButtonMinClosed : Text_ButtonMinOpen,
                xMin, by, Button_Width_Minimize, Button_Height,
                g_Minimized ? Color_ButtonMinClosed : Color_ButtonMinimize,
                g_Minimized ? ColorTxt_ButtonMinClosed : ColorTxt_ButtonMin, Button_Font_Minimize);
   else ObjectDelete(0, DB_PREFIX + "MINBTN");
  }

void UpdateButtons()
  {
   if(Button_Min_Show)
     {
      ObjectSetString (0, DB_PREFIX + "MINBTN", OBJPROP_TEXT, g_Minimized ? Text_ButtonMinClosed : Text_ButtonMinOpen);
      ObjectSetInteger(0, DB_PREFIX + "MINBTN", OBJPROP_COLOR, g_Minimized ? ColorTxt_ButtonMinClosed : ColorTxt_ButtonMin);
      ObjectSetInteger(0, DB_PREFIX + "MINBTN", OBJPROP_BGCOLOR, g_Minimized ? Color_ButtonMinClosed : Color_ButtonMinimize);
     }
   if(Button_Power_Show)
     {
      ObjectSetString (0, DB_PREFIX + "PWRBTN", OBJPROP_TEXT, g_Powered ? Text_ButtonPowerOn : Text_ButtonPowerOff);
      ObjectSetInteger(0, DB_PREFIX + "PWRBTN", OBJPROP_BGCOLOR, g_Powered ? Color_ButtonPowerOn : Color_ButtonPowerOff);
      ObjectSetInteger(0, DB_PREFIX + "PWRBTN", OBJPROP_COLOR, g_Powered ? ColorTxt_ButtonPowerOn : ColorTxt_ButtonPowerOff);
     }
   if(Button_BE_Show)
     {
      ObjectSetString (0, DB_PREFIX + "BEBTN", OBJPROP_TEXT, g_BE_On ? Text_ButtonBEOn : Text_ButtonBEOff);
      ObjectSetInteger(0, DB_PREFIX + "BEBTN", OBJPROP_BGCOLOR, g_BE_On ? Color_ButtonBEOn : Color_ButtonBEOff);
      ObjectSetInteger(0, DB_PREFIX + "BEBTN", OBJPROP_COLOR, g_BE_On ? ColorTxt_ButtonBEOn : ColorTxt_ButtonBEOff);
     }
   if(Button_TS_Show)
     {
      ObjectSetString (0, DB_PREFIX + "TSBTN", OBJPROP_TEXT, g_TS_On ? Text_ButtonTSOn : Text_ButtonTSOff);
      ObjectSetInteger(0, DB_PREFIX + "TSBTN", OBJPROP_BGCOLOR, g_TS_On ? Color_ButtonTSOn : Color_ButtonTSOff);
      ObjectSetInteger(0, DB_PREFIX + "TSBTN", OBJPROP_COLOR, g_TS_On ? ColorTxt_ButtonTSOn : ColorTxt_ButtonTSOff);
     }
   bool resetOn = (g_ResetClickTime > 0 && TimeCurrent() - g_ResetClickTime < Button_Reset_FlashSeconds);
   if(Button_Reset_Show)
     {
      ObjectSetString (0, DB_PREFIX + "RESETBTN", OBJPROP_TEXT, resetOn ? Text_ButtonResetOn : Text_ButtonResetOff);
      ObjectSetInteger(0, DB_PREFIX + "RESETBTN", OBJPROP_BGCOLOR, resetOn ? Color_ButtonResetOn : Color_ButtonResetOff);
      ObjectSetInteger(0, DB_PREFIX + "RESETBTN", OBJPROP_COLOR, resetOn ? ColorTxt_ButtonResetOn : ColorTxt_ButtonResetOff);
     }
  }

//+------------------------------------------------------------------+
//| ATR-Zeile mit [SET]-Button                                        |
//| Der Button friert den aktuellen ATR als festen SL ein. Nochmal    |
//| geklickt gibt er ihn wieder frei.                                 |
//+------------------------------------------------------------------+
void ATR_UpdateLine()
  {
   if(!Show_DashboardATR) return;

   double atrPrice = ATR_GetPrice();
   double pipSize  = GetPipSize();
   double atrPips  = (pipSize > 0.0) ? atrPrice / pipSize : 0.0;

   double recSL = atrPips * ATR_Multiplier;
   int    mode  = (int)ATRSL_Mode;
   if(ATR_SLValue_FollowMode && mode != (int)ATRSL_OFF)
     {
      double d = ATRSL_DistancePips(0.0);
      if(d > 0.0) recSL = d;
     }

   //--- Zweiter Wert = dieselbe Spanne, nur in der KURSwaehrung statt in Pips.
   //--- Bewusst kein Positions-Gewinn, sondern reine Kursdifferenz.
   double atrMoney    = atrPrice;
   double recSLMoney  = recSL * pipSize;

   string line = Text_DashboardATRLabel + "-(" + ATR_TfToString((int)ATR_Timeframe) + "/" +
                 IntegerToString(ATR_Period) + "): ";
   if(ATR_Show_Value1)
     {
      line += DoubleToString(ATR_Value1_InPips ? atrPips : atrMoney, ATR_Decimals1);
      if(ATR_Show_Unit1) line += (ATR_Value1_InPips ? ATR_Unit1_Pips : ATR_Unit1_Money);
     }
   if(ATR_Show_Value2)
     {
      line += Text_DashboardATRSep + DoubleToString(ATR_Value2_InPips ? atrPips : atrMoney, ATR_Decimals2);
      if(ATR_Show_Unit2) line += (ATR_Value2_InPips ? ATR_Unit2_Pips : ATR_Unit2_Money);
     }
   if(ATR_Show_Value3)
     {
      line += Text_DashboardATRSLLabel + " " + DoubleToString(ATR_Value3_InPips ? recSL : recSLMoney, ATR_Decimals3);
      if(ATR_Show_Unit3) line += (ATR_Value3_InPips ? ATR_Unit3_Pips : ATR_Unit3_Money);
     }

   color lineCol = Color_DashboardATR;
   string modeLine = "";
   if(Show_DashboardATRSLMode)
     {
      string amTx = Text_ATRSLMode_Off;
      if(mode == (int)ATRSL_ENTRY_OPEN)      amTx = Text_ATRSLMode_Open;
      else if(mode == (int)ATRSL_ENTRY_LIVE) amTx = Text_ATRSLMode_Live;
      else if(mode == (int)ATRSL_PRICE_LIVE) amTx = Text_ATRSLMode_Price;
      modeLine = Text_DashboardATRSLMode + amTx;
      //--- eigenes Label: die ATR-Zeile bleibt kurz und wird nicht abgeschnitten
      if(!ATRSL_Mode_OwnLabel) line += modeLine;
      if(mode != (int)ATRSL_OFF) lineCol = Color_DashboardATRSLOn;
     }

   SetText("ATRMODE", (Show_DashboardATRSLMode && ATRSL_Mode_OwnLabel) ? modeLine : "",
           lineCol, Size_DashboardATR);
   WarnIfTooLong("ATR-Zeile", line);

   //--- Was ueber MT4s Zeichengrenze hinausgeht, laeuft in einem zweiten Label
   //--- direkt dahinter weiter. Die Nahtstelle wird per Pixelbreite bestimmt.
   string headPart = line, tailPart = "";
   int maxc = DashboardMaxChars();
   if(Dashboard_AutoWrap && StringLen(line) > maxc)
     {
      headPart = StringSubstr(line, 0, maxc);
      tailPart = StringSubstr(line, maxc);
     }

   int lx = (int)ObjectGetInteger(0, DB_PREFIX + "ATR", OBJPROP_XDISTANCE);
   int ly = (int)ObjectGetInteger(0, DB_PREFIX + "ATR", OBJPROP_YDISTANCE);
   int headW = DashboardTextWidth(headPart, Size_DashboardATR);

   if(tailPart != "")
     {
      ObjectSetInteger(0, DB_PREFIX + "ATROVF", OBJPROP_XDISTANCE, lx + headW);
      ObjectSetInteger(0, DB_PREFIX + "ATROVF", OBJPROP_YDISTANCE, ly);
     }
   SetText("ATROVF", tailPart, lineCol, Size_DashboardATR);
   SetText("ATR",    headPart, lineCol, Size_DashboardATR);

   //--- Modus-Kuerzel positionieren: erst der Ankerpunkt, dann die Offsets.
   //--- Standard ist "direkt hinter der ATR-Zeile" - genau wie im Manager.
   //--- Dafuer wird die tatsaechliche Pixelbreite des Textes gemessen, statt
   //--- eine feste Breite anzunehmen, an der das Kuerzel sonst abschneidet.
   if(Show_DashboardATRSLMode && ATRSL_Mode_OwnLabel)
     {
      int lineEndX = lx + headW;
      if(tailPart != "") lineEndX += DashboardTextWidth(tailPart, Size_DashboardATR);

      int modeX = lineEndX;
      if(ATRSL_Mode_Anchor == MODEPOS_BEFORE_BTN)
        {
         int mw = ATRSL_Mode_Width; if(mw < 0) mw = 0;
         modeX = Dashboard_X + Dashboard_Width - ATR_Button_Width - ATR_Button_RightGap - mw;
        }
      else if(ATRSL_Mode_Anchor == MODEPOS_FROM_LEFT) modeX = Dashboard_X;

      ObjectSetInteger(0, DB_PREFIX + "ATRMODE", OBJPROP_XDISTANCE, modeX + ATRSL_Mode_X_Offset);
      ObjectSetInteger(0, DB_PREFIX + "ATRMODE", OBJPROP_YDISTANCE, ly + ATRSL_Mode_Y_Offset);
     }

   color btnCol = (g_AtrSLOverride > 0.0) ? Color_DashboardATRApplyOn : Color_DashboardATRApply;
   string btnTx = Text_DashboardATRApply;
   //--- Uebernommen gilt der eingefrorene Wert, sonst der lebende ATR.
   //--- So steht die Zahl schon im Knopf, bevor man ihn drueckt - man
   //--- sieht also vorher, was man uebernehmen wuerde.
   double atrZeig = (g_AtrSLOverride > 0.0) ? g_AtrSLOverride
                                            : (ATR_Button_ShowValue ? MathRound(ATR_GetPips()) : 0.0);
   if(atrZeig > 0.0)
      btnTx = Text_DashboardATRApply + " " + DoubleToString(atrZeig, GetDec(Dashboard_SLTP_Decimals, 0));
   ObjectSetString (0, DB_PREFIX + "ATRBTN", OBJPROP_TEXT, btnTx);
   ObjectSetInteger(0, DB_PREFIX + "ATRBTN", OBJPROP_BGCOLOR, btnCol);
  }

//+------------------------------------------------------------------+
//| Dashboard aufbauen                                               |
//+------------------------------------------------------------------+
int DbLH() { return(DB_LineHeight > 6 ? DB_LineHeight : 6); }

void DrawDashboard()
  {
   int x = Dashboard_X, y = Dashboard_Y;
   int lh = DbLH();

   string bg = DB_PREFIX + "BG";
   if(ObjectFind(0, bg) < 0) ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, x - 6);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, y - 4);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, Dashboard_Width);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, Dashboard_Height);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, Dashboard_BGColor);
   //--- Ohne ausdruecklichen Rahmentyp zeichnet MT4 gar keinen Rand -
   //--- die Farbe allein reicht nicht.
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_BORDER_COLOR, Dashboard_BorderColor);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, Dashboard_BorderColor);
   ObjectSetInteger(0, bg, OBJPROP_WIDTH,
                    Dashboard_BorderOn ? (Dashboard_BorderWidth > 0 ? Dashboard_BorderWidth : 1) : 0);
   ObjectSetInteger(0, bg, OBJPROP_BACK, false);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);

   if(Show_DashboardTitle)
      SetLabel("TITLE", x, y, Text_DashboardTitle, Color_DashboardTitle, Size_DashboardTitle);

   DrawButtons();

   int r = 1;

   //================= MANAGER-BLOCK ==================================
   if(Show_DashboardTitleSepTop)
      SetLabel("SEPTOP", x, y + lh * r, Text_DashboardTitleSepTop, Color_DashboardTitleSepTop, Size_DashboardTitleSepTop);
   r++;

   if(Show_DashboardDateTime)
     {
      SetLabel("DATE_LBL", x,                   y + lh * r, Text_DashboardDateLabel, Color_DashboardDateLabel, Size_DashboardDateTime);
      SetLabel("DATE_VAL", x + DateValueOffset, y + lh * r, "",                      Color_DashboardDateValue, Size_DashboardDateTime);
      SetLabel("TIME_LBL", x + TimeLabelOffset, y + lh * r, Text_DashboardTimeLabel, Color_DashboardTimeLabel, Size_DashboardDateTime);
      SetLabel("TIME_VAL", x + TimeValueOffset, y + lh * r, "",                      Color_DashboardTimeValue, Size_DashboardDateTime);
      r++;
     }

   if(Show_DashboardBrokerInfo)
     {
      SetLabel("BROKER_LBL", x,                       y + lh * r, Text_DashboardBrokerLabel,   Color_DashboardBrokerLabel,   Size_DashboardBrokerInfo);
      SetLabel("BROKER_VAL", x + BrokerValueOffset,   y + lh * r, "",                          Color_DashboardBrokerValue,   Size_DashboardBrokerInfo);
      SetLabel("CUR_LBL",    x + CurrencyLabelOffset, y + lh * r, Text_DashboardCurrencyLabel, Color_DashboardCurrencyLabel, Size_DashboardBrokerInfo);
      SetLabel("CUR_VAL",    x + CurrencyValueOffset, y + lh * r, "",                          Color_DashboardCurrencyValue, Size_DashboardBrokerInfo);
      r++;
     }

   if(Show_DashboardBalanceInfo)
     {
      SetLabel("BAL_LBL", x,                       y + lh * r, Text_DashboardBalanceLabel,  Color_DashboardBalanceLabel,  Size_DashboardBalanceInfo);
      SetLabel("BAL_VAL", x + BalanceValueOffset,  y + lh * r, "",                          Color_DashboardBalanceValue,  Size_DashboardBalanceInfo);
      SetLabel("LEV_LBL", x + LeverageLabelOffset, y + lh * r, Text_DashboardLeverageLabel, Color_DashboardLeverageLabel, Size_DashboardBalanceInfo);
      SetLabel("LEV_VAL", x + LeverageValueOffset, y + lh * r, "",                          Color_DashboardLeverageValue, Size_DashboardBalanceInfo);
      r++;
     }

   if(Show_DashboardTitleSep)
      SetLabel("SEPHEAD", x, y + lh * r, Text_DashboardTitleSep, Color_DashboardTitleSep, Size_DashboardTitleSep);
   r++;

   if(Show_DashboardTrade)
     {
      SetLabel("TRADE_LBL", x,                    y + lh * r, Text_DashboardTradeLabel, Color_DashboardTradeLabel, Size_DashboardTradeLabel);
      SetLabel("TRADE_VAL", x + TradeValueOffset, y + lh * r, "",                       Color_DashboardTradeOn,    Size_DashboardTradeValue);
     }
   if(Show_DashboardMode)
      SetLabel("MODE", x + ModeLabelOffset, y + lh * r, "", Color_DashboardMode, Size_DashboardMode);
   r++;

   if(Show_DashboardSuffix)
     {
      SetLabel("SUF_LBL", x,                     y + lh * r, Text_DashboardSuffixLabel, Color_DashboardSuffixLabel, Size_DashboardSuffixLabel);
      SetLabel("SUF_VAL", x + SuffixValueOffset, y + lh * r, "",                        Color_DashboardSuffixOn,    Size_DashboardSuffixValue);
     }
   if(Show_DashboardStrict)
     {
      SetLabel("STRICT_LBL", x + StrictLabelOffset, y + lh * r, Text_DashboardStrictLabel, Color_DashboardStrictLabel, Size_DashboardStrictLabel);
      SetLabel("STRICT_VAL", x + StrictValueOffset, y + lh * r, "",                        Color_DashboardStrictOn,    Size_DashboardStrictValue);
     }
   r++;

   if(Show_DashboardMagic)
     {
      SetLabel("MAGIC_LBL", x,                    y + lh * r, Text_DashboardMagicLabel,   Color_DashboardMagicLabel, Size_DashboardMagic);
      SetLabel("MAGIC_VAL", x + MagicValueOffset, y + lh * r, "",                         Color_DashboardMagicValue, Size_DashboardMagic);
      if(Show_DashboardComment)
        {
         SetLabel("OCOM_LBL", x + CommentLabelOffset, y + lh * r, Text_DashboardCommentLabel, Color_DashboardMagicLabel, Size_DashboardMagic);
         SetLabel("OCOM_VAL", x + CommentValueOffset, y + lh * r, "",                         Color_DashboardMagicValue, Size_DashboardMagic);
        }
      r++;
     }

   if(Show_DashboardSep1)
      SetLabel("SEP1", x, y + lh * r, Text_DashboardSep1, Color_DashboardSep1, Size_DashboardSep1);
   r++;

   if(Show_DashboardSlot) { SetLabel("SLOT", x, y + lh * r, "", Color_Active, Size_DashboardSlots); r++; }

   if(Show_DashboardBETS)
     {
      SetLabel("BE", x,                 y + lh * r, "", Color_DashboardBE_Active, Size_DashboardBE);
      SetLabel("TS", x + TSLabelOffset, y + lh * r, "", Color_DashboardTS_Active, Size_DashboardTS);
      r++;
     }

   if(Show_DashboardPrice) { SetLabel("PRICE", x, y + lh * r, "", Color_DashboardPrice, Size_DashboardPrice); r++; }
   if(Show_DashboardRange) { SetLabel("RANGE", x, y + lh * r, "", Color_DashboardRange, Size_DashboardRange); r++; }
   if(Show_DashboardSpread){ SetLabel("SPR",   x, y + lh * r, "", Color_DashboardSpread, Size_DashboardSpread); r++; }

   if(Show_DashboardATR)
     {
      SetLabel("ATR",     x, y + lh * r, "", Color_DashboardATR, Size_DashboardATR);
      SetLabel("ATROVF",  x, y + lh * r, "", Color_DashboardATR, Size_DashboardATR);
      //--- Startposition; die endgueltige setzt ATR_UpdateLine, sobald die
      //--- Pixelbreite der ATR-Zeile bekannt ist.
      SetLabel("ATRMODE", x, y + lh * r, "", Color_DashboardATR, Size_DashboardATR);
      int btnX = Dashboard_X + Dashboard_Width - ATR_Button_Width - ATR_Button_RightGap;
      CreateBtn("ATRBTN", Text_DashboardATRApply, btnX, y + lh * r - 2, ATR_Button_Width, 14,
                Color_DashboardATRApply, clrBlack, 7);
      r++;
     }

   if(Show_DashboardMG)
     { SetLabel("MG", x, y + lh * r, "", Color_DashboardMG_Active, Size_DashboardMG); r++; }

   if(Show_DashboardTradeStats)
     {
      SetLabel("TS_LBL", x,                    y + lh * r, "", Color_DashboardTradeStats, Size_DashboardTradeStats);
      SetLabel("TS_VAL", x + StatsProfitOffset,y + lh * r, "", Color_DashboardTradeStats, Size_DashboardTradeStats);
      r++;
     }

   if(Show_DashboardTradeStats && Show_DashboardWinrate)
     {
      SetLabel("WR", x,                    y + lh * r, "", Color_DashboardWinrate, Size_DashboardWinrate);
      SetLabel("BR", x + BERRLabelOffset,  y + lh * r, "", Color_DashboardBERR,    Size_DashboardBERR);
      SetLabel("OR", x + ORRLabelOffset,   y + lh * r, "", Color_DashboardORR,     Size_DashboardORR);
      r++;
     }

   if(Show_DashboardTradeStats && Show_DashboardDrawdown)
     { SetLabel("DD", x, y + lh * r, "", Color_DashboardDrawdown, Size_DashboardDrawdown); r++; }

   if(Show_DashboardFloating)
     {
      SetLabel("FL_LBL", x,                       y + lh * r, "", Color_DashboardFloatingLabel, Size_DashboardFloatingLabel);
      SetLabel("FL_VAL", x + FloatingValueOffset, y + lh * r, "", FloatingColorPlus,            Size_DashboardFloatingValue);
      if(Show_DashboardBuySellFloating)
        {
         SetLabel("BUY_LBL", x + BuyLabelOffset,  y + lh * r, "", Color_DashboardBuySellLabel, Size_DashboardBuySellFloating);
         SetLabel("BUY_VAL", x + BuyValueOffset,  y + lh * r, "", BuySellColorPlus,            Size_DashboardBuySellFloating);
         SetLabel("SEL_LBL", x + SellLabelOffset, y + lh * r, "", Color_DashboardBuySellLabel, Size_DashboardBuySellFloating);
         SetLabel("SEL_VAL", x + SellValueOffset, y + lh * r, "", BuySellColorMinus,           Size_DashboardBuySellFloating);
        }
      r++;
     }

   if(Show_DashboardEstLoss)
     {
      SetLabel("ELL_LBL", x,                     y + lh * r, Text_DashboardEstLossLabel, Color_DashboardEstLossLabel, Size_DashboardEstLossLabel);
      SetLabel("ELL_VAL", x + EstLossValueOffset,y + lh * r, "",                         EstLossColorMinus,           Size_DashboardEstLossValue);
      if(Show_DashboardEstLossPct)
        {
         SetLabel("ELL_PCT_LBL", x + EstLossPctLabelOffset, y + lh * r, Text_DashboardEstLossPctLabel, Color_DashboardEstLossPctLabel, Size_DashboardEstLossPctLabel);
         SetLabel("ELL_PCT_VAL", x + EstLossPctValueOffset, y + lh * r, "",                            EstLossColorMinus,              Size_DashboardEstLossPctValue);
        }
      r++;
     }

   if(Show_DashboardEstProfit)
     {
      SetLabel("EPL_LBL", x,                        y + lh * r, Text_DashboardEstProfitLabel, Color_DashboardEstProfitLabel, Size_DashboardEstProfitLabel);
      SetLabel("EPL_VAL", x + EstProfitValueOffset, y + lh * r, "",                           EstProfitColorPlus,            Size_DashboardEstProfitValue);
      if(Show_DashboardEstProfitPct)
        {
         SetLabel("EPL_PCT_LBL", x + EstProfitPctLabelOffset, y + lh * r, Text_DashboardEstProfitPctLabel, Color_DashboardEstProfitPctLabel, Size_DashboardEstProfitPctLabel);
         SetLabel("EPL_PCT_VAL", x + EstProfitPctValueOffset, y + lh * r, "",                              EstProfitColorPlus,               Size_DashboardEstProfitPctValue);
        }
      r++;
     }

   //================= 8EMA-BLOCK =====================================
   if(Show_DashboardSep2)
      SetLabel("SEP2", x, y + lh * r, Text_DashboardSep2, Color_DashboardSep2, Size_DashboardSep2);
   r++;

   if(Show_DbEntryMode) { SetLabel("EMODE", x, y + lh * r, "", Color_DbEntryMode, Size_DbEntryMode); r++; }
   if(Show_DbTrend)     { SetLabel("TREND", x, y + lh * r, "", Color_DbTrendFlat, Size_DbTrend);     r++; }
   if(Show_DbEma)       { SetLabel("EMA",   x, y + lh * r, "", Color_DbEma,       Size_DbEma);       r++; }

   if(Show_DbTrades)
     {
      SetLabel("TRD_LBL",  x,                     y + lh * r, Text_DbTradesLabel, Color_DbTrades, Size_DbTrades);
      SetLabel("TRD_VAL",  x + TradesValueOffset, y + lh * r, "",                 Color_DbTrades, Size_DbTrades);
      SetLabel("RISK_LBL", x + RiskLabelOffset,   y + lh * r, Text_DbRiskLabel,   Color_DbTrades, Size_DbTrades);
      SetLabel("RISK_VAL", x + RiskValueOffset,   y + lh * r, "",                 Color_DbTrades, Size_DbTrades);
      r++;
     }

   if(Show_DbEquity)
     {
      SetLabel("EQ_LBL", x,                         y + lh * r, Text_DbEquityLabel,     Color_DbEquity, Size_DbEquity);
      SetLabel("EQ_VAL", x + EquityValueOffset,     y + lh * r, "",                     Color_DbEquity, Size_DbEquity);
      SetLabel("FM_LBL", x + FreeMarginLabelOffset, y + lh * r, Text_DbFreeMarginLabel, Color_DbEquity, Size_DbEquity);
      SetLabel("FM_VAL", x + FreeMarginValueOffset, y + lh * r, "",                     Color_DbEquity, Size_DbEquity);
      r++;
     }

   if(Show_DbStatus)
     {
      SetLabel("ST_LBL", x,                     y + lh * r, Text_DbStatusLabel, Color_DbEquity,   Size_DbStatus);
      SetLabel("ST_VAL", x + StatusValueOffset, y + lh * r, "",                 Color_DbStatusOk, Size_DbStatus);
      r++;
     }

   if(Show_DbHtf) { SetLabel("HTF", x, y + lh * r, "", Color_DbTrendFlat, Size_DbHtf); r++; }

   if(Show_DbFilterList)
     {
      if(Show_DashboardSepF)
         SetLabel("SEPF", x, y + lh * r, Text_DashboardSepF, Color_DashboardSepF, Size_DashboardSepF);
      r++;
      if(Show_DbFilterHead)
        { SetLabel("FLTH", x, y + lh * r, "", Color_DbFilterHead, Size_DbFilter); r++; }
      for(int fq = 0; fq < 7 + (Show_DbPhase ? 1 : 0); fq++)
        {
         SetLabel("FLT" + IntegerToString(fq), x, y + lh * r, "", Color_DbFilterOff, Size_DbFilter);
         r++;
        }
     }

   if(Show_DbDirDiag)
     {
      SetLabel("DIRL", x, y + lh * r, "", Color_DbDirFree, Size_DbDirDiag); r++;
      SetLabel("DIRS", x, y + lh * r, "", Color_DbDirFree, Size_DbDirDiag); r++;
     }

   if(Show_DbDirCount) { SetLabel("DIRC", x, y + lh * r, "", Color_DbDirCount, Size_DbDirCount); r++; }

   if(Show_DbMatrix)
     {
      if(Show_DashboardSep3)
         SetLabel("SEP3", x, y + lh * r, Text_DashboardSep3, Color_DashboardSep3, Size_DashboardSep3);
      r++;
      SetLabel("MXHEAD", x, y + lh * r, Text_DbMatrixHead, Color_DbMatrixHead, Size_DbMatrix);
      r++;
      for(int m = 0; m < MATRIX_ROWS; m++)
        {
         SetLabel("MX" + IntegerToString(m), x, y + lh * r, "", Color_DbTrendFlat, Size_DbMatrix);
         r++;
        }
      if(Show_DbAlignSummary)
        { SetLabel("ALIGN", x, y + lh * r, "", Color_DbAlign, Size_DbAlign); r++; }
     }

   if(Show_DbTotalStats)
     {
      if(Show_DashboardSep4)
         SetLabel("SEP4", x, y + lh * r, Text_DashboardSep4, Color_DashboardSep4, Size_DashboardSep4);
      r++;
      SetLabel("TOT1", x, y + lh * r, "", Color_DbStatsLabel, Size_DbStats); r++;
      SetLabel("TOT2", x, y + lh * r, "", Color_DbStatsLabel, Size_DbStats); r++;
      SetLabel("TOT3", x, y + lh * r, "", Color_DbStatsLabel, Size_DbStats); r++;
     }
  }

//+------------------------------------------------------------------+
//| Dashboard mit Leben fuellen                                      |
//+------------------------------------------------------------------+
void UpdateDashboard()
  {
   if(!ShowDashboard || g_Minimized) return;

   CountDailyTrades();
   TrackSpreads();
   CalculateDrawdown();
   CalculateFloating();
   CalculateEstimatedLossProfit();

   double balance = AccountBalance(); if(balance <= 0.0) balance = 1.0;
   double pip     = GetPipSize();
   int    digits  = (int)MarketInfo(_Symbol, MODE_DIGITS); if(digits <= 0) digits = 2;

   //================= MANAGER-BLOCK ==================================
   if(Show_DashboardDateTime)
     {
      datetime now = TimeCurrent();
      string d = IntegerToString(TimeDay(now), 2, '0') + "." +
                 IntegerToString(TimeMonth(now), 2, '0') + "." +
                 IntegerToString(TimeYear(now), 4, '0');
      SetText("DATE_VAL", d, Color_DashboardDateValue, Size_DashboardDateTime);
      SetText("TIME_VAL", TimeToString(now, TIME_MINUTES), Color_DashboardTimeValue, Size_DashboardDateTime);
     }

   if(Show_DashboardBrokerInfo)
     {
      string brokerName = AccountCompany();
      if(StringLen(brokerName) > 15) brokerName = StringSubstr(brokerName, 0, 15) + "...";
      string cur = AccountCurrency();
      if(Dashboard_ShowCurrencySymbol) cur += Dashboard_CurrencySymbol;
      SetText("BROKER_VAL", brokerName, Color_DashboardBrokerValue,   Size_DashboardBrokerInfo);
      SetText("CUR_VAL",    cur,        Color_DashboardCurrencyValue, Size_DashboardBrokerInfo);
     }

   if(Show_DashboardBalanceInfo)
     {
      string bal = DoubleToString(balance, GetDec(Dashboard_Balance_Decimals, 2));
      if(Dashboard_ShowBalanceSymbol) bal += Dashboard_BalanceSymbol;
      SetText("BAL_VAL", bal, Color_DashboardBalanceValue, Size_DashboardBalanceInfo);
      SetText("LEV_VAL", "1:" + IntegerToString(AccountLeverage()), Color_DashboardLeverageValue, Size_DashboardBalanceInfo);
     }

   if(Show_DashboardTrade)
      SetText("TRADE_VAL", g_Powered ? Text_DashboardTradeOn : Text_DashboardTradeOff,
              g_Powered ? Color_DashboardTradeOn : Color_DashboardTradeOff, Size_DashboardTradeValue);

   if(Show_DashboardMode)
      SetText("MODE", ManageForeignTrades ? Text_DashboardModeFull : Text_DashboardModeList,
              Color_DashboardMode, Size_DashboardMode);

   if(Show_DashboardSuffix)
     {
      string suf = SymbolSuffix();
      bool   has = (StringLen(suf) > 0);
      SetText("SUF_VAL", has ? suf : Text_DashboardSuffixOff,
              has ? Color_DashboardSuffixOn : Color_DashboardSuffixOff, Size_DashboardSuffixValue);
     }

   if(Show_DashboardStrict)
      SetText("STRICT_VAL", StrictMode_Active ? Text_DashboardStrictOn : Text_DashboardStrictOff,
              StrictMode_Active ? Color_DashboardStrictOn : Color_DashboardStrictOff, Size_DashboardStrictValue);

   if(Show_DashboardMagic)
     {
      SetText("MAGIC_VAL", IntegerToString(InpMagic), Color_DashboardMagicValue, Size_DashboardMagic);
      //--- Der Kommentar wird mit der Richtung gebaut, die gerade erlaubt
      //--- ist. Steht keine fest, wird Long gezeigt - nur als Muster.
      if(Show_DashboardComment)
         SetText("OCOM_VAL", BuildOrderComment((g_allowedDir != 0 ? g_allowedDir : 1), 0.0, 0.0, 0.0),
                 Color_DashboardMagicValue, Size_DashboardMagic);
     }

   if(Show_DashboardSlot)
     {
      int    sltpDec = GetDec(Dashboard_SLTP_Decimals, 0);
      double slEff   = GetEffectiveInitialSLPips();
      double tpEff   = GetEffectiveInitialTPPips();
      string line = Text_SlotPrefix + "1" + Text_SlotPrefix +
                    "[" + (g_Powered ? Text_SlotON : Text_SlotOFF) + "]" +
                    Text_AssetPrefix + _Symbol +
                    Text_SlotSeparator + DoubleToString(slEff, sltpDec) +
                    Text_SlotTPSeparator + DoubleToString(tpEff, sltpDec);
      SetText("SLOT", line, g_Powered ? Color_Active : Color_Inactive, Size_DashboardSlots);
     }

   if(Show_DashboardBETS)
     {
      string beLine, tsLine;
      color  beCol, tsCol;
      if(Stages_Active)
        {
         beLine = Text_DashboardBELabel + " " + Text_DashboardBE_Prefix1 + Text_DashboardBE_BracketOpen +
                  Text_DashboardBE_Prefix2 + IntegerToString(CountActiveBEStages()) +
                  Text_DashboardBE_Separator + "10" + Text_DashboardBE_Suffix2 +
                  Text_DashboardBE_BracketClose + Text_DashboardBE_Suffix3;
         tsLine = Text_DashboardTSLabel + " " + Text_DashboardTS_Prefix1 + Text_DashboardTS_BracketOpen +
                  Text_DashboardTS_Prefix2 + IntegerToString(CountActiveTSStages()) +
                  Text_DashboardTS_Sep1 + "10" + Text_DashboardTS_Suffix3 +
                  Text_DashboardTS_BracketClose + Text_DashboardTS_Suffix4;
         beCol = Color_DashboardBE_Active;
         tsCol = Color_DashboardTS_Active;
        }
      else
        {
         beLine = Text_DashboardBELabel + " " + Text_DashboardBE_Prefix1 + Text_DashboardBE_BracketOpen +
                  Text_DashboardBE_Prefix2 + IntegerToString(BE_Trigger) + Text_DashboardBE_Suffix1 +
                  Text_DashboardBE_Separator + Text_DashboardBE_Prefix3 + IntegerToString(BE_Shift) +
                  Text_DashboardBE_Suffix2 + Text_DashboardBE_BracketClose + Text_DashboardBE_Suffix3;
         tsLine = Text_DashboardTSLabel + " " + Text_DashboardTS_Prefix1 + Text_DashboardTS_BracketOpen +
                  Text_DashboardTS_Prefix2 + IntegerToString(TS_Trigger) + Text_DashboardTS_Sep1 +
                  IntegerToString(TS_Distance) + Text_DashboardTS_Sep1 + IntegerToString(TS_Step) +
                  Text_DashboardTS_Suffix3 + Text_DashboardTS_BracketClose + Text_DashboardTS_Suffix4;
         beCol = BE_Active ? Color_DashboardBE_Active : Color_DashboardBE_Inactive;
         tsCol = TS_Active ? Color_DashboardTS_Active : Color_DashboardTS_Inactive;
        }
      //--- Ein abgeschalteter Button legt saemtliche Stufen still. Nur die
      //--- Farbe zu aendern war zu leise - es steht jetzt im Klartext da.
      if(!g_BE_On) { beCol = Color_DashboardBE_Inactive; beLine += Text_DashboardBE_ButtonOff; }
      if(!g_TS_On) { tsCol = Color_DashboardTS_Inactive; tsLine += Text_DashboardTS_ButtonOff; }
      SetText("BE", beLine, beCol, Size_DashboardBE);
      SetText("TS", tsLine, tsCol, Size_DashboardTS);
     }

   if(Show_DashboardPrice)
     {
      double curPrice   = MarketInfo(_Symbol, MODE_BID);
      double dailyOpen  = iOpen(_Symbol, PERIOD_D1, 0);
      double dailyChg   = curPrice - dailyOpen;
      double dispPrice  = Dashboard_PriceInPips ? (pip > 0.0 ? curPrice / pip : 0.0) : curPrice;
      int    priceDec   = GetDec(Dashboard_Price_Decimals, Dashboard_PriceInPips ? 1 : digits);
      string priceUnit  = Dashboard_ShowPriceUnit ? (Dashboard_PriceInPips ? Text_DashboardPricePipsUnit : Text_DashboardPriceMoneyUnit) : "";
      double dispChg    = Dashboard_DChangeInPips ? (pip > 0.0 ? dailyChg / pip : 0.0) : dailyChg;
      int    chgDec     = GetDec(Dashboard_Dchange_Decimals, Dashboard_DChangeInPips ? 1 : digits);
      string chgUnit    = Dashboard_ShowDailyChangeUnit ? (Dashboard_DChangeInPips ? Text_DashboardPricePipsUnit : Text_DashboardPriceMoneyUnit) : "";
      SetText("PRICE", Text_DashboardPriceLabel + _Symbol + ": " +
                       DoubleToString(dispPrice, priceDec) + priceUnit +
                       Text_DashboardDailyChangeLabel + " " +
                       ((dispChg >= 0.0) ? "+" : "") + DoubleToString(dispChg, chgDec) + chgUnit,
              Color_DashboardPrice, Size_DashboardPrice);
     }

   if(Show_DashboardRange)
     {
      double ydRange = iHigh(_Symbol, PERIOD_D1, 1) - iLow(_Symbol, PERIOD_D1, 1);
      double dRange  = iHigh(_Symbol, PERIOD_D1, 0) - iLow(_Symbol, PERIOD_D1, 0);
      double dispYD  = Dashboard_YDRangeInPips ? (pip > 0.0 ? ydRange / pip : 0.0) : ydRange;
      double dispD   = Dashboard_DRangeInPips  ? (pip > 0.0 ? dRange  / pip : 0.0) : dRange;
      int    ydDec   = GetDec(Dashboard_YDRange_Decimals, Dashboard_YDRangeInPips ? 1 : digits);
      int    dDec    = GetDec(Dashboard_DRange_Decimals,  Dashboard_DRangeInPips  ? 1 : digits);
      //--- Eigene Range-Texte, solange gesetzt; sonst die der Preis-Zeile.
      string rPips  = (StringLen(Text_DashboardRangePipsUnit)  > 0) ? Text_DashboardRangePipsUnit  : Text_DashboardPricePipsUnit;
      string rMoney = (StringLen(Text_DashboardRangeMoneyUnit) > 0) ? Text_DashboardRangeMoneyUnit : Text_DashboardPriceMoneyUnit;
      string ydUnit = Dashboard_YDRangeInPips ? rPips : rMoney;
      string dUnit  = Dashboard_DRangeInPips  ? rPips : rMoney;
      if(!Dashboard_ShowRangeUnit) { ydUnit = ""; dUnit = ""; }
      SetText("RANGE", Text_DashboardYDRangeLabel + " " + DoubleToString(dispYD, ydDec) + ydUnit + " " +
                       Text_DashboardDRangeLabel + " " + DoubleToString(dispD, dDec) + dUnit,
              Color_DashboardRange, Size_DashboardRange);
     }

   if(Show_DashboardSpread)
     {
      string u = Show_DashboardSpreadUnit ? Text_DashboardSpreadUnit : "";
      int minSp = (g_MinSpread >= 999999) ? 0 : g_MinSpread;
      //--- InpMaxSpreadPips steht in Pips, der Broker-Spread in Points.
      double sprPips = (pip > 0.0) ? (Ask - Bid) / pip : 0.0;
      bool   tooWide = (InpMaxSpreadPips > 0.0 && sprPips > InpMaxSpreadPips);
      SetText("SPR", Text_DashboardSpreadLabel    + " " + IntegerToString(g_CurrentSpread) + u +
                     Text_DashboardSpreadMinLabel + " " + IntegerToString(minSp)           + u +
                     Text_DashboardSpreadMaxLabel + " " + IntegerToString(g_MaxSpread)     + u +
                     Text_DashboardSpreadAvgLabel + " " + IntegerToString(GetAvgSpread())  + u,
              tooWide ? Color_DashboardSpreadHigh : Color_DashboardSpread, Size_DashboardSpread);
     }

   if(Show_DashboardATR) ATR_UpdateLine();

   if(Show_DashboardMG)
     {
      string mgLine;
      if(!MG_Active) mgLine = Text_DashboardMGLabel + Text_DashboardMGOff;
      else mgLine = Text_DashboardMGLabel + " " + Text_DashboardMGStageSep +
                    IntegerToString(g_MG_Stage + 1) + "/20" + Text_DashboardMGLotSep + " " +
                    DoubleToString(g_MG_NextLot, GetDec(Dashboard_MG_Decimals, 2));
      SetText("MG", mgLine,
              MG_Active ? Color_DashboardMG_Active : Color_DashboardMG_Inactive, Size_DashboardMG);
     }

   if(Show_DashboardTradeStats)
     {
      string profitVal = ((g_DailyProfit >= 0.0) ? "+" : "") +
                         DoubleToString(g_DailyProfit, GetDec(Dashboard_SlotProfit_Decimals, 2)) + Text_DashboardCurrency;
      SetText("TS_LBL", Text_SlotPrefix + "1" + Text_SlotPrefix + " " +
                        Text_DashboardTradeStatsLabel + " " + IntegerToString(g_DailyTrades) +
                        Text_DashboardLossesLabel + " " + IntegerToString(g_DailyLosses) +
                        Text_DashboardWinsLabel   + " " + IntegerToString(g_DailyWins) +
                        Text_DashboardTradeStatsProfitLabel,
              Color_DashboardTradeStats, Size_DashboardTradeStats);
      SetText("TS_VAL", profitVal,
              (g_DailyProfit >= 0.0) ? TradeStatsProfitColorPlus : TradeStatsProfitColorMinus,
              Size_DashboardTradeStats);
     }

   if(Show_DashboardTradeStats && Show_DashboardWinrate)
     {
      double winrate = 0.0, beRR = 0.0, orr = 0.0;
      if(g_DailyTrades > 0)
        {
         winrate = (g_DailyWins * 100.0) / g_DailyTrades;
         //--- BE-RR = welches Chance-Risiko-Verhaeltnis diese Trefferquote
         //--- gerade eben ausgleicht. O.-RR ist der Aufschlag darauf.
         if(winrate > 0.0 && winrate < 100.0) { beRR = (100.0 - winrate) / winrate; orr = beRR * ORR_Multiplier; }
         else if(winrate >= 100.0)            { beRR = 0.0; orr = 0.0; }
         else                                 { beRR = 999.0; orr = 999.0; }
        }
      int wrDec = GetDec(Dashboard_Winrate_Decimals, 1);
      int rrDec = GetDec(Dashboard_RR_Decimals, 2);
      SetText("WR", Text_DashboardWinrateLabel + " " + DoubleToString(winrate, wrDec) + Text_DashboardWinrateSymbol,
              Color_DashboardWinrate, Size_DashboardWinrate);
      SetText("BR", Text_DashboardBERRLabel + " " + ((beRR >= 999.0) ? "N/A" : DoubleToString(beRR, rrDec)),
              Color_DashboardBERR, Size_DashboardBERR);
      SetText("OR", Text_DashboardORRLabel + " " + ((orr >= 999.0) ? "N/A" : DoubleToString(orr, rrDec)),
              Color_DashboardORR, Size_DashboardORR);
     }

   if(Show_DashboardTradeStats && Show_DashboardDrawdown)
     {
      string u = Dashboard_ShowDrawdownUnit ? (Drawdown_ShowInPips ? Text_DashboardDDPipsUnit : Text_DashboardDDMoneyUnit) : "";
      int ddDec = GetDec(Dashboard_DD_Decimals, Drawdown_ShowInPips ? 1 : 2);
      string minS = (g_MinDrawdown > 0.0 && g_MinDrawdown < 999999.0) ? DoubleToString(g_MinDrawdown, ddDec) : "N/A";
      string maxS = (g_MaxDrawdown > 0.0) ? DoubleToString(g_MaxDrawdown, ddDec) : "N/A";
      string avgS = (g_AvgDrawdown > 0.0) ? DoubleToString(g_AvgDrawdown, ddDec) : "N/A";
      SetText("DD", Text_DashboardMinDDLabel + " " + minS + u +
                    Text_DashboardMaxDDLabel + " " + maxS + u +
                    Text_DashboardAvgDDLabel + " " + avgS + u,
              Color_DashboardDrawdown, Size_DashboardDrawdown);
     }

   if(Show_DashboardFloating)
     {
      int flDec = GetDec(Dashboard_Float_Decimals, Dashboard_FloatingInPips ? 1 : 2);
      double flVal = Dashboard_FloatingInPips ? g_FloatingPips : g_FloatingMoney;
      string flUnit = Dashboard_ShowFloatingUnit ? (Dashboard_FloatingInPips ? Text_DashboardFloatingPipsUnit : Text_DashboardFloatingMoneyUnit) : "";
      SetText("FL_LBL", Text_DashboardFloatingLabel, Color_DashboardFloatingLabel, Size_DashboardFloatingLabel);
      SetText("FL_VAL", ((flVal >= 0.0) ? "+" : "") + DoubleToString(flVal, flDec) + flUnit,
              (g_FloatingMoney >= 0.0) ? FloatingColorPlus : FloatingColorMinus, Size_DashboardFloatingValue);

      if(Show_DashboardBuySellFloating)
        {
         double buyVal  = Dashboard_BuySellInPips ? g_FloatingPipsBuy  : g_FloatingMoneyBuy;
         double sellVal = Dashboard_BuySellInPips ? g_FloatingPipsSell : g_FloatingMoneySell;
         string bsUnit  = Dashboard_ShowBuySellUnit ? (Dashboard_BuySellInPips ? Text_DashboardBuySellPipsUnit : Text_DashboardBuySellMoneyUnit) : "";
         SetText("BUY_LBL", Text_DashboardBuyLabel,  Color_DashboardBuySellLabel, Size_DashboardBuySellFloating);
         SetText("BUY_VAL", ((buyVal >= 0.0) ? "+" : "") + DoubleToString(buyVal, flDec) + bsUnit,
                 (g_FloatingMoneyBuy >= 0.0) ? BuySellColorPlus : BuySellColorMinus, Size_DashboardBuySellFloating);
         SetText("SEL_LBL", Text_DashboardSellLabel, Color_DashboardBuySellLabel, Size_DashboardBuySellFloating);
         SetText("SEL_VAL", ((sellVal >= 0.0) ? "+" : "") + DoubleToString(sellVal, flDec) + bsUnit,
                 (g_FloatingMoneySell >= 0.0) ? BuySellColorPlus : BuySellColorMinus, Size_DashboardBuySellFloating);
        }
     }

   if(Show_DashboardEstLoss)
     {
      int estDec = GetDec(Dashboard_EstSlot_Decimals, Dashboard_EstLossInPips ? 1 : 2);
      double v = Dashboard_EstLossInPips ? g_EstLossPips : g_EstLossMoney;
      string u = Dashboard_ShowEstLossUnit ? (Dashboard_EstLossInPips ? Text_DashboardEstLossPipsUnit : Text_DashboardEstLossMoneyUnit) : "";
      SetText("ELL_VAL", ((v >= 0.0) ? "+" : "") + DoubleToString(v, estDec) + u,
              (v >= 0.0) ? EstLossColorPlus : EstLossColorMinus, Size_DashboardEstLossValue);
      if(Show_DashboardEstLossPct)
        {
         double pct = (g_EstLossMoney / balance) * 100.0;
         SetText("ELL_PCT_VAL", ((pct >= 0.0) ? "+" : "") + DoubleToString(pct, GetDec(Dashboard_Pct_Decimals, 2)) + Text_DashboardEstLossPctSymbol,
                 (pct >= 0.0) ? EstLossColorPlus : EstLossColorMinus, Size_DashboardEstLossPctValue);
        }
     }

   if(Show_DashboardEstProfit)
     {
      int estDec = GetDec(Dashboard_EstSlot_Decimals, Dashboard_EstProfitInPips ? 1 : 2);
      double v = Dashboard_EstProfitInPips ? g_EstProfitPips : g_EstProfitMoney;
      string u = Dashboard_ShowEstProfitUnit ? (Dashboard_EstProfitInPips ? Text_DashboardEstProfitPipsUnit : Text_DashboardEstProfitMoneyUnit) : "";
      SetText("EPL_VAL", ((v >= 0.0) ? "+" : "") + DoubleToString(v, estDec) + u,
              (v >= 0.0) ? EstProfitColorPlus : EstProfitColorMinus, Size_DashboardEstProfitValue);
      if(Show_DashboardEstProfitPct)
        {
         double pct = (g_EstProfitMoney / balance) * 100.0;
         SetText("EPL_PCT_VAL", ((pct >= 0.0) ? "+" : "") + DoubleToString(pct, GetDec(Dashboard_Pct_Decimals, 2)) + Text_DashboardEstProfitPctSymbol,
                 (pct >= 0.0) ? EstProfitColorPlus : EstProfitColorMinus, Size_DashboardEstProfitPctValue);
        }
     }

   //================= 8EMA-BLOCK =====================================
   if(Show_DbEntryMode)
      SetText("EMODE", Text_DbEntryModeLabel + " " + EntryModeText() +
                       Text_DbColorModeLabel + " " + ColorModeText(),
              Color_DbEntryMode, Size_DbEntryMode);

   if(Show_DbTrend)
      SetText("TREND", Text_DbTrendLabel + " " + DirText(g_trendDir) +
                       Text_DbStructureLabel + " " + StructText(g_structDir),
              DirColor(g_trendDir), Size_DbTrend);

   if(Show_DbEma)
     {
      double ema  = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
      double dist = (pip > 0.0) ? (Bid - ema) / pip : 0.0;
      SetText("EMA", Text_DbEmaLabel + " " + DoubleToString(ema, GetDec(Dashboard_Price_Decimals, digits)) +
                     Text_DbEmaDistLabel + " " + DoubleToString(dist, GetDec(Dashboard_Pips_Decimals, 1)) + Text_DbEmaDistUnit,
              Color_DbEma, Size_DbEma);
     }

   if(Show_DbTrades)
     {
      SetText("TRD_VAL", IntegerToString(CountTrades(0)) + " / " + IntegerToString(InpMaxTrades),
              Color_DbTrades, Size_DbTrades);
      string riskTxt;
      if(InpLotMode == LOT_RISK)
         riskTxt = DoubleToString(InpRiskPercent, GetDec(Dashboard_Pct_Decimals, 2)) + "%";
      else if(InpLotMode == LOT_MONEY)
         riskTxt = DoubleToString(InpRiskMoney, GetDec(Dashboard_Money_Decimals, 2)) + Text_DashboardCurrency;
      else
         riskTxt = DoubleToString(InpFixedLots, 2) + " Lot";
      SetText("RISK_VAL", riskTxt, Color_DbTrades, Size_DbTrades);
     }

   if(Show_DbEquity)
     {
      int mDec = GetDec(Dashboard_Money_Decimals, 2);
      SetText("EQ_VAL", DoubleToString(AccountEquity(), mDec) + Text_DashboardCurrency, Color_DbEquity, Size_DbEquity);
      SetText("FM_VAL", DoubleToString(AccountFreeMargin(), mDec) + Text_DashboardCurrency, Color_DbEquity, Size_DbEquity);
     }

   if(Show_DbStatus)
     {
      bool blocked = (g_rejectReason != "");
      SetText("ST_VAL", blocked ? g_rejectReason : Text_DbStatusReady,
              blocked ? Color_DbStatusBlock : Color_DbStatusOk, Size_DbStatus);
     }

   if(Show_DbHtf)
     {
      string htxt;
      if(!InpUseHtfFilter)
         htxt = Text_DbHtfLabel + " " + Text_DbHtfOff;
      else if(g_htfNoData)
         htxt = Text_DbHtfLabel + " " + TfName(g_min[SLOT_HTF]) + " " + Text_DbHtfNoData;
      else
         htxt = Text_DbHtfLabel + " " + TfName(g_min[SLOT_HTF]) +
                " MA" + IntegerToString(InpHtfMaPeriod) + " " + DirText(g_htfDir) +
                " | " + DoubleToString(g_htfSlopePct, 2) + "%";
      SetText("HTF", htxt,
              (InpUseHtfFilter && !g_htfNoData) ? DirColor(g_htfDir) : Color_DbTrendFlat,
              Size_DbHtf);
     }

   if(Show_DbFilterList)
     {
      if(Show_DbFilterHead)
         SetText("FLTH", " " + Pad(FiltCell(Text_DbFilterHeadName),  DbFilter_ColName) +
                               Pad(FiltCell(Text_DbFilterHeadGrp),   DbFilter_ColGrp) +
                               Pad(FiltCell(Text_DbFilterHeadState), DbFilter_ColState) +
                               FiltCell(Text_DbFilterHeadDir),
                 Color_DbFilterHead, Size_DbFilter);

      //--- Im Roh-Modus sind die Filter 1-6 uebergangen. Das soll man sehen,
      //--- statt sechs Zeilen zu lesen, die gar nicht mehr gefragt werden.
      bool byp = (InpDirMode == DIRMODE_EMA8);
      string bt = byp ? Text_DbFilterBypass : "";

      //--- 1) Timeframe-Alignment. Laeuft immer, es gibt keinen Schalter.
      int m1 = DirMask(g_alignDir);
      SetText("FLT0", FilterRowText(Text_DbFilter1, "", "2", !byp, m1, bt),
              byp ? Color_DbFilterOff : FilterMaskColor(true, m1), Size_DbFilter);

      //--- 2) Signal-Timeframe muss mitlaufen.
      bool a2 = InpSignalTfMustAlign;
      int  m2 = a2 ? DirMask(g_slotDir[SLOT_SIGNAL]) : 3;
      SetText("FLT1", FilterRowText(Text_DbFilter2, TfName(g_min[SLOT_SIGNAL]), "2", a2 && !byp, m2, bt),
              byp ? Color_DbFilterOff : FilterMaskColor(a2, m2), Size_DbFilter);

      //--- 3) Marktstruktur HH/HL auf dem Signal-Timeframe.
      bool a3 = InpUseStructure;
      int  m3 = a3 ? DirMask(g_structDir) : 3;
      SetText("FLT2", FilterRowText(Text_DbFilter3, "", "7", a3 && !byp, m3, bt),
              byp ? Color_DbFilterOff : FilterMaskColor(a3, m3), Size_DbFilter);

      //--- 4) Trendfilter aus Gruppe 8. Die beiden Zwangsmodi "nur Buy" und
      //---    "nur Sell" schlagen die gemessene Trendrichtung.
      bool a4 = (InpTrendFilterMode != TRENDMODE_OFF);
      int  m4 = 3;
      if(InpTrendFilterMode == TRENDMODE_BUYONLY)       m4 = 1;
      else if(InpTrendFilterMode == TRENDMODE_SELLONLY) m4 = 2;
      else if(InpTrendFilterMode == TRENDMODE_AUTO)
         m4 = (g_trendDir != 0) ? DirMask(g_trendDir) : (InpTrendUnclearNoEntry ? 0 : 3);
      SetText("FLT3", FilterRowText(Text_DbFilter4,
                                    TfName(g_min[SLOT_TREND1]) + "/" + TfName(g_min[SLOT_TREND2]),
                                    "8", a4 && !byp, m4, bt),
              byp ? Color_DbFilterOff : FilterMaskColor(a4, m4), Size_DbFilter);

      //--- 5) Tagesfilter aus Gruppe 9.
      bool a5 = InpUseDailyFilter;
      int  m5 = a5 ? ((g_dailyDir != 0) ? DirMask(g_dailyDir) : 0) : 3;
      SetText("FLT4", FilterRowText(Text_DbFilter5,
                                    TfName(TfxMinutes(InpDailyTf)) + Text_DbFilterSep + "MA" + IntegerToString(InpDailyMaPeriod),
                                    "9", a5 && !byp, m5, bt),
              byp ? Color_DbFilterOff : FilterMaskColor(a5, m5), Size_DbFilter);

      //--- 6) HTF-Trendfilter aus Gruppe 10. Fehlen die Kerzen, sagt die
      //---    Zeile das offen, statt eine Richtung vorzutaeuschen.
      bool a6 = InpUseHtfFilter;
      int  m6 = 3;
      if(a6 && !g_htfNoData)
         m6 = (g_htfDir != 0) ? DirMask(g_htfDir) : (InpHtfUnclearNoEntry ? 0 : 3);
      string d6 = (a6 && g_htfNoData) ? Text_DbHtfNoData : "";
      SetText("FLT5", FilterRowText(Text_DbFilter6,
                                    TfName(TfxMinutes(InpHtfTf)) + Text_DbFilterSep + "MA" + IntegerToString(InpHtfMaPeriod),
                                    "10", a6 && !byp, m6, (byp ? bt : d6)),
              byp ? Color_DbFilterOff
                  : ((a6 && g_htfNoData) ? Color_DbDirBlock : FilterMaskColor(a6, m6)), Size_DbFilter);

      //--- 7) Die harte Freigabe aus Gruppe 4. Sie greift immer.
      int m7 = (InpAllowBuy ? 1 : 0) + (InpAllowSell ? 2 : 0);
      SetText("FLT6", FilterRowText(Text_DbFilter7, "", "4", true, m7, ""),
              FilterMaskColor(true, m7), Size_DbFilter);

      //--- 8) Marktphase aus Gruppe 61. Kennt keine Richtung: beide oder keine.
      if(Show_DbPhase)
        {
         bool p8 = PhaseFilterOk();
         int  m8 = p8 ? 3 : 0;
         bool n8 = Phase_Active && g_phNoData;
         SetText("FLT7", FilterRowText(Text_DbFilter8, "", "61", Phase_Active, m8, (n8 ? Text_DbPhaseNoData : "")),
                 n8 ? Color_DbDirBlock : FilterMaskColor(Phase_Active, m8), Size_DbFilter);
        }
     }

   if(Show_DbDirDiag)
     {
      bool freeL = (g_blockLong  == "");
      bool freeS = (g_blockShort == "");
      SetText("DIRL", Text_DbDirLongLabel  + " " + (freeL ? Text_DbDirFree : g_blockLong),
              freeL ? Color_DbDirFree : Color_DbDirBlock, Size_DbDirDiag);
      SetText("DIRS", Text_DbDirShortLabel + " " + (freeS ? Text_DbDirFree : g_blockShort),
              freeS ? Color_DbDirFree : Color_DbDirBlock, Size_DbDirDiag);
     }

   if(Show_DbDirCount)
      SetText("DIRC", Text_DbDirCountLabel + " L " + IntegerToString(g_barsLongFree) +
                      " / S " + IntegerToString(g_barsShortFree) +
                      Text_DbDirTradeLabel + " L " + IntegerToString(g_cntTradeLong) +
                      " / S " + IntegerToString(g_cntTradeShort),
              Color_DbDirCount, Size_DbDirCount);

   if(Show_DbMatrix)
     {
      int slots[MATRIX_ROWS];
      slots[0] = SLOT_SIGNAL; slots[1] = SLOT_ALIGN1; slots[2] = SLOT_ALIGN2;
      slots[3] = SLOT_ALIGN3; slots[4] = SLOT_ALIGN4; slots[5] = SLOT_TREND1;
      slots[6] = SLOT_TREND2; slots[7] = SLOT_HTF;
      string labels[MATRIX_ROWS];
      labels[0] = "Signal";  labels[1] = "Align 1"; labels[2] = "Align 2";
      labels[3] = "Align 3"; labels[4] = "Align 4"; labels[5] = "Trend 1";
      labels[6] = "Trend 2"; labels[7] = "HTF";

      for(int m = 0; m < MATRIX_ROWS; m++)
        {
         int sl = slots[m];
         string txt = "";
         color  col = Color_DbTrendFlat;
         if(g_min[sl] > 0)
           {
            string mark = IsStandardMinutes(g_min[sl]) ? " " : Text_DbMatrixSyntheticMark;
            txt = " " + Pad(TfName(g_min[sl]) + mark, 8) +
                  Pad(StructText(g_slotStruct[sl]), 9) +
                  Pad(DirArrow(g_slotEma[sl]), 6) +
                  Pad(DirText(g_slotDir[sl]), 10) + "[" + labels[m] + "]";
            col = DirColor(g_slotDir[sl]);
           }
         SetText("MX" + IntegerToString(m), txt, col, Size_DbMatrix);
        }

      if(Show_DbAlignSummary)
        {
         int have = (g_alignDir > 0) ? g_alignUp
                    : ((g_alignDir < 0) ? g_alignDown : MathMax(g_alignUp, g_alignDown));
         string tail = Text_DbAlignNone;
         if(g_allowedDir > 0) tail = Text_DbAlignLong;
         if(g_allowedDir < 0) tail = Text_DbAlignShort;
         SetText("ALIGN", Text_DbAlignLabel + " " + IntegerToString(have) +
                          Text_DbAlignMinLabel + IntegerToString(InpMinAlignedTfs) + tail,
                 DirColor(g_allowedDir), Size_DbAlign);
        }
     }

   if(Show_DbTotalStats)
     {
      string pf = (g_stGrossLoss > 0.0) ? DoubleToString(g_stGrossWin / g_stGrossLoss, 2)
                                        : (g_stGrossWin > 0.0 ? "unendlich" : "-");
      SetText("TOT1", Text_DbStPfLabel + " " + pf +
                      Text_DbStPlTotalLabel + " " + MoneyStr(g_stPl),
              (g_stPl >= 0.0) ? Color_DbStatsPlus : Color_DbStatsMinus, Size_DbStats);
      SetText("TOT2", Text_DbStBestLabel  + " " + MoneyStr(g_stBest) +
                      Text_DbStWorstLabel + " " + MoneyStr(g_stWorst),
              Color_DbStatsLabel, Size_DbStats);
      SetText("TOT3", Text_DbStDdLabel + " " + MoneyStr(-g_stMaxDd),
              Color_DbStatsMinus, Size_DbStats);
     }
  }

//+------------------------------------------------------------------+
//| Ein-/Ausklappen und Aufraeumen                                   |
//+------------------------------------------------------------------+
void SetPanelVisible(const bool vis)
  {
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, DB_PREFIX) != 0) continue;
      //--- Titel, Hintergrund und Button-Leiste bleiben immer stehen, sonst
      //--- gaebe es keinen Weg zurueck aus dem eingeklappten Zustand.
      if(StringFind(n, DB_PREFIX + "TITLE") == 0) continue;
      if(StringFind(n, DB_PREFIX + "BG") == 0)    continue;
      if(StringFind(n, "BTN") > 0)                continue;
      ObjectSetInteger(0, n, OBJPROP_TIMEFRAMES, vis ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS);
     }
   //--- Der [SET]-Button gehoert zur ATR-Zeile und verschwindet mit ihr.
   ObjectSetInteger(0, DB_PREFIX + "ATRBTN", OBJPROP_TIMEFRAMES, vis ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS);
   ObjectSetInteger(0, DB_PREFIX + "BG", OBJPROP_YSIZE, vis ? Dashboard_Height : Dashboard_Height_Min);
  }

void ApplyMinimizedState() { SetPanelVisible(!g_Minimized); }

void ToggleMinimize()
  {
   g_Minimized = !g_Minimized;
   ApplyMinimizedState();
   if(!g_Minimized) UpdateDashboard();
   UpdateButtons();
   ChartRedraw();
  }

void RemoveDashboard()
  {
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, DB_PREFIX) == 0) ObjectDelete(0, n);
     }
  }

//--- MT4 zeichnet Chart-Objekte in der Reihenfolge, in der sie angelegt
//--- wurden. Ein spaeter aufgezogener Indikator liegt daher UEBER dem
//--- Dashboard, und ein "nach vorne holen" gibt es in MQL4 nicht. Also
//--- wird das Panel neu erzeugt, sobald fremde Objekte dazugekommen sind.
int ForeignObjectCount()
  {
   int c = 0;
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, DB_PREFIX) == 0)    continue;
      if(StringFind(n, ARROW_PREFIX) == 0) continue;
      c++;
     }
   return(c);
  }

void DashboardKeepOnTop()
  {
   if(!ShowDashboard || !Dashboard_KeepOnTop || g_Minimized) return;
   if(TimeCurrent() - g_LastTopCheck < Dashboard_TopCheckSec) return;
   g_LastTopCheck = TimeCurrent();

   int fc = ForeignObjectCount();
   if(g_LastForeignObj < 0)   { g_LastForeignObj = fc; return; }
   if(fc <= g_LastForeignObj) { g_LastForeignObj = fc; return; }

   g_LastForeignObj = fc;
   RemoveDashboard();
   DrawDashboard();
   UpdateDashboard();
   if(Dashboard_LogKeepOnTop)
      Print("DASHBOARD: neue Chart-Objekte erkannt - Panel neu aufgebaut, damit es vorne bleibt.");
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Rueckfrage vor einem Knopfdruck                                  |
//|                                                                   |
//| Liefert true, wenn weitergemacht werden darf. Im Tester und im    |
//| visuellen Modus wird nie gefragt - sonst bliebe ein Testlauf an   |
//| der ersten Abfrage haengen und liefe nie durch.                   |
//+------------------------------------------------------------------+
bool Rueckfrage(const bool an, const bool schaltetAus, const string text)
  {
   if(!Ask_Active || !an) return(true);
   if(Ask_OnlyWhenOff && !schaltetAus) return(true);
   if(IsTesting() || IsOptimization() || IsVisualMode()) return(true);
   return(MessageBox(text, Ask_Title, MB_YESNO | MB_ICONQUESTION) == IDYES);
  }

//+------------------------------------------------------------------+
//| Klicks auf die Button-Leiste und auf [SET]                       |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_OBJECT_CLICK) return;

   if(sparam == DB_PREFIX + "ATRBTN")
     {
      if(ATR_AllowSLApply &&
         Rueckfrage(Ask_AtrSet, (g_AtrSLOverride > 0.0), Ask_AtrSetText))
        {
         //--- Taster: einmal klicken friert den aktuellen ATR als festen SL
         //--- ein, nochmal klicken gibt ihn wieder frei.
         if(g_AtrSLOverride > 0.0)
           {
            g_AtrSLOverride = 0.0;
            Print("ATR [SET]: Uebernahme aufgehoben - es gilt wieder der ATR-SL-Modus.");
           }
         else
           {
            g_AtrSLOverride = MathRound(ATR_GetPips());
            Print("ATR [SET]: SL auf ", DoubleToString(g_AtrSLOverride, 0),
                  " Pips festgesetzt - der ATR-SL-Modus wird solange ignoriert.");
           }
        }
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(ShowDashboard && !g_Minimized) UpdateDashboard();
      ChartRedraw();
      return;
     }
   if(sparam == DB_PREFIX + "MINBTN")
     {
      ToggleMinimize(); SaveButtonStates();
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      return;
     }
   if(sparam == DB_PREFIX + "PWRBTN")
     {
      if(!Rueckfrage(Ask_Power, g_Powered, g_Powered ? Ask_PowerOff : Ask_PowerOn))
        { ObjectSetInteger(0, sparam, OBJPROP_STATE, false); ChartRedraw(); return; }
      g_Powered = !g_Powered;
      UpdateButtons(); SaveButtonStates();
      Print("HANDEL ", g_Powered ? "EINGESCHALTET" : "AUSGESCHALTET");
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(ShowDashboard && !g_Minimized) UpdateDashboard();
      ChartRedraw();
      return;
     }
   if(sparam == DB_PREFIX + "BEBTN")
     {
      if(!Rueckfrage(Ask_BE, g_BE_On, g_BE_On ? Ask_BEOff : Ask_BEOn))
        { ObjectSetInteger(0, sparam, OBJPROP_STATE, false); ChartRedraw(); return; }
      g_BE_On = !g_BE_On;
      UpdateButtons(); SaveButtonStates();
      Print("Break-Even ", g_BE_On ? "EINGESCHALTET" : "AUSGESCHALTET");
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(ShowDashboard && !g_Minimized) UpdateDashboard();
      ChartRedraw();
      return;
     }
   if(sparam == DB_PREFIX + "TSBTN")
     {
      if(!Rueckfrage(Ask_TS, g_TS_On, g_TS_On ? Ask_TSOff : Ask_TSOn))
        { ObjectSetInteger(0, sparam, OBJPROP_STATE, false); ChartRedraw(); return; }
      g_TS_On = !g_TS_On;
      UpdateButtons(); SaveButtonStates();
      Print("Trailing-Stop ", g_TS_On ? "EINGESCHALTET" : "AUSGESCHALTET");
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(ShowDashboard && !g_Minimized) UpdateDashboard();
      ChartRedraw();
      return;
     }
   if(sparam == DB_PREFIX + "RESETBTN")
     {
      if(!Rueckfrage(Ask_Reset, true, Ask_ResetText))
        { ObjectSetInteger(0, sparam, OBJPROP_STATE, false); ChartRedraw(); return; }
      g_ResetClickTime = TimeCurrent();
      g_TotalModified  = 0;
      g_TotalSkipped   = 0;
      g_AtrSLOverride  = 0.0;
      g_MG_ResetTime   = TimeCurrent();
      g_barsLongFree = 0; g_barsShortFree = 0;
      g_cntTradeLong = 0; g_cntTradeShort = 0;
      HistClearAll();
      g_MinSpread = 999999; g_MaxSpread = 0; g_SumSpread = 0.0; g_SpreadCount = 0;
      g_LastDrawdownCalc = 0;
      RefreshStats(true);
      UpdateButtons();
      Print("RESET ausgefuehrt: ATR-Uebernahme, Spread-Statistik und Zaehler zurueckgesetzt.");
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      if(ShowDashboard && !g_Minimized) UpdateDashboard();
      ChartRedraw();
      return;
     }
  }
//+------------------------------------------------------------------+
//| ####################################################################
//| #                                                                  #
//| #   LEBENSZYKLUS                                                   #
//| #                                                                  #
//| ####################################################################
//+------------------------------------------------------------------+

//--- init() laeuft nicht nur beim Draufziehen, sondern auch nach jedem
//--- Timeframe- oder Symbolwechsel. UninitializeReason() liefert dort den
//--- Grund des vorherigen Beendens - REASON_CHARTCHANGE trennt beides.
bool IsChartChangeRestart() { return(UninitializeReason() == REASON_CHARTCHANGE); }

void ShowPopup(const string title, const string text, const int style, const bool showOnTFChange)
  {
   if(!showOnTFChange && IsChartChangeRestart()) return;
   if(IsTesting() || IsOptimization()) { Print(title, ": ", text); return; }
   if(style == (int)POPUP_MODAL) MessageBox(text, title, MB_OK | MB_ICONINFORMATION);
   else                          Alert(title, " - ", text);
  }

int OnInit()
  {
   g_digits = (int)MarketInfo(_Symbol, MODE_DIGITS);
   g_pip    = GetPipSize();

   //--- Fruehe Abbruchgruende: lieber hier laut, als spaeter still falsch.
   if(InpEmaPeriod < 1 || InpTrendEmaFast < 1 || InpTrendEmaSlow < 1)
     { Print("FEHLER: EMA-Perioden muessen >= 1 sein."); return(INIT_PARAMETERS_INCORRECT); }
   if(InpTrendEmaFast >= InpTrendEmaSlow)
     { Print("FEHLER: Trend EMA fast muss kleiner als Trend EMA slow sein."); return(INIT_PARAMETERS_INCORRECT); }
   if(InpFractalStrength < 1)
     { Print("FEHLER: Fraktal-Staerke muss >= 1 sein."); return(INIT_PARAMETERS_INCORRECT); }
   if(InpMinAlignedTfs < 1)
     { Print("FEHLER: Min. uebereinstimmende Timeframes muss >= 1 sein."); return(INIT_PARAMETERS_INCORRECT); }
   if(InpUseHtfFilter && InpHtfMaPeriod < 1)
     { Print("FEHLER: HTF-MA-Periode muss >= 1 sein."); return(INIT_PARAMETERS_INCORRECT); }
   int htfBars = (InpHtfSlopeBars > 1) ? InpHtfSlopeBars : 1;
   if(InpUseHtfFilter && InpHtfMaPeriod + htfBars + 2 > SLOT_BARS)
     {
      PrintFormat("FEHLER: HTF-MA-Periode %d passt nicht in den Puffer von %d Kerzen (max. %d).",
                  InpHtfMaPeriod, SLOT_BARS, SLOT_BARS - htfBars - 2);
      return(INIT_PARAMETERS_INCORRECT);
     }

   //--- Slots belegen
   for(int s = 0; s < MAX_SLOTS; s++) { g_min[s] = 0; g_bars[s] = 0; }

   g_min[SLOT_SIGNAL] = TfxMinutes(InpSignalTf);
   g_min[SLOT_ALIGN1] = TfxMinutes(InpAlignTf1);
   g_min[SLOT_ALIGN2] = TfxMinutes(InpAlignTf2);
   g_min[SLOT_ALIGN3] = TfxMinutes(InpAlignTf3);
   g_min[SLOT_ALIGN4] = TfxMinutes(InpAlignTf4);
   g_min[SLOT_TREND1] = TfxMinutes(InpTrendTf1);
   g_min[SLOT_TREND2] = TfxMinutes(InpTrendTf2);
   g_min[SLOT_DAILY]  = InpUseDailyFilter ? TfxMinutes(InpDailyTf) : 0;
   g_min[SLOT_HTF]    = InpUseHtfFilter   ? TfxMinutes(InpHtfTf)   : 0;

   if(g_min[SLOT_SIGNAL] <= 0)
     { Print("FEHLER: Signal-Timeframe darf nicht 'aus' sein."); return(INIT_PARAMETERS_INCORRECT); }

   int activeAlign = 0;
   for(int a = SLOT_ALIGN1; a <= SLOT_ALIGN4; a++)
      if(g_min[a] > 0) activeAlign++;

   if(activeAlign < InpMinAlignedTfs)
     {
      PrintFormat("FEHLER: Nur %d Alignment-Timeframes aktiv, aber %d gefordert.",
                  activeAlign, InpMinAlignedTfs);
      return(INIT_PARAMETERS_INCORRECT);
     }

   ArrayInitialize(g_trkBestSL, 0.0);
   ArrayInitialize(g_trkLastSL, 0.0);
   ArrayInitialize(g_trkManual, 0);
   g_trkCount = 0;

   LoadButtonStates();
   HistRebuildRegistry();

   //--- Ohne laufenden Timer haengt der EA allein an den Ticks des Symbols.
   //--- Auf einem Chart mit geschlossenem Markt heisst das: er laeuft nicht.
   int iv = CheckIntervalSec; if(iv < 1) iv = 1;
   g_TimerOK = EventSetTimer(iv);
   if(!g_TimerOK)
      Print("WARNUNG: der Timer liess sich nicht setzen (Fehler ", GetLastError(),
            "). Der EA arbeitet dann nur, wenn Ticks hereinkommen.");

   BuildAllSlots();
   RefreshMarketView();
   RefreshStats(true);

   g_lastBarTime      = SlotTime(SLOT_SIGNAL, 0);
   g_dayOfYear        = TimeDayOfYear(TimeCurrent());
   g_dayStartEquity   = AccountEquity();
   g_stPeakEquity     = AccountEquity();
   g_dayBlocked       = false;
   g_LastCleanupTime  = TimeCurrent();

   if(Show_PopupMessage1)
      ShowPopup(PopupMessage1_Title, PopupMessage1_Text, (int)PopupMessage1_Style, PopupMessage1_ShowOnTFChange);

   if(ShowDashboard)
     {
      //--- Immer erst vollstaendig aufbauen und befuellen ...
      bool wasMin = g_Minimized;
      g_Minimized = false;
      DrawDashboard();
      UpdateDashboard();
      //--- ... und danach zusammenklappen, falls der Zustand gespeichert war.
      //--- Sonst stuende das Panel nach einem Timeframe-Wechsel offen und leer da.
      g_Minimized = wasMin;
      if(g_Minimized) ApplyMinimizedState();
     }

   PrintFormat("8EMATC EA v18.00 gestartet | %s | Signal-TF %s | Alignment %s/%s/%s/%s (min. %d) | Handel %s",
               _Symbol, TfName(g_min[SLOT_SIGNAL]),
               TfName(g_min[SLOT_ALIGN1]), TfName(g_min[SLOT_ALIGN2]),
               TfName(g_min[SLOT_ALIGN3]), TfName(g_min[SLOT_ALIGN4]),
               InpMinAlignedTfs, (g_Powered ? "AN" : "AUS"));
   PrintFormat("Richtungsfilter | Trend %s + %s | Tagesfilter %s | HTF-Filter %s | Long %s / Short %s",
               TfName(g_min[SLOT_TREND1]), TfName(g_min[SLOT_TREND2]),
               (InpUseDailyFilter ? TfName(g_min[SLOT_DAILY]) : "aus"),
               (InpUseHtfFilter ? (TfName(g_min[SLOT_HTF]) + " MA" + IntegerToString(InpHtfMaPeriod)) : "aus"),
               (InpAllowBuy ? "erlaubt" : "gesperrt"), (InpAllowSell ? "erlaubt" : "gesperrt"));

   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   SaveButtonStates();
   EventKillTimer();
   RemoveDashboard();
   LinesClear();
   Comment("");
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
      DeleteAllObjects();
  }

//+------------------------------------------------------------------+
//| Ein Zyklus: erst verwalten, dann nach einem Einstieg suchen.     |
//| Die Reihenfolge ist Absicht - eine offene Position hat immer      |
//| Vorrang vor einer neuen.                                          |
//+------------------------------------------------------------------+
void RunCycle(const bool fromTick)
  {
   CheckNewDay();
   KzUpdate();
   TrackCleanup();

   UpdateMartingaleTracking();

   if(g_Powered)
     {
      CheckSLOvershoot();
      //--- Reihenfolge wie im Manager: CycleOrder_StagesFirst entscheidet,
      //--- ob die BE-/TS-Stufen ihre Teil-Schluesse VOR den Geld-Schluessen
      //--- nehmen duerfen. Sonst ueberholt der Ausgleich sie.
      if(CycleOrder_StagesFirst)
        {
         ManagePositions();
         CheckCloseAll();
         CheckProfitTargetClose();
        }
      else
        {
         CheckCloseAll();
         CheckProfitTargetClose();
         ManagePositions();
        }
     }

   bool newBar = IsNewBar();
   if(newBar)
     {
      BuildAllSlots();
      RefreshMarketView();
      //--- Einmal je Kerze mitschreiben, welche Richtung ueberhaupt frei war.
      //--- Steht hier spaeter L 0, war Long nie an der Reihe - dann liegt es
      //--- an den Filtern und nicht daran, dass kein Setup kam.
      if(g_blockLong  == "") g_barsLongFree++;
      if(g_blockShort == "") g_barsShortFree++;
     }

   RefreshStats(false);

   if(TimeCurrent() - g_LastCleanupTime >= CleanupIntervalSec)
     {
      CleanupStageStateGVs();
      g_LastCleanupTime = TimeCurrent();
     }

   if(ShowDashboard)
     {
      UpdateDashboard();
      UpdateButtons();
      DashboardKeepOnTop();
     }

   DrawTradeLines();

   //--- Ab hier geht es nur noch um NEUE Einstiege.
   if(!g_Powered) { g_rejectReason = "Power-Button ist AUS"; return; }
   if(InpNewBarOnly && !newBar) return;

   if(!newBar)
     {
      BuildAllSlots();
      RefreshMarketView();
     }

   if(g_allowedDir == 0) return;

   string patName = "";
   int setupBar = FindSetupBar(g_allowedDir, patName);
   if(setupBar < 0)
     {
      if(g_rejectReason == "") g_rejectReason = "kein Setup";
      return;
     }

   g_setupBar    = setupBar;
   g_lastPattern = (patName == "" ? "Rejection" : patName);

   //--- Auf Wunsch bleibt auch fuer Setups ein Satz Level stehen, aus denen
   //--- gar kein Trade wurde - sonst sieht man spaeter nur die Gewinner der
   //--- Filterkette und nie, was knapp durchgefallen ist.
   if(Lines_HistoryOnSignal)
     {
      double hPx = (g_allowedDir > 0) ? Ask : Bid;
      DrawHistorySet(g_allowedDir, hPx, ComputeStopLoss(g_allowedDir, hPx),
                     SlotTime(SLOT_SIGNAL, setupBar));
     }

   if(InpCloseOnOpp) CloseOppositeTrades(g_allowedDir);

   if(!TradingAllowed(g_allowedDir)) return;

   //--- Nur ein Einstieg je Signalkerze.
   if(SlotTime(SLOT_SIGNAL, 0) == g_lastTradeBar) return;

   DrawSignalArrow(g_allowedDir, setupBar, g_lastPattern);

   if(OpenTrade(g_allowedDir))
      g_lastTradeBar = SlotTime(SLOT_SIGNAL, 0);
  }

void OnTick()  { RunCycle(true);  }
void OnTimer() { RunCycle(false); }
//+------------------------------------------------------------------+
