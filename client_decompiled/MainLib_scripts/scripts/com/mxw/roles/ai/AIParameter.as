package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   
   public class AIParameter
   {
      
      public static const MONSTER_JUMP_PERCENT:Number = 1;
      
      public function AIParameter()
      {
         super();
      }
      
      public static function isInChaseArea(param1:Monster, param2:AbstractLifeObject) : Boolean
      {
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc3_:int = param1.mobInfo.areaChase * 100;
         if(_loc3_ == 0)
         {
            return isInPetrolArea(param1,param2);
         }
         _loc4_ = param1.mobInfo.areaChaseY;
         if(_loc4_ != 0)
         {
            if(_loc4_ > 0)
            {
               _loc6_ = param1.birthPoint.y <= param2.y + 10 && _loc4_ + param1.birthPoint.y > param2.y;
            }
            else
            {
               _loc6_ = param1.birthPoint.y >= param2.y - 10 && _loc4_ + param1.birthPoint.y < param2.y;
            }
         }
         else
         {
            _loc6_ = Math.abs(param2.y - param1.birthPoint.y) < _loc3_ / 2;
         }
         _loc5_ = Math.abs(param2.x - param1.birthPoint.x) < _loc3_;
         return (_loc5_) && _loc6_;
      }
      
      public static function isInAngroArea(param1:Monster) : Boolean
      {
         return Math.abs(param1.y - API.player.y) < 200;
      }
      
      public static function getDistanceFromBirthPoint(param1:Monster) : int
      {
         return int(GeomUtil.getDistance(param1.x,param1.y,param1.birthPoint.x,param1.birthPoint.y));
      }
      
      public static function get MONSTER_SWING_RANGE() : Number
      {
         return MathAD.rnd(100,200);
      }
      
      public static function isWithinPetrolArea(param1:Monster) : Boolean
      {
         var _loc2_:int = param1.mobInfo.area * 100;
         return Math.abs(param1.x - param1.birthPoint.x) < _loc2_ - 200;
      }
      
      public static function isInPetrolArea(param1:Monster, param2:AbstractLifeObject) : Boolean
      {
         var _loc6_:Boolean = false;
         if(param1.isPetMonster)
         {
            return true;
         }
         var _loc3_:int = param1.mobInfo.area * 100;
         var _loc4_:int = param1.mobInfo.areaY;
         if(_loc4_ != 0)
         {
            if(_loc4_ > 0)
            {
               _loc6_ = param1.birthPoint.y <= param2.y + 10 && _loc4_ + param1.birthPoint.y > param2.y;
            }
            else
            {
               _loc6_ = param1.birthPoint.y >= param2.y - 10 && _loc4_ + param1.birthPoint.y < param2.y;
            }
         }
         else
         {
            _loc6_ = Math.abs(param2.y - param1.birthPoint.y) < _loc3_ / 2;
         }
         var _loc5_:Boolean = Math.abs(param2.x - param1.birthPoint.x) < _loc3_;
         return (_loc5_) && _loc6_;
      }
      
      public static function isArrivedAtBirthPt(param1:Monster) : Boolean
      {
         return Math.abs(param1.x - param1.birthPoint.x) < 20;
      }
   }
}

