package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class GainInfo implements ISerializable
   {
      
      public var inChatOrNot:Boolean;
      
      public var quantity:int;
      
      public function GainInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedByte());
         if(_loc2_ < 0 || _loc2_ > 1)
         {
            throw new Error("invalid value");
         }
         this.inChatOrNot = _loc2_ == 1;
         this.quantity = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

