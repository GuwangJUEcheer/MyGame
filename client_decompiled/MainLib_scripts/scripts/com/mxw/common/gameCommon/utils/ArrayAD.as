package com.mxw.common.gameCommon.utils
{
   public class ArrayAD
   {
      
      public function ArrayAD()
      {
         super();
      }
      
      public static function addToArrayAt(param1:Array, param2:Array, param3:int = 0) : void
      {
         if(param2 == null)
         {
            return;
         }
         if(param1 == null)
         {
            param1 = [];
         }
         param1.splice(param3,0,param2);
      }
      
      public static function filterArray(param1:Array, param2:Object) : Array
      {
         var _loc4_:* = undefined;
         var _loc5_:Boolean = false;
         var _loc6_:String = null;
         var _loc3_:Array = [];
         for each(_loc4_ in param1)
         {
            _loc5_ = true;
            for(_loc6_ in param2)
            {
               if(param2[_loc6_] != _loc4_[_loc6_])
               {
                  _loc5_ = false;
                  break;
               }
            }
            if(_loc5_)
            {
               _loc3_.push(_loc4_);
            }
         }
         return _loc3_;
      }
      
      public static function isValueEqual(param1:Array, param2:Array, param3:Number = 0.001) : Boolean
      {
         var _loc5_:Number = NaN;
         if(param3 < 0)
         {
            param3 = -param3;
         }
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = param1[_loc4_] - param2[_loc4_];
            if(_loc5_ < -param3 || _loc5_ > param3)
            {
               return false;
            }
            _loc4_++;
         }
         return true;
      }
      
      public static function getMapping(param1:Array, param2:Object, param3:int = 1) : Object
      {
         var _loc4_:Array = null;
         for each(_loc4_ in param1)
         {
            if(_loc4_[0] == param2)
            {
               return _loc4_[param3];
            }
         }
         return null;
      }
      
      public static function insert(param1:Array, param2:uint, param3:Object) : void
      {
         var _loc4_:uint = 0;
         _loc4_ = param1.length;
         while(_loc4_-- > param2)
         {
            param1[_loc4_] = param1[_loc4_--];
         }
         param1[param2] = param3;
      }
      
      public static function sum(param1:Array) : Number
      {
         var _loc3_:Object = null;
         var _loc2_:Number = 0;
         for each(_loc3_ in param1)
         {
            _loc2_ += Number(_loc3_);
         }
         return _loc2_;
      }
      
      public static function removeFromArray(param1:Array, param2:Object) : void
      {
         var _loc3_:int = 0;
         _loc3_ = param1.indexOf(param2);
         if(_loc3_ != -1)
         {
            param1.splice(_loc3_,1);
         }
      }
      
      public static function clearArray(param1:Array) : void
      {
         param1.splice(0,param1.length);
      }
      
      public static function addToArray(param1:Array, param2:Array) : void
      {
         if(param2 == null)
         {
            return;
         }
         if(param1 == null)
         {
            param1 = [];
         }
         param1.push.apply(null,param2);
      }
      
      public static function sharesEntry(param1:Array, param2:Array) : Boolean
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         for each(_loc3_ in param1)
         {
            for each(_loc4_ in param2)
            {
               if(_loc3_ == _loc4_)
               {
                  return true;
               }
            }
         }
         return false;
      }
   }
}

