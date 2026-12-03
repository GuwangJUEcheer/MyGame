package com.mxw.common.gameCommon.enums
{
   public class Direction
   {
      
      public static var RIGHT:int = 0;
      
      public static var LEFT:int = 1;
      
      public static var DOWN:int = 2;
      
      public static var UP:int = 3;
      
      public function Direction()
      {
         super();
      }
      
      public static function getAnotherDirection(param1:int) : int
      {
         return param1 == Direction.LEFT ? Direction.RIGHT : Direction.LEFT;
      }
   }
}

