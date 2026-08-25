//+------------------------------------------------------------------+
//|                               EMA8_TrendContinuation_EA_v2.00.mq4 |
//|                     8 EMA Trend Continuation Expert Advisor (MT4) |
//|                                                          v2.00    |
//|                                                                  |
//|  Kern-Setup (Rejection):                                          |
//|    Trend bullisch -> Kerze beruehrt oder durchsticht die EMA8 mit  |
//|    dem Docht, der KOERPER bleibt aber (bis auf X %) oberhalb der   |
//|    EMA8. Die Farbe der Kerze ist per Modus einstellbar - ein       |
//|    roter Hammer im Long-Setup ist ausdruecklich erlaubt.           |
//|                                                                  |
//|  Zusaetzliche Trigger: Kerzenmuster (Hammer / Shooting Star u.a.)  |
//|                                                                  |
//|  Richtungsfilter (alle kombinierbar):                             |
//|    - Marktstruktur HH/HL vs. LH/LL (Fraktale)                     |
//|    - Timeframe-Alignment (min. N von 4 TFs, auch M2/M3/M4/M6/...) |
//|    - Trendfilter EMA fast/slow auf zwei Timeframes                |
//|    - Tagesfilter (D1 EMA21)                                       |
//+------------------------------------------------------------------+
#property copyright "8 EMA Trend Continuation EA"
#property version   "2.00"
#property strict

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
// Erweiterte Timeframe-Auswahl. Der Wert entspricht den Minuten.
// Nicht-Standard-Timeframes (M2, M3, M4, M6, M10, M12, M20, H2, H3,
// H6, H8, H12) werden vom EA aus dem naechstkleineren Standard-TF
// selbst aggregiert.
enum ENUM_TF_EXT
  {
   TFX_CURRENT =     0, // Chart-Timeframe
   TFX_M1      =     1, // M1
   TFX_M2      =     2, // M2  (synthetisch)
   TFX_M3      =     3, // M3  (synthetisch)
   TFX_M4      =     4, // M4  (synthetisch)
   TFX_M5      =     5, // M5
   TFX_M6      =     6, // M6  (synthetisch)
   TFX_M10     =    10, // M10 (synthetisch)
   TFX_M12     =    12, // M12 (synthetisch)
   TFX_M15     =    15, // M15
   TFX_M20     =    20, // M20 (synthetisch)
   TFX_M30     =    30, // M30
   TFX_H1      =    60, // H1
   TFX_H2      =   120, // H2  (synthetisch)
   TFX_H3      =   180, // H3  (synthetisch)
   TFX_H4      =   240, // H4
   TFX_H6      =   360, // H6  (synthetisch)
   TFX_H8      =   480, // H8  (synthetisch)
   TFX_H12     =   720, // H12 (synthetisch)
   TFX_D1      =  1440, // D1
   TFX_W1      = 10080, // W1
   TFX_MN1     = 43200, // MN1
   TFX_OFF     =    -1  // --- Slot aus ---
  };

enum ENUM_ENTRY_MODE
  {
   ENTRY_REJECTION   = 0, // A) nur EMA8-Rejection
   ENTRY_CROSS       = 1, // B) nur EMA8 Close-Cross
   ENTRY_PATTERN     = 2, // C) nur Kerzenmuster
   ENTRY_REJ_AND_PAT = 3, // D) Rejection UND Muster (streng)
   ENTRY_REJ_OR_PAT  = 4, // E) Rejection ODER Muster
   ENTRY_ALL         = 5  // F) Rejection ODER Cross ODER Muster
  };

enum ENUM_COLOR_MODE
  {
   COLOR_ANY     = 0, // Farbe egal (nur Rejection zaehlt)
   COLOR_MATCH   = 1, // passend: Long = bullische Kerze
   COLOR_INVERSE = 2  // invertiert: Long = baerische Kerze
  };

enum ENUM_TREND_MODE
  {
   TRENDMODE_AUTO     = 0, // Auto: Buy bei Uptrend, Sell bei Downtrend
   TRENDMODE_OFF      = 1, // EA unveraendert (Buy und Sell erlaubt)
   TRENDMODE_BUYONLY  = 2, // Nur Buy
   TRENDMODE_SELLONLY = 3  // Nur Sell
  };

enum ENUM_TREND_METHOD
  {
   TMETH_EMA       = 0, // EMA fast/slow
   TMETH_STRUCTURE = 1, // Marktstruktur HH/HL
   TMETH_BOTH      = 2, // beide muessen uebereinstimmen
   TMETH_EITHER    = 3  // eines von beiden reicht
  };

enum ENUM_ALIGN_METHOD
  {
   ALIGNM_STRUCTURE = 0, // Marktstruktur
   ALIGNM_EMA       = 1, // EMA8-Steigung
   ALIGNM_BOTH      = 2  // beide muessen uebereinstimmen
  };

enum ENUM_SL_MODE
  {
   SLM_SWING     = 0, // Swing High/Low + Puffer
   SLM_PATTERN   = 1, // Tief/Hoch der Setup-Kerze + Puffer
   SLM_STRUCTURE = 2, // letztes Struktur-Swing + Puffer
   SLM_ATR       = 3, // ATR x Faktor
   SLM_FIXED     = 4, // Feste Pips
   SLM_EMA       = 5  // EMA8 +/- Puffer
  };

enum ENUM_TP_MODE
  {
   TPM_RR    = 0, // Risk-Reward-Vielfaches vom SL
   TPM_ATR   = 1, // ATR x Faktor
   TPM_FIXED = 2, // Feste Pips
   TPM_NONE  = 3  // Kein TakeProfit
  };

enum ENUM_TRAIL_MODE
  {
   TRL_NONE  = 0, // Kein Trailing
   TRL_FIXED = 1, // Feste Pips
   TRL_ATR   = 2, // ATR x Faktor
   TRL_EMA   = 3  // Entlang der EMA8
  };

