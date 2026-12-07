package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class ItemGainInfo extends GainInfo
   {
      
      public var itemId:int;
      
      public function ItemGainInfo()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         super.decode(param1);
         this.itemId = param1.readInt();
      }
      
      override public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

