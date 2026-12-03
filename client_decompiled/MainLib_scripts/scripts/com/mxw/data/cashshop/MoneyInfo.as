package com.mxw.data.cashshop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class MoneyInfo implements ISerializable
   {
      
      public var cashMoney:int;
      
      public function MoneyInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.cashMoney = param1.readInt();
      }
   }
}

