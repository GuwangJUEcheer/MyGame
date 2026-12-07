package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.DataCenter;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class CashGoldCell extends Sprite implements ICellRenderer
   {
      
      private var _priceTipStr:String;
      
      private var iconGold:Sprite;
      
      private var _data:Object;
      
      public var salePriceText:MLabel;
      
      private var _indexBegin:int;
      
      private var _height:Number;
      
      private var _listData:ListData;
      
      private var _isJingBi:Boolean;
      
      private var iconCash:Sprite;
      
      public var saleLabel:MLabel;
      
      public var buyBtn:MButton3;
      
      private var _selected:Boolean;
      
      public function CashGoldCell(param1:Boolean, param2:int)
      {
         super();
         this._isJingBi = param1;
         this._indexBegin = param2;
         this.init();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function init() : void
      {
         this.drawBack();
         var _loc1_:Sprite = new LineHPicF();
         _loc1_.width = 540;
         _loc1_.x = 4;
         _loc1_.y = 30;
         addChild(_loc1_);
         this.saleLabel = BaseUtil.getLabel("",UIConfig.UI_BLUE,true);
         this.setLabel(this.saleLabel,55,6,65,18);
         this.salePriceText = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.salePriceText,265,6,70,18);
         this.saleLabel.align = this.salePriceText.align = "center";
         this.iconCash = new MIconGoldYuanBaoF();
         addChild(this.iconCash);
         this.iconGold = new MIconGoldCoinF();
         this.iconGold.y = this.iconCash.y = 7;
         addChild(this.iconGold);
         if(!this._isJingBi)
         {
            this.iconCash.x = 117;
            this.iconGold.x = 332;
         }
         else
         {
            this.iconCash.x = 332;
            this.iconGold.x = 117;
         }
         this.buyBtn = new MButtonF();
         this.buyBtn.x = 440;
         this.buyBtn.y = 5;
         this.buyBtn.width = UIConfig.btn_width_two;
         addChild(this.buyBtn);
         this.buyBtn.text = CN.SHOP_BUY;
         this.buyBtn.enabled = false;
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.buyBtnClick,false,0,true);
         this.iconCash.visible = false;
         this.iconGold.visible = false;
      }
      
      public function removeAllChild() : void
      {
      }
      
      public function get selected() : Boolean
      {
         return false;
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function buyBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(this._isJingBi)
         {
            _loc3_ = this._data.value + LangUtil.get("COIN");
            _loc4_ = this._data.quantity + LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_2");
         }
         else
         {
            _loc3_ = this._data.value + LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_2");
            _loc4_ = this._data.quantity + LangUtil.get("COIN");
         }
         _loc2_ = CN.replaceString(LangUtil.get("BUYCASH_TIP_CASHSHOP"),_loc3_,_loc4_);
         var _loc5_:FamillyPopUpWindow = FamillyPopUpWindow.popUpWindow(_loc2_,null,this.sureToAutoTiSheng);
      }
      
      private function sureToAutoTiSheng(param1:Object) : void
      {
         var _loc2_:int = DataCenter.getInstance().cocoNuts;
         var _loc3_:int = DataCenter.getInstance().cashMoney;
         if(this._isJingBi)
         {
            if(this._data.value > _loc3_)
            {
               API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            }
            else
            {
               API.client.requestMoneySell_buy(this._data.sn,this._indexBegin,this._indexBegin + 7);
            }
         }
         else if(this._data.value > _loc2_)
         {
            API.ui.addNotice(LangUtil.get("UNION_QUITE_SORRY_NOT_COIN_YOU"));
         }
         else
         {
            API.client.requestMoneySell_buy(this._data.sn,this._indexBegin,this._indexBegin + 7);
         }
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function drawBack() : void
      {
         this.graphics.beginFill(0,0);
         this.graphics.drawRect(0,0,540,30);
         this.graphics.endFill();
      }
      
      private function removeData() : void
      {
         this._data = null;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      override public function set height(param1:Number) : void
      {
         this._height = param1;
      }
      
      public function set data(param1:Object) : void
      {
         var _loc2_:int = 0;
         this.removeData();
         this._data = param1;
         if(param1)
         {
            this.saleLabel.text = String(param1.quantity);
            this.salePriceText.text = String(param1.value);
            this.iconCash.visible = true;
            this.iconGold.visible = true;
            this.buyBtn.enabled = true;
            if(this._isJingBi)
            {
               _loc2_ = int(param1.quantity / param1.value);
            }
            else
            {
               _loc2_ = int(param1.value / param1.quantity);
            }
            this._priceTipStr = CN.replaceString(LangUtil.get("JISHOU_CELLTIP"),_loc2_);
            MToolTipText.createToolTip(API.stage,this,this._priceTipStr);
         }
      }
      
      public function get listData() : ListData
      {
         return null;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
   }
}

