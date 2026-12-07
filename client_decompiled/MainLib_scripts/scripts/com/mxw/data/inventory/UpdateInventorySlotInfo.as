package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class UpdateInventorySlotInfo implements ISerializable
   {
      
      public var fromDrop:int;
      
      public var quantity:int;
      
      public var itemId:int;
      
      public var canTrade:Boolean;
      
      public var slotId:int;
      
      public var common:Boolean;
      
      public function UpdateInventorySlotInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.fromDrop = param1.readByte();
         this.common = param1.readByte() == 1 ? true : false;
         this.itemId = param1.readInt();
         this.slotId = param1.readInt();
         this.quantity = param1.readShort();
         this.canTrade = param1.readByte() == 1 ? true : false;
      }
   }
}

