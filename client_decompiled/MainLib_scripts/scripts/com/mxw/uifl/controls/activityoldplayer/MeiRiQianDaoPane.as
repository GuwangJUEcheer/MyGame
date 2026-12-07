package com.mxw.uifl.controls.activityoldplayer
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class MeiRiQianDaoPane extends MUIComponent
   {
      
      private var selectCls:Class;
      
      private var initOk:Boolean;
      
      private var prizePane:Sprite;
      
      private var timerLabel:MGlowLabel;
      
      private var wkCls:Class;
      
      private var oldPlayerManger:OldPlayerActivityManager = OldPlayerActivityManager.getInstance();
      
      private var numCls:Class;
      
      private var timer:Timer;
      
      private var finalGift:SimpleItemCell;
      
      private var lingQuBtn:MButton3;
      
      private var noSelectCls:Class;
      
      private var weekTitle:Sprite;
      
      private var time:int;
      
      private var _lastTime:Number;
      
      private var weekDays:Array = [];
      
      private var _scCell:SimpleItemCell;
      
      private var duiGouCls:Class;
      
      private var numBgArr:Array = [];
      
      private var riliPane:Sprite;
      
      public function MeiRiQianDaoPane()
      {
         this.oldPlayerManger.loadEtcConfig();
         super();
      }
      
      private function isActivityDay(param1:int) : Boolean
      {
         var _loc2_:Boolean = false;
         if(param1 >= this.oldPlayerManger.activityBeginDay && param1 <= this.oldPlayerManger.activityEndDay)
         {
            _loc2_ = true;
         }
         return _loc2_;
      }
      
      private function updateBtnStats() : void
      {
         switch(this.oldPlayerManger.qianDaoState)
         {
            case 0:
               this.lingQuBtn.text = LangUtil.get("OLDPLAYER_QIANDAO_BTN");
               this.lingQuBtn.enabled = true;
               if(this.time <= 0)
               {
                  this.timerLabel.color = UIConfig.UI_GREEN;
                  this.timerLabel.text = LangUtil.get("OLDPLAYER_QIANDAO_TIP");
               }
               break;
            case 1:
               this.lingQuBtn.text = LangUtil.get("OLDPLAYER_QIANDAO_BTN");
               this.lingQuBtn.enabled = true;
               this.timerLabel.color = UIConfig.UI_GREEN;
               this.timerLabel.text = LangUtil.get("OLDPLAYER_QIANDAO_TIP");
               break;
            case 2:
               this.lingQuBtn.text = LangUtil.get("PRIZE_GETED");
               this.lingQuBtn.enabled = false;
               this.timerLabel.color = UIConfig.UI_GREEN;
               this.timerLabel.text = LangUtil.get("OLDPLAYER_QIANDAO_TIP");
               this.stopTimer();
         }
         if(this.oldPlayerManger.qianDaoDays.length > 7)
         {
            if(this.finalGift)
            {
               if(this.contains(this.finalGift))
               {
                  removeChild(this.finalGift);
               }
            }
            this.lingQuBtn.text = LangUtil.get("PRIZE_GETED");
            this.lingQuBtn.enabled = false;
            this.stopTimer();
         }
      }
      
      private function checkFinalGift(param1:Array) : Boolean
      {
         var _loc2_:Boolean = true;
         var _loc3_:int = int(param1.length);
         var _loc4_:int = this.oldPlayerManger.firstQianDaoDay;
         var _loc5_:int = 1;
         while(_loc5_ < _loc3_)
         {
            if(param1[_loc5_] != _loc4_ + _loc5_)
            {
               _loc2_ = false;
            }
            _loc5_++;
         }
         var _loc6_:Boolean = false;
         if(this.oldPlayerManger.currDay == this.oldPlayerManger.firstQianDaoDay + 6 && param1.length >= 6)
         {
            _loc6_ = true;
         }
         return _loc2_ && _loc6_;
      }
      
      private function formatNumber(param1:int) : String
      {
         return param1 > 9 ? String(param1) : "0" + param1 + "";
      }
      
      override protected function createChildren() : void
      {
         setSize(415,300);
         if(!this.timer)
         {
            this.timer = new Timer(1000);
            this.timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         }
         this.initOk = false;
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_OldPlayerHuiGui_yue",true);
         if(_loc1_.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(this.time <= 0)
         {
            this.stopTimer();
            this.updateBtnStats();
            return;
         }
         var _loc2_:Number = getTimer();
         var _loc3_:int = Math.floor((_loc2_ - this._lastTime) / 1000);
         this._lastTime = _loc2_;
         if(_loc3_ >= 1)
         {
            this.time -= _loc3_;
            this.oldPlayerManger.qianDaoTime = this.time;
            _loc4_ = this.time / 3600;
            _loc5_ = (this.time - _loc4_ * 3600) / 60;
            _loc6_ = this.time - _loc4_ * 3600 - _loc5_ * 60;
            if(this.timerLabel)
            {
               this.timerLabel.text = CN.replaceString(LangUtil.get("OLDPLAYER_QIANDAO_DESC"),this.formatNumber(_loc4_),this.formatNumber(_loc5_),this.formatNumber(_loc6_));
            }
         }
      }
      
      private function initUIPane() : void
      {
         var _loc4_:MGlowLabel = null;
         var _loc5_:uint = 0;
         var _loc6_:Sprite = null;
         var _loc1_:Sprite = this.getMonthIcon(this.oldPlayerManger.currMonth);
         addChild(_loc1_);
         _loc1_.x = UIConfig.BORDER_GAP;
         this.weekTitle = new this.wkCls() as Sprite;
         this.weekTitle.width = 415;
         this.weekTitle.x = 0;
         this.weekTitle.y = _loc1_.height + UIConfig.BORDER_GAP;
         addChild(this.weekTitle);
         var _loc2_:Array = LangUtil.get("OLDPLAYER_WEEKDAYS_LABEL").split("#");
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = new MGlowLabel();
            _loc4_.adjustContent = false;
            _loc4_.align = "left";
            _loc4_.fontSize = 14;
            _loc4_.width = 40;
            _loc4_.height = 20;
            _loc4_.text = _loc2_[_loc3_];
            _loc4_.color = 16775101;
            _loc4_.setPosition(_loc3_ * 59 + 15,this.weekTitle.y + UIConfig.BORDER_GAP);
            addChild(_loc4_);
            this.weekDays.push(_loc4_);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < 6)
         {
            _loc5_ = 0;
            while(_loc5_ < 7)
            {
               _loc6_ = new this.noSelectCls() as Sprite;
               addChildAt(_loc6_,0);
               _loc6_.x = _loc5_ * _loc6_.width + 1;
               _loc6_.y = _loc3_ * _loc6_.height + this.weekTitle.y + this.weekTitle.height;
               this.numBgArr.push(_loc6_);
               _loc5_++;
            }
            _loc3_++;
         }
         this.riliPane = new Sprite();
         addChild(this.riliPane);
         this.drawRiLi();
         this.prizePane = new Sprite();
         addChild(this.prizePane);
         this.updatePrize();
         this.initOk = true;
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         if(this.time > 0)
         {
            API.ui.addNotice(LangUtil.get("OLDPLAYER_PRIZE_TISHI"));
            return;
         }
         this.oldPlayerManger.requestHuiGuiQianDaoGift(1);
      }
      
      private function updateTime() : void
      {
         this.time = this.oldPlayerManger.qianDaoTime;
         this._lastTime = getTimer();
         if(!this.timer.running && this.time > 0 && this.oldPlayerManger.qianDaoState != 2)
         {
            this.timer.start();
         }
         if(this.timer.running && this.time <= 0)
         {
            this.stopTimer();
         }
      }
      
      private function onComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onComplete);
         }
         this.numCls = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_Numbg") as Class;
         this.noSelectCls = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_NoSelectBg") as Class;
         this.selectCls = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_SelectBg") as Class;
         this.wkCls = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_titleBg") as Class;
         this.duiGouCls = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_DuiGou") as Class;
         this.initUIPane();
      }
      
      private function updatePrize() : void
      {
         var _loc4_:ItemData = null;
         if(!this.oldPlayerManger.qianDaoDays)
         {
            return;
         }
         while(this.prizePane.numChildren > 0)
         {
            this.prizePane.removeChildAt(0);
         }
         var _loc1_:Boolean = this.oldPlayerManger.qianDaoDays.length >= 7;
         if(_loc1_ && this.oldPlayerManger.currDay > this.oldPlayerManger.qianDaoDays[6])
         {
            return;
         }
         this.timerLabel = new MGlowLabel();
         this.timerLabel.adjustContent = false;
         this.timerLabel.width = 200;
         this.timerLabel.height = 20;
         this.timerLabel.color = UIConfig.UI_YELLOW;
         this.timerLabel.setPosition(5,260);
         this.timerLabel.text = CN.replaceString(LangUtil.get("OLDPLAYER_QIANDAO_DESC"),"00","00","00");
         this.prizePane.addChild(this.timerLabel);
         this._scCell = new SimpleItemCell();
         this._scCell.setPosition(this.timerLabel.x,this.timerLabel.y + 25);
         this.prizePane.addChild(this._scCell);
         var _loc2_:int = this.oldPlayerManger.qianDaoDays.indexOf(this.oldPlayerManger.currDay);
         if(_loc2_ == -1)
         {
            _loc2_ = int(this.oldPlayerManger.qianDaoDays.length);
         }
         if(_loc2_ > 6)
         {
            _loc2_ = 6;
         }
         var _loc3_:ItemData = ItemFactory.createSingleItem(this.oldPlayerManger.qianDaoLiBaoArr[_loc2_].itemId);
         _loc3_.canTrade = false;
         this._scCell.itemData = _loc3_;
         if(this.checkFinalGift(this.oldPlayerManger.qianDaoDays))
         {
            this.finalGift = new SimpleItemCell();
            this.finalGift.setPosition(this.timerLabel.x + this._scCell.width + 2,this.timerLabel.y + 25);
            _loc4_ = ItemFactory.createSingleItem(this.oldPlayerManger.finalLiBaoId);
            _loc4_.canTrade = false;
            this.finalGift.itemData = _loc4_;
            this.prizePane.addChild(this.finalGift);
         }
         this.lingQuBtn = new MButtonF();
         this.lingQuBtn.width = UIConfig.btn_width_three;
         this.lingQuBtn.x = 410 - UIConfig.btn_width_three;
         this.lingQuBtn.y = 295;
         this.prizePane.addChild(this.lingQuBtn);
         this.lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         this.updateBtnStats();
      }
      
      public function update() : void
      {
         this.updateTime();
         if(!this.initOk)
         {
            return;
         }
         if(this.oldPlayerManger.qianDaoDays.length > 7)
         {
            return;
         }
         this.drawRiLi();
         this.updatePrize();
      }
      
      private function stopTimer() : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
         }
      }
      
      private function checkQianDao(param1:int) : Boolean
      {
         return this.oldPlayerManger.qianDaoDays.indexOf(param1) == -1 ? false : true;
      }
      
      private function removeSprite(param1:Sprite) : void
      {
         if(param1)
         {
            if(param1.parent)
            {
               param1.parent.removeChild(param1);
            }
         }
      }
      
      private function getMonthIcon(param1:int) : Sprite
      {
         var _loc8_:Class = null;
         var _loc9_:Sprite = null;
         var _loc2_:Sprite = new Sprite();
         var _loc3_:String = String(param1 + 1);
         var _loc4_:Array = _loc3_.split("");
         var _loc5_:uint = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc8_ = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_" + _loc4_[_loc5_]) as Class;
            _loc9_ = new _loc8_() as Sprite;
            _loc2_.addChild(_loc9_);
            _loc9_.x = _loc5_ * _loc9_.width;
            _loc9_.y = 3;
            if(String(_loc4_[_loc5_]) != "1")
            {
               _loc9_.x -= 5;
            }
            _loc5_++;
         }
         var _loc6_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_yue") as Class;
         var _loc7_:Sprite = new _loc6_() as Sprite;
         _loc2_.addChild(_loc7_);
         if(_loc4_.length > 1)
         {
            _loc7_.x = 2 * _loc9_.width - 6;
         }
         else
         {
            _loc7_.x = _loc9_.width - 6;
         }
         return _loc2_;
      }
      
      private function drawRiLi() : void
      {
         var _loc3_:int = 0;
         var _loc6_:uint = 0;
         var _loc7_:int = 0;
         var _loc8_:MGlowLabel = null;
         var _loc9_:Sprite = null;
         var _loc10_:Sprite = null;
         var _loc11_:Sprite = null;
         while(this.riliPane.numChildren > 0)
         {
            this.riliPane.removeChildAt(0);
         }
         var _loc1_:int = this.oldPlayerManger.getCurMonthDays(this.oldPlayerManger.currYear,this.oldPlayerManger.currMonth);
         var _loc2_:int = 0;
         _loc3_ = 0;
         var _loc4_:Date = new Date(this.oldPlayerManger.currYear,this.oldPlayerManger.currMonth,1);
         var _loc5_:Number;
         _loc3_ = _loc5_ = _loc4_.getDay();
         _loc6_ = 0;
         while(_loc6_ < _loc1_)
         {
            _loc7_ = _loc6_ + 1;
            _loc4_ = new Date(this.oldPlayerManger.currYear,this.oldPlayerManger.currMonth,_loc7_);
            _loc5_ = _loc4_.getDay();
            _loc8_ = new MGlowLabel();
            _loc8_.adjustContent = false;
            _loc8_.fontSize = 12;
            _loc8_.width = UIConfig.btn_width_two;
            _loc8_.height = 20;
            _loc8_.text = String(_loc7_);
            _loc8_.setPosition(this.weekDays[_loc5_].x + 8,_loc2_ * 30 + this.weekTitle.y + this.weekTitle.height + 5);
            if(_loc5_ == 6)
            {
               _loc2_ += 1;
            }
            if(this.isActivityDay(_loc7_))
            {
               _loc9_ = new this.numCls() as Sprite;
               _loc9_.x = this.numBgArr[_loc6_ + _loc3_].x;
               _loc9_.y = this.numBgArr[_loc6_ + _loc3_].y;
               this.riliPane.addChild(_loc9_);
               _loc8_.color = UIConfig.UI_YELLOW;
               this.removeSprite(this.numBgArr[_loc6_ + _loc3_]);
            }
            else
            {
               _loc8_.color = UIConfig.UI_HUI_SE;
            }
            if(this.isActivityDay(this.oldPlayerManger.currDay) && _loc7_ == this.oldPlayerManger.currDay)
            {
               _loc10_ = new this.selectCls() as Sprite;
               _loc10_.x = this.numBgArr[_loc6_ + _loc3_].x;
               _loc10_.y = this.numBgArr[_loc6_ + _loc3_].y;
               this.riliPane.addChild(_loc10_);
               this.removeSprite(this.numBgArr[_loc6_ + _loc3_]);
            }
            if(this.oldPlayerManger.qianDaoDays)
            {
               if(this.checkQianDao(_loc7_))
               {
                  _loc11_ = new this.duiGouCls() as Sprite;
                  _loc11_.x = this.numBgArr[_loc6_ + _loc3_].x + 10;
                  _loc11_.y = this.numBgArr[_loc6_ + _loc3_].y + 5;
                  this.riliPane.addChild(_loc11_);
               }
            }
            this.riliPane.addChild(_loc8_);
            _loc6_++;
         }
      }
   }
}

