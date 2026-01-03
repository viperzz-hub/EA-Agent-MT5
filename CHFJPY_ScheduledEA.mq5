#include <Trade/Trade.mqh>

//+------------------------------------------------------------------+
//| Expert: CHFJPY_ScheduledEA                                       |
//| Öffnet um 01:00 eine Kauforder und um 01:30 eine Verkaufsorder   |
//| an den Wochentagen Montag, Dienstag, Donnerstag und Freitag.     |
//+------------------------------------------------------------------+

input string TradeSymbol  = "CHFJPY";     // Symbol
input double LotSize      = 0.10;          // Lot-Größe
input int    Slippage     = 5;             // Slippage (Punkte)
input ulong  MagicNumber  = 2024010101;    // Magic Number
input int    CheckPeriod  = 10;            // Timer-Intervall in Sekunden

// Geplante Handelszeiten (Serverzeit)
input int BuyHour   = 1;
input int BuyMinute = 0;
input int SellHour  = 1;
input int SellMinute= 30;

CTrade trade;

int lastBuyDate  = 0; // YYYYMMDD des letzten Buy-Trades
int lastSellDate = 0; // YYYYMMDD des letzten Sell-Trades

// Vorwärtsdeklaration
bool PlaceOrder(const ENUM_ORDER_TYPE type);

//+------------------------------------------------------------------+
//| Hilfsfunktionen                                                  |
//+------------------------------------------------------------------+
bool IsTradingDay(int day_of_week)
{
   // Montag (1), Dienstag (2), Donnerstag (4), Freitag (5)
   return (day_of_week == 1 || day_of_week == 2 || day_of_week == 4 || day_of_week == 5);
}

int DateKey(const MqlDateTime &dt)
{
   return dt.year * 10000 + dt.mon * 100 + dt.day;
}

bool TimeReached(const MqlDateTime &dt, int target_hour, int target_minute)
{
   if(dt.hour > target_hour)
      return true;
   if(dt.hour == target_hour && dt.min >= target_minute)
      return true;
   return false;
}

bool EnsureSymbolReady(const string symbol)
{
   if(SymbolSelect(symbol, true))
   {
      MqlTick tick;
      if(SymbolInfoTick(symbol, tick))
         return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Event handlers                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   trade.SetExpertMagicNumber((int)MagicNumber);
   EventSetTimer(CheckPeriod);
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   EventKillTimer();
}

void OnTick()
{
   // Keine Logik erforderlich: Timer erledigt alles.
}

void OnTimer()
{
   datetime now_time = TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now_time, dt);

   if(!IsTradingDay(dt.day_of_week))
      return;

   int today = DateKey(dt);

   // Buy um 01:00
   if(lastBuyDate != today && TimeReached(dt, BuyHour, BuyMinute))
   {
      if(PlaceOrder(ORDER_TYPE_BUY))
         lastBuyDate = today;
   }

   // Sell um 01:30
   if(lastSellDate != today && TimeReached(dt, SellHour, SellMinute))
   {
      if(PlaceOrder(ORDER_TYPE_SELL))
         lastSellDate = today;
   }
}

//+------------------------------------------------------------------+
//| Orderplatzierung                                                 |
//+------------------------------------------------------------------+
bool PlaceOrder(const ENUM_ORDER_TYPE type)
{
   string symbol = TradeSymbol;
   if(!EnsureSymbolReady(symbol))
   {
      PrintFormat("[%s] Symbol %s konnte nicht geladen werden", __FUNCTION__, symbol);
      return false;
   }

   MqlTick tick;
   if(!SymbolInfoTick(symbol, tick))
   {
      PrintFormat("[%s] Kein Tick für %s verfügbar", __FUNCTION__, symbol);
      return false;
   }

   double price = (type == ORDER_TYPE_BUY) ? tick.ask : tick.bid;
   double lots  = NormalizeDouble(LotSize, (int)SymbolInfoInteger(symbol, SYMBOL_VOLUME_DIGITS));

   trade.SetDeviationInPoints(Slippage);
   bool result = trade.PositionOpen(symbol, type, lots, price, 0.0, 0.0, "Scheduled order");

   if(!result)
   {
      PrintFormat("Order konnte nicht gesendet werden (%s): %s", EnumToString(type), trade.ResultRetcodeDescription());
   }

   return result;
}

//+------------------------------------------------------------------+
