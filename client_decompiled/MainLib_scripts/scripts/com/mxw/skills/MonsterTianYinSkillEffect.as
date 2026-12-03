package com.mxw.skills
{
   import com.mxw.common.API;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.roles.Character;
   import com.mxw.roles.controllers.KeyController;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.MonsterAttackEffect;
   import flash.geom.Point;
   
   public class MonsterTianYinSkillEffect extends MonsterAttackEffect
   {
      
      private var j:int = 0;
      
      private var tgtPos:Point;
      
      private var flySpeed:Number = 24;
      
      public function MonsterTianYinSkillEffect(param1:MonsterAttackInfo)
      {
         super(param1);
         if(param1.players.indexOf(API.player.objectId) != -1)
         {
            target = API.player;
            this.tgtPos = new Point(target.x > monster.x ? this.getMapPosX(monster.x + 30) : this.getMapPosX(monster.x - 30),monster.y - 10);
         }
         else
         {
            target = null;
         }
      }
      
      private function getDistanceSq(param1:Number, param2:Number) : Number
      {
         return (param2 - param1) * (param2 - param1);
      }
      
      private function getMapPosX(param1:Number) : Number
      {
         var _loc2_:Number = Number(API.map.data.maxX);
         var _loc3_:Number = Number(API.map.data.minX);
         return Math.max(_loc3_,Math.min(_loc2_,param1));
      }
      
      override public function tick(param1:int) : void
      {
         var _loc7_:Number = NaN;
         var _loc8_:int = 0;
         if(!monster)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         pastedTime += param1;
         tickEffect(param1);
         if(target == null || target.isDie)
         {
            if(_movie.numChildren < 1)
            {
               EffectHandler.getInstance().remove(this);
            }
            return;
         }
         ++this.j;
         var _loc2_:Character = target as Character;
         var _loc3_:Number = this.getDistanceSq(target.x,this.tgtPos.x);
         var _loc4_:Number = this.getDistanceSq(target.y,this.tgtPos.y);
         var _loc5_:Boolean = _loc3_ <= this.flySpeed * this.flySpeed * 2;
         var _loc6_:Boolean = _loc4_ <= this.flySpeed * this.flySpeed * 2;
         if(this.j < 2)
         {
            (_loc2_.controller as KeyController).setDirInControl(false,"tianyin");
            target.movementAction = MovementAction.JUMP;
            (target as Character).stopPathFind();
         }
         if(!_loc5_)
         {
            _loc7_ = this.tgtPos.x - target.x;
            _loc8_ = _loc7_ > 0 ? 1 : -1;
            target.setPosition({"x":target.x + this.flySpeed * _loc8_});
         }
         if(_loc6_)
         {
            if(_loc5_)
            {
               target.setMovementAction(MovementAction.JUMP);
               target.isApplyVelocity = true;
               if(_movie.numChildren < 1)
               {
                  _loc2_.grounded = _loc2_.landed = false;
                  _loc2_.currFoothold = null;
                  (_loc2_.controller as KeyController).setDirInControl(true,"tianyin");
                  EffectHandler.getInstance().remove(this);
               }
            }
         }
         else
         {
            _loc7_ = this.tgtPos.y - target.y;
            _loc8_ = _loc7_ > 0 ? 1 : -1;
            target.setPosition({"y":target.y + this.flySpeed * _loc8_ - 10});
         }
      }
   }
}

