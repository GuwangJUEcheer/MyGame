package com.mxw.roles.ai.executes
{
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.utils.DirectionManage;
   import com.mxw.roles.ai.utils.FrameManage;
   import flash.geom.Point;
   
   public class FreeExecute
   {
      
      private static var _instance:FreeExecute;
      
      public function FreeExecute()
      {
         super();
      }
      
      public static function getInstance() : FreeExecute
      {
         if(_instance == null)
         {
            _instance = new FreeExecute();
         }
         return _instance;
      }
      
      public function MoveFreeLogic(param1:Monster, param2:int = 0) : Array
      {
         var _loc5_:int = 0;
         var _loc3_:Array = new Array();
         var _loc4_:Boolean = false;
         if(param1.leftBlock)
         {
            _loc5_ = 1;
         }
         else if(param1.rightBlock)
         {
            _loc5_ = -1;
         }
         else
         {
            _loc5_ = DirectionManage.getBirthDirection(param1);
         }
         var _loc6_:Object = FrameManage.AddFrame_Move_HaveVelocity(_loc5_ > 0 ? Direction.RIGHT : Direction.LEFT,new Point(_loc5_ > 0 ? param1.walkSpeed : -param1.walkSpeed,0));
         var _loc7_:Object = FrameManage.AddFrame_Stand(_loc5_ > 0 ? Direction.RIGHT : Direction.LEFT);
         var _loc8_:int = Math.floor(Math.random() * 80) + 20;
         var _loc9_:uint = _loc4_ ? 1 : 0;
         var _loc10_:int = param1.mobInfo.walkRate;
         if(Math.random() > _loc10_ / 100)
         {
            while(_loc9_ < _loc8_)
            {
               _loc3_[_loc9_] = _loc7_;
               delete _loc3_[_loc9_]["direction"];
               _loc9_++;
            }
         }
         else
         {
            while(_loc9_ < _loc8_)
            {
               _loc3_[_loc9_] = _loc6_;
               _loc9_++;
            }
         }
         return _loc3_;
      }
   }
}

