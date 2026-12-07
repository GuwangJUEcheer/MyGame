package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.DataCenter;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   public class SellGoldPane extends UIWindow
   {
      
      private var _tipLabel:MGlowLabel;
      
      private var _isJingBi:Boolean = false;
      
      private var _checkBoxValueArr:Array = [];
      
      private var _cashNumText:TextField;
      
      private var _tipText:TextArea2;
      
      private var priceLabel:MLabel;
      
      private var _currentPrice:int;
      
      private var _OKBtn:MButtonF;
      
      private var _checkBoxNameArr:Array = [];
      
      private var slectIndex:int = -1;
      
      private var _autoSellBtn:MButtonF;
      
      private var _checkBoxArr:Array = [];
      
      public function SellGoldPane(param1:Boolean, param2:Array, param3:int)
      {
         this._isJingBi = param1;
         this._checkBoxValueArr = param2;
         if(this._isJingBi)
         {
            this._checkBoxNameArr = BaseUtil.formatArr(this._checkBoxValueArr);
         }
         else
         {
            this._checkBoxNameArr = this._checkBoxValueArr;
         }
         this._currentPrice = param3;
         super(365,260,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.removeListeners();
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
      
      private function removeListeners() : void
      {
         this._autoSellBtn.removeEventListener(MouseEvent.CLICK,this.autoSellBtnClickHandler);
         this._OKBtn.removeEventListener(MouseEvent.CLICK,this.OKBtnClickHandler);
      }
      
      override protected function createChildren() : void
      {
         var _loc3_:int = 0;
         var _loc5_:Sprite = null;
         var _loc6_:DisplayObject = null;
         var _loc8_:MCheckBoxF = null;
         super.createChildren();
         if(!this._isJingBi)
         {
            title = LangUtil.get("SELL_YUANBAO");
         }
         else
         {
            title = LangUtil.get("SELL_GOLD");
         }
         var _loc1_:MYellow_background = new MYellow_background();
         _loc1_.width = _width - 24;
         _loc1_.height = 77;
         _loc1_.x = 12;
         _loc1_.y = 42;
         addChild(_loc1_);
         this._tipText = new TextArea2(UIConfig.UI_WHITE);
         this._tipText.setPosition(_loc1_.x - 2,_loc1_.y - 2);
         this._tipText.paddingBottom = this._tipText.paddingTop = this._tipText.paddingLeft = this._tipText.paddingRight = 10;
         this._tipText.hasGlow = true;
         this._tipText.htmlText = LangUtil.get("JISHOU_TIP");
         this._tipText.adjustContent = true;
         this._tipText.setSize(_width - 10,120);
         addChild(this._tipText);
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
         this._tipLabel.width = this._tipLabel.textWidth + 4;
         this._tipLabel.x = 15;
         this._tipLabel.y = _loc1_.y + _loc1_.height + 2;
         addChild(this._tipLabel);
         var _loc2_:int = int(this._checkBoxValueArr.length);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc8_ = new MCheckBoxF();
            _loc8_.x = 25 + _loc3_ % 3 * 105;
            _loc8_.y = this._tipLabel.y + this._tipLabel.height + 2 + int(_loc3_ / 3) * 25;
            _loc8_.text = this._checkBoxNameArr[_loc3_];
            _loc8_.isScale9Grid = false;
            _loc8_.width = 80;
            addChild(_loc8_);
            _loc8_.selected = false;
            _loc8_.textColor = UIConfig.UI_WHITE;
            _loc8_.addEventListener(MouseEvent.MOUSE_UP,this.checkBoxClickHandler,false,0,true);
            this._checkBoxArr.push(_loc8_);
            _loc3_++;
         }
         var _loc4_:MLabel = BaseUtil.getLabel2(LangUtil.get("JISHOU_INPUTLABEL"),60,UIConfig.UI_ORANGE);
         _loc4_.x = 25;
         _loc4_.y = this._tipLabel.y + 80;
         addChild(_loc4_);
         _loc5_ = new MTextInput_background();
         _loc5_.x = _loc4_.x + _loc4_.width + 2;
         _loc5_.y = _loc4_.y - 2;
         _loc5_.width = 100;
         _loc5_.height = 22;
         addChild(_loc5_);
         this._cashNumText = new TextField();
         this._cashNumText.width = 96;
         this._cashNumText.height = 18;
         this._cashNumText.x = _loc5_.x + 2;
         this._cashNumText.y = _loc5_.y + 2;
         this._cashNumText.textColor = UIConfig.UI_WHITE;
         this._cashNumText.mouseEnabled = this._cashNumText.selectable = true;
         this._cashNumText.type = TextFieldType.INPUT;
         this._cashNumText.restrict = "0-9";
         this._cashNumText.maxChars = 10;
         addChild(this._cashNumText);
         if(this._isJingBi)
         {
            _loc6_ = new MIconGoldYuanBaoF();
         }
         else
         {
            _loc6_ = new MIconGoldCoinF();
         }
         _loc6_.x = _loc5_.x + _loc5_.width + 2;
         _loc6_.y = this._cashNumText.y;
         addChild(_loc6_);
         var _loc7_:String = CN.replaceString(LangUtil.get("JISHOU_SHIJIA"),this._currentPrice);
         this.priceLabel = BaseUtil.getLabel2(_loc7_,130,UIConfig.UI_YELLOW);
         addChild(this.priceLabel);
         this.priceLabel.x = _loc6_.x + 35;
         this.priceLabel.y = _loc6_.y;
         this._OKBtn = new MButtonF();
         this._OKBtn.width = UIConfig.btn_width_four;
         this._OKBtn.text = CN.COMMON_OK;
         this._OKBtn.x = 60;
         this._OKBtn.y = _height - this._OKBtn.height - UIConfig.BORDER_GAP;
         addChild(this._OKBtn);
         this._OKBtn.addEventListener(MouseEvent.CLICK,this.OKBtnClickHandler,false,0,true);
         this._autoSellBtn = new MButtonF();
         this._autoSellBtn.width = UIConfig.btn_width_four;
         this._autoSellBtn.text = LangUtil.get("AUTOSELL");
         this._autoSellBtn.y = this._OKBtn.y;
         this._autoSellBtn.x = 200;
         addChild(this._autoSellBtn);
         this._autoSellBtn.addEventListener(MouseEvent.CLICK,this.autoSellBtnClickHandler,false,0,true);
      }
      
      private function OKBtnClickHandler(param1:MouseEvent) : void
      {
         var _loc4_:int = 0;
         var _loc2_:int = int(this._cashNumText.text);
         var _loc3_:int = int(this._checkBoxValueArr[this.slectIndex]);
         var _loc5_:int = DataCenter.getInstance().cocoNuts;
         var _loc6_:int = DataCenter.getInstance().cashMoney;
         if(this.slectIndex <= -1 || this._cashNumText.text == "")
         {
            API.ui.addNotice(LangUtil.get("JISHOU_SELLTIP_CASHSHOP"));
         }
         else if(this._isJingBi)
         {
            _loc4_ = _loc3_ * 0.05;
            if(_loc3_ > _loc5_)
            {
               API.ui.addNotice(LangUtil.get("UNION_QUITE_SORRY_NOT_COIN_YOU"));
            }
            else if(_loc3_ + _loc4_ > _loc5_)
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("AUTOSELL_SORRY_FOR_SHOUXUFEI"),_loc4_));
            }
            else
            {
               API.client.requestMoneySell_add(this._isJingBi,this.slectIndex,_loc2_,1);
               this.onCloseBtnClick(null);
            }
         }
         else
         {
            _loc4_ = _loc2_ * 0.05;
            if(_loc3_ > _loc6_)
            {
               API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            }
            else if(_loc4_ > _loc5_)
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("AUTOSELL_SORRY_FOR_SHOUXUFEI"),_loc4_));
            }
            else
            {
               API.client.requestMoneySell_add(this._isJingBi,this.slectIndex,_loc2_,1);
               this.onCloseBtnClick(null);
            }
         }
      }
      
      private function checkBoxClickHandler(param1:MouseEvent) : void
      {
         var cankaoNum:String = null;
         var event:MouseEvent = param1;
         this._checkBoxArr.forEach(function(param1:MCheckBoxF, param2:int, param3:Array):void
         {
            param1.selected = false;
         });
         event.currentTarget.selected = true;
         this.slectIndex = this._checkBoxArr.indexOf(event.currentTarget);
         if(this._isJingBi)
         {
            cankaoNum = int(this._checkBoxValueArr[this.slectIndex] / this._currentPrice) + LangUtil.get("COIN");
         }
         else
         {
            cankaoNum = int(this._checkBoxValueArr[this.slectIndex] * this._currentPrice) + LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_2");
         }
         this.priceLabel.text = CN.replaceString(LangUtil.get("JISHOU_CANKAOJIA"),cankaoNum);
      }
      
      private function autoSellBtnClickHandler(param1:MouseEvent) : void
      {
         PopUpMananger.centerWindow(new AutoSellPane(this._isJingBi,this._checkBoxValueArr),true);
      }
   }
}

