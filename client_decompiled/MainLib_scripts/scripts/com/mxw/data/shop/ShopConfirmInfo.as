package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ShopConfirmInfo implements ISerializable
   {
      
      public static const BUY_SUCCESS:int = 0;
      
      public static const RECHARGE_SUCCESS:int = 1;
      
      public static const INVENTORY_FULL:int = 3;
      
      public static const SLOT_FULL:int = 4;
      
      public static const NO_ENOUGH_MONEY:int = 5;
      
      public static const SELL_SUCCESS:int = 8;
      
      public static const SHOP_ERROR:int = 32;
      
      public var code:int;
      
      public function ShopConfirmInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.code = param1.readByte();
      }
   }
}

