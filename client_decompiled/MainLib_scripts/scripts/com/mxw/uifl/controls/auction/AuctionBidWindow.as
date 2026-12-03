package com.mxw.uifl.controls.auction
{
   import com.mxw.common.API;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.game.ui.UI;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class AuctionBidWindow extends UIWindow
   {
      
      private var _titleLabel:MLabel;
      
      private var _itemBox:Sprite;
      
      private var _itemCell:SimpleItemCell;
      
      private var _itemNameLabel:MLabel;
      
      private var _progressTipLabel:MLabel;
      
      private var _progressBg:Sprite;
      
      private var _progressFill:Sprite;
      
      private var _progressText:MLabel;
      
      private var _infoBox:Sprite;
      
      private var _highestBidderTitle:MLabel;
      
      private var _highestBidderValue:MLabel;
      
      private var _highestPriceTitle:MLabel;
      
      private var _highestPriceValue:MLabel;
      
      private var _bidBtn:MButton3;
      
      private var _lightCheck:MCheckBox;
      
      private var _limitNote:MLabel;
      
      private var _lot:AuctionLotInfo;
      
      private var _timer:Timer;
      
      private var _pendingCancelLotId:int = 0;
      
      public function AuctionBidWindow()
      {
         super(438,392,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "竞拍窗口";
         this.buildUI();
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler,false,0,true);
         addEventListener(Event.ADDED_TO_STAGE,this.addStageHandler,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.removeStageHandler,false,0,true);
      }
      
      private function buildUI() : void
      {
         this._titleLabel = this.makeLabel("竞拍进行中...",_contentBg.x + 10,_contentBg.y + 6,UIConfig.UI_ORANGE,_contentBg.width - 20,"center",13);
         addChild(this._titleLabel);
         this._itemBox = this.drawBox(_contentBg.x + 120,_contentBg.y + 28,186,112);
         addChild(this._itemBox);
         this._itemCell = new SimpleItemCell(true,true);
         this._itemCell.setSize(40,40);
         this._itemCell.x = this._itemBox.x + (this._itemBox.width - this._itemCell.width) / 2;
         this._itemCell.y = this._itemBox.y + 34;
         this._itemCell.countLabel.width = 18;
         this._itemCell.countLabel.height = 18;
         this._itemCell.countLabel.x = this._itemCell.width - 20;
         this._itemCell.countLabel.y = this._itemCell.height - 20;
         addChild(this._itemCell);
         this._itemNameLabel = this.makeLabel("",this._itemBox.x + 10,this._itemBox.y + 90,UIConfig.UI_ORANGE,this._itemBox.width - 20,"center",12);
         addChild(this._itemNameLabel);
         this._progressBg = this.drawProgressBox(_contentBg.x + 20,_contentBg.y + 152,_contentBg.width - 40,28);
         addChild(this._progressBg);
         this._progressFill = new Sprite();
         this._progressFill.x = this._progressBg.x + 2;
         this._progressFill.y = this._progressBg.y + 2;
         addChild(this._progressFill);
         this._progressText = this.makeLabel("00:00",this._progressBg.x,this._progressBg.y + 4,UIConfig.UI_WHITE,this._progressBg.width,"center",13);
         addChild(this._progressText);
         this._infoBox = this.drawBox(_contentBg.x + 20,_contentBg.y + 190,_contentBg.width - 40,82);
         addChild(this._infoBox);
         this._highestBidderTitle = this.makeLabel("最高竞拍者",this._infoBox.x + 12,this._infoBox.y + 12,UIConfig.UI_WHITE,150,"center",12);
         this._highestPriceTitle = this.makeLabel("最高竞拍价",this._infoBox.x + this._infoBox.width - 162,this._infoBox.y + 12,UIConfig.UI_WHITE,150,"center",12);
         this._highestBidderValue = this.makeLabel("--",this._infoBox.x + 12,this._infoBox.y + 40,UIConfig.UI_ORANGE,150,"center",12);
         this._highestPriceValue = this.makeLabel("--",this._infoBox.x + this._infoBox.width - 162,this._infoBox.y + 40,UIConfig.UI_ORANGE,150,"center",12);
         addChild(this._highestBidderTitle);
         addChild(this._highestPriceTitle);
         addChild(this._highestBidderValue);
         addChild(this._highestPriceValue);
         this._bidBtn = this.makeButton("立即竞拍",_contentBg.x + (_contentBg.width - 150) / 2,_contentBg.y + 280,150,this.bidHandler);
         addChild(this._bidBtn);
         this._lightCheck = new MCheckBoxF();
         this._lightCheck.text = "点天灯";
         this._lightCheck.x = this._bidBtn.x - 86;
         this._lightCheck.y = this._bidBtn.y + 5;
         addChild(this._lightCheck);
         this._limitNote = this.makeLabel("每次加价不得低于5%",this._bidBtn.x + this._bidBtn.width + 8,this._bidBtn.y + 6,UIConfig.UI_ORANGE,120,"left",12);
         addChild(this._limitNote);
      }
      
      private function drawBox(param1:Number, param2:Number, param3:Number, param4:Number) : Sprite
      {
         var _loc5_:Sprite = new Sprite();
         _loc5_.x = param1;
         _loc5_.y = param2;
         var _loc6_:MYellow_background = new MYellow_background();
         _loc6_.width = param3;
         _loc6_.height = param4;
         _loc5_.addChild(_loc6_);
         _loc5_.graphics.lineStyle(2,12092939,1);
         _loc5_.graphics.beginFill(0,0);
         _loc5_.graphics.drawRect(0,0,param3,param4);
         _loc5_.graphics.endFill();
         return _loc5_;
      }
      
      private function drawProgressBox(param1:Number, param2:Number, param3:Number, param4:Number) : Sprite
      {
         var _loc5_:Sprite = new Sprite();
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.graphics.lineStyle(2,12092939,1);
         _loc5_.graphics.beginFill(1057855,0.45);
         _loc5_.graphics.drawRoundRect(0,0,param3,param4,14,14);
         _loc5_.graphics.endFill();
         return _loc5_;
      }
      
      private function makeLabel(param1:String, param2:Number, param3:Number, param4:uint, param5:Number, param6:String, param7:Number = 12) : MLabel
      {
         var _loc8_:MLabel = new MGlowLabel();
         _loc8_.text = param1;
         _loc8_.x = param2;
         _loc8_.y = param3;
         _loc8_.width = param5;
         _loc8_.fontSize = param7;
         _loc8_.align = param6;
         _loc8_.color = param4;
         _loc8_.adjustContent = false;
         _loc8_.showTip = false;
         return _loc8_;
      }
      
      private function makeButton(param1:String, param2:Number, param3:Number, param4:Number, param5:Function) : MButton3
      {
         var _loc6_:MButton3 = new MButtonF();
         _loc6_.text = param1;
         _loc6_.x = param2;
         _loc6_.y = param3;
         _loc6_.width = param4;
         _loc6_.addEventListener(MouseEvent.CLICK,param5,false,0,true);
         return _loc6_;
      }
      
      override protected function onMouseDownHandler(param1:MouseEvent) : void
      {
         super.onMouseDownHandler(param1);
         if(parent && parent.contains(this))
         {
            parent.setChildIndex(this,parent.numChildren - 1);
         }
      }
      
      public function setData(param1:AuctionLotInfo) : void
      {
         this._lot = param1;
         if(!this._lot)
         {
            return;
         }
         this._itemCell.itemData = this._lot.itemData;
         this._itemCell.countLabel.text = this._lot.itemCount > 1 ? this._lot.itemCount : " ";
         this._itemNameLabel.text = this._lot.itemName;
         this.refreshView();
      }
      
      public function get lotId() : int
      {
         return this._lot ? this._lot.lotId : 0;
      }
      
      private function refreshView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(!this._lot)
         {
            return;
         }
         _loc4_ = AuctionDataManager.getInstance().getCurrentServerTime();
         _loc5_ = AuctionDataManager.getInstance().getEffectiveState(this._lot,_loc4_);
         _loc3_ = AuctionDataManager.getInstance().getPhaseRemainSeconds(this._lot,_loc4_);
         _loc2_ = AuctionDataManager.getInstance().getPhaseTotalSeconds(this._lot);
         this._titleLabel.text = _loc5_ == 1 ? "开始竞拍..." : (_loc5_ == 0 ? "即将开始竞拍..." : "竞拍已结束");
         if(API.dataCenter.stats && this._lot.sellerId == API.dataCenter.stats.id)
         {
            this._bidBtn.text = _loc5_ == 0 ? "下架" : (_loc5_ == 1 ? "下架" : "等待开拍");
            this._bidBtn.enabled = _loc5_ == 0 || _loc5_ == 1;
         }
         else
         {
            this._bidBtn.text = _loc5_ == 1 ? "立即竞拍" : "等待开拍";
            this._bidBtn.enabled = _loc5_ == 1;
         }
         this._progressFill.graphics.clear();
         _loc1_ = Math.max(0,(this._progressBg.width - 4) * (_loc2_ > 0 ? _loc3_ / _loc2_ : 0));
         if(_loc1_ > 0)
         {
            this._progressFill.graphics.beginFill(_loc5_ == 1 ? 3111935 : 7317759,1);
            this._progressFill.graphics.drawRoundRect(0,0,_loc1_,24,12,12);
            this._progressFill.graphics.endFill();
         }
         this._progressText.text = this.formatRemain(_loc3_);
         this._highestBidderValue.text = this._lot.highestBidderName == "" ? "暂无" : this._lot.highestBidderName;
         this._highestPriceValue.text = this._lot.displayBid + " 元宝";
      }
      
      private function formatRemain(param1:int) : String
      {
         var _loc2_:int = int(param1 / 60);
         var _loc3_:int = int(param1 % 60);
         return this.pad(_loc2_) + ":" + this.pad(_loc3_);
      }
      
      private function pad(param1:int) : String
      {
         return param1 < 10 ? "0" + param1 : param1;
      }
      
      private function addStageHandler(param1:Event) : void
      {
         this._timer.start();
      }
      
      private function removeStageHandler(param1:Event) : void
      {
         this._timer.stop();
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         this.refreshView();
      }
      
      private function bidHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(!this._lot)
         {
            return;
         }
         _loc3_ = AuctionDataManager.getInstance().getEffectiveState(this._lot);
         if(API.dataCenter.stats && this._lot.sellerId == API.dataCenter.stats.id)
         {
            if(_loc3_ == 0)
            {
               API.client.requestAuctionCancel(this._lot.lotId);
               AuctionDataManager.getInstance().removeLotLocally(this._lot.lotId);
               return;
            }
            if(_loc3_ == 1)
            {
               this._pendingCancelLotId = this._lot.lotId;
               this.showCancelConfirmDialog();
               return;
            }
            return;
         }
         if(_loc3_ != 1)
         {
            return;
         }
         _loc2_ = this._lot.nextBid;
         if(this._lightCheck.selected)
         {
            _loc2_ = Math.max(_loc2_,int(Math.ceil(this._lot.displayBid * 1.05)));
         }
         API.client.requestAuctionBid(this._lot.lotId,_loc2_,this._lightCheck.selected);
      }
      
      private function confirmCancelBidLot(param1:int) : void
      {
         if(param1 == MDialog.OK && this._pendingCancelLotId > 0)
         {
            API.client.requestAuctionCancel(this._pendingCancelLotId);
            AuctionDataManager.getInstance().removeLotLocally(this._pendingCancelLotId);
         }
         this._pendingCancelLotId = 0;
      }
      
      private function showCancelConfirmDialog() : void
      {
         var _loc1_:MDialog = MDialog.showMessageDialog("该道具已经进入竞拍阶段，反悔取消将产生2000元宝违约金，确定继续取消吗？",stage,this.confirmCancelBidLot,true,MDialog.OK | MDialog.CANCEL);
         if(_loc1_ && _loc1_.parent && UI.getInstance().content.contains(_loc1_.parent))
         {
            UI.getInstance().content.setChildIndex(_loc1_.parent,UI.getInstance().content.numChildren - 1);
         }
      }
   }
}

