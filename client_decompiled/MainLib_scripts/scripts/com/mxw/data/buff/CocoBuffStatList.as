package com.mxw.data.buff
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.ArrayCodec;
   import flash.utils.ByteArray;
   
   public dynamic class CocoBuffStatList extends Array implements ISerializable
   {
      
      public function CocoBuffStatList(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:ArrayCodec = new ArrayCodec(CocoBuffStat);
         _loc2_.decode(param1);
         this.push.apply(this,_loc2_.value);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

