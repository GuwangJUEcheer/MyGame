package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.StorageWindowEvent;
   import com.mxw.uifl.quest.QuestDataManager;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class EnlargeWindow extends MWindow
   {
      
      private static const DESC_STR1:String = CN.ENLARGE_WINDOW_DESC_STR1;
      
      private static const DESC_STR2:String = CN.ENLARGE_WINDOW_DESC_STR2;
      
      public var cancelBtn:MButton3;
      
      public var packCountTf:MLabel;
      
      private var _data:*;
      
      private var _isItemWindow:int;
      
      private var sayBox:Box;
      
      private var _count:int;
      
      public var itemNameTf:MLabel;
      
      private var _row:int;
      
      public var okBtn:MButton3;
      
      public var getPathTf:MLabel;
      
      public var itemContainer:ItemWindowCell;
      
      private var cellBackground:Sprite;
      
      public var wantCountTf:MLabel;
      
      private var _itemId:int = -1;
      
      public var buyBtn:MButton3;
      
      public var sayTf:TextField;
      
      public function EnlargeWindow()
      {
         super();
         dats = [];
         this.init();
      }
      
      private function onClickCancel(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function updateItemCount() : void
      {
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this._itemId));
         if(_loc1_ > 0)
         {
            if(this.itemContainer)
            {
               this.itemContainer.setDataCount(_loc1_);
            }
         }
         if(this.itemContainer)
         {
            if(_loc1_ >= this._count)
            {
               this.okBtn.enabled = true;
            }
            else
            {
               this.okBtn.enabled = false;
            }
            this.itemContainer.setFilters(this.okBtn.enabled);
         }
      }
      
      private function setTextFieldText() : void
      {
         switch(this._isItemWindow)
         {
            case 0:
               title = CN.ENLARGE_WINDOW_TITLE;
               this.getPathTf.visible = true;
               this.sayBox.y = this.getPathTf.y + 20;
               this.sayTf.text = EnlargeWindow.DESC_STR1;
               this.wantCountTf.htmlText = CN.replaceString(CN.ENLARGE_WANT_COUNT,this._count);
               this.packCountTf.htmlText = CN.replaceString(CN.ENLARGE_PACK_COUNT_1,this._row);
               break;
            case 1:
               title = CN.ENLARGE_WINDOW_TITLE;
               this.getPathTf.visible = true;
               this.sayBox.y = this.getPathTf.y + 20;
               this.sayTf.text = EnlargeWindow.DESC_STR1;
               this.wantCountTf.htmlText = CN.replaceString(CN.ENLARGE_WANT_COUNT,this._count);
               this.packCountTf.htmlText = CN.replaceString(CN.ENLARGE_PACK_COUNT_2,this._row);
               break;
            case 2:
               title = CN.ENLARGE_WINDOW_TITLE;
               this.getPathTf.visible = true;
               this.sayBox.y = this.getPathTf.y + 20;
               this.sayTf.text = EnlargeWindow.DESC_STR1;
               this.wantCountTf.htmlText = CN.replaceString(CN.ENLARGE_WANT_COUNT_2,this._count);
               this.packCountTf.htmlText = CN.ENLARGE_PACK_COUNT_PET;
               break;
            case 3:
               title = CN.ENLARGE_WINDOW_TITLE_2;
               this.getPathTf.visible = false;
               this.sayBox.y = this.wantCountTf.y + this.wantCountTf.height;
               this.sayTf.text = EnlargeWindow.DESC_STR2.replace("name",StringTool.getItemString(this._itemId));
               this.wantCountTf.htmlText = CN.replaceString(CN.ENLARGE_ALTER_COUNT,this._count);
               this.packCountTf.htmlText = CN.ENLARGE_ALTER_QUEST;
               this.sayBox.height = 105;
         }
         this.sayTf.height = this.sayTf.textHeight + 6;
         this.sayBox.invalidateLayout();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int, param6:uint = 16748800) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      override protected function onDatReady() : void
      {
         if(this._count > 0)
         {
            this.setData(this._count,this._isItemWindow,this._row,this._itemId,this._data);
         }
      }
      
      private function onClickBuy(param1:MouseEvent) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this._itemId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function init() : void
      {
         isDrag = false;
         background = new MWindowSmall_background();
         background.width = 242;
         background.height = 215;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = CN.ENLARGE_WINDOW_TITLE;
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 30;
         this.cellBackground.width = background.width - 12;
         this.cellBackground.height = 153;
         addChild(this.cellBackground);
         this.wantCountTf = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.wantCountTf,8,38,this.cellBackground.width - 6,18);
         this.itemNameTf = BaseUtil.getLabel("",16777215,true);
         this.itemNameTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.itemNameTf,11,62,83,18);
         this.itemNameTf.text = CN.ENLARGE_MIJUAN;
         this.getPathTf = BaseUtil.getLabel("",16777215,true);
         this.getPathTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.getPathTf,95,62,124,18);
         this.getPathTf.text = CN.ENLARGE_GET_PASS;
         this.getPathTf.y = this.itemNameTf.y;
         this.sayBox = new Box();
         this.sayBox.x = 95;
         this.sayBox.y = 86;
         this.sayBox.setSize(142,64);
         addChild(this.sayBox);
         this.sayTf = new TextField();
         this.sayTf.multiline = true;
         this.sayTf.wordWrap = true;
         this.sayTf.textColor = UIConfig.UI_WHITE;
         var _loc1_:TextFormat = this.sayTf.defaultTextFormat;
         _loc1_.leading = 2;
         this.sayTf.defaultTextFormat = _loc1_;
         this.sayTf.setTextFormat(_loc1_);
         this.sayTf.width = 124;
         this.sayTf.height = 60;
         this.sayTf.filters = BaseUtil.getGlowFilter();
         this.sayTf.mouseEnabled = this.sayTf.selectable = false;
         this.sayBox.addContentChild(this.sayTf);
         this.packCountTf = BaseUtil.getLabel("",16777215,true);
         this.setTextFieldXYWH(this.packCountTf,8,162,this.cellBackground.width - 6,18);
         this.okBtn = new MButtonF();
         this.okBtn.x = 33;
         this.okBtn.y = 186;
         this.okBtn.isScale9Grid = false;
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.text = CN.COMMON_OK;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.x = 157;
         this.cancelBtn.y = this.okBtn.y;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         addChild(this.cancelBtn);
         this.itemContainer = new ItemWindowCell();
         this.itemContainer.x = 33;
         this.itemContainer.y = 80;
         addChild(this.itemContainer);
         this.buyBtn = new MButtonF();
         this.buyBtn.width = UIConfig.btn_width_two;
         this.buyBtn.isScale9Grid = false;
         this.buyBtn.x = this.itemContainer.x + 2;
         this.buyBtn.y = this.itemContainer.y + this.itemContainer.height + 2;
         this.buyBtn.text = CN.SHOP_BUY;
         addChild(this.buyBtn);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickKo);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancel);
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuy);
         titleTextField.y = 2;
         closeBtn.y = 3;
         this.setChildIndex(background,0);
         this.setChildIndex(this.cellBackground,1);
      }
      
      public function setData(param1:int, param2:int, param3:int = 0, param4:int = -1, param5:* = null) : void
      {
         if(param4 == -1)
         {
            param4 = StringTool.get_FuZhuWuPin_id_KZF();
         }
         this._itemId = param4;
         this._data = param5;
         this._isItemWindow = param2;
         this._count = param1;
         this._row = param3;
         if(!this.isDatReady())
         {
            return;
         }
         this.itemNameTf.text = StringTool.getItemString(param4);
         var _loc6_:ItemData = ItemFactory.createSingleItem(param4);
         this.itemContainer.setCellValue(_loc6_);
         this.updateItemCount();
         this.setTextFieldText();
      }
      
      private function onClickKo(param1:MouseEvent) : void
      {
         var _loc2_:ItemEvent = null;
         var _loc3_:StorageWindowEvent = null;
         switch(this._isItemWindow)
         {
            case 0:
               _loc2_ = new ItemEvent(ItemEvent.ITEM_ACTIVE);
               EventManager.dispatchEvent(_loc2_);
               break;
            case 1:
               _loc3_ = new StorageWindowEvent(StorageWindowEvent.ITEM_ACTIVE);
               EventManager.dispatchEvent(_loc3_);
               break;
            case 2:
               API.client.requestExtendPetLimit(0);
               break;
            case 3:
               if(this._data.isTiSheng)
               {
                  QuestDataManager.getInstance().tiShengQuestEncourage(this._data.quest);
               }
               else
               {
                  QuestDataManager.getInstance().jiangDiQuestDifficuty(this._data.quest);
               }
         }
         this.onCloseBtnClick(null);
      }
   }
}

