package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.StorageWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class DestroyWindow extends UIWindow
   {
      
      public var type:int;
      
      public var cancelBtn:MButton3;
      
      public var okBtn:MButton3;
      
      public var destroyOkTf:MLabel;
      
      public var destroyItemNameTf:MLabel;
      
      public var destroyItem:ItemWindowCell;
      
      private var cellBackground:Sprite;
      
      private var data:*;
      
      private var backFut:Function;
      
      public function DestroyWindow()
      {
         super(180,204);
         this.init();
      }
      
      private function onClickOk(param1:MouseEvent) : void
      {
         var _loc2_:ItemEvent = null;
         var _loc3_:StorageWindowEvent = null;
         if(this.type == 1)
         {
            API.client.requestWarBag_removeItem(this.data.position);
            this.onCloseBtnClick(null);
            return;
         }
         if(UIConfig.isDestoryItem)
         {
            _loc2_ = new ItemEvent(ItemEvent.ITEM_DROP);
            _loc2_.category = 0;
            _loc2_.src = this.data.position;
            _loc2_.dropCount = this.data.count;
            EventManager.dispatchEvent(_loc2_);
         }
         else
         {
            _loc3_ = new StorageWindowEvent(StorageWindowEvent.ITEM_DROP);
            _loc3_.src = this.data.position;
            EventManager.dispatchEvent(_loc3_);
         }
         this.onCloseBtnClick(null);
      }
      
      public function setBackFut(param1:Function) : void
      {
         this.backFut = param1;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      public function setData(param1:Object) : void
      {
         this.data = param1;
         this.destroyItemNameTf.htmlText = "<font color=\"#ffffff\">" + param1.name + "</font>";
         this.destroyItem.setCellValue(param1);
      }
      
      private function onClickCancel(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function init() : void
      {
         isDrag = false;
         title = CN.DESTROY_WINDOW_TITLE;
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 39;
         this.cellBackground.width = 168;
         this.cellBackground.height = 137;
         addChild(this.cellBackground);
         this.destroyOkTf = BaseUtil.getLabel(CN.DESTROY_OK,16777215,true);
         this.destroyOkTf.x = this.cellBackground.x;
         this.destroyOkTf.y = 42;
         this.destroyOkTf.adjustContent = false;
         this.destroyOkTf.width = this.cellBackground.width;
         this.destroyOkTf.align = TextFieldAutoSize.CENTER;
         addChild(this.destroyOkTf);
         this.destroyItemNameTf = BaseUtil.getLabel("",16777215,true);
         this.destroyItemNameTf.x = 0;
         this.destroyItemNameTf.y = 71;
         this.destroyItemNameTf.adjustContent = false;
         this.destroyItemNameTf.width = background.width;
         this.destroyItemNameTf.align = TextFieldAutoSize.CENTER;
         this.destroyItemNameTf.height = 20;
         addChild(this.destroyItemNameTf);
         this.destroyItem = new ItemWindowCell();
         this.destroyItem.x = background.width - this.destroyItem.width >> 1;
         this.destroyItem.y = 92;
         addChild(this.destroyItem);
         this.okBtn = new MButtonF();
         this.okBtn.x = 25;
         this.okBtn.y = 179;
         this.okBtn.text = CN.COMMON_OK;
         this.okBtn.isScale9Grid = false;
         this.okBtn.width = UIConfig.btn_width_two;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.x = this.cellBackground.x + this.cellBackground.width - this.cancelBtn.width - 19;
         this.cancelBtn.y = 179;
         addChild(this.cancelBtn);
         this.okBtn.text = CN.COMMON_OK;
         this.okBtn.isScale9Grid = true;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.isScale9Grid = true;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOk);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancel);
      }
   }
}

