package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.api.IShopWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.cell.ShopWindowCell;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.events.ShopWindowEvent;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import fl.events.ScrollEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class ShopWindow2 extends MWindow implements IShopWindow
   {
      
      private var _tabBtnWidthArr:Array = [0,UIConfig.btn_width_one,UIConfig.btn_width_two,UIConfig.btn_width_three,UIConfig.btn_width_four];
      
      public var tabBtn:MButton3;
      
      private var tabBtnIndex:int;
      
      public var saleBtn:MButton3;
      
      private var guideTipPane:GuideTipPane;
      
      private var _count:int = 1;
      
      private var curType:int;
      
      private var cellArr:Array;
      
      private var vgap:int = 3;
      
      private var data:Object;
      
      public var mendBtn:MButton3;
      
      public var cellBackground:Sprite;
      
      private var tabBtnContainer:Sprite;
      
      private var frame_count:int = 10;
      
      private var cellContainer:Sprite;
      
      public var background2:Sprite;
      
      private var dragModel:DragManager;
      
      private var tabBtnArr:Array;
      
      private var buyAndSaleItemWindow:BuyAndSaleItemWindow;
      
      private var itemObj:Object;
      
      public var quickSaleBtn:MButton3;
      
      private var scrollPaneShop:ScrollPane;
      
      private var hgap:int = 6;
      
      public var buyBtn:MButton3;
      
      private var curBtn:MButton3;
      
      private var _isBuy:Boolean;
      
      public function ShopWindow2()
      {
         super();
         dats = [];
         this.init();
         this.setupMouseEvents();
      }
      
      private function showBuyAndSaleWindow(param1:Object, param2:Boolean = false) : void
      {
         var _loc3_:int = 0;
         var _loc4_:ShopWindowEvent = null;
         if(param1)
         {
            if(!this._isBuy && !param2)
            {
               _loc3_ = Math.floor(param1.price * param1.count / 3);
               _loc4_ = new ShopWindowEvent(ShopWindowEvent.SELL_ITEM);
               if(ItemType.isItemAZhuangBei(param1.id))
               {
                  if(Boolean(param1.inlayList) && param1.inlayList.length > 0)
                  {
                     API.ui.addNotice(CN.NOT_SALE_ON_EQP_STONE);
                     return;
                  }
                  if((param1.aptitude == CocoEquip.APTITUDE_WHITE || param1.aptitude == CocoEquip.APTITUDE_BLUE) && param1.strengthLevel < 6 && !ItemType.isItemAShiZhuang(param1.id) && !ItemType.isItemAPetShiZhuang(param1.id) && !ItemFactory.isItemAYuLian(param1.id) && !ItemType.isHuiZhang(param1.id))
                  {
                     _loc4_.slot = param1.position;
                     _loc4_.id = param1.id;
                     _loc4_.count = param1.count;
                     EventManager.dispatchEvent(_loc4_);
                  }
                  else
                  {
                     if(!this.buyAndSaleItemWindow)
                     {
                        this.buyAndSaleItemWindow = new BuyAndSaleItemWindow();
                     }
                     this.buyAndSaleItemWindow.setData(param1,this._isBuy);
                  }
               }
               else if(_loc3_ >= 500 || ItemType.isItemFuZhuWuPin(param1.id) || ItemType.isItemTeShuWuPin(param1.id) || ItemType.isItemABaoShi(param1.id) || ItemType.isItemLiBao(param1.id) || ItemType.isItemAHunJie(param1.id))
               {
                  if(!this.buyAndSaleItemWindow)
                  {
                     this.buyAndSaleItemWindow = new BuyAndSaleItemWindow();
                  }
                  this.buyAndSaleItemWindow.setData(param1,this._isBuy);
               }
               else
               {
                  _loc4_.slot = param1.position;
                  _loc4_.id = param1.id;
                  _loc4_.count = param1.count;
                  EventManager.dispatchEvent(_loc4_);
               }
            }
            else
            {
               if(!this.buyAndSaleItemWindow)
               {
                  this.buyAndSaleItemWindow = new BuyAndSaleItemWindow();
               }
               this.buyAndSaleItemWindow.setData(param1,true);
            }
         }
      }
      
      public function onClickMendBtn(param1:MouseEvent) : void
      {
         API.ui.content.showMendEtcWindow();
      }
      
      private function init() : void
      {
         background = new MWindow_background();
         background.width = 275;
         background.height = 325;
         addChild(background);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.width = background.width - 12;
         this.background2.height = 251;
         addChild(this.background2);
         this.cellBackground = new MPane_background();
         this.cellBackground.x = 10;
         this.cellBackground.y = 66;
         this.cellBackground.width = 255;
         this.cellBackground.height = 220;
         addChild(this.cellBackground);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         titleTextField = new TextField();
         addChild(titleTextField);
         title = CN.SHOPWINDOW_TITLE;
         this.buyBtn = new MButtonF();
         this.buyBtn.width = UIConfig.btn_width_two;
         this.buyBtn.x = 17;
         this.buyBtn.y = 297;
         addChild(this.buyBtn);
         this.saleBtn = new MButtonF();
         this.saleBtn.width = UIConfig.btn_width_two;
         this.saleBtn.x = 83;
         this.saleBtn.y = 297;
         addChild(this.saleBtn);
         this.quickSaleBtn = new MButtonF();
         this.quickSaleBtn.width = UIConfig.btn_width_two;
         this.quickSaleBtn.x = 143;
         this.quickSaleBtn.y = 297;
         addChild(this.quickSaleBtn);
         this.mendBtn = new MButtonF();
         this.mendBtn.x = 221;
         this.mendBtn.y = 297;
         this.mendBtn.width = UIConfig.btn_width_two;
         addChild(this.mendBtn);
         this.buyBtn.text = CN.SHOP_BUY;
         this.saleBtn.text = CN.SHOP_SALE;
         this.quickSaleBtn.text = LangUtil.get("SHOP_QUICK_SALE");
         this.quickSaleBtn.width = UIConfig.btn_width_four;
         this.buyBtn.isScale9Grid = this.saleBtn.isScale9Grid = this.quickSaleBtn.isScale9Grid = false;
         this.mendBtn.text = CN.MEND;
         this.mendBtn.isScale9Grid = false;
         this.mendBtn.addEventListener(MouseEvent.CLICK,this.onClickMendBtn);
         addChild(this.mendBtn);
         this.tabBtnContainer = new Sprite();
         this.tabBtnContainer.x = 17;
         this.tabBtnContainer.y = 46;
         addChild(this.tabBtnContainer);
         this.cellContainer = new Sprite();
         this.scrollPaneShop = new ScrollPane();
         this.scrollPaneShop.x = 10;
         this.scrollPaneShop.y = 66;
         this.scrollPaneShop.width = 255;
         this.scrollPaneShop.height = 220;
         this.scrollPaneShop.source = this.cellContainer;
         this.scrollPaneShop.verticalScrollPolicy = ScrollPolicy.ON;
         this.scrollPaneShop.horizontalScrollPolicy = ScrollPolicy.OFF;
         addChild(this.scrollPaneShop);
         this.scrollPaneShop.addEventListener(ScrollEvent.SCROLL,this.onShopScroll);
         this.scrollPaneShop.update();
         setChildIndex(this.tabBtnContainer,numChildren - 1);
         setChildIndex(this.buyBtn,numChildren - 1);
         setChildIndex(this.saleBtn,numChildren - 1);
         setChildIndex(this.quickSaleBtn,numChildren - 1);
         setChildIndex(this.mendBtn,numChildren - 1);
         setChildIndex(closeBtn,numChildren - 1);
         this.dragModel = DragManager.getInstance();
      }
      
      private function __closeGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && contains(this.guideTipPane))
         {
            removeChild(this.guideTipPane);
         }
         this.guideTipPane = null;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.__closeGuideTipPane();
         this.removeDataAll();
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
         if(isDestroy)
         {
            API.ui.content.destroyUIWindow(windowName);
         }
         if(this.buyBtn.selected)
         {
            this.hideBuyCursor();
         }
         if(this.saleBtn.selected)
         {
            this.hideSaleCursor();
         }
         if(this.dragModel.dragData != null)
         {
            this.dragModel.removeDragDataProxy(false);
            this.dragModel.removeDragData();
         }
      }
      
      private function removeCellContainer() : void
      {
         while(this.cellContainer.numChildren != 0)
         {
            this.cellContainer.removeChildAt(0);
         }
      }
      
      private function initCellCount(param1:int) : void
      {
         var _loc2_:ShopWindowCell = null;
         this.removeCellContainer();
         this.cellArr = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_ = new ShopWindowCell();
            if(_loc3_ % 2 != 0)
            {
               _loc2_.x = _loc2_.width * (_loc3_ % 2) + this.hgap * (_loc3_ % 2);
            }
            else
            {
               _loc2_.x = _loc2_.width * (_loc3_ % 2) + this.hgap;
            }
            if(int(_loc3_ / 2) != 0)
            {
               _loc2_.y = _loc2_.height * (int(_loc3_ / 2)) + this.vgap * (int(_loc3_ / 2));
            }
            else
            {
               _loc2_.y = _loc2_.height * (int(_loc3_ / 2)) + this.vgap;
            }
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp);
            this.cellContainer.addChild(_loc2_);
            this.cellArr.push(_loc2_);
            _loc3_++;
         }
         this.scrollPaneShop.verticalScrollPosition = 0;
         this.scrollPaneShop.update();
         this.updateVisibleCellInteraction();
      }
      
      private function onShopScroll(param1:ScrollEvent) : void
      {
         this.clearTransientDragState();
         this.updateVisibleCellInteraction();
      }
      
      private function updateVisibleCellInteraction() : void
      {
         var _loc1_:ShopWindowCell = null;
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         var _loc4_:Boolean = false;
         if(!this.cellArr || !this.scrollPaneShop)
         {
            return;
         }
         _loc2_ = this.scrollPaneShop.verticalScrollPosition;
         _loc3_ = _loc2_ + this.scrollPaneShop.height;
         for each(_loc1_ in this.cellArr)
         {
            _loc4_ = _loc1_.y >= _loc2_ && _loc1_.y + _loc1_.height <= _loc3_;
            _loc1_.mouseEnabled = _loc4_;
            _loc1_.mouseChildren = _loc4_;
         }
      }
      
      private function setCellItem(param1:int) : void
      {
         this.curType = param1;
         this.setItemCellData(param1);
      }
      
      private function createTabBtn() : void
      {
         var _loc1_:MButton3 = null;
         var _loc3_:Object = null;
         this.removeTabBtn();
         this.tabBtnArr = [];
         var _loc2_:int = 0;
         for each(_loc3_ in this.data.groups)
         {
            _loc1_ = new MTabButtonF();
            _loc1_.text = _loc3_.name;
            _loc1_.isScale9Grid = false;
            _loc1_.width = this.getTabBtnWidth(_loc3_.name);
            _loc1_.x = this.tabBtnContainer.width + 1;
            this.tabBtnContainer.addChild(_loc1_);
            _loc1_.addEventListener(MouseEvent.CLICK,this.onClickTabBtn);
            _loc1_.addEventListener(MouseEvent.MOUSE_UP,this.onControlMouseUp);
            this.tabBtnArr.push(_loc1_);
            _loc2_++;
         }
         this.curBtn = this.tabBtnArr[0];
         this.curBtn.enabled = false;
         this.setItemCellData(0);
      }
      
      private function removeTabBtn() : void
      {
         var _loc1_:DisplayObject = null;
         while(this.tabBtnContainer.numChildren > 0)
         {
            _loc1_ = this.tabBtnContainer.getChildAt(0);
            this.tabBtnContainer.removeChild(_loc1_);
            _loc1_ = null;
         }
      }
      
      private function removeDataAll() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         this.removeCellContainer();
         while(this.tabBtnContainer.numChildren > 0)
         {
            this.tabBtnContainer.removeChildAt(0);
         }
         if(this.tabBtnArr)
         {
            _loc1_ = 0;
            while(_loc1_ < this.tabBtnArr.length)
            {
               while(this.tabBtnArr[_loc1_].numChildren > 0)
               {
                  this.tabBtnArr[_loc1_].removeChildAt(0);
               }
               _loc1_++;
            }
         }
         if(this.cellArr)
         {
            _loc2_ = 0;
            while(_loc2_ < this.cellArr.length)
            {
               ShopWindowCell(this.cellArr[_loc2_]).removeData();
               _loc2_++;
            }
         }
      }
      
      private function onItemClick(param1:MSpriteEvent) : void
      {
         if(!this.isMouseInsideShopViewport())
         {
            this.clearTransientDragState();
            return;
         }
         this.__closeGuideTipPane();
         this.showBuyAndSaleWindow(ShopWindowCell(param1.target).getCellValue(),true);
      }
      
      private function isMouseInsideShopViewport() : Boolean
      {
         var _loc1_:Point = null;
         if(!stage || !this.scrollPaneShop)
         {
            return false;
         }
         _loc1_ = this.scrollPaneShop.globalToLocal(new Point(stage.mouseX,stage.mouseY));
         return _loc1_.x >= 0 && _loc1_.y >= 0 && _loc1_.x < this.scrollPaneShop.width && _loc1_.y < this.scrollPaneShop.height;
      }
      
      private function onClickBuyBtn(param1:MouseEvent) : void
      {
         this._isBuy = true;
         this.hideSaleCursor();
         if(!stage)
         {
            return;
         }
         if(this.buyBtn.selected)
         {
            this.hideBuyCursor();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("ShopBuyCursorF");
            this.buyBtn.selected = true;
         }
      }
      
      private function getTabBtnWidth(param1:String) : Number
      {
         var _loc2_:int = param1.length;
         return this._tabBtnWidthArr[_loc2_];
      }
      
      override protected function onDatReady() : void
      {
         if(this.data)
         {
            this.setData(this.data);
         }
      }
      
      private function onItemUp(param1:*) : void
      {
         if(!this.isMouseInsideShopViewport())
         {
            this.clearTransientDragState();
            return;
         }
         if(this.dragModel.dragData != null)
         {
            this.dragModel.removeDragDataProxy(false);
            if(this.dragModel.dragSource == DragManager.ITEM_WINDOW)
            {
               this._isBuy = false;
               this.showBuyAndSaleWindow(this.dragModel.dragData);
               this.dragModel.removeDragData();
            }
            else
            {
               this.dragModel.removeDragData();
            }
         }
      }
      
      public function setData(param1:Object) : void
      {
         this.data = param1;
         this.createTabBtn();
      }
      
      private function onClickTabBtn(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.target as MButton3;
         this.clearTransientDragState();
         if(this.curBtn)
         {
            this.curBtn.enabled = true;
         }
         this.curBtn = _loc2_;
         this.curBtn.enabled = false;
         var _loc3_:int = 0;
         while(_loc3_ < this.tabBtnArr.length)
         {
            if(_loc2_.text == MButton3(this.tabBtnArr[_loc3_]).text)
            {
               this.setCellItem(_loc3_);
            }
            _loc3_++;
         }
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      public function hideSaleCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("ShopSaleCursorF");
         this.saleBtn.selected = false;
         UIConfig.isSaleItem = false;
         UIConfig.saleValidateFun = null;
      }
      
      private function setupMouseEvents() : void
      {
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuyBtn);
         this.saleBtn.addEventListener(MouseEvent.CLICK,this.onClickSaleBtn);
         this.quickSaleBtn.addEventListener(MouseEvent.CLICK,this.onQuickSaleBtn);
         this.buyBtn.addEventListener(MouseEvent.MOUSE_UP,this.onControlMouseUp);
         this.saleBtn.addEventListener(MouseEvent.MOUSE_UP,this.onControlMouseUp);
         this.quickSaleBtn.addEventListener(MouseEvent.MOUSE_UP,this.onControlMouseUp);
         this.mendBtn.addEventListener(MouseEvent.MOUSE_UP,this.onControlMouseUp);
         addEventListener(MouseEvent.MOUSE_UP,this.onUp);
         this.cellBackground.addEventListener(MouseEvent.MOUSE_UP,this.onItemUp);
      }
      
      private function onControlMouseUp(param1:MouseEvent) : void
      {
         param1.stopPropagation();
         this.clearTransientDragState();
      }
      
      private function clearTransientDragState() : void
      {
         if(this.dragModel.dragData != null)
         {
            this.dragModel.removeDragDataProxy(false);
            this.dragModel.removeDragData();
         }
      }
      
      private function removeiCellContainerChild() : void
      {
         while(this.cellContainer.numChildren != 0)
         {
            this.cellContainer.removeChildAt(0);
         }
      }
      
      private function onQuickSaleBtn(param1:MouseEvent) : void
      {
         API.ui.content.showQuickSaleWindow();
      }
      
      private function onUp(param1:MouseEvent) : void
      {
         if(this.dragModel.dragData != null)
         {
            this.dragModel.removeDragDataProxy();
         }
      }
      
      public function get itemWindow() : *
      {
         return API.ui.content.itemFrame;
      }
      
      private function setItemCellData(param1:int = 0) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         this.removeEventListener(Event.ENTER_FRAME,this.enterFrame);
         this.clearTransientDragState();
         this.initCellCount(this.data.groups[param1].items.length);
         if(!isDatReady())
         {
            return;
         }
         this.tabBtnIndex = param1;
         for each(_loc3_ in this.data.groups)
         {
            _loc4_ = 0;
            if(param1 == _loc2_)
            {
               this.itemObj = _loc3_;
               _loc4_ = 0;
               while(_loc4_ < this.cellArr.length)
               {
                  ShopWindowCell(this.cellArr[_loc4_]).removeData();
                  if(_loc4_ < this.itemObj.items.length)
                  {
                     this.cellArr[_loc4_].setCellValue(this.itemObj.items[_loc4_]);
                  }
                  _loc4_++;
               }
               this.scrollPaneShop.verticalScrollPosition = 0;
               this.scrollPaneShop.update();
               this.updateVisibleCellInteraction();
               return;
            }
            _loc2_++;
         }
      }
      
      public function hideBuyCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("ShopBuyCursorF");
         this.buyBtn.selected = false;
      }
      
      private function onClickSaleBtn(param1:MouseEvent) : void
      {
         this._isBuy = false;
         this.hideBuyCursor();
         if(!stage)
         {
            return;
         }
         if(this.saleBtn.selected)
         {
            this.hideSaleCursor();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("ShopSaleCursorF");
            this.saleBtn.selected = true;
            UIConfig.isSaleItem = true;
            UIConfig.saleValidateFun = this.showBuyAndSaleWindow;
         }
      }
      
      private function enterFrame(param1:Event) : void
      {
         var _loc3_:int = 0;
         var _loc2_:int = this.frame_count * (this._count - 1);
         if(this.frame_count * this._count > this.itemObj.items.length)
         {
            _loc3_ = int(this.itemObj.items.length);
         }
         else
         {
            _loc3_ = this.frame_count * this._count;
         }
         var _loc4_:int = _loc2_;
         while(_loc4_ < _loc3_)
         {
            this.cellArr[_loc4_].setCellValue(this.itemObj.items[_loc4_]);
            _loc4_++;
         }
         if(_loc3_ == this.itemObj.items.length)
         {
            this.removeEventListener(Event.ENTER_FRAME,this.enterFrame);
         }
         ++this._count;
      }
      
      public function showGuide(param1:int) : void
      {
         this.__closeGuideTipPane();
         this.guideTipPane = new GuideTipPane();
         this.guideTipPane.setDefaultTipData(param1,GuideTipPane.ARROW_DIRECTION_DOWN);
         this.guideTipPane.x = 70;
         this.guideTipPane.y = -this.guideTipPane.height + 40;
         this.guideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__closeGuideTipPane);
         addChild(this.guideTipPane);
      }
   }
}

