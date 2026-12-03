package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.data.CoupleAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.effects.hit.SkillHit;
   import com.mxw.skills.effects.hit.SkillHitHandler;
   import flash.display.MovieClip;
   
   public class CoupleSkillEffect extends AbstractSkillEffect
   {
      
      private var _target:AbstractLifeObject;
      
      private var isApplied:Boolean = false;
      
      private var _attackInfo:CoupleAttackInfo;
      
      public function CoupleSkillEffect(param1:CoupleAttackInfo)
      {
         super();
         _movie = new MovieClip();
         this._attackInfo = param1;
         skillId = param1.skillId;
         this.character = API.characterHandler.getCharacter(param1.charId);
         if(!character)
         {
            return;
         }
         if(param1.enemyMobId != 0)
         {
            this._target = API.monsterHandler.getMonsterById(param1.enemyMobId);
         }
         else if(param1.enemyPlayerId != 0)
         {
            this._target = API.characterHandler.getCharacter(param1.enemyPlayerId);
         }
         if(skillId == Job0.couple6 && this._target == null)
         {
            return;
         }
         effect = createEffect();
         if(effect)
         {
            effect.x = character.x;
            effect.y = character.y;
            effect.scaleX = direction == Direction.LEFT ? 1 : -1;
            if(!isHideEffect)
            {
               _movie.addChild(effect);
            }
            eNumChildren += 1;
         }
      }
      
      override public function tick(param1:int) : void
      {
         if(!character)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         if(effect != null)
         {
            effect.tick(param1);
            effect.x = character.x;
            effect.y = character.y;
            if(effect.actionEnd())
            {
               if(_movie.contains(effect))
               {
                  _movie.removeChild(effect);
               }
               var _loc3_:int = int(eNumChildren - 1);
               eNumChildren = _loc3_;
               effect = null;
            }
         }
         if(!this.isApplied && this._target != null)
         {
            this.isApplied = true;
            this.applySkillHit();
         }
         if(eNumChildren < 1)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
      
      private function applySkillHit() : void
      {
         var _loc2_:Monster = null;
         var _loc3_:SkillHit = null;
         if(this._target is Monster)
         {
            _loc2_ = this._target as Monster;
            _loc2_.hit();
            if(this._attackInfo.charId == API.player.objectId)
            {
               API.monsterHandler.placeAggroAtPlayer(this._target.objectId);
               if(_loc2_.mobInfo.boss == 1 && !API.map.nowInCopy && !API.map.nowInZhanChang)
               {
                  API.attackHandler.recordBossFight(_loc2_);
               }
            }
         }
         var _loc1_:ITick = createHit(skillId) as ITick;
         if(_loc1_ != null)
         {
            _loc3_ = new SkillHit(_loc1_);
            _loc3_.x = this._target.x;
            _loc3_.y = this._target.y + SkillDataTool.getHitPosYOffset(skillId);
            if(this._attackInfo.charId == API.player.objectId ? !SysCfg.getInstance().hideSelfSkillEffect : !SysCfg.getInstance().hideOthersSkillEffect)
            {
               SkillHitHandler.getInstance().add(_loc3_);
            }
         }
      }
   }
}

