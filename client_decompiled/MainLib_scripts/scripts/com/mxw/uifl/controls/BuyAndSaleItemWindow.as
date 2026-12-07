package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ShopWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class BuyAndSaleItemWindow extends MWindow
   {
      
      public var minusBtn:MButton3;
      
      private var itemCellContainerBg:Sprite;
      
      public var cancelBtn:MButton3;
      
      private var itemPriceBg:Sprite;
      
      public var singlePrice:MLabel;
      
      public var singlePriceLable:MLabel;
      
      public var okBtn:MButton3;
      
      public var itemNameLable:MLabel;
      
      private var data:*;
      
      public var totalPrice:MLabel;
      
      private var curCount:int;
      
      public var totalPriceLable:MLabel;
      
      public var itemCountLable:MLabel;
      
      private var cellBackground:Sprite;
      
      public var addBtn:MButton3;
      
      public var itemCount:TextField;
      
      private var _isBuy:Boolean;
      
      public var itemName:MLabel;
      
      public function BuyAndSaleItemWindow()
      {
         super();
         this.init();
      }
      
      private function onChange(param1:Event) : void
      {
         if(this._isBuy)
         {
            this.curCount = int(this.itemCount.text);
            if(this.curCount * this.data.price > API.dataCenter.cocoNuts)
            {
               this.itemCount.text = "" + Math.floor(API.dataCenter.cocoNuts / this.data.price);
               this.curCount = Math.floor(API.dataCenter.cocoNuts / this.data.price);
            }
         }
         else
         {
            if(int(this.itemCount.text) > this.data.count)
            {
               this.itemCount.text = "" + this.data.count;
            }
            this.curCount = int(this.itemCount.text);
         }
         this.setTotalPrice();
      }
      
      private function onOk(param1:MouseEvent) : void
      {
         var _loc2_:ShopWindowEvent = null;
         if(int(this.itemCount.text) > 0)
         {
            if(this._isBuy)
            {
               _loc2_ = new ShopWindowEvent(ShopWindowEvent.BUY_ITEM);
            }
            else
            {
               _loc2_ = new ShopWindowEvent(ShopWindowEvent.SELL_ITEM);
               _loc2_.slot = this.data.position;
            }
            _loc2_.id = this.data.id;
            _loc2_.count = int(this.itemCount.text);
            EventManager.dispatchEvent(_loc2_);
         }
         this.onCloseBtnClick(null);
      }
      
      private function onClickAddBtn(param1:MouseEvent) : void
      {
         if(this._isBuy)
         {
            if((this.curCount + 1) * this.data.price <= API.dataCenter.cocoNuts)
            {
               ++this.curCount;
               this.itemCount.text = "" + this.curCount;
            }
         }
         else if(int(this.itemCount.text) < this.data.count)
         {
            ++this.curCount;
            this.itemCount.text = "" + this.curCount;
         }
         this.setTotalPrice();
      }
      
      public function setData(param1:Object, param2:Boolean = false) : void
      {
         var _loc3_:Number = NaN;
         this.data = param1;
         this._isBuy = param2;
         if(!parent)
         {
            PopUpMananger.centerWindow(this,true);
         }
         if(this._isBuy)
         {
            title = CN.BUY_WINDOW_TITLE;
            if(this.data.count * this.data.price > API.dataCenter.cocoNuts)
            {
               this.okBtn.enabled = false;
            }
            else
            {
               this.okBtn.enabled = true;
            }
         }
         else
         {
            title = CN.SALE_WINDOW_TITLE;
            this.okBtn.enabled = true;
         }
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
         if(this.data)
         {
            _loc3_ = this._isBuy ? Number(this.data.price) : Math.floor(this.data.price / 3);
            if(this.data.price > 0)
            {
               _loc3_ = _loc3_ < 1 ? 1 : _loc3_;
            }
            this.itemName.text = this.data.name;
            this.singlePrice.text = "" + _loc3_;
            this.itemCount.text = "" + this.data.count;
            this.curCount = int(this.itemCount.text);
            this.setTotalPrice();
         }
      }
      
      private function onClickMinusBtn(param1:MouseEvent) : void
      {
         if(this.curCount > 1)
         {
            --this.curCount;
            this.itemCount.text = "" + this.curCount;
            this.setTotalPrice();
         }
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         background = new MWindowSmall_background();
         background.width = 187;
         background.height = 199;
         addChild(background);
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 30;
         this.cellBackground.width = background.width - 12;
         this.cellBackground.height = 137;
         addChild(this.cellBackground);
         this.itemCellContainerBg = new MPane_background();
         this.itemCellContainerBg.x = 11;
         this.itemCellContainerBg.y = 34;
         this.itemCellContainerBg.width = this.cellBackground.width - 10;
         this.itemCellContainerBg.height = 103;
         addChild(this.itemCellContainerBg);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         titleTextField = new TextField();
         addChild(titleTextField);
         this.itemPriceBg = new MTextInput_background();
         this.itemPriceBg.x = 67;
         this.itemPriceBg.y = 60;
         this.itemPriceBg.width = 103;
         this.itemPriceBg.height = 21;
         addChild(this.itemPriceBg);
         this.itemPriceBg = new MTextInput_background();
         this.itemPriceBg.x = 67;
         this.itemPriceBg.y = 85;
         this.itemPriceBg.width = 103;
         this.itemPriceBg.height = 21;
         addChild(this.itemPriceBg);
         this.itemPriceBg = new MTextInput_background();
         this.itemPriceBg.x = 86;
         this.itemPriceBg.y = 111;
         this.itemPriceBg.width = 66;
         this.itemPriceBg.height = 21;
         addChild(this.itemPriceBg);
         _loc1_ = new MIconGoldCoinF();
         _loc1_.x = 69;
         _loc1_.y = 62;
         addChild(_loc1_);
         var _loc2_:Sprite = new MIconGoldCoinF();
         _loc2_.x = 69;
         _loc2_.y = 87;
         addChild(_loc2_);
         this.itemNameLable = BaseUtil.getLabel(CN.BUY_AND_SALE_ITEM,UIConfig.UI_ORANGE);
         this.setTextFieldXYWH(this.itemNameLable,17,37,48,18);
         this.singlePriceLable = BaseUtil.getLabel(CN.BUY_AND_SALE_SINGLE_PRICE,UIConfig.UI_ORANGE);
         this.setTextFieldXYWH(this.singlePriceLable,17,61,48,18);
         this.totalPriceLable = BaseUtil.getLabel(CN.BUY_AND_SALE_TOTAL_PRICE,UIConfig.UI_ORANGE);
         this.setTextFieldXYWH(this.totalPriceLable,17,86,48,18);
         this.itemCountLable = BaseUtil.getLabel(CN.BUY_AND_SALE_ITEM_COUNT,UIConfig.UI_ORANGE);
         this.setTextFieldXYWH(this.itemCountLable,17,112,48,18);
         this.itemName = BaseUtil.getLabel("",16777215);
         this.setTextFieldXYWH(this.itemName,67,37,104,18);
         this.singlePrice = BaseUtil.getLabel("",16777215);
         this.setTextFieldXYWH(this.singlePrice,86,62,82,18);
         this.totalPrice = BaseUtil.getLabel("",16777215);
         this.setTextFieldXYWH(this.totalPrice,86,86,82,18);
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.align = TextFormatAlign.CENTER;
         this.itemCount = new TextField();
         this.itemCount.maxChars = 8;
         this.itemCount.setTextFormat(_loc3_);
         this.itemCount.defaultTextFormat = _loc3_;
         this.itemCount.type = TextFieldType.INPUT;
         this.itemCount.x = 88;
         this.itemCount.y = 112;
         this.itemCount.width = 66;
         this.itemCount.height = 18;
         this.itemCount.selectable = true;
         this.itemCount.textColor = 16777215;
         this.itemCount.filters = BaseUtil.getGlowFilter();
         addChild(this.itemCount);
         this.itemCount.addEventListener(Event.CHANGE,this.onChange);
         this.itemCount.restrict = "0123456789";
         this.addBtn = new MPlusBtnF();
         this.addBtn.x = 153;
         this.addBtn.y = 112;
         addChild(this.addBtn);
         this.minusBtn = new MMinusBtnF();
         this.minusBtn.x = 67;
         this.minusBtn.y = 112;
         addChild(this.minusBtn);
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = false;
         this.okBtn.text = CN.COMMON_OK;
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.x = background.width - this.okBtn.width * 2 - 30 >> 1;
         this.okBtn.y = background.height - this.okBtn.height - 5;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + 30;
         this.cancelBtn.y = background.height - this.okBtn.height - 5;
         addChild(this.cancelBtn);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onOk);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onCancelBtn);
         this.addBtn.addEventListener(MouseEvent.CLICK,this.onClickAddBtn);
         this.minusBtn.addEventListener(MouseEvent.CLICK,this.onClickMinusBtn);
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         param1.adjustContent = false;
         addChild(param1);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.data = null;
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      private function setTotalPrice() : void
      {
         var _loc1_:Number = this._isBuy ? int(this.itemCount.text) * this.data.price : Math.floor(this.data.price * int(this.itemCount.text) / 3);
         if(this.data.price > 0)
         {
            _loc1_ = _loc1_ < 1 ? 1 : _loc1_;
         }
         this.totalPrice.text = _loc1_ + "";
      }
      
      private function onCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
   }
}

