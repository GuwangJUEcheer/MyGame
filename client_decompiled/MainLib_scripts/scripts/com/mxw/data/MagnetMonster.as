package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class MagnetMonster implements ISerializable
   {
      
      public var success:int;
      
      public var mobid:int;
      
      public function MagnetMonster()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.mobid = param1.readInt();
         this.success = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.mobid);
         param1.writeByte(this.success);
      }
   }
}

