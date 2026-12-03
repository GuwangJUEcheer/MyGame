package com.mxw.data.inventory
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemCodec;
   import flash.utils.ByteArray;
   
   public class ScrolledItemInfo implements ISerializable
   {
      
      public var fromDrop:Boolean;
      
      public var item:IItem = null;
      
      public var scrollPosition:int;
      
      public var scrollQuantity:int;
      
      public var destroyed:Boolean;
      
      public var itemPosition:int;
      
      public function ScrolledItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:ItemCodec = null;
         this.fromDrop = param1.readBoolean();
         this.scrollPosition = param1.readInt();
         this.scrollQuantity = param1.readShort();
         this.itemPosition = param1.readInt();
         this.destroyed = param1.readBoolean();
         if(!this.destroyed)
         {
            _loc2_ = new ItemCodec();
            _loc2_.decode(param1);
            if(_loc2_.value == null)
            {
               throw new Error("item is null");
            }
            this.item = _loc2_.value;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

