package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipMythAttrPanel extends MUIComponent implements IEquipWindow
   {
      
      private static const MYTH_NORMAL_ITEM_ID:int = 16000185;
      
      private static const MYTH_EXCELLENT_ITEM_ID:int = 16000186;
      
      private static const MYTH_PERFECT_ITEM_ID:int = 16000187;
      
      private static const MYTH_SYSTEM_ITEM_COUNT:int = 1;
      
      private static const MYTH_SYSTEM_GOLD_COST:int = 5000000;
      
      private var _itemBox:ItemDropBox;
      
      private var _itemData:EqpData;
      
      private var _oldPropLabel:MLabel;
      
      private var _newPropLabel:MLabel;
      
      private var _oldDescField:TextArea2;
      
      private var _newDescField:TextArea2;
      
      private var _oldStarSprite:Sprite;
      
      private var _newStarSprite:Sprite;
      
      private var _descField:TextArea2;
      
      private var _introBox:VBox;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _label1:MLabel;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _textField:TextArea2;
      
      private var _costField:TextArea2;
      
      private var _qualityField:TextArea2;
      
      private var _successField:TextArea2;
      
      private var _upgradeBtn:MButton3;
      
      private var _leftBtn:MButton3;
      
      private var _rightBtn:MButton3;
      
      private var _normalBtn:MCheckBox;
      
      private var _excellentBtn:MCheckBox;
      
      private var _perfectBtn:MCheckBox;
      
      private var _isPreview:Boolean;
      
      private var _previewAttrList:Array;
      
      private var _selectedQuality:int = 0;
      
      private var _previewForgeCount:int = 0;
      
      private var _previewForgeType:int = 0;
      
      private var _previewSkillId:int = 0;
      
      private var _previewSkillLevel:int = 0;
      
      private var _previewWuxing:int = 0;
      
      public function EquipMythAttrPanel()
      {
         super();
      }
      
      private function buildMythAttrHtml(param1:Array) : String
      {
         var _loc2_:String = "";
         var _loc3_:Object = null;
         if(!param1 || param1.length == 0)
         {
            return "<br/><br/><br/><font color=\'#ffffff\'>无神话属性</font>";
         }
         for each(_loc3_ in param1)
         {
            _loc2_ += "<font color=\'#ffffff\'>" + ItemFactory.getBaseAttrName(_loc3_.subAttrType) + "：</font><font color=\'#00ff00\'>+" + _loc3_.subArrtValue + "%</font><br/>";
         }
         return _loc2_;
      }
      
      private function buildPreviewLineHtml() : String
      {
         if(!this._previewAttrList || this._previewAttrList.length == 0)
         {
            return "<br/><br/><br/><font color=\'#ffffff\'>本次未获得新属性</font>";
         }
         var _loc1_:Object = this._previewAttrList[this._previewAttrList.length - 1];
         return "<font color=\'#ffffff\'>" + ItemFactory.getBaseAttrName(_loc1_.subAttrType) + "：</font><font color=\'#00ff00\'>+" + _loc1_.subArrtValue + "%</font><br/><font color=\'#ffcc66\'>本次新增词条</font>";
      }
      
      private function showIntro() : void
      {
         this._oldPropLabel.visible = false;
         this._newPropLabel.visible = false;
         this._oldDescField.visible = false;
         this._newDescField.visible = false;
         this._descField.visible = false;
         this._introBox.visible = true;
         this._descTextField.setText("<font color=\'#ff9100\'>神话属性锻造说明：</font><br/>1：先选择普通 / 精良 / 完美品质，再开始锻造<br/>2：完整系统将围绕锻造次数、品质、特技、五行逐步成长");
         this._attentionTextField.setText("<font color=\'#ff9100\'>注意：</font><br/><font color=\'#ffffff\'>请先放入一件可进行神话属性锻造的装备。<br/>点击下方勾选项选择本次消耗的魂。<br/>锻造结果以服务端规则为准。</font>");
      }
      
      private function drawCurrentView() : void
      {
         if(!this._itemData)
         {
            this.showIntro();
            return;
         }
         this.clearStarSprites();
         this._oldPropLabel.visible = true;
         this._oldPropLabel.width = 244;
         this._newPropLabel.visible = false;
         this._introBox.visible = false;
         this._oldDescField.visible = true;
         this._newDescField.visible = false;
         this._descField.visible = false;
         this._oldStarSprite = this.createMythStarSprite(this._itemData.mythForgeType,this._itemData.mythForgeCount);
         this._oldStarSprite.x = this._itemBox.x + this._itemBox.width + 6;
         this._oldStarSprite.y = 25;
         addChild(this._oldStarSprite);
         this._oldDescField.setPosition(this._itemBox.x + this._itemBox.width + 6,40);
         this._oldDescField.setSize(244,142);
         this._oldDescField.width = 244;
         this._oldDescField.htmlText = this.buildGrowthSummaryHtml(false);
      }
      
      private function drawPreviewView() : void
      {
         this.clearStarSprites();
         this._oldPropLabel.visible = true;
         this._newPropLabel.visible = true;
         this._introBox.visible = false;
         this._oldPropLabel.width = 116;
         this._newPropLabel.width = 116;
         this._oldDescField.visible = true;
         this._newDescField.visible = true;
         this._descField.visible = false;
         this._oldStarSprite = this.createMythStarSprite(this._itemData ? this._itemData.mythForgeType : 0,this._itemData ? this._itemData.mythForgeCount : 0);
         this._oldStarSprite.x = this._itemBox.x + this._itemBox.width + 6;
         this._oldStarSprite.y = 25;
         addChild(this._oldStarSprite);
         this._newStarSprite = this.createMythStarSprite(this._previewForgeType);
         this._newStarSprite.x = this._itemBox.x + this._itemBox.width + 126;
         this._newStarSprite.y = 25;
         addChild(this._newStarSprite);
         this._oldDescField.setPosition(this._itemBox.x + this._itemBox.width + 6,40);
         this._newDescField.setPosition(this._itemBox.x + this._itemBox.width + 126,40);
         this._oldDescField.setSize(116,142);
         this._newDescField.setSize(116,142);
         this._oldDescField.width = 116;
         this._newDescField.width = 116;
         this._oldDescField.htmlText = this.buildGrowthSummaryHtml(false);
         this._newDescField.htmlText = this.buildPreviewGrowthHtml();
      }
      
      private function drawViewNow() : void
      {
         if(this._itemData && !this.canUseMythSystem(this._itemData))
         {
            this._itemData = null;
            this._isPreview = false;
            this._previewAttrList = null;
            this._previewForgeCount = 0;
            this._previewForgeType = 0;
            this._previewSkillId = 0;
            this._previewSkillLevel = 0;
            this._previewWuxing = 0;
            this.clearStarSprites();
            this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         }
         this._itemBox.itemCell.itemData = this._itemData;
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(this.getSelectedItemId());
         this._caiLiao1.itemCell.label = MYTH_SYSTEM_ITEM_COUNT + "";
         this._caiLiao1.itemCell.countLabel.color = 16777215;
         this._caiLiao1.label.text = this.getSelectedItemName();
         if(this._itemData)
         {
            if(this._isPreview)
            {
               this.drawPreviewView();
            }
            else
            {
               this.drawCurrentView();
            }
         }
         else
         {
            this.showIntro();
         }
         this.updateCostView();
      }
      
      private function updateCostView() : void
      {
         this._costField.htmlText = "消耗金币：<font color=\'#00ff00\'>" + MYTH_SYSTEM_GOLD_COST + "</font>";
         this._qualityField.htmlText = "锻造品质：<font color=\'#00ff00\'>" + this.getQualityName(this._selectedQuality) + "</font>";
         this._successField.htmlText = "成功率：<font color=\'#00ff00\'>" + this.getCurrentSuccessRate() + "%</font>";
         this._caiLiao1.hasItem();
         this.refreshQualityButtons();
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:TextFormat = null;
         var _loc3_:Number = Number(NaN);
         super.createChildren();
         setSize(350,349);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemBox.height = 175;
         addChild(this._itemBox);
         _loc3_ = this._itemBox.x + this._itemBox.width + 6;
         this._introBox = new VBox();
         this._introBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._introBox.setSize(244,180);
         this._introBox.verticalGap = 5;
         this._descTextField = new EquipLineTextArea();
         this._introBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._introBox.addContentChild(this._attentionTextField);
         this._introBox.horizontalScrollPolicy = this._introBox.verticalScrollPolicy = "off";
         addChild(this._introBox);
         this._descTextField.setSize(244,96);
         this._attentionTextField.setSize(244,74);
         this._oldPropLabel = new MGlowLabel();
         this._oldPropLabel.text = "当前神话属性";
         this._oldPropLabel.color = 16748800;
         this._oldPropLabel.adjustContent = false;
         this._oldPropLabel.setPosition(_loc3_,8);
         addChild(this._oldPropLabel);
         this._newPropLabel = new MGlowLabel();
         this._newPropLabel.text = "锻造后神话属性";
         this._newPropLabel.color = 16748800;
         this._newPropLabel.adjustContent = false;
         this._newPropLabel.setPosition(_loc3_ + 120,8);
         addChild(this._newPropLabel);
         this._oldDescField = new TextArea2();
         this._oldDescField.hasGlow = true;
         this._oldDescField.leading = 4;
         this._oldDescField.paddingBottom = this._oldDescField.paddingTop = 0;
         this._oldDescField.setPosition(_loc3_,26);
         this._oldDescField.setSize(116,156);
         this._oldDescField.horizontalScrollPolicy = "off";
         this._oldDescField.verticalScrollPolicy = "off";
         addChild(this._oldDescField);
         this._newDescField = new TextArea2();
         this._newDescField.hasGlow = true;
         this._newDescField.leading = 4;
         this._newDescField.paddingBottom = this._newDescField.paddingTop = 0;
         this._newDescField.setPosition(_loc3_ + 120,26);
         this._newDescField.setSize(116,156);
         this._newDescField.horizontalScrollPolicy = "off";
         this._newDescField.verticalScrollPolicy = "off";
         addChild(this._newDescField);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.leading = 4;
         this._descField.paddingBottom = this._descField.paddingTop = 0;
         this._descField.setPosition(_loc3_,UIConfig.CONTENT_GAP);
         this._descField.setSize(244,180);
         this._descField.horizontalScrollPolicy = "off";
         this._descField.verticalScrollPolicy = "off";
         addChild(this._descField);
         _loc1_ = new LineHPicF();
         _loc1_.width = 244;
         _loc1_.x = _loc3_;
         _loc1_.y = this._itemBox.y + this._itemBox.height - 2;
         addChild(_loc1_);
         this._label1 = new MGlowLabel();
         this._label1.text = "神话属性锻造材料";
         this._label1.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 2);
         this._label1.setSize(width - UIConfig.CONTENT_GAP * 2,20);
         this._label1.color = 16748800;
         this._label1.align = "center";
         this._label1.adjustContent = false;
         addChild(this._label1);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label1.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label1.y + this._label1.height + 6);
         this._caiLiaoBox.setSkin(MPane_background);
         addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(false);
         this._caiLiao1.setSize(90,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._caiLiao1.applyGrayFilter(true);
         this._textField = new TextArea2();
         this._textField.visible = false;
         this._textField.setSize(0,0);
         this._caiLiaoBox.addChild(this._textField);
         this._costField = new TextArea2();
         this._costField.hasGlow = true;
         this._costField.setSize(150,18);
         _loc2_ = this._costField.textFormat;
         _loc2_.color = 16777215;
         _loc2_.leading = 0;
         this._costField.textFormat = _loc2_;
         this._costField.setPosition(160,13);
         this._costField.type = TextFieldType.DYNAMIC;
         this._costField.textField.selectable = false;
         this._costField.horizontalScrollPolicy = "off";
         this._costField.verticalScrollPolicy = "off";
         this._caiLiaoBox.addChild(this._costField);
         this._qualityField = new TextArea2();
         this._qualityField.hasGlow = true;
         this._qualityField.setSize(150,18);
         this._qualityField.textFormat = _loc2_;
         this._qualityField.setPosition(160,40);
         this._qualityField.type = TextFieldType.DYNAMIC;
         this._qualityField.textField.selectable = false;
         this._qualityField.horizontalScrollPolicy = "off";
         this._qualityField.verticalScrollPolicy = "off";
         this._caiLiaoBox.addChild(this._qualityField);
         this._successField = new TextArea2();
         this._successField.hasGlow = true;
         this._successField.setSize(150,18);
         this._successField.textFormat = _loc2_;
         this._successField.setPosition(160,67);
         this._successField.type = TextFieldType.DYNAMIC;
         this._successField.textField.selectable = false;
         this._successField.horizontalScrollPolicy = "off";
         this._successField.verticalScrollPolicy = "off";
         this._caiLiaoBox.addChild(this._successField);
         this._normalBtn = new MCheckBoxF();
         this._normalBtn.text = "普通";
         this._normalBtn.textColor = 16773522;
         this._normalBtn.x = 88;
         this._normalBtn.y = 13;
         this._normalBtn.addEventListener(MouseEvent.CLICK,this.clickNormalBtnHandler,false,0,true);
         this._caiLiaoBox.addChild(this._normalBtn);
         this._excellentBtn = new MCheckBoxF();
         this._excellentBtn.text = "精良";
         this._excellentBtn.textColor = 11393254;
         this._excellentBtn.x = 88;
         this._excellentBtn.y = 40;
         this._excellentBtn.addEventListener(MouseEvent.CLICK,this.clickExcellentBtnHandler,false,0,true);
         this._caiLiaoBox.addChild(this._excellentBtn);
         this._perfectBtn = new MCheckBoxF();
         this._perfectBtn.text = "完美";
         this._perfectBtn.textColor = 16763955;
         this._perfectBtn.x = 88;
         this._perfectBtn.y = 67;
         this._perfectBtn.addEventListener(MouseEvent.CLICK,this.clickPerfectBtnHandler,false,0,true);
         this._caiLiaoBox.addChild(this._perfectBtn);
         this._upgradeBtn = BaseUtil.getButton("开始锻造",this.upgradeHandler);
         this._upgradeBtn.isScale9Grid = false;
         this._upgradeBtn.width = UIConfig.btn_width_four;
         this._upgradeBtn.x = (_width - this._upgradeBtn.width) / 2;
         this._upgradeBtn.y = _height - this._upgradeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._upgradeBtn);
         this._leftBtn = BaseUtil.getButton("保存",this.clickLeftBtnHandler);
         this._leftBtn.isScale9Grid = false;
         this._leftBtn.width = UIConfig.btn_width_four;
         this._leftBtn.x = 100;
         this._leftBtn.y = this._upgradeBtn.y;
         addChild(this._leftBtn);
         this._rightBtn = BaseUtil.getButton("取消",this.clickRightBtnHandler);
         this._rightBtn.isScale9Grid = false;
         this._rightBtn.width = UIConfig.btn_width_four;
         this._rightBtn.x = _width - this._rightBtn.width - 100;
         this._rightBtn.y = this._upgradeBtn.y;
         addChild(this._rightBtn);
         this._leftBtn.visible = false;
         this._rightBtn.visible = false;
      }
      
      public function showView() : void
      {
         this.updateView();
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this._isPreview)
         {
            return;
         }
         if(this._itemData)
         {
            if(this._itemBox.itemCell.itemData)
            {
               _loc1_ = this._itemBox.itemCell.itemData.position;
               _loc2_ = this._itemBox.itemCell.itemData.id;
            }
            else
            {
               _loc1_ = this._itemData.position;
               _loc2_ = this._itemData.id;
            }
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as EqpData;
            if(!this._itemData)
            {
               this._itemData = this._itemBox.itemCell.itemData as EqpData;
            }
            if(!this._itemData || _loc2_ > 0 && this._itemData.id != _loc2_)
            {
               this.backItemToEquip();
               return;
            }
         }
         this.drawViewNow();
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         var _loc2_:EqpData = null;
         if(param1)
         {
            _loc2_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(param1.position,0)) as EqpData;
            _loc2_ = _loc2_ ? _loc2_ : param1 as EqpData;
            if(!_loc2_ || !this.canUseMythSystem(_loc2_))
            {
               this.drawViewNow();
               MDialog.showMessageDialog("该装备当前不能进行神话属性锻造",stage);
               return false;
            }
            this._itemData = _loc2_;
            this._isPreview = false;
            this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
            this._upgradeBtn.visible = true;
            this._leftBtn.visible = false;
            this._rightBtn.visible = false;
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            this.drawViewNow();
            return true;
         }
         return false;
      }
      
      public function operationResultHandler(param1:Object) : void
      {
      }
      
      public function showPreviewResult(param1:int, param2:Array, param3:int = 0, param4:int = 0, param5:int = 0, param6:int = 0, param7:int = 0) : void
      {
         if(!this._itemData || this._itemData.position != param1)
         {
            this._itemData = this._itemBox.itemCell.itemData as EqpData;
         }
         if(!this._itemData || this._itemData.position != param1)
         {
            this.updateView();
            return;
         }
         this._previewAttrList = param2;
         this._previewForgeCount = param3;
         this._previewForgeType = param4;
         this._previewSkillId = param5;
         this._previewSkillLevel = param6;
         this._previewWuxing = param7;
         if(param4 > 0)
         {
            this._selectedQuality = param4;
         }
         this._isPreview = false;
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = false;
         this._rightBtn.visible = false;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
         UIConfig.isEnableDrag = false;
         this.updateView();
         this.updateCostView();
      }
      
      public function submitToHandle() : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(!this.canUseMythSystem(this._itemData))
         {
            API.ui.addNotice("该装备当前不能进行神话属性锻造");
            return;
         }
         if(this._selectedQuality <= 0)
         {
            API.ui.addNotice("请先选择普通、精良或完美品质");
            return;
         }
         if(this._caiLiao1.count < MYTH_SYSTEM_ITEM_COUNT)
         {
            API.ui.addNotice(this.getSelectedItemName() + "不足");
            return;
         }
         EquipManager.getInstance().showLoadingBar("神话属性锻造中",this.strengthEquip);
         ProgressView.showProgress(this.parent);
      }
      
      private function upgradeHandler(param1:Event) : void
      {
         this.submitToHandle();
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this.parent);
         if(!this._itemData || !this.canUseMythSystem(this._itemData))
         {
            API.ui.addNotice("该装备当前不能进行神话属性锻造");
            return;
         }
         API.client.requestWashMythAttr(this._itemData.position,this._selectedQuality);
      }
      
      private function canUseMythSystem(param1:EqpData) : Boolean
      {
         if(!param1)
         {
            return false;
         }
         return true;
      }
      
      private function getQualityName(param1:int) : String
      {
         switch(param1)
         {
            case 2:
               return "精良";
            case 3:
               return "完美";
            case 0:
               return "未选择";
            default:
               return "普通";
         }
      }
      
      private function getSelectedItemId() : int
      {
         switch(this._selectedQuality)
         {
            case 2:
               return MYTH_EXCELLENT_ITEM_ID;
            case 3:
               return MYTH_PERFECT_ITEM_ID;
            case 1:
               return MYTH_NORMAL_ITEM_ID;
            default:
               return MYTH_NORMAL_ITEM_ID;
         }
      }
      
      private function getSelectedItemName() : String
      {
         switch(this._selectedQuality)
         {
            case 2:
               return "战灵の魂";
            case 3:
               return "太初の魂";
            case 1:
               return "尘世の魂";
            default:
               return "请选择品质";
         }
      }
      
      private function getCurrentSuccessRate() : int
      {
         var _loc1_:int = this._itemData ? this._itemData.mythForgeCount + 1 : 1;
         switch(_loc1_)
         {
            case 2:
               return 80;
            case 3:
               return 60;
            case 4:
               return 40;
            case 5:
               return 20;
            default:
               return 100;
         }
      }
      
      private function refreshQualityButtons() : void
      {
         if(this._normalBtn)
         {
            this._normalBtn.selected = this._selectedQuality == 1;
         }
         if(this._excellentBtn)
         {
            this._excellentBtn.selected = this._selectedQuality == 2;
         }
         if(this._perfectBtn)
         {
            this._perfectBtn.selected = this._selectedQuality == 3;
         }
      }
      
      private function setSelectedQuality(param1:int) : void
      {
         this._selectedQuality = param1;
         this.drawViewNow();
      }
      
      private function getWuxingName(param1:int) : String
      {
         switch(param1)
         {
            case 1:
               return "水";
            case 2:
               return "风";
            case 3:
               return "火";
            case 4:
               return "土";
            case 5:
               return "雷";
            default:
               return "未定";
         }
      }
      
      private function getMythSkillName(param1:int) : String
      {
         switch(param1)
         {
            case 101:
               return "致命一击";
            case 102:
               return "破甲";
            case 103:
               return "致盲";
            case 104:
               return "噬元";
            case 105:
               return "窒息";
            case 201:
               return "生命封禁";
            case 202:
               return "击晕";
            case 203:
               return "连击";
            case 301:
               return "生命回复";
            case 302:
               return "反伤";
            case 401:
               return "眩晕抵抗";
            case 402:
               return "意志坚定";
            case 501:
               return "职业减伤";
            case 502:
               return "奥义减伤";
            case 503:
               return "世界减伤";
            case 601:
               return "瞬身";
            case 602:
               return "灵动";
            case 701:
               return "暴击之力";
            case 702:
               return "会心一击";
            case 703:
               return "致命一击";
            case 801:
               return "闪避之力";
            case 802:
               return "闪避强化";
            case 901:
               return "吸血";
            case 902:
               return "职业忍术增幅";
            case 903:
               return "职业忍术抵抗";
            case 1001:
               return "世界忍术增幅";
            case 1002:
               return "世界忍术抵抗";
            case 1101:
               return "生之力";
            case 1102:
               return "急救";
            case 1201:
               return "查克拉回复";
            case 1202:
               return "查克拉续航";
            case 1203:
               return "查克拉爆发";
            default:
               return param1 > 0 ? "未识别特技" : "";
         }
      }
      
      private function getCurrentActivationHint(param1:Boolean) : String
      {
         var _loc2_:EqpData = param1 ? this._itemData : this._itemData;
         var _loc3_:int = param1 ? this._previewWuxing : (this._itemData ? this._itemData.mythWuxing : 0);
         if(!_loc2_ || _loc3_ <= 0)
         {
            return "";
         }
         var _loc4_:Object = this.getActivationRule(_loc2_.id);
         if(!_loc4_)
         {
            return "";
         }
         var _loc5_:int = this.getPrevWuxing(_loc3_);
         var _loc6_:EqpData = this.getEquippedByPosition(int(_loc4_.source1));
         var _loc7_:EqpData = this.getEquippedByPosition(int(_loc4_.source2));
         var _loc8_:Boolean = Boolean(_loc6_) && _loc6_.mythWuxing == _loc5_;
         var _loc9_:Boolean = Boolean(_loc7_) && _loc7_.mythWuxing == _loc5_;
         if(_loc8_ || _loc9_)
         {
            return "<font color=\'#ff66cc\'>已激活</font>";
         }
         return "<font color=\'#cccccc\'>未激活：需要五行为【" + this.getWuxingName(_loc5_) + "】的" + _loc4_.name1 + "或" + _loc4_.name2 + "</font>";
      }
      
      private function getEquippedByPosition(param1:int) : EqpData
      {
         var _loc2_:Object = API.dataCenter.getItemBySlot(param1,0);
         return ItemFactory.IItem2ItemData(_loc2_) as EqpData;
      }
      
      private function getPrevWuxing(param1:int) : int
      {
         switch(param1)
         {
            case 1:
               return 5;
            case 2:
               return 1;
            case 3:
               return 2;
            case 4:
               return 3;
            case 5:
               return 4;
            default:
               return 0;
         }
      }
      
      private function getActivationRule(param1:int) : Object
      {
         switch(EquipmentPosition.getItemEquipPosition(param1))
         {
            case EquipmentPosition.EquipA:
               return {
                  "source1":EquipmentPosition.EquipB,
                  "source2":EquipmentPosition.EquipD,
                  "name1":"手套",
                  "name2":"护额"
               };
            case EquipmentPosition.EquipB:
               return {
                  "source1":EquipmentPosition.EquipA,
                  "source2":EquipmentPosition.EquipI,
                  "name1":"武器",
                  "name2":"戒指"
               };
            case EquipmentPosition.EquipC:
               return {
                  "source1":EquipmentPosition.EquipD,
                  "source2":EquipmentPosition.EquipK,
                  "name1":"护额",
                  "name2":"忍包"
               };
            case EquipmentPosition.EquipD:
               return {
                  "source1":EquipmentPosition.EquipC,
                  "source2":EquipmentPosition.EquipG,
                  "name1":"衣服",
                  "name2":"斗笠"
               };
            case EquipmentPosition.EquipE:
               return {
                  "source1":EquipmentPosition.EquipF,
                  "source2":EquipmentPosition.EquipJ,
                  "name1":"靴子",
                  "name2":"手环"
               };
            case EquipmentPosition.EquipF:
               return {
                  "source1":EquipmentPosition.EquipE,
                  "source2":EquipmentPosition.EquipH,
                  "name1":"护腰",
                  "name2":"项链"
               };
            case EquipmentPosition.EquipG:
               return {
                  "source1":EquipmentPosition.EquipC,
                  "source2":EquipmentPosition.EquipD,
                  "name1":"衣服",
                  "name2":"护额"
               };
            case EquipmentPosition.EquipH:
               return {
                  "source1":EquipmentPosition.EquipG,
                  "source2":EquipmentPosition.EquipF,
                  "name1":"斗笠",
                  "name2":"靴子"
               };
            case EquipmentPosition.EquipI:
               return {
                  "source1":EquipmentPosition.EquipJ,
                  "source2":EquipmentPosition.EquipB,
                  "name1":"手环",
                  "name2":"手套"
               };
            case EquipmentPosition.EquipJ:
               return {
                  "source1":EquipmentPosition.EquipI,
                  "source2":EquipmentPosition.EquipE,
                  "name1":"戒指",
                  "name2":"护腰"
               };
            case EquipmentPosition.EquipK:
               return {
                  "source1":EquipmentPosition.EquipL,
                  "source2":EquipmentPosition.EquipC,
                  "name1":"斗篷",
                  "name2":"衣服"
               };
            case EquipmentPosition.EquipL:
               return {
                  "source1":EquipmentPosition.EquipK,
                  "source2":EquipmentPosition.EquipI,
                  "name1":"忍包",
                  "name2":"戒指"
               };
            default:
               return null;
         }
      }
      
      private function getMythPrefixName() : String
      {
         if(!this._itemData)
         {
            return "";
         }
         var _loc1_:Array = this.decodeMythForgeHistory(this._itemData.mythForgeType);
         if(_loc1_.length < 5)
         {
            return "";
         }
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         for each(var _loc4_ in _loc1_)
         {
            if(_loc4_ >= 2)
            {
               _loc2_++;
            }
            if(_loc4_ >= 3)
            {
               _loc3_++;
            }
         }
         if(_loc3_ >= 3)
         {
            return "创世の";
         }
         if(_loc2_ >= 3)
         {
            return "御灵の";
         }
         return "尘世の";
      }
      
      private function getMythStarText(param1:int, param2:int) : String
      {
         var _loc3_:String = "";
         var _loc4_:Array = this.decodeMythForgeHistory(param2);
         if(param1 >= 0 && _loc4_.length > param1)
         {
            _loc4_.splice(0,_loc4_.length - param1);
         }
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length && _loc5_ < 5)
         {
            _loc3_ += _loc4_[_loc5_] >= 3 ? "♦" : (_loc4_[_loc5_] == 2 ? "◆" : "★");
            _loc5_++;
         }
         while(_loc5_ < 5)
         {
            _loc3_ += "☆";
            _loc5_++;
         }
         return _loc3_;
      }
      
      private function createMythStarSprite(param1:int, param2:int = -1) : Sprite
      {
         var _loc3_:Array = this.decodeMythForgeHistory(param1);
         if(param2 >= 0 && _loc3_.length > param2)
         {
            _loc3_.splice(0,_loc3_.length - param2);
         }
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Sprite = null;
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length && _loc6_ < 5)
         {
            if(_loc3_[_loc6_] >= 3)
            {
               _loc5_ = new GoldDiamondIconF();
            }
            else if(_loc3_[_loc6_] == 2)
            {
               _loc5_ = new BlueDiamondIconF();
            }
            else
            {
               _loc5_ = new StarLevelIconF();
            }
            _loc5_.x = _loc6_ * 12;
            _loc5_.y = 0;
            _loc4_.addChild(_loc5_);
            _loc6_++;
         }
         while(_loc6_ < 5)
         {
            _loc5_ = new StarHollowF();
            _loc5_.x = _loc6_ * 12;
            _loc5_.y = 0;
            _loc4_.addChild(_loc5_);
            _loc6_++;
         }
         return _loc4_;
      }
      
      private function clearStarSprites() : void
      {
         if(this._oldStarSprite && this._oldStarSprite.parent)
         {
            this._oldStarSprite.parent.removeChild(this._oldStarSprite);
         }
         if(this._newStarSprite && this._newStarSprite.parent)
         {
            this._newStarSprite.parent.removeChild(this._newStarSprite);
         }
         this._oldStarSprite = null;
         this._newStarSprite = null;
      }
      
      private function decodeMythForgeHistory(param1:int) : Array
      {
         var _loc2_:Array = [];
         while(param1 > 0 && _loc2_.length < 5)
         {
            _loc2_.unshift(param1 % 10);
            param1 /= 10;
         }
         return _loc2_;
      }
      
      private function buildGrowthSummaryHtml(param1:Boolean) : String
      {
         var _loc2_:Array = param1 ? this._previewAttrList : (this._itemData && this._itemData.mythAttrList ? this._itemData.mythAttrList.concat() : []);
         var _loc3_:int = param1 ? this._previewForgeCount : (this._itemData ? this._itemData.mythForgeCount : 0);
         var _loc4_:int = param1 ? this._previewForgeType : (this._itemData ? this._itemData.mythForgeType : 0);
         var _loc5_:int = param1 ? this._previewSkillId : (this._itemData ? this._itemData.mythSkillId : 0);
         var _loc6_:int = param1 ? this._previewSkillLevel : (this._itemData ? this._itemData.mythSkillLevel : 0);
         var _loc7_:int = param1 ? this._previewWuxing : (this._itemData ? this._itemData.mythWuxing : 0);
         var _loc8_:String = "<font color=\'#ffffff\'>锻造次数：</font><font color=\'#00ff00\'>" + _loc3_ + "/5</font><br/>";
         if(_loc5_ > 0)
         {
            _loc8_ += "<font color=\'#ffffff\'>特技：</font><font color=\'#00ff00\'>" + this.getMythSkillName(_loc5_) + " Lv." + _loc6_ + "</font><br/>";
         }
         if(_loc7_ > 0)
         {
            _loc8_ += "<font color=\'#ffffff\'>五行：</font><font color=\'#00ff00\'>" + this.getWuxingName(_loc7_) + "</font><br/>";
         }
         return _loc8_ + this.buildMythAttrHtml(_loc2_);
      }
      
      private function buildPreviewGrowthHtml() : String
      {
         var _loc1_:String = "<font color=\'#ffffff\'>锻造次数：</font><font color=\'#00ff00\'>" + this._previewForgeCount + "/5</font><br/>";
         if(this._previewSkillId > 0)
         {
            _loc1_ += "<font color=\'#ffffff\'>特技：</font><font color=\'#00ff00\'>" + this.getMythSkillName(this._previewSkillId) + " Lv." + this._previewSkillLevel + "</font><br/>";
         }
         if(this._previewWuxing > 0)
         {
            _loc1_ += "<font color=\'#ffffff\'>五行：</font><font color=\'#00ff00\'>" + this.getWuxingName(this._previewWuxing) + "</font><br/>";
            _loc1_ += this.getCurrentActivationHint(true) + "<br/>";
         }
         return _loc1_ + ("<font color=\'#ffcc66\'>本次新属性：</font><br/>" + this.buildPreviewLineHtml());
      }
      
      private function clickNormalBtnHandler(param1:Event) : void
      {
         this.setSelectedQuality(1);
      }
      
      private function clickExcellentBtnHandler(param1:Event) : void
      {
         this.setSelectedQuality(2);
      }
      
      private function clickPerfectBtnHandler(param1:Event) : void
      {
         this.setSelectedQuality(3);
      }
      
      private function clickLeftBtnHandler(param1:Event) : void
      {
         if(!this._itemData)
         {
            return;
         }
         this._isPreview = false;
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = false;
         this._rightBtn.visible = false;
         API.client.requestSelectMythAttr(this._itemData.position,true);
      }
      
      private function clickRightBtnHandler(param1:Event) : void
      {
         if(!this._itemData)
         {
            return;
         }
         this._isPreview = false;
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = false;
         this._rightBtn.visible = false;
         API.client.requestSelectMythAttr(this._itemData.position,false);
         this.drawCurrentView();
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = this._itemBox.dropBtn;
         if(_loc2_.text == CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1])
         {
            this.backItemToEquip();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("UpShelfCursor");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.validateItem;
         }
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._isPreview = false;
         this._previewAttrList = null;
         this._selectedQuality = 0;
         this._previewForgeCount = 0;
         this._previewForgeType = 0;
         this._previewSkillId = 0;
         this._previewSkillLevel = 0;
         this._previewWuxing = 0;
         this.clearStarSprites();
         this._upgradeBtn.visible = true;
         this._leftBtn.visible = false;
         this._rightBtn.visible = false;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.itemCell.itemData = null;
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
         this.showIntro();
         this.updateCostView();
      }
   }
}

