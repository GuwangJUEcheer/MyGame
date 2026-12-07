package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import com.mxw.uifl.events.RemitMapWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class RemitMapWindow extends MWindow
   {
      
      private var output:MLabel;
      
      private var reqLevel:MLabel;
      
      private var mapName:MLabel;
      
      private var cancelBtn:MButton3;
      
      private var _itemIcon:ItemWindowCell;
      
      private var bossName:MLabel;
      
      public var contentBg:Sprite;
      
      private var mobNames:MLabel;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var cashMoneyBtn:MButton3;
      
      private var _remitObj:Object;
      
      private var walkBtn:MButton3;
      
      private var bossTime:MLabel;
      
      private var mobLevel:MLabel;
      
      private var farmLevel:MLabel;
      
      private var remitItemNameTf:MLabel;
      
      private var buyBtn:MButton3;
      
      public function RemitMapWindow()
      {
         super();
         dats = [];
         this.init();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.parent)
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
      
      private function init() : void
      {
         this.newBackground();
         title = CN.REMITMAP_WINDOW_TITLE;
         this._itemIcon = new ItemWindowCell();
         this._itemIcon.x = 200;
         this._itemIcon.y = 48;
         addChild(this._itemIcon);
         this.remitItemNameTf = BaseUtil.getLabel("",16711680,true);
         this.remitItemNameTf.adjustContent = false;
         this.remitItemNameTf.x = 11;
         this.remitItemNameTf.y = 164;
         this.remitItemNameTf.width = this.background3.width;
         this.remitItemNameTf.height = 18;
         this.remitItemNameTf.mouseEnabled = false;
         addChild(this.remitItemNameTf);
         this.cashMoneyBtn = new MButtonF();
         this.cashMoneyBtn.x = this.background3.x;
         this.cashMoneyBtn.y = 187;
         this.cashMoneyBtn.width = UIConfig.btn_width_four;
         this.cashMoneyBtn.text = CN.REMITMAP_WINDOW_KUAISU;
         addChild(this.cashMoneyBtn);
         this.walkBtn = new MButtonF();
         this.walkBtn.x = 121;
         this.walkBtn.y = 187;
         this.walkBtn.width = UIConfig.btn_width_four;
         this.walkBtn.text = CN.REMITMAP_WINDOW_TUPU;
         addChild(this.walkBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cashMoneyBtn.isScale9Grid = this.walkBtn.isScale9Grid = this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.x = this.background3.x + this.background3.width - this.cancelBtn.width;
         this.cancelBtn.y = 187;
         addChild(this.cancelBtn);
         this.buyBtn = new MButtonF();
         this.buyBtn.x = this._itemIcon.x;
         this.buyBtn.y = this._itemIcon.y + this._itemIcon.height + 5;
         this.buyBtn.isScale9Grid = false;
         this.buyBtn.text = CN.SHOP_BUY;
         this.buyBtn.width = UIConfig.btn_width_two;
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuy);
         addChild(this.buyBtn);
         this.mapName = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.mapName,14,39,185,20);
         this.reqLevel = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.reqLevel,this.mapName.x,this.mapName.y + 20,185,20);
         this.mobLevel = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.mobLevel,this.mapName.x,this.reqLevel.y + 20,185,20);
         this.farmLevel = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.farmLevel,this.mapName.x,this.mobLevel.y + 20,185,20);
         this.bossName = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.bossName,this.mapName.x,this.farmLevel.y + 20,185,20);
         this.bossTime = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.bossTime,this.mapName.x,this.bossName.y + 20,this.remitItemNameTf.width,20);
         this.output = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.output,this.mapName.x,this.bossTime.y + 20,this.remitItemNameTf.width,20);
         this.cashMoneyBtn.addEventListener(MouseEvent.CLICK,this.onClickCashMoneyBtn);
         this.walkBtn.addEventListener(MouseEvent.CLICK,this.onClickWalkBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn);
         this.setCashMoneyBtnEnabled();
      }
      
      private function drawLayout() : void
      {
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3 - 2;
         param1.align = TextFieldAutoSize.LEFT;
         param1.adjustContent = false;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function onClickWalkBtn(param1:MouseEvent) : void
      {
         EventManager.dispatchEvent(new RemitMapWindowEvent(RemitMapWindowEvent.TO_WALK));
         this.onClickCancelBtn(null);
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.onCloseBtnClick(null);
         }
      }
      
      public function setData(param1:Object) : void
      {
         this._remitObj = param1;
         if(!this.isDatReady())
         {
            return;
         }
         this.setCashMoneyBtnEnabled();
         if(param1.hasOwnProperty("mapName"))
         {
            this.mapName.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_MAP_NAME,param1.mapName);
         }
         if(param1.hasOwnProperty("reqLevel"))
         {
            this.reqLevel.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_REP_LEVEL,param1.reqLevel);
         }
         if(param1.hasOwnProperty("mobLevel"))
         {
            this.mobLevel.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_MOB_LEVEL,param1.mobLevel);
         }
         if(param1.hasOwnProperty("farmLevel"))
         {
            this.farmLevel.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_FADRM_LEVEL,param1.farmLevel);
         }
         if(param1.hasOwnProperty("bossName"))
         {
            this.bossName.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_BOSS_NAME,param1.bossName);
         }
         if(param1.hasOwnProperty("bossTime"))
         {
            this.bossTime.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_BOSS_TIME,param1.bossTime);
         }
         if(param1.hasOwnProperty("output"))
         {
            this.output.htmlText = CN.replaceString(CN.REMITMAP_WINDOW_OUTPUT,param1.output);
         }
         this.setItemData();
         this.remitItemNameTf.text = "";
         if(API.dataCenter.isVIP)
         {
            this.remitItemNameTf.text = CN.REMITMAP_IS_VIP;
         }
         else
         {
            this.remitItemNameTf.text = CN.replaceString(CN.REMITMAP_WINDOW_XIAOHAO_ZHIHE,StringTool.getItemString(StringTool.getmapmoveInfo().itemid));
         }
      }
      
      public function setCashMoneyBtnEnabled() : Boolean
      {
         if(API.dataCenter.isBagExistItem(StringTool.getmapmoveInfo().itemid) == 0 && !API.dataCenter.isVIP)
         {
            this.cashMoneyBtn.enabled = false;
         }
         else
         {
            this.cashMoneyBtn.enabled = true;
         }
         return this.cashMoneyBtn.enabled;
      }
      
      public function updateIconContainer() : void
      {
         if(this._itemIcon)
         {
            this._itemIcon.setFilters(this.setCashMoneyBtnEnabled());
            this._itemIcon.setDataCount(API.dataCenter.isBagExistItem(StringTool.getmapmoveInfo().itemid));
         }
      }
      
      override protected function onDatReady() : void
      {
         if(this._remitObj)
         {
            this.setData(this._remitObj);
         }
      }
      
      private function onClickCashMoneyBtn(param1:MouseEvent) : void
      {
         if(this.setCashMoneyBtnEnabled())
         {
            this.onClickCancelBtn(null);
            if(API.dataCenter.playerLevel < this._remitObj.reqLevel)
            {
               API.ui.addNotice(CN.replaceString(CN.REMITMAP_WINDOW_WUFA_JINRU_MAP,this._remitObj.reqLevel));
               return;
            }
            if(API.map.nowInCopy)
            {
               API.ui.addNotice(CN.REMITMAP_WINDOW_FUBEN_BUNENG_CHUANSONG);
               return;
            }
            if(API.map.nowInZhanChang)
            {
               API.ui.addNotice(CN.REMITMAP_WINDOW_ZHANDOU_BUNENG_CHUANSONG);
               return;
            }
            EventManager.dispatchEvent(new RemitMapWindowEvent(RemitMapWindowEvent.TO_USE_MONEY));
            if(API.ui.content.worldMap)
            {
               API.ui.content.worldMap.onCloseBtnClick(null);
            }
         }
         else
         {
            API.ui.addNotice(CN.REMITMAP_WINDOW_CHUANSONG_ITEM);
         }
      }
      
      private function onClickBuy(param1:MouseEvent) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = StringTool.getmapmoveInfo().itemid;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function setItemData() : void
      {
         var _loc1_:ItemData = ItemFactory.createSingleItem(StringTool.getmapmoveInfo().itemid);
         this._itemIcon.setCellValue(_loc1_);
         this._itemIcon.setDataCount(API.dataCenter.isBagExistItem(StringTool.getmapmoveInfo().itemid));
         this._itemIcon.setFilters(this.setCashMoneyBtnEnabled());
      }
      
      public function destroy() : void
      {
         this.mapName.text = "";
         this.mobNames.text = "";
         this.bossName.text = "";
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 284;
         background.height = 220;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 35;
         this.background2.width = background.width - 12;
         this.background2.height = 180;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 38;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 130;
         addChild(this.background3);
      }
   }
}

