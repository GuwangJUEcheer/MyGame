package com.mxw.skills.effects.petEffects
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.MobDamage;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.Pet;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.PetSkill;
   import com.mxw.skills.effects.AbstractSkillEffect;
   import com.mxw.skills.effects.EffectHandler;
   import flash.display.MovieClip;
   import flash.geom.Point;
   
   public class PetThrowSkillEffect extends AbstractSkillEffect
   {
      
      protected var pet:Pet;
      
      protected var hitAfter:int = 0;
      
      protected var isFired:Boolean = false;
      
      protected var target:AbstractLifeObject;
      
      protected var pastTime:int = 0;
      
      public function PetThrowSkillEffect(param1:PetAttackInfo)
      {
         super();
         _movie = new MovieClip();
         this.pet = API.petHandler.getPet(param1.petUid);
         if(param1.players.length > 0)
         {
            this.target = API.characterHandler.getCharacter(param1.players[0]);
         }
         else if(param1.mobs.length > 0)
         {
            this.target = API.monsterHandler.monsters[param1.mobs[0]];
         }
         else if(param1.tag != null)
         {
            this.target = API.flagHandler.getFlag(param1.tag);
         }
         if(!this.pet || !this.target)
         {
            return;
         }
         this.petAttackInfo = param1;
         this.skillId = param1.skillId;
         this.skillLevel = param1.skillLevel;
         this.character = API.characterHandler.getCharacter(param1.charId);
         this.effectPos = new Point(this.pet.x,this.pet.y);
         this.ballFrom = new Point(this.pet.x,this.pet.y - 30);
         this.direction = this.pet.direction;
         ballFrom.x += 30 * (direction == Direction.RIGHT ? 1 : -1);
         effect = createPetEffect();
         if(effect != null)
         {
            effect.x = effectPos.x;
            effect.y = effectPos.y;
            effect.scaleX = direction == Direction.LEFT ? 1 : -1;
            _movie.addChild(effect);
         }
         else
         {
            ball = createPetBall();
            ball.x = ballFrom.x;
            ball.y = ballFrom.y;
            ball.scaleX = direction == Direction.LEFT ? 1 : -1;
            _movie.addChild(ball);
         }
         this.hitAfter = SkillDataTool.getPetHitAfter(skillId);
      }
      
      public function get canBallAppear() : Boolean
      {
         var _loc1_:int = SkillDataTool.getPetBallAfter(skillId);
         if(_loc1_ == 0)
         {
            return effect.actionEnd();
         }
         return this.pastTime > _loc1_;
      }
      
      protected function getTargetPos() : Point
      {
         return new Point(this.target.x,this.target.y - 30);
      }
      
      private function getHitMobs(param1:Array) : Array
      {
         var _loc3_:MobDamage = null;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            if(_loc3_.damages[0].damage)
            {
               _loc2_.push(_loc3_.mobId);
            }
         }
         return _loc2_;
      }
      
      protected function onEffectRemove() : void
      {
         this.applyDamages();
         EffectHandler.getInstance().remove(this);
      }
      
      protected function applyDamages() : void
      {
         var _loc1_:Array = null;
         var _loc2_:AttackInfo = null;
         var _loc3_:Flag = null;
         var _loc4_:FlagDamageInfo = null;
         var _loc5_:FlagDamageInfo = null;
         if(!this.target)
         {
            return;
         }
         if(character == API.player)
         {
            if(this.target is Monster)
            {
               if(SkillDataTool.getPetSkillTarget(skillId) == 2)
               {
                  _loc1_ = null;
                  _loc3_ = API.flagHandler.getCrtFlag();
                  if(_loc3_ != null && Boolean(API.skillHandler.canAttack(_loc3_)))
                  {
                     _loc4_ = PetSkill.createDamageFlagMsg(skillId,this.pet,_loc3_);
                     if(_loc4_ != null)
                     {
                        API.client.requestDamageMapFlag(_loc4_);
                     }
                  }
               }
               else
               {
                  _loc1_ = [this.target];
               }
               _loc2_ = PetSkill.createDamageInfo(petAttackInfo,skillId,character.objectId,this.pet.objectId,direction,effectPos,0,_loc1_);
               API.client.requestMobAttack(_loc2_);
               if(_loc1_)
               {
                  if(_loc2_.allDamage.length > 0)
                  {
                     PetSkill.triggerSkill(skillId,this.pet.objectId,effectPos,direction,this.target);
                  }
               }
               else
               {
                  PetSkill.triggerSkill(skillId,this.pet.objectId,effectPos,direction,null,this.getHitMobs(_loc2_.allDamage));
               }
            }
            else if(this.target is Flag)
            {
               _loc5_ = PetSkill.createDamageFlagMsg(skillId,this.pet,this.target);
               if(_loc5_ != null)
               {
                  API.client.requestDamageMapFlag(_loc5_);
               }
            }
            else if(Config.openPetAttack)
            {
               PetSkill.triggerSkill(skillId,this.pet.objectId,effectPos,direction,this.target);
            }
         }
         else if(this.target is Character && Config.openPetAttack)
         {
            if(SkillDataTool.getSkillTarget(skillId) == 1)
            {
               PetSkill.checkAndTakePlayerDamage(petAttackInfo,character.objectId,this.pet.objectId,skillId,direction,this.target);
            }
            else
            {
               PetSkill.checkAndTakePlayerDamage(petAttackInfo,character.objectId,this.pet.objectId,skillId,direction);
            }
         }
      }
      
      protected function ballMoveHandler(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc2_:int = speed * param1 / 1000 * (direction == Direction.LEFT ? -1 : 1);
         if(_loc2_ > 0 && ball.x >= this.target.x || _loc2_ < 0 && ball.x <= this.target.x)
         {
            _movie.removeChild(ball);
         }
         else
         {
            ball.x += _loc2_;
            _loc3_ = this.getTargetPos().y - ball.y;
            ball.y += _loc3_ / 3;
         }
      }
      
      override public function tick(param1:int) : void
      {
         if(!this.pet || !this.target)
         {
            this.onEffectRemove();
            return;
         }
         this.pastTime += param1;
         if(Boolean(effect) && _movie.contains(effect))
         {
            effect.tick(param1);
            if(!this.isFired && this.canBallAppear)
            {
               this.isFired = true;
               ball = createPetBall();
               ball.scaleX = direction == Direction.LEFT ? 1 : -1;
               ball.x = ballFrom.x;
               ball.y = ballFrom.y;
               _movie.addChild(ball);
            }
            if(effect.actionEnd())
            {
               effect.stop();
               _movie.removeChild(effect);
            }
         }
         if(Boolean(ball) && _movie.contains(ball))
         {
            ball.tick(param1);
            this.ballMoveHandler(param1);
         }
         if(_movie.numChildren < 1 || Boolean(this.hitAfter) && Boolean(this.hitAfter > this.pastTime))
         {
            this.onEffectRemove();
         }
      }
   }
}

