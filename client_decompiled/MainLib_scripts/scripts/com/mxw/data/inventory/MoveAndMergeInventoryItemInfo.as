package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class MoveAndMergeInventoryItemInfo implements ISerializable
   {
      
      public var total:int;
      
      public var dst:int;
      
      public var src:int;
      
      public function MoveAndMergeInventoryItemInfo()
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
         this.dst = param1.readInt();
         this.total = param1.readShort();
      }
   }
}

