package com.mxw.roles.ai.executes
{
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.AIParameter;
   import com.mxw.roles.ai.utils.DirectionManage;
   import com.mxw.roles.ai.utils.FrameManage;
   import flash.geom.Point;
   
   public class AngroExecute
   {
      
      private static var _instance:AngroExecute;
      
      public function AngroExecute()
      {
         super();
      }
      
      public static function getInstance() : AngroExecute
      {
         if(_instance == null)
         {
            _instance = new AngroExecute();
         }
         return _instance;
      }
      
      public function FlyGetAngroLogic(param1:Point, param2:Monster) : Array
      {
         return null;
      }
      
      public function MoveGetAngroLogic(param1:Point, param2:Monster, param3:int) : Array
      {
         var _loc4_:Array = new Array();
         _loc4_[0] = new Object();
         var _loc5_:int = 0;
         if(param3 == 0)
         {
            if(param2.direction == Direction.RIGHT)
            {
               if(param2.x > param1.x)
               {
                  if(param2.x - param1.x >= AIParameter.MONSTER_SWING_RANGE)
                  {
                     _loc5_ = -1;
                  }
                  else
                  {
                     _loc5_ = 1;
                     if(param2.rightBlock)
                     {
                        _loc5_ = -1;
                     }
                  }
               }
               else
               {
                  _loc5_ = 1;
                  if(param2.rightBlock)
                  {
                     param3 = DirectionManage.getBirthDirection(param2);
                     return [FrameManage.AddFrame_MoveBack(param3 > 0 ? Direction.RIGHT : Direction.LEFT,new Point(param2.walkSpeed * 2 * param3))];
                  }
               }
            }
            else if(param2.x < param1.x)
            {
               if(param1.x - param2.x >= AIParameter.MONSTER_SWING_RANGE)
               {
                  _loc5_ = 1;
               }
               else
               {
                  _loc5_ = -1;
                  if(param2.leftBlock)
                  {
                     _loc5_ = 1;
                  }
               }
            }
            else
            {
               _loc5_ = -1;
               if(param2.leftBlock)
               {
                  param3 = DirectionManage.getBirthDirection(param2);
                  return [FrameManage.AddFrame_MoveBack(param3 > 0 ? Direction.RIGHT : Direction.LEFT,new Point(param2.walkSpeed * 2 * param3))];
               }
            }
         }
         else
         {
            _loc5_ = param3;
         }
         var _loc6_:int = _loc5_ > 0 ? Direction.RIGHT : Direction.LEFT;
         var _loc7_:int = _loc5_ > 0 ? int(param2.walkSpeed) : int(-param2.walkSpeed);
         FrameManage.AddFrame_Move_HaveVelocity(_loc6_,new Point(_loc7_),_loc4_,0);
         return _loc4_;
      }
   }
}

