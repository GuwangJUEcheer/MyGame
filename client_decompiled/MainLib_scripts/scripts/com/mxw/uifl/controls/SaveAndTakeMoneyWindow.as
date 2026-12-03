package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.StorageWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   
   public class SaveAndTakeMoneyWindow extends MWindow
   {
      
      public var cancelBtn:MButton3;
      
      public var background1:Sprite;
      
      public var tf2:MLabel;
      
      public var tmpCoin:Number;
      
      public var textinputBg1:Sprite;
      
      public var minusBtn:MButton3;
      
      public var coinPng:Sprite;
      
      public var holdMoneyTf:MLabel;
      
      public var okBtn:MButton3;
      
      public var textinputBg:Sprite;
      
      public var _isSave:Boolean;
      
      public var _maxBtn:MButton3;
      
      public var saveOrTakeTf:TextField;
      
      public var addBtn:MButton3;
      
      public var tf1:MLabel;
      
      public function SaveAndTakeMoneyWindow()
      {
         super();
         this.init();
         this.setMouseEvent();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.cleanData();
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      private function onClickMinusBtn(param1:MouseEvent) : void
      {
         var _loc2_:Number = Number(this.saveOrTakeTf.text);
         if(_loc2_ > 0)
         {
            _loc2_--;
            this.saveOrTakeTf.text = "" + _loc2_;
         }
      }
      
      private function init() : void
      {
         background = new MWindowSmall_background();
         background.width = 187;
         background.height = 174;
         addChild(background);
         this.background1 = new MYellow_background();
         this.background1.x = 6;
         this.background1.y = 30;
         this.background1.width = background.width - 12;
         this.background1.height = 137;
         addChild(this.background1);
         isDrag = false;
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         titleTextField = new TextField();
         addChild(titleTextField);
         this.textinputBg = new MTextInput_background();
         this.textinputBg.x = 23;
         this.textinputBg.y = 57;
         this.textinputBg.width = 139;
         this.textinputBg.height = 21;
         addChild(this.textinputBg);
         this.textinputBg1 = new MTextInput_background();
         this.textinputBg1.x = 31;
         this.textinputBg1.y = 110;
         this.textinputBg1.width = 68;
         this.textinputBg1.height = 21;
         addChild(this.textinputBg1);
         this.setPng();
         this.tf1 = BaseUtil.getLabel("",16777215);
         this.tf1.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.tf1,8,34,this.background1.width - 4,18);
         this.tf2 = BaseUtil.getLabel("",16777215);
         this.tf2.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.tf2,8,84,this.background1.width - 4,18);
         this.holdMoneyTf = BaseUtil.getLabel("",16777215);
         this.setTextFieldXYWH(this.holdMoneyTf,46,59,100,18);
         this.saveOrTakeTf = new TextField();
         this.saveOrTakeTf.type = TextFieldType.INPUT;
         this.saveOrTakeTf.x = 35;
         this.saveOrTakeTf.y = 111;
         this.saveOrTakeTf.width = 64;
         this.saveOrTakeTf.height = 18;
         this.saveOrTakeTf.textColor = 16777215;
         this.saveOrTakeTf.text = "0";
         this.saveOrTakeTf.restrict = "0123456789";
         addChild(this.saveOrTakeTf);
         this.addBtn = new MPlusBtnF();
         this.addBtn.x = 100;
         this.addBtn.y = 111;
         addChild(this.addBtn);
         this.minusBtn = new MMinusBtnF();
         this.minusBtn.x = 13;
         this.minusBtn.y = 111;
         addChild(this.minusBtn);
         this._maxBtn = new MButtonF();
         this._maxBtn.isScale9Grid = true;
         this._maxBtn.x = 126;
         this._maxBtn.y = 110;
         this._maxBtn.text = "MAX";
         addChild(this._maxBtn);
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = false;
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.x = 52;
         this.okBtn.y = 138;
         this.okBtn.text = CN.COMMON_OK;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.x = 102;
         this.cancelBtn.y = 138;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         addChild(this.cancelBtn);
         this.tf1.htmlText = "<font color=\"#ff9100\">" + CN.PACK_MONEY + "</font>";
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
      }
      
      private function setMouseEvent() : void
      {
         this._maxBtn.addEventListener(MouseEvent.CLICK,this.onClickMaxBtn);
         this.minusBtn.addEventListener(MouseEvent.CLICK,this.onClickMinusBtn);
         this.addBtn.addEventListener(MouseEvent.CLICK,this.onClickAddBtn);
         this.saveOrTakeTf.addEventListener(Event.CHANGE,this.on_change);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn);
      }
      
      private function onClickAddBtn(param1:MouseEvent) : void
      {
         var _loc2_:Number = Number(this.saveOrTakeTf.text);
         if(_loc2_ < this.tmpCoin)
         {
            _loc2_++;
            this.saveOrTakeTf.text = "" + _loc2_;
         }
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function onClickMaxBtn(param1:MouseEvent) : void
      {
         this.saveOrTakeTf.text = this.tmpCoin + "";
      }
      
      protected function onClickOkBtn(param1:MouseEvent) : void
      {
         var _loc3_:StorageWindowEvent = null;
         var _loc2_:Number = Number(this.saveOrTakeTf.text);
         if(this._isSave)
         {
            if(_loc2_ > 0)
            {
               _loc3_ = new StorageWindowEvent(StorageWindowEvent.MONEY_SAVE);
               _loc3_.money = _loc2_;
               EventManager.dispatchEvent(_loc3_);
            }
         }
         else if(_loc2_ > 0)
         {
            _loc3_ = new StorageWindowEvent(StorageWindowEvent.MONEY_PLY);
            _loc3_.money = _loc2_;
            EventManager.dispatchEvent(_loc3_);
         }
         this.onCloseBtnClick(null);
      }
      
      protected function setPng() : void
      {
         this.coinPng = new MIconGoldCoinF();
         this.coinPng.x = 28;
         this.coinPng.y = 59;
         addChild(this.coinPng);
      }
      
      private function on_change(param1:Event) : void
      {
         var _loc2_:Number = Number(this.saveOrTakeTf.text);
         if(_loc2_ > this.tmpCoin)
         {
            this.saveOrTakeTf.text = this.tmpCoin + "";
         }
      }
      
      private function cleanData() : void
      {
         this.holdMoneyTf.text = this.saveOrTakeTf.text = "0";
      }
      
      public function setData(param1:Number, param2:Boolean) : void
      {
         this.tmpCoin = param1;
         this._isSave = param2;
         if(param2)
         {
            title = CN.SAVE_MONEY;
            this.tf1.htmlText = "<font color=\"#ff9100\">" + CN.PACK_MONEY + "</font>";
            this.tf2.htmlText = CN.SAVE_STORAGE_MONEY;
         }
         else
         {
            title = CN.TAKE_MONEY;
            this.tf1.htmlText = CN.STORAGE_MONEY;
            this.tf2.htmlText = CN.TAKE_STORAGE_MONEY;
         }
         this.holdMoneyTf.text = "" + BaseUtil.formatNumber(param1);
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
   }
}

