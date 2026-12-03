package com.mxw.roles.enums
{
   public class MovementStatus
   {
      
      public static var WALK_RIGHT:int = 2;
      
      public static var WALK_LEFT:int = 3;
      
      public static var STAND_RIGHT:int = 4;
      
      public static var STAND_LEFT:int = 5;
      
      public static var JUMP_RIGHT:int = 6;
      
      public static var JUMP_LEFT:int = 7;
      
      public static var ATTACK_RIGHT:int = 8;
      
      public static var ATTACK_LEFT:int = 9;
      
      public static var CRAWL_RIGHT:int = 10;
      
      public static var CRAWL_LEFT:int = 11;
      
      public static var LADDER_RIGHT:int = 14;
      
      public static var LADDER_LEFT:int = 15;
      
      public static var ROPE_RIGHT:int = 16;
      
      public static var ROPE_LEFT:int = 17;
      
      public static var DIE_RIGHT:int = 18;
      
      public static var DIE_LEFT:int = 19;
      
      public function MovementStatus()
      {
         super();
      }
      
      public static function getStatus(param1:int, param2:int) : int
      {
         return (param1 << 1) + param2;
      }
      
      public static function getDirection(param1:int) : int
      {
         return param1 & 1;
      }
      
      public static function getMovementAction(param1:int) : int
      {
         return param1 >> 1;
      }
   }
}

