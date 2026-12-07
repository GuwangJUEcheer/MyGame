package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import com.mxw.uifl.events.QuestItemHandWindowEvent;
   import fl.containers.ScrollPane;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class QuestItemHandWindow extends MWindow
   {
      
      private static const TYPE_PET:String = "pet";
      
      private static const TYPE_EQUIP:String = "equip";
      
      private var _data:Array;
      
      private var cells:Array;
      
      private var petScrollPane:ScrollPane;
      
      private var selectedFrame:Sprite;
      
      private var selectedCell:*;
      
      private var _type:String;
      
      private var sourceContainer:Sprite;
      
      private var line:Sprite;
      
      private var tipText:MLabel;
      
      private var petCells:Array;
      
      private var viewBtn:MButton3;
      
      public function QuestItemHandWindow()
      {
         super();
         this.cells = [];
         this.createUI();
      }
      
      private function removePetPane() : void
      {
         var _loc1_:QuestItemHandPetCell = null;
         for each(_loc1_ in this.petCells)
         {
            if(Boolean(_loc1_) && this.sourceContainer.contains(_loc1_))
            {
               this.sourceContainer.removeChild(_loc1_);
            }
         }
         if(Boolean(this.petScrollPane) && contains(this.petScrollPane))
         {
            removeChild(this.petScrollPane);
         }
         this.petScrollPane = null;
      }
      
      private function __onCancelBtnClick(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(param1);
      }
      
      private function setSelectedGrid() : void
      {
         if(!this.selectedFrame)
         {
            this.selectedFrame = new SkillCellSelectedGridF();
            this.selectedFrame.mouseChildren = this.selectedFrame.mouseEnabled = false;
            addChild(this.selectedFrame);
         }
         this.selectedFrame.x = this.selectedCell.x - 3;
         this.selectedFrame.y = this.selectedCell.y - 3;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(parent)
         {
            parent.removeChild(this);
         }
         if(parentWindow)
         {
            parentWindow.subWindow = null;
            parentWindow = null;
         }
         subWindow = null;
         var _loc2_:QuestItemHandWindowEvent = new QuestItemHandWindowEvent(QuestItemHandWindowEvent.CANCEL);
         EventManager.dispatchEvent(_loc2_);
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
         var _loc2_:Sprite = new MYellow_background();
         _loc2_.width = background.width - 12;
         _loc2_.height = background.height - 30 - 42;
         _loc2_.x = 6;
         _loc2_.y = _loc1_;
         addChild(_loc2_);
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.align = TextFormatAlign.CENTER;
         this.tipText = BaseUtil.getLabel("",16711680);
         this.tipText.textField.setTextFormat(_loc3_);
         this.tipText.textField.defaultTextFormat = _loc3_;
         this.tipText.width = _loc2_.width;
         this.tipText.height = 18;
         this.tipText.adjustContent = false;
         this.tipText.x = _loc2_.x;
         this.tipText.y = _loc2_.y + 3;
         this.tipText.text = CN.QUEST_ITEM_HAND_TIP;
         addChild(this.tipText);
         _loc1_ += 3 + this.tipText.height;
         this.line = new LineHPicF();
         this.line.width = _loc2_.width - 10;
         this.line.x = _loc2_.x + 5;
         this.line.y = _loc1_ + 5;
         addChild(this.line);
         _loc1_ += 5 + this.line.height;
         _loc1_ += 5 + 44 * 2 - 4;
         _loc2_.height = _loc1_ - 30 + 5;
         _loc1_ += 5;
         var _loc4_:MButton3 = new MButtonF();
         _loc4_.isScale9Grid = false;
         _loc4_.width = 34;
         _loc4_.text = CN.COMMON_OK;
         _loc4_.addEventListener(MouseEvent.CLICK,this.__onOkBtnClick,false,0,true);
         this.viewBtn = new MButtonF();
         this.viewBtn.isScale9Grid = false;
         this.viewBtn.width = 34;
         this.viewBtn.text = CN.MAIL_EXAMINE;
         this.viewBtn.addEventListener(MouseEvent.CLICK,this.__onViewBtnClick,false,0,true);
         this.viewBtn.visible = false;
         var _loc5_:MButton3 = new MButtonF();
         _loc5_.isScale9Grid = false;
         _loc5_.width = 34;
         _loc5_.text = CN.COMMON_CANCEL;
         _loc5_.addEventListener(MouseEvent.CLICK,this.__onCancelBtnClick,false,0,true);
         _loc4_.x = background.width - (_loc4_.width * 3 + 40) >> 1;
         this.viewBtn.x = _loc4_.x + _loc4_.width + 20;
         _loc5_.x = this.viewBtn.x + this.viewBtn.width + 20;
         _loc1_ += 6;
         _loc4_.y = this.viewBtn.y = _loc5_.y = _loc1_;
         _loc1_ += _loc4_.height + 6;
         background.height = _loc1_;
         addChild(_loc4_);
         addChild(this.viewBtn);
         addChild(_loc5_);
         title = CN.QUEST_ITEM_HAND_TITLE;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
      }
      
      private function removeItemCells() : void
      {
         var _loc1_:PrizeItemCell = null;
         for each(_loc1_ in this.cells)
         {
            _loc1_.removeToolTip();
            _loc1_.removeData();
            removeChild(_loc1_);
         }
         if(Boolean(this.selectedFrame) && contains(this.selectedFrame))
         {
            removeChild(this.selectedFrame);
            this.selectedFrame = null;
         }
         this.cells = [];
      }
      
      private function getValueIndex(param1:Number) : int
      {
         var _loc2_:Object = null;
         for each(_loc2_ in this._data)
         {
            if(_loc2_.id == param1)
            {
               return _loc2_.value;
            }
         }
         return -1;
      }
      
      private function __selectCell(param1:MouseEvent) : void
      {
         if(this.selectedCell)
         {
            this.selectedCell = param1.currentTarget as PrizeItemCell;
            this.setSelectedGrid();
         }
      }
      
      private function __onOkBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:int = 0;
         var _loc4_:QuestItemHandWindowEvent = null;
         if(this.selectedCell)
         {
            if(this._type == TYPE_PET)
            {
               _loc2_ = Number(QuestItemHandPetCell(this.selectedCell).data.uniqueId);
            }
            else if(this._type == TYPE_EQUIP)
            {
               _loc2_ = Number(PrizeItemCell(this.selectedCell).getCellValue().position);
            }
            _loc3_ = this.getValueIndex(_loc2_);
            if(_loc3_ != -1)
            {
               _loc4_ = new QuestItemHandWindowEvent(QuestItemHandWindowEvent.HAND);
               _loc4_.value = _loc3_;
               EventManager.dispatchEvent(_loc4_);
            }
         }
         this.onCloseBtnClick(param1);
      }
      
      public function setData(param1:String, param2:Object) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Array = null;
         var _loc6_:CocoPet = null;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         var _loc9_:IItem = null;
         var _loc10_:ItemData = null;
         var _loc11_:int = 0;
         this.removePetPane();
         this.removeItemCells();
         this._type = param1;
         this._data = [];
         _loc3_ = 0;
         while(_loc3_ < 100)
         {
            if(!(Boolean(param2) && Boolean(param2.commit) && Boolean(param2.commit.hasOwnProperty(_loc3_ + ""))))
            {
               break;
            }
            this._data.push(param2.commit[_loc3_]);
            _loc3_++;
         }
         if(param1 == TYPE_PET)
         {
            this.createPetScrollPane(this._data.length);
            title = CN.QUEST_ITEM_HAND_TITLE_PET;
            this.tipText.text = CN.QUEST_ITEM_HAND_PET_TIP;
            this.viewBtn.visible = true;
            this.viewBtn.enabled = false;
            _loc5_ = [];
            for each(_loc4_ in this._data)
            {
               _loc6_ = API.dataCenter.getPetByUniqueId(_loc4_.id);
               _loc5_.push(_loc6_);
            }
            if(_loc5_.length > 0)
            {
               _loc7_ = int(_loc5_.length);
               _loc3_ = 0;
               while(_loc3_ < _loc7_)
               {
                  this.petCells[_loc3_].setData(_loc5_[_loc3_]);
                  this.petCells[_loc3_].addEventListener(MouseEvent.CLICK,this.__selectedPetCell,false,0,true);
                  _loc3_++;
               }
               this.selectedCell = this.petCells[0];
               this.selectedCell.selected = true;
               this.viewBtn.enabled = true;
            }
         }
         else if(param1 == TYPE_EQUIP)
         {
            this.createItemCell();
            title = CN.QUEST_ITEM_HAND_TITLE;
            this.tipText.text = CN.QUEST_ITEM_HAND_TIP;
            this.viewBtn.visible = false;
            _loc8_ = [];
            for each(_loc4_ in this._data)
            {
               _loc9_ = API.dataCenter.getItemBySlot(_loc4_.id,0);
               _loc10_ = ItemFactory.IItem2ItemData(_loc9_);
               _loc8_.push(_loc10_);
            }
            if(_loc8_.length > 0)
            {
               _loc11_ = _loc8_.length > 10 ? 10 : int(_loc8_.length);
               _loc3_ = 0;
               while(_loc3_ < _loc11_)
               {
                  PrizeItemCell(this.cells[_loc3_]).setCellValue(_loc8_[_loc3_]);
                  PrizeItemCell(this.cells[_loc3_]).setPic();
                  PrizeItemCell(this.cells[_loc3_]).addEventListener(MouseEvent.CLICK,this.__selectCell,false,0,true);
                  _loc3_++;
               }
               this.selectedCell = this.cells[0];
               this.setSelectedGrid();
            }
         }
         titleTextField.y = 2;
      }
      
      private function __selectedPetCell(param1:MouseEvent) : void
      {
         if(this.selectedCell)
         {
            this.selectedCell.selected = false;
         }
         this.selectedCell = param1.currentTarget;
         this.selectedCell.selected = true;
         this.viewBtn.enabled = true;
      }
      
      private function __onViewBtnClick(param1:MouseEvent) : void
      {
         if(this.selectedCell)
         {
            API.ui.content.showPetInfoWindow(this.selectedCell.data);
         }
      }
      
      private function createItemCell() : void
      {
         var _loc1_:PrizeItemCell = null;
         var _loc2_:int = background.width - (44 * 5 - 4) >> 1;
         var _loc3_:int = this.line.y + this.line.height + 5;
         var _loc4_:int = 0;
         while(_loc4_ < 10)
         {
            _loc1_ = new PrizeItemCell();
            _loc1_.x = _loc2_ + _loc4_ % 5 * 44;
            _loc1_.y = _loc3_ + Math.floor(_loc4_ / 5) * 44;
            _loc1_.countLabel.text = "";
            addChild(_loc1_);
            this.cells.push(_loc1_);
            _loc4_++;
         }
      }
      
      private function createPetScrollPane(param1:int) : void
      {
         var _loc2_:QuestItemHandPetCell = null;
         var _loc3_:int = 0;
         this.petScrollPane = new ScrollPane();
         this.petScrollPane.width = background.width - 22;
         this.petScrollPane.height = 84;
         this.petScrollPane.x = 11;
         this.petScrollPane.y = this.line.y + this.line.height + 5;
         this.sourceContainer = new Sprite();
         this.petCells = [];
         var _loc4_:int = 0;
         while(_loc4_ < param1)
         {
            _loc2_ = new QuestItemHandPetCell();
            _loc2_.y = _loc3_;
            _loc3_ += _loc2_.height;
            this.sourceContainer.addChild(_loc2_);
            this.petCells.push(_loc2_);
            _loc4_++;
         }
         this.sourceContainer.graphics.beginFill(0,0);
         this.sourceContainer.graphics.drawRect(0,0,this.petScrollPane.width - 20,_loc3_);
         this.sourceContainer.graphics.beginFill(0,0);
         this.petScrollPane.source = this.sourceContainer;
         this.petScrollPane.update();
         addChild(this.petScrollPane);
      }
   }
}

