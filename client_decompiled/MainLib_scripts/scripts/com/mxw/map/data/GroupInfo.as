package com.mxw.map.data
{
   public class GroupInfo
   {
      
      public var forbidFallDown:int;
      
      public var tSMag:int;
      
      public var tS:String;
      
      public function GroupInfo()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : GroupInfo
      {
         var _loc3_:String = null;
         var _loc2_:GroupInfo = new GroupInfo();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
   }
}

