package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.controls.skill.SkillCell;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   
   public class PetSkillResetWindow extends UIWindow
   {
      
      private var _selectSkillBtn:MButton3;
      
      private var _equipPanel:PetEquipmentPanel;
      
      private var _selectedCell:SkillCell;
      
      private var _line1:DisplayObject;
      
      private var _listSkin:DisplayObject;
      
      private var _label1:MGlowLabel;
      
      private var _label2:MGlowLabel;
      
      private var _label3:MGlowLabel;
      
      private var _skillCells:Array = [];
      
      private var _petNumLable:MGlowLabel;
      
      private var _line:DisplayObject;
      
      private var _resetSkillCell:SkillCell;
      
      private var _petList:List;
      
      private var _itemData:ItemData;
      
      private var _resetBtn:MButton3;
      
      private var _label4:MGlowLabel;
      
      private var _currentPet:Number = -1;
      
      private var _petLabel:MGlowLabel;
      
      private var _line2:DisplayObject;
      
      public function PetSkillResetWindow()
      {
         super(444,423,true);
         title = CN.PETSKILLRESETWINDOW_TITLE;
      }
      
      private function resetSkill(param1:MouseEvent) : void
      {
         if(this._petList.selectedItem == null)
         {
            API.ui.addNotice(CN.PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_1);
            return;
         }
         if(this._selectedCell == null || this._selectedCell.getCellValue() == null)
         {
            API.ui.addNotice(CN.PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_2);
            return;
         }
         if(this._resetSkillCell.getCellValue() == null)
         {
            API.ui.addNotice(CN.PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_3);
            return;
         }
         var _loc2_:int = int(this._selectedCell.getCellValue().id);
         var _loc3_:int = int(this._resetSkillCell.getCellValue().id);
         var _loc4_:Number = Number(this._petList.selectedItem.id);
         API.client.requestUseItem(this._itemData.position,this._itemData.itemId,{
            "oldskill":_loc2_,
            "newskill":_loc3_,
            "petUid":_loc4_
         });
      }
      
      public function setResetSkill(param1:String) : void
      {
         var _loc2_:SkillInfo = new SkillInfo();
         _loc2_.id = int(param1);
         var _loc3_:Object = API.dataCenter.createPetSkillObject(_loc2_.id,_loc2_.skillLevel);
         _loc3_.isStudied = false;
         this._resetSkillCell.setCellPetValue(_loc3_);
      }
      
      private function selectedSkillHandler(param1:MouseEvent) : void
      {
         var _loc2_:SkillCell = param1.currentTarget as SkillCell;
         if(this._selectedCell != _loc2_)
         {
            if(this._selectedCell)
            {
               this._selectedCell.selected = false;
            }
            this._selectedCell = _loc2_;
            this._selectedCell.selected = true;
         }
      }
      
      public function updateCurrentPet() : void
      {
         if(this._currentPet != -1)
         {
            this.selectedPetHandler(null);
         }
      }
      
      public function init(param1:ItemData) : void
      {
         this._itemData = param1;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this._equipPanel.destroy();
         super.onCloseBtnClick(param1);
      }
      
      override protected function drawSkin(param1:Boolean) : void
      {
         super.drawSkin(param1);
         this._listSkin = new MPane_background();
         this._listSkin.width = 177;
         this._listSkin.height = 136;
         this._listSkin.x = _contentBg.x + 5;
         this._listSkin.y = _contentBg.y + 22;
         addChild(this._listSkin);
         this._line = new LineHPicF();
         this._line.width = this._listSkin.width - 6;
         this._line.x = this._listSkin.x + 3;
         this._line.y = this._listSkin.y + 22;
         addChild(this._line);
         this._line1 = new LineHPicF();
         this._line1.width = _contentBg.width - 6;
         this._line1.x = _contentBg.x + 3;
         this._line1.y = this._listSkin.y + this._listSkin.height + 2;
         addChild(this._line1);
         this._line2 = new LineHPicF();
         this._line2.width = this._line1.width;
         this._line2.x = this._line1.x;
         this._line2.y = this._line1.y + 85;
         addChild(this._line2);
      }
      
      override public function initWindow() : void
      {
         var _loc1_:Number = NaN;
         var _loc3_:SkillCell = null;
         this._label1 = this.createLabel(CN.PETSKILLRESETWINDOW_SELECET_PET_STR,UIConfig.UI_ORANGE,_contentBg.x + 8,_contentBg.y);
         this._label1.adjustContent = false;
         this._label1.width = 417;
         this._petNumLable = this.createLabel(CN.PETWINDOW_XIE_DAI_SHU_LIANG + " ？",UIConfig.UI_WHITE,this._listSkin.x,this._listSkin.y);
         this._petNumLable.adjustContent = false;
         this._petNumLable.width = this._listSkin.width;
         this._petNumLable.align = "center";
         this._petList = new List();
         this._petList.width = this._listSkin.width - 8;
         this._petList.height = 105;
         this._petList.rowHeight = 22;
         this._petList.setStyle("cellRenderer",PetItemRenderer);
         this._petList.x = this._listSkin.x + 2;
         this._petList.y = this._line.y + 2;
         this.addChild(this._petList);
         this._petList.addEventListener(ListEvent.ITEM_CLICK,this.selectedPetHandler);
         this._equipPanel = new PetEquipmentPanel(PetEquipmentPanel.SMALL);
         this._equipPanel.x = this._listSkin.x + this._listSkin.width + 2;
         this._equipPanel.y = this._listSkin.y;
         addChild(this._equipPanel);
         this._petLabel = this.createLabel("",UIConfig.UI_WHITE,this._equipPanel.x,this._equipPanel.y + this._equipPanel.height);
         this._petLabel.adjustContent = false;
         this._petLabel.width = this._equipPanel.width;
         this._petLabel.align = "center";
         addChild(this._petNumLable);
         this._label2 = this.createLabel(CN.PETSKILLRESETWINDOW_RESET_SKILL_STR_1,UIConfig.UI_ORANGE,this._label1.x,this._line1.y + 2);
         this._label2.adjustContent = false;
         this._label2.width = 417;
         this._label3 = this.createLabel(CN.PETSKILLRESETWINDOW_RESET_SKILL_STR_2,UIConfig.UI_ORANGE,this._label1.x,this._line2.y + 2);
         this._label3.adjustContent = false;
         this._label3.width = 417;
         this._label4 = this.createLabel(CN.PETSKILLRESETWINDOW_RESET_SKILL_STR_3,UIConfig.UI_GREEN,this._label1.x,_height - 28);
         this._label4.adjustContent = false;
         this._label4.width = 360;
         _loc1_ = this._label1.x;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            _loc3_ = new SkillCellF();
            _loc3_.x = _loc1_;
            _loc3_.y = this._label2.y + 30;
            _loc3_.setFloorTextVisible(false);
            this.addChild(_loc3_);
            this._skillCells.push(_loc3_);
            _loc1_ += _loc3_.width + 7;
            _loc2_++;
         }
         this._resetSkillCell = new SkillCellF();
         this._resetSkillCell.x = this._label1.x;
         this._resetSkillCell.setFloorTextVisible(false);
         this._resetSkillCell.y = this._label3.y + 30;
         addChild(this._resetSkillCell);
         this._selectSkillBtn = new MButtonF();
         this._selectSkillBtn.isScale9Grid = true;
         this._selectSkillBtn.text = CN.PETSKILLRESETWINDOW_CHA_YUE;
         this._selectSkillBtn.x = this._label1.x;
         this._selectSkillBtn.y = this._resetSkillCell.y + this._resetSkillCell.height;
         addChild(this._selectSkillBtn);
         this._selectSkillBtn.addEventListener(MouseEvent.CLICK,this.showSkillListWindow);
         this._resetBtn = new MButtonF();
         this._resetBtn.isScale9Grid = true;
         this._resetBtn.text = CN.PETSKILLRESETWINDOW_SURE_RESET;
         this._resetBtn.x = _width - this._resetBtn.width - UIConfig.CONTENT_GAP;
         this._resetBtn.y = _height - this._resetBtn.height - UIConfig.BORDER_GAP;
         addChild(this._resetBtn);
         this._resetBtn.addEventListener(MouseEvent.CLICK,this.resetSkill);
         CallaterManager.callater(this.setPetData);
      }
      
      private function createLabel(param1:String, param2:uint, param3:Number, param4:Number) : MGlowLabel
      {
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.color = param2;
         _loc5_.text = param1;
         _loc5_.setPosition(param3,param4);
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function showSkillListWindow(param1:MouseEvent) : void
      {
         API.ui.content.centerTwoWindow(UIConfig.PetSkillSelectWindow,UIConfig.PetSkillResetWindow);
      }
      
      private function selectedPetHandler(param1:ListEvent) : void
      {
         var _loc5_:SkillCell = null;
         var _loc6_:SkillInfo = null;
         var _loc7_:Object = null;
         var _loc2_:Number = -1;
         if(param1)
         {
            _loc2_ = Number(param1.item.id);
            if(this._currentPet == _loc2_)
            {
               return;
            }
            this._currentPet = _loc2_;
         }
         var _loc3_:CocoPet = PetDataManage.getInstance().getPetData(this._currentPet);
         this._equipPanel.setPetData(_loc3_);
         this._petLabel.htmlText = "<font color=\'#1e90ff\'>" + CN.PETWINDOW_NAME + " </font><font color=\'#ffffff\'>" + PetAddValue.getPetDetailName(_loc3_) + "</font><font color=\'#1e90ff\'>　　" + CN.PETWINDOW_LEVEL + " </font><font color=\'#ffffff\'>" + _loc3_.level + "</font>";
         if(this._selectedCell)
         {
            this._selectedCell.selected = false;
         }
         this._selectedCell = null;
         var _loc4_:int = 0;
         while(_loc4_ < this._skillCells.length)
         {
            _loc5_ = this._skillCells[_loc4_];
            if(Boolean(_loc3_.skills) && _loc4_ < _loc3_.skills.length)
            {
               _loc6_ = _loc3_.skills[_loc4_];
               _loc7_ = API.dataCenter.createPetSkillObject(_loc6_.id,_loc6_.skillLevel);
               _loc7_.isStudied = false;
               _loc5_.setCellPetValue(_loc7_);
               _loc5_.floorText.visible = true;
               _loc5_.addEventListener(MouseEvent.CLICK,this.selectedSkillHandler);
            }
            else
            {
               _loc5_.removeData();
               _loc5_.floorText.visible = false;
               _loc5_.removeEventListener(MouseEvent.CLICK,this.selectedSkillHandler);
            }
            _loc4_++;
         }
         this._resetSkillCell.removeAllData();
         this._resetSkillCell.floorText.visible = false;
      }
      
      private function setPetData() : void
      {
         var _loc4_:Boolean = false;
         var _loc1_:Array = PetDataManage.getInstance().getList();
         this._petNumLable.text = CN.PETWINDOW_XIE_DAI_SHU_LIANG + _loc1_.length + "/" + PetDataManage.curSoltNum;
         var _loc2_:DataProvider = new DataProvider();
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc4_ = PetManager.getInstance().isWeiShouPet(CocoPet(_loc1_[_loc3_]).itemId);
            _loc2_.addItem({
               "name":PetAddValue.getPetDetailName(CocoPet(_loc1_[_loc3_])),
               "level":CocoPet(_loc1_[_loc3_]).level,
               "id":CocoPet(_loc1_[_loc3_]).uniqueId,
               "status":CocoPet(_loc1_[_loc3_]).status,
               "aptitude":CocoPet(_loc1_[_loc3_]).aptitude,
               "isWeiShou":_loc4_
            });
            _loc3_++;
         }
         this._petList.dataProvider = _loc2_;
         this._petList.selectedIndex = 0;
         this._currentPet = CocoPet(_loc1_[0]).uniqueId;
         this.selectedPetHandler(null);
      }
   }
}

