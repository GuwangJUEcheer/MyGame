package com.mxw.common.gameCommon.managers
{
   import flash.events.Event;
   
   public class DatManagerEvent extends Event
   {
      
      public static const DATCOMPLETE:String = "datComplete";
      
      public var datType:String;
      
      public var id:String;
      
      public function DatManagerEvent(param1:String)
      {
         super(param1);
      }
   }
}

