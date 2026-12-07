package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class StallEvent extends Event
   {
      
      public static const STALL_UP_SHELF:String = "stallUpShelf";
      
      public static const STALL_DOWN_SHELF:String = "stallDownShelf";
      
      public static const STALL_BUY:String = "stallBuy";
      
      public static const STALL_MODIFY:String = "stallModify";
      
      public static const STALL_GET_PAGE:String = "stallGetPage";
      
      public var data:Object;
      
      public function StallEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

