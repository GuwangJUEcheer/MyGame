package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class WangBossWindowEvent extends Event
   {
      
      public static const REQUEST_DATA:String = "requestData";
      
      public function WangBossWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

