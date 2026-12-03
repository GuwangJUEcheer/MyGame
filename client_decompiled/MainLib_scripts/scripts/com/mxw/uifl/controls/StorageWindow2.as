package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.DataCenter;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.StorageWindowCell;
   import com.mxw.uifl.events.StorageWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.ui.Mouse;
   import flash.utils.getTimer;
   
   public class StorageWindow2 extends UIWindow
   {
      
      public static const rowCount:int = 6;
      
      public var tf2:MLabel;
      
      public var clearPack:MButton3;
      
      public var cellCountTf:MLabel;
      
      private var curContainer:Sprite;
      
      private var curCellIndex:int;
      
      public var cellBackground:Sprite;
      
      public var cellContainer:Sprite;
      
      public var saveMoney:MButton3;
      
      private var itemArr:Array;
      
      public var itemCellContainerBg:Sprite;
      
      public var moneyTf:MLabel;
      
      private var dragModel:DragManager;
      
      private var tabBtnArr:Array;
      
      private var saveOrTakeMoneyWindow:SaveAndTakeMoneyWindow;
      
      private var hgap:int = 1;
      
      private var _goldCoin:Number;
      
      private var activeBtn:MButton3;
      
      private var totalItem:int;
      
      public var takeMoney:MButton3;
      
      private var lastClickTime:int;
      
      private var curCellData:Object;
      
      private var _itemsLen:int;
      
      private var curType:int;
      
      private var cellArr:Array;
      
      private var vgap:int = 1;
      
      private var cellContainerArr:Array;
      
      private var data:Object;
      
      private var _popupMenu:MPopupMenu;
      
      private var curCell:Object;
      
      private var totalCell:int;
      
      public var coinPng:Sprite;
      
      public var textinputBg:Sprite;
      
      private var _i:int;
      
      public var takeBatch:MButton3;
      
      public var line:Sprite;
      
      private var curBtn:MButton3;
      
      public var tf1:MLabel;
      
      public function StorageWindow2()
      {
         super(275,394);
         dats = [];
         this.init();
         this.setupMouseEvents();
         this.initCellCount();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(UIConfig.isEnableMove)
         {
            UIConfig.isEnableMove = false;
            Mouse.show();
         }
         this.hideCursor();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
         if(isDestroy)
         {
            API.ui.content.destroyUIWindow(windowName);
         }
         this.dragModel.removeDragDataProxy();
      }
      
      private function init() : void
      {
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 39;
         this.cellBackground.width = 263;
         this.cellBackground.height = 349;
         addChild(this.cellBackground);
         this.itemCellContainerBg = new MPane_background();
         this.itemCellContainerBg.x = 11;
         this.itemCellContainerBg.y = 65;
         this.itemCellContainerBg.width = 253;
         this.itemCellContainerBg.height = 212;
         addChild(this.itemCellContainerBg);
         title = CN.STORAGE_WINDOW_TITLE;
         this.textinputBg = new MTextInput_background();
         this.textinputBg.x = 112;
         this.textinputBg.y = 312;
         this.textinputBg.width = 139;
         this.textinputBg.height = 21;
         addChild(this.textinputBg);
         this.clearPack = new MButtonF();
         this.clearPack.x = 16;
         this.clearPack.y = 281;
         this.clearPack.isDelay = true;
         this.clearPack.text = CN.STORAGE_CLEAR;
         this.clearPack.width = UIConfig.btn_width_four;
         addChild(this.clearPack);
         this.takeBatch = new MButtonF();
         this.takeBatch.x = 203;
         this.takeBatch.y = 281;
         this.takeBatch.width = UIConfig.btn_width_four;
         this.takeBatch.text = CN.SAVE_AND_TAKE_BATCH;
         addChild(this.takeBatch);
         this.saveMoney = new MButtonF();
         this.saveMoney.text = CN.SAVE_MONEY;
         this.saveMoney.isScale9Grid = false;
         this.saveMoney.width = UIConfig.btn_width_two;
         this.saveMoney.x = 112;
         this.saveMoney.y = 339;
         addChild(this.saveMoney);
         this.takeMoney = new MButtonF();
         this.takeMoney.isScale9Grid = false;
         this.takeMoney.width = UIConfig.btn_width_two;
         this.takeMoney.text = CN.TAKE_MONEY;
         this.takeMoney.x = 216;
         this.takeMoney.y = 339;
         addChild(this.takeMoney);
         this.activeBtn = new MTabButtonF();
         this.activeBtn.isDelay = true;
         this.activeBtn.x = 57;
         this.activeBtn.y = 46;
         this.activeBtn.width = UIConfig.btn_width_two;
         this.activeBtn.text = CN.ITMEWINDOW2_WANT;
         this.line = new LineHPicF();
         this.line.x = 11;
         this.line.y = 307;
         this.line.width = 252;
         addChild(this.line);
         this.coinPng = new MIconGoldCoinF();
         this.coinPng.x = 115;
         this.coinPng.y = 314;
         addChild(this.coinPng);
         this.cellCountTf = BaseUtil.getLabel("",16773120);
         this.setTextFieldXYWH(this.cellCountTf,224,47,40,16);
         this.cellCountTf.mouseEnabled = false;
         this.cellCountTf.visible = false;
         this.moneyTf = BaseUtil.getLabel("",16773120);
         this.setTextFieldXYWH(this.moneyTf,136,314,89,16);
         this.moneyTf.mouseEnabled = false;
         this.tf1 = BaseUtil.getLabel(CN.STORAGE_SAVE_MONEY,16773120);
         this.setTextFieldXYWH(this.tf1,42,312,70,18);
         this.tf2 = BaseUtil.getLabel(CN.SAVE_AND_TAKE_BATCH_SAY,16773120);
         this.setTextFieldXYWH(this.tf2,44,365,202,18);
         this.tf1.mouseEnabled = this.tf2.mouseEnabled = false;
         this.cellContainer = new Sprite();
         this.cellContainer.x = 11;
         this.cellContainer.y = 65;
         this.addChild(this.cellContainer);
         this.saveOrTakeMoneyWindow = new SaveAndTakeMoneyWindow();
         this.dragModel = DragManager.getInstance();
      }
      
      public function updateData() : void
      {
         this.setItemCellData();
      }
      
      public function setSingleData(param1:Object) : void
      {
         var _loc3_:int = 0;
         var _loc2_:ItemData = param1 as ItemData;
         this.showCellCount();
         if(this.curType + 1 != Math.ceil(_loc2_.position / 30))
         {
            return;
         }
         if(_loc2_.position > 0)
         {
            _loc3_ = _loc2_.position % 30;
            _loc3_ = _loc3_ == 0 ? 29 : _loc3_ - 1;
            this.cellArr[_loc3_].setCellValue(param1);
         }
      }
      
      private function onItemClick(param1:MSpriteEvent) : void
      {
         var _loc5_:StorageWindowEvent = null;
         var _loc6_:Array = null;
         var _loc2_:int = this.cellArr.indexOf(param1.currentTarget);
         var _loc3_:int = this.curType * 30 + _loc2_ + 1;
         var _loc4_:ItemData = param1.target.getCellValue();
         if(UIConfig.isSaveOrTakeItem && Boolean(_loc4_))
         {
            _loc5_ = new StorageWindowEvent(StorageWindowEvent.ITEM_PLY);
            _loc5_.src = _loc3_;
            _loc5_.dst = 0;
            EventManager.dispatchEvent(_loc5_);
            return;
         }
         if(UIConfig.isEnableMove)
         {
            UIConfig.isEnableMove = false;
            Mouse.show();
            return;
         }
         if(this.dragModel.dragData == null && Boolean(_loc4_))
         {
            _loc6_ = [CN.MENU_YIDONG,CN.MENU_XIAOHUI];
            this._popupMenu = new MPopupMenu(_loc6_);
            this._popupMenu.x = param1.target.x + param1.target.width / 2 + this.itemCellContainerBg.x;
            this._popupMenu.y = param1.target.y + param1.target.height / 2 + this.itemCellContainerBg.y;
            addChild(this._popupMenu);
            this.curCellData = param1.target.getCellValue();
            this._popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onClickPopupMenu);
            this.curCell = param1.target;
         }
      }
      
      private function setCellItem(param1:int) : void
      {
         this.curType = param1;
         this.setItemCellData();
      }
      
      private function removeCellContainer() : void
      {
         var _loc1_:int = 0;
         if(this.cellContainerArr)
         {
            _loc1_ = 0;
            while(_loc1_ < this.cellContainerArr.length)
            {
               while(this.cellContainerArr[_loc1_].numChildren > 0)
               {
                  this.cellContainerArr[_loc1_].removeChildAt(0);
               }
               _loc1_++;
            }
         }
      }
      
      override public function initWindow() : void
      {
      }
      
      public function setGridCount() : void
      {
         this.data = null;
         this.setData();
      }
      
      private function removeTabBtn() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this.tabBtnArr)
         {
            _loc1_ = int(this.tabBtnArr.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               removeChild(this.tabBtnArr[_loc2_]);
               this.tabBtnArr[_loc2_] = null;
               _loc2_++;
            }
         }
      }
      
      public function setData() : void
      {
         this.data = DataCenter.getInstance().getStorageItems();
         this.totalCell = this.data.commonSlots;
         this.totalItem = this.data.itemCount;
         this.createTabBtn();
         this.setItemCellData();
         this.setGoldCoin(this.data.goldCoin);
         this.showCellCount();
      }
      
      private function destroyItem() : void
      {
         API.ui.content.itemFrame.destroyItem(this.curCellData);
      }
      
      private function getcurTypedata() : Array
      {
         var _loc6_:Object = null;
         var _loc1_:Array = [];
         this.data = DataCenter.getInstance().getStorageItems();
         var _loc2_:int = this.curType * 30;
         var _loc3_:int = (this.curType + 1) * 30;
         var _loc4_:int = int(this.data.items.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this.data.items[_loc5_];
            if(_loc6_.position > _loc2_ && _loc6_.position <= _loc3_)
            {
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         return _loc1_;
      }
      
      private function onEventFrame(param1:Event) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         if(this._i < this._itemsLen)
         {
            _loc2_ = this.itemArr[this._i];
            if(_loc2_.position > 0)
            {
               _loc3_ = _loc2_.position % 30;
               _loc3_ = _loc3_ == 0 ? 29 : _loc3_ - 1;
               this.cellArr[_loc3_].setCellValue(_loc2_);
            }
            ++this._i;
         }
         else
         {
            this.removeEventListener(Event.ENTER_FRAME,this.onEventFrame);
            this.showCellCount();
         }
      }
      
      public function hideCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("StorageTakeCursorF");
         this.takeBatch.selected = false;
         UIConfig.isSaveOrTakeItem = false;
      }
      
      private function onClickPopupMenu(param1:MPopupMenuEvent) : void
      {
         switch(param1.itemText)
         {
            case CN.MENU_YIDONG:
               this.moveItem();
               break;
            case CN.MENU_XIAOHUI:
               UIConfig.isDestoryItem = false;
               this.destroyItem();
         }
         this._popupMenu = null;
      }
      
      override protected function onDatReady() : void
      {
         addChild(this.activeBtn);
         this.setData();
      }
      
      private function onItemDoubleClick(param1:MSpriteEvent) : void
      {
         var _loc5_:StorageWindowEvent = null;
         var _loc2_:int = this.cellArr.indexOf(param1.currentTarget);
         var _loc3_:int = this.curType * 30 + _loc2_ + 1;
         var _loc4_:ItemData = param1.target.getCellValue();
         if(Config.openDoubleClickSave && Boolean(_loc4_))
         {
            _loc5_ = new StorageWindowEvent(StorageWindowEvent.ITEM_PLY);
            _loc5_.src = _loc3_;
            _loc5_.dst = 0;
            EventManager.dispatchEvent(_loc5_);
            return;
         }
      }
      
      public function showCellCount() : void
      {
         var _loc1_:int = int(API.dataCenter.storageItemArray.length);
         this.cellCountTf.text = "" + _loc1_ + "/" + this.totalCell;
         this.updateWindowTitle(_loc1_);
      }
      
      private function updateWindowTitle(param1:int) : void
      {
         title = CN.STORAGE_WINDOW_TITLE + "(" + param1 + "/" + this.totalCell + ")";
      }
      
      private function onItemDown(param1:MSpriteEvent) : void
      {
         if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
         {
            param1.target.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
         }
      }
      
      private function onItemOut(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      private function setupMouseEvents() : void
      {
         this.activeBtn.addEventListener(MouseEvent.CLICK,this.mouseClickActiveBtn);
         this.clearPack.addEventListener(MouseEvent.CLICK,this.onClickClearBtn);
         this.takeBatch.addEventListener(MouseEvent.CLICK,this.onClickTakeBatchBtn);
         this.saveMoney.addEventListener(MouseEvent.CLICK,this.onClickSaveBtn);
         this.takeMoney.addEventListener(MouseEvent.CLICK,this.onClickSaveBtn);
      }
      
      private function removeDataAll() : void
      {
         var _loc1_:int = int(this.cellArr.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.cellArr[_loc2_].removeData();
            _loc2_++;
         }
      }
      
      private function onClickSaveBtn(param1:MouseEvent) : void
      {
         if(param1.target == this.saveMoney)
         {
            this.saveOrTakeMoneyWindow.setData(API.dataCenter.cocoNuts,true);
         }
         else if(param1.target == this.takeMoney)
         {
            this.saveOrTakeMoneyWindow.setData(this._goldCoin,false);
         }
         PopUpMananger.centerWindow(this.saveOrTakeMoneyWindow,true);
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         if(this.dragModel.dragData == null && param1.target.getCellValue() != null)
         {
            this.dragModel.createDragDataProxy(stage,param1.target.getCellIcon(),param1.target.getCellValue(),DragManager.STORAGE_WINDOW);
         }
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      private function moveItem() : void
      {
         if(this.dragModel.dragData == null && Boolean(this.curCellData))
         {
            Mouse.hide();
            UIConfig.isEnableMove = true;
            this.dragModel.createDragDataProxy(stage,this.curCell.getCellIcon(),this.curCellData,DragManager.STORAGE_WINDOW);
         }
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
      
      private function createTabBtn() : void
      {
         var _loc2_:MButton3 = null;
         this.removeTabBtn();
         this.tabBtnArr = [];
         var _loc1_:int = Math.ceil(this.totalCell / 30);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new MTabButtonF();
            _loc2_.isScale9Grid = false;
            _loc2_.width = UIConfig.btn_width_one;
            _loc2_.x = 17 + _loc3_ * _loc2_.width + 3;
            _loc2_.y = 46;
            _loc2_.text = UIConfig.storageTabBtnName[_loc3_];
            addChild(_loc2_);
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickTabBtn);
            this.tabBtnArr.push(_loc2_);
            _loc3_++;
         }
         if(_loc1_ >= 9)
         {
            this.activeBtn.visible = false;
         }
         this.activeBtn.x = this.tabBtnArr[this.tabBtnArr.length - 1].x + this.tabBtnArr[this.tabBtnArr.length - 1].width;
         this.curBtn = this.tabBtnArr[0];
         this.curBtn.enabled = false;
      }
      
      public function setGoldCoin(param1:Number) : void
      {
         this.moneyTf.text = BaseUtil.formatNumber(param1);
         this._goldCoin = param1;
      }
      
      private function initCellCount(param1:int = 30) : void
      {
         var _loc2_:StorageWindowCell = null;
         this.cellArr = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_ = new StorageWindow2CellF();
            if(_loc3_ % rowCount != 0)
            {
               _loc2_.x = _loc2_.width * (_loc3_ % rowCount) + this.hgap * (_loc3_ % rowCount) + 4;
            }
            else
            {
               _loc2_.x = _loc2_.width * (_loc3_ % rowCount) + 4;
            }
            if(int(_loc3_ / rowCount) != 0)
            {
               _loc2_.y = _loc2_.height * (int(_loc3_ / rowCount)) + this.vgap * (int(_loc3_ / rowCount)) + 4;
            }
            else
            {
               _loc2_.y = _loc2_.height * (int(_loc3_ / rowCount)) + 4;
            }
            _loc2_.doubleClickEnabled = true;
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onItemDown,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick,false,0,true);
            this.cellContainer.addChild(_loc2_);
            this.cellArr.push(_loc2_);
            _loc3_++;
         }
      }
      
      public function updateSlotData(param1:int, param2:int) : void
      {
         if(!isDatReady())
         {
            return;
         }
         if(this.curType + 1 != Math.ceil(param1 / 30))
         {
            return;
         }
         var _loc3_:int = param1 % 30;
         _loc3_ = _loc3_ == 0 ? 29 : _loc3_ - 1;
         this.cellArr[_loc3_].setDataCount(param2);
      }
      
      private function onItemUp(param1:MSpriteEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:StorageWindowEvent = null;
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(this.dragModel.dragData != null)
         {
            this.curCellIndex = this.cellArr.indexOf(param1.currentTarget);
            _loc2_ = this.curType * 30 + this.curCellIndex + 1;
            if(this.dragModel.dragSource == DragManager.STORAGE_WINDOW || this.dragModel.dragSource == DragManager.ITEM_WINDOW)
            {
               this.dragModel.removeDragDataProxy(false);
               if(this.dragModel.dragSource == DragManager.STORAGE_WINDOW)
               {
                  _loc3_ = new StorageWindowEvent(StorageWindowEvent.ITEM_MOVE);
               }
               else
               {
                  _loc3_ = new StorageWindowEvent(StorageWindowEvent.ITEM_SAVE);
               }
               _loc3_.src = this.dragModel.dragData.position;
               _loc3_.dst = _loc2_;
               EventManager.dispatchEvent(_loc3_);
               this.dragModel.removeDragData();
            }
         }
      }
      
      private function onClickTabBtn(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.target as MButton3;
         if(this.curBtn)
         {
            this.curBtn.enabled = true;
         }
         this.curBtn = _loc2_;
         this.curBtn.enabled = false;
         var _loc3_:int = 0;
         while(_loc3_ < this.tabBtnArr.length)
         {
            if(_loc2_.text == this.tabBtnArr[_loc3_].text)
            {
               this.setCellItem(_loc3_);
            }
            _loc3_++;
         }
      }
      
      private function mouseClickActiveBtn(param1:MouseEvent) : void
      {
         API.ui.content.showEnlargeWindow();
         var _loc2_:int = StringTool.get_FuZhuWuPin_id_cangku_KZF_count(this.tabBtnArr.length - 1);
         if(API.ui.content.enlargeWindow)
         {
            API.ui.content.enlargeWindow.setData(_loc2_,1,this.tabBtnArr.length + 1);
         }
      }
      
      private function onUp(param1:MouseEvent) : void
      {
         if(this.dragModel.dragData != null)
         {
            this.dragModel.removeDragDataProxy();
         }
      }
      
      private function onClickClearBtn(param1:MouseEvent) : void
      {
         var _loc3_:StorageWindowEvent = null;
         var _loc2_:int = getTimer();
         if(_loc2_ - this.lastClickTime > 1000)
         {
            this.lastClickTime = _loc2_;
            _loc3_ = new StorageWindowEvent(StorageWindowEvent.CLEAR_PACK);
            EventManager.dispatchEvent(_loc3_);
         }
         else
         {
            API.ui.addNotice(CN.CLICK_TOO_FAST);
         }
      }
      
      private function setItemCellData() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         this.removeDataAll();
         this.itemArr = [];
         this.itemArr = this.getcurTypedata();
         var _loc1_:int = int(this.itemArr.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.itemArr[_loc2_];
            if(_loc3_.position >= 0)
            {
               _loc4_ = _loc3_.position % 30;
               _loc4_ = _loc4_ == 0 ? 29 : _loc4_ - 1;
               this.cellArr[_loc4_].setCellValue(_loc3_);
            }
            _loc2_++;
         }
         this.showCellCount();
      }
      
      public function get itemWindow() : *
      {
         return API.ui.content.itemFrame;
      }
      
      private function get totalItemCount() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = int(this.cellArr.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.cellArr[_loc3_].getCellValue())
            {
               _loc1_++;
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      public function clearSlot(param1:int) : void
      {
         var _loc2_:int = 0;
         if(!isDatReady())
         {
            return;
         }
         if(param1 > 0)
         {
            this.showCellCount();
            if(this.curType + 1 != Math.ceil(param1 / 30))
            {
               return;
            }
            _loc2_ = param1 % 30;
            _loc2_ = _loc2_ == 0 ? 29 : _loc2_ - 1;
            this.cellArr[_loc2_].removeData();
         }
      }
      
      private function onClickTakeBatchBtn(param1:MouseEvent) : void
      {
         if(this.dragModel.dragData != null && UIConfig.isEnableMove)
         {
            this.dragModel.removeDragDataProxy();
            UIConfig.isEnableMove = false;
         }
         if(this.takeBatch.selected)
         {
            this.hideCursor();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("StorageTakeCursorF");
            this.takeBatch.selected = true;
            UIConfig.isSaveOrTakeItem = true;
         }
      }
   }
}

