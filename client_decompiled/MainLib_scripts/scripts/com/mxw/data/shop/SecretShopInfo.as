package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import com.mxw.uifl.controls.mystery.MysteryItemInfo;
   import flash.utils.ByteArray;
   
   public class SecretShopInfo implements ISerializable
   {
      
      public var items:Array = [];
      
      public var discountPercent:int;
      
      public var remainSecs:int;
      
      public function SecretShopInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:MysteryItemInfo = null;
         this.remainSecs = param1.readInt();
         var _loc2_:int = param1.readInt();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new MysteryItemInfo();
            _loc4_.itemid = param1.readInt();
            _loc4_.count = param1.readInt();
            _loc4_.yb = param1.readInt();
            _loc4_.moneyType = param1.readInt();
            _loc4_.meso = param1.readInt();
            _loc4_.hasBought = param1.readInt();
            this.items.push(_loc4_);
            _loc3_++;
         }
         this.discountPercent = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

