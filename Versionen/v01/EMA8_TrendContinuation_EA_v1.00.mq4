//+------------------------------------------------------------------+
//|                               EMA8_TrendContinuation_EA_v1.00.mq4 |
//|                     8 EMA Trend Continuation Expert Advisor (MT4) |
//|                                                                  |
//|  Strategie:                                                      |
//|   Trendrichtung wird ueber die Steigung der 8er EMA (optional     |
//|   zusaetzlich ueber eine langsame EMA und/oder einen hoeheren     |
//|   Timeframe) bestimmt. Der Einstieg erfolgt wahlweise ueber       |
//|                                                                  |
//|   A) PULLBACK + BESTAETIGUNG                                      |
//|      Kerze laeuft in die EMA8 zurueck (Docht beruehrt die EMA),   |
//|      schliesst aber weiterhin auf der Trendseite. Eine der        |
//|      folgenden Kerzen (innerhalb von X Kerzen) schliesst ueber    |
//|      dem Hoch bzw. unter dem Tief dieser Signalkerze -> Entry.    |
//|                                                                  |
//|   B) EMA8 CLOSE-CROSS                                             |
//|      Vorherige Kerze schliesst auf der Gegenseite der EMA8,       |
//|      aktuelle Kerze schliesst auf der Trendseite -> Entry.        |
//|                                                                  |
//|   Beide Varianten koennen einzeln oder gemeinsam aktiv sein.      |
//+------------------------------------------------------------------+
#property copyright "8 EMA Trend Continuation EA"
#property version   "1.00"
#property strict

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_ENTRY_MODE
  {
   ENTRY_PULLBACK    = 0, // A) Pullback + Close-Bestaetigung
   ENTRY_CLOSE_CROSS = 1, // B) EMA8 Close-Cross
   ENTRY_BOTH        = 2  // A oder B (beide aktiv)
  };

