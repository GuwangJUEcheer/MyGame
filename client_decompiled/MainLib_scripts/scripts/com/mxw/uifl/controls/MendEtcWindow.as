package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ShopWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class MendEtcWindow extends UIWindow
   {
      
      private var teshuTf:TextField;
      
      private var commonMendBtn:MButton3;
      
      private var putongTf:TextField;
      
      private var teshuMendBtn:MButton3;
      
      public function MendEtcWindow()
      {
         super(295,250);
         this.init();
      }
      
      override public function initWindow() : void
      {
         this.setData();
      }
      
      private function onClickXiuliBtn(param1:MouseEvent) : void
      {
         var _loc2_:ShopWindowEvent = new ShopWindowEvent(ShopWindowEvent.ETC_XIULI);
         var _loc3_:String = CN.BUXUYAO_XIULI;
         if(param1.target == this.commonMendBtn)
         {
            _loc2_.repairType = 0;
            if(int(this.putongTf.text) == 0)
            {
               API.ui.content.noticePnl.addNotice(_loc3_);
               return;
            }
         }
         else
         {
            _loc2_.repairType = 1;
            if(int(this.teshuTf.text) == 0)
            {
               API.ui.content.noticePnl.addNotice(_loc3_);
               return;
            }
         }
         EventManager.dispatchEvent(_loc2_);
         onCloseBtnClick(null);
      }
      
      public function setData() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:CocoEquip = null;
         var _loc5_:EqpData = null;
         var _loc1_:Array = API.dataCenter.equippedItems;
         for each(_loc4_ in _loc1_)
         {
            _loc5_ = ItemFactory.createSingleItem(_loc4_.itemId) as EqpData;
            _loc2_ += (_loc4_.maxEndure - _loc4_.endure) * StringTool.getEtcXiuliPrice(_loc5_.stage)[0];
            _loc3_ += (_loc4_.maxEndure - _loc4_.endure) * StringTool.getEtcXiuliPrice(_loc5_.stage)[1];
         }
         this.putongTf.htmlText = "<font color=\"#ffffff\">" + _loc2_ + "</font>";
         this.teshuTf.htmlText = "<font color=\"#ffffff\">" + _loc3_ + "</font>";
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc9_:MIconGoldCoinF = null;
         var _loc11_:Sprite = null;
         _loc1_ = new MYellow_background();
         _loc1_.x = 6;
         _loc1_.y = 39;
         _loc1_.width = background.width - 12;
         _loc1_.height = background.height - 74;
         addChild(_loc1_);
         _loc2_ = new MPane_background();
         _loc2_.x = 10;
         _loc2_.y = 79;
         _loc2_.width = _loc1_.width - 10;
         _loc2_.height = 115;
         addChild(_loc2_);
         title = CN.MENDETC_WINDOW_TITLE;
         var _loc3_:Box = new Box();
         _loc3_.x = 12;
         _loc3_.y = 42;
         _loc3_.setSize(_loc2_.width,36);
         addChild(_loc3_);
         var _loc4_:TextField = new TextField();
         _loc4_.wordWrap = true;
         _loc4_.multiline = true;
         _loc4_.mouseEnabled = false;
         _loc4_.selectable = false;
         _loc4_.width = _loc2_.width - 4;
         _loc4_.htmlText = CN.MENDETC_WINDOW_SAY;
         _loc4_.height = _loc4_.textHeight + 6;
         _loc3_.addContentChild(_loc4_);
         var _loc5_:Box = new Box();
         _loc5_.x = 12;
         _loc5_.y = _loc2_.y + 2;
         _loc5_.setSize(_loc2_.width,36);
         addChild(_loc5_);
         var _loc6_:TextField = new TextField();
         _loc6_.wordWrap = true;
         _loc6_.multiline = true;
         _loc6_.mouseEnabled = false;
         _loc6_.selectable = false;
         _loc6_.width = _loc2_.width - 4;
         _loc6_.htmlText = CN.MENDETC_WINDOW_SAY_POTONG;
         _loc6_.height = _loc6_.textHeight + 6;
         _loc5_.addContentChild(_loc6_);
         var _loc7_:Sprite = new MTextInput_background();
         _loc7_.x = _loc2_.x + 65;
         _loc7_.y = _loc2_.y + 42;
         _loc7_.width = 145;
         _loc7_.height = 20;
         addChild(_loc7_);
         var _loc8_:MLabel = BaseUtil.getLabel("",16777215,true);
         _loc8_.htmlText = CN.POTONG_XIULI;
         this.setLabel(_loc8_,12,_loc7_.y,60,20);
         _loc9_ = new MIconGoldCoinF();
         _loc9_.x = _loc8_.x + _loc8_.width + 3;
         _loc9_.y = _loc7_.y + 1;
         addChild(_loc9_);
         this.putongTf = new TextField();
         this.putongTf.textColor = 16777215;
         this.putongTf.text = "0123456789";
         this.putongTf.autoSize = TextFieldAutoSize.CENTER;
         this.setTextField(this.putongTf,_loc9_.x + _loc9_.width,_loc9_.y,_loc7_.width - _loc9_.width,20);
         var _loc10_:MLabel = BaseUtil.getLabel("",16777215,true);
         _loc10_.htmlText = CN.MENDETC_WINDOW_SAY_TESHU;
         this.setLabel(_loc10_,12,_loc7_.y + _loc7_.height + 3,_loc2_.width - 4,18);
         _loc11_ = new MTextInput_background();
         _loc11_.x = _loc7_.x;
         _loc11_.y = _loc10_.y + 20;
         _loc11_.width = 145;
         _loc11_.height = 20;
         addChild(_loc11_);
         var _loc12_:MLabel = BaseUtil.getLabel("",16777215,true);
         _loc12_.htmlText = CN.TESHU_XIULI;
         this.setLabel(_loc12_,12,_loc11_.y,60,20);
         var _loc13_:MIconGoldCoinF = new MIconGoldCoinF();
         _loc13_.x = _loc12_.x + _loc12_.width + 3;
         _loc13_.y = _loc11_.y + 1;
         addChild(_loc13_);
         this.teshuTf = new TextField();
         this.teshuTf.textColor = 16777215;
         this.teshuTf.text = "0123456789";
         this.teshuTf.autoSize = TextFieldAutoSize.CENTER;
         this.setTextField(this.teshuTf,_loc13_.x + _loc13_.width,_loc13_.y,_loc11_.width - _loc13_.width,20);
         var _loc14_:MLabel = BaseUtil.getLabel("",16777215,true);
         _loc14_.htmlText = CN.XIULI_FANGSHI;
         this.setLabel(_loc14_,12,_loc2_.y + _loc2_.height,_loc2_.width - 4,18);
         this.commonMendBtn = new MButtonF();
         this.commonMendBtn.width = UIConfig.btn_width_four;
         this.commonMendBtn.text = CN.POTONG_XIULI_BTN;
         this.commonMendBtn.isDelay = true;
         this.commonMendBtn.isScale9Grid = false;
         this.commonMendBtn.x = background.width - this.commonMendBtn.width * 2 - 60 >> 1;
         this.commonMendBtn.y = _loc1_.y + _loc1_.height + 4;
         this.commonMendBtn.addEventListener(MouseEvent.CLICK,this.onClickXiuliBtn);
         addChild(this.commonMendBtn);
         this.teshuMendBtn = new MButtonF();
         this.teshuMendBtn.x = this.commonMendBtn.x + this.commonMendBtn.width + 60;
         this.teshuMendBtn.y = _loc1_.y + _loc1_.height + 4;
         this.teshuMendBtn.width = UIConfig.btn_width_four;
         this.teshuMendBtn.text = CN.TESHU_XIULI_BTN;
         this.teshuMendBtn.isDelay = true;
         this.teshuMendBtn.isScale9Grid = false;
         this.teshuMendBtn.addEventListener(MouseEvent.CLICK,this.onClickXiuliBtn);
         addChild(this.teshuMendBtn);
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
      
      private function setTextField(param1:TextField, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.mouseEnabled = param1.selectable = false;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
   }
}

