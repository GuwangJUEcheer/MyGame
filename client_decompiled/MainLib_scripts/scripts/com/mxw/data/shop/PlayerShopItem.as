package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemCodec;
   import flash.utils.ByteArray;
   
   public class PlayerShopItem implements ISerializable
   {
      
      public var itemInfo:IItem;
      
      public var price:int;
      
      public var bundles:int;
      
      public var quantityPerBundle:int;
      
      public function PlayerShopItem()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.bundles = param1.readShort();
         this.quantityPerBundle = param1.readShort();
         this.price = param1.readInt();
         var _loc2_:ItemCodec = new ItemCodec();
         _loc2_.decode(param1);
         this.itemInfo = _loc2_.value;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

