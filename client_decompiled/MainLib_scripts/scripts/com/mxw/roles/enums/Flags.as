package com.mxw.roles.enums
{
   public class Flags
   {
      
      public function Flags()
      {
         super();
      }
      
      public static function int2flags(param1:int) : Object
      {
         return {
            "climbing":Boolean(param1 & 1),
            "grounded":Boolean(param1 & 2),
            "downJumping":Boolean(param1 & 4)
         };
      }
      
      public static function flags2int(param1:Boolean, param2:Boolean, param3:Boolean) : int
      {
         return int(int(param1) + (int(param2) << 1) + (int(param3) << 2));
      }
   }
}

