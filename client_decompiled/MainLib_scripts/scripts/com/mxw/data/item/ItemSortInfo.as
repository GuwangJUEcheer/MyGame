package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ItemSortInfo implements ISerializable
   {
      
      public var itemId:int = 0;
      
      public var position:int = 0;
      
      public var quantity:int = 0;
      
      public var uniqueId:Number = 0;
      
      public function ItemSortInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemId = param1.readInt();
         this.position = param1.readInt();
         this.quantity = param1.readUnsignedShort();
         this.uniqueId = param1.readDouble();
      }
   }
}

