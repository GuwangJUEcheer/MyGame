package com.mxw.uifl.utils
{
   import flash.utils.ByteArray;
   
   public class SortByGB2312
   {
      
      public function SortByGB2312()
      {
         super();
         throw new Error("There is an unexpected error!");
      }
      
      public static function sort(param1:Array) : Array
      {
         var _loc9_:Object = null;
         var _loc10_:String = null;
         param1.sort();
         var _loc2_:ByteArray = new ByteArray();
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(_loc5_ < param1.length)
         {
            _loc10_ = param1[_loc5_];
            if(_loc10_.charCodeAt(0) < 123)
            {
               _loc4_[_loc4_.length] = _loc10_;
               param1[_loc5_] = null;
            }
            else
            {
               _loc2_.writeMultiByte(_loc10_.charAt(0),"gb2312");
            }
            _loc5_++;
         }
         var _loc6_:* = 0;
         while(_loc6_ < param1.length)
         {
            if(param1[_loc6_] == null)
            {
               param1.splice(_loc6_,1);
               _loc6_--;
            }
            _loc6_++;
         }
         _loc2_.position = 0;
         var _loc7_:int = _loc2_.length / 2;
         var _loc8_:int = 0;
         while(_loc8_ < _loc7_)
         {
            _loc3_[_loc3_.length] = {
               "a":_loc2_[_loc8_ * 2],
               "b":_loc2_[_loc8_ * 2 + 1],
               "c":param1[_loc8_]
            };
            _loc8_++;
         }
         _loc3_.sortOn(["a","b"],[Array.DESCENDING | Array.NUMERIC]);
         for each(_loc9_ in _loc3_)
         {
            _loc4_[_loc4_.length] = _loc9_.c;
         }
         return _loc4_;
      }
   }
}

