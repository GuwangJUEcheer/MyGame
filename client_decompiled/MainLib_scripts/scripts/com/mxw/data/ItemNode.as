package com.mxw.data
{
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemCodec;
   import flash.utils.ByteArray;
   
   public class ItemNode implements ISerializable
   {
      
      public var aptitude:int;
      
      public var itemid:int;
      
      public var star:int;
      
      public var item:IItem;
      
      public function ItemNode()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemid = param1.readInt();
         this.aptitude = param1.readShort();
         this.star = param1.readShort();
         var _loc2_:ItemCodec = new ItemCodec();
         _loc2_.decode(param1);
         this.item = _loc2_.value;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

