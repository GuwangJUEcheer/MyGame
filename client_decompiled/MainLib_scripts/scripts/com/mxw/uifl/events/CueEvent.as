package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CueEvent extends Event
   {
      
      public static var FRIEND_ADD:String = "friendAdd";
      
      public static var TROOP_INVITE:String = "troopInvite";
      
      public static var TROOP_APPLY:String = "troopApply";
      
      public static var TRADE_INVITE:String = "tradeInvite";
      
      public static var HEAL_INVITE:String = "healInvite";
      
      public static var FAMILY_INVITE:String = "familyInvite";
      
      public static var FAMILY_APPLY:String = "familyApply";
      
      public static var ITEM_CRASH:String = "itemCrash";
      
      public static var QIUHUN_SHENQING:String = "qiuhunShenqing";
      
      public static var BAISHI_SHENQING:String = "baishiShenqing";
      
      public static var SHOUTU_SHENQING:String = "shoutuShenqing";
      
      public static var PVP_ZHANBAO:String = "pvpZhanBao";
      
      public static var JOIN_ZHONGREN:String = "joinZhong";
      
      public static var GOLD_SOLD:String = "goldSold";
      
      public static var HUSONG_FAMILY_HELP:String = "husongfamilyhelp";
      
      public static var XIANHUA_RECEIVE:String = "xianhuareceive";
      
      public var data:Object;
      
      public function CueEvent(param1:String, param2:Object, param3:Boolean = true, param4:Boolean = false)
      {
         this.data = param2;
         super(param1,param3,param4);
      }
   }
}

