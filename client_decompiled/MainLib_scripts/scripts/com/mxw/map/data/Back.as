package com.mxw.map.data
{
   public class Back
   {
      
      public var no:int;
      
      public var rx:int;
      
      public var ry:int;
      
      public var ani:int;
      
      public var a:int;
      
      public var f:int;
      
      public var front:int;
      
      public var bS:String;
      
      public var cx:int;
      
      public var cy:int;
      
      public var y:int;
      
      public var type:int;
      
      public var x:int;
      
      public function Back()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : Back
      {
         var _loc3_:String = null;
         var _loc2_:Back = new Back();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
   }
}

