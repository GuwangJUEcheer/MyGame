package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class MoneySellItem implements ISerializable
   {
      
      public var value:int = 0;
      
      public var sn:int = 0;
      
      public var quantity:int = 0;
      
      public function MoneySellItem()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.sn = param1.readInt();
         this.quantity = param1.readInt();
         this.value = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

