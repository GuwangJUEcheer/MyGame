package com.mxw.skills.skills
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.data.skill.SkillCooldownInfo;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.SkillDataTool;
   
   public class AbstractSkill
   {
      
      protected var stances:Array = [Action.alert];
      
      protected var locked:Boolean;
      
      protected var _skillId:int;
      
      protected var exeStances:Array = [Action.stand,Action.walk];
      
      protected var useStance:int;
      
      protected var exeMovementActions:Array = [MovementAction.STAND,MovementAction.WALK];
      
      protected var _character:Character;
      
      protected var keyIsPressed:Boolean = false;
      
      public function AbstractSkill(param1:int)
      {
         super();
         this._skillId = param1;
      }
      
      protected function getMpNotEnoughWarning() : String
      {
         var _loc1_:int = int(API.dataCenter.getSkillLevel(this.skillId));
         var _loc2_:int = SkillDataTool.getSkillMp(this.skillId,_loc1_);
         if(API.dataCenter.stats.mp < _loc2_)
         {
            return CNCore.FIGHT_WARNING_SHORT_OF_MP;
         }
         var _loc3_:int = SkillDataTool.getSkillConsumeZQ(this.skillId,_loc1_);
         if(API.dataCenter.stats.zq < _loc3_)
         {
            return CNCore.FIGHT_WARNING_SHORT_OF_ZQ;
         }
         return "";
      }
      
      public function fireKeyUp() : void
      {
      }
      
      protected function hitTest() : void
      {
      }
      
      protected function canExeMovementAction() : Boolean
      {
         return this.exeMovementActions.indexOf(this.character.movementAction) != -1;
      }
      
      public function fireKeyDown() : Boolean
      {
         return this.fire();
      }
      
      public function get skillId() : int
      {
         return this._skillId;
      }
      
      public function set lock(param1:Boolean) : void
      {
         this.locked = param1;
      }
      
      public function get character() : Character
      {
         return API.player;
      }
      
      protected function cooldown() : Boolean
      {
         var _loc1_:SkillCooldownInfo = API.client.playerData.getSkillCooldownInfo(this.skillId);
         return _loc1_ != null;
      }
      
      protected function canExeStatus() : Boolean
      {
         var _loc1_:Array = this.exeStances;
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(this.character.action == _loc1_[_loc2_])
            {
               return true;
            }
            _loc2_ += 1;
         }
         return false;
      }
      
      public function fire() : Boolean
      {
         Util.CE_Init();
         if(this.isMpEnough() && this.canExeMovementAction())
         {
            Util.CE_Check();
            if(API.player.movementAction == MovementAction.STAND)
            {
               if(!API.player.currFoothold || !API.player.grounded || !API.player.landed)
               {
                  return false;
               }
            }
            this.useStance = this.getSkillStance();
            this.hitTest();
            return true;
         }
         if(!this.isMpEnough())
         {
            API.ui.addNotice(this.getMpNotEnoughWarning());
         }
         return false;
      }
      
      protected function getSkillStance() : int
      {
         return this.stances[MathAD.rnd(0,this.stances.length - 1)];
      }
      
      protected function isMpEnough() : Boolean
      {
         var _loc1_:int = int(API.dataCenter.getSkillLevel(this.skillId));
         var _loc2_:int = SkillDataTool.getSkillMp(this.skillId,_loc1_);
         if(API.dataCenter.stats.mp >= _loc2_)
         {
            var _loc3_:int = SkillDataTool.getSkillConsumeZQ(this.skillId,_loc1_);
            if(API.dataCenter.stats.zq >= _loc3_)
            {
               Util.CE_Mark();
               return true;
            }
            return false;
         }
         return false;
      }
   }
}

