package com.mxw.data.cashshop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CashItemInfo implements ISerializable
   {
      
      public var isTimeLimited:int;
      
      public var origPrice:int;
      
      public var isHot:int;
      
      public var isDiscount:int;
      
      public var timeEnd:int;
      
      public var isLiJin:int;
      
      public var nowPrice:int;
      
      public var isCountLimited:int;
      
      public var packageItems:Array;
      
      public var sn:int;
      
      public var sellCount:int;
      
      public var timeBegin:int;
      
      public var isNew:int;
      
      public var totalCount:int;
      
      public var itemid:int;
      
      public var expireDays:int;
      
      public var isPackage:int;
      
      public function CashItemInfo()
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
         this.sn = param1.readInt();
         this.origPrice = param1.readInt();
         this.nowPrice = param1.readInt();
         this.isDiscount = param1.readByte();
         this.isTimeLimited = param1.readByte();
         this.timeBegin = param1.readInt();
         this.timeEnd = param1.readInt();
         this.isCountLimited = param1.readByte();
         this.totalCount = param1.readInt();
         this.sellCount = param1.readInt();
         this.isNew = param1.readByte();
         this.isHot = param1.readByte();
         this.isLiJin = param1.readByte();
         this.itemid = param1.readInt();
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

