package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemCodec;
   import flash.utils.ByteArray;
   
   public class UpdateEquipSlotInfo implements ISerializable
   {
      
      public var item:IItem;
      
      public var position:int;
      
      public var type:int;
      
      public function UpdateEquipSlotInfo()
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
         this.type = param1.readByte();
         var _loc2_:ItemCodec = new ItemCodec();
         _loc2_.decode(param1);
         if(_loc2_.value == null)
         {
            throw new Error("item is null");
         }
         this.item = _loc2_.value;
      }
   }
}

