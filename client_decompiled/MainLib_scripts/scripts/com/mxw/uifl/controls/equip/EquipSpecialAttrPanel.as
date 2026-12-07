package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipSpecialAttrPanel extends MUIComponent implements IEquipWindow
   {
      
      private static const WASH_GOLD_COST:int = 1000000;
      
      private var _itemBox:ItemDropBox;
      
      private var _itemData:EqpData;
      
      private var _oldPropLabel:MLabel;
      
      private var _newPropLabel:MLabel;
      
      private var _oldDescField:TextArea2;
      
      private var _newDescField:TextArea2;
      
      private var _descField:TextArea2;
      
      private var _introBox:VBox;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _label1:MLabel;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _textField:TextArea2;
      
      private var _upgradeBtn:MButton3;
      
      private var _leftBtn:MButton3;
      
      private var _rightBtn:MButton3;
      
      private var _isPreview:Boolean;
      
      private var _previewAttrList:Array;
      
      private var _previewSpecialLevel:int;
      
      private var _previewSpecialEffectType:int;
      
      private var _previewAfterimageFlag:int;
      
      public function EquipSpecialAttrPanel()
      {
         super();
      }
      
      private function getBaseAttrName(param1:int) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      private function isTransformCardById(param1:int) : Boolean
      {
         return param1 / 10000 == 121 || param1 / 10000 == 205;
      }
      
      private function getSpecialEffectDesc(param1:int) : String
      {
         if(param1 == 1)
         {
            return "攻击时回复自身2%血量";
         }
         if(param1 == 2)
         {
            return "2%概率提升10%防御5秒";
         }
         if(param1 == 3)
         {
            return "2%概率提升10%攻击5秒";
         }
         return "";
      }
      
      private function buildSpecialAttrHtml(param1:Array, param2:int, param3:int, param4:int) : String
      {
         var _loc7_:Object = null;
         var _loc8_:String = null;
         var _loc5_:String = "";
         var _loc6_:int = 0;
         if((!param1 || param1.length == 0) && param3 <= 0 && param4 <= 0)
         {
            return "<br/><br/><br/><font color=\'#ffffff\'>无特性属性</font>";
         }
         if(param1)
         {
            for each(_loc7_ in param1)
            {
               _loc8_ = this.getBaseAttrName(_loc7_.subAttrType);
               if(!_loc8_ || _loc8_ == "undefined")
               {
                  _loc8_ = "属性" + _loc7_.subAttrType;
               }
               _loc5_ += "<font color=\'#ffffff\'>" + _loc8_ + "：</font><font color=\'#00ff00\'>+" + _loc7_.subArrtValue;
               if((this.isTransformCardById(param2) && _loc6_ < 4 || !this.isTransformCardById(param2) && _loc6_ < 3) && _loc7_.subArrtValue > 0)
               {
                  _loc5_ += "%";
               }
               _loc5_ += "</font><br/>";
               _loc6_++;
            }
         }
         _loc8_ = this.getSpecialEffectDesc(param3);
         if(_loc8_ != "")
         {
            _loc5_ += "<font color=\'#ff9100\'>传说特性：</font><font color=\'#ffffff\'>" + _loc8_ + "</font><br/>";
         }
         if(param4 > 0)
         {
            _loc5_ += "<font color=\'#ff9100\'>残影显现!(特殊效果)</font><br/>";
         }
         return _loc5_ == "" ? "<br/><br/><br/><font color=\'#ffffff\'>无特性属性</font>" : _loc5_;
      }
      
      private function showIntro() : void
      {
         this._oldPropLabel.visible = false;
         this._newPropLabel.visible = false;
         this._oldDescField.visible = false;
         this._newDescField.visible = false;
         this._descField.visible = false;
         this._introBox.visible = true;
         this._introBox.verticalGap = 2;
         this._descTextField.setSize(244,96);
         this._attentionTextField.setSize(244,72);
         this._descTextField.setText("<font color=\'#ff9100\'>特性属性说明：</font><br/>1：角色装备、宠物装备需橙装才可洗练特性属性<br/>2：洗练后可自主选择保存或取消<br/>3：洗练消耗1个特性洗练石，成功率100%");
         this._attentionTextField.setText("<font color=\'#ff9100\'>注意：</font><br/><font color=\'#ffffff\'>前3条为百分比词条，范围1%-5%。<br/>后3条为固定值词条，数值按洗练配置生成。<br/>变身卡不受橙装品质限制。</font>");
      }
      
      private function drawCurrentView() : void
      {
         if(!this._itemData)
         {
            this.showIntro();
            return;
         }
         this._oldPropLabel.visible = true;
         this._oldPropLabel.width = 244;
         this._newPropLabel.visible = false;
         this._introBox.visible = false;
         this._oldDescField.visible = true;
         this._newDescField.visible = false;
         this._descField.visible = false;
         this._oldDescField.setPosition(this._itemBox.x + this._itemBox.width + 6,40);
         this._oldDescField.setSize(244,145);
         this._oldDescField.width = 244;
         this._oldDescField.htmlText = this.buildSpecialAttrHtml(this._itemData.specialAttrList ? this._itemData.specialAttrList.concat() : [],this._itemData.itemId,this._itemData.specialEffectType,this._itemData.afterimageFlag);
      }
      
      private function drawPreviewView() : void
      {
         this._oldPropLabel.visible = true;
         this._newPropLabel.visible = true;
         this._introBox.visible = false;
         this._oldPropLabel.width = 116;
         this._newPropLabel.width = 116;
         this._oldDescField.visible = true;
         this._newDescField.visible = true;
         this._descField.visible = false;
         this._oldDescField.setPosition(this._itemBox.x + this._itemBox.width + 6,40);
         this._newDescField.setPosition(this._itemBox.x + this._itemBox.width + 126,40);
         this._oldDescField.setSize(116,145);
         this._newDescField.setSize(116,145);
         this._oldDescField.width = 116;
         this._newDescField.width = 116;
         this._oldDescField.htmlText = this.buildSpecialAttrHtml(this._itemData.specialAttrList ? this._itemData.specialAttrList.concat() : [],this._itemData.itemId,this._itemData.specialEffectType,this._itemData.afterimageFlag);
         this._newDescField.htmlText = this.buildSpecialAttrHtml(this._previewAttrList ? this._previewAttrList.concat() : [],this._itemData.itemId,this._previewSpecialEffectType,this._previewAfterimageFlag);
      }
      
      private function drawViewNow() : void
      {
         this._itemBox.itemCell.itemData = this._itemData;
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(16000181);
         this._caiLiao1.itemCell.label = "1";
         this._caiLiao1.label.text = "特性洗练石";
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
         var _loc1_:String = API.dataCenter.cocoNuts >= WASH_GOLD_COST ? WASH_GOLD_COST : "<font color=\'#ff0000\'>" + WASH_GOLD_COST + "</font>";
         this._textField.htmlText = "消耗金币：<font color=\'#00ff00\'>" + _loc1_ + "</font><br/>成功率：<font color=\'#00ff00\'>100%</font><br/>材料数量：<font color=\'#00ff00\'>1</font>";
         this._caiLiao1.hasItem();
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
         this._introBox.verticalGap = 12;
         this._descTextField = new EquipLineTextArea();
         this._introBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._introBox.addContentChild(this._attentionTextField);
         this._introBox.horizontalScrollPolicy = this._introBox.verticalScrollPolicy = "off";
         addChild(this._introBox);
         this._descTextField.setSize(244,76);
         this._attentionTextField.setSize(244,94);
         this._oldPropLabel = BaseUtil.getLabel("当前特性属性 ⚡",16773120);
         this._oldPropLabel.adjustContent = false;
         this._oldPropLabel.setPosition(_loc3_,20);
         addChild(this._oldPropLabel);
         this._newPropLabel = BaseUtil.getLabel("洗练后特性属性 ⚡",16773120);
         this._newPropLabel.adjustContent = false;
         this._newPropLabel.setPosition(_loc3_ + 120,20);
         addChild(this._newPropLabel);
         this._oldDescField = new TextArea2();
         this._oldDescField.hasGlow = true;
         this._oldDescField.leading = 4;
         this._oldDescField.paddingBottom = this._oldDescField.paddingTop = 0;
         this._oldDescField.setPosition(_loc3_,40);
         this._oldDescField.setSize(116,145);
         this._oldDescField.horizontalScrollPolicy = "off";
         this._oldDescField.verticalScrollPolicy = "off";
         addChild(this._oldDescField);
         this._newDescField = new TextArea2();
         this._newDescField.hasGlow = true;
         this._newDescField.leading = 4;
         this._newDescField.paddingBottom = this._newDescField.paddingTop = 0;
         this._newDescField.setPosition(_loc3_ + 120,40);
         this._newDescField.setSize(116,145);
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
         this._label1 = BaseUtil.getLabel("特性洗练消耗",16748800);
         this._label1.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 4);
         this._label1.setSize(width - UIConfig.CONTENT_GAP * 2,20);
         this._label1.align = "center";
         this._label1.adjustContent = false;
         addChild(this._label1);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label1.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label1.y + this._label1.height + 4);
         this._caiLiaoBox.setSkin(MPane_background);
         addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(true);
         this._caiLiao1.setSize(120,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._caiLiao1.applyGrayFilter(true);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(240,60);
         _loc2_ = this._textField.textFormat;
         _loc2_.color = 16777215;
         _loc2_.leading = 4;
         this._textField.textFormat = _loc2_;
         this._textField.setPosition(140,23);
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._caiLiaoBox.addChild(this._textField);
         this._upgradeBtn = BaseUtil.getButton("开始洗练",this.upgradeHandler);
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
         var _loc2_:int = 0;
         var _loc3_:EqpData = null;
         if(param1 && ItemType.isItemADaZaoZhuangBei(param1.id))
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(param1.id);
            _loc3_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(param1.position,0)) as EqpData;
            this._itemData = _loc3_ ? _loc3_ : param1 as EqpData;
            if(this.isTransformCardById(param1.id) && param1.expiration > 0)
            {
               MDialog.showMessageDialog("有期限的变身卡无法进行特性洗练",stage);
               return false;
            }
            if(_loc2_ != EquipmentPosition.EquipSZ && _loc2_ != EquipmentPosition.PetE && this._itemData && this._itemData.aptitude < 5)
            {
               MDialog.showMessageDialog("只有橙色装备才可进行特性洗练",stage);
               return false;
            }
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
         MDialog.showMessageDialog("只有橙色装备和变身卡可以洗练特性属性",stage);
         return false;
      }
      
      public function operationResultHandler(param1:Object) : void
      {
         if(param1 && param1.length == 1 && param1[0] is Array)
         {
            param1 = param1[0];
         }
         if(!param1 || param1.length < 5)
         {
            this.updateView();
            return;
         }
         this.showPreviewResult(int(param1[0]),param1[1] as Array,int(param1[2]),int(param1[3]),int(param1[4]));
      }
      
      public function showPreviewResult(param1:int, param2:Array, param3:int, param4:int, param5:int) : void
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
         this._previewSpecialLevel = param3;
         this._previewSpecialEffectType = param4;
         this._previewAfterimageFlag = param5;
         this._isPreview = true;
         this._upgradeBtn.visible = false;
         this._leftBtn.visible = true;
         this._rightBtn.visible = true;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
         UIConfig.isEnableDrag = false;
         this.drawPreviewView();
         this.updateCostView();
      }
      
      public function submitToHandle() : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(API.dataCenter.cocoNuts < WASH_GOLD_COST)
         {
            API.ui.addNotice("金币不足");
            return;
         }
         if(this._caiLiao1.count < 1)
         {
            API.ui.addNotice("特性洗练石不足");
            return;
         }
         EquipManager.getInstance().showLoadingBar("特性洗练中",this.strengthEquip);
         ProgressView.showProgress(this.parent);
      }
      
      private function upgradeHandler(param1:Event) : void
      {
         this.submitToHandle();
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this.parent);
         API.client.requestWashSpecialAttr(this._itemData.position);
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
         API.client.requestSelectSpecialAttr(this._itemData.position,true);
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
         API.client.requestSelectSpecialAttr(this._itemData.position,false);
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
         this._previewSpecialLevel = 0;
         this._previewSpecialEffectType = 0;
         this._previewAfterimageFlag = 0;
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

