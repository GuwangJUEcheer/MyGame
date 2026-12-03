package com.mxw.data.event
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class LoopData implements ISerializable
   {
      
      public var total:int;
      
      public var count:int;
      
      public var type:int;
      
      public var id:int;
      
      public function LoopData()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeByte(this.type);
         param1.writeInt(this.id);
         param1.writeShort(this.count);
         param1.writeShort(this.total);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.type = param1.readByte();
         this.id = param1.readInt();
         this.count = param1.readShort();
         this.total = param1.readShort();
      }
   }
}

