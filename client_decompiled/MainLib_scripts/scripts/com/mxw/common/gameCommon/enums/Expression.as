package com.mxw.common.gameCommon.enums
{
   import flash.utils.describeType;
   
   public class Expression
   {
      
      public static const defaultExp:int = 0;
      
      public static const angry:int = 1;
      
      public static const bangle:int = 2;
      
      public static const bewildered:int = 3;
      
      public static const blaze:int = 4;
      
      public static const blink:int = 5;
      
      public static const bowing:int = 6;
      
      public static const cheers:int = 7;
      
      public static const chu:int = 8;
      
      public static const cry:int = 9;
      
      public static const dam:int = 10;
      
      public static const despair:int = 11;
      
      public static const glitter:int = 12;
      
      public static const hit:int = 13;
      
      public static const love:int = 14;
      
      public static const oops:int = 15;
      
      public static const pain:int = 16;
      
      public static const setback:int = 17;
      
      public static const shine:int = 18;
      
      public static const smile:int = 19;
      
      public static const stunned:int = 20;
      
      public static const troubled:int = 21;
      
      public static const vomit:int = 22;
      
      public static const wickedness:int = 23;
      
      public static const wink:int = 24;
      
      public function Expression()
      {
         super();
      }
      
      public static function getExpressionName(param1:int) : String
      {
         var _loc4_:String = null;
         var _loc2_:XML = describeType(Expression);
         var _loc3_:XMLList = _loc2_.constant.@name;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length())
         {
            _loc4_ = _loc3_[_loc5_].toString();
            if(Expression[_loc4_] == param1)
            {
               return _loc4_;
            }
            _loc5_++;
         }
         return null;
      }
   }
}

