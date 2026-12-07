package com.mxw.uifl.events
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class ChatEvent extends Event
   {
      
      public static const UI_SHOW_FACE_PANE:String = "showFacePane";
      
      public static const UI_SELECT_CHANNEL:String = "selectChannel";
      
      public static const UI_REMOVE_OFF_ONLINE_PLAYER:String = "removeOffOnlinePlayer";
      
      public static const UI_INSERT_FACE:String = "insertFace";
      
      public static const CHAT_TEXT:String = "publicChatText";
      
      public static const ONARROW_BTN:String = "on_ArrowBtn";
      
      public static const CHECK_ONLINE:String = "checkOnline";
      
      public static const CHECK_OVER:String = "check_over";
      
      public static const CHECK_OUT:String = "check_out";
      
      public static const LEAVE_WORD_DELETE:String = "LeaveWordDelete";
      
      public static const dispatcher:EventDispatcher = new EventDispatcher();
      
      public var chatText:String;
      
      public var eventText:String;
      
      public var faceId:String;
      
      public var groupName:String;
      
      public var chatType:String;
      
      public var realityHeight:int;
      
      public var tag:*;
      
      public var msgId:int;
      
      public var channelName:String;
      
      public var playName:String;
      
      public function ChatEvent(param1:String, param2:Boolean = false)
      {
         super(param1,param2);
      }
   }
}

