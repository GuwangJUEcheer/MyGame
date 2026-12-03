package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class MapNamePaneEvent extends Event
   {
      
      public static const REMOVE_PANE:String = "removePane";
      
      public function MapNamePaneEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

