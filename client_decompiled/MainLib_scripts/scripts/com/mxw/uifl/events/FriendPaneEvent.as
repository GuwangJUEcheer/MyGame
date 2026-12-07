package com.mxw.uifl.events
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class FriendPaneEvent extends Event
   {
      
      public static const REMOVE_GROUP:String = "removeGroup";
      
      public static const ADD_FRIEND:String = "addFriend";
      
      public static const REMOVE_FRIEND:String = "removeFriend";
      
      public static const DELLAST_FRIEND:String = "delFormLast";
      
      public static const BLACK_FRIEND:String = "blackFriend";
      
      public static const DEL_FROM_LIST:String = "delblack";
      
      public static const BLACK_ADD:String = "addBlack";
      
      public static const INVITE_CHAT:String = "inviteChat";
      
      public static const BLOCK:String = "block";
      
      public static const UNBLOCK:String = "unblock";
      
      public static const ACCEPT_ADD:String = "acceptAdd";
      
      public static const REFUSE_ADD:String = "refuseAdd";
      
      public static const dispatcher:EventDispatcher = new EventDispatcher();
      
      public var isRemoveGroupFriends:Boolean;
      
      public var friendName:String;
      
      public var data:*;
      
      public var groupName:String;
      
      public var groupFriends:Array;
      
      public var friendId:int;
      
      public var groupId:int;
      
      public function FriendPaneEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

