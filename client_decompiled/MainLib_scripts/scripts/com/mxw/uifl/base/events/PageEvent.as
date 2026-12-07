package com.mxw.uifl.base.events
{
   import flash.events.Event;
   
   public class PageEvent extends Event
   {
      
      public static const SET_PAGE:String = "setPage";
      
      public var currentPage:int;
      
      public function PageEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

