package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class HokageCharmWindow extends UIWindow
   {
      
      private static var _instance:HokageCharmWindow;
      
      private static const WINDOW_WIDTH:int = 432;
      
      private static const WINDOW_HEIGHT:int = 392;
      
      private static const ROW_HEIGHT:int = 42;
      
      private static const LIST_HEIGHT:int = ROW_HEIGHT * 5;
      
      private var _data:Object;
      
      private var _currentCharmLabel:MGlowLabel;
      
      private var _bonusPrefixLabel:MGlowLabel;
      
      private var _bonusPercentLabel:MGlowLabel;
      
      private var _summaryLabel:MGlowLabel;
      
      private var _nextTargetLabel:MGlowLabel;
      
      private var _progressTrack:Shape;
      
      private var _progressFill:Shape;
      
      private var _progressValueLabel:MGlowLabel;
      
      private var _scrollPane:ScrollPane;
      
      private var _listContainer:Sprite;
      
      private var _emptyLabel:MGlowLabel;
      
      private var _specialTitleLabel:MGlowLabel;
      
      private var _specialDescLabel:MGlowLabel;
      
      private var _specialSettingBtn:MButton3;
      
      private var _closeBtn:MButton3;
      
      private var _rows:Array;
      
      public function HokageCharmWindow()
      {
         super(WINDOW_WIDTH,WINDOW_HEIGHT,true);
         this._rows = [];
         this.createContent();
      }
      
      public static function show(param1:Object) : void
      {
         if(!_instance)
         {
            _instance = new HokageCharmWindow();
         }
         _instance.title = "藏品魅力奖励";
         if(!_instance.parent)
         {
            PopUpMananger.centerWindow(_instance,true);
         }
         _instance.setData(param1);
         API.client.requestHokageCollectionRewardInfo();
      }
      
      public static function updateIfShowing(param1:Object) : void
      {
         if(_instance && _instance.parent)
         {
            _instance.setData(param1);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.removeWindow(this);
      }
      
      private function createContent() : void
      {
         this._currentCharmLabel = this.createGlowLabel(18,44,108,20,UIConfig.UI_GREEN,"left");
         addChild(this._currentCharmLabel);
         this._bonusPrefixLabel = this.createGlowLabel(166,44,90,20,16777215,"left");
         addChild(this._bonusPrefixLabel);
         this._bonusPercentLabel = this.createGlowLabel(258,44,44,20,16777215,"left");
         addChild(this._bonusPercentLabel);
         this._summaryLabel = this.createGlowLabel(312,66,96,18,16773836,"right");
         addChild(this._summaryLabel);
         this._nextTargetLabel = this.createGlowLabel(18,66,290,18,16766720,"left");
         addChild(this._nextTargetLabel);
         this._progressTrack = new Shape();
         this._progressTrack.x = 18;
         this._progressTrack.y = 90;
         addChild(this._progressTrack);
         this._progressFill = new Shape();
         this._progressFill.x = 18;
         this._progressFill.y = 90;
         addChild(this._progressFill);
         this._progressValueLabel = this.createGlowLabel(18,89,392,18,16773836,"center");
         addChild(this._progressValueLabel);
         this._listContainer = new Sprite();
         this._scrollPane = new ScrollPane();
         this._scrollPane.x = 6;
         this._scrollPane.y = 118;
         this._scrollPane.width = 406;
         this._scrollPane.height = LIST_HEIGHT;
         this._scrollPane.source = this._listContainer;
         this._scrollPane.verticalScrollPolicy = ScrollPolicy.ON;
         this._scrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         addChild(this._scrollPane);
         this._emptyLabel = this.createGlowLabel(18,214,392,20,UIConfig.UI_ORANGE,"center");
         this._emptyLabel.text = "暂无魅力奖励配置";
         this._emptyLabel.visible = false;
         addChild(this._emptyLabel);
         this._specialTitleLabel = this.createGlowLabel(18,338,64,18,16773836,"left");
         this._specialTitleLabel.text = "特别奖励:";
         this._specialTitleLabel.visible = false;
         addChild(this._specialTitleLabel);
         this._specialDescLabel = this.createGlowLabel(84,338,212,18,16773836,"left");
         this._specialDescLabel.text = "达到对应魅力值后可解锁聊天颜色";
         this._specialDescLabel.visible = false;
         addChild(this._specialDescLabel);
         this._specialSettingBtn = new MButtonF();
         this._specialSettingBtn.width = 94;
         this._specialSettingBtn.text = "颜色设置";
         this._specialSettingBtn.x = 306;
         this._specialSettingBtn.y = 334;
         this._specialSettingBtn.visible = false;
         this._specialSettingBtn.addEventListener(MouseEvent.CLICK,this.onSpecialSettingClick,false,0,true);
         addChild(this._specialSettingBtn);
         this._closeBtn = new MButtonF();
         this._closeBtn.width = UIConfig.btn_width_four;
         this._closeBtn.text = "关闭";
         this._closeBtn.x = int((WINDOW_WIDTH - this._closeBtn.width) / 2);
         this._closeBtn.y = 366;
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseBtnClick,false,0,true);
         addChild(this._closeBtn);
         this.drawProgressTrack();
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:* = undefined;
         if(param1 == null)
         {
            this._data = {};
         }
         else
         {
            if(this._data == null)
            {
               this._data = {};
            }
            for(_loc2_ in param1)
            {
               this._data[_loc2_] = param1[_loc2_];
            }
         }
         this.updateHeader();
         this.updateRows();
         this.refreshSpecialRewardState();
      }
      
      private function createGlowLabel(param1:int, param2:int, param3:int, param4:int, param5:uint, param6:String) : MGlowLabel
      {
         var _loc7_:MGlowLabel = new MGlowLabel();
         _loc7_.setSize(param3,param4);
         _loc7_.setPosition(param1,param2);
         _loc7_.adjustContent = false;
         _loc7_.align = param6;
         _loc7_.color = param5;
         return _loc7_;
      }
      
      private function createRowText(param1:int, param2:int, param3:int, param4:int, param5:uint, param6:String) : TextField
      {
         var _loc7_:TextField = new TextField();
         var _loc8_:TextFormat = new TextFormat();
         _loc8_.size = 12;
         _loc8_.color = param5;
         _loc8_.bold = true;
         _loc8_.align = param6;
         _loc7_.defaultTextFormat = _loc8_;
         _loc7_.setTextFormat(_loc8_);
         _loc7_.mouseEnabled = false;
         _loc7_.selectable = false;
         _loc7_.autoSize = TextFieldAutoSize.NONE;
         _loc7_.x = param1;
         _loc7_.y = param2;
         _loc7_.width = param3;
         _loc7_.height = param4;
         return _loc7_;
      }
      
      private function drawProgressTrack() : void
      {
         this._progressTrack.graphics.clear();
         this._progressTrack.graphics.lineStyle(2,14135255,0.95);
         this._progressTrack.graphics.beginFill(1448474,0.96);
         this._progressTrack.graphics.drawRoundRect(0,0,392,16,10,10);
         this._progressTrack.graphics.endFill();
         this._progressTrack.graphics.lineStyle(1,6118754,0.9);
         this._progressTrack.graphics.drawRoundRect(2,2,388,12,8,8);
      }
      
      private function updateHeader() : void
      {
         var _loc1_:int = this.getCurrentCharm();
         var _loc2_:Array = this.getRewardList();
         var _loc3_:int = this.getLitRewardCount(_loc2_,_loc1_);
         var _loc4_:Object = this.getNextReward(_loc2_,_loc1_);
         var _loc5_:int = _loc2_.length > 0 ? int(_loc2_[_loc2_.length - 1].needCharm) : 0;
         var _loc6_:Number = _loc5_ > 0 ? Math.min(1,_loc1_ / _loc5_) : 0;
         var _loc7_:Boolean = _loc2_.length > 0 && _loc3_ >= _loc2_.length;
         var _loc8_:uint = _loc7_ ? UIConfig.UI_GREEN : 16773836;
         var _loc9_:String = this.formatCharmBonusPercent(_loc1_);
         this._currentCharmLabel.text = "当前魅力值：" + _loc1_;
         this._bonusPrefixLabel.text = "当前全属性加成：";
         this._bonusPercentLabel.text = _loc9_;
         this._bonusPercentLabel.color = _loc9_ == "0%" ? 16777215 : UIConfig.UI_GREEN;
         this._summaryLabel.text = "已点亮：" + _loc3_ + "/" + _loc2_.length;
         this._summaryLabel.color = _loc8_;
         this._nextTargetLabel.text = _loc4_ ? "每1万分全属性+0.5%    距离下一阶段：" + Math.max(0,int(_loc4_.needCharm) - _loc1_) : "每1万分全属性+0.5%    已达到全部魅力奖励档位";
         this._progressFill.graphics.clear();
         if(_loc6_ > 0)
         {
            this._progressFill.graphics.lineStyle(1,11914751,0.8);
            this._progressFill.graphics.beginFill(3449229,0.98);
            this._progressFill.graphics.drawRoundRect(0,0,392 * _loc6_,16,10,10);
            this._progressFill.graphics.endFill();
         }
         this._progressValueLabel.text = _loc5_ > 0 ? _loc1_ + "/" + _loc5_ : String(_loc1_);
         this._specialTitleLabel.color = _loc8_;
         this._specialDescLabel.color = _loc8_;
      }
      
      private function updateRows() : void
      {
         var _loc1_:Array = this.getRewardList();
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         while(this._listContainer.numChildren > 0)
         {
            this._listContainer.removeChildAt(0);
         }
         this._rows = [];
         this._emptyLabel.visible = _loc1_.length == 0;
         _loc3_ = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc2_ = this.createRow();
            _loc2_.holder.y = _loc3_ * ROW_HEIGHT;
            this._listContainer.addChild(_loc2_.holder);
            this._rows.push(_loc2_);
            this.applyRowData(_loc2_,_loc1_[_loc3_]);
            _loc3_++;
         }
         this._listContainer.graphics.clear();
         this._listContainer.graphics.beginFill(0,0);
         this._listContainer.graphics.drawRect(0,0,418,Math.max(LIST_HEIGHT,_loc1_.length * ROW_HEIGHT));
         this._listContainer.graphics.endFill();
         if(this._scrollPane)
         {
            this._scrollPane.update();
            this._scrollPane.verticalScrollPosition = 0;
         }
      }
      
      private function createRow() : Object
      {
         var _loc1_:Sprite = new Sprite();
         var _loc2_:Shape = new Shape();
         var _loc3_:TextField = this.createRowText(16,10,80,18,16766720,"left");
         var _loc4_:Sprite = new Sprite();
         _loc4_.x = 102;
         _loc4_.y = -2;
         var _loc5_:MButton3 = new MButtonF();
         var _loc7_:TextField = this.createRowText(322,10,56,18,UIConfig.UI_GREEN,"center");
         _loc2_.graphics.lineStyle(1,4605510,1);
         _loc2_.graphics.beginFill(1184274,0.55);
         _loc2_.graphics.drawRect(6,0,378,36);
         _loc2_.graphics.endFill();
         _loc1_.addChild(_loc2_);
         _loc1_.addChild(_loc3_);
         _loc1_.addChild(_loc4_);
         _loc5_.width = 56;
         _loc5_.x = 322;
         _loc5_.y = 7;
         _loc5_.isScale9Grid = false;
         _loc5_.addEventListener(MouseEvent.CLICK,this.onRewardClick,false,0,true);
         _loc1_.addChild(_loc5_);
         _loc7_.text = "已领取";
         _loc7_.visible = false;
         _loc1_.addChild(_loc7_);
         return {
            "holder":_loc1_,
            "needLabel":_loc3_,
            "itemContainer":_loc4_,
            "button":_loc5_,
            "claimedLabel":_loc7_
         };
      }
      
      private function applyRowData(param1:Object, param2:Object) : void
      {
         var _loc3_:Array = this.getRewardItems(param2);
         var _loc4_:Object = null;
         var _loc5_:PrizeItemCell = null;
         var _loc6_:* = undefined;
         TextField(param1.needLabel).text = int(param2.needCharm) + "魅力";
         while(Sprite(param1.itemContainer).numChildren > 0)
         {
            _loc4_ = Sprite(param1.itemContainer).removeChildAt(0);
            if(_loc4_ is PrizeItemCell)
            {
               PrizeItemCell(_loc4_).removeData();
            }
         }
         _loc6_ = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc4_ = _loc3_[_loc6_];
            _loc5_ = new PrizeItemCell();
            _loc5_.x = int(_loc6_) * 45;
            _loc5_.setCellValue(this.createDisplayItem(_loc4_));
            _loc5_.setPic();
            Sprite(param1.itemContainer).addChild(_loc5_);
            _loc6_++;
         }
         param1.button.name = "reward_" + int(param2.rewardId);
         if(Boolean(this._data) && Boolean(this._data.readOnly))
         {
            param1.button.visible = false;
            param1.claimedLabel.visible = false;
         }
         else if(Boolean(param2.claimed))
         {
            param1.button.visible = false;
            param1.claimedLabel.visible = true;
         }
         else
         {
            param1.claimedLabel.visible = false;
            param1.button.visible = true;
            if(Boolean(param2.canGain))
            {
               param1.button.text = "领取奖励";
               param1.button.enabled = true;
            }
            else
            {
               param1.button.text = "未达成";
               param1.button.enabled = false;
            }
         }
      }
      
      private function createDisplayItem(param1:Object) : Object
      {
         var _loc2_:Object = null;
         if(!param1)
         {
            return null;
         }
         _loc2_ = ItemFactory.createSingleItem(int(param1.itemId));
         _loc2_.count = int(param1.count);
         _loc2_.canTrade = false;
         return _loc2_;
      }
      
      private function onRewardClick(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(Boolean(this._data) && Boolean(this._data.readOnly))
         {
            return;
         }
         _loc2_ = int(String(param1.currentTarget.name).split("_")[1]);
         if(_loc2_ > 0)
         {
            API.client.requestHokageCollectionClaimReward(_loc2_);
         }
      }
      
      private function onSpecialSettingClick(param1:MouseEvent) : void
      {
         if(Boolean(this._data) && Boolean(this._data.readOnly))
         {
            return;
         }
         if(this.getChatColorOptions().length == 0)
         {
            return;
         }
         HokageCharmColorWindow.show(this._data);
      }
      
      private function getRewardList() : Array
      {
         if(this._data && this._data.hasOwnProperty("rewardList") && this._data.rewardList is Array)
         {
            return this._data.rewardList as Array;
         }
         return [];
      }
      
      private function getRewardItems(param1:Object) : Array
      {
         if(param1 && param1.hasOwnProperty("items") && param1.items is Array)
         {
            return param1.items as Array;
         }
         return [];
      }
      
      private function getChatColorOptions() : Array
      {
         if(this._data && this._data.hasOwnProperty("chatColorOptions") && this._data.chatColorOptions is Array)
         {
            return this._data.chatColorOptions as Array;
         }
         return [];
      }
      
      private function getUnlockedChatColorCount() : int
      {
         var _loc1_:Array = this.getChatColorOptions();
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         for each(_loc3_ in _loc1_)
         {
            if(Boolean(_loc3_) && Boolean(_loc3_.unlocked))
            {
               _loc2_++;
            }
         }
         return _loc2_;
      }
      
      private function refreshSpecialRewardState() : void
      {
         var _loc1_:Array = this.getChatColorOptions();
         var _loc2_:int = this.getUnlockedChatColorCount();
         var _loc3_:Boolean = _loc1_.length > 0;
         this._specialTitleLabel.visible = _loc3_;
         this._specialDescLabel.visible = _loc3_;
         this._specialSettingBtn.visible = _loc3_;
         if(!_loc3_)
         {
            return;
         }
         this._specialDescLabel.text = _loc2_ > 0 ? "已解锁角色名与聊天颜色，可自由切换" : "达到对应魅力值后可解锁聊天颜色";
         this._specialSettingBtn.enabled = !Boolean(this._data) || !Boolean(this._data.readOnly);
      }
      
      private function getCurrentCharm() : int
      {
         if(this._data && this._data.hasOwnProperty("currentCharm"))
         {
            return int(this._data.currentCharm);
         }
         if(this._data && this._data.hasOwnProperty("totalCharm"))
         {
            return int(this._data.totalCharm);
         }
         return 0;
      }
      
      private function formatCharmBonusPercent(param1:int) : String
      {
         var _loc2_:Number = int(Math.max(0,param1) / 10000) * 0.5;
         return _loc2_.toFixed(1) + "%";
      }
      
      private function getLitRewardCount(param1:Array, param2:int) : int
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         for each(_loc4_ in param1)
         {
            if(Boolean(_loc4_.claimed) || param2 >= int(_loc4_.needCharm))
            {
               _loc3_++;
            }
         }
         return _loc3_;
      }
      
      private function getNextReward(param1:Array, param2:int) : Object
      {
         var _loc3_:Object = null;
         for each(_loc3_ in param1)
         {
            if(param2 < int(_loc3_.needCharm))
            {
               return _loc3_;
            }
         }
         return null;
      }
   }
}

