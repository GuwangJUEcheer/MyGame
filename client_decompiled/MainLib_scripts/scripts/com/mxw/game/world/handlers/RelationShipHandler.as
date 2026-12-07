package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.data.party.PartyCharacter;
   import com.mxw.data.party.PartyMemberStats;
   import com.mxw.data.party.PartyStatus;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.map.Map;
   import com.mxw.roles.Character;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.uiManage.CueManage;
   import flash.utils.setTimeout;
   
   public class RelationShipHandler extends AbstractHandler
   {
      
      public function RelationShipHandler()
      {
         super();
      }
      
      public static function getInstance() : RelationShipHandler
      {
         return InstanceManager.createSingletonInstance(RelationShipHandler);
      }
      
      public function onPartyChangeLeader(param1:int, param2:int) : void
      {
         var _loc3_:DataCenter = DataCenter.getInstance();
         _loc3_.partyStatus.leaderId = param2;
         var _loc4_:String = _loc3_.getPlayerNameInParty(param2);
         if(_loc4_)
         {
            UI.getInstance().addNotice(CN.replaceString(LangUtil.get("CHENGZHANGWEI_DUIZHANG"),_loc4_));
         }
         var _loc5_:* = UI.getInstance().content;
         if(_loc5_.troopWindow)
         {
            _loc5_.troopWindow.changeTroopCaptain(param2);
         }
         if(_loc5_.troopHPPane)
         {
            _loc5_.troopHPPane.changeTroopCaptain(param2);
         }
         if(param2 == _loc3_.stats.id)
         {
            _loc5_.charactorInfoPane.setTroopCaptainIcon();
         }
         else
         {
            _loc5_.charactorInfoPane.removeTroopCaptainIcon();
         }
      }
      
      private function hideAllHpBarInTroop() : void
      {
         var _loc2_:PartyCharacter = null;
         var _loc3_:Character = null;
         var _loc1_:DataCenter = DataCenter.getInstance();
         if(Boolean(_loc1_.partyStatus) && Boolean(_loc1_.partyStatus.partyCharacters))
         {
            for each(_loc2_ in _loc1_.partyStatus.partyCharacters)
            {
               _loc3_ = CharacterHandler.getInstance().getCharacter(_loc2_.partyCharId);
               if(_loc3_)
               {
                  _loc3_.showHpBar(false);
               }
            }
         }
      }
      
      public function onUpdatePartyMemberStats(param1:PartyMemberStats) : void
      {
         var _loc2_:* = UI.getInstance().content.troopHPPane;
         if(_loc2_)
         {
            _loc2_.updateSingleData(param1.charId,param1.currHp,param1.maxHp,param1.currMp,param1.maxMp);
         }
         if(param1.charId != DataCenter.getInstance().stats.id)
         {
            CharacterHandler.getInstance().setCharHp(param1.charId,param1.currHp,param1.maxHp);
         }
      }
      
      public function onPartyCreated() : void
      {
         var _loc1_:DataCenter = DataCenter.getInstance();
         var _loc2_:Object = {
            "id":_loc1_.stats.id,
            "name":_loc1_.stats.name,
            "face":_loc1_.stats.face,
            "gender":_loc1_.stats.gender,
            "jobId":_loc1_.stats.job,
            "job":JobTool.getJobString(_loc1_.stats.job),
            "level":_loc1_.stats.level,
            "family":"",
            "mapId":_loc1_.stats.mapId,
            "isCaptain":true,
            "isOnline":true,
            "hp":_loc1_.stats.hp,
            "maxHp":_loc1_.stats.maxHp,
            "mp":_loc1_.stats.mp,
            "maxMp":_loc1_.stats.maxMp,
            "isInSameMap":true
         };
         var _loc3_:PartyStatus = new PartyStatus();
         _loc3_.leaderId = DataCenter.getInstance().stats.id;
         this.updatePartyStatus(_loc3_);
         var _loc4_:* = UI.getInstance().content;
         _loc4_.charactorInfoPane.setTroopCaptainIcon();
         if(_loc4_.troopWindow)
         {
            _loc4_.troopWindow.addSingleTroopData(_loc2_);
         }
      }
      
      private function updatePartyStatus(param1:PartyStatus) : void
      {
         var skillHandler:SkillHandler = null;
         var dataCenter:DataCenter = null;
         var spouse:PartyCharacter = null;
         var i:int = 0;
         var j:int = 0;
         var partyCharacter:PartyCharacter = null;
         var partyCharacterOld:PartyCharacter = null;
         var partyStatus:PartyStatus = param1;
         skillHandler = SkillHandler.getInstance();
         dataCenter = DataCenter.getInstance();
         var oldPartyStatus:PartyStatus = API.dataCenter.partyStatus;
         API.dataCenter.partyStatus = partyStatus;
         if(Boolean(partyStatus) && Boolean(partyStatus.partyCharacters) && partyStatus.partyCharacters.length > 0)
         {
            i = 0;
            j = int(partyStatus.partyCharacters.length);
            while(i < j)
            {
               partyCharacter = partyStatus.partyCharacters[i];
               if(partyCharacter.partyCharId != DataCenter.getInstance().playerId)
               {
                  if(partyCharacter.partyCharId == dataCenter.spouseId)
                  {
                     spouse = partyCharacter;
                  }
                  API.characterHandler.updateCharState(partyCharacter.partyCharId);
               }
               i++;
            }
         }
         if(Boolean(oldPartyStatus) && Boolean(oldPartyStatus.partyCharacters) && oldPartyStatus.partyCharacters.length > 0)
         {
            i = 0;
            j = int(oldPartyStatus.partyCharacters.length);
            while(i < j)
            {
               partyCharacterOld = oldPartyStatus.partyCharacters[i];
               if(partyCharacterOld.partyCharId != DataCenter.getInstance().playerId)
               {
                  API.characterHandler.updateCharState(partyCharacterOld.partyCharId);
               }
               i++;
            }
         }
         setTimeout(function():void
         {
            var _loc1_:Boolean = false;
            var _loc2_:int = 0;
            if(dataCenter.getSkillLevel(Job0.couple3) > 0)
            {
               _loc1_ = dataCenter.isInTroop(dataCenter.spouseId);
               _loc2_ = CocoBuffStatType.COUPLE_MOB_EXP;
               if(skillHandler.hasBuff(_loc2_))
               {
                  if(Boolean(!_loc1_ || !spouse) || Boolean(spouse && spouse.mapId != Map.getInstance().data.id) || Boolean(spouse) && Boolean(spouse.channelIndex + 1 != dataCenter.channelId))
                  {
                     SkillHandler.getInstance().cancelBuff([_loc2_]);
                  }
               }
               else if(Boolean(_loc1_ && spouse && CharacterHandler.getInstance().getCharacter(spouse.partyCharId)) && Boolean(spouse.mapId == Map.getInstance().data.id) && spouse.channelIndex + 1 == dataCenter.channelId)
               {
                  SkillHandler.getInstance().clientAddBuff(Job0.couple3,_loc2_);
               }
            }
         },1000);
      }
      
      public function onPartyInvite(param1:int, param2:String) : void
      {
         var _loc3_:DataCenter = DataCenter.getInstance();
         if(!_loc3_.isInTroop(_loc3_.stats.id) && CharacterConfig.getInstance().troopAutoAcceptInvite)
         {
            Client.getInstance().requestAcceptInvitation(param1);
         }
         else
         {
            CueManage.getInstance().addMsg(CueGird.TYPE_TEAM_INVITE,{
               "troopId":param1,
               "captainName":param2
            });
         }
      }
      
      public function onPartySilentUpdateLogOnOff(param1:PartyStatus) : void
      {
         this.updatePartyStatus(param1);
         UI.getInstance().updataTroopStatus(param1);
      }
      
      public function onPartyLeave(param1:int, param2:String, param3:PartyStatus) : void
      {
         var _loc4_:* = undefined;
         if(param1 == DataCenter.getInstance().stats.id)
         {
            this.updatePartyStatus(null);
            _loc4_ = API.ui.content.troopWindow;
            if(_loc4_)
            {
               _loc4_.removeTroopData();
            }
            this.removeTroopHPPane();
         }
         else
         {
            this.updatePartyStatus(param3);
            API.ui.updataTroopStatus(param3);
         }
      }
      
      public function onPartyJoin(param1:String, param2:PartyStatus) : void
      {
         if(param1 != DataCenter.getInstance().stats.name)
         {
            UI.getInstance().addNotice(param1 + " " + LangUtil.get("THROOP_JIARUDUIWU"));
         }
         UI.getInstance().updataTroopStatus(param2);
         this.updatePartyStatus(param2);
      }
      
      public function onPartyDisband(param1:int, param2:int) : void
      {
         var _loc3_:* = UI.getInstance().content.troopWindow;
         if(_loc3_)
         {
            _loc3_.removeTroopData();
         }
         this.removeTroopHPPane();
         this.updatePartyStatus(null);
      }
      
      public function onPartyExpel(param1:int, param2:String, param3:PartyStatus) : void
      {
         var _loc4_:* = undefined;
         if(param1 == DataCenter.getInstance().stats.id)
         {
            this.updatePartyStatus(null);
            _loc4_ = UI.getInstance().content.troopWindow;
            if(_loc4_)
            {
               _loc4_.removeTroopData();
            }
            this.removeTroopHPPane();
         }
         else
         {
            UI.getInstance().updataTroopStatus(param3);
            this.updatePartyStatus(param3);
         }
      }
      
      private function removeTroopHPPane() : void
      {
         var _loc1_:* = UI.getInstance().content;
         if(_loc1_.troopHPPane)
         {
            _loc1_.troopHPPane.removeData();
         }
         _loc1_.charactorInfoPane.removeTroopCaptainIcon();
      }
   }
}

