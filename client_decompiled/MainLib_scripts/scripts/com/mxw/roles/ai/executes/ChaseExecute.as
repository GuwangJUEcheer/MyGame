package com.mxw.roles.ai.executes
{
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.AIParameter;
   import com.mxw.roles.enums.MobAction;
   import flash.geom.Point;
   
   public class ChaseExecute
   {
      
      private static var _instance:ChaseExecute;
      
      public function ChaseExecute()
      {
         super();
      }
      
      public static function getInstance() : ChaseExecute
      {
         if(_instance == null)
         {
            _instance = new ChaseExecute();
         }
         return _instance;
      }
      
      public function MoveChaseLogic(param1:Point, param2:Monster) : Array
      {
         var _loc3_:Array = new Array();
         _loc3_[0] = new Object();
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc6_:Boolean = true;
         if(Math.abs(param2.x - param1.x) < 20)
         {
            _loc5_ = 0;
         }
         else if(param1.x > param2.x)
         {
            _loc5_ = 1;
         }
         else
         {
            if(param1.x >= param2.x)
            {
               throw new Error("未知错误");
            }
            _loc5_ = -1;
         }
         _loc3_[0]["angroAtPlayer"] = _loc6_;
         if(_loc5_ != 0)
         {
            _loc3_[0]["direction"] = _loc5_ > 0 ? Direction.RIGHT : Direction.LEFT;
            _loc3_[0]["x"] = _loc5_ > 0 ? param2.walkSpeed : -param2.walkSpeed;
            _loc3_[0]["movementAction"] = MobAction.move;
            if(_loc4_)
            {
               _loc3_[0]["y"] = -param2.jumpSpeed * AIParameter.MONSTER_JUMP_PERCENT;
               _loc3_[0]["movementAction"] = MobAction.jump;
               _loc3_[0]["isJumping"] = true;
            }
         }
         else
         {
            _loc3_[0]["x"] = 0;
            _loc3_[0]["movementAction"] = MobAction.stand;
         }
         return _loc3_;
      }
      
      public function FlyChaseLogic(param1:Point, param2:Monster) : Object
      {
         return null;
      }
   }
}

