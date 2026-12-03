package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class PrizeCodeWidnowEvent extends Event
   {
      
      public static const GET_PRIZE_BY_CODE:String = "getPrizeByCode";
      
      public var code:String = "";
      
      public function PrizeCodeWidnowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

