package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class PKEvent extends Event
   {
      
      public static var CHANGE_MODE:String = "changeMode";
      
      public var pkMode:int;
      
      public function PKEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

