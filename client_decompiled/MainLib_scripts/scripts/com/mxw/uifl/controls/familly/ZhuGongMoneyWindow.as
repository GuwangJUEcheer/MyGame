package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ZhuGongMoneyWindow extends UIWindow
   {
      
      private var _cancelBtn:MButton3;
      
      private var _moneyInput:MTextInput2;
      
      private var _okBtn:MButton3;
      
      private var _plusBtn:MButton3;
      
      private var _borderSkin:DisplayObject;
      
      private var _step:int = 10000;
      
      private var _gongXianInput:MTextInput2;
      
      private var _minMoney:int = 10000;
      
      private var _minusBtn:MButton3;
      
      private var _maxBtn:MButton3;
      
      private var _textArea:TextArea2;
      
      private var _totalMoney:Number = 100000;
      
      public function ZhuGongMoneyWindow()
      {
         super(276,214,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.removeWindow(this);
         super.onCloseBtnClick(param1);
         this._gongXianInput.text = this._minMoney + "";
      }
      
      private function clickOkBtnHandler(param1:MouseEvent) : void
      {
         if(Number(this._gongXianInput.text) > this._totalMoney || this._totalMoney < this._minMoney)
         {
            API.ui.addNotice(CN.UNION_QUITE_SORRY_NOT_COIN_YOU);
            return;
         }
         API.client.requestBanghuiContribution([{
            "itemid":0,
            "count":Number(this._gongXianInput.text)
         }]);
         this.onCloseBtnClick(null);
      }
      
      private function updateButtonState() : void
      {
         var _loc1_:Number = NaN;
         if(this._totalMoney < this._minMoney)
         {
            this._plusBtn.enabled = this._minusBtn.enabled = this._maxBtn.enabled = this._okBtn.enabled = false;
         }
         else
         {
            _loc1_ = Number(this._gongXianInput.text);
            if(_loc1_ < this._totalMoney)
            {
               this._maxBtn.enabled = this._plusBtn.enabled = true;
            }
            else
            {
               this._maxBtn.enabled = this._plusBtn.enabled = false;
            }
            if(_loc1_ > this._minMoney)
            {
               this._minusBtn.enabled = true;
            }
            else
            {
               this._minusBtn.enabled = false;
            }
            this._okBtn.enabled = true;
         }
      }
      
      public function initView() : void
      {
         this._totalMoney = API.dataCenter.cocoNuts;
         this._moneyInput.text = this._totalMoney + "";
         this.updateButtonState();
      }
      
      private function clickCancelBtnHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         super.createChildren();
         title = CN.ZUGONGLING_WINDOW_TITLE;
         this._borderSkin = new MPane_background();
         this._borderSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._borderSkin.height = _contentBg.height - UIConfig.BORDER_GAP - 40;
         this._borderSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._borderSkin.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this._borderSkin);
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.adjustContent = false;
         _loc1_.width = 237;
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.setPosition(this._borderSkin.x + UIConfig.BORDER_GAP,this._borderSkin.y);
         _loc1_.text = CN.PACK_MONEY;
         addChild(_loc1_);
         this._moneyInput = new MTextInput2();
         this._moneyInput.enableInput = false;
         this._moneyInput.paddingLeft = 20;
         this._moneyInput.align = "left";
         this._moneyInput.textField.restrict = "0-9";
         this._moneyInput.setPosition((_width - this._moneyInput.width) / 2,_loc1_.y + 24);
         addChild(this._moneyInput);
         _loc2_ = new MIconGoldCoinF();
         _loc2_.x = this._moneyInput.x + 2;
         _loc2_.y = this._moneyInput.y + 2;
         addChild(_loc2_);
         _loc3_ = new LineHPicF();
         _loc3_.width = this._borderSkin.width - UIConfig.BORDER_GAP * 2;
         _loc3_.x = _loc1_.x;
         _loc3_.y = this._moneyInput.y + this._moneyInput.height + 3;
         addChild(_loc3_);
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.color = UIConfig.UI_WHITE;
         _loc4_.adjustContent = false;
         _loc4_.width = 237;
         _loc4_.setPosition(_loc1_.x,_loc3_.y);
         _loc4_.text = CN.ZUGONGMONEY_WINDOW_GONGXIAN_DUOSHAO;
         addChild(_loc4_);
         this._gongXianInput = new MTextInput2();
         this._gongXianInput.enableInput = true;
         this._gongXianInput.textField.restrict = "0-9";
         this._gongXianInput.setPosition(this._moneyInput.x,_loc4_.y + 24);
         addChild(this._gongXianInput);
         this._gongXianInput.text = this._minMoney + "";
         this._gongXianInput.textField.addEventListener(Event.CHANGE,this.inputChangeHandler,false,0,true);
         this._minusBtn = new MMinusBtnF();
         this._minusBtn.x = this._gongXianInput.x - this._minusBtn.width - 2;
         this._minusBtn.y = this._gongXianInput.y + 1;
         addChild(this._minusBtn);
         this._minusBtn.addEventListener(MouseEvent.CLICK,this.minusHandler,false,0,true);
         this._plusBtn = new MPlusBtnF();
         this._plusBtn.x = this._gongXianInput.x + this._gongXianInput.width + 2;
         this._plusBtn.y = this._gongXianInput.y;
         addChild(this._plusBtn);
         this._plusBtn.addEventListener(MouseEvent.CLICK,this.plusHandler,false,0,true);
         this._maxBtn = new MMaxBtnF();
         this._maxBtn.x = this._plusBtn.x + this._plusBtn.width + 2;
         this._maxBtn.y = this._gongXianInput.y;
         addChild(this._maxBtn);
         this._maxBtn.addEventListener(MouseEvent.CLICK,this.maxHandler,false,0,true);
         this._textArea = new TextArea2(UIConfig.UI_ORANGE);
         this._textArea.paddingBottom = this._textArea.paddingTop = 0;
         this._textArea.setPosition(this._borderSkin.x,this._borderSkin.y + this._borderSkin.height + 2);
         this._textArea.setSize(this._borderSkin.width,34);
         this._textArea.hasGlow = true;
         addChild(this._textArea);
         this._textArea.text = CN.ZUGONGMONEY_WINDOW_SAY;
         this._okBtn = new MButtonF();
         this._okBtn.width = UIConfig.btn_width_two;
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.isDelay = true;
         this._okBtn.x = 60;
         this._okBtn.y = _height - this._okBtn.height - UIConfig.BORDER_GAP;
         addChild(this._okBtn);
         this._okBtn.addEventListener(MouseEvent.CLICK,this.clickOkBtnHandler,false,0,true);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.width = UIConfig.btn_width_two;
         this._cancelBtn.text = CN.COMMON_CANCEL;
         this._cancelBtn.x = _width - this._cancelBtn.width - 60;
         this._cancelBtn.y = this._okBtn.y;
         addChild(this._cancelBtn);
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.clickCancelBtnHandler,false,0,true);
      }
      
      private function maxHandler(param1:MouseEvent) : void
      {
         this._gongXianInput.text = this._totalMoney + "";
         this.updateButtonState();
      }
      
      private function plusHandler(param1:MouseEvent) : void
      {
         var _loc2_:Number = Number(this._gongXianInput.text);
         if(_loc2_ < this._totalMoney)
         {
            _loc2_ += this._step;
            if(_loc2_ > this._totalMoney)
            {
               _loc2_ = this._totalMoney;
            }
            this._gongXianInput.text = _loc2_ + "";
            this.updateButtonState();
         }
      }
      
      private function minusHandler(param1:MouseEvent) : void
      {
         var _loc2_:Number = Number(this._gongXianInput.text);
         if(_loc2_ > this._minMoney)
         {
            _loc2_ -= this._step;
            if(_loc2_ < this._minMoney)
            {
               _loc2_ = this._minMoney;
            }
            this._gongXianInput.text = _loc2_ + "";
            this.updateButtonState();
         }
      }
      
      private function inputChangeHandler(param1:Event) : void
      {
         var _loc2_:Number = Number(this._gongXianInput.text);
         if(_loc2_ > this._totalMoney)
         {
            _loc2_ = this._totalMoney;
         }
         if(_loc2_ < this._minMoney)
         {
            _loc2_ = this._minMoney;
         }
         this._gongXianInput.text = _loc2_ + "";
         this.updateButtonState();
      }
   }
}

