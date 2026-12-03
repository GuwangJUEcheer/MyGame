package com.mxw.uifl.controls.smallMap
{
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.data.enums.NpcQuestStatus;
   import flash.display.MovieClip;
   
   public class SmallMapHelper extends MovieClip
   {
      
      public static const CLASS_PORTAL_SKIN:String = "minimap_portal_skin";
      
      public static const CLASS_USER_SKIN:String = "minimap_user_skin";
      
      public static const CLASS_FRIEND_SKIN:String = "minimap_friend_skin";
      
      public static const CLASS_MOB_SKIN:String = "minimap_mob_skin";
      
      public static const CLASS_MOB_BOSS_SKIN:String = "minimap_mobBoss_skin";
      
      public static const CLASS_MOB_JINGYING_SKIN:String = "minimap_mobJingYing_skin";
      
      public static const CLASS_NPC_SKIN:String = "minimap_npc_skin";
      
      public static const CLASS_NPC_START_SKIN:String = "minimap_startnpc_skin";
      
      public static const CLASS_NPC_IN_PROGRESS:String = "minimap_questing_skin";
      
      public static const CLASS_NPC_END_SKIN:String = "minimap_endnpc_skin";
      
      public static const CLASS_PARTY_SKIN:String = "minimap_party_skin";
      
      public static const CLASS_PARTYMASTER_SKIN:String = "minimap_partymaster_skin";
      
      private var _className:String;
      
      public var charStat:int;
      
      private var _mcFromDatDefined:MCFromDatDefine;
      
      private var _helperName:String;
      
      public function SmallMapHelper()
      {
         super();
      }
      
      public static function getNPCMC(param1:String, param2:int = 0, param3:int = 0) : SmallMapHelper
      {
         switch(param2)
         {
            case NpcQuestStatus.QUEST_CAN_START:
               return getMCFromClassName(CLASS_NPC_START_SKIN,param1);
            case NpcQuestStatus.QUEST_CAN_COMPLETE:
               return getMCFromClassName(CLASS_NPC_END_SKIN,param1);
            case NpcQuestStatus.QUEST_IN_PROGRESS:
               return getMCFromClassName(CLASS_NPC_IN_PROGRESS,param1);
            default:
               if(param3 > 0 && param3 <= 8)
               {
                  return getMCFromClassName("minimap_npc" + param3 + "_skin",param1);
               }
               return getMCFromClassName(CLASS_NPC_SKIN,param1);
         }
      }
      
      public static function getPartyMasterMC(param1:String) : SmallMapHelper
      {
         return getMCFromClassName(CLASS_PARTYMASTER_SKIN,param1);
      }
      
      public static function getPartyMemMC(param1:String) : SmallMapHelper
      {
         return getMCFromClassName(CLASS_PARTY_SKIN,param1);
      }
      
      public static function getMobMC(param1:String, param2:int) : SmallMapHelper
      {
         switch(param2)
         {
            case 0:
               return getMCFromClassName(CLASS_MOB_SKIN,param1);
            case 1:
               return getMCFromClassName(CLASS_MOB_BOSS_SKIN,param1);
            case 2:
               return getMCFromClassName(CLASS_MOB_JINGYING_SKIN,param1);
            default:
               return getMCFromClassName(CLASS_MOB_SKIN,param1);
         }
      }
      
      public static function getMCFromClassName(param1:String, param2:String = "") : SmallMapHelper
      {
         var smh:SmallMapHelper = null;
         var className:String = param1;
         var name:String = param2;
         try
         {
            smh = new SmallMapHelper();
            smh.className = className;
            smh.helperName = name;
            return smh;
         }
         catch(e:Error)
         {
            return new SmallMapHelper();
         }
      }
      
      public static function getCharMC() : SmallMapHelper
      {
         return getMCFromClassName(CLASS_USER_SKIN);
      }
      
      public static function getFriendMC(param1:String) : SmallMapHelper
      {
         return getMCFromClassName(CLASS_FRIEND_SKIN,param1);
      }
      
      public static function getDoorMC(param1:String) : SmallMapHelper
      {
         return getMCFromClassName(CLASS_PORTAL_SKIN,param1);
      }
      
      public function get className() : String
      {
         return this._className;
      }
      
      public function set className(param1:String) : void
      {
         this._className = param1;
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         this._mcFromDatDefined = new MCFromDatDefine(param1);
         this._mcFromDatDefined.autoTick = false;
         addChild(this._mcFromDatDefined);
      }
      
      public function set helperName(param1:String) : void
      {
         this._helperName = param1;
      }
      
      public function get helperName() : String
      {
         return this._helperName || "";
      }
   }
}

