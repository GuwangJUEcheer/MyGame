package com.mxw.skills.skills
{
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.skills.PetSkill;
   
   public class SkillFactory
   {
      
      public function SkillFactory()
      {
         super();
      }
      
      public static function getInstance() : SkillFactory
      {
         return InstanceManager.createSingletonInstance(SkillFactory);
      }
      
      public function getPetSkill(param1:int) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:int = param1;
         switch(0)
         {
         }
         return InstanceManager.createUniqueInstance(PetSkill,param1,[param1]);
      }
      
      public function getSkill(param1:int) : *
      {
         var _loc2_:* = undefined;
         switch(param1)
         {
            case Job0.couple1:
            case Job0.couple5:
            case Job0.couple6:
               _loc2_ = InstanceManager.createUniqueInstance(CoupleSkill,param1,[param1]);
               break;
            case Job0.flashJump:
               _loc2_ = InstanceManager.createUniqueInstance(AbstractFlashJumpSkill,param1,[param1]);
               break;
            default:
               _loc2_ = InstanceManager.createUniqueInstance(AbstractAttackSkill,param1,[param1]);
         }
         return _loc2_;
      }
   }
}

