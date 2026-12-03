package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.TradeWindowCell;
   import com.mxw.uifl.controls.cell.TradeWindowPetCell;
   import com.mxw.uifl.events.TradeWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class TradeWindow2 extends MWindow
   {
      
      public var otherCell2:TradeWindowCell;
      
      private var my_beanLable:MLabel;
      
      private var curCellIndex:int;
      
      public var myMaskPane:Sprite;
      
      private var other_coinLable:MLabel;
      
      private var myCellArr:Array;
      
      private var dragModel:DragManager;
      
      public var tradeBtn:MButton3;
      
      public var myCoin:MLabel;
      
      public var inputBeanBtn:MButton3;
      
      private var petCellBg_left:Sprite;
      
      private var otherCellArr:Array;
      
      public var myBean:MLabel;
      
      private var other_beanLable:MLabel;
      
      public var cancelBtn:MButton3;
      
      public var shangjiaBtn:MButton3;
      
      public var otherMaskPane:Sprite;
      
      public var otherName:MLabel;
      
      public var petListBtn:MButton3;
      
      public var otherCoin:MLabel;
      
      public var myCell1:TradeWindowCell;
      
      public var myCell3:TradeWindowCell;
      
      public var myCell5:TradeWindowCell;
      
      private var background2:Sprite;
      
      public var myCell4:TradeWindowCell;
      
      private var saveCoinOrBeanWindow:SaveCoinOrBeanWindow;
      
      public var myCell2:TradeWindowCell;
      
      private var itemCellBg_right:Sprite;
      
      public var myPet:TradeWindowPetCell;
      
      public var otherCell1:TradeWindowCell;
      
      public var otherBean:MLabel;
      
      public var otherCell4:TradeWindowCell;
      
      private var petCellBg_right:Sprite;
      
      public var otherCell3:TradeWindowCell;
      
      private var my_coinLable:MLabel;
      
      public var otherCell5:TradeWindowCell;
      
      private var itemCellBg_left:Sprite;
      
      public var myItem:MLabel;
      
      public var otherPet:TradeWindowPetCell;
      
      public var inputCoinBtn:MButton3;
      
      public var tishiTf:MLabel;
      
      public var lockedBtn:MButton3;
      
      public function TradeWindow2()
      {
         super();
         this.init();
         this.setMouseEvent();
      }
      
      public function clearSlot(param1:int) : void
      {
         this.myCellArr[param1 - 1].removeData();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.CANCEL_TRADE);
         EventManager.dispatchEvent(_loc2_);
         this.removeData();
         this.hideBuyCursor();
      }
      
      private function setTradeBtnEnabled() : void
      {
         if(this.myMaskPane.visible == true && this.otherMaskPane.visible == true)
         {
            this.tradeBtn.enabled = true;
         }
      }
      
      private function setLineXYWH(param1:Sprite, param2:int, param3:int, param4:int, param5:int = 2) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      public function closeWindow() : void
      {
         this.removeData();
         if(this.parent)
         {
            this.parent.removeChild(this);
            this.hideBuyCursor();
         }
         if(isDestroy)
         {
            API.ui.content.destroyUIWindow(windowName);
         }
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newCell();
         this.newBtn();
         title = CN.TRADE_WINDOW_TITLE;
         this.dragModel = DragManager.getInstance();
         this.saveCoinOrBeanWindow = new SaveCoinOrBeanWindow();
         this.tradeBtn.enabled = false;
         this.myItem = BaseUtil.getLabel(LangUtil.get("TRADEWINDOW_MYNAME"),UIConfig.UI_WHITE,true);
         this.setLabel(this.myItem,163,42,73,18);
         this.otherName = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.otherName,11,42,146,18);
         this.other_coinLable = BaseUtil.getLabel(LangUtil.get("MONEY"),UIConfig.UI_ORANGE,true);
         this.setLabel(this.other_coinLable,14,360,41,18);
         this.other_beanLable = BaseUtil.getLabel(LangUtil.get("COIN") + ":",UIConfig.UI_ORANGE,true);
         this.setLabel(this.other_beanLable,14,384,41,18);
         this.my_coinLable = BaseUtil.getLabel(LangUtil.get("MONEY"),UIConfig.UI_ORANGE,true);
         this.setLabel(this.my_coinLable,164,360,41,18);
         this.my_beanLable = BaseUtil.getLabel(LangUtil.get("COIN") + ":",UIConfig.UI_ORANGE,true);
         this.setLabel(this.my_beanLable,164,384,41,18);
         this.otherCoin = BaseUtil.getLabel("0",UIConfig.UI_ORANGE,true);
         this.setLabel(this.otherCoin,73,360,76,18);
         this.otherBean = BaseUtil.getLabel("0",UIConfig.UI_ORANGE,true);
         this.setLabel(this.otherBean,73,386,76,18);
         this.myCoin = BaseUtil.getLabel("0",UIConfig.UI_ORANGE,true);
         this.setLabel(this.myCoin,223,360,76,18);
         this.myBean = BaseUtil.getLabel("0",UIConfig.UI_ORANGE,true);
         this.setLabel(this.myBean,223,386,76,18);
         this.tishiTf = BaseUtil.getLabel(LangUtil.get("TRADEWINDOW_TISHI"),UIConfig.UI_RED,true);
         this.setLabel(this.tishiTf,11,433,this.background2.width - 10,18);
         this.otherMaskPane = new Sprite();
         this.otherMaskPane.graphics.beginFill(16711680,0.3);
         this.otherMaskPane.graphics.drawRect(0,0,151,408);
         this.otherMaskPane.graphics.endFill();
         this.otherMaskPane.x = 7;
         this.otherMaskPane.y = 39;
         addChild(this.otherMaskPane);
         this.myMaskPane = new Sprite();
         this.myMaskPane.graphics.beginFill(16711680,0.3);
         this.myMaskPane.graphics.drawRect(0,0,151,408);
         this.myMaskPane.graphics.endFill();
         this.myMaskPane.x = 163;
         this.myMaskPane.y = 39;
         addChild(this.myMaskPane);
         this.myMaskPane.visible = this.otherMaskPane.visible = false;
      }
      
      public function setCoin(param1:int, param2:int) : void
      {
         param1 = param1 < 0 ? 0 : param1;
         if(param2 == 0)
         {
            this.myCoin.text = BaseUtil.formatNumber(param1);
         }
         else
         {
            this.otherCoin.text = BaseUtil.formatNumber(param1);
         }
      }
      
      private function newCell() : void
      {
         var _loc1_:int = 0;
         var _loc2_:TradeWindowCell = null;
         var _loc3_:TradeWindowCell = null;
         this.myCellArr = [];
         this.otherCellArr = [];
         _loc1_ = 0;
         while(_loc1_ < 5)
         {
            _loc2_ = new TradeWindowCell();
            _loc2_.x = 166;
            _loc2_.y = _loc2_.height * _loc1_ + 83 + _loc1_ * 3;
            addChild(_loc2_);
            this.myCellArr.push(_loc2_);
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < 5)
         {
            _loc3_ = new TradeWindowCell();
            _loc3_.x = 17;
            _loc3_.y = _loc2_.height * _loc1_ + 83 + _loc1_ * 3;
            addChild(_loc3_);
            this.otherCellArr.push(_loc3_);
            _loc1_++;
         }
         this.otherPet = new TradeWindowPetCell();
         this.otherPet.x = 14;
         this.otherPet.y = 307;
         addChild(this.otherPet);
         this.myPet = new TradeWindowPetCell();
         this.myPet.x = 166;
         this.myPet.y = 307;
         addChild(this.myPet);
      }
      
      public function setMyItemData(param1:Object) : void
      {
         this.myCellArr[param1.position - 1].setCellValue(param1);
      }
      
      public function setOtherItemData(param1:Object) : void
      {
         this.otherCellArr[param1.position - 1].setCellValue(param1);
      }
      
      public function removeData() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.myCellArr.length)
         {
            this.myCellArr[_loc1_].removeData();
            _loc1_++;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.otherCellArr.length)
         {
            this.otherCellArr[_loc2_].removeData();
            _loc2_++;
         }
         this.myPet.removeData();
         this.otherPet.removeData();
         this.myMaskPane.visible = this.otherMaskPane.visible = false;
         this.tradeBtn.enabled = false;
         this.myCoin.text = "0";
         this.otherCoin.text = "0";
         this.myBean.text = "0";
         this.otherBean.text = "0";
      }
      
      private function onTradeBtn(param1:MouseEvent) : void
      {
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.CERTAIN_TRADE);
         EventManager.dispatchEvent(_loc2_);
         this.tradeBtn.enabled = false;
         API.ui.addNotice(CN.TRADE_COMEINTO_ITEM);
      }
      
      public function hideBuyCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("ShopBuyCursorF");
         this.shangjiaBtn.selected = false;
         UIConfig.isShangjiaItem = false;
      }
      
      private function onInputCoinBtn(param1:MouseEvent) : void
      {
         var _loc2_:Number = Number(API.dataCenter.cocoNuts);
         this.saveCoinOrBeanWindow.setData(_loc2_,true);
         PopUpMananger.centerWindow(this.saveCoinOrBeanWindow,true);
      }
      
      private function onCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function setYuanbao(param1:int, param2:int) : void
      {
         param1 = param1 < 0 ? 0 : param1;
         if(param2 == 0)
         {
            this.myBean.text = BaseUtil.formatNumber(param1);
         }
         else
         {
            this.otherBean.text = BaseUtil.formatNumber(param1);
         }
      }
      
      private function onShangjia(param1:MouseEvent) : void
      {
         if(!stage)
         {
            return;
         }
         if(this.shangjiaBtn.selected)
         {
            this.hideBuyCursor();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("ShopBuyCursorF");
            this.shangjiaBtn.selected = true;
            UIConfig.isShangjiaItem = true;
         }
      }
      
      public function setOtherData(param1:Object) : void
      {
         this.lockedBtn.enabled = this.shangjiaBtn.enabled = true;
         if(API.ui.content.suiShenPet)
         {
            API.ui.content.suiShenPet.setShangjiaBtnEnbled(true);
         }
         this.otherName.text = param1.name;
      }
      
      private function newBtn() : void
      {
         this.shangjiaBtn = new MButtonF();
         this.setBtnText(this.shangjiaBtn,237,52,UIConfig.btn_width_four,CN.STALL_UP_SHELF_BUTTON_NAME);
         this.inputCoinBtn = new MButtonF();
         this.setBtnText(this.inputCoinBtn,184,407,UIConfig.btn_width_four,CN.TRADE_INPUT_COIN);
         this.inputBeanBtn = new MButtonF();
         this.setBtnText(this.inputBeanBtn,245,407,UIConfig.btn_width_four,CN.TRADE_INPUT_YUANBAO);
         this.petListBtn = new MButtonF();
         this.setBtnText(this.petListBtn,8,455,UIConfig.btn_width_four,CN.TRADE_PET_LIST);
         this.lockedBtn = new MButtonF();
         this.setBtnText(this.lockedBtn,74,455,UIConfig.btn_width_four,CN.TRADE_LOCKED_ITEM);
         this.tradeBtn = new MButtonF();
         this.setBtnText(this.tradeBtn,235,455,UIConfig.btn_width_two,CN.TRADE_WINDOW_TITLE);
         this.cancelBtn = new MButtonF();
         this.setBtnText(this.cancelBtn,277,455,UIConfig.btn_width_two,CN.COMMON_CANCEL);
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
      
      public function setOtherPetData(param1:Object) : void
      {
         this.otherPet.setCellValue(param1);
      }
      
      private function onItemUp(param1:MSpriteEvent) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:TradeWindowEvent = null;
         if(this.dragModel.dragData != null && !param1.target.getCellValue() && this.dragModel.dragSource == DragManager.ITEM_WINDOW)
         {
            this.dragModel.removeDragDataProxy(false);
            this.curCellIndex = this.myCellArr.indexOf(param1.target) + 1;
            _loc2_ = ItemData(this.dragModel.dragData).canTrade;
            if(!_loc2_)
            {
               this.dragModel.removeDragData();
               API.ui.addNotice(CN.IS_NOT_ITEM_TRADE);
               return;
            }
            _loc3_ = new TradeWindowEvent(TradeWindowEvent.ITEM_DRAG);
            _loc3_.src = this.dragModel.dragData.position;
            _loc3_.dst = this.curCellIndex;
            EventManager.dispatchEvent(_loc3_);
            this.dragModel.removeDragData();
         }
         else
         {
            this.dragModel.removeDragDataProxy();
         }
      }
      
      public function setMyPetData(param1:Object) : void
      {
         this.myPet.setCellValue(param1);
      }
      
      private function onInputBeanBtn(param1:MouseEvent) : void
      {
         var _loc2_:Number = Number(API.dataCenter.cashMoney);
         this.saveCoinOrBeanWindow.setData(_loc2_,false);
         PopUpMananger.centerWindow(this.saveCoinOrBeanWindow,true);
      }
      
      private function setBtnText(param1:MButton3, param2:int, param3:int, param4:int, param5:String) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.text = param5;
         addChild(param1);
      }
      
      private function onLockedBtn(param1:MouseEvent) : void
      {
         this.myMaskPane.visible = true;
         this.lockedBtn.enabled = this.shangjiaBtn.enabled = false;
         if(API.ui.content.suiShenPet)
         {
            API.ui.content.suiShenPet.setShangjiaBtnEnbled(false);
         }
         this.hideBuyCursor();
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.LOCK_TRADE);
         EventManager.dispatchEvent(_loc2_);
         this.setTradeBtnEnabled();
      }
      
      public function clearSlotOther(param1:int) : void
      {
         this.otherCellArr[param1 - 1].removeData();
      }
      
      private function newBackground() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         var _loc8_:Sprite = null;
         background = new MWindow_background();
         background.width = 321;
         background.height = 483;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 412;
         addChild(this.background2);
         this.itemCellBg_left = new MPane_background();
         this.itemCellBg_left.x = 11;
         this.itemCellBg_left.y = 78;
         this.itemCellBg_left.width = 147;
         this.itemCellBg_left.height = 223;
         addChild(this.itemCellBg_left);
         this.itemCellBg_right = new MPane_background();
         this.itemCellBg_right.x = 163;
         this.itemCellBg_right.y = 78;
         this.itemCellBg_right.width = 147;
         this.itemCellBg_right.height = 223;
         addChild(this.itemCellBg_right);
         this.petCellBg_left = new MPane_background();
         this.petCellBg_left.x = 11;
         this.petCellBg_left.y = 305;
         this.petCellBg_left.width = 147;
         this.petCellBg_left.height = 48;
         addChild(this.petCellBg_left);
         this.petCellBg_right = new MPane_background();
         this.petCellBg_right.x = 163;
         this.petCellBg_right.y = 305;
         this.petCellBg_right.width = 147;
         this.petCellBg_right.height = 48;
         addChild(this.petCellBg_right);
         _loc1_ = new MTextInput_background();
         _loc1_.x = 51;
         _loc1_.y = 357;
         _loc1_.width = 101;
         _loc1_.height = 21;
         addChild(_loc1_);
         _loc2_ = new MTextInput_background();
         _loc2_.x = 51;
         _loc2_.y = 383;
         _loc2_.width = 101;
         _loc2_.height = 21;
         addChild(_loc2_);
         _loc3_ = new MTextInput_background();
         _loc3_.x = 201;
         _loc3_.y = 357;
         _loc3_.width = 101;
         _loc3_.height = 21;
         addChild(_loc3_);
         var _loc4_:Sprite = new MTextInput_background();
         _loc4_.x = 201;
         _loc4_.y = 383;
         _loc4_.width = 101;
         _loc4_.height = 21;
         addChild(_loc4_);
         _loc5_ = new MIconGoldCoinF();
         _loc5_.x = 54;
         _loc5_.y = 359;
         addChild(_loc5_);
         _loc6_ = new MIconGoldYuanBaoF();
         _loc6_.x = 204;
         _loc6_.y = 387;
         addChild(_loc6_);
         var _loc7_:Sprite = new MIconGoldCoinF();
         _loc7_.x = 204;
         _loc7_.y = 359;
         addChild(_loc7_);
         _loc8_ = new MIconGoldYuanBaoF();
         _loc8_.x = 54;
         _loc8_.y = 387;
         addChild(_loc8_);
         var _loc9_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc9_,14,124,132);
         var _loc10_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc10_,14,167,132);
         var _loc11_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc11_,14,210,132);
         var _loc12_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc12_,14,253,132);
         var _loc13_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc13_,167,124,132);
         var _loc14_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc14_,167,167,132);
         var _loc15_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc15_,167,210,132);
         var _loc16_:Sprite = new LineHPicF();
         this.setLineXYWH(_loc16_,167,253,132);
      }
      
      private function setMouseEvent() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.myCellArr.length)
         {
            TradeWindowCell(this.myCellArr[_loc1_]).addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            _loc1_++;
         }
         this.shangjiaBtn.addEventListener(MouseEvent.CLICK,this.onShangjia);
         this.inputCoinBtn.addEventListener(MouseEvent.CLICK,this.onInputCoinBtn);
         this.inputBeanBtn.addEventListener(MouseEvent.CLICK,this.onInputBeanBtn);
         this.petListBtn.addEventListener(MouseEvent.CLICK,this.onPetListBtn);
         this.lockedBtn.addEventListener(MouseEvent.CLICK,this.onLockedBtn);
         this.tradeBtn.addEventListener(MouseEvent.CLICK,this.onTradeBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onCancelBtn);
      }
      
      public function lockTrade() : void
      {
         this.otherMaskPane.visible = true;
         this.setTradeBtnEnabled();
      }
      
      private function onPetListBtn(param1:MouseEvent) : void
      {
         API.ui.content.setSuiShenPetWindow();
      }
   }
}

