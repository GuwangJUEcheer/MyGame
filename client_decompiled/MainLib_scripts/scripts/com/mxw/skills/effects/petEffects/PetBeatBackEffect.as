package com.mxw.skills.effects.petEffects
{
   import com.mxw.common.API;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.roles.Invalidation;
   import com.mxw.roles.Monster;
   import com.mxw.roles.Pet;
   import com.mxw.skills.effects.AbstractSkillEffect;
   import com.mxw.skills.effects.EffectHandler;
   import flash.display.MovieClip;
   
   public class PetBeatBackEffect extends AbstractSkillEffect
   {
      
      private var pet:Pet;
      
      private var isTriggered:Boolean = true;
      
      private var helper:Object;
      
      protected var totalTime:int = 250;
      
      protected var pastTime:int = 0;
      
      public function PetBeatBackEffect(param1:PetAttackInfo)
      {
         this.helper = API.world.map.data.helper;
         super();
         this.character = null;
         this.pet = API.petHandler.getPet(param1.petUid);
         if(!this.pet)
         {
            return;
         }
         this.petAttackInfo = param1;
         this.direction = param1.direction;
         if(param1.charId != API.player.objectId)
         {
            if(param1.players.indexOf(API.player.objectId) != -1)
            {
               character = API.player;
            }
         }
         _movie = new MovieClip();
      }
      
      override public function tick(param1:int) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Monster = null;
         if(!this.isTriggered || !this.pet)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         this.pastTime += param1;
         var _loc2_:int = speed * param1 / this.totalTime;
         if(Boolean(character) && speed > 0)
         {
            _loc3_ = this.helper.getRushPositionInfo(this.pet.getPosition(),character.currFoothold,direction,_loc2_);
            if(_loc3_)
            {
               character.setFoothold(_loc3_.foothold,_loc3_.position);
               character.invalidate(Invalidation.POSITION);
            }
         }
         else if(petAttackInfo.charId == API.player.objectId)
         {
            if(petAttackInfo.mobs.length > 0)
            {
               for each(_loc4_ in petAttackInfo.mobs)
               {
                  _loc5_ = API.monsterHandler.monsters[_loc4_];
                  if(_loc5_)
                  {
                     _loc3_ = this.helper.getRushPositionInfo(_loc5_.getPosition(),_loc5_.currFoothold,direction,_loc2_);
                     if(_loc3_)
                     {
                        _loc5_.setFoothold(_loc3_.foothold,_loc3_.position);
                     }
                  }
               }
            }
         }
         speed -= param1;
         if(speed < 0)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
   }
}

