package com.mxw.uifl.controls
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ItemEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   
   public class SplitWindow extends UIWindow
   {
      
      public var cancelBtn:MButton3;
      
      public var splitSayTf:TextField;
      
      private var splitCountTfBg:Sprite;
      
      public var minusBtn:MButton3;
      
      private var itemData:ItemData;
      
      public var okBtn:MButton3;
      
      public var splitCountTf:TextField;
      
      private var cellBackground:Sprite;
      
      public var addBtn:MButton3;
      
      public function SplitWindow()
      {
         super(180,204);
         this.init();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      private function onClickCancel(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function onClickAddBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = int(this.splitCountTf.text);
         if(_loc2_ < this.itemData.count - 1)
         {
            _loc2_++;
            this.splitCountTf.text = "" + _loc2_;
         }
      }
      
      private function init() : void
      {
         var _loc1_:Box = null;
         title = CN.SPLIT_WINDOW_TITLE;
         isDrag = false;
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 39;
         this.cellBackground.width = 168;
         this.cellBackground.height = 137;
         addChild(this.cellBackground);
         this.splitCountTfBg = new MGrid_background();
         this.splitCountTfBg.width = 86;
         this.splitCountTfBg.height = 20;
         this.splitCountTfBg.x = 44;
         this.splitCountTfBg.y = 109;
         addChild(this.splitCountTfBg);
         _loc1_ = new Box();
         _loc1_.x = 12;
         _loc1_.y = 44;
         _loc1_.setSize(160,40);
         addChild(_loc1_);
         this.splitSayTf = new TextField();
         this.splitSayTf.width = 160;
         this.splitSayTf.wordWrap = true;
         this.splitSayTf.multiline = true;
         this.splitSayTf.htmlText = CN.SPLIT_INPUT_QUANTITY;
         this.splitSayTf.height = this.splitSayTf.textHeight + 6;
         this.splitSayTf.filters = BaseUtil.getGlowFilter();
         this.splitSayTf.mouseEnabled = this.splitSayTf.selectable = false;
         this.splitSayTf.autoSize = TextFieldAutoSize.LEFT;
         _loc1_.addContentChild(this.splitSayTf);
         this.splitCountTf = new TextField();
         this.splitCountTf.textColor = 16777215;
         this.splitCountTf.x = 47;
         this.splitCountTf.y = 111;
         this.splitCountTf.width = this.splitCountTfBg.width;
         this.splitCountTf.autoSize = TextFieldAutoSize.CENTER;
         this.splitCountTf.type = TextFieldType.INPUT;
         this.splitCountTf.restrict = "0123456789";
         this.splitCountTf.maxChars = 4;
         addChild(this.splitCountTf);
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
         this.addBtn = new MPlusBtnF();
         this.addBtn.x = 135;
         this.addBtn.y = 110;
         addChild(this.addBtn);
         this.minusBtn = new MMinusBtnF();
         this.minusBtn.x = 17;
         this.minusBtn.y = 110;
         addChild(this.minusBtn);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOk);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancel);
         this.addBtn.addEventListener(MouseEvent.CLICK,this.onClickAddBtn);
         this.minusBtn.addEventListener(MouseEvent.CLICK,this.onClickMinusBtn);
      }
      
      private function onClickMinusBtn(param1:MouseEvent) : void
      {
         var _loc2_:* = int(this.splitCountTf.text);
         if(_loc2_ > 1)
         {
            _loc2_--;
            this.splitCountTf.text = "" + _loc2_;
         }
      }
      
      public function setTitle(param1:String) : void
      {
         title = param1;
      }
      
      private function onClickOk(param1:MouseEvent) : void
      {
         var _loc2_:ItemEvent = null;
         if(int(this.splitCountTf.text) > 0)
         {
            _loc2_ = new ItemEvent(ItemEvent.ITEM_SPLIT);
            _loc2_.splitCount = int(this.splitCountTf.text);
            _loc2_.position = this.itemData.position;
            EventManager.dispatchEvent(_loc2_);
         }
         this.onCloseBtnClick(null);
      }
      
      public function setData(param1:Object) : void
      {
         this.itemData = param1 as ItemData;
         this.splitCountTf.text = "" + (this.itemData.count - 1);
      }
   }
}

