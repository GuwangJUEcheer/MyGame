package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class QuestItemHandWindowEvent extends Event
   {
      
      public static const HAND:String = "questItemHandWindowHand";
      
      public static const CANCEL:String = "questItemHandWindowCancel";
      
      public var value:int;
      
      public function QuestItemHandWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

