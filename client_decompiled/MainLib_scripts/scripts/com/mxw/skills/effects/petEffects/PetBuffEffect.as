package com.mxw.skills.effects.petEffects
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.skills.PetSkill;
   import com.mxw.skills.effects.AbstractSkillEffect;
   import com.mxw.skills.effects.EffectHandler;
   import flash.display.MovieClip;
   import flash.geom.Point;
   
   public class PetBuffEffect extends AbstractSkillEffect
   {
      
      protected var affectedRoles:Array = [];
      
      protected var affectedEffects:Array = [];
      
      protected var isDone:Boolean = false;
      
      protected var pastTime:int = 0;
      
      public function PetBuffEffect(param1:PetAttackInfo)
      {
         super();
         this.petAttackInfo = param1;
         this.skillId = param1.skillId;
         this.skillLevel = param1.skillLevel;
         this.direction = param1.direction;
         this.effectPos = new Point(param1.skillPos_x,param1.skillPos_y);
         _movie = new MovieClip();
         effect = createPetEffect();
         this.createAffectedEffects();
         if(effect != null)
         {
            effect.x = effectPos.x;
            effect.y = effectPos.y;
            effect.scaleX = direction == Direction.LEFT ? 1 : -1;
            _movie.addChild(effect);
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
         for each(_loc1_ in petAttackInfo.players)
         {
            _loc2_ = API.characterHandler.getCharacter(_loc1_);
            if(_loc2_)
            {
               this.affectedRoles.push(_loc2_);
               this.affectedEffects.push(createPetAffectedEffect());
            }
         }
         for each(_loc1_ in petAttackInfo.mobs)
         {
            _loc2_ = API.monsterHandler.monsters[_loc1_];
            if(_loc2_)
            {
               this.affectedRoles.push(_loc2_);
               this.affectedEffects.push(createPetAffectedEffect());
            }
         }
      }
      
      protected function doSth() : void
      {
         var _loc1_:Array = null;
         var _loc2_:* = undefined;
         if(this.affectedRoles.indexOf(API.player) != -1)
         {
            PetSkill.sendBeBuffMsg(skillId,petAttackInfo.skillLevel,petAttackInfo.petUid,petAttackInfo.charId);
         }
         if(petAttackInfo.charId == API.player.objectId)
         {
            _loc1_ = [];
            for each(_loc2_ in this.affectedRoles)
            {
               if(_loc2_ is Monster)
               {
                  _loc1_.push(_loc2_);
               }
            }
            if(_loc1_.length > 0)
            {
               PetSkill.sendBuffMonstersMsg(skillId,skillLevel,petAttackInfo.charId,petAttackInfo.petUid,_loc1_);
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:FrameQueueAnimation = null;
         var _loc3_:int = 0;
         var _loc4_:AbstractLifeObject = null;
         this.pastTime += param1;
         if(Boolean(effect) && _movie.contains(effect))
         {
            effect.tick(param1);
            effect.x = petAttackInfo.skillPos_x;
            effect.y = petAttackInfo.skillPos_y;
            if(effect.actionEnd())
            {
               _movie.removeChild(effect);
               if(this.affectedEffects.length > 0)
               {
                  for each(_loc2_ in this.affectedEffects)
                  {
                     _movie.addChild(_loc2_);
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
         if(this.canDoSth() && !this.isDone)
         {
            this.isDone = true;
            this.doSth();
         }
         if(_movie.numChildren < 1)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
      }
   }
}

