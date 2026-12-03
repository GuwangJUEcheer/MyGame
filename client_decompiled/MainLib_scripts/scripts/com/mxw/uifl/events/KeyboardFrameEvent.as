package com.mxw.uifl.events
{
   import flash.events.Event;
   import flash.utils.Dictionary;
   
   public class KeyboardFrameEvent extends Event
   {
      
      public static const SAVE_DATA:String = "saveData";
      
      public var oldData:Dictionary;
      
      public var newData:Dictionary;
      
      public var schemeIndex:int = 1;
      
      public function KeyboardFrameEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

