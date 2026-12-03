package com.mxw.data.card
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CardNodeItemInfo implements ISerializable
   {
      
      public var itemId:int = 0;
      
      public var count:int = 0;
      
      public function CardNodeItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemId = param1.readInt();
         this.count = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

