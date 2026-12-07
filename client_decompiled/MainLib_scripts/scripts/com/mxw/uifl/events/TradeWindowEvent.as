package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class TradeWindowEvent extends Event
   {
      
      public static const JIAOYI_TYPE:int = 0;
      
      public static const BAITAN_TYPE:int = 1;
      
      public static const TRADE_INVITE:String = "tradeWindowtradeInvite";
      
      public static const ACCEPT_INVITE:String = "tradeWindowtradeAcceptInvite";
      
      public static const REFUSE_INVITE:String = "tradeWindowtradeRefuseInvite";
      
      public static const ITEM_DRAG:String = "tradeWindowitemDrag";
      
      public static const SEND:String = "tradeWindowsend";
      
      public static const CERTAIN_TRADE:String = "tradeWindowcertaiTrade";
      
      public static const CANCEL_TRADE:String = "tradeWindowcancelTrade";
      
      public static const RESET_DATA:String = "tradeWindowresetData";
      
      public static const COIN_NUMBER:String = "tradeWindowcoinNumber";
      
      public static const YUANBAO_NUMBER:String = "tradeWindowyuanbaoNumber";
      
      public static const LOCK_TRADE:String = "tradeWindowlockTrade";
      
      public static const SHANGJIA_PET:String = "tradeWindowshangjiaPet";
      
      public var msg:String;
      
      public var src:int;
      
      public var dst:int;
      
      public var category:int;
      
      public var count:int;
      
      public var charId:int;
      
      public var coinTrade:int;
      
      public var myType:int;
      
      public var id:Number;
      
      public function TradeWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

