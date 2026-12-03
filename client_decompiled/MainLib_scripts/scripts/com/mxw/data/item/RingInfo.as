package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class RingInfo implements ISerializable
   {
      
      public var partnerRingId:int;
      
      public var ringId:int;
      
      public var itemId:int;
      
      public function RingInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.ringId = param1.readInt();
         this.partnerRingId = param1.readInt();
         this.itemId = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

