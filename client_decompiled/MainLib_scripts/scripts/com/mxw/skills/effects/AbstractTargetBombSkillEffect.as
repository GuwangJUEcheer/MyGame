package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.MobDamage;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   
   public class AbstractTargetBombSkillEffect extends AbstractCloseAttackEffect
   {
      
      public function AbstractTargetBombSkillEffect(param1:PlayerAttackInfo)
      {
         super(param1);
      }
      
      private function getHitMobs(param1:Array) : Array
      {
         var _loc3_:MobDamage = null;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            if(_loc3_.damages[0])
            {
               _loc2_.push(_loc3_.mobId);
            }
         }
         return _loc2_;
      }
      
      override public function tick(param1:int) : void
      {
         super.tick(param1);
      }
      
      override protected function applyDamages() : void
      {
         var _loc1_:AttackInfo = null;
         var _loc2_:FlagDamageInfo = null;
         if(character.objectId == API.player.objectId)
         {
            _loc1_ = AbstractAttackSkill.createDamageMsg(skillId,character.objectId,direction,effectPos,0);
            API.client.requestMobAttack(_loc1_);
            AbstractAttackSkill.triggerSkill(skillId,skillLevel,effectPos,direction,null,this.getHitMobs(_loc1_.allDamage));
            _loc2_ = AbstractAttackSkill.createDamageFlagMsg(skillId,character.objectId,direction,effectPos,attackInfo.stance);
            if(_loc2_ != null)
            {
               API.client.requestDamageMapFlag(_loc2_);
            }
         }
         else if(!HuSongQuestManager.getInstance().isInHuSong)
         {
            AbstractAttackSkill.checkAndTakePlayerDamage(character.objectId,attackInfo.atk,attackInfo.avd,skillId,skillLevel,direction,null,attackInfo.bsk,effectPos);
         }
      }
   }
}

