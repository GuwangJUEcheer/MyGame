package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class RemitMapWindowEvent extends Event
   {
      
      public static const TO_WALK:String = "toWalk";
      
      public static const TO_USE_MONEY:String = "toUseMoney";
      
      public function RemitMapWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

