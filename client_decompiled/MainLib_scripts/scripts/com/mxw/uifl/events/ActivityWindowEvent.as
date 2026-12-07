package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class ActivityWindowEvent extends Event
   {
      
      public static const REQUEST_DATA:String = "requestActivityData";
      
      public function ActivityWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