enum ENUM_SL_MODE
  {
   SLM_SWING = 0, // Swing High/Low + Puffer
   SLM_ATR   = 1, // ATR x Faktor
   SLM_FIXED = 2, // Feste Pips
   SLM_EMA   = 3  // EMA8 +/- Puffer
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
input string           s01               = "===== Allgemein =====";         // .
input int              InpMagic          = 8080801;                         // Magic Number
input string           InpComment        = "8EMA_TC";                       // Order-Kommentar
input ENUM_TIMEFRAMES  InpTimeframe      = PERIOD_CURRENT;                  // Arbeits-Timeframe
input int              InpSlippage       = 30;                              // Slippage (Points)
input double           InpMaxSpreadPips  = 2.5;                             // Max. Spread in Pips (0 = aus)
input bool             InpNewBarOnly     = true;                            // Signale nur bei neuer Kerze pruefen

input string           s02               = "===== EMA / Trendfilter =====";  // .
input int              InpEmaPeriod      = 8;                               // EMA Periode (Signal-EMA)
input ENUM_APPLIED_PRICE InpEmaPrice     = PRICE_CLOSE;                     // EMA Preisbasis
input int              InpSlopeBars      = 3;                               // Kerzen fuer EMA-Steigungsmessung
input double           InpMinSlopePips   = 0.3;                             // Min. EMA-Steigung in Pips (0 = aus)
input bool             InpUseSlowEma     = true;                            // Langsame EMA als Trendfilter
input int              InpSlowEmaPeriod  = 50;                              // Periode der langsamen EMA
input bool             InpUseHtfFilter   = false;                           // Hoeheren Timeframe als Filter nutzen
input ENUM_TIMEFRAMES  InpHtfTimeframe   = PERIOD_H1;                       // Hoeherer Timeframe
input int              InpHtfEmaPeriod   = 8;                               // EMA Periode im hoeheren Timeframe

input string           s03               = "===== Entry =====";             // .
input ENUM_ENTRY_MODE  InpEntryMode      = ENTRY_BOTH;                      // Einstiegslogik
input bool             InpAllowBuy       = true;                            // Long-Trades erlauben
input bool             InpAllowSell      = true;                            // Short-Trades erlauben
input int              InpMaxWaitBars    = 3;                               // (A) Max. Kerzen zw. Touch und Bestaetigung
input double           InpTouchTolPips   = 0.0;                             // (A) Toleranz beim EMA-Touch in Pips
input bool             InpRequireBody    = true;                            // (A) Bestaetigungskerze muss in Trendrichtung schliessen
input double           InpMinBodyPips    = 0.0;                             // (A) Min. Koerpergroesse der Bestaetigungskerze
input bool             InpCloseOnOpp     = false;                           // Gegensignal schliesst offene Position

input string           s04               = "===== Money Management =====";   // .
input ENUM_LOT_MODE    InpLotMode        = LOT_RISK;                        // Positionsgroesse
input double           InpFixedLots      = 0.10;                            // Feste Lotgroesse
input double           InpRiskPercent    = 1.0;                             // Risiko in % pro Trade
input int              InpMaxTrades      = 1;                               // Max. gleichzeitig offene Trades (dieser EA)
input bool             InpOneTradePerDir = true;                            // Max. 1 Trade je Richtung
input double           InpMaxDailyLossPct= 0.0;                             // Max. Tagesverlust in % (0 = aus)

input string           s05               = "===== Stop Loss =====";         // .
input ENUM_SL_MODE     InpSlMode         = SLM_SWING;                       // SL-Berechnung
input int              InpSwingLookback  = 10;                              // Kerzen fuer Swing High/Low
input double           InpSlBufferPips   = 1.5;                             // SL-Puffer in Pips
input double           InpAtrSlMult      = 1.5;                             // ATR-Faktor fuer SL
input double           InpSlFixedPips    = 20.0;                            // Fester SL in Pips
input int              InpAtrPeriod      = 14;                              // ATR Periode

input string           s06               = "===== Take Profit =====";       // .
input ENUM_TP_MODE     InpTpMode         = TPM_RR;                          // TP-Berechnung
input double           InpRiskReward     = 2.0;                             // Risk-Reward-Verhaeltnis
input double           InpAtrTpMult      = 3.0;                             // ATR-Faktor fuer TP
input double           InpTpFixedPips    = 40.0;                            // Fester TP in Pips

input string           s07               = "===== Trade Management =====";   // .
input bool             InpUseBreakEven   = true;                            // Break-Even aktiv
input double           InpBeTriggerR     = 1.0;                             // BE ab X R Gewinn
input double           InpBeOffsetPips   = 0.5;                             // BE-Offset in Pips
input bool             InpUsePartial     = false;                           // Teilverkauf aktiv
input double           InpPartialAtR     = 1.0;                             // Teilverkauf ab X R
input double           InpPartialPercent = 50.0;                            // Teilverkauf in % der Position
input ENUM_TRAIL_MODE  InpTrailMode      = TRL_NONE;                        // Trailing-Stop Modus
input double           InpTrailStartR    = 1.0;                             // Trailing startet ab X R
input double           InpTrailPips      = 15.0;                            // Trailing-Abstand in Pips
input double           InpAtrTrailMult   = 2.0;                             // ATR-Faktor fuer Trailing
input double           InpTrailStepPips  = 1.0;                             // Min. Schrittweite fuer SL-Anpassung

input string           s08               = "===== Zeitfilter =====";        // .
input bool             InpUseTimeFilter  = false;                           // Handelszeiten-Filter aktiv
input int              InpStartHour      = 7;                               // Startstunde (Serverzeit)
input int              InpEndHour        = 20;                              // Endstunde (Serverzeit)
input bool             InpTradeMon       = true;                            // Montag
input bool             InpTradeTue       = true;                            // Dienstag
input bool             InpTradeWed       = true;                            // Mittwoch
input bool             InpTradeThu       = true;                            // Donnerstag
input bool             InpTradeFri       = true;                            // Freitag
input bool             InpTradeSun       = false;                           // Sonntag

input string           s09               = "===== Anzeige =====";           // .
input bool             InpShowPanel      = true;                            // Info-Panel im Chart anzeigen

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
ENUM_TIMEFRAMES g_tf             = PERIOD_CURRENT;
double          g_pip            = 0.0001;
int             g_digits         = 5;
datetime        g_lastBarTime    = 0;
datetime        g_lastTradeBar   = 0;
int             g_dayOfYear      = -1;
double          g_dayStartEquity = 0.0;
bool            g_dayBlocked     = false;
string          g_lastError      = "";

//+------------------------------------------------------------------+
//| Kurz-Helfer fuer Kursdaten auf dem Arbeits-Timeframe             |
//+------------------------------------------------------------------+
double   C(const int i) { return(iClose(_Symbol, g_tf, i)); }
double   O(const int i) { return(iOpen (_Symbol, g_tf, i)); }
double   H(const int i) { return(iHigh (_Symbol, g_tf, i)); }
double   L(const int i) { return(iLow  (_Symbol, g_tf, i)); }
datetime T(const int i) { return(iTime (_Symbol, g_tf, i)); }

double EMA(const int shift)
  {
   return(iMA(_Symbol, g_tf, InpEmaPeriod, 0, MODE_EMA, InpEmaPrice, shift));
  }

double SlowEMA(const int shift)
  {
   return(iMA(_Symbol, g_tf, InpSlowEmaPeriod, 0, MODE_EMA, InpEmaPrice, shift));
  }

double ATRv(const int shift)
  {
   return(iATR(_Symbol, g_tf, InpAtrPeriod, shift));
  }

//+------------------------------------------------------------------+
//| OnInit                                                           |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_tf = (InpTimeframe == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)Period() : InpTimeframe;

   g_digits = (int)MarketInfo(_Symbol, MODE_DIGITS);
   g_pip    = Point;
   if(g_digits == 3 || g_digits == 5)
      g_pip = Point * 10.0;

   if(InpEmaPeriod < 1)
     {
      Print("FEHLER: EMA Periode muss >= 1 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpUseSlowEma && InpSlowEmaPeriod <= InpEmaPeriod)
     {
      Print("FEHLER: Langsame EMA muss groesser als die Signal-EMA sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpSlopeBars < 1)
     {
      Print("FEHLER: Kerzen fuer EMA-Steigung muss >= 1 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpMaxWaitBars < 1)
     {
      Print("FEHLER: Max. Wartekerzen muss >= 1 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpLotMode == LOT_RISK && InpRiskPercent <= 0.0)
     {
      Print("FEHLER: Risiko in % muss > 0 sein.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpUsePartial && (InpPartialPercent <= 0.0 || InpPartialPercent >= 100.0))
     {
      Print("FEHLER: Teilverkauf-Prozent muss zwischen 0 und 100 liegen.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_lastBarTime = T(0);
   ResetDailyStats();

   Print("8 EMA Trend Continuation EA gestartet | Symbol=", _Symbol,
         " TF=", TfToString(g_tf), " Pip=", DoubleToString(g_pip, g_digits),
         " Modus=", EntryModeToString(InpEntryMode));

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| OnDeinit                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Comment("");
  }

//+------------------------------------------------------------------+
//| OnTick                                                           |
//+------------------------------------------------------------------+
void OnTick()
  {
   CheckNewDay();
   ManageOpenTrades();

   if(InpShowPanel)
      ShowPanel();

   bool newBar = IsNewBar();
   if(InpNewBarOnly && !newBar)
      return;

   if(!EnoughHistory())
      return;

   int sig = GetSignal();

   if(sig != 0 && InpCloseOnOpp)
      CloseOppositeTrades(sig);

   if(sig == 0)
      return;

   if(!TradingAllowed(sig))
      return;

   if(T(0) == g_lastTradeBar)   // pro Kerze nur ein Einstieg
      return;

   if(OpenTrade(sig))
      g_lastTradeBar = T(0);
  }

//+------------------------------------------------------------------+
//| Neue Kerze?                                                      |
//+------------------------------------------------------------------+
bool IsNewBar()
  {
   datetime t = T(0);
   if(t == 0)
      return(false);
   if(t != g_lastBarTime)
     {
      g_lastBarTime = t;
      return(true);
     }
   return(false);
  }

//+------------------------------------------------------------------+
//| Genug Historie vorhanden?                                        |
//+------------------------------------------------------------------+
bool EnoughHistory()
  {
   int need = InpEmaPeriod + InpSlopeBars + InpMaxWaitBars + InpSwingLookback + InpAtrPeriod + 10;
   if(InpUseSlowEma)
      need += InpSlowEmaPeriod;
   return(iBars(_Symbol, g_tf) > need);
  }

//+------------------------------------------------------------------+
//| Trendrichtung: +1 Long, -1 Short, 0 kein Trend                   |
//+------------------------------------------------------------------+
int TrendDirection()
  {
   double emaNow  = EMA(1);
   double emaBack = EMA(1 + InpSlopeBars);
   if(emaNow == 0.0 || emaBack == 0.0)
      return(0);

   double slopePips = (emaNow - emaBack) / g_pip;

   int dir = 0;
   if(InpMinSlopePips <= 0.0)
     {
      if(emaNow > emaBack) dir =  1;
      if(emaNow < emaBack) dir = -1;
     }
   else
     {
      if(slopePips >=  InpMinSlopePips) dir =  1;
      if(slopePips <= -InpMinSlopePips) dir = -1;
     }
   if(dir == 0)
      return(0);

   if(InpUseSlowEma)
     {
      double slow = SlowEMA(1);
      if(slow == 0.0)
         return(0);
      if(dir > 0 && !(emaNow > slow && C(1) > slow)) return(0);
      if(dir < 0 && !(emaNow < slow && C(1) < slow)) return(0);
     }

   if(InpUseHtfFilter)
     {
      ENUM_TIMEFRAMES htf = (InpHtfTimeframe == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)Period() : InpHtfTimeframe;
      double htfEma   = iMA(_Symbol, htf, InpHtfEmaPeriod, 0, MODE_EMA, InpEmaPrice, 1);
      double htfEma2  = iMA(_Symbol, htf, InpHtfEmaPeriod, 0, MODE_EMA, InpEmaPrice, 2);
      double htfClose = iClose(_Symbol, htf, 1);
      if(htfEma == 0.0)
         return(0);
      if(dir > 0 && !(htfClose > htfEma && htfEma >= htfEma2)) return(0);
      if(dir < 0 && !(htfClose < htfEma && htfEma <= htfEma2)) return(0);
     }

   return(dir);
  }

//+------------------------------------------------------------------+
//| Variante A: Pullback an die EMA8 + Bestaetigungskerze            |
//+------------------------------------------------------------------+
bool PullbackSignal(const int dir)
  {
   double ema1 = EMA(1);
   if(ema1 == 0.0)
      return(false);

   // Bestaetigungskerze muss auf der Trendseite schliessen
   if(dir > 0 && C(1) <= ema1) return(false);
   if(dir < 0 && C(1) >= ema1) return(false);

   if(InpRequireBody)
     {
      if(dir > 0 && C(1) <= O(1)) return(false);
      if(dir < 0 && C(1) >= O(1)) return(false);
     }

   if(InpMinBodyPips > 0.0)
     {
      double body = MathAbs(C(1) - O(1)) / g_pip;
      if(body < InpMinBodyPips)
         return(false);
     }

   double tol = InpTouchTolPips * g_pip;

   for(int k = 2; k <= InpMaxWaitBars + 1; k++)
     {
      double emak = EMA(k);
      if(emak == 0.0)
         continue;

      bool touched = false;
      if(dir > 0) touched = (L(k) <= emak + tol && C(k) > emak);
      else        touched = (H(k) >= emak - tol && C(k) < emak);

      if(!touched)
         continue;

      // Zwischen Signalkerze und Bestaetigungskerze darf der Trend nicht brechen
      bool ok = true;
      for(int j = k - 1; j >= 2; j--)
        {
         double emaj = EMA(j);
         if(dir > 0 && C(j) < emaj) { ok = false; break; }
         if(dir < 0 && C(j) > emaj) { ok = false; break; }
        }
      if(!ok)
         continue;

      // Ausbruch ueber Hoch / unter Tief der Signalkerze
      if(dir > 0 && C(1) > H(k)) return(true);
      if(dir < 0 && C(1) < L(k)) return(true);
     }

   return(false);
  }

//+------------------------------------------------------------------+
//| Variante B: EMA8 Close-Cross                                     |
//+------------------------------------------------------------------+
bool CrossSignal(const int dir)
  {
   double ema1 = EMA(1);
   double ema2 = EMA(2);
   if(ema1 == 0.0 || ema2 == 0.0)
      return(false);

   if(dir > 0)
      return(C(2) < ema2 && C(1) > ema1);

   return(C(2) > ema2 && C(1) < ema1);
  }

//+------------------------------------------------------------------+
//| Gesamtsignal: +1 Buy, -1 Sell, 0 keins                           |
//+------------------------------------------------------------------+
int GetSignal()
  {
   int dir = TrendDirection();
   if(dir == 0)
      return(0);

   if(dir > 0 && !InpAllowBuy)  return(0);
   if(dir < 0 && !InpAllowSell) return(0);

   bool hit = false;

   if(InpEntryMode == ENTRY_PULLBACK || InpEntryMode == ENTRY_BOTH)
      if(PullbackSignal(dir))
         hit = true;

   if(!hit && (InpEntryMode == ENTRY_CLOSE_CROSS || InpEntryMode == ENTRY_BOTH))
      if(CrossSignal(dir))
         hit = true;

   return(hit ? dir : 0);
  }

//+------------------------------------------------------------------+
//| Handel erlaubt?                                                  |
//+------------------------------------------------------------------+
bool TradingAllowed(const int dir)
  {
   if(!IsTradeAllowed())
     {
      g_lastError = "Handel vom Terminal nicht erlaubt";
      return(false);
     }
   if(IsTradeContextBusy())
     {
      g_lastError = "Trade-Kontext belegt";
      return(false);
     }
   if(g_dayBlocked)
     {
      g_lastError = "Tagesverlustlimit erreicht";
      return(false);
     }
   if(!TimeFilterOk())
     {
      g_lastError = "Ausserhalb der Handelszeit";
      return(false);
     }
   if(InpMaxSpreadPips > 0.0)
     {
      double spread = (Ask - Bid) / g_pip;
      if(spread > InpMaxSpreadPips)
        {
         g_lastError = "Spread zu hoch (" + DoubleToString(spread, 1) + " Pips)";
         return(false);
        }
     }
   if(CountTrades(0) >= InpMaxTrades)
     {
      g_lastError = "Max. Trades erreicht";
      return(false);
     }
   if(InpOneTradePerDir && CountTrades(dir) > 0)
     {
      g_lastError = "Richtung bereits im Markt";
      return(false);
     }

   g_lastError = "";
   return(true);
  }

//+------------------------------------------------------------------+
//| Zeitfilter                                                       |
//+------------------------------------------------------------------+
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

   if(!InpUseTimeFilter)
      return(true);

   int h = TimeHour(now);
   if(InpStartHour == InpEndHour)
      return(true);
   if(InpStartHour < InpEndHour)
      return(h >= InpStartHour && h < InpEndHour);

   return(h >= InpStartHour || h < InpEndHour);   // Session ueber Mitternacht
  }

//+------------------------------------------------------------------+
//| Offene Trades zaehlen (dir: 0=alle, 1=Buy, -1=Sell)              |
//+------------------------------------------------------------------+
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

//+------------------------------------------------------------------+
//| Gegenpositionen schliessen                                       |
//+------------------------------------------------------------------+
void CloseOppositeTrades(const int dir)
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderMagicNumber() != InpMagic)              continue;
      if(OrderSymbol() != _Symbol)                    continue;

      if(dir > 0 && OrderType() == OP_SELL)
         ClosePosition(OrderTicket(), OrderLots());
      if(dir < 0 && OrderType() == OP_BUY)
         ClosePosition(OrderTicket(), OrderLots());
     }
  }

//+------------------------------------------------------------------+
//| Stop-Loss berechnen                                              |
//+------------------------------------------------------------------+
double ComputeStopLoss(const int dir, const double entry)
  {
   double sl  = 0.0;
   double buf = InpSlBufferPips * g_pip;

   switch(InpSlMode)
     {
      case SLM_SWING:
        {
         int lb = MathMax(2, InpSwingLookback);
         if(dir > 0)
           {
            int idxL = iLowest(_Symbol, g_tf, MODE_LOW, lb, 1);
            sl = L(idxL) - buf;
           }
         else
           {
            int idxH = iHighest(_Symbol, g_tf, MODE_HIGH, lb, 1);
            sl = H(idxH) + buf;
           }
         break;
        }
      case SLM_ATR:
        {
         double atr = ATRv(1);
         if(atr <= 0.0) atr = InpSlFixedPips * g_pip;
         sl = (dir > 0) ? entry - atr * InpAtrSlMult - buf
                        : entry + atr * InpAtrSlMult + buf;
         break;
        }
      case SLM_FIXED:
        {
         sl = (dir > 0) ? entry - InpSlFixedPips * g_pip
                        : entry + InpSlFixedPips * g_pip;
         break;
        }
      case SLM_EMA:
        {
         double e = EMA(1);
         sl = (dir > 0) ? e - buf : e + buf;
         break;
        }
     }

   return(EnforceStopDistance(dir, entry, sl));
  }

//+------------------------------------------------------------------+
//| Mindestabstand des Brokers einhalten                             |
//+------------------------------------------------------------------+
double EnforceStopDistance(const int dir, const double entry, const double sl)
  {
   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   double spread  = Ask - Bid;
   if(minDist < spread) minDist = spread;
   if(minDist <= 0.0)   minDist = 2 * Point;

   double res = sl;
   if(dir > 0)
     {
      if(entry - res < minDist)
         res = entry - minDist;
     }
   else
     {
      if(res - entry < minDist)
         res = entry + minDist;
     }
   return(NormalizeDouble(res, g_digits));
  }

//+------------------------------------------------------------------+
//| Take-Profit berechnen                                            |
//+------------------------------------------------------------------+
double ComputeTakeProfit(const int dir, const double entry, const double sl)
  {
   if(InpTpMode == TPM_NONE)
      return(0.0);

   double risk = MathAbs(entry - sl);
   double tp   = 0.0;

   switch(InpTpMode)
     {
      case TPM_RR:
         tp = (dir > 0) ? entry + risk * InpRiskReward
                        : entry - risk * InpRiskReward;
         break;
      case TPM_ATR:
        {
         double atr = ATRv(1);
         if(atr <= 0.0) atr = InpTpFixedPips * g_pip;
         tp = (dir > 0) ? entry + atr * InpAtrTpMult
                        : entry - atr * InpAtrTpMult;
         break;
        }
      case TPM_FIXED:
         tp = (dir > 0) ? entry + InpTpFixedPips * g_pip
                        : entry - InpTpFixedPips * g_pip;
         break;
     }

   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   if(minDist <= 0.0) minDist = 2 * Point;

   if(dir > 0 && tp - entry < minDist) tp = entry + minDist;
   if(dir < 0 && entry - tp < minDist) tp = entry - minDist;

   return(NormalizeDouble(tp, g_digits));
  }

//+------------------------------------------------------------------+
//| Lotgroesse berechnen                                             |
//+------------------------------------------------------------------+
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
           {
            double riskMoney = AccountBalance() * InpRiskPercent / 100.0;
            lots = riskMoney / lossPerLot;
           }
        }
      else
        {
         Print("WARNUNG: TickValue/TickSize nicht verfuegbar - nutze feste Lotgroesse.");
         lots = InpFixedLots;
        }
     }

   return(NormalizeLots(lots, dir));
  }

//+------------------------------------------------------------------+
//| Lot normalisieren + Margin pruefen                               |
//+------------------------------------------------------------------+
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

   if(lots < minLot)
      return(0.0);

   return(lots);
  }

//+------------------------------------------------------------------+
//| Trade oeffnen                                                    |
//+------------------------------------------------------------------+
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
   color clr = (dir > 0) ? clrDodgerBlue : clrOrangeRed;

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
         PrintFormat("TRADE OPEN #%d %s %.2f Lots @ %s | SL %s (%.1f Pips) | TP %s",
                     ticket, (dir > 0 ? "BUY" : "SELL"), lots,
                     DoubleToString(entry, g_digits),
                     DoubleToString(sl, g_digits), slPips,
                     (tp > 0.0 ? DoubleToString(tp, g_digits) : "-"));
         return(true);
        }

      int err = GetLastError();
      PrintFormat("OrderSend Fehler %d (Versuch %d/3)", err, attempt + 1);

      if(err == 130 || err == 131 || err == 133 || err == 134)
         break;

      Sleep(300);
     }

   return(false);
  }

//+------------------------------------------------------------------+
//| Offene Positionen verwalten                                      |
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

      //--- Teilverkauf -------------------------------------------------
      if(InpUsePartial && riskDist > 0.0 && rMultiple >= InpPartialAtR && !IsPartiallyClosed())
        {
         double minLot = MarketInfo(_Symbol, MODE_MINLOT);
         double part   = NormalizeLots(lotsOpen * InpPartialPercent / 100.0, dir);
         double rest   = lotsOpen - part;
         if(part > 0.0 && part < lotsOpen && rest >= minLot)
           {
            if(ClosePosition(ticket, part))
               continue;   // Ticket aendert sich -> Rest im naechsten Tick behandeln
           }
        }

      //--- Break Even --------------------------------------------------
      if(InpUseBreakEven && riskDist > 0.0 && rMultiple >= InpBeTriggerR)
        {
         double be = (dir > 0) ? entry + InpBeOffsetPips * g_pip
                               : entry - InpBeOffsetPips * g_pip;
         if(dir > 0 && newSl < be - Point / 2.0)                    newSl = be;
         if(dir < 0 && (newSl > be + Point / 2.0 || newSl == 0.0))  newSl = be;
        }

      //--- Trailing ----------------------------------------------------
      if(InpTrailMode != TRL_NONE && (riskDist <= 0.0 || rMultiple >= InpTrailStartR))
        {
         double trailSl = ComputeTrailStop(dir, price);
         if(trailSl > 0.0)
           {
            if(dir > 0 && trailSl > newSl)                     newSl = trailSl;
            if(dir < 0 && (trailSl < newSl || newSl == 0.0))   newSl = trailSl;
           }
        }

      //--- SL anpassen -------------------------------------------------
      if(newSl > 0.0 && MathAbs(newSl - sl) >= InpTrailStepPips * g_pip)
        {
         double clamped = ClampStopToMarket(dir, newSl);
         if(clamped > 0.0)
            ModifyPosition(ticket, clamped, tp);
        }
     }
  }

