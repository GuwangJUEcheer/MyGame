package com.mxw.map.data
{
   import com.mxw.map.GVector;
   import flash.geom.Point;
   
   public class Foothold
   {
      
      public var x2:int;
      
      public var vector:GVector;
      
      public var x1:int;
      
      public var floor:int = 0;
      
      public var y2:int;
      
      public var id:int;
      
      public var y1:int;
      
      public var index2:int;
      
      public var index1:int;
      
      public var forbidFallDown:int = 0;
      
      public var next:int;
      
      public var isBottom:Boolean = false;
      
      public var prev:int;
      
      public function Foothold()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : Foothold
      {
         var _loc3_:String = null;
         var _loc2_:Foothold = new Foothold();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         _loc2_.vector = new GVector(new Point(_loc2_.x2,_loc2_.y2),new Point(_loc2_.x1,_loc2_.y1));
         return _loc2_;
      }
      
      public static function fromXML(param1:XML) : Foothold
      {
         var xml:XML = param1;
         var ret:Foothold = new Foothold();
         ret.id = int(xml.@name);
         ret.x1 = int(xml.int.(@name == "x1").@value);
         ret.y1 = int(xml.int.(@name == "y1").@value);
         ret.x2 = int(xml.int.(@name == "x2").@value);
         ret.y2 = int(xml.int.(@name == "y2").@value);
         ret.prev = int(xml.int.(@name == "prev").@value);
         ret.next = int(xml.int.(@name == "next").@value);
         ret.vector = new GVector(new Point(ret.x2,ret.y2),new Point(ret.x1,ret.y1));
         return ret;
      }
      
      public function get isVertical() : Boolean
      {
         return this.x1 == this.x2;
      }
      
      public function get isEnd() : Boolean
      {
         return this.next == 0 || this.prev == 0;
      }
      
      public function get isSlope() : Boolean
      {
         return !this.isHorizontal && !this.isVertical;
      }
      
      public function getPointByX(param1:int) : Object
      {
         var _loc2_:int = 0;
         if(!this.isVertical)
         {
            _loc2_ = (param1 - this.x1) * this.slope + this.y1;
            return {
               "x":param1,
               "y":_loc2_
            };
         }
         return null;
      }
      
      public function getPointByY(param1:int) : Object
      {
         var _loc2_:int = 0;
         if(!this.isHorizontal)
         {
            _loc2_ = (param1 - this.y1) / this.slope + this.x1;
            return {
               "x":_loc2_,
               "y":param1
            };
         }
         return null;
      }
      
      public function get slope() : Number
      {
         if(!this.isVertical)
         {
            return (this.y2 - this.y1) / (this.x2 - this.x1);
         }
         return 0;
      }
      
      public function toString() : String
      {
         return "Foothold:" + this.id;
      }
      
      public function get isHorizontal() : Boolean
      {
         return this.y1 == this.y2;
      }
   }
}

