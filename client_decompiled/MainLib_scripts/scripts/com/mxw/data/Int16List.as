package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public dynamic class Int16List extends Array implements ISerializable
   {
      
      public function Int16List(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:int = 0;
         var _loc2_:int = int(param1.readUnsignedShort());
         if(param1.bytesAvailable < 2 * _loc2_)
         {
            throw new Error("");
         }
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readShort();
            this.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeShort(this.length);
         var _loc2_:int = 0;
         while(_loc2_ < this.length)
         {
            param1.writeShort(this[_loc2_]);
            _loc2_++;
         }
      }
   }
}

