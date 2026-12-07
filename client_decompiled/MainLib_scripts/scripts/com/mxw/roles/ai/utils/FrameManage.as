package com.mxw.roles.ai.utils
{
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.enums.MobAction;
   import flash.geom.Point;
   
   public class FrameManage
   {
      
      public function FrameManage()
      {
         super();
      }
      
      public static function AddFrame_Move_HaveVelocity(param1:int, param2:Point, param3:Array = null, param4:int = 0) : Object
      {
         var _loc5_:Object = new Object();
         _loc5_.x = param2.x;
         _loc5_.y = param2.y;
         _loc5_.movementAction = MobAction.move;
         _loc5_.direction = param1;
         if(param3 != null)
         {
            param3[param4] = _loc5_;
            return param3;
         }
         return _loc5_;
      }
      
      public static function AddFrame_Stand(param1:int, param2:Array = null, param3:int = 0) : Object
      {
         var _loc4_:Object = new Object();
         _loc4_.direction = param1;
         _loc4_.x = 0;
         _loc4_.y = 0;
         _loc4_.movementAction = MobAction.stand;
         if(param2 != null)
         {
            param2[param3] = _loc4_;
            return param2;
         }
         return _loc4_;
      }
      
      public static function AddFrame_Attack(param1:int, param2:SkillInfo, param3:int, param4:Array = null, param5:int = 0, param6:int = -1) : Object
      {
         var _loc7_:Object = new Object();
         _loc7_.direction = param3;
         _loc7_.isAttack = true;
         _loc7_.movementAction = param1;
         _loc7_.skillInfo = param2;
         _loc7_.index = param6;
         if(param4 != null)
         {
            param4[param5] = _loc7_;
            return param4;
         }
         return _loc7_;
      }
      
      public static function AddFrame_MoveBack(param1:int, param2:Point, param3:Array = null, param4:int = 0) : Object
      {
         var _loc5_:Object = new Object();
         _loc5_.x = param2.x;
         _loc5_.y = param2.y;
         _loc5_.movementAction = MobAction.move;
         _loc5_.direction = param1;
         _loc5_.angroAtPlayer = false;
         if(param3 != null)
         {
            param3[param4] = _loc5_;
            return param3;
         }
         return _loc5_;
      }
   }
}