enum ENUM_LOT_MODE
  {
   LOT_FIXED = 0, // Feste Lotgroesse
   LOT_RISK  = 1  // Risiko in % vom Kontostand
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string  s01 = "===== 1. Allgemein =====";                     // .
input int              InpMagic          = 8080801;                 // Magic Number
input string           InpComment        = "8EMA_TC";               // Order-Kommentar
input ENUM_TF_EXT      InpSignalTf       = TFX_CURRENT;             // Signal-Timeframe
input int              InpSlippage       = 30;                      // Slippage (Points)
input double           InpMaxSpreadPips  = 2.5;                     // Max. Spread in Pips (0 = aus)
input bool             InpNewBarOnly     = true;                    // Signale nur bei neuer Kerze pruefen

input string  s02 = "===== 2. Timeframe-Alignment =====";           // .
input ENUM_TF_EXT      InpAlignTf1       = TFX_M1;                  // Alignment TF 1
input ENUM_TF_EXT      InpAlignTf2       = TFX_M3;                  // Alignment TF 2
input ENUM_TF_EXT      InpAlignTf3       = TFX_M5;                  // Alignment TF 3
input ENUM_TF_EXT      InpAlignTf4       = TFX_OFF;                 // Alignment TF 4
input int              InpMinAlignedTfs  = 2;                       // Min. uebereinstimmende Timeframes
input ENUM_ALIGN_METHOD InpAlignMethod   = ALIGNM_BOTH;             // Richtungsbestimmung je TF
input bool             InpSignalTfMustAlign = true;                 // Signal-TF muss mit ausrichten

input string  s03 = "===== 3. EMA8 / Rejection =====";              // .
input int              InpEmaPeriod      = 8;                       // EMA Periode (Signal-EMA)
input ENUM_APPLIED_PRICE InpEmaPrice     = PRICE_CLOSE;             // EMA Preisbasis
input int              InpSlopeBars      = 3;                       // Kerzen fuer EMA-Steigungsmessung
input double           InpMinSlopePips   = 0.0;                     // Min. EMA-Steigung in Pips (0 = aus)
input double           InpTouchTolPips   = 0.0;                     // Toleranz beim EMA-Touch in Pips
input double           InpMaxBodyBeyondEmaPct = 25.0;               // Max. % des Koerpers auf der falschen EMA-Seite
input double           InpInvalidateBodyPct   = 50.0;               // Setup verworfen ab % Koerper falsche Seite
input double           InpMaxWickPierceAtr    = 0.0;                // Max. Docht-Durchstich in x ATR (0 = frei)
input bool             InpRequireCloseBeyondEma = false;            // Close muss zwingend jenseits der EMA8 liegen

input string  s04 = "===== 4. Entry =====";                         // .
input ENUM_ENTRY_MODE  InpEntryMode      = ENTRY_REJ_OR_PAT;        // Einstiegslogik
input ENUM_COLOR_MODE  InpColorMode      = COLOR_ANY;               // Kerzenfarbe der Rejection-Kerze
input bool             InpPatternAsFilter= false;                   // Kerzenmuster als Pflichtfilter
input bool             InpRequireBreakConfirm = false;              // Bestaetigungskerze abwarten (Ausbruch)
input int              InpMaxWaitBars    = 3;                       // Max. Kerzen bis zur Bestaetigung
input bool             InpAllowBuy       = true;                    // Long-Trades erlauben
input bool             InpAllowSell      = true;                    // Short-Trades erlauben
input bool             InpCloseOnOpp     = false;                   // Gegensignal schliesst offene Position

input string  s05 = "===== 5. Kerzenmuster: Auswahl =====";         // .
input bool             InpPatHammer      = true;                    // Hammer (bullisch)
input bool             InpPatShootingStar= true;                    // Shooting Star (baerisch)
input bool             InpPatEngulfing   = true;                    // Engulfing
input bool             InpPatInvHammer   = false;                   // Inverted Hammer (bullisch)
input bool             InpPatHangingMan  = false;                   // Hanging Man (baerisch)
input bool             InpPatPiercing    = false;                   // Piercing Line / Dark Cloud Cover
input bool             InpPatStar        = false;                   // Morning Star / Evening Star
input bool             InpPatHarami      = false;                   // Harami
input bool             InpPatMarubozu    = false;                   // Marubozu
input bool             InpPatThreeSoldiers = false;                 // Three White Soldiers / Black Crows

input string  s06 = "===== 6. Kerzenmuster: Geometrie (% der Kerze) ====="; // .
input double           InpMinLowerWickPct= 60.0;                    // Hammer: Docht mind. % der Kerze
input double           InpMaxUpperWickPct= 15.0;                    // Hammer: Gegendocht max. % der Kerze
input double           InpMaxBodyPct     = 35.0;                    // Hammer/Star: Koerper max. % der Kerze
input double           InpMinBodyPct     = 55.0;                    // Engulfing/Marubozu: Koerper mind. %
input double           InpMarubozuMaxWickPct = 8.0;                 // Marubozu: Docht je Seite max. %
input double           InpDojiMaxBodyPct = 10.0;                    // Star: Mittelkerze Koerper max. %
input double           InpEngulfMinPct   = 100.0;                   // Engulfing: Koerper >= % des Vorgaengers
input double           InpHaramiMaxBodyPct = 60.0;                  // Harami: Koerper <= % des Vorgaengers
input double           InpMinRangeAtrRatio = 0.5;                   // Musterkerze mind. x ATR gross (0 = aus)
input bool             InpPatternMustTouchEma = true;               // Muster muss die EMA8 beruehrt haben

input string  s07 = "===== 7. Marktstruktur (HH/HL) =====";         // .
input bool             InpUseStructure   = true;                    // Struktur-Filter auf dem Signal-TF
input int              InpFractalStrength= 2;                       // Kerzen links/rechts fuer ein Swing
input int              InpStructureLookback = 120;                  // Kerzen Rueckschau
input bool             InpRequireHHandHL = true;                    // HH UND HL noetig (sonst reicht eines)
input double           InpMinSwingPips   = 0.0;                     // Min. Swing-Abstand in Pips (Rauschfilter)

input string  s08 = "===== 8. Trendfilter =====";                   // .
input ENUM_TREND_MODE  InpTrendFilterMode= TRENDMODE_AUTO;          // Trendfilter Modus
input ENUM_TREND_METHOD InpTrendMethod   = TMETH_EMA;               // Trendbestimmung
input int              InpTrendEmaFast   = 20;                      // Trend EMA fast
input int              InpTrendEmaSlow   = 50;                      // Trend EMA slow
input ENUM_TF_EXT      InpTrendTf1       = TFX_M15;                 // Trend Timeframe 1
input ENUM_TF_EXT      InpTrendTf2       = TFX_M15;                 // Trend Timeframe 2
input bool             InpTrendUnclearNoEntry = true;               // Bei unklarem Trend keine neuen Einstiege

input string  s09 = "===== 9. Tagesfilter =====";                   // .
input bool             InpUseDailyFilter = false;                   // Tagesfilter aktiv (Master-Schalter)
input ENUM_TF_EXT      InpDailyTf        = TFX_D1;                  // Timeframe des Tagesfilters
input int              InpDailyMaPeriod  = 21;                      // Periode
input ENUM_MA_METHOD   InpDailyMaMethod  = MODE_EMA;                // MA-Methode
input ENUM_APPLIED_PRICE InpDailyMaPrice = PRICE_CLOSE;             // Preisbasis
input bool             InpDailyMaSlopeMustAgree = false;            // MA muss zusaetzlich in Trendrichtung laufen

input string  s10 = "===== 10. Money Management =====";             // .
input ENUM_LOT_MODE    InpLotMode        = LOT_RISK;                // Positionsgroesse
input double           InpFixedLots      = 0.10;                    // Feste Lotgroesse
input double           InpRiskPercent    = 1.0;                     // Risiko in % pro Trade
input int              InpMaxTrades      = 1;                       // Max. gleichzeitig offene Trades
input bool             InpOneTradePerDir = true;                    // Max. 1 Trade je Richtung
input double           InpMaxDailyLossPct= 0.0;                     // Max. Tagesverlust in % (0 = aus)

input string  s11 = "===== 11. Stop Loss =====";                    // .
input ENUM_SL_MODE     InpSlMode         = SLM_PATTERN;             // SL-Berechnung
input int              InpSwingLookback  = 10;                      // Kerzen fuer Swing High/Low
input double           InpSlBufferPips   = 1.5;                     // SL-Puffer in Pips
input double           InpAtrSlMult      = 1.5;                     // ATR-Faktor fuer SL
input double           InpSlFixedPips    = 20.0;                    // Fester SL in Pips
input int              InpAtrPeriod      = 14;                      // ATR Periode

input string  s12 = "===== 12. Take Profit =====";                  // .
input ENUM_TP_MODE     InpTpMode         = TPM_RR;                  // TP-Berechnung
input double           InpRiskReward     = 2.0;                     // Risk-Reward-Verhaeltnis
input double           InpAtrTpMult      = 3.0;                     // ATR-Faktor fuer TP
input double           InpTpFixedPips    = 40.0;                    // Fester TP in Pips

input string  s13 = "===== 13. Trade Management =====";             // .
input bool             InpUseBreakEven   = true;                    // Break-Even aktiv
input double           InpBeTriggerR     = 1.0;                     // BE ab X R Gewinn
input double           InpBeOffsetPips   = 0.5;                     // BE-Offset in Pips
input bool             InpUsePartial     = false;                   // Teilverkauf aktiv
input double           InpPartialAtR     = 1.0;                     // Teilverkauf ab X R
input double           InpPartialPercent = 50.0;                    // Teilverkauf in % der Position
input ENUM_TRAIL_MODE  InpTrailMode      = TRL_NONE;                // Trailing-Stop Modus
input double           InpTrailStartR    = 1.0;                     // Trailing startet ab X R
input double           InpTrailPips      = 15.0;                    // Trailing-Abstand in Pips
input double           InpAtrTrailMult   = 2.0;                     // ATR-Faktor fuer Trailing
input double           InpTrailStepPips  = 1.0;                     // Min. Schrittweite fuer SL-Anpassung

input string  s14 = "===== 14. Zeitfilter =====";                   // .
input bool             InpUseTimeFilter  = false;                   // Handelszeiten-Filter aktiv
input int              InpStartHour      = 7;                       // Startstunde (Serverzeit)
input int              InpEndHour        = 20;                      // Endstunde (Serverzeit)
input bool             InpTradeMon       = true;                    // Montag
input bool             InpTradeTue       = true;                    // Dienstag
input bool             InpTradeWed       = true;                    // Mittwoch
input bool             InpTradeThu       = true;                    // Donnerstag
input bool             InpTradeFri       = true;                    // Freitag
input bool             InpTradeSun       = false;                   // Sonntag

input string  s15 = "===== 15. Chart-Pfeile & Dashboard =====";     // .
input bool             InpDrawEntryArrows= true;                    // Einstiegspfeile zeichnen
input int              InpArrowSize      = 2;                       // Pfeilgroesse (1-5)
input color            InpArrowColorBuy  = clrLime;                 // Pfeilfarbe Long
input color            InpArrowColorSell = clrRed;                  // Pfeilfarbe Short
input double           InpArrowOffsetPips= 2.0;                     // Abstand des Pfeils zur Kerze
input bool             InpDrawPatterns   = true;                    // Musternamen am Pfeil anzeigen
input int              InpPatternFontSize= 8;                       // Schriftgroesse der Musternamen
input bool             InpShowPanel      = true;                    // Panel 1: Status
input bool             InpShowTfMatrix   = true;                    // Panel 2: Timeframe-Matrix
input bool             InpShowStats      = true;                    // Panel 3: Statistik
input int              InpStatsRefreshSec= 5;                       // Statistik-Aktualisierung (Sekunden)

//+------------------------------------------------------------------+
//| Slots / globale Datenhaltung                                     |
//+------------------------------------------------------------------+
#define MAX_SLOTS    8
#define SLOT_BARS  500

#define SLOT_SIGNAL  0
#define SLOT_ALIGN1  1
#define SLOT_ALIGN2  2
#define SLOT_ALIGN3  3
#define SLOT_ALIGN4  4
#define SLOT_TREND1  5
#define SLOT_TREND2  6
#define SLOT_DAILY   7

#define ARROW_PREFIX "EMA8TC_"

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

//--- Statistik -----------------------------------------------------
datetime g_statsLast   = 0;
int      g_stTotal     = 0;
int      g_stWins      = 0;
int      g_stLosses    = 0;
double   g_stPl        = 0.0;
double   g_stGrossWin  = 0.0;
double   g_stGrossLoss = 0.0;
double   g_stBest      = 0.0;
double   g_stWorst     = 0.0;
int      g_stToday     = 0;
int      g_stTodayWins = 0;
double   g_stTodayPl   = 0.0;
double   g_stFloating  = 0.0;
double   g_stPeakEquity= 0.0;
double   g_stMaxDd     = 0.0;

//+------------------------------------------------------------------+
//| OnInit                                                           |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_digits = (int)MarketInfo(_Symbol, MODE_DIGITS);
   g_pip    = Point;
   if(g_digits == 3 || g_digits == 5)
      g_pip = Point * 10.0;

   if(InpEmaPeriod < 1 || InpTrendEmaFast < 1 || InpTrendEmaSlow < 1)
     {
      Print("FEHLER: EMA-Perioden muessen >= 1 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpTrendEmaFast >= InpTrendEmaSlow)
     {
      Print("FEHLER: Trend EMA fast muss kleiner als Trend EMA slow sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpFractalStrength < 1)
     {
      Print("FEHLER: Fraktal-Staerke muss >= 1 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpMinAlignedTfs < 1)
     {
      Print("FEHLER: Min. uebereinstimmende Timeframes muss >= 1 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpUsePartial && (InpPartialPercent <= 0.0 || InpPartialPercent >= 100.0))
     {
      Print("FEHLER: Teilverkauf-Prozent muss zwischen 0 und 100 liegen.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   //--- Slots belegen ----------------------------------------------
   for(int s = 0; s < MAX_SLOTS; s++)
     {
      g_min[s]  = 0;
      g_bars[s] = 0;
     }

   g_min[SLOT_SIGNAL] = TfxMinutes(InpSignalTf);
   g_min[SLOT_ALIGN1] = TfxMinutes(InpAlignTf1);
   g_min[SLOT_ALIGN2] = TfxMinutes(InpAlignTf2);
   g_min[SLOT_ALIGN3] = TfxMinutes(InpAlignTf3);
   g_min[SLOT_ALIGN4] = TfxMinutes(InpAlignTf4);
   g_min[SLOT_TREND1] = TfxMinutes(InpTrendTf1);
   g_min[SLOT_TREND2] = TfxMinutes(InpTrendTf2);
   g_min[SLOT_DAILY]  = InpUseDailyFilter ? TfxMinutes(InpDailyTf) : 0;

   if(g_min[SLOT_SIGNAL] <= 0)
     {
      Print("FEHLER: Signal-Timeframe darf nicht 'aus' sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   int activeAlign = 0;
   for(int a = SLOT_ALIGN1; a <= SLOT_ALIGN4; a++)
      if(g_min[a] > 0)
         activeAlign++;

   if(activeAlign < InpMinAlignedTfs)
     {
      PrintFormat("FEHLER: Nur %d Alignment-Timeframes aktiv, aber %d gefordert.",
                  activeAlign, InpMinAlignedTfs);
      return(INIT_PARAMETERS_INCORRECT);
     }

   BuildAllSlots();
   RefreshMarketView();
   RefreshStats(true);

   g_lastBarTime    = SlotTime(SLOT_SIGNAL, 0);
   g_dayOfYear      = TimeDayOfYear(TimeCurrent());
   g_dayStartEquity = AccountEquity();
   g_stPeakEquity   = AccountEquity();
   g_dayBlocked     = false;

   PrintFormat("8 EMA Trend Continuation EA v2.00 gestartet | %s | Signal-TF %s | Alignment %s/%s/%s/%s (min. %d)",
               _Symbol, TfName(g_min[SLOT_SIGNAL]),
               TfName(g_min[SLOT_ALIGN1]), TfName(g_min[SLOT_ALIGN2]),
               TfName(g_min[SLOT_ALIGN3]), TfName(g_min[SLOT_ALIGN4]),
               InpMinAlignedTfs);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| OnDeinit                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Comment("");
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
      DeleteAllObjects();
  }

//+------------------------------------------------------------------+
//| OnTick                                                           |
//+------------------------------------------------------------------+
void OnTick()
  {
   CheckNewDay();
   ManageOpenTrades();

   bool newBar = IsNewBar();

   if(newBar)
     {
      BuildAllSlots();
      RefreshMarketView();
     }

   RefreshStats(false);
   DrawDashboard();

   if(InpNewBarOnly && !newBar)
      return;

   if(!newBar)
     {
      BuildAllSlots();
      RefreshMarketView();
     }

   if(g_allowedDir == 0)
      return;

   string patName = "";
   int    setupBar = FindSetupBar(g_allowedDir, patName);
   if(setupBar < 0)
     {
      if(g_rejectReason == "")
         g_rejectReason = "kein Setup";
      return;
     }

   g_setupBar    = setupBar;
   g_lastPattern = (patName == "" ? "Rejection" : patName);

   if(InpCloseOnOpp)
      CloseOppositeTrades(g_allowedDir);

   if(!TradingAllowed(g_allowedDir))
      return;

   if(SlotTime(SLOT_SIGNAL, 0) == g_lastTradeBar)
      return;

   DrawSignalArrow(g_allowedDir, setupBar, g_lastPattern);

   if(OpenTrade(g_allowedDir))
      g_lastTradeBar = SlotTime(SLOT_SIGNAL, 0);
  }

//+------------------------------------------------------------------+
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
     }
   return(0);
  }

int ComputeDailyDir()
  {
   if(!InpUseDailyFilter || g_min[SLOT_DAILY] <= 0)
      return(0);

   double ma  = SlotMa(SLOT_DAILY, InpDailyMaPeriod, InpDailyMaMethod, InpDailyMaPrice, 1);
   double ma2 = SlotMa(SLOT_DAILY, InpDailyMaPeriod, InpDailyMaMethod, InpDailyMaPrice, 2);
   if(ma <= 0.0 || g_bars[SLOT_DAILY] < 3)
      return(0);

   double c = g_close[SLOT_DAILY][1];
   int d = (c > ma) ? 1 : ((c < ma) ? -1 : 0);

   if(InpDailyMaSlopeMustAgree && ma2 > 0.0)
     {
      if(d > 0 && ma < ma2) d = 0;
      if(d < 0 && ma > ma2) d = 0;
     }
   return(d);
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

   g_allowedDir = ResolveDirection();
  }

//+------------------------------------------------------------------+
//| Alle Richtungsfilter kombinieren                                 |
//+------------------------------------------------------------------+
int ResolveDirection()
  {
   int dir = g_alignDir;

   if(dir == 0)
     {
      g_rejectReason = "TF-Alignment: nur " +
                       IntegerToString(MathMax(g_alignUp, g_alignDown)) +
                       " von " + IntegerToString(InpMinAlignedTfs);
      return(0);
     }

   if(InpSignalTfMustAlign && g_slotDir[SLOT_SIGNAL] != dir)
     {
      g_rejectReason = "Signal-TF laeuft nicht mit";
      return(0);
     }

   if(InpUseStructure && g_structDir != dir)
     {
      g_rejectReason = (g_structDir == 0) ? "Struktur = Range" : "Struktur gegen Alignment";
      return(0);
     }

   //--- Trendfilter-Modus ------------------------------------------
   if(InpTrendFilterMode == TRENDMODE_BUYONLY && dir != 1)
     { g_rejectReason = "Trendfilter: nur Buy erlaubt"; return(0); }
   if(InpTrendFilterMode == TRENDMODE_SELLONLY && dir != -1)
     { g_rejectReason = "Trendfilter: nur Sell erlaubt"; return(0); }

   if(InpTrendFilterMode == TRENDMODE_AUTO)
     {
      if(g_trendDir == 0)
        {
         if(InpTrendUnclearNoEntry)
           { g_rejectReason = "Trend unklar"; return(0); }
        }
      else if(g_trendDir != dir)
        { g_rejectReason = "Trendfilter gegen Setup"; return(0); }
     }

   //--- Tagesfilter -------------------------------------------------
   if(InpUseDailyFilter)
     {
      if(g_dailyDir == 0)
        { g_rejectReason = "Tagesfilter unklar"; return(0); }
      if(g_dailyDir != dir)
        { g_rejectReason = "Tagesfilter gegen Setup"; return(0); }
     }

   if(dir > 0 && !InpAllowBuy)  { g_rejectReason = "Long gesperrt";  return(0); }
   if(dir < 0 && !InpAllowSell) { g_rejectReason = "Short gesperrt"; return(0); }

   return(dir);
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

bool TradingAllowed(const int dir)
  {
   if(!IsTradeAllowed())
     { g_rejectReason = "Handel vom Terminal nicht erlaubt"; return(false); }
   if(IsTradeContextBusy())
     { g_rejectReason = "Trade-Kontext belegt"; return(false); }
   if(g_dayBlocked)
     { g_rejectReason = "Tagesverlustlimit erreicht"; return(false); }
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

   g_rejectReason = "";
   return(true);
  }

bool TimeFilterOk()
  {
   datetime now = TimeCurrent();
   int dow = TimeDayOfWeek(now);

   if(dow == 0 && !InpTradeSun) return(false);
   if(dow == 1 && !InpTradeMon) return(false);
   if(dow == 2 && !InpTradeTue) return(false);
   if(dow == 3 && !InpTradeWed) return(false);
   if(dow == 4 && !InpTradeThu) return(false);
   if(dow == 5 && !InpTradeFri) return(false);
   if(dow == 6) return(false);

   if(!InpUseTimeFilter) return(true);

   int h = TimeHour(now);
   if(InpStartHour == InpEndHour) return(true);
   if(InpStartHour < InpEndHour)  return(h >= InpStartHour && h < InpEndHour);
   return(h >= InpStartHour || h < InpEndHour);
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
double ComputeStopLoss(const int dir, const double entry)
  {
   double sl  = 0.0;
   double buf = InpSlBufferPips * g_pip;

   switch(InpSlMode)
     {
      case SLM_SWING:
        {
         int lb = MathMax(2, MathMin(InpSwingLookback, g_bars[SLOT_SIGNAL] - 2));
         double lvl = (dir > 0) ? g_low[0][1] : g_high[0][1];
         for(int i = 1; i <= lb; i++)
           {
            if(dir > 0 && g_low [0][i] < lvl) lvl = g_low [0][i];
            if(dir < 0 && g_high[0][i] > lvl) lvl = g_high[0][i];
           }
         sl = (dir > 0) ? lvl - buf : lvl + buf;
         break;
        }
      case SLM_PATTERN:
        {
         int b = MathMax(1, MathMin(g_setupBar, g_bars[SLOT_SIGNAL] - 2));
         sl = (dir > 0) ? g_low[0][b] - buf : g_high[0][b] + buf;
         break;
        }
      case SLM_STRUCTURE:
        {
         double lvl = LastSwingLevel(SLOT_SIGNAL, dir);
         if(lvl <= 0.0)
            lvl = (dir > 0) ? g_low[0][1] : g_high[0][1];
         sl = (dir > 0) ? lvl - buf : lvl + buf;
         break;
        }
      case SLM_ATR:
        {
         double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, 1);
         if(atr <= 0.0) atr = InpSlFixedPips * g_pip;
         sl = (dir > 0) ? entry - atr * InpAtrSlMult - buf
                        : entry + atr * InpAtrSlMult + buf;
         break;
        }
      case SLM_FIXED:
         sl = (dir > 0) ? entry - InpSlFixedPips * g_pip
                        : entry + InpSlFixedPips * g_pip;
         break;
      case SLM_EMA:
        {
         double e = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
         sl = (dir > 0) ? e - buf : e + buf;
         break;
        }
     }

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

double ComputeTakeProfit(const int dir, const double entry, const double sl)
  {
   if(InpTpMode == TPM_NONE) return(0.0);

   double risk = MathAbs(entry - sl);
   double tp   = 0.0;

   switch(InpTpMode)
     {
      case TPM_RR:
         tp = (dir > 0) ? entry + risk * InpRiskReward : entry - risk * InpRiskReward;
         break;
      case TPM_ATR:
        {
         double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, 1);
         if(atr <= 0.0) atr = InpTpFixedPips * g_pip;
         tp = (dir > 0) ? entry + atr * InpAtrTpMult : entry - atr * InpAtrTpMult;
         break;
        }
      case TPM_FIXED:
         tp = (dir > 0) ? entry + InpTpFixedPips * g_pip : entry - InpTpFixedPips * g_pip;
         break;
     }

   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   if(minDist <= 0.0) minDist = 2 * Point;
   if(dir > 0 && tp - entry < minDist) tp = entry + minDist;
   if(dir < 0 && entry - tp < minDist) tp = entry - minDist;

   return(NormalizeDouble(tp, g_digits));
  }

double ComputeLots(const int dir, const double entry, const double sl)
  {
   double lots = InpFixedLots;

   if(InpLotMode == LOT_RISK)
     {
      double tickValue = MarketInfo(_Symbol, MODE_TICKVALUE);
      double tickSize  = MarketInfo(_Symbol, MODE_TICKSIZE);
      double slDist    = MathAbs(entry - sl);

      if(tickValue > 0.0 && tickSize > 0.0 && slDist > 0.0)
        {
         double lossPerLot = (slDist / tickSize) * tickValue;
         if(lossPerLot > 0.0)
            lots = AccountBalance() * InpRiskPercent / 100.0 / lossPerLot;
        }
      else
        {
         Print("WARNUNG: TickValue/TickSize nicht verfuegbar - nutze feste Lotgroesse.");
         lots = InpFixedLots;
        }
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

   double slPips = MathAbs(entry - sl) / g_pip;
   if(slPips <= 0.0)
     {
      Print("FEHLER: SL-Abstand ist 0.");
      return(false);
     }

   int   cmd = (dir > 0) ? OP_BUY : OP_SELL;
   color clr = (dir > 0) ? InpArrowColorBuy : InpArrowColorSell;

   for(int attempt = 0; attempt < 3; attempt++)
     {
      RefreshRates();
      entry = (dir > 0) ? Ask : Bid;

      int ticket = OrderSend(_Symbol, cmd, lots, NormalizeDouble(entry, g_digits),
                             InpSlippage, NormalizeDouble(sl, g_digits),
                             NormalizeDouble(tp, g_digits),
                             InpComment, InpMagic, 0, clr);

      if(ticket > 0)
        {
         PrintFormat("TRADE OPEN #%d %s %.2f Lots @ %s | SL %s (%.1f Pips) | TP %s | Setup: %s",
                     ticket, (dir > 0 ? "BUY" : "SELL"), lots,
                     DoubleToString(entry, g_digits),
                     DoubleToString(sl, g_digits), slPips,
                     (tp > 0.0 ? DoubleToString(tp, g_digits) : "-"),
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

//+------------------------------------------------------------------+
//| Trade Management                                                 |
//+------------------------------------------------------------------+
void ManageOpenTrades()
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderMagicNumber() != InpMagic)              continue;
      if(OrderSymbol() != _Symbol)                    continue;
      if(OrderType() > OP_SELL)                       continue;

      int    dir      = (OrderType() == OP_BUY) ? 1 : -1;
      int    ticket   = OrderTicket();
      double lotsOpen = OrderLots();
      double entry    = OrderOpenPrice();
      double sl       = OrderStopLoss();
      double tp       = OrderTakeProfit();

      RefreshRates();
      double price = (dir > 0) ? Bid : Ask;

      double riskDist   = (sl > 0.0) ? MathAbs(entry - sl) : 0.0;
      double profitDist = (dir > 0) ? (price - entry) : (entry - price);
      double rMultiple  = (riskDist > 0.0) ? profitDist / riskDist : 0.0;

      double newSl = sl;

      if(InpUsePartial && riskDist > 0.0 && rMultiple >= InpPartialAtR && !IsPartiallyClosed())
        {
         double minLot = MarketInfo(_Symbol, MODE_MINLOT);
         double part   = NormalizeLots(lotsOpen * InpPartialPercent / 100.0, dir);
         double rest   = lotsOpen - part;
         if(part > 0.0 && part < lotsOpen && rest >= minLot)
            if(ClosePosition(ticket, part))
               continue;
        }

      if(InpUseBreakEven && riskDist > 0.0 && rMultiple >= InpBeTriggerR)
        {
         double be = (dir > 0) ? entry + InpBeOffsetPips * g_pip
                               : entry - InpBeOffsetPips * g_pip;
         if(dir > 0 && newSl < be - Point / 2.0)                   newSl = be;
         if(dir < 0 && (newSl > be + Point / 2.0 || newSl == 0.0)) newSl = be;
        }

      if(InpTrailMode != TRL_NONE && (riskDist <= 0.0 || rMultiple >= InpTrailStartR))
        {
         double trailSl = ComputeTrailStop(dir, price);
         if(trailSl > 0.0)
           {
            if(dir > 0 && trailSl > newSl)                   newSl = trailSl;
            if(dir < 0 && (trailSl < newSl || newSl == 0.0)) newSl = trailSl;
           }
        }

      if(newSl > 0.0 && MathAbs(newSl - sl) >= InpTrailStepPips * g_pip)
        {
         double clamped = ClampStopToMarket(dir, newSl);
         if(clamped > 0.0)
            ModifyPosition(ticket, clamped, tp);
        }
     }
  }

double ComputeTrailStop(const int dir, const double price)
  {
   double sl = 0.0;
   switch(InpTrailMode)
     {
      case TRL_FIXED:
         sl = (dir > 0) ? price - InpTrailPips * g_pip : price + InpTrailPips * g_pip;
         break;
      case TRL_ATR:
        {
         double atr = SlotAtr(SLOT_SIGNAL, InpAtrPeriod, 1);
         if(atr <= 0.0) return(0.0);
         sl = (dir > 0) ? price - atr * InpAtrTrailMult : price + atr * InpAtrTrailMult;
         break;
        }
      case TRL_EMA:
        {
         double e = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
         if(e <= 0.0) return(0.0);
         sl = (dir > 0) ? e - InpSlBufferPips * g_pip : e + InpSlBufferPips * g_pip;
         break;
        }
      default: return(0.0);
     }
   return(NormalizeDouble(sl, g_digits));
  }

double ClampStopToMarket(const int dir, const double sl)
  {
   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   if(minDist <= 0.0) minDist = 2 * Point;

   RefreshRates();
   if(dir > 0) { if(Bid - sl < minDist) return(0.0); }
   else        { if(sl - Ask < minDist) return(0.0); }
   return(NormalizeDouble(sl, g_digits));
  }

bool IsPartiallyClosed()
  {
   return(StringFind(OrderComment(), "from #") >= 0);
  }

bool ClosePosition(const int ticket, const double lots)
  {
   for(int attempt = 0; attempt < 3; attempt++)
     {
      if(!OrderSelect(ticket, SELECT_BY_TICKET, MODE_TRADES)) return(false);
      RefreshRates();
      double price = (OrderType() == OP_BUY) ? Bid : Ask;

      if(OrderClose(ticket, lots, NormalizeDouble(price, g_digits), InpSlippage, clrWhite))
        {
         PrintFormat("CLOSE #%d %.2f Lots @ %s", ticket, lots, DoubleToString(price, g_digits));
         return(true);
        }
      PrintFormat("OrderClose Fehler %d (Versuch %d/3)", GetLastError(), attempt + 1);
      Sleep(300);
     }
   return(false);
  }

bool ModifyPosition(const int ticket, const double sl, const double tp)
  {
   if(!OrderSelect(ticket, SELECT_BY_TICKET, MODE_TRADES)) return(false);
   if(MathAbs(OrderStopLoss() - sl) < Point / 2.0 &&
      MathAbs(OrderTakeProfit() - tp) < Point / 2.0)
      return(false);

   for(int attempt = 0; attempt < 3; attempt++)
     {
      if(OrderModify(ticket, OrderOpenPrice(),
                     NormalizeDouble(sl, g_digits),
                     NormalizeDouble(tp, g_digits), 0, clrGold))
        {
         PrintFormat("MODIFY #%d SL=%s", ticket, DoubleToString(sl, g_digits));
         return(true);
        }
      int err = GetLastError();
      if(err == 1) return(false);
      PrintFormat("OrderModify Fehler %d (Versuch %d/3)", err, attempt + 1);
      Sleep(300);
     }
   return(false);
  }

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

//+------------------------------------------------------------------+
//| ======================== STATISTIK ============================ |
//+------------------------------------------------------------------+
void RefreshStats(const bool force)
  {
   if(!InpShowStats) return;
   if(!force && TimeCurrent() - g_statsLast < InpStatsRefreshSec) return;
   g_statsLast = TimeCurrent();

   g_stTotal = 0; g_stWins = 0; g_stLosses = 0;
   g_stPl = 0.0; g_stGrossWin = 0.0; g_stGrossLoss = 0.0;
   g_stBest = 0.0; g_stWorst = 0.0;
   g_stToday = 0; g_stTodayWins = 0; g_stTodayPl = 0.0;
   g_stFloating = 0.0;

   datetime dayStart = iTime(_Symbol, PERIOD_D1, 0);

   for(int i = 0; i < OrdersHistoryTotal(); i++)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) continue;
      if(OrderMagicNumber() != InpMagic)               continue;
      if(OrderSymbol() != _Symbol)                     continue;
      if(OrderType() > OP_SELL)                        continue;

      double pl = OrderProfit() + OrderSwap() + OrderCommission();
      g_stTotal++;
      g_stPl += pl;

      if(pl >= 0.0) { g_stWins++;   g_stGrossWin  += pl; }
      else          { g_stLosses++; g_stGrossLoss += -pl; }

      if(pl > g_stBest)  g_stBest  = pl;
      if(pl < g_stWorst) g_stWorst = pl;

      if(OrderCloseTime() >= dayStart)
        {
         g_stToday++;
         g_stTodayPl += pl;
         if(pl >= 0.0) g_stTodayWins++;
        }
     }

   for(int j = OrdersTotal() - 1; j >= 0; j--)
     {
      if(!OrderSelect(j, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderMagicNumber() != InpMagic)              continue;
      if(OrderSymbol() != _Symbol)                    continue;
      g_stFloating += OrderProfit() + OrderSwap() + OrderCommission();
     }
  }

//+------------------------------------------------------------------+
//| ======================== DASHBOARD ============================ |
//+------------------------------------------------------------------+
string DirText(const int d)
  {
   if(d > 0) return("BULLISCH");
   if(d < 0) return("BAERISCH");
   return("neutral  ");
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

string TfMatrixRow(const int slot, const string label)
  {
   if(g_min[slot] <= 0)
      return("");
   string synth = IsStandardMinutes(g_min[slot]) ? "  " : " *";
   return("  " + Pad(TfName(g_min[slot]) + synth, 8) +
          Pad(StructText(g_slotStruct[slot]), 8) +
          Pad(DirArrow(g_slotEma[slot]), 6) +
          DirText(g_slotDir[slot]) + "   [" + label + "]\n");
  }

void DrawDashboard()
  {
   if(!InpShowPanel && !InpShowTfMatrix && !InpShowStats)
      return;

   string txt = "";

   //--- Panel 1: Status --------------------------------------------
   if(InpShowPanel)
     {
      double ema   = SlotMa(SLOT_SIGNAL, InpEmaPeriod, MODE_EMA, InpEmaPrice, 1);
      double distP = (ema > 0.0) ? (Bid - ema) / g_pip : 0.0;

      string trendMode = "";
      switch(InpTrendFilterMode)
        {
         case TRENDMODE_AUTO:     trendMode = "Auto (" + DirText(g_trendDir) + ")"; break;
         case TRENDMODE_OFF:      trendMode = "aus (Buy+Sell frei)";                break;
         case TRENDMODE_BUYONLY:  trendMode = "nur Buy";                            break;
         case TRENDMODE_SELLONLY: trendMode = "nur Sell";                           break;
        }

      string daily = "aus";
      if(InpUseDailyFilter)
         daily = (g_dailyDir > 0) ? "ueber MA" : ((g_dailyDir < 0) ? "unter MA" : "unklar");

      txt += "===== 8 EMA TREND CONTINUATION EA v2.00 =====\n";
      txt += "Symbol / Signal-TF : " + _Symbol + " / " + TfName(g_min[SLOT_SIGNAL]) + "\n";
      txt += "Entry-Modus        : " + EntryModeText() + "\n";
      txt += "Kerzenfarbe        : " + ColorModeText() + "\n";
      txt += "EMA" + IntegerToString(InpEmaPeriod) + " / Abstand    : " +
             DoubleToString(ema, g_digits) + "  (" + DoubleToString(distP, 1) + " Pips)\n";
      txt += "Trendfilter        : " + trendMode + "\n";
      txt += "Tagesfilter        : " + daily + "\n";
      txt += "Spread             : " + DoubleToString((Ask - Bid) / g_pip, 1) + " / max " +
             DoubleToString(InpMaxSpreadPips, 1) + " Pips\n";
      txt += "Offene Trades      : " + IntegerToString(CountTrades(0)) + " / " +
             IntegerToString(InpMaxTrades) + "\n";
      txt += "Risiko pro Trade   : " + (InpLotMode == LOT_RISK
             ? DoubleToString(InpRiskPercent, 2) + " %"
             : DoubleToString(InpFixedLots, 2) + " Lots") + "\n";
      txt += "Balance / Equity   : " + DoubleToString(AccountBalance(), 2) + " / " +
             DoubleToString(AccountEquity(), 2) + " " + AccountCurrency() + "\n";
      txt += "Status             : " + (g_rejectReason == "" ? "bereit" : g_rejectReason) + "\n";
     }

   //--- Panel 2: Timeframe-Matrix ----------------------------------
   if(InpShowTfMatrix)
     {
      txt += "\n----- TIMEFRAME-MATRIX -----------------------\n";
      txt += "  TF      Struktur EMA8  Gesamt\n";
      txt += TfMatrixRow(SLOT_SIGNAL, "Signal");
      txt += TfMatrixRow(SLOT_ALIGN1, "Align 1");
      txt += TfMatrixRow(SLOT_ALIGN2, "Align 2");
      txt += TfMatrixRow(SLOT_ALIGN3, "Align 3");
      txt += TfMatrixRow(SLOT_ALIGN4, "Align 4");
      txt += TfMatrixRow(SLOT_TREND1, "Trend 1");
      txt += TfMatrixRow(SLOT_TREND2, "Trend 2");
      txt += "  (* = synthetischer Timeframe)\n";
      txt += "  Aligned: " + IntegerToString(MathMax(g_alignUp, g_alignDown)) +
             " / min. " + IntegerToString(InpMinAlignedTfs) + "   ->   ";
      if(g_allowedDir > 0)      txt += "LONG erlaubt\n";
      else if(g_allowedDir < 0) txt += "SHORT erlaubt\n";
      else                      txt += "kein Trade\n";
      txt += "  Struktur Signal-TF: " + StructText(g_structDir) + "\n";
      txt += "  Letztes Muster    : " + g_lastPattern + "\n";
     }

   //--- Panel 3: Statistik -----------------------------------------
   if(InpShowStats)
     {
      double wr = (g_stTotal > 0) ? (double)g_stWins / g_stTotal * 100.0 : 0.0;
      double pf = (g_stGrossLoss > 0.0) ? g_stGrossWin / g_stGrossLoss : 0.0;

      txt += "\n----- STATISTIK (Magic " + IntegerToString(InpMagic) + ") -----\n";
      txt += "  Trades gesamt : " + IntegerToString(g_stTotal) +
             "   heute: " + IntegerToString(g_stToday) + "\n";
      txt += "  Gewinner/Verl.: " + IntegerToString(g_stWins) + " / " +
             IntegerToString(g_stLosses) + "\n";
      txt += "  Winrate       : " + DoubleToString(wr, 1) + " %\n";
      txt += "  Profit Factor : " + (pf > 0.0 ? DoubleToString(pf, 2) : "-") + "\n";
      txt += "  P/L heute     : " + DoubleToString(g_stTodayPl, 2) + "\n";
      txt += "  P/L gesamt    : " + DoubleToString(g_stPl, 2) + "\n";
      txt += "  Bester/Schl.  : " + DoubleToString(g_stBest, 2) + " / " +
             DoubleToString(g_stWorst, 2) + "\n";
      txt += "  Floating P/L  : " + DoubleToString(g_stFloating, 2) + "\n";
      txt += "  Max. Drawdown : " + DoubleToString(g_stMaxDd, 2) + "\n";
     }

   Comment(txt);
  }

string EntryModeText()
  {
   switch(InpEntryMode)
     {
      case ENTRY_REJECTION:   return("A) EMA8-Rejection");
      case ENTRY_CROSS:       return("B) EMA8 Close-Cross");
      case ENTRY_PATTERN:     return("C) Kerzenmuster");
      case ENTRY_REJ_AND_PAT: return("D) Rejection UND Muster");
      case ENTRY_REJ_OR_PAT:  return("E) Rejection ODER Muster");
      case ENTRY_ALL:         return("F) Rejection/Cross/Muster");
     }
   return("-");
  }

string ColorModeText()
  {
   switch(InpColorMode)
     {
      case COLOR_ANY:     return("egal");
      case COLOR_MATCH:   return("passend zur Richtung");
      case COLOR_INVERSE: return("invertiert");
     }
   return("-");
  }

//+------------------------------------------------------------------+
//| ====================== CHART-OBJEKTE ========================== |
//+------------------------------------------------------------------+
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

void DeleteAllObjects()
  {
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, ARROW_PREFIX) == 0)
         ObjectDelete(0, n);
     }
  }
//+------------------------------------------------------------------+
