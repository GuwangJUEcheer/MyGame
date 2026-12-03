package com.mxw.uifl.events
{
   import com.mxw.uifl.controls.MessageTipPane2;
   import flash.events.Event;
   
   public class MessageTipPane2Event extends Event
   {
      
      public static const CLOSE_PANE:String = "closePane";
      
      public var pane:MessageTipPane2;
      
      public function MessageTipPane2Event(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

