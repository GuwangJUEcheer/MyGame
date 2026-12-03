package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class MoveInventoryItemInfo implements ISerializable
   {
      
      public var scr:int;
      
      public var dst:int;
      
      public var equipIndicator:int;
      
      public function MoveInventoryItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.scr = param1.readInt();
         this.dst = param1.readInt();
         this.equipIndicator = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

