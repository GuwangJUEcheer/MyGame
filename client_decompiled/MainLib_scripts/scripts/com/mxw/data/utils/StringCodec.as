package com.mxw.data.utils
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class StringCodec implements ISerializable
   {
      
      public var value:String;
      
      public function StringCodec(param1:String = "")
      {
         super();
         this.value = param1;
      }
      
      public function encode(param1:ByteArray) : void
      {
         if(this.value == null)
         {
            this.value = "";
         }
         param1.writeUTF(this.value);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedShort());
         if(param1.bytesAvailable < _loc2_)
         {
            throw new Error("");
         }
         this.value = param1.readUTFBytes(_loc2_);
      }
   }
}

