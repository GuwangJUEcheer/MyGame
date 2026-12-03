package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class SuccessWindowEvent extends Event
   {
      
      public static const SUCCESS_START:String = "successStart";
      
      public static const SUCCESS_TAKE:String = "successTake";
      
      public var data:Object;
      
      public function SuccessWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

