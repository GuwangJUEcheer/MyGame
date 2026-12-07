package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class ReliveEvent extends Event
   {
      
      public static const ORIGIN_RELIVE:String = "originRelive";
      
      public static const BACK_RELIVE:String = "backRelive";
      
      public var itemId:int;
      
      public function ReliveEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

