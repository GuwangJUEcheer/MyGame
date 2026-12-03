package com.mxw.data.cashshop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ShoppingCarItemInfo implements ISerializable
   {
      
      public var index:int;
      
      public var cashItem:CashItemInfo;
      
      public var type:int;
      
      public function ShoppingCarItemInfo()
      {
         super();
         this.index = 0;
         this.type = 0;
         this.cashItem = new CashItemInfo();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.index = param1.readInt();
         this.type = param1.readInt();
         this.cashItem.decode(param1);
      }
   }
}

