package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CreateCharWindowEvent extends Event
   {
      
      public static const CREATE_CHAR:String = "createChar";
      
      public var data:Object;
      
      public function CreateCharWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

