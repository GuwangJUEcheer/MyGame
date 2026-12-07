package com.mxw.data.cashshop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class TradedCashItemInfo implements ISerializable
   {
      
      public var packageItems:Array;
      
      public var isPackage:int;
      
      public var expireDays:int;
      
      public var quantity:int;
      
      public var itemid:int;
      
      public var index:int;
      
      public var moneyType:int;
      
      public var sn:int;
      
      public function TradedCashItemInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:PackageSubItemInfo = null;
         this.index = param1.readInt();
         this.sn = param1.readInt();
         this.moneyType = param1.readInt();
         this.itemid = param1.readInt();
         this.quantity = param1.readInt();
         this.expireDays = param1.readInt();
         this.isPackage = param1.readByte();
         if(this.isPackage == 1)
         {
            this.packageItems = [];
            _loc2_ = param1.readInt();
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = new PackageSubItemInfo();
               _loc4_.decode(param1);
               this.packageItems.push(_loc4_);
               _loc3_++;
            }
         }
         else
         {
            this.packageItems = null;
         }
      }
   }
}

