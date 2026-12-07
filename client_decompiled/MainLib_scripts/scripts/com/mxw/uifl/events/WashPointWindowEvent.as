package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class WashPointWindowEvent extends Event
   {
      
      public static const SHOW_ALL_REVERT_POINTS:String = "showAllRevertPoints";
      
      public static const START:String = "start";
      
      public static const CONFIRM:String = "confirm";
      
      public static const CANCEL:String = "cancel";
      
      public var apPhy:int;
      
      public var apDef:int;
      
      public var apDex:int;
      
      public var apAtk:int;
      
      public function WashPointWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

