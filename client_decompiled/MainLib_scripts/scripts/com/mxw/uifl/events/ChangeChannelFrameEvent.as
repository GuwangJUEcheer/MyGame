package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class ChangeChannelFrameEvent extends Event
   {
      
      public static const CHANGE_CHANNEL:String = "changeChannel";
      
      public static const UI_SELECT_CHANNEL:String = "selectChannel";
      
      public var serverId:int;
      
      public var channelId:int;
      
      public function ChangeChannelFrameEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

