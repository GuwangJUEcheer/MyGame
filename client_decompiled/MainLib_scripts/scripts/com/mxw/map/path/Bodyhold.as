package com.mxw.map.path
{
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.LadderRope;
   
   public class Bodyhold
   {
      
      public static const FOOTHOLD_HORIZONTAL:int = 0;
      
      public static const FOOTHOLD_SLOPE:int = 1;
      
      public static const LADDERROPE:int = 2;
      
      public var x1:int;
      
      public var x2:int;
      
      public var data:Object;
      
      public var index:int;
      
      public var y1:int;
      
      public var y2:int;
      
      public var type:int;
      
      public function Bodyhold(param1:Object)
      {
         var _loc2_:LadderRope = null;
         var _loc3_:Array = null;
         var _loc4_:Foothold = null;
         var _loc5_:Foothold = null;
         super();
         if(param1 is LadderRope)
         {
            _loc2_ = param1 as LadderRope;
            this.type = LADDERROPE;
            this.data = _loc2_;
            this.x1 = _loc2_.x;
            this.y1 = Math.min(_loc2_.y1,_loc2_.y2);
            this.x2 = _loc2_.x;
            this.y2 = Math.max(_loc2_.y1,_loc2_.y2);
         }
         else
         {
            if(!(param1 is Array))
            {
               throw new Error("bad data");
            }
            _loc3_ = param1 as Array;
            _loc4_ = _loc3_[0] as Foothold;
            _loc5_ = _loc3_[_loc3_.length - 1] as Foothold;
            this.type = _loc4_.y1 == _loc4_.y2 ? FOOTHOLD_HORIZONTAL : FOOTHOLD_SLOPE;
            this.data = _loc3_;
            this.x1 = _loc4_.x1;
            this.y1 = _loc4_.y1;
            this.x2 = _loc5_.x2;
            this.y2 = _loc5_.y2;
         }
      }
   }
}

