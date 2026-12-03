package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class ShopItemList extends Array implements ISerializable
   {
      
      public var name:String = "";
      
      public function ShopItemList(param1:int = 0)
      {
         super(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:ShopItem = null;
         this.name = param1.readUTF();
         var _loc2_:int = int(param1.readUnsignedShort());
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new ShopItem();
            _loc4_.decode(param1);
            this.push(_loc4_);
            _loc3_++;
         }
      }
   }
}

