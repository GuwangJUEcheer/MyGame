package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ItemUseInfo implements ISerializable
   {
      
      public var itemId:int;
      
      public var isUsed:Boolean;
      
      public var useCount:int;
      
      public function ItemUseInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemId = param1.readInt();
         this.useCount = param1.readShort();
         this.isUsed = param1.readBoolean();
      }
   }
}

