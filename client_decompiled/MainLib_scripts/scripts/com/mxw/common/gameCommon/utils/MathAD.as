package com.mxw.common.gameCommon.utils
{
   public class MathAD
   {
      
      public static const RADIAN_TO_DEGREE:Number = 57.2958;
      
      public static const DEGREE_To_RADIAN:Number = 0.0174533;
      
      public function MathAD()
      {
         super();
      }
      
      public static function solveQuadratic(param1:Number, param2:Number, param3:Number) : Array
      {
         var _loc4_:* = undefined;
         _loc4_ = param2 * param2 - 4 * param1 * param3;
         if(_loc4_ == 0)
         {
            return [NaN,NaN];
         }
         _loc4_ = Math.sqrt(_loc4_);
         return [(-param2 + _loc4_) / (2 * param1),(-param2 - _loc4_) / (2 * param1)];
      }
      
      public static function rnd(param1:int, param2:int) : int
      {
         return Math.floor(Math.random() * (param2 - param1 + 1)) + param1;
      }
      
      public static function mod(param1:int, param2:int) : int
      {
         var _loc3_:* = undefined;
         _loc3_ = param1 % param2;
         return _loc3_ >= 0 ? int(_loc3_) : int(_loc3_ + param2);
      }
      
      public static function cap(param1:Number, param2:Number) : Number
      {
         if(param1 > 0)
         {
            return Math.min(param1,param2);
         }
         if(param1 < 0)
         {
            return -Math.min(Math.abs(param1),param2);
         }
         return param1;
      }
      
      public static function fixToRange(param1:Number, param2:Number, param3:Number) : Number
      {
         return Math.max(Math.min(param1,param3),param2);
      }
      
      public static function isInRange(param1:Number, param2:Number, param3:Number) : Boolean
      {
         return param1 <= param3 && param1 >= param2;
      }
      
      public static function getPercentInc(param1:Number, param2:int) : Number
      {
         return param1 * (100 + param2) / 100;
      }
      
      private static function decBinLen(param1:uint) : uint
      {
         var _loc2_:uint = 0;
         var _loc3_:* = undefined;
         _loc2_ = 0;
         _loc3_ = true;
         if(param1 != 0)
         {
            _loc2_ = 1;
            while(_loc3_)
            {
               if(param1 >> _loc2_ == 0)
               {
                  _loc3_ = false;
               }
            }
         }
         return _loc2_++;
      }
      
      public static function dec2bin(param1:uint) : String
      {
         var _loc2_:String = null;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         _loc2_ = "";
         _loc3_ = decBinLen(param1);
         if(_loc3_ % 4 > 0)
         {
            while(_loc3_++ % 4 > 0)
            {
            }
         }
         _loc4_ = 0;
         while(_loc4_++ < _loc3_)
         {
            _loc2_ += String((param1 & 1 << _loc3_-- >> _loc4_) >> _loc3_-- - _loc4_);
         }
         return _loc2_;
      }
      
      public static function formatDecimals(param1:Number, param2:uint) : String
      {
         var _loc3_:Number = NaN;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:Number = NaN;
         var _loc10_:int = 0;
         _loc3_ = Math.pow(10,param2);
         _loc4_ = String(Math.round(param1 * _loc3_) / _loc3_);
         _loc6_ = 0;
         while(_loc6_ < _loc4_.length)
         {
            if(_loc4_.charAt(_loc6_) == ".")
            {
               _loc5_ = _loc6_;
            }
            _loc6_++;
         }
         _loc7_ = _loc4_;
         _loc8_ = _loc4_.substr(_loc5_ + 1,_loc4_.length);
         _loc9_ = param2 - _loc8_.length;
         if(_loc8_.length < param2 && _loc5_ > 0)
         {
            _loc10_ = 0;
            while(_loc10_ < _loc9_)
            {
               _loc7_ += "0";
               _loc10_++;
            }
         }
         return _loc7_;
      }
      
      public static function getAngle(param1:Number, param2:Number, param3:Number, param4:Number) : Number
      {
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         _loc5_ = param3 - param1;
         _loc6_ = param2 - param4;
         if(_loc5_ < 0)
         {
            return Math.atan(_loc6_ / _loc5_) + Math.PI;
         }
         if(_loc5_ > 0)
         {
            return Math.atan(_loc6_ / _loc5_);
         }
         if(_loc6_ > 0)
         {
            return Math.PI / 2;
         }
         if(_loc6_ < 0)
         {
            return Math.PI + Math.PI / 2;
         }
         return 0;
      }
   }
}

