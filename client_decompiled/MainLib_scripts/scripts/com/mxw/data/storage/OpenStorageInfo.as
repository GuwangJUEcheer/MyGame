package com.mxw.data.storage
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.ItemList;
   import flash.utils.ByteArray;
   
   public class OpenStorageInfo implements ISerializable
   {
      
      public var items:ItemList;
      
      public var slots:int;
      
      public var npcId:int;
      
      public var cocoNuts:Number;
      
      public function OpenStorageInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.npcId = param1.readInt();
         this.slots = param1.readInt();
         this.cocoNuts = param1.readDouble();
         this.items = new ItemList();
         this.items.decode(param1);
      }
   }
}

