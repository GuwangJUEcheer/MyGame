package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class SelectPlayerWindowEvent extends Event
   {
      
      public static const SELECT_PLAYER:String = "selectPlayer";
      
      public var searchType:int;
      
      public var playerName:String;
      
      public function SelectPlayerWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

