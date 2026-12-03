package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.AS2LinkButton;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class BuyEqpWindow extends MWindow
   {
      
      private var _background2:Sprite;
      
      private var maxCount:int;
      
      private var _box:Box;
      
      private var payBtn:AS2LinkButton;
      
      private var itemCell:BiguanLingfuCell;
      
      private var ljIcon:Sprite;
      
      private var buyCound:TextField;
      
      private var sayItem:TextField;
      
      private var ybIcon:Sprite;
      
      private var zhanghaoYuE:TextField;
      
      private var data:*;
      
      private var consumableTf:MLabel;
      
      private var ljCheckBox:MCheckBox;
      
      private var buyCoundBg:Sprite;
      
      private var consumableCoundBg:Sprite;
      
      private var price:int;
      
      private var minusBtn:MButton3;
      
      private var unitLabel:MLabel;
      
      private var lackBalanceTf:MLabel;
      
      private var ybCheckBox:MCheckBox;
      
      private var consumableCound:TextField;
      
      private var totalPrice:int;
      
      private var moneyTypeText:String = CN.COIN;
      
      public var buyCoundTf:MLabel;
      
      private var balanceTf:MLabel;
      
      private var buyTypeLabel:MLabel;
      
      private var addBtn:MButton3;
      
      private var buyBtn:MButton3;
      
      private var balance:int;
      
      public function BuyEqpWindow()
      {
         super();
         dats = [];
         this.init();
         this.setMouseEvente();
      }
      
      private function dolayout() : void
      {
         this.ybCheckBox.x = this.buyTypeLabel.x + this.buyTypeLabel.width + 1;
         this.ybIcon.x = this.ybCheckBox.x + this.ybCheckBox.width;
         this.ljCheckBox.x = this.ybIcon.x + this.ybIcon.width + 2;
         this.ljIcon.x = this.ljCheckBox.x + this.ljCheckBox.width + 2;
         this.minusBtn.x = this.ybCheckBox.x;
         this.buyCoundBg.x = this.minusBtn.x + this.minusBtn.width + 2;
         this.buyCound.x = this.buyCoundBg.x + 2;
         this.addBtn.x = this.buyCoundBg.x + this.buyCoundBg.width + 2;
         this.consumableCoundBg.x = this.consumableTf.x + this.consumableTf.width + 1;
         this.consumableCound.x = this.consumableCoundBg.x + (this.consumableCoundBg.width - this.consumableCound.textWidth) / 2;
         this.unitLabel.x = this.consumableCoundBg.x + this.consumableCoundBg.width + 2;
         this.zhanghaoYuE.x = this.balanceTf.x + this.balanceTf.width + 2;
      }
      
      private function setMLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function __clickYbCheckBox(param1:MouseEvent) : void
      {
         var _loc2_:Boolean = this.ybCheckBox.selected;
         var _loc3_:Boolean = this.ljCheckBox.selected;
         this.ybCheckBox.selected = true;
         this.ljCheckBox.selected = false;
         this.setBuyInfo(CN.COIN,false);
      }
      
      private function newBtn() : void
      {
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         this.addBtn = new MPlusBtnF();
         this.addBtn.x = 143;
         this.addBtn.y = 165;
         addChild(this.addBtn);
         this.minusBtn = new MMinusBtnF();
         this.minusBtn.x = 71;
         this.minusBtn.y = 165;
         addChild(this.minusBtn);
         this.buyBtn = new MButtonF();
         this.buyBtn.y = 256;
         this.buyBtn.width = UIConfig.btn_width_two;
         addChild(this.buyBtn);
         this.payBtn = new AS2LinkButton(Config.getCzUrl());
         var _loc1_:DisplayObject = new MButton_up();
         _loc1_.width = UIConfig.btn_width_two;
         this.payBtn.setSkins(_loc1_,null);
         this.payBtn.clickFun = this.onClickPayBtn;
         addChild(this.payBtn);
         this.buyBtn.text = CN.SHOP_BUY;
         this.buyBtn.isScale9Grid = false;
         this.payBtn.text = CN.CASH_SHOP_PAY;
         this.payBtn.isScale9Grid = false;
         this.buyBtn.x = background.width - this.buyBtn.tf.width - this.payBtn.tf.width - 30 >> 1;
         this.payBtn.x = this.buyBtn.x + this.buyBtn.tf.width + 30;
         this.payBtn.y = this.buyBtn.y;
         this.payBtn.enabled = Config.getCZEnabled();
         var _loc2_:Sprite = new LineHPicF();
         _loc2_.x = 11;
         _loc2_.y = 87;
         _loc2_.width = 180;
         _loc2_.height = 2;
         addChild(_loc2_);
         _loc3_ = new LineHPicF();
         _loc3_.x = 11;
         _loc3_.y = 140;
         _loc3_.width = 180;
         _loc3_.height = 2;
         addChild(_loc3_);
         _loc4_ = new LineHPicF();
         _loc4_.x = 11;
         _loc4_.y = 224;
         _loc4_.width = 180;
         _loc4_.height = 2;
         addChild(_loc4_);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(parent)
         {
            PopUpMananger.removeWindow(this);
         }
         if(isDestroy)
         {
            while(numChildren > 0)
            {
               removeChildAt(0);
            }
            API.ui.content.destroyUIWindow(windowName);
         }
      }
      
      private function __clickLjCheckBox(param1:MouseEvent) : void
      {
         this.ljCheckBox.selected = true;
         this.ybCheckBox.selected = false;
         this.setBuyInfo(LangUtil.get("BUYEQP_WINDOW_DIANJUAN"),true);
      }
      
      public function setData(param1:Object) : void
      {
         this.data = param1;
         if(!this.isDatReady())
         {
            return;
         }
         var _loc2_:Object = StringTool.getItemStringObject(param1.id);
         this.itemCell.setCellValue(param1);
         this.price = this.itemCell.getCellValue().cashItemInfo.nowPrice;
         this.sayItem.htmlText = _loc2_.desc ? _loc2_.desc : "";
         this.sayItem.height = this.sayItem.textHeight + 6;
         this._box.invalidateLayout();
         if(param1.cashItemInfo.isLiJin == 1)
         {
            this.ljCheckBox.visible = this.ljIcon.visible = true;
            this.ljCheckBox.selected = true;
            this.ybCheckBox.selected = false;
            this.setBuyInfo(LangUtil.get("BUYEQP_WINDOW_DIANJUAN"),true);
         }
         else
         {
            this.ybCheckBox.enabled = false;
            this.setBuyInfo(CN.COIN,false);
         }
         if(param1.cashItemInfo)
         {
            this._consumableCound = param1.cashItemInfo.nowPrice * this._buyCound;
         }
      }
      
      public function setBuyInfo(param1:String, isLiJin:Boolean = false) : void
      {
         this.moneyTypeText = param1;
         this.balanceTf.text = CN.replaceString(LangUtil.get("BUYEQPWINDOW_BALANCE_TF_TEXT"),param1);
         if(isLiJin)
         {
            this.balance = int(API.dataCenter.bandMoney);
         }
         else
         {
            this.balance = int(API.dataCenter.cashMoney);
         }
         this.zhanghaoYuE.text = BaseUtil.formatNumber(this.balance);
         this.maxCount = Math.floor(this.balance / this.price);
         this.setBtnEnabled();
      }
      
      private function set _consumableCound(param1:int) : void
      {
         this.totalPrice = param1;
         this.consumableCound.text = BaseUtil.formatNumber(param1);
         this.setBtnEnabled();
         this.consumableCound.x = this.consumableCoundBg.x + (this.consumableCoundBg.width - this.consumableCound.textWidth) / 2;
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newBtn();
         this.newMLabel();
         title = CN.BUYEQP_WINDOW_TITLE;
         this.itemCell = new BiguanLingfuCell();
         this.itemCell.x = 11;
         this.itemCell.y = 39;
         addChild(this.itemCell);
         this.ybIcon = new MIconGoldYuanBaoF();
         this.ybIcon.x = 93;
         this.ybIcon.y = 148;
         addChild(this.ybIcon);
         this.ljIcon = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         this.ljIcon.x = 140;
         this.ljIcon.y = 148;
         addChild(this.ljIcon);
         startDragY = -1;
         titleTextFieldY = 3;
         this.ybCheckBox = new MCheckBoxF();
         this.ybCheckBox.x = 71;
         this.ybCheckBox.y = 145;
         this.ybCheckBox.selected = true;
         this.ybCheckBox.text = "";
         this.ybCheckBox.tf.width = 2;
         this.ybCheckBox.addEventListener(MouseEvent.MOUSE_UP,this.__clickYbCheckBox);
         addChild(this.ybCheckBox);
         this.ljCheckBox = new MCheckBoxF();
         this.ljCheckBox.x = 118;
         this.ljCheckBox.y = this.ybCheckBox.y;
         this.ljCheckBox.visible = this.ljIcon.visible = false;
         this.ljCheckBox.text = "";
         this.ljCheckBox.tf.width = 2;
         this.ljCheckBox.addEventListener(MouseEvent.MOUSE_UP,this.__clickLjCheckBox);
         addChild(this.ljCheckBox);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFieldAutoSize.CENTER;
         this.buyCound = new TextField();
         this.buyCound.y = 166;
         this.buyCound.width = this.buyCoundBg.width - 4;
         this.buyCound.height = 18;
         this.buyCound.restrict = "0123456789";
         this.buyCound.type = TextFieldType.INPUT;
         this.buyCound.setTextFormat(_loc1_);
         this.buyCound.defaultTextFormat = _loc1_;
         this.buyCound.textColor = 16777215;
         this.buyCound.filters = BaseUtil.getGlowFilter();
         addChild(this.buyCound);
         this.consumableCound = new TextField();
         this.consumableCound.mouseEnabled = this.consumableCound.selectable = false;
         this.consumableCound.filters = BaseUtil.getGlowFilter();
         this.consumableCound.x = 71;
         this.consumableCound.y = 186;
         this.consumableCound.width = this.consumableCoundBg.width;
         this.consumableCound.height = 18;
         this.consumableCound.textColor = 16777215;
         this.consumableCound.autoSize = TextFieldAutoSize.CENTER;
         addChild(this.consumableCound);
         this.zhanghaoYuE = new TextField();
         this.zhanghaoYuE.filters = BaseUtil.getGlowFilter();
         this.zhanghaoYuE.y = 205;
         this.zhanghaoYuE.width = 60;
         this.zhanghaoYuE.height = 18;
         this.zhanghaoYuE.textColor = 16777215;
         this.zhanghaoYuE.autoSize = TextFieldAutoSize.LEFT;
         addChild(this.zhanghaoYuE);
         this.lackBalanceTf.text = "";
         this._buyCound = 1;
         this.dolayout();
      }
      
      private function onClickBuyBtn(param1:MouseEvent) : void
      {
         if(Config.FORBID_XIAOFEI)
         {
            API.ui.addNotice(CN.ZAN_SHI_WEI_KAI_FANG);
            return;
         }
         if(this._buyCound <= 0)
         {
            API.ui.addNotice(LangUtil.get("BUYEQP_WINDOW_BUY_COUNT_NOTICE"));
            return;
         }
         if(this.balance - this.totalPrice < 0)
         {
            API.ui.addNotice(this.lackBalanceTf.text);
            return;
         }
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.BUY_FROM_LIST);
         _loc2_.quantity = this._buyCound;
         _loc2_.sn = this.data.cashItemInfo.sn;
         _loc2_.shopType = this.ybCheckBox.selected ? 0 : 1;
         EventManager.dispatchEvent(_loc2_);
         this.onCloseBtnClick(null);
      }
      
      private function newMLabel() : void
      {
         this._box = new Box();
         this._box.x = 11;
         this._box.y = 88;
         this._box.setSize(185,52);
         addChild(this._box);
         this.sayItem = new TextField();
         this.sayItem.width = 180;
         this.sayItem.height = 50;
         this.sayItem.wordWrap = true;
         this.sayItem.multiline = true;
         this.sayItem.textColor = 65280;
         this.sayItem.mouseEnabled = this.sayItem.selectable = false;
         this.sayItem.filters = BaseUtil.getGlowFilter();
         this._box.addContentChild(this.sayItem);
         this.buyTypeLabel = BaseUtil.getLabel(CN.BUYEQP_WINDOW_BUY_TYPE,UIConfig.UI_ORANGE,true);
         this.setMLabel(this.buyTypeLabel,11,144,65,18);
         this.buyCoundTf = BaseUtil.getLabel(LangUtil.get("BUYEQP_WINDOW_BUY_COUNT"),UIConfig.UI_ORANGE);
         this.setMLabel(this.buyCoundTf,11,164,65,18);
         this.consumableTf = BaseUtil.getLabel(CN.BUYEQP_WINDOW_CONSUMABLE,UIConfig.UI_ORANGE);
         this.setMLabel(this.consumableTf,11,184,65,18);
         this.balanceTf = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this.setMLabel(this.balanceTf,11,204,113,18);
         this.lackBalanceTf = BaseUtil.getLabel("",UIConfig.UI_RED);
         this.setMLabel(this.lackBalanceTf,11,227,180,18);
         this.unitLabel = BaseUtil.getLabel(CN.BUYEQP_WINDOW_UNIT,UIConfig.UI_WHITE);
         this.setMLabel(this.unitLabel,132,184,60,18);
      }
      
      private function onClickAddBtn(param1:MouseEvent) : void
      {
         if(this._buyCound < this.maxCount)
         {
            this._buyCound += 1;
            this._consumableCound = this.price * this._buyCound;
            this.minusBtn.enabled = true;
         }
         else
         {
            this.addBtn.enabled = false;
         }
         this.setBtnEnabled();
      }
      
      override protected function onDatReady() : void
      {
         if(this.data)
         {
            this.setData(this.data);
         }
      }
      
      private function setMouseEvente() : void
      {
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuyBtn);
         this.addBtn.addEventListener(MouseEvent.CLICK,this.onClickAddBtn);
         this.minusBtn.addEventListener(MouseEvent.CLICK,this.onClickMinusBtn);
         this.buyCound.addEventListener(Event.CHANGE,this.onChange,false,0,true);
         this.buyCound.restrict = "0123456789";
      }
      
      public function onClickPayBtn() : void
      {
         Config.gotoAs2CZ();
      }
      
      private function setBtnEnabled() : void
      {
         var _loc1_:String = null;
         if(this.balance - this.totalPrice < 0)
         {
            this.addBtn.enabled = false;
            this.minusBtn.enabled = false;
            this.buyBtn.enabled = false;
            _loc1_ = CN.replaceString(CN.BUYEQP_WINDOW_LACK_BALANCE,this.moneyTypeText);
            this.lackBalanceTf.text = _loc1_;
            if(this.moneyTypeText == CN.COIN)
            {
               _loc1_ += CN.BUYEQP_WINDOW_TOP_UP;
               this.lackBalanceTf.text = _loc1_;
            }
         }
         else
         {
            this.addBtn.enabled = true;
            this.minusBtn.enabled = true;
            this.buyBtn.enabled = !Config.FORBID_XIAOFEI;
            this.lackBalanceTf.text = "";
         }
      }
      
      private function onClickMinusBtn(param1:MouseEvent) : void
      {
         if(this._buyCound > 1)
         {
            --this._buyCound;
            this._consumableCound = this.price * this._buyCound;
            this.addBtn.enabled = true;
         }
         else
         {
            this.minusBtn.enabled = false;
         }
         this.setBtnEnabled();
      }
      
      private function onChange(param1:Event) : void
      {
         if(this._buyCound > this.maxCount)
         {
            this._buyCound = this.maxCount;
         }
         if(this._buyCound == 0)
         {
            this._buyCound = 1;
         }
         this._consumableCound = this.price * this._buyCound;
      }
      
      private function set _buyCound(param1:int) : void
      {
         this.buyCound.text = "" + param1;
         this.buyCound.x = this.buyCoundBg.x + 2;
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 206;
         background.height = 284;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._background2 = new MYellow_background();
         this._background2.x = 6;
         this._background2.y = 39;
         this._background2.width = background.width - 12;
         this._background2.height = 216;
         addChild(this._background2);
         this.buyCoundBg = new MTextInput_background();
         this.buyCoundBg.y = 165;
         this.buyCoundBg.width = 50;
         this.buyCoundBg.height = 21;
         addChild(this.buyCoundBg);
         this.consumableCoundBg = new MTextInput_background();
         this.consumableCoundBg.y = 185;
         this.consumableCoundBg.width = 56;
         this.consumableCoundBg.height = 21;
         addChild(this.consumableCoundBg);
      }
      
      private function get _buyCound() : int
      {
         return int(this.buyCound.text);
      }
   }
}

