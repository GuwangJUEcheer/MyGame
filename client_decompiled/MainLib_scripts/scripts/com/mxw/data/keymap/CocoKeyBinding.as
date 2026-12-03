package com.mxw.data.keymap
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CocoKeyBinding implements ISerializable
   {
      
      public var type:int;
      
      public var action:int;
      
      public function CocoKeyBinding(param1:int = 0, param2:int = 0)
      {
         super();
         this.type = param1;
         this.action = param2;
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeByte(this.type);
         param1.writeInt(this.action);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.type = param1.readUnsignedByte();
         this.action = param1.readInt();
      }
   }
}

