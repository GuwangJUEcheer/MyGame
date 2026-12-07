package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipAptitudeType;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipPropResetPanel extends MUIComponent implements IEquipWindow
   {
      
      private var _checkBox:MCheckBox;
      
      private var _comboBoxLabel:MLabel;
      
      private var _propBox:MUIComponent;
      
      private var _configInfo:Object;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _itemData:EqpData;
      
      private var _upgradeBtn:MButton3;
      
      private var _comboBox:MComboBox;
      
      private var _textField:TextArea2;
      
      private var _propLabel:MLabel;
      
      private var _label1:MLabel;
      
      private var _descField:TextArea2;
      
      private var _itemBox:ItemDropBox;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _caiLiao2:ItemCaiLiaoBox;
      
      public function EquipPropResetPanel()
      {
         super();
      }
      
      private function getBaseAttrName(param1:int) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         this._comboBox.enabled = this._checkBox.selected;
         this.updateXingYunRatio();
         this.updateUserCfg();
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._caiLiao1.itemCell.label = " ";
         this._propLabel.visible = this._propBox.visible = false;
         this._upgradeBtn.visible = true;
         this._descField.visible = true;
         this._propBox.removeAllChildren();
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
         this._caiLiao2.applyGrayFilter();
      }
      
      private function drawPropView(param1:Array) : void
      {
         var _loc5_:uint = 0;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc8_:String = null;
         var _loc9_:FormItem2 = null;
         this._propBox.removeAllChildren();
         this._propLabel.visible = this._propBox.visible = true;
         this._descField.visible = false;
         var _loc2_:int = param1 ? int(param1.length) : 0;
         var _loc3_:Number = 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = 16711680;
            _loc6_ = "";
            _loc7_ = param1[_loc4_];
            _loc8_ = this.getBaseAttrName(_loc7_.subAttrType);
            _loc9_ = BaseUtil.getFormItem(_loc8_,[16777215,16777215],[70,45],true);
            _loc9_.titleLabel.align = "right";
            _loc9_.contentText = "" + _loc7_.subArrtValue;
            _loc9_.x = 0;
            _loc9_.y = _loc3_;
            this._propBox.addChild(_loc9_);
            _loc3_ += 20;
            _loc4_++;
         }
      }
      
      private function drawViewNow() : void
      {
         this._itemBox.itemCell.itemData = this._itemData;
         this._configInfo = this.getPropRestCfg();
         this._caiLiao1.itemCell.label = this._configInfo.needItemCnt + "";
         if(this._itemData)
         {
            this.drawPropView(this._itemData.plusAttrList);
         }
         this.updateXingYunRatio();
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         this._caiLiao2.itemCell.label = API.dataCenter.isBagExistItem(this._caiLiao2.itemCell.itemData.id) + "";
         if(this._itemData)
         {
            _loc1_ = this._itemData.position;
            _loc2_ = this._itemData.id;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as EqpData;
            if(!this._itemData || this._itemData.id != _loc2_)
            {
               this.backItemToEquip();
               return;
            }
         }
         this.drawViewNow();
      }
      
      private function updateUserCfg() : void
      {
         UIConfig.userCfg.eqipApt.useXingYunFu = this._checkBox.selected;
         UIConfig.userCfg.eqipApt.count = this._comboBox.selectedIndex;
      }
      
      private function validateXinYunJing() : Boolean
      {
         if(this._checkBox.selected && int(this._comboBox.value) > this._caiLiao2.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.helpItemId)));
            return false;
         }
         return true;
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         setSize(350,349);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         addChild(this._itemBox);
         addChild(this._itemBox);
         this._propLabel = BaseUtil.getLabel(LangUtil.get("EQUIP_PROP_RESET_PANEL_LABEL"));
         this._propLabel.adjustContent = false;
         this._propLabel.width = 230;
         this._propLabel.setPosition(this._itemBox.x + this._itemBox.width + 20,20);
         addChild(this._propLabel);
         this._propBox = new MUIComponent();
         this._propBox.setPosition(this._itemBox.x + this._itemBox.width,this._propLabel.y + this._propLabel.height + 3);
         this._propBox.setSize(244,127);
         addChild(this._propBox);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.leading = 4;
         this._descField.paddingV = 0;
         this._descField.setPosition(this._propBox.x + 3,UIConfig.CONTENT_GAP);
         this._descField.setSize(244,175);
         addChild(this._descField);
         _loc1_ = new LineHPicF();
         _loc1_.width = this._propBox.width - UIConfig.CONTENT_GAP;
         _loc1_.x = this._propBox.x + UIConfig.CONTENT_GAP;
         _loc1_.y = this._itemBox.y + this._itemBox.height - 2;
         addChild(_loc1_);
         this._label1 = BaseUtil.getLabel("",16748800);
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
         this._caiLiao1.setSize(60,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._caiLiao1.applyGrayFilter(true);
         this._caiLiao2 = new ItemCaiLiaoBox(true);
         this._caiLiao2.setPosition(this._caiLiao1.x + this._caiLiao1.width + 5,UIConfig.BORDER_GAP);
         this._caiLiao2.setSize(50,64);
         this._caiLiaoBox.addChild(this._caiLiao2);
         this._caiLiao2.applyGrayFilter(true);
         this._checkBox = new MCheckBoxF();
         this._checkBox.text = " ";
         this._checkBox.x = this._caiLiao2.x + this._caiLiao2.width + 10;
         this._checkBox.y = 61;
         this._checkBox.isScale9Grid = false;
         this._checkBox.width = 98;
         this._checkBox.textColor = 16777215;
         this._checkBox.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._checkBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler,false,0,true);
         this._comboBox = new MComboBox();
         this._comboBox.width = 45;
         this._comboBox.y = 59;
         this._comboBox.x = this._checkBox.x + 98;
         this._comboBox.enabled = false;
         this._comboBox.addEventListener(Event.CHANGE,this.comboBoxChangeHandler,false,0,true);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(240,60);
         var _loc2_:TextFormat = this._textField.textFormat;
         _loc2_.color = 16777215;
         _loc2_.leading = 4;
         this._textField.textFormat = _loc2_;
         this._textField.setPosition(this._checkBox.x + 20,15);
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._comboBoxLabel = new MGlowLabel();
         this._comboBoxLabel.color = 16777215;
         this._comboBoxLabel.setPosition(this._comboBox.x + this._comboBox.width,this._checkBox.y);
         this._comboBoxLabel.adjustContent = false;
         this._comboBoxLabel.width = 56;
         this._caiLiaoBox.addChild(this._textField);
         this._caiLiaoBox.addChild(this._comboBoxLabel);
         this._caiLiaoBox.addChild(this._checkBox);
         this._caiLiaoBox.addChild(this._comboBox);
         this._upgradeBtn = BaseUtil.getButton(CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[1],this.upgradeHandler);
         this._upgradeBtn.isScale9Grid = false;
         this._upgradeBtn.width = UIConfig.btn_width_four;
         this._upgradeBtn.x = (_width - this._upgradeBtn.width) / 2;
         this._upgradeBtn.y = _height - this._upgradeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._upgradeBtn);
      }
      
      private function upgradeHandler(param1:Event) : void
      {
         this.submitToHandle();
      }
      
      private function comboBoxChangeHandler(param1:Event) : void
      {
         if(this._checkBox.selected)
         {
            this.updateXingYunRatio();
            this.updateUserCfg();
         }
      }
      
      public function submitToHandle() : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(this._itemData.crashTime > 0)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]));
            return;
         }
         if(this._configInfo.needMoney > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         if(this._configInfo.needItemCnt > this._caiLiao1.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.needItemId)));
            return;
         }
         if(!this.validateXinYunJing())
         {
            return;
         }
         EquipManager.getInstance().showLoadingBar(CN.RESET_LOAGING_NAME,this.strengthEquip);
         ProgressView.showProgress(this.parent);
      }
      
      public function showView() : void
      {
         this._propLabel.visible = this._propBox.visible = false;
         this._descField.visible = true;
         this._itemBox.itemCell.itemData = this._itemData;
         this._comboBox.dataProvider = new DataProvider([1,2,3,4,5,6,7,8,9]);
         this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[1];
         this._comboBox.enabled = this._checkBox.selected = UIConfig.userCfg.eqipApt.useXingYunFu;
         this._comboBox.selectedIndex = UIConfig.userCfg.eqipApt.count;
         this._configInfo = this.getPropRestCfg();
         if(!this._configInfo)
         {
            return;
         }
         var _loc1_:String = StringTool.getItemString(this._configInfo.needItemId);
         var _loc2_:String = StringTool.getItemString(this._configInfo.helpItemId);
         this._descField.htmlText = String(CN.EQUIP_STRENGTH_DESC_TEMPLATE_5[0]).replace(CN.REPLACE_FLAG,_loc1_) + "\r" + String(CN.EQUIP_STRENGTH_DESC_TEMPLATE_5[1]).replace(CN.REPLACE_FLAG,_loc2_);
         this._label1.text = CN.EQUIP_STRENGTH_DESC_TEMPLATE_5[2];
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         this._caiLiao1.itemCell.label = this._configInfo.needItemCnt + "";
         this._caiLiao1.label.text = _loc1_;
         this._caiLiao2.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.helpItemId);
         this._caiLiao2.itemCell.label = API.dataCenter.isBagExistItem(this._caiLiao2.itemCell.itemData.id) + "";
         this._caiLiao2.label.text = _loc2_;
         this._comboBoxLabel.text = CN.replaceString(LangUtil.get("COMMON_GE"),_loc2_);
         this.updateXingYunRatio();
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = this._itemBox.dropBtn;
         if(_loc2_.text == CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1])
         {
            this.backItemToEquip();
            this.updateXingYunRatio();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("UpShelfCursor");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.validateItem;
         }
      }
      
      public function operationResultHandler(param1:Object) : void
      {
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if(ItemType.isItemADaZaoZhuangBei(param1.id))
            {
               if(ItemType.isItemAShiZhuang(param1.id))
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_7[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_7[1]),stage);
                  return false;
               }
               if(ItemFactory.isItemAYuLian(param1.id))
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_7[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_7[2]),stage);
                  return false;
               }
               if(ItemFactory.isItemAHuiZhang(param1.id))
               {
                  MDialog.showMessageDialog(LangUtil.get("HUIZHANG_STRENGTH_FAIL_PROMPT"),stage);
                  return false;
               }
               if(param1.crashTime > 0)
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]),stage);
                  return false;
               }
               this._itemData = param1 as EqpData;
               this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               this.drawViewNow();
               return true;
            }
            MDialog.showMessageDialog(CN.EQUIP_STRENGTH_FAIL_PROMPT_1,stage);
         }
         return false;
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc1_:String = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = _loc1_.replace("￥",this._configInfo.needMoney < API.dataCenter.cocoNuts ? this._configInfo.needMoney : "<font color=\'#ff0000\'>" + this._configInfo.needMoney + "</font>");
            _loc2_ = this._checkBox.selected ? int(this._configInfo.prob + int(this._comboBox.value) * UIConfig.xingYunJingRatio) : int(this._configInfo.prob);
            _loc3_ = _loc2_ + "";
            _loc1_ = _loc1_.replace("$",_loc3_);
            if(this._caiLiao1.count >= this._configInfo.needItemCnt)
            {
               this._caiLiao1.applyGrayFilter(false);
            }
            else
            {
               this._caiLiao1.applyGrayFilter(true);
            }
            this._caiLiao2.hasItem();
         }
         else
         {
            _loc1_ = _loc1_.replace("￥",0);
            _loc1_ = _loc1_.replace("$",0);
         }
         this._textField.htmlText = _loc1_;
      }
      
      private function getPropRestCfg() : Object
      {
         var _loc1_:Object = StringTool.getResetEquipPropConfig();
         if(_loc1_)
         {
         }
         var _loc2_:int = this._itemData ? this._itemData.aptitude : 1;
         _loc2_ = _loc2_ == EquipAptitudeType.ORANGE ? EquipAptitudeType.PURPLE : _loc2_;
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc1_,"apt" + _loc2_);
         if(_loc3_)
         {
            _loc1_.needItemCnt = _loc3_.needItemCnt;
            _loc1_.needMoney = _loc3_.needMoney;
            _loc1_.prob = _loc3_.prob;
         }
         return _loc1_;
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this.parent);
         API.ui.requestChangeAptitude(this._itemData.position,this._checkBox.selected ? int(this._comboBox.value) : 0);
      }
   }
}

