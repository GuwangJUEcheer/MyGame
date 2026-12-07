package com.mxw.map
{
   import flash.geom.Point;
   
   public class GVector
   {
      
      public static const INFINATE:Number = 1000000;
      
      public var p0:Point;
      
      public var p1:Point;
      
      public var vy:Number;
      
      public var ly:Number;
      
      public var vx:Number;
      
      public var rx:Number;
      
      public var ry:Number;
      
      public var lx:Number;
      
      public var dx:Number;
      
      public var len:Number;
      
      public var dy:Number;
      
      public function GVector(param1:Point, param2:Point)
      {
         super();
         this.p0 = param1;
         this.p1 = param2;
         this.vx = this.p1.x - this.p0.x;
         this.vy = this.p1.y - this.p0.y;
         this.len = Math.sqrt(this.vx * this.vx + this.vy * this.vy);
         if(this.len == 0)
         {
            this.dx = 0;
            this.dy = 0;
         }
         else
         {
            this.dx = this.vx / this.len;
            this.dy = this.vy / this.len;
         }
         this.rx = -this.vy;
         this.ry = this.vx;
         this.lx = this.vy;
         this.ly = -this.vx;
      }
      
      public static function findIntersectionAdvance(param1:GVector, param2:GVector) : Array
      {
         var _loc9_:GVector = null;
         var _loc3_:Number = GVector.INFINATE;
         var _loc4_:Number = GVector.INFINATE;
         var _loc5_:Point = new Point();
         var _loc6_:GVector = GVector.vFrom1Point(param2.p0,param2.rx,param2.ry);
         var _loc7_:Number = dotProduct(param1,_loc6_);
         if(_loc7_ != 0)
         {
            _loc9_ = new GVector(param1.p0,param2.p0);
            _loc3_ = perP(_loc9_,param2) / perP(param1,param2);
            _loc9_ = new GVector(param2.p0,param1.p0);
            _loc4_ = perP(_loc9_,param1) / perP(param2,param1);
            if(_loc3_ < 0 || _loc4_ < 0 || _loc3_ > 1 || _loc4_ > 1)
            {
               _loc3_ = GVector.INFINATE;
            }
         }
         else if(_loc7_ == 0)
         {
         }
         _loc5_.x = param1.p0.x + param1.vx * _loc3_;
         _loc5_.y = param1.p0.y + param1.vy * _loc3_;
         return new Array(_loc5_,_loc3_,_loc4_);
      }
      
      public static function projectVector(param1:GVector, param2:GVector) : GVector
      {
         var _loc3_:Number = dotProduct(param1,param2);
         var _loc4_:Number = _loc3_ * param2.dx;
         var _loc5_:Number = _loc3_ * param2.dy;
         return GVector.vFrom1Point(param1.p0,_loc4_,_loc5_);
      }
      
      public static function dotProduct(param1:GVector, param2:GVector) : Number
      {
         return param1.vx * param2.dx + param1.vy * param2.dy;
      }
      
      public static function bounce(param1:GVector, param2:GVector, param3:Point) : GVector
      {
         var _loc4_:GVector = projectVector(param1,param2);
         var _loc5_:GVector = GVector.vFrom1Point(param2.p0,param2.lx,param2.ly);
         var _loc6_:GVector = projectVector(param1,_loc5_);
         if(dotProduct(_loc6_,_loc5_) < 0)
         {
            _loc6_ = new GVector(_loc6_.p1,_loc6_.p0);
         }
         return GVector.vFrom1Point(param3,_loc4_.vx - _loc6_.vx,_loc4_.vy - _loc6_.vy);
      }
      
      public static function findIntersection(param1:GVector, param2:GVector) : Array
      {
         var _loc9_:GVector = null;
         var _loc3_:Number = GVector.INFINATE;
         var _loc4_:Number = GVector.INFINATE;
         var _loc5_:Point = new Point();
         var _loc6_:GVector = GVector.vFrom1Point(param2.p0,param2.rx,param2.ry);
         var _loc7_:Number = dotProduct(param1,_loc6_);
         if(_loc7_ < 0)
         {
            _loc9_ = new GVector(param1.p0,param2.p0);
            if(dotProduct(_loc9_,_loc6_) <= 0)
            {
               _loc3_ = perP(_loc9_,param2) / perP(param1,param2);
               _loc9_ = new GVector(param2.p0,param1.p0);
               _loc4_ = perP(_loc9_,param1) / perP(param2,param1);
               if(_loc3_ < 0 || _loc4_ < 0 || _loc3_ > 1 || _loc4_ > 1)
               {
                  _loc3_ = GVector.INFINATE;
               }
            }
         }
         else if(_loc7_ == 0)
         {
         }
         _loc5_.x = param1.p0.x + param1.vx * _loc3_;
         _loc5_.y = param1.p0.y + param1.vy * _loc3_;
         return new Array(_loc5_,_loc3_,_loc4_);
      }
      
      public static function parVectors(param1:GVector, param2:GVector) : Boolean
      {
         var _loc3_:Boolean = false;
         if(param1.dx == param2.dx && param1.dy == param2.dy || param1.dx == -param2.dx && param1.dy == -param2.dy)
         {
            _loc3_ = true;
         }
         return _loc3_;
      }
      
      public static function perP(param1:GVector, param2:GVector) : Number
      {
         return param1.vx * param2.vy - param1.vy * param2.vx;
      }
      
      public static function vFrom2PointCord(param1:Number, param2:Number, param3:Number, param4:Number) : GVector
      {
         return new GVector(new Point(param1,param2),new Point(param3,param4));
      }
      
      public static function vFrom2Point(param1:Point, param2:Point) : GVector
      {
         return new GVector(param1,param2);
      }
      
      public static function vFrom1Point(param1:Point, param2:Number, param3:Number) : GVector
      {
         var _loc4_:Point = new Point(param1.x + param2,param1.y + param3);
         return new GVector(param1,_loc4_);
      }
      
      public function toString() : String
      {
         return "p0=" + this.p0 + ",p1" + this.p1;
      }
   }
}

