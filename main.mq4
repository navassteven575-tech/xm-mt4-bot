#property strict

// ===== CONFIGURACIÓN =====
input double LotSize = 0.01;
input int StopLossPips = 30;
input int TakeProfitPips = 60;
input int FastEMA = 9;
input int SlowEMA = 21;
input int MagicNumber = 123456;

// ===== VARIABLES =====
datetime LastBarTime = 0;

// Convierte pips a puntos correctamente
double PipValue()
{
   if(Digits == 3 || Digits == 5)
      return Point * 10;
   else
      return Point;
}

// Comprueba si ya existe una operación del bot
bool HasOpenTrade()
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
      {
         if(OrderSymbol() == Symbol() &&
            OrderMagicNumber() == MagicNumber)
         {
            return true;
         }
      }
   }

   return false;
}

// ===== FUNCIÓN PRINCIPAL =====
void OnTick()
{
   // Ejecutar solamente una vez por vela
   if(Time[0] == LastBarTime)
      return;

   LastBarTime = Time[0];

   // No abrir otra operación si ya existe una
   if(HasOpenTrade())
      return;

   // EMA actual y anterior
   double FastCurrent = iMA(NULL, 0, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double SlowCurrent = iMA(NULL, 0, SlowEMA, 0, MODE_EMA, PRICE_CLOSE, 1);

   double FastPrevious = iMA(NULL, 0, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 2);
   double SlowPrevious = iMA(NULL, 0, SlowEMA, 0, MODE_EMA, PRICE_CLOSE, 2);

   double pip = PipValue();

   // ===== SEÑAL DE COMPRA =====
   if(FastPrevious <= SlowPrevious && FastCurrent > SlowCurrent)
   {
      double AskPrice = Ask;

      double SL = AskPrice - StopLossPips * pip;
      double TP = AskPrice + TakeProfitPips * pip;

      int ticket = OrderSend(
         Symbol(),
         OP_BUY,
         LotSize,
         AskPrice,
         10,
         NormalizeDouble(SL, Digits),
         NormalizeDouble(TP, Digits),
         "XM EMA BUY",
         MagicNumber,
         0,
         clrGreen
      );

      if(ticket < 0)
         Print("Error BUY: ", GetLastError());
   }

   // ===== SEÑAL DE VENTA =====
   if(FastPrevious >= SlowPrevious && FastCurrent < SlowCurrent)
   {
      double BidPrice = Bid;

      double SL = BidPrice + StopLossPips * pip;
      double TP = BidPrice - TakeProfitPips * pip;

      int ticket = OrderSend(
         Symbol(),
         OP_SELL,
         LotSize,
         BidPrice,
         10,
         NormalizeDouble(SL, Digits),
         NormalizeDouble(TP, Digits),
         "XM EMA SELL",
         MagicNumber,
         0,
         clrRed
      );

      if(ticket < 0)
         Print("Error SELL: ", GetLastError());
   }
}
