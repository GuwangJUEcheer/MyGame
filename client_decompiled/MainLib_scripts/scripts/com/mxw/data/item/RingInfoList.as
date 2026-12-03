package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class RingInfoList extends Array implements ISerializable
   {
      
      public function RingInfoList(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:RingInfo = null;
         this.length = 0;
         var _loc2_:int = int(param1.readUnsignedShort());
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new RingInfo();
            _loc4_.decode(param1);
            this.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

