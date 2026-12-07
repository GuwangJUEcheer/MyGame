package com.mxw.data.movement
{
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class TeleportMovement extends AbsoluteLifeMovement
   {
      
      public function TeleportMovement(param1:int = 0, param2:Point = null, param3:int = 0, param4:int = 0)
      {
         super(param1,param2,param3,param4);
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.type_ = param1.readUnsignedByte();
         _loc2_ = param1.readShort();
         _loc3_ = param1.readShort();
         this.position_ = new Point(_loc2_,_loc3_);
         _loc2_ = param1.readShort();
         _loc3_ = param1.readShort();
         this.pixelsPerSecond_ = new Point(_loc2_,_loc3_);
         this.newState_ = param1.readUnsignedByte();
      }
      
      override public function encode(param1:ByteArray) : void
      {
         param1.writeByte(type);
         param1.writeShort(position_.x);
         param1.writeShort(position_.y);
         param1.writeShort(pixelsPerSecond.x);
         param1.writeShort(pixelsPerSecond.y);
         param1.writeByte(newState);
      }
   }
}