//+------------------------------------------------------------------+
//| Trailing-Stop Level berechnen                                    |
//+------------------------------------------------------------------+
double ComputeTrailStop(const int dir, const double price)
  {
   double sl = 0.0;

   switch(InpTrailMode)
     {
      case TRL_FIXED:
         sl = (dir > 0) ? price - InpTrailPips * g_pip
                        : price + InpTrailPips * g_pip;
         break;
      case TRL_ATR:
        {
         double atr = ATRv(1);
         if(atr <= 0.0) return(0.0);
         sl = (dir > 0) ? price - atr * InpAtrTrailMult
                        : price + atr * InpAtrTrailMult;
         break;
        }
      case TRL_EMA:
        {
         double e = EMA(1);
         if(e <= 0.0) return(0.0);
         sl = (dir > 0) ? e - InpSlBufferPips * g_pip
                        : e + InpSlBufferPips * g_pip;
         break;
        }
      default:
         return(0.0);
     }

   return(NormalizeDouble(sl, g_digits));
  }

//+------------------------------------------------------------------+
//| SL auf zulaessigen Abstand zum Markt pruefen                     |
//+------------------------------------------------------------------+
double ClampStopToMarket(const int dir, const double sl)
  {
   double minDist = MarketInfo(_Symbol, MODE_STOPLEVEL) * Point;
   if(minDist <= 0.0) minDist = 2 * Point;

   RefreshRates();
   if(dir > 0)
     {
      if(Bid - sl < minDist)
         return(0.0);   // zu nah am Markt -> nicht anpassen
     }
   else
     {
      if(sl - Ask < minDist)
         return(0.0);
     }
   return(NormalizeDouble(sl, g_digits));
  }

