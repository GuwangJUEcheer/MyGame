package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class BuffEvent extends Event
   {
      
      public static const OVER:String = "over";
      
      public var skillId:int;
      
      public function BuffEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

