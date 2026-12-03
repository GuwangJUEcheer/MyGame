package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class VisitorInfo implements ISerializable
   {
      
      public var charId:int;
      
      public var name:String;
      
      public var playerSlot:int;
      
      public function VisitorInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.playerSlot = param1.readByte();
         this.charId = param1.readInt();
         this.name = param1.readUTF();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

