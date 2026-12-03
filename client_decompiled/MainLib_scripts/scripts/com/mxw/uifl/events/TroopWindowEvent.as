package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class TroopWindowEvent extends Event
   {
      
      public static const REQUEST_NEAR_TROOPS:String = "requestNearTroops";
      
      public static const REQUEST_TROOP_MEMBERS:String = "requestTroopMembers";
      
      public static const REQUEST_NEAR_CHARS:String = "requestNearChars";
      
      public static const CREATE_TROOP:String = "createTroop";
      
      public static const SAVE_MANIFESTO:String = "saveManifesto";
      
      public static const CHANGE_CAPTAIN:String = "changeCaptain";
      
      public static const KICK:String = "kick";
      
      public static const QUIT:String = "quit";
      
      public static const INVITE:String = "invite";
      
      public static const ACCEPT_INVITE:String = "troopAcceptInvite";
      
      public static const REFUSE_INVITE:String = "troopRefuseInvite";
      
      public static const APPLY_TROOP:String = "applyTroop";
      
      public static const ACCEPT_APPLY:String = "troopAcceptApply";
      
      public static const REFUSE_APPLY:String = "troopRefuseApply";
      
      public var manifestoContent:String;
      
      public var charName:String;
      
      public var charId:int;
      
      public var troopId:int;
      
      public function TroopWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