//+------------------------------------------------------------------+
//| Wurde die aktuell selektierte Order bereits teilgeschlossen?     |
//+------------------------------------------------------------------+
bool IsPartiallyClosed()
  {
   // MT4 haengt beim Teilschluss "from #<ticket>" an den Kommentar an
   return(StringFind(OrderComment(), "from #") >= 0);
  }

//+------------------------------------------------------------------+
//| Position (teil-)schliessen                                       |
//+------------------------------------------------------------------+
bool ClosePosition(const int ticket, const double lots)
  {
   for(int attempt = 0; attempt < 3; attempt++)
     {
      if(!OrderSelect(ticket, SELECT_BY_TICKET, MODE_TRADES))
         return(false);

      RefreshRates();
      double price = (OrderType() == OP_BUY) ? Bid : Ask;

      if(OrderClose(ticket, lots, NormalizeDouble(price, g_digits), InpSlippage, clrWhite))
        {
         PrintFormat("CLOSE #%d %.2f Lots @ %s", ticket, lots, DoubleToString(price, g_digits));
         return(true);
        }

      int err = GetLastError();
      PrintFormat("OrderClose Fehler %d (Versuch %d/3)", err, attempt + 1);
      Sleep(300);
     }
   return(false);
  }

//+------------------------------------------------------------------+
//| SL/TP anpassen                                                   |
//+------------------------------------------------------------------+
bool ModifyPosition(const int ticket, const double sl, const double tp)
  {
   if(!OrderSelect(ticket, SELECT_BY_TICKET, MODE_TRADES))
      return(false);

   if(MathAbs(OrderStopLoss() - sl) < Point / 2.0 &&
      MathAbs(OrderTakeProfit() - tp) < Point / 2.0)
      return(false);

   for(int attempt = 0; attempt < 3; attempt++)
     {
      if(OrderModify(ticket, OrderOpenPrice(),
                     NormalizeDouble(sl, g_digits),
                     NormalizeDouble(tp, g_digits), 0, clrGold))
        {
         PrintFormat("MODIFY #%d SL=%s TP=%s", ticket,
                     DoubleToString(sl, g_digits),
                     (tp > 0.0 ? DoubleToString(tp, g_digits) : "-"));
         return(true);
        }

      int err = GetLastError();
      if(err == 1)   // keine Aenderung noetig
         return(false);
      PrintFormat("OrderModify Fehler %d (Versuch %d/3)", err, attempt + 1);
      Sleep(300);
     }
   return(false);
  }

