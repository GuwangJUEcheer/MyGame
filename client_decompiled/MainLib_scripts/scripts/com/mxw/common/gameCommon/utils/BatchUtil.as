package com.mxw.common.gameCommon.utils
{
   public class BatchUtil
   {
      
      public function BatchUtil()
      {
         super();
      }
      
      public static function eachSet(param1:*, param2:String, param3:*) : void
      {
         var _loc4_:* = undefined;
         for each(_loc4_ in param1)
         {
            _loc4_[param2] = param3;
         }
      }
      
      public static function eachChange(param1:*, param2:Object) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:String = null;
         for each(_loc3_ in param1)
         {
            for(_loc4_ in param2)
            {
               _loc3_[_loc4_] = param2[_loc4_];
            }
         }
      }
      
      public static function eachGet(param1:*, param2:String) : Array
      {
         var _loc4_:* = undefined;
         var _loc3_:Array = [];
         for each(_loc4_ in param1)
         {
            _loc3_.push(_loc4_[param2]);
         }
         return _loc3_;
      }
      
      public static function eachWith(param1:*, param2:Function) : void
      {
         var _loc3_:* = undefined;
         for each(_loc3_ in param1)
         {
            param2.call(null,_loc3_);
         }
      }
      
      public static function eachCall(param1:*, param2:String, param3:Array = null) : void
      {
         var _loc4_:* = undefined;
         for each(_loc4_ in param1)
         {
            _loc4_[param2].apply(null,param3);
         }
      }
   }
}

