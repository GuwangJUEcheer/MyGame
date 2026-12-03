package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CountDownTimeEvent extends Event
   {
      
      public static const ISCOMPLETE:String = "iscomplete";
      
      public var _id:int;
      
      public function CountDownTimeEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

