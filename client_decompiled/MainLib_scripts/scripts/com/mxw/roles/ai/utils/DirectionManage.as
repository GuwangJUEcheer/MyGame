package com.mxw.roles.ai.utils
{
   import com.mxw.roles.Monster;
   
   public class DirectionManage
   {
      
      public function DirectionManage()
      {
         super();
      }
      
      public static function getBirthDirection(param1:Monster) : int
      {
         if(param1.x < param1.birthPoint.x)
         {
            return 1;
         }
         return -1;
      }
      
      public static function GetRandomDirection(param1:int = 0, param2:Number = 0.5) : int
      {
         var _loc3_:int = 0;
         if(param1 > 0)
         {
            _loc3_ = 1;
         }
         else if(param1 < 0)
         {
            _loc3_ = -1;
         }
         else
         {
            _loc3_ = Math.random() > param2 ? -1 : 1;
         }
         return _loc3_;
      }
   }
}

