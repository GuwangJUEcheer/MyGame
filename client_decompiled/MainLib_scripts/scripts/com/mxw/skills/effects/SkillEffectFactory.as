package com.mxw.skills.effects
{
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.data.skills.Job100;
   import com.mxw.common.data.skills.Job200;
   import com.mxw.common.data.skills.Job300;
   import com.mxw.common.data.skills.Job400;
   import com.mxw.common.data.skills.PetSkillConst;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.AnQiDamageInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.skills.effects.petEffects.PetBeatBackEffect;
   import com.mxw.skills.effects.petEffects.PetBuffEffect;
   import com.mxw.skills.effects.petEffects.PetThrowSkillEffect;
   
   public class SkillEffectFactory
   {
      
      public function SkillEffectFactory()
      {
         super();
      }
      
      public static function getInstance() : SkillEffectFactory
      {
         return InstanceManager.createSingletonInstance(SkillEffectFactory);
      }
      
      public function createShoulijianEffect(param1:AnQiDamageInfo) : *
      {
         return InstanceManager.createInstance(ShoulijianSkillEffect,[param1]);
      }
      
      private function isSemanticMovementPacket(param1:*) : Boolean
      {
         return param1 is PlayerAttackInfo && param1.stance == 127 && param1.atk == 0 && param1.def == 0 && param1.bsk == 0 && param1.avd == 0;
      }
      
      private function isTaggedPullSemanticPacket(param1:*) : Boolean
      {
         return this.isSemanticMovementPacket(param1) && this.semanticType(param1) == "pull";
      }
      
      private function isTaggedKnockBackSemanticPacket(param1:*) : Boolean
      {
         return this.isSemanticMovementPacket(param1) && this.semanticType(param1) == "knock_back";
      }
      
      private function semanticType(param1:*) : String
      {
         if(param1 == null || param1.tag == null || typeof param1.tag != "object" || param1.tag.semantic == null)
         {
            return "";
         }
         return String(param1.tag.semantic).toLowerCase();
      }
      
      public function createSkillEffect(param1:*) : *
      {
         var _loc3_:* = undefined;
         var _loc2_:int = int(param1.skillId);
         if(this.isTaggedPullSemanticPacket(param1) || this.isTaggedKnockBackSemanticPacket(param1))
         {
            return InstanceManager.createInstance(BeatBackEffect,[param1]);
         }
         switch(_loc2_)
         {
            case Job0.couple1:
            case Job0.couple5:
               _loc3_ = InstanceManager.createInstance(CoupleSkillEffect,[param1]);
               break;
            case Job0.couple6:
               _loc3_ = InstanceManager.createInstance(MoveToCoupleSkillEffect,[param1]);
               break;
            case 0:
            case Job100.Attack1:
            case Job200.Attack1:
            case Job300.Attack1:
            case Job400.Attack1:
            case Job0.JINSHU_YUE_DU:
            case Job0.JINSHU_TIAN_ZHAO:
            case Job0.ProbAttack2:
            case Job0.ProbAttack3:
            case Job0.feint8:
            case Job0.feint9:
            case Job0.SpecialSkill2:
            case Job0.SpecialSkill3:
            case Job0.SpecialSkill4:
            case Job0.SpecialSkill5:
               _loc3_ = InstanceManager.createInstance(AbstractCloseAttackEffect,[param1]);
               break;
            case Job100.Attack2:
            case Job200.Attack2:
            case Job300.Attack2:
            case Job400.Attack2:
            case Job0.Debuff1:
            case Job0.Debuff2:
            case Job0.Debuff3:
            case Job0.Debuff4:
            case Job0.Debuff5:
            case Job0.FamilyAcv1:
            case Job0.FamilyAcv4:
            case Job0.feint6:
            case Job0.SpecialSkill1:
            case Job0.Mob8026:
            case Job0.Mob8027:
            case Job0.Mob8029:
               _loc3_ = InstanceManager.createInstance(AbstractThrowSkillEffect,[param1]);
               break;
            case Job100.Attack3:
            case Job200.Attack3:
            case Job300.Attack3:
            case Job400.Attack3:
            case Job0.FamilyAcv2:
            case Job0.FamilyAcv3:
            case Job0.Mob8006:
            case Job0.Mob8007:
            case Job0.Mob8008:
            case Job0.Mob8009:
            case Job0.Mob8010:
            case Job0.Mob8011:
            case Job0.Mob8012:
            case Job0.Mob8013:
            case Job0.Mob8016:
            case Job0.Mob8017:
            case Job0.Mob8022:
            case Job0.Mob8023:
            case Job0.Mob8028:
            case Job0.feint12:
               _loc3_ = InstanceManager.createInstance(AbstractTargetBombSkillEffect,[param1]);
               break;
            case Job0.Mob8004:
            case Job0.Mob8005:
            case Job0.Mob8014:
            case Job0.Mob8015:
            case Job0.feint10:
               _loc3_ = InstanceManager.createInstance(this.isSemanticMovementPacket(param1) ? BeatBackEffect : AbstractTargetBombSkillEffect,[param1]);
               break;
            case Job0.ProbAttack1:
               _loc3_ = InstanceManager.createInstance(BeatBackEffect,[param1]);
               break;
            case Job0.feint11:
               if(this.semanticType(param1) == "chibaku_cast")
               {
                  _loc3_ = InstanceManager.createInstance(BeatBackEffect,[param1]);
               }
               else
               {
                  _loc3_ = InstanceManager.createInstance(AbstractTargetBombSkillEffect,[param1]);
               }
               break;
            case Job0.flashJump:
               _loc3_ = InstanceManager.createInstance(FlashJumpSkillEffect,[param1]);
               break;
            case Job0.flashMove:
               _loc3_ = InstanceManager.createInstance(FlashMoveEffect,[param1]);
               break;
            case Job0.HEAL1:
            case Job0.HEAL2:
            case Job0.AddAttack:
            case Job0.AddDefence:
            case Job0.darkSight:
            case Job0.deDarkSight:
            case Job0.JINSHU_ADD_AVD:
            case Job0.JINSHU_ADD_ATK_SPEED:
            case Job0.JINSHU_ADD_BSK:
            case Job0.LunHuiYan1:
            case Job0.LunHuiYan2:
            case Job0.LunHuiYan3:
            case Job0.feint7:
            case Job0.feint13:
               _loc3_ = InstanceManager.createInstance(BuffSkillEffect,[param1]);
         }
         return _loc3_;
      }
      
      public function createPetSkillEffect(param1:PetAttackInfo) : *
      {
         var _loc3_:* = undefined;
         var _loc2_:int = param1.skillId;
         switch(_loc2_)
         {
            case PetSkillConst.Attack1:
            case PetSkillConst.Attack2:
            case PetSkillConst.Attack3:
               _loc3_ = InstanceManager.createInstance(PetThrowSkillEffect,[param1]);
               break;
            case PetSkillConst.BeatBack:
               _loc3_ = InstanceManager.createInstance(PetBeatBackEffect,[param1]);
               break;
            case PetSkillConst.cureHp:
            case PetSkillConst.cureMp:
            default:
               _loc3_ = InstanceManager.createInstance(PetBuffEffect,[param1]);
         }
         return _loc3_;
      }
   }
}

