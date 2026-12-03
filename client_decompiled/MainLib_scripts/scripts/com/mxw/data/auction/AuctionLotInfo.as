package com.mxw.data.auction
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoItem;
   import com.mxw.uifl.controls.auction.AuctionDataManager;
   import flash.utils.ByteArray;
   
   public class AuctionLotInfo implements ISerializable
   {
      
      public var lotId:int;
      
      public var state:int;
      
      public var sellerId:int;
      
      public var sellerName:String = "";
      
      public var highestBidderId:int;
      
      public var highestBidderName:String = "";
      
      public var minBid:int;
      
      public var currentBid:int;
      
      public var increment:int;
      
      public var previewDuration:int;
      
      public var bidDuration:int;
      
      public var previewEndAt:int;
      
      public var bidEndAt:int;
      
      public var itemName:String = "";
      
      public var itemCount:int;
      
      public var item:CocoItem;
      
      public var itemData:ItemData;
      
      public function AuctionLotInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.lotId = param1.readInt();
         this.state = param1.readByte();
         this.sellerId = param1.readInt();
         this.sellerName = param1.readUTF();
         this.highestBidderId = param1.readInt();
         this.highestBidderName = param1.readUTF();
         this.minBid = param1.readInt();
         this.currentBid = param1.readInt();
         this.increment = param1.readInt();
         this.previewDuration = param1.readInt();
         this.bidDuration = param1.readInt();
         this.previewEndAt = param1.readInt();
         this.bidEndAt = param1.readInt();
         this.itemName = param1.readUTF();
         this.itemCount = param1.readInt();
         var _loc2_:int = param1.readByte();
         if(_loc2_ == 1)
         {
            this.item = new CocoEquip();
         }
         else
         {
            this.item = new CocoItem();
         }
         this.item.decode(param1);
         this.itemData = ItemFactory.IItem2ItemData(this.item);
         if(this.itemData)
         {
            this.itemData.count = this.itemCount;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function get displayBid() : int
      {
         return this.currentBid > 0 ? this.currentBid : this.minBid;
      }
      
      public function get nextBid() : int
      {
         return this.currentBid > 0 ? this.currentBid + this.increment : this.minBid;
      }
      
      public function getRemainSeconds() : int
      {
         var _loc1_:int = AuctionDataManager.getInstance().getCurrentServerTime();
         if(this.state == 0)
         {
            return Math.max(0,this.previewEndAt - _loc1_);
         }
         if(this.state == 1)
         {
            return Math.max(0,this.bidEndAt - _loc1_);
         }
         return 0;
      }
      
      public function getTotalSeconds() : int
      {
         if(this.state == 0)
         {
            return this.previewDuration > 0 ? this.previewDuration : 1;
         }
         if(this.state == 1)
         {
            return this.bidDuration > 0 ? this.bidDuration : 10;
         }
         return 0;
      }
      
      public function getStateText() : String
      {
         switch(this.state)
         {
            case 0:
               return "展示中";
            case 1:
               return "竞拍中";
            case 2:
               return "待领奖";
            case 3:
               return "待取回";
            case 4:
               return "待取回";
            default:
               return "已结束";
         }
      }
      
      public function isClaimable(param1:int) : Boolean
      {
         if(this.state == 2)
         {
            return this.highestBidderId == param1;
         }
         if(this.state == 3)
         {
            return this.sellerId == param1;
         }
         if(this.state == 4)
         {
            return this.sellerId == param1;
         }
         return false;
      }
   }
}

