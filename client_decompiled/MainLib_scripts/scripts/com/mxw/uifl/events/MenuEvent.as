package com.mxw.uifl.events
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class MenuEvent extends Event
   {
      
      public static const UI_SET_WINDOW_VISIBLE:String = "setWindowVisible";
      
      public static const dispatcher:EventDispatcher = new EventDispatcher();
      
      public var windowName:String;
      
      public function MenuEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

