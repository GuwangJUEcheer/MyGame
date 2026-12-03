package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.DistilZQWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class DistilZQWindow extends MWindow
   {
      
      private static const MAX_NUM:int = 10;
      
      private var curGetText:TextField;
      
      private var _data:Object;
      
      private var minusBtn:MButton3;
      
      private var feeText:TextField;
      
      private var totalJingHuaDanCount:int;
      
      private var countText:TextField;
      
      private var plusBtn:MButton3;
      
      private var totalFee:int;
      
      private var _cost:Object;
      
      private var totalCountText:TextField;
      
      public function DistilZQWindow()
      {
         super();
         this.createUI();
      }
      
      private function createLabel(param1:String, param2:int, param3:uint = 16748800) : MLabel
      {
         var _loc4_:MLabel = BaseUtil.getLabel(param1,param3);
         _loc4_.adjustContent = false;
         return _loc4_;
      }
      
      private function setBtnEnabled() : void
      {
         this.minusBtn.enabled = int(this.countText.text) > 1;
         this.plusBtn.enabled = int(this.countText.text) < this.totalJingHuaDanCount;
         this.setCashForNext();
      }
      
      public function setData(param1:Object) : void
      {
         if(!this._cost)
         {
            this._cost = ImgUtil.getImg(ImgType.JinghuaCost,"JinghuaCost");
         }
         this.totalFee = 0;
         this._data = param1;
         this.totalCountText.text = param1.todayCount;
         this.curGetText.text = param1.hasOwnProperty("capacity") && param1.capacity > 0 ? param1.capacity : "1000";
         this.feeText.text = "";
         this.countText.text = "1";
         this.totalJingHuaDanCount = API.dataCenter.isBagExistItem(param1.itemid);
         this.setBtnEnabled();
      }
      
      private function __minus(param1:MouseEvent) : void
      {
         this.countText.text = int(this.countText.text) - 1 + "";
         this.setBtnEnabled();
      }
      
      private function __onCancelBtnClick(param1:MouseEvent) : void
      {
         onCloseBtnClick(param1);
      }
      
      private function createUI() : void
      {
         var _loc1_:Sprite = null;
         var _loc5_:MLabel = null;
         var _loc6_:Sprite = null;
         var _loc7_:Sprite = null;
         var _loc8_:Sprite = null;
         var _loc9_:Sprite = null;
         background = new MWindowSmall_background();
         background.width = 200;
         background.height = 200;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         _loc1_ = new MYellow_background();
         _loc1_.width = background.width - 12;
         _loc1_.height = background.height - 30 - 38;
         _loc1_.x = 6;
         _loc1_.y = 30;
         addChild(_loc1_);
         var _loc2_:MLabel = this.createLabel(CN.DISTIL_LABEL0,84);
         var _loc3_:MLabel = this.createLabel(CN.DISTIL_LABEL1,84);
         var _loc4_:MLabel = this.createLabel(CN.DISTIL_LABEL2,84);
         _loc5_ = this.createLabel(CN.DISTIL_LABEL3,84);
         _loc2_.x = _loc3_.x = _loc4_.x = _loc5_.x = 20;
         _loc2_.y = 50;
         _loc3_.y = _loc2_.y + 25;
         _loc4_.y = _loc3_.y + 25;
         _loc5_.y = _loc4_.y + 25;
         addChild(_loc2_);
         addChild(_loc3_);
         addChild(_loc4_);
         addChild(_loc5_);
         _loc6_ = new MTextInput_background();
         _loc6_.width = 70;
         _loc6_.height = 20;
         _loc6_.x = _loc2_.x + _loc2_.width - 3;
         _loc6_.y = _loc2_.y;
         addChild(_loc6_);
         this.totalCountText = this.createTF("",64,UIConfig.UI_WHITE);
         this.totalCountText.x = _loc6_.x + 3;
         this.totalCountText.y = _loc6_.y + 1;
         addChild(this.totalCountText);
         _loc7_ = new MTextInput_background();
         _loc7_.width = 70;
         _loc7_.height = 20;
         _loc7_.x = _loc6_.x;
         _loc7_.y = _loc3_.y;
         addChild(_loc7_);
         this.curGetText = this.createTF("",64,UIConfig.UI_WHITE);
         this.curGetText.x = _loc6_.x + 3;
         this.curGetText.y = _loc7_.y + 1;
         addChild(this.curGetText);
         _loc8_ = new MIconGoldYuanBaoF();
         _loc8_.x = _loc6_.x;
         _loc8_.y = _loc4_.y + 3;
         addChild(_loc8_);
         this.feeText = this.createTF("",40,UIConfig.UI_WHITE);
         this.feeText.x = _loc8_.x + _loc8_.width + 2;
         this.feeText.y = _loc4_.y;
         addChild(this.feeText);
         this.minusBtn = new MMinusBtnF();
         this.minusBtn.x = _loc6_.x;
         this.minusBtn.y = _loc5_.y;
         this.minusBtn.addEventListener(MouseEvent.CLICK,this.__minus,false,0,true);
         addChild(this.minusBtn);
         _loc9_ = new MTextInput_background();
         _loc9_.width = 36;
         _loc9_.height = 20;
         _loc9_.x = this.minusBtn.x + this.minusBtn.width + 1;
         --_loc5_.y;
         addChild(_loc9_);
         var _loc10_:TextFormat = new TextFormat();
         _loc10_.align = TextFormatAlign.CENTER;
         this.countText = this.createTF("",30,UIConfig.UI_WHITE);
         this.countText.setTextFormat(_loc10_);
         this.countText.defaultTextFormat = _loc10_;
         this.countText.selectable = true;
         this.countText.type = TextFieldType.INPUT;
         this.countText.x = _loc9_.x + 3;
         this.countText.y = _loc5_.y;
         this.countText.addEventListener(Event.CHANGE,this.__changeCount);
         this.countText.restrict = "0123456789";
         addChild(this.countText);
         this.plusBtn = new MPlusBtnF();
         this.plusBtn.x = _loc9_.x + _loc9_.width + 1;
         this.plusBtn.y = _loc5_.y;
         this.plusBtn.addEventListener(MouseEvent.CLICK,this.__plus,false,0,true);
         addChild(this.plusBtn);
         var _loc11_:MButton3 = new MButtonF();
         _loc11_.isScale9Grid = false;
         _loc11_.width = 34;
         _loc11_.text = CN.COMMON_OK;
         _loc11_.addEventListener(MouseEvent.CLICK,this.__onOkBtnClick,false,0,true);
         var _loc12_:MButton3 = new MButtonF();
         _loc12_.isScale9Grid = false;
         _loc12_.width = 34;
         _loc12_.text = CN.COMMON_CANCEL;
         _loc12_.addEventListener(MouseEvent.CLICK,this.__onCancelBtnClick,false,0,true);
         _loc11_.x = background.width - (_loc11_.width * 2 + 40) >> 1;
         _loc12_.x = _loc11_.x + _loc11_.width + 40;
         _loc11_.y = _loc12_.y = _loc1_.y + _loc1_.height + 6;
         addChild(_loc11_);
         addChild(_loc12_);
         title = CN.DISTIL_TITLE;
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
      }
      
      private function __changeCount(param1:Event) : void
      {
         if(int(this.countText.text) <= 0)
         {
            this.countText.text = "1";
         }
         else if(int(this.countText.text) > MAX_NUM)
         {
            this.countText.text = MAX_NUM + "";
         }
         this.setBtnEnabled();
      }
      
      public function setCashForNext() : void
      {
         var _loc7_:int = 0;
         if(!this._cost)
         {
            return;
         }
         this.totalFee = 0;
         var _loc1_:int = int(this.countText.text);
         if(_loc1_ <= 0)
         {
            this.feeText.text = "0";
         }
         var _loc2_:int = this._data.hasOwnProperty("capacity") && this._data.capacity > 0 ? int(this._data.capacity) : 1000;
         this.curGetText.text = _loc1_ * _loc2_ + "";
         var _loc3_:int = int(this._data.todayCount);
         var _loc4_:int = _loc3_ + 1;
         var _loc5_:int = _loc3_ + _loc1_;
         var _loc6_:int = _loc5_ < 100 ? 0 : int(_loc5_ - 100);
         if(_loc4_ < 100)
         {
            _loc7_ = _loc4_;
            while(_loc7_ <= _loc5_)
            {
               if(_loc7_ > 100)
               {
                  break;
               }
               this.totalFee += int(this._cost[_loc7_ + ""].price);
               _loc7_++;
            }
            this.totalFee += _loc6_ * int(this._cost["100"].price);
            this.feeText.text = this.totalFee + "";
         }
         else
         {
            this.totalFee = int(this._cost["100"].price) * _loc1_;
            this.feeText.text = this.totalFee + "";
         }
         this.feeText.textColor = API.dataCenter.cashMoney < this.totalFee ? 16711680 : 16777215;
      }
      
      private function createTF(param1:String, param2:int = 0, param3:uint = 16748800) : TextField
      {
         var _loc4_:TextField = new TextField();
         _loc4_.selectable = false;
         _loc4_.mouseWheelEnabled = false;
         _loc4_.textColor = param3;
         _loc4_.multiline = false;
         _loc4_.wordWrap = false;
         if(param2 == 0)
         {
            _loc4_.autoSize = TextFieldAutoSize.LEFT;
         }
         else
         {
            _loc4_.width = param2;
         }
         _loc4_.height = 18;
         _loc4_.text = param1;
         _loc4_.filters = BaseUtil.getGlowFilter();
         return _loc4_;
      }
      
      private function __onOkBtnClick(param1:MouseEvent) : void
      {
         if(Config.FORBID_XIAOFEI)
         {
            API.ui.addNotice(CN.ZAN_SHI_WEI_KAI_FANG);
            return;
         }
         if(API.dataCenter.cashMoney < this.totalFee)
         {
            API.ui.addNotice(CN.CASH_SHOP_CASH_SHORTAGE);
            return;
         }
         var _loc2_:Object = {};
         _loc2_.itemid = this._data.itemid;
         _loc2_.count = int(this.countText.text);
         var _loc3_:DistilZQWindowEvent = new DistilZQWindowEvent(DistilZQWindowEvent.DISTIL);
         _loc3_.data = _loc2_;
         EventManager.dispatchEvent(_loc3_);
         onCloseBtnClick(param1);
      }
      
      private function __plus(param1:MouseEvent) : void
      {
         if(int(this.countText.text) < MAX_NUM)
         {
            this.countText.text = int(this.countText.text) + 1 + "";
            this.setBtnEnabled();
         }
         else
         {
            API.ui.addNotice(CN.DISTIL_ZQ_MAX + MAX_NUM + CN.DISTIL_KE);
         }
      }
   }
}

