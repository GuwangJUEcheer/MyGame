package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ClearInventoryItemInfo implements ISerializable
   {
      
      public var fromDrop:Boolean;
      
      public var inventoryType:int;
      
      public var slotId:int;
      
      public function ClearInventoryItemInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.fromDrop = param1.readByte() == 1 ? true : false;
         this.inventoryType = param1.readByte();
         this.slotId = param1.readInt();
      }
   }
}

