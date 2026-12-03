package com.mxw.common.gameCommon.utils
{
   import com.mxw.common.gameCommon.enums.Direction;
   import flash.geom.Rectangle;
   
   public class GeomUtil
   {
      
      public function GeomUtil()
      {
         super();
      }
      
      public static function copyRectangle(param1:Rectangle, param2:Rectangle, param3:Boolean = false) : void
      {
         if(!param3)
         {
            param1.x = param2.x;
            param1.y = param2.y;
            param1.right = param2.right;
            param1.bottom = param2.bottom;
         }
         else
         {
            param1.x = -param2.right;
            param1.y = param2.y;
            param1.right = -param2.x;
            param1.bottom = param2.bottom;
         }
      }
      
      public static function segmentsHit(param1:Number, param2:Number, param3:Number, param4:Number) : Boolean
      {
         if(param1 > param3 && param1 < param4 || param2 > param3 && param2 < param4)
         {
            return true;
         }
         return false;
      }
      
      public static function rectangleHit(param1:Rectangle, param2:Rectangle) : Boolean
      {
         return param1.intersects(param2);
      }
      
      public static function getDistance(param1:Number, param2:Number, param3:Number, param4:Number) : Number
      {
         return Math.sqrt(Math.pow(param1 - param3,2) + Math.pow(param2 - param4,2));
      }
      
      public static function getRectangleDirection(param1:Rectangle, param2:Rectangle) : int
      {
         var _loc3_:int = 0;
         if(Boolean(param1) && Boolean(param2))
         {
            _loc3_ = Direction.LEFT;
            if(param1.left + param1.right < param2.left + param2.right)
            {
               _loc3_ = Direction.RIGHT;
            }
            return _loc3_;
         }
         return Direction.LEFT;
      }
   }
}

