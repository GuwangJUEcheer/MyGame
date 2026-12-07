package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemCodec;
   import flash.utils.ByteArray;
   
   public class AddInventorySlotInfo implements ISerializable
   {
      
      public var fromDrop:int;
      
      public var slotDst:int;
      
      public var slotSrc:int;
      
      public var item:IItem;
      
      public var inventoryType:int;
      
      public var slotId:int;
      
      public function AddInventorySlotInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.fromDrop = param1.readByte();
         this.inventoryType = param1.readByte();
         this.slotId = param1.readInt();
         var _loc2_:ItemCodec = new ItemCodec();
         _loc2_.decode(param1);
         if(_loc2_.value == null)
         {
            throw new Error("item is null");
         }
         this.item = _loc2_.value;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

