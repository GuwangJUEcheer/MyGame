package com.mxw.skills.effects
{
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.geom.Point;
   
   public class AbstractThrowSkillEffect extends AbstractCloseAttackEffect
   {
      
      private var i:int = 0;
      
      protected var isFired:Boolean = false;
      
      public function AbstractThrowSkillEffect(param1:PlayerAttackInfo)
      {
         super(param1);
         if(!valid)
         {
            return;
         }
         if(!character)
         {
            return;
         }
         ballFrom = new Point(character.x,character.y - 30);
         ballFrom.x += 50 * (direction == Direction.RIGHT ? 1 : -1);
         if(!effect)
         {
            ball = createBall();
            ball.x = ballFrom.x;
            ball.y = ballFrom.y;
            ball.scaleX = direction == Direction.LEFT ? 1 : -1;
            if(!isHideEffect)
            {
               _movie.addChild(ball);
            }
            var _loc3_:int = int(eNumChildren + 1);
            eNumChildren = _loc3_;
            ball.alpha = 0.1;
         }
      }
      
      override protected function canApplayDamage() : Boolean
      {
         return false;
      }
      
      protected function canBallAppear() : Boolean
      {
         var _loc1_:int = SkillDataTool.getBallAfter(skillId);
         if(_loc1_ == 0)
         {
            return effect.actionEnd();
         }
         return pastTime > _loc1_;
      }
      
      protected function getTargetPos() : Point
      {
         return new Point(target.x,target.y - 30);
      }
      
      protected function ballMoveHandler(param1:int) : void
      {
         var _loc3_:int = 0;
         if(this.i < 5)
         {
            ball.alpha += 0.2;
            ++this.i;
         }
         var _loc2_:int = speed * param1 / 1000 * (direction == Direction.LEFT ? -1 : 1);
         if(_loc2_ > 0 && ball.x >= target.x || _loc2_ < 0 && ball.x <= target.x || target.isHitAway)
         {
            applyDamages();
            if(_movie.contains(ball))
            {
               _movie.removeChild(ball);
            }
            var _loc5_:int = int(eNumChildren - 1);
            eNumChildren = _loc5_;
            ball = null;
         }
         else
         {
            ball.x += _loc2_;
            _loc3_ = this.getTargetPos().y - ball.y;
            ball.y += _loc3_ / 10;
         }
      }
      
      override public function tick(param1:int) : void
      {
         super.tick(param1);
         if(!valid)
         {
            return;
         }
         if(effect)
         {
            if(Boolean(target) && !this.isFired && this.canBallAppear())
            {
               this.isFired = true;
               ball = createBall();
               ball.scaleX = direction == Direction.LEFT ? 1 : -1;
               ball.x = ballFrom.x;
               ball.y = ballFrom.y;
               ball.alpha = 0.1;
               if(!isHideEffect)
               {
                  _movie.addChild(ball);
               }
               var _loc3_:int = int(eNumChildren + 1);
               eNumChildren = _loc3_;
            }
         }
         if(Boolean(target) && Boolean(ball))
         {
            ball.tick(param1);
            this.ballMoveHandler(param1);
         }
      }
   }
}