//+------------------------------------------------------------------+
//| Tagesstatistik / Verlustlimit                                    |
//+------------------------------------------------------------------+
void ResetDailyStats()
  {
   g_dayOfYear      = TimeDayOfYear(TimeCurrent());
   g_dayStartEquity = AccountEquity();
   g_dayBlocked     = false;
  }

void CheckNewDay()
  {
   int doy = TimeDayOfYear(TimeCurrent());
   if(doy != g_dayOfYear)
      ResetDailyStats();

   if(InpMaxDailyLossPct <= 0.0 || g_dayStartEquity <= 0.0)
      return;

   double lossPct = (g_dayStartEquity - AccountEquity()) / g_dayStartEquity * 100.0;
   if(lossPct >= InpMaxDailyLossPct && !g_dayBlocked)
     {
      g_dayBlocked = true;
      PrintFormat("TAGESVERLUSTLIMIT erreicht (%.2f%%) - heute keine neuen Trades.", lossPct);
     }
  }

//+------------------------------------------------------------------+
//| Info-Panel                                                       |
//+------------------------------------------------------------------+
void ShowPanel()
  {
   int dir = 0;
   if(EnoughHistory())
      dir = TrendDirection();

   string trend  = (dir > 0) ? "AUFWAERTS" : (dir < 0 ? "ABWAERTS" : "neutral / kein Setup");
   double spread = (Ask - Bid) / g_pip;

   string txt =
      "===== 8 EMA Trend Continuation EA =====\n" +
      "Symbol / TF   : " + _Symbol + " / " + TfToString(g_tf) + "\n" +
      "Entry-Modus   : " + EntryModeToString(InpEntryMode) + "\n" +
      "EMA(" + IntegerToString(InpEmaPeriod) + ")        : " + DoubleToString(EMA(1), g_digits) + "\n" +
      "Trend         : " + trend + "\n" +
      "Spread        : " + DoubleToString(spread, 1) + " Pips\n" +
      "Offene Trades : " + IntegerToString(CountTrades(0)) + " / " + IntegerToString(InpMaxTrades) + "\n" +
      "Risiko        : " + (InpLotMode == LOT_RISK
                            ? DoubleToString(InpRiskPercent, 2) + " %"
                            : DoubleToString(InpFixedLots, 2) + " Lots") + "\n" +
      "Equity        : " + DoubleToString(AccountEquity(), 2) + " " + AccountCurrency() + "\n" +
      "Tages-P/L     : " + DoubleToString(AccountEquity() - g_dayStartEquity, 2) + "\n" +
      "Status        : " + (g_lastError == "" ? "bereit" : g_lastError);

   Comment(txt);
  }

//+------------------------------------------------------------------+
//| Hilfsfunktionen fuer Textausgabe                                 |
//+------------------------------------------------------------------+
string EntryModeToString(const ENUM_ENTRY_MODE m)
  {
   switch(m)
     {
      case ENTRY_PULLBACK:    return("A) Pullback + Bestaetigung");
      case ENTRY_CLOSE_CROSS: return("B) EMA8 Close-Cross");
      case ENTRY_BOTH:        return("A + B (beide aktiv)");
     }
   return("unbekannt");
  }

string TfToString(const ENUM_TIMEFRAMES tf)
  {
   switch(tf)
     {
      case PERIOD_M1:  return("M1");
      case PERIOD_M5:  return("M5");
      case PERIOD_M15: return("M15");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H4:  return("H4");
      case PERIOD_D1:  return("D1");
      case PERIOD_W1:  return("W1");
      case PERIOD_MN1: return("MN1");
     }
   return("TF" + IntegerToString((int)tf));
  }
//+------------------------------------------------------------------+
