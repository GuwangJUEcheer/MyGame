package com.mxw.map.data
{
   public class Life
   {
      
      public var fh:int;
      
      public var hide:int;
      
      public var firstAttack:int;
      
      public var id:String;
      
      public var team:int;
      
      public var limitedname:String;
      
      public var f:int;
      
      public var rx0:int;
      
      public var rx1:int;
      
      public var mobTime:int;
      
      public var x:int;
      
      public var y:int;
      
      public var type:String;
      
      public var cy:int;
      
      public function Life()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : Life
      {
         var _loc3_:String = null;
         var _loc2_:Life = new Life();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
   }
}

