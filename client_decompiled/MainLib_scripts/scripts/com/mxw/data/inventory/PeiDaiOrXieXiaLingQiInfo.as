package com.mxw.data.inventory
{
   import com.mxw.data.item.ItemCodec;
   import flash.utils.ByteArray;
   
   public class PeiDaiOrXieXiaLingQiInfo extends AddInventorySlotInfo
   {
      
      public function PeiDaiOrXieXiaLingQiInfo()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         inventoryType = param1.readByte();
         slotSrc = param1.readInt();
         slotDst = param1.readInt();
         var _loc2_:ItemCodec = new ItemCodec();
         _loc2_.decode(param1);
         if(_loc2_.value == null)
         {
            throw new Error("item is null");
         }
         item = _loc2_.value;
      }
      
      override public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

