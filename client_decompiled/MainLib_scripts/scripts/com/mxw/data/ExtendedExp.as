package com.mxw.data
{
   public class ExtendedExp
   {
      
      private static const LAST_TABLE_LEVEL:int = 120;
      
      private static const GROWTH_PER_LEVEL:Number = 1.04;
      
      public function ExtendedExp()
      {
         super();
      }
      
      public static function beyond(param1:int, param2:Number) : Number
      {
         var _loc3_:Number = param2;
         var _loc4_:int = LAST_TABLE_LEVEL + 1;
         while(_loc4_ <= param1)
         {
            _loc3_ = Math.floor(_loc3_ * GROWTH_PER_LEVEL);
            _loc4_++;
         }
         return _loc3_;
      }
   }
}

