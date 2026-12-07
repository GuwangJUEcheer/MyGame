package com.mxw.uifl.controls.auction
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.game.ui.UI;
   import flash.utils.getTimer;
   
   public class AuctionDataManager
   {
      
      public var lots:Array = [];
      
      public var myLots:Array = [];
      
      public var serverNow:int;
      
      private var _clientSyncTime:Number = 0;
      
      private var _manageStateSignature:String = "";
      
      public function AuctionDataManager()
      {
         super();
      }
      
      public static function getInstance() : AuctionDataManager
      {
         return InstanceManager.createSingletonInstance(AuctionDataManager);
      }
      
      public function onSnapshot(param1:int, param2:Array) : void
      {
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         var _loc5_:AuctionLotInfo = null;
         this.serverNow = param1;
         this._clientSyncTime = getTimer();
         this.lots = param2;
         while(_loc4_ < this.lots.length)
         {
            if(this.isManageLot(this.lots[_loc4_]))
            {
               _loc3_.push(this.lots[_loc4_]);
            }
            _loc4_++;
         }
         this.myLots = _loc3_;
         this._manageStateSignature = this.getManageStateSignature(this.myLots);
         if(UI.getInstance().content.auctionWindow)
         {
            UI.getInstance().content.auctionWindow.refreshData(this.lots,this.myLots,this.serverNow);
         }
         if(UI.getInstance().content.auctionBidWindow && UI.getInstance().content.auctionBidWindow.lotId > 0)
         {
            _loc5_ = this.findLotById(this.lots,UI.getInstance().content.auctionBidWindow.lotId);
            if(_loc5_)
            {
               UI.getInstance().content.auctionBidWindow.setData(_loc5_);
            }
            else
            {
               UI.getInstance().content.setDOShow2(UI.getInstance().content.auctionBidWindow,false);
            }
         }
      }
      
      private function findLotById(param1:Array, param2:int) : AuctionLotInfo
      {
         var _loc3_:int = 0;
         if(param1 == null)
         {
            return null;
         }
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_].lotId == param2)
            {
               return param1[_loc3_] as AuctionLotInfo;
            }
            _loc3_++;
         }
         return null;
      }
      
      public function getCurrentServerTime() : int
      {
         if(this.serverNow <= 0)
         {
            return int(new Date().time / 1000);
         }
         return this.serverNow + int((getTimer() - this._clientSyncTime) / 1000);
      }
      
      public function getEffectiveState(param1:AuctionLotInfo, param2:int = -1) : int
      {
         if(!param1)
         {
            return -1;
         }
         if(param2 < 0)
         {
            param2 = this.getCurrentServerTime();
         }
         if(param1.state == 2 || param1.state == 3 || param1.state == 4)
         {
            return param1.state;
         }
         if(param2 < param1.previewEndAt)
         {
            return 0;
         }
         if(param2 < param1.bidEndAt)
         {
            return 1;
         }
         return param1.highestBidderId > 0 ? 2 : 3;
      }
      
      public function getPhaseRemainSeconds(param1:AuctionLotInfo, param2:int = -1) : int
      {
         var _loc3_:int = 0;
         if(!param1)
         {
            return 0;
         }
         if(param2 < 0)
         {
            param2 = this.getCurrentServerTime();
         }
         _loc3_ = this.getEffectiveState(param1,param2);
         if(_loc3_ == 0)
         {
            return Math.max(0,param1.previewEndAt - param2);
         }
         if(_loc3_ == 1)
         {
            return Math.max(0,param1.bidEndAt - param2);
         }
         return 0;
      }
      
      public function getPhaseTotalSeconds(param1:AuctionLotInfo) : int
      {
         var _loc2_:int = 0;
         if(!param1)
         {
            return 1;
         }
         _loc2_ = this.getEffectiveState(param1);
         if(_loc2_ == 0)
         {
            return param1.previewDuration > 0 ? param1.previewDuration : Math.max(1,param1.previewEndAt - (param1.bidEndAt - param1.previewDuration));
         }
         if(_loc2_ == 1)
         {
            return param1.bidDuration > 0 ? param1.bidDuration : 10;
         }
         return 1;
      }
      
      private function isManageLot(param1:AuctionLotInfo) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(!param1 || !API.dataCenter.stats)
         {
            return false;
         }
         _loc2_ = int(API.dataCenter.stats.id);
         _loc3_ = this.getEffectiveState(param1);
         if(param1.sellerId == _loc2_)
         {
            return true;
         }
         if(_loc3_ == 2 && param1.highestBidderId == _loc2_)
         {
            return true;
         }
         return false;
      }
      
      public function refreshTimedState() : void
      {
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         var _loc3_:String = null;
         while(_loc2_ < this.lots.length)
         {
            if(this.isManageLot(this.lots[_loc2_]))
            {
               _loc1_.push(this.lots[_loc2_]);
            }
            _loc2_++;
         }
         _loc3_ = this.getManageStateSignature(_loc1_);
         if(_loc3_ == this._manageStateSignature)
         {
            return;
         }
         this.myLots = _loc1_;
         this._manageStateSignature = _loc3_;
         if(UI.getInstance().content.auctionWindow)
         {
            UI.getInstance().content.auctionWindow.refreshData(this.lots,this.myLots,this.serverNow);
         }
      }
      
      private function getManageStateSignature(param1:Array) : String
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         var _loc4_:AuctionLotInfo = null;
         while(param1 && _loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_] as AuctionLotInfo;
            if(_loc4_)
            {
               _loc2_.push(_loc4_.lotId + ":" + this.getEffectiveState(_loc4_));
            }
            _loc3_++;
         }
         return _loc2_.join("|");
      }
      
      public function removeLotLocally(param1:int) : void
      {
         this.lots = this.removeLotFromList(this.lots,param1);
         this.myLots = this.removeLotFromList(this.myLots,param1);
         if(UI.getInstance().content.auctionWindow)
         {
            UI.getInstance().content.auctionWindow.refreshData(this.lots,this.myLots,this.serverNow);
         }
         if(UI.getInstance().content.auctionBidWindow && UI.getInstance().content.auctionBidWindow.lotId == param1)
         {
            UI.getInstance().content.setDOShow2(UI.getInstance().content.auctionBidWindow,false);
         }
      }
      
      private function removeLotFromList(param1:Array, param2:int) : Array
      {
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         if(param1 == null)
         {
            return [];
         }
         while(_loc4_ < param1.length)
         {
            if(param1[_loc4_].lotId != param2)
            {
               _loc3_.push(param1[_loc4_]);
            }
            _loc4_++;
         }
         return _loc3_;
      }
   }
}

