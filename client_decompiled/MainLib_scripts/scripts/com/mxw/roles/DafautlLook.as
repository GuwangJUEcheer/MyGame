package com.mxw.roles
{
   import com.mxw.common.gameCommon.enums.Expression;
   
   public class DafautlLook
   {
      
      public static var coat:int = 1040002;
      
      public static var pants:int = 1060002;
      
      public static var weapon:int = 1302000;
      
      public static var expression:int = Expression.defaultExp;
      
      public function DafautlLook()
      {
         super();
      }
      
      public static function getDefaultLook() : Object
      {
         return {
            "coat":coat,
            "pants":pants,
            "expression":expression
         };
      }
   }
}

