package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.HuoDongInfo;
   import com.mxw.data.huodong.HuoDongType;
   import com.mxw.uifl.base.controls.HBox;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import fl.data.DataProvider;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipUpgradeWindow extends MUIComponent
   {
      
      private var _fu1:ItemCaiLiaoBox;
      
      private var _fuBox:HBox;
      
      private var _fu4:ItemCaiLiaoBox;
      
      private var _itemDropBox:ItemDropBox;
      
      private var _itemData:EqpData;
      
      private var _xinYunField:TextArea2;
      
      private var _comboBoxLabel:MLabel;
      
      private var _isMax:Boolean;
      
      private var _huoDongList:Array;
      
      private var _fuDescTextField:EquipLineTextArea;
      
      private var _resultBox:MUIComponent;
      
      private var _resultTextField:TextArea2;
      
      private var _configInfo:Object;
      
      private var _checkBox3:MCheckBox;
      
      private var _comboBox:MComboBox;
      
      private var _descTextField:EquipLineTextArea;
      
      public function EquipUpgradeWindow()
      {
         super();
      }
      
      public function showView() : void
      {
         this.backItemToEquip();
         this.updateView();
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(!param1)
         {
            return false;
         }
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
            if(EqpData(param1).nextId == 0)
            {
               MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_11[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_11[1]),stage);
               return false;
            }
            this._itemData = param1 as EqpData;
            API.client.requestHuoDong_activeList();
            this._itemDropBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            this.updateView();
            return true;
         }
         MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_4[1]),stage);
         return false;
      }
      
      public function updateView(param1:Event = null) : void
      {
         var _loc5_:ItemData = null;
         this._descTextField.setText(CN.EQUIP_UPGRADE_DESCS[0]);
         this._comboBox.enabled = this._checkBox3.selected = UIConfig.userCfg.equipJie.useXingYunFu;
         this._comboBox.selectedIndex = UIConfig.userCfg.equipJie.count;
         this._configInfo = StringTool.getStageUpEquipConfig(this._itemData ? int(EqpData(this._itemData).stage + 1) : 2);
         this._itemDropBox.itemCell.itemData = this._itemData;
         if(this._configInfo)
         {
            this._isMax = false;
            _loc5_ = this._itemData ? ItemFactory.getEquipUpgradeItemData(this._itemData as EqpData) : null;
            this._itemDropBox.resultCell.itemData = _loc5_;
         }
         else
         {
            this._isMax = true;
            this._itemDropBox.resultCell.itemData = null;
            this._configInfo = StringTool.getStageUpEquipConfig(this._itemData ? EqpData(this._itemData).stage : 2);
         }
         var _loc2_:ItemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         var _loc3_:ItemData = ItemFactory.createSingleItem(this._configInfo.helpItemId);
         this._fu1.itemCell.itemData = _loc2_;
         this._fu4.itemCell.itemData = _loc3_;
         this._fu1.label.text = StringTool.getItemString(this._configInfo.needItemId);
         this._fu4.label.text = StringTool.getItemString(this._configInfo.helpItemId);
         this._fu4.itemCell.label = this._fu4.count + "";
         this._comboBoxLabel.text = CN.replaceString(LangUtil.get("COMMON_GE"),this._fu4.label.text);
         var _loc4_:String = String(CN.EQUIP_UPGRADE_CAILIAO_DESCS[0]).replace("1",this._fu1.label.text);
         _loc4_ = _loc4_.replace("4",this._fu4.label.text);
         this._fuDescTextField.setText(_loc4_);
         this.updateXingYunRatio();
      }
      
      public function init() : void
      {
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descTextField.setSize(_width - UIConfig.CONTENT_GAP * 2,58);
         addChild(this._descTextField);
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemDropBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemDropBox.x = UIConfig.CONTENT_GAP;
         this._itemDropBox.y = 69;
         this._itemDropBox.setSize(83,241);
         addChild(this._itemDropBox);
         this._fuBox = new HBox();
         this._fuBox.verticalScrollPolicy = this._fuBox.horizontalScrollPolicy = "off";
         this._fuBox.horizontalGap = 0;
         this._fuBox.setPosition(this._itemDropBox.x + this._itemDropBox.width + 4,this._itemDropBox.y);
         this._fuBox.setSize(220,92);
         addChild(this._fuBox);
         this._fu1 = new ItemCaiLiaoBox(true);
         this._fu1.setSize(60,88);
         this._fuBox.addContentChild(this._fu1);
         this._fu4 = new ItemCaiLiaoBox(true);
         this._fu4.setSize(60,88);
         this._fuBox.addContentChild(this._fu4);
         this._fuBox.invalidateLayout();
         this._xinYunField = new TextArea2(UIConfig.UI_ORANGE);
         this._xinYunField.hasGlow = true;
         this._xinYunField.setPosition(this._fuBox.x + 116,this._fuBox.y + 17);
         this._xinYunField.setSize(145,50);
         this._xinYunField.leading = 4;
         addChild(this._xinYunField);
         this._xinYunField.text = LangUtil.get("EQUIPUPGRAFEWINDOW_XIN_FUN_DESC");
         this._fuDescTextField = new EquipLineTextArea(16748800);
         this._fuDescTextField.setPosition(this._fuBox.x,this._fuBox.y + this._fuBox.height - 2);
         this._fuDescTextField.setSize(_width - this._itemDropBox.x - this._itemDropBox.width - 10,77);
         addChild(this._fuDescTextField);
         this._fuDescTextField.line.visible = false;
         this._resultBox = new MUIComponent();
         this._resultBox.setPosition(this._fuBox.x,this._fuDescTextField.y + 80);
         this._resultBox.setSize(this._fuDescTextField.width,70);
         this._resultBox.setSkin(MPane_background);
         addChild(this._resultBox);
         this._checkBox3 = new MCheckBoxF();
         this._checkBox3.isScale9Grid = false;
         this._checkBox3.width = 98;
         this._checkBox3.textColor = 16777215;
         this._checkBox3.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._checkBox3.x = 4;
         this._checkBox3.y = 46;
         this._checkBox3.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler,false,0,true);
         this._comboBox = new MComboBox();
         this._comboBox.width = 45;
         this._comboBox.y = 44;
         this._comboBox.x = this._checkBox3.x + 98;
         this._comboBox.dataProvider = new DataProvider([1,2,3,4,5,6,7,8,9]);
         this._comboBox.enabled = false;
         this._resultTextField = new TextArea2();
         this._resultTextField.setSize(165,60);
         var _loc1_:TextFormat = this._resultTextField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.leading = 4;
         this._resultTextField.textFormat = _loc1_;
         this._resultTextField.hasGlow = true;
         this._resultTextField.setPosition(2,2);
         this._resultTextField.type = TextFieldType.DYNAMIC;
         this._resultTextField.textField.selectable = false;
         this._comboBoxLabel = new MGlowLabel();
         this._comboBoxLabel.color = 16777215;
         this._comboBoxLabel.setPosition(this._comboBox.x + this._comboBox.width,this._checkBox3.y);
         this._comboBoxLabel.adjustContent = false;
         this._comboBoxLabel.width = 56;
         this._resultBox.addChild(this._resultTextField);
         this._resultBox.addChild(this._checkBox3);
         this._resultBox.addChild(this._comboBoxLabel);
         this._resultBox.addChild(this._comboBox);
         this._comboBox.addEventListener(Event.CHANGE,this.comboBoxChangeHandler,false,0,true);
         this.showView();
      }
      
      private function validateXinYunJing() : Boolean
      {
         if(this._checkBox3.selected && int(this._comboBox.value) > this._fu4.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.helpItemId)));
            return false;
         }
         return true;
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         var _loc2_:MCheckBox = param1.currentTarget as MCheckBox;
         if(_loc2_ == this._checkBox3)
         {
            this._comboBox.enabled = this._checkBox3.selected;
            this.updateXingYunRatio();
         }
         this.updateUserCfg();
      }
      
      private function clickDropBtnHandler(param1:Event) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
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
      
      private function updateUserCfg() : void
      {
         UIConfig.userCfg.equipJie.useXingYunFu = this._checkBox3.selected;
         UIConfig.userCfg.equipJie.count = this._comboBox.selectedIndex;
      }
      
      private function validateCaiLiao() : void
      {
         if(Boolean(this._configInfo) && this._fu1.count >= this._configInfo.needItemCnt)
         {
            this._fu1.applyGrayFilter(false);
         }
         else
         {
            this._fu1.applyGrayFilter(true);
         }
         this._fu4.hasItem();
      }
      
      public function onHuodong_activeList(param1:Array) : void
      {
         if(param1)
         {
            this._huoDongList = param1;
         }
         else
         {
            this._huoDongList = [];
         }
         this.updateXingYunRatio();
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc1_:HuoDongInfo = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = null;
            _loc2_ = this._huoDongList ? int(this._huoDongList.length) : 0;
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               if(this._huoDongList[_loc3_].huodongType == HuoDongType.EQUIP_STAGEUP_PROB)
               {
                  _loc1_ = this._huoDongList[_loc3_];
                  break;
               }
               _loc3_++;
            }
            _loc4_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",this._configInfo.needMoney < API.dataCenter.cocoNuts ? this._configInfo.needMoney : "<font color=\'#ff0000\'>" + this._configInfo.needMoney + "</font>");
            _loc5_ = this._checkBox3.selected ? int(this._configInfo.prob + int(this._comboBox.value) * UIConfig.xingYunJingRatio) : int(this._configInfo.prob);
            _loc6_ = _loc5_ + "";
            if(_loc1_)
            {
               _loc6_ += "<font color=\'#ff0000\'>+" + _loc1_.huodongValue + "</font>";
            }
            _loc4_ = _loc4_.replace("$",_loc6_);
            this._fu1.itemCell.label = this._configInfo.needItemCnt + "";
            this.validateCaiLiao();
            this._fu4.itemCell.label = API.dataCenter.isBagExistItem(this._fu4.itemCell.itemData.id) + "";
         }
         else
         {
            _loc4_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",0);
            _loc4_ = _loc4_.replace("$",0);
         }
         this._resultTextField.htmlText = _loc4_;
      }
      
      public function upgradeEquip() : void
      {
         if(Boolean(this._itemDropBox.resultCell.itemData) && this._itemDropBox.resultCell.itemData.reqLevel > API.dataCenter.stats.level)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("EQP_JINJIE_LEVEL_TIP")));
            return;
         }
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(this._itemData.nextId == 0 || this._isMax)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_11[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_11[1]));
            return;
         }
         if(this._fu1.count < this._configInfo.needItemCnt)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.needItemId)));
            return;
         }
         if(this._configInfo.needMoney > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         if(!this.validateXinYunJing())
         {
            return;
         }
         EquipManager.getInstance().showLoadingBar(CN.STAGE_UP_LOAGING_NAME,this.upgradeEquipWhenLoaded);
         ProgressView.showProgress(this.parent);
      }
      
      private function comboBoxChangeHandler(param1:Event) : void
      {
         if(this._checkBox3.selected)
         {
            this.updateXingYunRatio();
            this.updateUserCfg();
         }
      }
      
      public function itemDatachanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         this._fu4.itemCell.label = this._fu4.count + "";
         if(this._itemData)
         {
            _loc2_ = this._itemData.position;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0)) as EqpData;
            if(!this._itemData)
            {
               this.backItemToEquip();
               return;
            }
         }
         this.updateView();
      }
      
      public function upgradeEquipWhenLoaded() : void
      {
         ProgressView.hideProgress(this.parent);
         API.ui.requestStageUp(this._itemData.position,this._checkBox3.selected ? int(this._comboBox.value) : 0,false,false);
      }
      
      public function backItemToEquip() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemData = null;
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._fu1.applyGrayFilter();
         this._fu4.applyGrayFilter();
         this._itemDropBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
      }
   }
}

