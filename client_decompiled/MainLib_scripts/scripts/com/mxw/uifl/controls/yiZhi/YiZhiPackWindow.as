package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.CocoSpirit;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.enums.Action;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class YiZhiPackWindow extends UIWindow
   {
      
      private var _yiZhiField:MTextInput2;
      
      private var _yiZhiContainer:Sprite;
      
      private var _equipCells:Array = [];
      
      private var _dragLabel:MLabel;
      
      private var _yiZhiTip:MToolTip;
      
      private var _studyBtn:MButton3;
      
      private var _introduceLabel:MLabel;
      
      private var _packCells:Array = [];
      
      private var _equipPanel:Sprite;
      
      private var _charSkin:Sprite;
      
      private var myImgChar:CharacterSprite;
      
      private var _heChengBtn:MButton3;
      
      private var _upgradeCell:YiZhiCell;
      
      private var _lockCheckBox:MCheckBox;
      
      private var _autoUpgradeBtn:MButton3;
      
      private var _autoUpgradeTip:MGlowLabel;
      
      private var _upgradeTargetSlot:int = 0;
      
      private var _upgradeTargetData:YiZhiData;
      
      public function YiZhiPackWindow()
      {
         super(663,548,true);
      }
      
      private function updateEquipOneCell(param1:CocoSpirit) : void
      {
         var _loc4_:YiZhiCell = null;
         var _loc2_:YiZhiData = new YiZhiData(param1);
         var _loc3_:int = -_loc2_.slot;
         if(_loc3_ > 0 && _loc3_ <= this._equipCells.length)
         {
            _loc4_ = this._equipCells[_loc3_ - 1];
            _loc4_.yiZhiData = _loc2_;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         YiZhiManager.getInstance().stopAutoUpgrade();
         if(this._yiZhiTip)
         {
            this._yiZhiTip.removeTip();
            this._yiZhiTip = null;
         }
         this._upgradeTargetSlot = 0;
         this._upgradeTargetData = null;
         if(this._upgradeCell)
         {
            this._upgradeCell.selected = false;
         }
         BaseUtil.removeAllChild(this._charSkin);
         this.destroyPackView();
         this.destroyEquipView();
         super.onCloseBtnClick(param1);
      }
      
      private function updatePackOneCell(param1:CocoSpirit) : void
      {
         var _loc3_:YiZhiCell = null;
         var _loc2_:YiZhiData = new YiZhiData(param1);
         if(_loc2_.slot > 0 && _loc2_.slot <= this._packCells.length)
         {
            _loc3_ = this._packCells[_loc2_.slot - 1];
            _loc3_.yiZhiData = _loc2_;
         }
      }
      
      private function onSkinReady(param1:Event) : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         if(param1)
         {
            ProgressView.hideProgress(this);
         }
         this._dragLabel = BaseUtil.getLabel(LangUtil.get("YIZHI_DRAG_PROMPT_LABEL"),UIConfig.UI_GREEN);
         this._dragLabel.adjustContent = false;
         this._dragLabel.width = 473;
         this._dragLabel.setPosition(_contentBg.x + 30,_contentBg.y + 10);
         addChild(this._dragLabel);
         this._yiZhiField = new MTextInput2();
         this._yiZhiField.text = "0";
         this._yiZhiField.x = _contentBg.width + _contentBg.x - this._yiZhiField.width - UIConfig.CONTENT_GAP;
         this._yiZhiField.y = this._dragLabel.y + 4;
         addChild(this._yiZhiField);
         _loc2_ = new UISwfMovieClipAgent("UISwf_yizhiPack_yizhiIcon",true).mcIgnoreLoading;
         _loc2_.x = this._yiZhiField.x - 15;
         _loc2_.y = this._yiZhiField.y - 5;
         addChild(_loc2_);
         this._yiZhiContainer = new Sprite();
         this._yiZhiContainer.x = _contentBg.x + UIConfig.CONTENT_GAP;
         this._yiZhiContainer.y = this._dragLabel.y + this._dragLabel.height + 13;
         addChild(this._yiZhiContainer);
         this._equipPanel = new Sprite();
         this._equipPanel.x = _contentBg.x + 383;
         this._equipPanel.y = this._yiZhiContainer.y + 32;
         this._charSkin = new Sprite();
         this._charSkin.x = this._equipPanel.x;
         this._charSkin.y = this._equipPanel.y;
         this._charSkin.mouseEnabled = this._charSkin.mouseChildren = false;
         _loc3_ = new UISwfMovieClipAgent("UISwf_yizhiPack_equipSkin",true).mcIgnoreLoading;
         _loc3_.x = _contentBg.x + 383;
         _loc3_.y = this._yiZhiContainer.y + 32;
         addChild(_loc3_);
         addChild(this._charSkin);
         addChild(this._equipPanel);
         var _loc4_:Graphics = this._charSkin.graphics;
         _loc4_.clear();
         _loc4_.beginFill(16711680,0);
         _loc4_.drawRect(0,0,_loc3_.width,_loc3_.height);
         _loc4_.endFill();
         this._introduceLabel = new MGlowLabel();
         this._introduceLabel.adjustContent = false;
         this._introduceLabel.width = 110;
         this._introduceLabel.align = "right";
         this._introduceLabel.x = _width - 125;
         this._introduceLabel.y = _height - 60;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.size = 12;
         _loc5_.color = UIConfig.UI_YELLOW;
         _loc5_.underline = true;
         this._introduceLabel.textFormat = _loc5_;
         this._introduceLabel.text = "[" + LangUtil.get("YIZHI_INTRODUCE_LABEL") + "]";
         this._introduceLabel.buttonMode = this._introduceLabel.useHandCursor = true;
         addChild(this._introduceLabel);
         this._introduceLabel.addEventListener(MouseEvent.CLICK,this.showIntroduceWindow);
         this._heChengBtn = BaseUtil.getButton(LangUtil.get("YIZHI_YI_JIAN_HECHENG_BUTTON_NAME"));
         this._heChengBtn.isScale9Grid = false;
         this._heChengBtn.width = 143;
         this._heChengBtn.x = 80;
         this._heChengBtn.y = _height - this._heChengBtn.height - UIConfig.BORDER_GAP;
         this._heChengBtn.addEventListener(MouseEvent.CLICK,this.hechengHandler);
         addChild(this._heChengBtn);
         this._studyBtn = BaseUtil.getButton(LangUtil.get("YIZHI_STUDY_BUTTON_NAME"));
         this._studyBtn.isScale9Grid = false;
         this._studyBtn.width = UIConfig.btn_width_six;
         this._studyBtn.x = _width - this._heChengBtn.width - 80;
         this._studyBtn.y = this._heChengBtn.y;
         this._studyBtn.addEventListener(MouseEvent.CLICK,this.studyHandler);
         addChild(this._studyBtn);
         this.initView();
      }
      
      public function cancelToExpandCell(param1:Object) : void
      {
         var _loc2_:int = YiZhiManager.getInstance().packLimit;
         var _loc3_:int = int(param1.limit);
         var _loc4_:int = _loc2_;
         while(_loc4_ < _loc3_)
         {
            YiZhiCell(this._packCells[_loc4_]).selected = false;
            _loc4_++;
         }
      }
      
      public function updateEquipLimit(param1:int) : void
      {
         var _loc4_:YiZhiCell = null;
         var _loc2_:int = int(this._equipCells.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._equipCells[_loc3_];
            if(_loc3_ < param1)
            {
               _loc4_.unLockCell();
            }
            else
            {
               _loc4_.forbidCell(YiZhiManager.getInstance().carrayInfo[_loc3_]);
            }
            _loc3_++;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("YIZHI_PACK_WINDOW_TITLE");
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_yizhiPack_equipSkin",true);
         if(_loc1_.content)
         {
            this.onSkinReady(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onSkinReady);
         }
      }
      
      public function updateYiZhiLi(param1:Number) : void
      {
         if(this._yiZhiField)
         {
            this._yiZhiField.text = param1 + "";
         }
      }
      
      private function destroyEquipView() : void
      {
         var _loc1_:YiZhiCell = null;
         if(!this._equipPanel)
         {
            return;
         }
         while(this._equipPanel.numChildren > 0)
         {
            _loc1_ = this._equipPanel.removeChildAt(0) as YiZhiCell;
            if(_loc1_)
            {
               _loc1_.destroy();
            }
         }
      }
      
      public function removeOneYiZhi(param1:int) : void
      {
         var _loc2_:YiZhiCell = null;
         if(param1 == 0)
         {
            this.setUpgradeData(null);
            return;
         }
         if(param1 > 0)
         {
            if(param1 <= this._packCells.length)
            {
               _loc2_ = this._packCells[param1 - 1];
               _loc2_.yiZhiData = null;
            }
            this.updateHeChengButtonState();
         }
         else
         {
            param1 = -param1;
            if(param1 <= this._equipCells.length)
            {
               _loc2_ = this._equipCells[param1 - 1];
               _loc2_.yiZhiData = null;
            }
            this.updateYiZhiTip();
         }
      }
      
      private function updateHeChengButtonState() : void
      {
         if(Boolean(YiZhiManager.getInstance().yiZhiPackDatas) && YiZhiManager.getInstance().yiZhiPackDatas.length > 1)
         {
            this._heChengBtn.enabled = true;
         }
         else
         {
            this._heChengBtn.enabled = false;
         }
      }
      
      private function hechengHandler(param1:MouseEvent) : void
      {
         if(Boolean(YiZhiManager.getInstance().yiZhiPackDatas) && YiZhiManager.getInstance().yiZhiPackDatas.length > 0)
         {
            FamillyPopUpWindow.popUpWindow(LangUtil.get("YIZHI_ZIDONG_HECHENG"),null,this.sureToHeCheng);
         }
      }
      
      public function setEquipData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:YiZhiCell = null;
         if(param1)
         {
            _loc2_ = int(param1.length);
            _loc3_ = YiZhiManager.getInstance().equipLimit;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = this._equipCells[_loc4_];
               _loc5_.yiZhiData = null;
               _loc4_++;
            }
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               this.updateEquipOneCell(param1[_loc4_]);
               _loc4_++;
            }
            this.updateYiZhiTip();
         }
      }
      
      private function updateYiZhiTip() : void
      {
         CallaterManager.callater(this.updateYiZhiTipNow);
      }
      
      public function sureToExpandCell(param1:Object) : void
      {
         this.cancelToExpandCell(param1);
         if(param1.yuanBao > API.dataCenter.cashMoney)
         {
            API.ui.addNotice(LangUtil.get("YIZHI_NO_ENOUGH_YUANBAO_TIP"));
         }
         else
         {
            API.client.requestSpirit_bagExtend(param1.limit);
         }
      }
      
      private function studyHandler(param1:MouseEvent) : void
      {
         YiZhiManager.getInstance().showYiZhiStudyWindow();
      }
      
      public function addOneYiZhi(param1:CocoSpirit) : void
      {
         if(param1.slot > 0)
         {
            this.updatePackOneCell(param1);
            this.updateHeChengButtonState();
         }
         else if(param1.slot == 0)
         {
            this.setUpgradeData(param1);
         }
         else
         {
            this.updateEquipOneCell(param1);
            this.updateYiZhiTip();
         }
      }
      
      private function drawCharImage() : void
      {
         this.myImgChar = API.characterHandler.getCharAliveLookJustFace(API.dataCenter.stats.face) as CharacterSprite;
         this.myImgChar.setAction(Action.stand);
         this.myImgChar.render();
         this.myImgChar.play();
         this.myImgChar.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         this.myImgChar.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveHand);
         if(this.myImgChar.height == 0)
         {
            this.myImgChar.x = 113;
            this.myImgChar.y = 168;
         }
         else
         {
            this.myImgChar.x = this._charSkin.width / 2;
            this.myImgChar.y = (this._charSkin.height - this.myImgChar.height) / 2 + this.myImgChar.height;
         }
         this._charSkin.addChild(this.myImgChar);
      }
      
      private function showIntroduceWindow(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.YI_ZHI_INTRODUCE_WINDOW);
      }
      
      public function sureToHeCheng(param1:Object) : void
      {
         API.client.requestSpirit_bagMergeAll();
      }
      
      private function onRemoveHand(param1:Event) : void
      {
         API.customHander.removeTick(this.myImgChar);
      }
      
      private function initView() : void
      {
         var _loc3_:int = 0;
         var _loc6_:YiZhiCell = null;
         var _loc1_:Number = 0;
         var _loc2_:Number = 0;
         _loc3_ = 5;
         var _loc4_:int = 1;
         while(_loc4_ <= YiZhiManager.PACK_MAX_COUNT)
         {
            _loc6_ = new YiZhiCell();
            _loc6_.position = _loc4_;
            _loc6_.x = _loc1_;
            _loc6_.y = _loc2_;
            this._yiZhiContainer.addChild(_loc6_);
            _loc6_.addEventListener(MouseEvent.CLICK,this.clickCellHandler);
            if(_loc4_ % _loc3_ == 0)
            {
               _loc1_ = 0;
               _loc2_ += _loc6_.height + 5;
            }
            else
            {
               _loc1_ += _loc6_.width + 5;
            }
            this._packCells.push(_loc6_);
            _loc4_++;
         }
         var _loc5_:Array = [[-29,81],[-4,1],[80,-30],[165,1],[195,81],[165,161],[80,196],[-4,161]];
         _loc4_ = 1;
         while(_loc4_ <= YiZhiManager.EQUIP_MAX_COUNT)
         {
            _loc6_ = new YiZhiCell();
            _loc6_.position = -_loc4_;
            _loc6_.x = _loc5_[_loc4_ - 1][0];
            _loc6_.y = _loc5_[_loc4_ - 1][1];
            this._equipPanel.addChild(_loc6_);
            this._equipCells.push(_loc6_);
            _loc4_++;
         }
         this._upgradeCell = new YiZhiCell();
         this._upgradeCell.position = 0;
         this._upgradeCell.x = _width - 250;
         this._upgradeCell.y = this._introduceLabel.y - 100;
         this._upgradeCell.addEventListener(MouseEvent.MOUSE_UP,this.onUpgradeCellMouseUp,false,100);
         addChild(this._upgradeCell);
         this._lockCheckBox = new MCheckBoxF();
         this._lockCheckBox.text = "锁定意志";
         this._lockCheckBox.x = this._upgradeCell.x + this._upgradeCell.width + 8;
         this._lockCheckBox.y = this._upgradeCell.y + 5;
         this._lockCheckBox.addEventListener(MouseEvent.CLICK,this.onLockCheckBoxClick);
         addChild(this._lockCheckBox);
         this._autoUpgradeBtn = BaseUtil.getButton("自动升级意志");
         this._autoUpgradeBtn.isScale9Grid = false;
         this._autoUpgradeBtn.width = 110;
         this._autoUpgradeBtn.x = this._lockCheckBox.x;
         this._autoUpgradeBtn.y = this._lockCheckBox.y + this._lockCheckBox.height + 8;
         this._autoUpgradeBtn.enabled = false;
         this._autoUpgradeBtn.addEventListener(MouseEvent.CLICK,this.onAutoUpgradeBtnClick);
         addChild(this._autoUpgradeBtn);
         this._autoUpgradeTip = new MGlowLabel();
         this._autoUpgradeTip.adjustContent = false;
         this._autoUpgradeTip.width = 220;
         this._autoUpgradeTip.height = 40;
         this._autoUpgradeTip.x = this._autoUpgradeBtn.x - 75;
         this._autoUpgradeTip.y = this._autoUpgradeBtn.y + this._autoUpgradeBtn.height + 10;
         var tipFmt:TextFormat = new TextFormat();
         tipFmt.size = 12;
         tipFmt.color = 52224;
         tipFmt.leading = 4;
         this._autoUpgradeTip.textFormat = tipFmt;
         this._autoUpgradeTip.text = "提示:任意背包/穿戴意志都可直接拖入此槽\n勾选锁定后点击升级即可";
         addChild(this._autoUpgradeTip);
         this.setPackData(YiZhiManager.getInstance().yiZhiPackDatas);
         this.setEquipData(YiZhiManager.getInstance().yiZhiEquipDatas);
         this.setUpgradeData(YiZhiManager.getInstance().yiZhiUpgradeData);
         this.updateEquipLimit(YiZhiManager.getInstance().equipLimit);
         this.updatePackLimit(YiZhiManager.getInstance().packLimit);
         this.updateYiZhiLi(YiZhiManager.getInstance().yiZhiLi);
         this.drawCharImage();
      }
      
      private function updateYiZhiTipNow() : void
      {
         if(this._yiZhiTip)
         {
            this._yiZhiTip.removeTip();
            this._yiZhiTip = null;
         }
         var _loc1_:String = YiZhiManager.getInstance().getYiZhiPropToopTioInfo(YiZhiManager.getInstance().yiZhiEquipDatas,YiZhiManager.getInstance().yiZhiLi);
         this._yiZhiTip = MToolTipText.createToolTip(API.stage,this._yiZhiField,_loc1_);
      }
      
      public function updatePackLimit(param1:int) : void
      {
         var _loc4_:YiZhiCell = null;
         var _loc2_:int = int(this._packCells.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._packCells[_loc3_];
            if(_loc3_ < param1)
            {
               _loc4_.unLockCell();
            }
            else
            {
               _loc4_.lockCell();
            }
            _loc3_++;
         }
      }
      
      public function setPackData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:YiZhiCell = null;
         if(param1)
         {
            _loc2_ = int(param1.length);
            _loc3_ = YiZhiManager.getInstance().packLimit;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = this._packCells[_loc4_];
               _loc5_.yiZhiData = null;
               _loc4_++;
            }
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               this.updatePackOneCell(param1[_loc4_]);
               _loc4_++;
            }
         }
         this.updateHeChengButtonState();
      }
      
      private function clickCellHandler(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc2_:YiZhiCell = param1.currentTarget as YiZhiCell;
         if(_loc2_.state == 0)
         {
            _loc3_ = YiZhiManager.getInstance().packLimit;
            _loc4_ = _loc2_.position;
            _loc5_ = 0;
            _loc6_ = ImgUtil.getImg(ImgType.Spirit,"common");
            _loc7_ = _loc3_;
            while(_loc7_ < _loc4_)
            {
               YiZhiCell(this._packCells[_loc7_]).selected = true;
               _loc5_ += ObjectAccessor.getFromObject(_loc6_,["extend",_loc7_ - 4]);
               _loc7_++;
            }
            _loc8_ = CN.replaceString(LangUtil.get("YIZHI_EXPAND_PACK_CELL"),_loc5_);
            FamillyPopUpWindow.popUpWindow(_loc8_,{
               "yuanBao":_loc5_,
               "limit":_loc4_
            },this.sureToExpandCell,"",this.cancelToExpandCell);
         }
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         API.customHander.addTick(this.myImgChar);
      }
      
      public function updateOneYiZhi(param1:CocoSpirit) : void
      {
         if(param1.slot > 0)
         {
            this.updatePackOneCell(param1);
         }
         else if(param1.slot == 0)
         {
            this.setUpgradeData(param1);
         }
         else
         {
            this.updateEquipOneCell(param1);
            this.updateYiZhiTip();
         }
      }
      
      private function onUpgradeCellMouseUp(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         var _loc2_:YiZhiData = null;
         _loc2_ = DragManager.getInstance().dragData;
         if(_loc2_)
         {
            if(_loc2_.slot == 0)
            {
               DragManager.getInstance().removeDragDataProxy();
               return;
            }
            if(this._upgradeTargetData)
            {
               YiZhiManager.getInstance().rongHeYiZhi(_loc2_,this._upgradeTargetData);
            }
            else
            {
               API.client.requestSpirit_move(_loc2_.slot,0);
            }
         }
         DragManager.getInstance().removeDragDataProxy();
      }
      
      private function onLockCheckBoxClick(param1:MouseEvent) : void
      {
         if(!this._upgradeTargetData)
         {
            this._lockCheckBox.selected = false;
            API.ui.addNotice("请先将意志拖入升级槽位");
            return;
         }
         if(this._lockCheckBox.selected)
         {
            this._upgradeCell.selected = true;
         }
         else
         {
            this._upgradeCell.selected = false;
         }
         this.updateAutoUpgradeBtnState();
         if(!this._lockCheckBox.selected && YiZhiManager.getInstance().autoUpgradeRunning)
         {
            YiZhiManager.getInstance().stopAutoUpgrade();
         }
      }
      
      private function onAutoUpgradeBtnClick(param1:MouseEvent) : void
      {
         if(YiZhiManager.getInstance().autoUpgradeRunning)
         {
            YiZhiManager.getInstance().stopAutoUpgrade();
         }
         else
         {
            if(!this._upgradeTargetData || !this._lockCheckBox.selected)
            {
               return;
            }
            this._autoUpgradeBtn.text = "停止自动融合";
            YiZhiManager.getInstance().startAutoUpgrade(0);
         }
      }
      
      private function updateAutoUpgradeBtnState() : void
      {
         if(Boolean(this._upgradeTargetData) && this._lockCheckBox.selected)
         {
            this._autoUpgradeBtn.enabled = true;
         }
         else
         {
            this._autoUpgradeBtn.enabled = false;
            if(YiZhiManager.getInstance().autoUpgradeRunning)
            {
               YiZhiManager.getInstance().stopAutoUpgrade();
            }
         }
      }
      
      public function onAutoUpgradeStopped() : void
      {
         if(this._autoUpgradeBtn)
         {
            this._autoUpgradeBtn.text = "自动升级意志";
         }
      }
      
      private function destroyPackView() : void
      {
         var _loc1_:YiZhiCell = null;
         if(!this._yiZhiContainer)
         {
            return;
         }
         while(this._yiZhiContainer.numChildren > 0)
         {
            _loc1_ = this._yiZhiContainer.removeChildAt(0) as YiZhiCell;
            _loc1_.destroy();
         }
      }
      
      public function setUpgradeData(param1:CocoSpirit) : void
      {
         this._upgradeTargetSlot = 0;
         if(param1)
         {
            this._upgradeTargetData = new YiZhiData(param1);
            this._upgradeCell.yiZhiData = this._upgradeTargetData;
            this._upgradeCell.selected = this._lockCheckBox.selected;
         }
         else
         {
            this._upgradeTargetData = null;
            this._upgradeCell.yiZhiData = null;
            this._upgradeCell.selected = false;
            this._lockCheckBox.selected = false;
            if(YiZhiManager.getInstance().autoUpgradeRunning)
            {
               YiZhiManager.getInstance().stopAutoUpgrade();
            }
         }
         this.updateAutoUpgradeBtnState();
      }
   }
}

