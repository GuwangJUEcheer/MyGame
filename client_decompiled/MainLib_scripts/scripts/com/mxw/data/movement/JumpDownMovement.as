package com.mxw.data.movement
{
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class JumpDownMovement extends AbstractLifeMovement
   {
      
      protected var fh_:int;
      
      protected var pixelsPerSecond_:Point;
      
      public function JumpDownMovement(param1:int = 0, param2:Point = null, param3:int = 0, param4:int = 0)
      {
         super(param1,param2,param3,param4);
      }
      
      public function get fh() : int
      {
         return this.fh_;
      }
      
      public function get pixelsPerSecond() : Point
      {
         return this.pixelsPerSecond_;
      }
      
      public function set pixelsPerSecond(param1:Point) : void
      {
         this.pixelsPerSecond_ = param1 == null ? new Point() : param1;
      }
      
      public function set fh(param1:int) : void
      {
         this.fh_ = param1;
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.type_ = param1.readByte();
         _loc2_ = param1.readShort();
         _loc3_ = param1.readShort();
         this.position_ = new Point(_loc2_,_loc3_);
         _loc2_ = param1.readShort();
         _loc3_ = param1.readShort();
         this.pixelsPerSecond_ = new Point(_loc2_,_loc3_);
         this.fh_ = param1.readShort();
         this.newState_ = param1.readByte();
         this.duration_ = param1.readShort();
      }
      
      override public function encode(param1:ByteArray) : void
      {
         param1.writeByte(type);
         param1.writeShort(position_.x);
         param1.writeShort(position_.y);
         param1.writeShort(this.pixelsPerSecond_.x);
         param1.writeShort(this.pixelsPerSecond_.y);
         param1.writeShort(this.fh_);
         param1.writeByte(newState_);
         param1.writeShort(duration_);
      }
   }
}

