package com.mxw.uifl.controls.stall
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MRadioBtn;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class UpShelfMoneyWindow extends UIWindow
   {
      
      public static const JINBI_TYPE:int = 0;
      
      public static const YUANBAO_TYPE:int = 1;
      
      private static const MAX_MONEY:Number = 1000000000;
      
      private var _itemNameBg:Sprite;
      
      private var _saleCount:TextField;
      
      private var background2:Sprite;
      
      private var _curRadioBtn:MRadioBtn;
      
      private var _salePrize:TextField;
      
      private var _jinbiRadioBtn:MRadioBtn;
      
      private var _itemIcon:Sprite;
      
      private var _moneyType:int = 0;
      
      private var _upShelBtn:MButton3;
      
      private var _yuanbaoRadioBtn:MRadioBtn;
      
      private var _moneyTypeLable:MLabel;
      
      private var _saleLabel:MLabel;
      
      private var _moneyCountBg:Sprite;
      
      private var _inputSaleCount:MLabel;
      
      public function UpShelfMoneyWindow()
      {
         super(251,168,false);
         this.init();
         this.newBtns();
         this.setItemIcon();
         this.dolayout();
      }
      
      private function onClickUpshelfBtn(param1:MouseEvent) : void
      {
         if(this._saleCount.text == null || this._saleCount.text == "")
         {
            API.ui.addNotice(LangUtil.get("STALLUPSHELFWINDOW_NOTICE_1"));
            return;
         }
         if(this._salePrize.text == null || this._salePrize.text == "")
         {
            API.ui.addNotice(LangUtil.get("STALLUPSHELFWINDOW_NOTICE_2"));
            return;
         }
         if(this._moneyType == 0)
         {
            if(Number(this._saleCount.text) > API.dataCenter.cocoNuts)
            {
               API.ui.addNotice(LangUtil.get("STALLUPSHELFWINDOW_NOTICE_3"));
               return;
            }
         }
         else if(Number(this._saleCount.text) > API.dataCenter.cashMoney)
         {
            API.ui.addNotice(LangUtil.get("STALLUPSHELFWINDOW_NOTICE_4"));
            return;
         }
         var _loc2_:Number = this._moneyType == 0 ? Number(this._saleCount.text) : Number(this._salePrize.text);
         var _loc3_:Number = this._moneyType == 0 ? Number(this._salePrize.text) : Number(this._saleCount.text);
         API.client.requestStallAddMoneyToStall(this._moneyType == 0,_loc2_,_loc3_);
         onCloseBtnClick(null);
      }
      
      private function setItemIcon() : void
      {
         var _loc1_:String = null;
         this.removeIcon();
         if(this._moneyType == 0)
         {
            _loc1_ = "UISwf_UpStallMoney_JinBiIcon";
         }
         else if(this._moneyType == 1)
         {
            _loc1_ = "UISwf_UpStallMoney_YuanbaoIcon";
         }
         var _loc2_:Sprite = new UISwfMovieClipAgent(_loc1_,true).mcIgnoreLoading;
         _loc2_.x = (this._itemIcon.width - 34) / 2;
         _loc2_.y = (this._itemIcon.height - 34) / 2;
         this._itemIcon.addChild(_loc2_);
      }
      
      private function init() : void
      {
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         addChild(this.background2);
         title = LangUtil.get("STALLUPSHELFWINDOW_TITLE");
         this._itemNameBg = new MGrid_background();
         this._itemNameBg.width = 95;
         this._itemNameBg.height = 20;
         addChild(this._itemNameBg);
         this._moneyCountBg = new MGrid_background();
         this._moneyCountBg.width = 95;
         this._moneyCountBg.height = 20;
         addChild(this._moneyCountBg);
         this._itemIcon = new MGrid_background();
         addChild(this._itemIcon);
         this._inputSaleCount = this.createLabel(LangUtil.get("STALLUPSHELFWINDOW_INPUT_SALE_COUNT"),this.background2.width,20,UIConfig.UI_ORANGE);
         this._inputSaleCount.align = TextFieldAutoSize.CENTER;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFieldAutoSize.CENTER;
         this._saleCount = new TextField();
         this._saleCount.width = this._itemNameBg.width;
         this._saleCount.height = 20;
         this._saleCount.setTextFormat(_loc1_);
         this._saleCount.defaultTextFormat = _loc1_;
         this._saleCount.textColor = 16777215;
         this._saleCount.type = TextFieldType.INPUT;
         this._saleCount.filters = BaseUtil.getGlowFilter();
         this._saleCount.restrict = "0123456789";
         this._saleCount.addEventListener(Event.CHANGE,this.onChangeSaleCount,false,0,true);
         addChild(this._saleCount);
         this._salePrize = new TextField();
         this._salePrize.width = this._moneyCountBg.width;
         this._salePrize.height = 20;
         this._salePrize.setTextFormat(_loc1_);
         this._salePrize.defaultTextFormat = _loc1_;
         this._salePrize.textColor = UIConfig.UI_ORANGE;
         this._salePrize.type = TextFieldType.INPUT;
         this._salePrize.filters = BaseUtil.getGlowFilter();
         this._salePrize.addEventListener(Event.CHANGE,this.onChangeSalePrize,false,0,true);
         this._salePrize.restrict = "0123456789";
         addChild(this._salePrize);
         this._saleLabel = this.createLabel(LangUtil.get("STALLUPSHELFWINDOW_SALE_PRIZE"),60,20,UIConfig.UI_ORANGE);
         this._moneyTypeLable = this.createLabel(LangUtil.get("ITMEWINDOW_YUANBAO"),60,20,UIConfig.UI_ORANGE);
         this._moneyTypeLable.align = TextFieldAutoSize.CENTER;
      }
      
      private function newBtns() : void
      {
         this._jinbiRadioBtn = new MRadioButtonF();
         this._jinbiRadioBtn.text = LangUtil.get("ITMEWINDOW_MONEY");
         this._jinbiRadioBtn.addEventListener(MouseEvent.CLICK,this.onClickRadioBtn,false,0,true);
         addChild(this._jinbiRadioBtn);
         this._yuanbaoRadioBtn = new MRadioButtonF();
         this._yuanbaoRadioBtn.text = LangUtil.get("ITMEWINDOW_YUANBAO");
         this._yuanbaoRadioBtn.addEventListener(MouseEvent.CLICK,this.onClickRadioBtn,false,0,true);
         addChild(this._yuanbaoRadioBtn);
         this._curRadioBtn = this._jinbiRadioBtn;
         this._curRadioBtn.selected = true;
         this._upShelBtn = new MButtonF();
         this._upShelBtn.width = UIConfig.btn_width_two;
         this._upShelBtn.text = LangUtil.get("STALL_UPSHELF_WINDOW_UP_SHELF");
         this._upShelBtn.addEventListener(MouseEvent.CLICK,this.onClickUpshelfBtn,false,0,true);
         addChild(this._upShelBtn);
      }
      
      private function onChangeSaleCount(param1:Event) : void
      {
         var _loc2_:Number = Number(this._saleCount.text) > MAX_MONEY ? MAX_MONEY : Number(this._saleCount.text);
         if(this._moneyType == 0)
         {
            if(_loc2_ > API.dataCenter.cocoNuts)
            {
               this._saleCount.text = API.dataCenter.cocoNuts + "";
            }
         }
         else if(_loc2_ > API.dataCenter.cashMoney)
         {
            this._saleCount.text = API.dataCenter.cashMoney + "";
         }
      }
      
      private function setMoneyTypeLableText() : void
      {
         if(this._moneyType == 0)
         {
            this._moneyTypeLable.text = LangUtil.get("ITMEWINDOW_YUANBAO");
         }
         else if(this._moneyType == 1)
         {
            this._moneyTypeLable.text = LangUtil.get("ITMEWINDOW_MONEY");
         }
      }
      
      private function onChangeSalePrize(param1:Event) : void
      {
         var _loc2_:Number = Number(this._salePrize.text);
         if(_loc2_ > MAX_MONEY)
         {
            this._salePrize.text = MAX_MONEY + "";
         }
      }
      
      private function removeIcon() : void
      {
         var _loc1_:DisplayObject = null;
         while(this._itemIcon.numChildren > 1)
         {
            _loc1_ = this._itemIcon.getChildAt(this._itemIcon.numChildren - 1);
            this._itemIcon.removeChild(_loc1_);
            _loc1_ = null;
         }
      }
      
      private function createLabel(param1:String, param2:int, param3:int, param4:uint = 16777215, param5:Boolean = true) : MLabel
      {
         var _loc6_:MLabel = BaseUtil.getLabel(param1,param4,param5);
         _loc6_.adjustContent = false;
         _loc6_.width = param2;
         _loc6_.height = param3;
         addChild(_loc6_);
         return _loc6_;
      }
      
      private function onClickRadioBtn(param1:MouseEvent) : void
      {
         if(this._curRadioBtn == param1.target as MRadioBtn)
         {
            return;
         }
         if(this._curRadioBtn)
         {
            this._curRadioBtn.selected = false;
         }
         this._curRadioBtn = param1.target as MRadioBtn;
         this._curRadioBtn.selected = true;
         this._moneyType = this._curRadioBtn == this._jinbiRadioBtn ? 0 : 1;
         this.setMoneyTypeLableText();
         this.setItemIcon();
         this._saleCount.text = "";
         this._salePrize.text = "";
      }
      
      public function setData() : void
      {
         this._moneyType = 0;
         this._yuanbaoRadioBtn.selected = false;
         this._curRadioBtn = this._jinbiRadioBtn;
         this._curRadioBtn.selected = true;
         this._moneyTypeLable.text = LangUtil.get("ITMEWINDOW_YUANBAO");
         this._saleCount.text = "";
         this._salePrize.text = "";
         this.setItemIcon();
      }
      
      private function dolayout() : void
      {
         this.background2.x = 6;
         this.background2.y = 39;
         this._inputSaleCount.x = this.background2.x;
         this._inputSaleCount.y = this.background2.y + 5;
         this._itemIcon.x = this.background2.x + 10;
         this._itemIcon.y = this._inputSaleCount.y + this._inputSaleCount.height + 2;
         this._itemNameBg.x = this._itemIcon.x + this._itemIcon.width + 17;
         this._itemNameBg.y = this._itemIcon.y + (this._itemIcon.height - this._itemNameBg.height) / 2;
         this._saleCount.x = this._itemNameBg.x;
         this._saleCount.y = this._itemNameBg.y;
         this._jinbiRadioBtn.x = this._itemNameBg.x + this._itemNameBg.width + 5;
         this._jinbiRadioBtn.y = this._itemIcon.y + 4;
         this._yuanbaoRadioBtn.x = this._jinbiRadioBtn.x;
         this._yuanbaoRadioBtn.y = this._jinbiRadioBtn.y + this._jinbiRadioBtn.height + 4;
         this._saleLabel.x = this.background2.x + 5;
         this._saleLabel.y = this._itemIcon.y + this._itemIcon.height + 5;
         this._moneyCountBg.x = this._saleLabel.x + this._saleLabel.width + 2;
         this._moneyCountBg.y = this._saleLabel.y;
         this._salePrize.x = this._moneyCountBg.x;
         this._salePrize.y = this._moneyCountBg.y;
         this._moneyTypeLable.x = this._moneyCountBg.x + this._moneyCountBg.width + 2;
         this._moneyTypeLable.y = this._saleLabel.y;
         this._upShelBtn.y = this._moneyCountBg.y + this._moneyCountBg.height + 5;
         this._upShelBtn.x = this.background2.x + (this.background2.width - this._upShelBtn.width) / 2;
         this.background2.height = this._upShelBtn.y + this._upShelBtn.height + 5 - this.background2.y;
      }
   }
}

