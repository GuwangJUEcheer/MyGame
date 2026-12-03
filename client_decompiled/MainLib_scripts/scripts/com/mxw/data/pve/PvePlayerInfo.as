package com.mxw.data.pve
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PvePlayerInfo implements ISerializable
   {
      
      public var maxLevel:int;
      
      public var point:Number;
      
      public function PvePlayerInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.maxLevel);
         param1.writeDouble(this.point);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.maxLevel = param1.readInt();
         this.point = param1.readDouble();
      }
   }
}

