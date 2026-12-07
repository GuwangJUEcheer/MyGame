package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import flash.display.MovieClip;
   import flash.geom.Point;
   
   public class BuffSkillEffect extends AbstractSkillEffect
   {
      
      protected var hasDone:Boolean = false;
      
      protected var affectedRoles:Array = [];
      
      protected var affectedEffects:Array = [];
      
      protected var pastTime:int = 0;
      
      public function BuffSkillEffect(param1:PlayerAttackInfo)
      {
         super();
         character = API.characterHandler.getCharacter(param1.charId);
         if(!character)
         {
            return;
         }
         this.attackInfo = param1;
         this.skillId = param1.skillId;
         this.skillLevel = param1.skillLevel;
         this.direction = param1.direction;
         this.effectPos = new Point(character.x,character.y);
         _movie = new MovieClip();
         effect = createEffect();
         this.createAffectedEffects();
         if(effect != null)
         {
            effect.x = effectPos.x;
            effect.y = effectPos.y;
            effect.scaleX = direction == Direction.LEFT ? 1 : -1;
            if(!isHideEffect)
            {
               _movie.addChild(effect);
            }
            var _loc3_:int = int(eNumChildren + 1);
            eNumChildren = _loc3_;
         }
      }
      
      protected function canDoSth() : Boolean
      {
         return true;
      }
      
      protected function createAffectedEffects() : void
      {
         var _loc1_:int = 0;
         var _loc2_:AbstractLifeObject = null;
         for each(_loc1_ in attackInfo.players)
         {
            _loc2_ = API.characterHandler.getCharacter(_loc1_);
            if(_loc2_)
            {
               this.affectedRoles.push(_loc2_);
               this.affectedEffects.push(createAffectedEffect());
            }
         }
         for each(_loc1_ in attackInfo.mobs)
         {
            _loc2_ = API.monsterHandler.monsters[_loc1_];
            if(_loc2_)
            {
               this.affectedRoles.push(_loc2_);
               this.affectedEffects.push(createAffectedEffect());
            }
         }
      }
      
      protected function doSth() : void
      {
         if(this.affectedRoles.indexOf(API.player) != -1)
         {
            AbstractAttackSkill.sendBeBuffMsg(attackInfo.skillId,attackInfo.skillLevel,character.objectId);
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:FrameQueueAnimation = null;
         var _loc3_:int = 0;
         var _loc4_:AbstractLifeObject = null;
         this.pastTime += param1;
         if(effect)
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
               var _loc6_:int = int(eNumChildren - 1);
               eNumChildren = _loc6_;
               effect = null;
               if(this.affectedEffects.length > 0)
               {
                  if(!isHideEffect)
                  {
                     for each(_loc2_ in this.affectedEffects)
                     {
                        _movie.addChild(_loc2_);
                     }
                  }
               }
            }
         }
         if(Boolean(this.affectedEffects[0]) && _movie.contains(this.affectedEffects[0]))
         {
            _loc3_ = 0;
            while(_loc3_ < this.affectedEffects.length)
            {
               _loc4_ = this.affectedRoles[_loc3_];
               _loc2_ = this.affectedEffects[_loc3_];
               _loc2_.tick(param1);
               _loc2_.x = _loc4_.x;
               _loc2_.y = _loc4_.y;
               if(_loc2_.actionEnd())
               {
                  _movie.removeChild(_loc2_);
               }
               _loc3_++;
            }
         }
         if(this.canDoSth() && !this.hasDone)
         {
            this.hasDone = true;
            this.doSth();
         }
         if(!character || eNumChildren < 1)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
      }
   }
}

