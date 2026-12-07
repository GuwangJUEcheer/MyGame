package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class DropInventoryItemInfo implements ISerializable
   {
      
      public var src:int;
      
      public function DropInventoryItemInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.src = param1.readInt();
      }
   }
}

