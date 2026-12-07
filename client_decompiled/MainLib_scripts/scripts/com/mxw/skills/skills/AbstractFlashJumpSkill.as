package com.mxw.skills.skills
{
   import com.mxw.common.API;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.numericalValue.FightValue;
   
   public class AbstractFlashJumpSkill extends AbstractAttackSkill
   {
      
      public function AbstractFlashJumpSkill(param1:int)
      {
         super(param1);
         exeMovementActions = [MovementAction.JUMP];
      }
      
      override protected function hitTest() : void
      {
         if(API.skillHandler.isCooling(skillId))
         {
            return;
         }
         character.setMovementAction(Action.jump,false);
         character.setStance(Action.jump);
         API.skillHandler.setSkillCooltime(skillId,FightValue.getSkillCooltime(skillId,API.dataCenter.getSkillLevel(skillId)));
         API.dataCenter.applaySkillCooltime();
         var _loc1_:PlayerAttackInfo = createSkillMsg(skillId,character.objectId,character.direction,character,useStance,null,true);
         API.attackHandler.addAttack(_loc1_);
         API.client.requestPlayerAttackInfo(_loc1_);
      }
   }
}

