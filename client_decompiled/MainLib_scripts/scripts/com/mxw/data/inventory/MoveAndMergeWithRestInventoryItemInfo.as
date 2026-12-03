package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class MoveAndMergeWithRestInventoryItemInfo implements ISerializable
   {
      
      public var src:int;
      
      public var dst:int;
      
      public var dstQ:int;
      
      public var srcQ:int;
      
      public function MoveAndMergeWithRestInventoryItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.src = param1.readInt();
         this.srcQ = param1.readShort();
         this.dst = param1.readInt();
         this.dstQ = param1.readShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

