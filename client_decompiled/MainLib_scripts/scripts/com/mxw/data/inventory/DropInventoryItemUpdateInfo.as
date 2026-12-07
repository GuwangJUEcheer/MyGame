package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class DropInventoryItemUpdateInfo implements ISerializable
   {
      
      public var position:int;
      
      public var quantity:int;
      
      public function DropInventoryItemUpdateInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.position = param1.readInt();
         this.quantity = param1.readShort();
      }
   }
}

