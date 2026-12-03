package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class ItemList extends Array implements ISerializable
   {
      
      public function ItemList(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:ItemCodec = null;
         while(true)
         {
            _loc2_ = new ItemCodec();
            _loc2_.decode(param1);
            if(_loc2_.value == null)
            {
               break;
            }
            this.push(_loc2_.value);
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

