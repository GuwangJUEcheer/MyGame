package com.mxw.skills.skills
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.data.CoupleAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.numericalValue.FightValue;
   import flash.utils.getTimer;
   
   public class CoupleSkill extends AbstractSkill
   {
      
      public function CoupleSkill(param1:int)
      {
         super(param1);
         var _loc2_:Array = SkillDataTool.getSkillAction(param1);
         if(Boolean(_loc2_) && _loc2_.length > 0)
         {
            this.stances = _loc2_;
         }
      }
      
      override protected function hitTest() : void
      {
         var _loc1_:CoupleAttackInfo = null;
         var _loc3_:AbstractLifeObject = null;
         if(API.skillHandler.isCooling(skillId))
         {
            return;
         }
         if(character.movementAction != MovementAction.JUMP)
         {
            character.setVelocity({"x":0});
         }
         if(useStance)
         {
            character.setMovementAction(useStance,true,false);
            character.setStance(useStance);
         }
         API.skillHandler.setSkillCooltime(skillId,FightValue.getSkillCooltime(skillId,API.dataCenter.getSkillLevel(skillId)));
         API.dataCenter.applaySkillCooltime();
         _loc1_ = new CoupleAttackInfo();
         var _loc2_:Object = API.player;
         _loc1_.charId = API.player.objectId;
         _loc1_.skillId = skillId;
         _loc1_.skillLevel = 1;
         _loc1_.stance = useStance;
         _loc1_.skillPos_x = _loc2_.x;
         _loc1_.skillPos_y = _loc2_.y;
         _loc1_.taId = API.dataCenter.spouseId;
         if(skillId == Job0.couple6)
         {
            _loc3_ = API.targetHandler.curTarget as AbstractLifeObject;
            if(_loc3_ is Character)
            {
               _loc1_.enemyPlayerId = _loc3_.objectId;
            }
            else if(_loc3_ is Monster)
            {
               _loc1_.enemyMobId = _loc3_.objectId;
            }
         }
         API.attackHandler.addAttack(_loc1_);
         API.client.requestCoupleAttack(_loc1_);
         if(SkillDataTool.getSkillDebuffType(skillId) != SkillDataTool.DEBUFF_TYPE_NONE)
         {
            API.attackHandler.lastAttackTime = getTimer();
         }
      }
   }
}

