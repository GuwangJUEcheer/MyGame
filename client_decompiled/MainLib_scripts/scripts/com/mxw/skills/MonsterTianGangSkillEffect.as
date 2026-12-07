package com.mxw.skills
{
   import com.mxw.common.API;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.MonsterAttackEffect;
   
   public class MonsterTianGangSkillEffect extends MonsterAttackEffect
   {
      
      private var j:int = 0;
      
      public function MonsterTianGangSkillEffect(param1:MonsterAttackInfo)
      {
         super(param1);
         if(param1.players.indexOf(API.player.objectId) != -1)
         {
            target = API.player;
         }
         else
         {
            target = null;
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(!monster)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         pastedTime += param1;
         tickEffect(param1);
         if(target == null)
         {
            if(_movie.numChildren < 1)
            {
               EffectHandler.getInstance().remove(this);
            }
            return;
         }
         ++this.j;
         if(this.j < 2)
         {
            if(target.movementAction != MovementAction.DIE)
            {
               _loc4_ = Math.abs(target.x - monster.x);
               if(_loc4_ < 50)
               {
                  _loc3_ = 200;
                  _loc2_ = 1200;
               }
               else if(_loc4_ < 100)
               {
                  _loc3_ = 600;
                  _loc2_ = 1000;
               }
               else
               {
                  _loc3_ = 1000;
                  _loc2_ = 800;
               }
               target.movementAction = MovementAction.JUMP;
               target.setVelocity({
                  "x":(target.x > monster.x ? _loc3_ : -_loc3_),
                  "y":-_loc2_
               });
               target.currFoothold = null;
               target.grounded = target.landed = false;
               (target as Character).stopPathFind();
            }
         }
         else if(_movie.numChildren < 1)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
   }
}

