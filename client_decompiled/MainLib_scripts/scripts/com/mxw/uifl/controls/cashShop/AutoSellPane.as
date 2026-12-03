package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.DataCenter;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.data.DataProvider;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   public class AutoSellPane extends UIWindow
   {
      
      private var _cashNumText:TextField;
      
      private var _biComboBox:MComboBox;
      
      private var _numComboBox:MComboBox;
      
      private var _biComboValueArr:Array = [2,5,10];
      
      private var _OKBtn:MButtonF;
      
      private var _comboBoxValueArr:Array = [];
      
      private var _isJingBi:Boolean = false;
      
      private var _combNameArr:Array;
      
      private var _tipLabel:MGlowLabel;
      
      public function AutoSellPane(param1:Boolean, param2:Array)
      {
         this._isJingBi = param1;
         this._comboBoxValueArr = param2;
         if(this._isJingBi)
         {
            this._combNameArr = BaseUtil.formatArr(param2);
         }
         else
         {
            this._combNameArr = param2;
         }
         super(350,175,true);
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
         this.clearData();
         this._OKBtn.removeEventListener(MouseEvent.CLICK,this.OKBtnClickHandler);
      }
      
      private function OKBtnClickHandler(param1:MouseEvent) : void
      {
         var _loc6_:int = 0;
         var _loc2_:int = this._numComboBox.selectedIndex;
         var _loc3_:int = int(this._comboBoxValueArr[_loc2_]);
         var _loc4_:int = int(this._cashNumText.text);
         var _loc5_:int = int(this._biComboValueArr[this._biComboBox.selectedIndex]);
         var _loc7_:int = DataCenter.getInstance().cocoNuts;
         var _loc8_:int = DataCenter.getInstance().cashMoney;
         if(this._cashNumText.text == "")
         {
            API.ui.addNotice(LangUtil.get("JISHOU_SELLTIP_CASHSHOP"));
         }
         else if(this._isJingBi)
         {
            _loc6_ = _loc3_ * _loc5_ * 0.05;
            if(_loc3_ * _loc5_ > _loc7_)
            {
               API.ui.addNotice(LangUtil.get("UNION_QUITE_SORRY_NOT_COIN_YOU"));
            }
            else if(_loc3_ * _loc5_ + _loc6_ > _loc7_)
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("AUTOSELL_SORRY_FOR_SHOUXUFEI"),_loc6_));
            }
            else
            {
               API.client.requestMoneySell_add(this._isJingBi,_loc2_,_loc4_,_loc5_);
               this.onCloseBtnClick(null);
            }
         }
         else
         {
            _loc6_ = _loc4_ * 0.05;
            if(_loc3_ * _loc5_ > _loc8_)
            {
               API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
               if(_loc6_ > _loc7_)
               {
                  API.ui.addNotice(CN.replaceString(LangUtil.get("AUTOSELL_SORRY_FOR_SHOUXUFEI"),_loc6_));
               }
            }
            else
            {
               API.client.requestMoneySell_add(this._isJingBi,_loc2_,_loc4_,_loc5_);
               this.onCloseBtnClick(null);
            }
         }
      }
      
      private function createComboBox(param1:Number, param2:Number, param3:Array) : MComboBox
      {
         var _loc4_:MComboBox = new MComboBox();
         _loc4_.x = param1;
         _loc4_.y = param2;
         _loc4_.width = 80;
         if(param3)
         {
            _loc4_.dataProvider = new DataProvider(param3);
         }
         addChild(_loc4_);
         return _loc4_;
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:MLabel = null;
         var _loc2_:Sprite = null;
         super.createChildren();
         if(!this._isJingBi)
         {
            title = LangUtil.get("AUTOSELL_YUANBAO_CASHSHOP");
         }
         else
         {
            title = LangUtil.get("AUTOSELL_GOLD_CASHSHOP");
         }
         this._tipLabel = new MGlowLabel();
         this._tipLabel.color = UIConfig.UI_ORANGE;
         if(!this._isJingBi)
         {
            this._tipLabel.text = CN.replaceString(LangUtil.get("AUTOSELL_CASH_CASHSHOPTIP"),BaseUtil.formatNumber(DataCenter.getInstance().cashMoney));
         }
         else
         {
            this._tipLabel.text = CN.replaceString(LangUtil.get("AUTOSELL_GOLD_CASHSHOPTIP"),BaseUtil.formatNumber(DataCenter.getInstance().cocoNuts));
         }
         this._tipLabel.adjustContent = false;
         this._tipLabel.width = 330;
         this._tipLabel.setPosition(15,44);
         addChild(this._tipLabel);
         _loc1_ = BaseUtil.getLabel2(LangUtil.get("AUTOSELL_TEXT_CASHSHOP"),250,UIConfig.UI_WHITE);
         addChild(_loc1_);
         _loc1_.x = this._tipLabel.x;
         _loc1_.y = this._tipLabel.y + 30;
         _loc2_ = new MTextInput_background();
         _loc2_.x = 55;
         _loc2_.y = _loc1_.y - 2;
         _loc2_.width = 70;
         _loc2_.height = 22;
         addChild(_loc2_);
         this._cashNumText = new TextField();
         this._cashNumText.width = 64;
         this._cashNumText.height = 18;
         this._cashNumText.x = _loc2_.x + 2;
         this._cashNumText.y = _loc2_.y + 2;
         this._cashNumText.textColor = UIConfig.UI_WHITE;
         this._cashNumText.mouseEnabled = this._cashNumText.selectable = true;
         this._cashNumText.type = TextFieldType.INPUT;
         this._cashNumText.restrict = "0-9";
         this._cashNumText.maxChars = 10;
         addChild(this._cashNumText);
         this._numComboBox = this.createComboBox(210,_loc1_.y - 2,null);
         this._numComboBox.dataProvider = new DataProvider(this._combNameArr);
         var _loc3_:MIconGoldCoinF = new MIconGoldCoinF();
         addChild(_loc3_);
         var _loc4_:MIconGoldYuanBaoF = new MIconGoldYuanBaoF();
         addChild(_loc4_);
         _loc3_.y = _loc4_.y = this._cashNumText.y;
         if(!this._isJingBi)
         {
            _loc3_.x = _loc2_.x + _loc2_.width + 2;
            _loc4_.x = this._numComboBox.x + this._numComboBox.width + 2;
         }
         else
         {
            _loc4_.x = _loc2_.x + _loc2_.width + 2;
            _loc3_.x = this._numComboBox.x + this._numComboBox.width + 2;
         }
         var _loc5_:Sprite = new LineHPicF();
         addChild(_loc5_);
         _loc5_.x = 8;
         _loc5_.y = _loc1_.y + 30;
         _loc5_.width = _width - 16;
         var _loc6_:MLabel = BaseUtil.getLabel2(LangUtil.get("AUTOSELL_TEXT1_CASHSHOP"),250,UIConfig.UI_WHITE);
         addChild(_loc6_);
         _loc6_.x = 90;
         _loc6_.y = _loc5_.y + 15;
         this._biComboBox = this.createComboBox(142,_loc6_.y - 2,null);
         this._biComboBox.dataProvider = new DataProvider(this._biComboValueArr);
         this._OKBtn = new MButtonF();
         this._OKBtn.width = UIConfig.btn_width_four;
         this._OKBtn.text = CN.COMMON_OK;
         this._OKBtn.x = (_width - this._OKBtn.width) * 0.5;
         this._OKBtn.y = _height - this._OKBtn.height - UIConfig.BORDER_GAP;
         addChild(this._OKBtn);
         this._OKBtn.addEventListener(MouseEvent.CLICK,this.OKBtnClickHandler,false,0,true);
      }
      
      private function clearData() : void
      {
         this._cashNumText.text = "";
         this._numComboBox.selectedIndex = 0;
         this._biComboBox.selectedIndex = 0;
         this._comboBoxValueArr = null;
      }
   }
}

