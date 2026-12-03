package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class SaleInfo implements ISerializable
   {
      
      public var gains:int;
      
      public var sales:int;
      
      public var itemId:int;
      
      public function SaleInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemId = param1.readInt();
         this.sales = param1.readInt();
         this.gains = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

