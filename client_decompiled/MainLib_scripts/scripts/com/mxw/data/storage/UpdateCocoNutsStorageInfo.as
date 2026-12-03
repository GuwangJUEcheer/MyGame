package com.mxw.data.storage
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class UpdateCocoNutsStorageInfo implements ISerializable
   {
      
      public var slots:int;
      
      public var cocoNuts:Number;
      
      public function UpdateCocoNutsStorageInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.slots = param1.readInt();
         this.cocoNuts = param1.readDouble();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

