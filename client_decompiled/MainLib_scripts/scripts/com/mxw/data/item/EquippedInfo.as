package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class EquippedInfo implements ISerializable
   {
      
      public var position:int;
      
      public var itemId:int;
      
      public function EquippedInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.position = param1.readInt();
         this.itemId = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

