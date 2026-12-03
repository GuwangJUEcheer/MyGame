package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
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
   import com.mxw.uifl.events.CopyWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class FubenLingWindow extends MWindow
   {
      
      public static var fubenLingWindow:FubenLingWindow;
      
      private var cancelBtn:MButton3;
      
      private var _hard:int;
      
      public var typeWindow:Boolean;
      
      private var _level:int;
      
      private var _count:int;
      
      private var bayBtn:MButton3;
      
      private var itemId:int;
      
      private var centerTf:TextField;
      
      private var upTf:TextField;
      
      public var itemContainer:ItemWindowCell;
      
      private var copyId:int;
      
      private var downTf:MLabel;
      
      private var gomeinBtn:MButton3;
      
      private var _obj:Object;
      
      public function FubenLingWindow()
      {
         super();
         this.init();
      }
      
      public static function getInstance() : FubenLingWindow
      {
         if(!fubenLingWindow)
         {
            fubenLingWindow = new FubenLingWindow();
         }
         return fubenLingWindow;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      public function setData2(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.typeWindow = false;
         this._count = param1;
         this._level = param3;
         this._hard = param4;
         this.itemId = param2;
         var _loc5_:ItemData = ItemFactory.createSingleItem(this.itemId);
         this.itemContainer.setCellValue(_loc5_);
         this.updateItemCount();
         this.upTf.htmlText = CN.replaceString(CN.FUBENLING_COUNT2,param1,Math.pow(2,param1 - 1));
      }
      
      private function onClickGomeinBtn(param1:MouseEvent) : void
      {
         var _loc2_:CopyWindowEvent = null;
         if(this.typeWindow)
         {
            _loc2_ = new CopyWindowEvent(CopyWindowEvent.COMEIN_COPY);
            _loc2_.copyId = this.copyId;
         }
         else
         {
            _loc2_ = new CopyWindowEvent(CopyWindowEvent.COMEIN_COPY_BAILIAN);
            _loc2_.level = this._level;
            _loc2_.hard = this._hard;
         }
         EventManager.dispatchEvent(_loc2_);
         this.onCloseBtnClick(null);
      }
      
      private function init() : void
      {
         background = new MWindowSmall_background();
         background.width = 290;
         background.height = 223;
         addChild(background);
         titleTextField = new TextField();
         closeBtn = new MWindowCloseBtnF();
         addChild(titleTextField);
         addChild(closeBtn);
         title = CN.FUBENLING_WINDOW_TITLE;
         titleTextField.y = 2;
         closeBtn.y = 3;
         var _loc1_:Sprite = new MYellow_background();
         _loc1_.x = 6;
         _loc1_.y = 30;
         _loc1_.width = background.width - 12;
         _loc1_.height = 158;
         addChild(_loc1_);
         this.upTf = new TextField();
         this.upTf.wordWrap = true;
         this.upTf.multiline = true;
         this.upTf.htmlText = CN.FUBENLING_COUNT;
         this.setTextFieldXYWH(this.upTf,_loc1_.x + 10,_loc1_.y + 6,_loc1_.width - 20,35);
         var _loc2_:Box = new Box();
         _loc2_.x = _loc1_.x + 88;
         _loc2_.y = _loc1_.y + 52;
         _loc2_.setSize(192,75);
         addChild(_loc2_);
         this.centerTf = new TextField();
         this.centerTf.wordWrap = true;
         this.centerTf.multiline = true;
         this.centerTf.textColor = UIConfig.UI_GREEN;
         this.centerTf.width = 192;
         this.centerTf.htmlText = CN.FUBENLING_CENTER;
         this.centerTf.height = this.centerTf.textHeight + 6;
         this.centerTf.mouseEnabled = this.centerTf.selectable = false;
         _loc2_.addContentChild(this.centerTf);
         this.downTf = BaseUtil.getLabel(CN.FUBENLING_COME_INTO_COPY,UIConfig.UI_YELLOW,true);
         this.setLabelXYWH(this.downTf,this.upTf.x,_loc1_.y + _loc1_.height - 24,_loc1_.width - 3,18);
         var _loc3_:MLabel = BaseUtil.getLabel(CN.FUBENLING_WINDOW_TITLE,UIConfig.UI_ORANGE);
         this.setLabelXYWH(_loc3_,_loc1_.x + 19,_loc1_.y + 45,56,18);
         this.itemContainer = new ItemWindowCell();
         this.itemContainer.x = _loc1_.x + 25;
         this.itemContainer.y = _loc1_.y + 64;
         addChild(this.itemContainer);
         this.bayBtn = new MButtonF();
         this.bayBtn.x = this.itemContainer.x + 2;
         this.bayBtn.y = this.itemContainer.y + this.itemContainer.height + 2;
         this.bayBtn.width = UIConfig.btn_width_two;
         this.bayBtn.text = CN.SHOP_BUY;
         this.bayBtn.isScale9Grid = false;
         this.bayBtn.addEventListener(MouseEvent.CLICK,this.onClickBayBtn);
         addChild(this.bayBtn);
         this.gomeinBtn = new MButtonF();
         this.gomeinBtn.x = 43;
         this.gomeinBtn.y = _loc1_.y + _loc1_.height + 3;
         this.gomeinBtn.width = 55;
         this.gomeinBtn.text = LangUtil.get("FUBENLING_WINDOW_JINRU");
         this.gomeinBtn.enabled = false;
         this.gomeinBtn.addEventListener(MouseEvent.CLICK,this.onClickGomeinBtn);
         addChild(this.gomeinBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.x = 192;
         this.cancelBtn.y = this.gomeinBtn.y;
         this.cancelBtn.width = 55;
         this.cancelBtn.text = LangUtil.get("FUBENLING_WINDOW_CANCEL");
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn);
         addChild(this.cancelBtn);
      }
      
      private function setLabelXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function setTextFieldXYWH(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:uint = 2003199) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         param1.mouseEnabled = false;
         addChild(param1);
      }
      
      private function onClickBayBtn(param1:MouseEvent) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this.itemId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function setData(param1:int, param2:int, param3:Object = null) : void
      {
         this.typeWindow = true;
         this.copyId = param2;
         this._count = param1;
         var _loc4_:Object = StringTool.getFuBenObj(param2);
         this.itemId = _loc4_.enter.needItemId;
         this.upTf.htmlText = CN.replaceString(CN.FUBENLING_COUNT,param1,_loc4_.name,Math.pow(2,param1 - 1));
         var _loc5_:ItemData = ItemFactory.createSingleItem(this.itemId);
         this.itemContainer.setCellValue(_loc5_);
         this.updateItemCount();
      }
      
      public function updateItemCount() : void
      {
         var _loc1_:int = 0;
         if(this.itemContainer)
         {
            _loc1_ = int(API.dataCenter.isBagExistItem(this.itemId));
            if(_loc1_ > 0)
            {
               this.itemContainer.setDataCount(_loc1_);
            }
            this.gomeinBtn.enabled = Math.pow(2,this._count - 1) <= _loc1_;
            this.itemContainer.setFilters(this.gomeinBtn.enabled);
         }
      }
   }
}

