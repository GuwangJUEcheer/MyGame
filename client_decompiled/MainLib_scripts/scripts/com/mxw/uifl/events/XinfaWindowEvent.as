package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class XinfaWindowEvent extends Event
   {
      
      public static const XINFA_DAKAI:String = "dakaiXinfa";
      
      public static const XINFA_XIULIAN_OK:String = "xinfaXiulianOk";
      
      public static const XINFA_XIULIAN_CANCEL:String = "xinfaXiulianCancel";
      
      public var skillId:int;
      
      public function XinfaWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

