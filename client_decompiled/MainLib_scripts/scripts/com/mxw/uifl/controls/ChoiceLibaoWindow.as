package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class ChoiceLibaoWindow extends MWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var _itemDat:ItemData;
      
      private var cellCountTotal:int;
      
      private var selectedFrame:Sprite;
      
      private var rowCount:int = 5;
      
      private var selectedCell:*;
      
      private var cellArr:Array;
      
      private var vgap:int = 2;
      
      private var okBtn:MButton3;
      
      private var tipText:TextField;
      
      private var hgap:int = 2;
      
      private var itemsCount:int;
      
      private var data:Object;
      
      private var line:Sprite;
      
      private var cellContainer:Sprite;
      
      public function ChoiceLibaoWindow()
      {
         super();
         this.cellArr = [];
         this.createUI();
      }
      
      private function setSelectedGrid() : void
      {
         if(!this.selectedFrame)
         {
            this.selectedFrame = new SkillCellSelectedGridF();
            this.selectedFrame.mouseChildren = this.selectedFrame.mouseEnabled = false;
            this.cellContainer.addChild(this.selectedFrame);
         }
         this.selectedFrame.x = this.selectedCell.x - 3;
         this.selectedFrame.y = this.selectedCell.y - 3;
      }
      
      private function getStrengthInfo(param1:int) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_[_loc3_] = true;
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function __onCancelBtnClick(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function removeData() : void
      {
         var _loc1_:PrizeItemCell = null;
         var _loc2_:DisplayObject = null;
         for each(_loc1_ in this.cellArr)
         {
            _loc1_.removeData();
         }
         while(this.cellContainer.numChildren != 0)
         {
            _loc2_ = this.cellContainer.getChildAt(0);
            this.cellContainer.removeChild(_loc2_);
            _loc2_ = null;
         }
      }
      
      private function draw() : void
      {
         this.background2.height = this.cellContainer.height + 42;
         background.height = this.background2.height + 30 + 38;
         this.okBtn.y = this.cancelBtn.y = this.background2.height + this.background2.y + 6;
      }
      
      private function onItemClick(param1:MSpriteEvent) : void
      {
         if(this.selectedCell)
         {
            this.selectedCell = param1.currentTarget as PrizeItemCell;
            this.setSelectedGrid();
         }
      }
      
      private function createUI() : void
      {
         var _loc1_:int = 0;
         background = new MWindowSmall_background();
         background.width = 240;
         background.height = 203;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         _loc1_ = 30;
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 30 - 42;
         this.background2.x = 6;
         this.background2.y = _loc1_;
         addChild(this.background2);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.align = TextFormatAlign.CENTER;
         this.tipText = new TextField();
         this.tipText.setTextFormat(_loc2_);
         this.tipText.defaultTextFormat = _loc2_;
         this.tipText.width = this.background2.width;
         this.tipText.height = 18;
         this.tipText.selectable = false;
         this.tipText.textColor = 16711680;
         this.tipText.filters = BaseUtil.getGlowFilter();
         this.tipText.x = this.background2.x;
         this.tipText.y = this.background2.y + 3;
         this.tipText.text = CN.CHOICE_LIBAO_ICON;
         addChild(this.tipText);
         _loc1_ += 3 + this.tipText.height;
         this.line = new LineHPicF();
         this.line.width = this.background2.width - 10;
         this.line.x = this.background2.x + 5;
         this.line.y = _loc1_ + 5;
         addChild(this.line);
         this.cellContainer = new Sprite();
         this.cellContainer.x = 12;
         this.cellContainer.y = 60;
         addChild(this.cellContainer);
         _loc1_ += 5 + this.line.height;
         _loc1_ += 5 + 44 * 2 - 4;
         this.background2.height = _loc1_ - 30 + 5;
         _loc1_ += 5;
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = true;
         this.okBtn.text = CN.COMMON_OK;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.__onOkBtnClick,false,0,true);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = true;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.__onCancelBtnClick,false,0,true);
         this.okBtn.x = 30;
         this.cancelBtn.x = background.width - this.cancelBtn.width - 30;
         addChild(this.okBtn);
         addChild(this.cancelBtn);
         title = CN.CHOICE_LIBAO_TITLE;
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
      }
      
      override public function initWindow() : void
      {
         this._itemDat = API.ui.content.itemFrame.curCellData;
         this.data = StringTool.getStrengthLibaoConfig(this._itemDat.id);
         this.getCellCountTotal();
         this.createItemCell();
         this.setData();
      }
      
      public function setData() : void
      {
         var _loc1_:int = 0;
         var _loc3_:Object = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         var _loc2_:Array = [];
         var _loc4_:Object = this.data.spec.params.items;
         var _loc5_:int = int(API.dataCenter.stats.job);
         for(_loc6_ in _loc4_)
         {
            if(_loc6_ == "0" || _loc6_ == "" + _loc5_)
            {
               for each(_loc7_ in _loc4_[_loc6_])
               {
                  _loc3_ = ItemFactory.createSingleItem(_loc7_.id);
                  if(_loc7_.hasOwnProperty("aptitude") && ItemType.isItemAKunChong(String(_loc7_.id)))
                  {
                     _loc3_.aptitude = _loc7_.aptitude;
                  }
                  if(_loc7_.hasOwnProperty("star") && ItemType.isItemAKunChong(String(_loc7_.id)))
                  {
                     _loc3_.strengthLevel = _loc7_.star;
                  }
                  _loc3_.count = _loc7_.count;
                  if(_loc3_ is EqpData)
                  {
                  }
                  _loc2_.push(_loc3_);
               }
            }
         }
         if(_loc2_.length > 0)
         {
            _loc8_ = _loc2_.length > this.cellCountTotal ? this.cellCountTotal : int(_loc2_.length);
            _loc1_ = 0;
            while(_loc1_ < _loc8_)
            {
               PrizeItemCell(this.cellArr[_loc1_]).setCellValue(_loc2_[_loc1_]);
               PrizeItemCell(this.cellArr[_loc1_]).setPic();
               PrizeItemCell(this.cellArr[_loc1_]).addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick,false,0,true);
               _loc1_++;
            }
            this.selectedCell = this.cellArr[0];
            this.setSelectedGrid();
         }
      }
      
      private function getSelectItemIndex(param1:Object) : Object
      {
         var _loc2_:Object = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc3_:Object = this.data.spec.params.items;
         var _loc4_:int = int(API.dataCenter.stats.job);
         var _loc5_:int = 0;
         for(_loc6_ in _loc3_)
         {
            if(_loc6_ == "0" || _loc6_ == "" + _loc4_)
            {
               for each(_loc7_ in _loc3_[_loc6_])
               {
                  if(_loc7_.id == param1.id)
                  {
                     return {
                        "job":_loc6_,
                        "index":_loc5_
                     };
                  }
                  _loc5_++;
               }
            }
         }
         return null;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.removeData();
         super.onCloseBtnClick(param1);
      }
      
      private function __onOkBtnClick(param1:MouseEvent) : void
      {
         if(1 + API.dataCenter.commonItems.length <= API.dataCenter.commonSlots)
         {
            API.client.requestUseItem(this._itemDat.position,this._itemDat.id,this.getSelectItemIndex(this.selectedCell.getCellValue()));
            this.onCloseBtnClick(null);
         }
         else
         {
            API.ui.addNotice(CN.ITEM_GRID_NOT_SPACE);
         }
      }
      
      private function createItemCell() : void
      {
         var _loc1_:PrizeItemCell = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.cellCountTotal)
         {
            _loc1_ = new PrizeItemCell();
            if(_loc2_ % this.rowCount != 0)
            {
               _loc1_.x = _loc1_.width * (_loc2_ % this.rowCount) + this.hgap * (_loc2_ % this.rowCount) + 4;
            }
            else
            {
               _loc1_.x = _loc1_.width * (_loc2_ % this.rowCount) + 4;
            }
            if(int(_loc2_ / this.rowCount) != 0)
            {
               _loc1_.y = _loc1_.height * (int(_loc2_ / this.rowCount)) + this.vgap * (int(_loc2_ / this.rowCount)) + 4;
            }
            else
            {
               _loc1_.y = _loc1_.height * (int(_loc2_ / this.rowCount)) + 4;
            }
            this.cellContainer.addChild(_loc1_);
            this.cellArr.push(_loc1_);
            _loc2_++;
         }
         this.draw();
      }
      
      private function getCellCountTotal() : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc1_:Object = this.data.spec.params.items;
         for each(_loc3_ in _loc1_)
         {
            _loc2_ = 0;
            for each(_loc4_ in _loc3_)
            {
               _loc2_++;
            }
            this.itemsCount += _loc2_;
         }
         this.cellCountTotal = Math.ceil(this.itemsCount / this.rowCount) * this.rowCount;
      }
   }
}

