package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ShopItem implements ISerializable
   {
      
      public var unitPrice:Number;
      
      public var slotMax:int;
      
      public var price:int;
      
      public var itemType:int;
      
      public var itemId:int;
      
      public var buyCount:int;
      
      public var canRecharge:Boolean;
      
      public function ShopItem()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemId = param1.readUnsignedInt();
         this.price = param1.readUnsignedInt();
         this.buyCount = param1.readShort();
         this.unitPrice = param1.readFloat();
         this.slotMax = param1.readUnsignedShort();
         this.itemType = param1.readByte();
         this.canRecharge = param1.readBoolean();
      }
   }
}

