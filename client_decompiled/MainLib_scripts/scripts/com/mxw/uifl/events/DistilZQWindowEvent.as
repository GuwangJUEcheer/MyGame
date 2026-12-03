package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class DistilZQWindowEvent extends Event
   {
      
      public static const DISTIL:String = "distil";
      
      public var data:Object;
      
      public function DistilZQWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

