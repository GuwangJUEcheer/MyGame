package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.HBox;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import fl.data.DataProvider;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class JiNengCompositeWindow extends UIWindow
   {
      
      private var _resultTextField:TextArea2;
      
      private var _fu1:ItemCaiLiaoBox;
      
      private var _fu2:ItemCaiLiaoBox;
      
      private var _fu3:ItemCaiLiaoBox;
      
      private var _fu4:ItemCaiLiaoBox;
      
      private var _itemDropBox:ItemDropBox;
      
      private var _comboBoxLabel:MLabel;
      
      private var _configInfo:Object;
      
      private var _contentBox:MUIComponent;
      
      private var _itemData:ItemData;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _upgradeBtn:MButton3;
      
      private var _comboBox:MComboBox;
      
      private var _tabBar:TabButtonBar;
      
      private var _fuDescTextField:EquipLineTextArea;
      
      private var _resultBox:MUIComponent;
      
      private var _checkBox3:MCheckBox;
      
      private var _cursor:UpShelfCursor;
      
      private var _fuBox:HBox;
      
      public function JiNengCompositeWindow()
      {
         super(340,381);
         dats = [ImgType.JiNengCanJuan,ImgType.FuZhuWuPin,ImgType.JinengShu];
      }
      
      private function updateView(param1:Event = null) : void
      {
         var _loc2_:ItemData = null;
         var _loc3_:ItemData = null;
         var _loc4_:ItemData = null;
         var _loc6_:Object = null;
         if(!isDatReady())
         {
            return;
         }
         this._comboBox.enabled = this._checkBox3.selected = UIConfig.userCfg.canJuan.useXingYunFu;
         this._comboBox.selectedIndex = UIConfig.userCfg.canJuan.count;
         this._descTextField.setText(CN.EQUIP_UPGRADE_DESCS[1]);
         this._configInfo = ImgUtil.getImg(ImgType.Etc,"CanJuanHeCheng");
         if(!this._configInfo)
         {
            return;
         }
         if(this._itemData)
         {
            _loc6_ = ImgUtil.getImg(ImgType.JiNengCanJuan,this._itemData.id);
            _loc6_ = ObjectAccessor.getFromObject(_loc6_,["spec","merge"]);
            this._configInfo.needCnt = _loc6_.needCnt;
         }
         this._itemDropBox.itemCell.itemData = this._itemData;
         var _loc5_:ItemData = this._itemData ? ItemFactory.createSingleItem(_loc6_.bookid) : null;
         this._itemDropBox.resultCell.itemData = _loc5_;
         if(Boolean(this._itemData) && this._itemData.count < this._configInfo.needCnt)
         {
            this._fu1.itemCell.filters = this._itemDropBox.itemCell.filters = this._itemDropBox.resultCell.filters = Style.getDisableFilter();
         }
         else
         {
            this._fu1.itemCell.filters = this._itemDropBox.itemCell.filters = this._itemDropBox.resultCell.filters = null;
         }
         _loc4_ = ItemFactory.createSingleItem(this._configInfo.helpItemId);
         this._fu1.itemCell.itemData = this._itemData;
         this._fu2.itemCell.itemData = _loc2_;
         this._fu3.itemCell.itemData = _loc3_;
         this._fu4.itemCell.itemData = _loc4_;
         this._fu1.label.text = CN.COMMON_ITEM_NAMES[1];
         this._fu2.label.text = CN.COMMON_ITEM_NAMES[1];
         this._fu3.label.text = CN.COMMON_ITEM_NAMES[1];
         this._fu4.label.text = StringTool.getItemString(this._configInfo.helpItemId);
         this._fu4.itemCell.label = this._fu4.count + "";
         this._fuDescTextField.setText(String(CN.EQUIP_UPGRADE_CAILIAO_DESCS[1]).replace("5",this._fu4.label.text));
         this.updateXingYunRatio();
      }
      
      public function init() : void
      {
         this.updateView();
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
      
      private function upgradeHandler(param1:Event) : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[3]));
            return;
         }
         if(API.dataCenter.isBagExistItem(this._itemData.id) < this._configInfo.needCnt)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_14,this._configInfo.needCnt));
            return;
         }
         if(API.dataCenter.stats.zq < this._configInfo.needZq)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[2]));
            return;
         }
         if(!this.validateXinYunJing())
         {
            return;
         }
         EquipManager.getInstance().showLoadingBar(CN.MI_JI_LOAGING_NAME,this.composeMiji);
         ProgressView.showProgress(this);
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         this._comboBox.enabled = this._checkBox3.selected;
         this.updateXingYunRatio();
         this.updateUserCfg();
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.EQUIP_UPGRADE_WINDOW_TITLE;
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 10;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = CN.EQUIP_UPGRADE_TAB_NAMES;
         this._contentBox = new MUIComponent();
         this._contentBox.setSize(_width - UIConfig.BORDER_GAP * 2,_height - 91);
         this._contentBox.setPosition(UIConfig.BORDER_GAP,this._tabBar.y + 20);
         addChild(this._contentBox);
         addChild(this._tabBar);
         this._contentBox.setSkin(MYellow_background);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descTextField.setSize(_width - UIConfig.CONTENT_GAP * 2,58);
         this._contentBox.addChild(this._descTextField);
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemDropBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemDropBox.x = UIConfig.CONTENT_GAP;
         this._itemDropBox.y = 70;
         this._itemDropBox.setSize(83,214);
         this._contentBox.addChild(this._itemDropBox);
         this._fuBox = new HBox();
         this._fuBox.verticalScrollPolicy = this._fuBox.horizontalScrollPolicy = "off";
         this._fuBox.horizontalGap = 2;
         this._fuBox.setPosition(this._itemDropBox.x + this._itemDropBox.width + 4,this._itemDropBox.y);
         this._fuBox.setSize(220,91);
         this._fu1 = new ItemCaiLiaoBox();
         this._fu1.setSize(56,88);
         this._fuBox.addContentChild(this._fu1);
         this._fu2 = new ItemCaiLiaoBox();
         this._fu2.setSize(56,88);
         this._fuBox.addContentChild(this._fu2);
         this._fu3 = new ItemCaiLiaoBox();
         this._fu3.setSize(56,88);
         this._fuBox.addContentChild(this._fu3);
         this._fu4 = new ItemCaiLiaoBox(true);
         this._fu4.setSize(56,88);
         this._fuBox.addContentChild(this._fu4);
         this._fuBox.invalidateLayout();
         this._fuDescTextField = new EquipLineTextArea(16748800);
         this._fuDescTextField.setPosition(this._fuBox.x,this._fuBox.y + this._fuBox.height - 29);
         this._fuDescTextField.setSize(180,77);
         this._contentBox.addChild(this._fuDescTextField);
         this._contentBox.addChild(this._fuBox);
         this._fuDescTextField.line.visible = false;
         this._resultBox = new MUIComponent();
         this._resultBox.setPosition(this._fuBox.x,this._fuDescTextField.y + 80);
         this._resultBox.setSize(_width - this._itemDropBox.x - this._itemDropBox.width - 20,70);
         this._resultBox.setSkin(MPane_background);
         this._contentBox.addChild(this._resultBox);
         this._checkBox3 = new MCheckBoxF();
         this._checkBox3.isScale9Grid = false;
         this._checkBox3.width = 98;
         this._checkBox3.textColor = 16777215;
         this._checkBox3.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._checkBox3.x = 4;
         this._checkBox3.y = 48;
         this._checkBox3.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler,false,0,true);
         this._comboBox = new MComboBox();
         this._comboBox.width = 45;
         this._comboBox.y = 44;
         this._comboBox.x = this._checkBox3.x + 98;
         this._comboBox.dataProvider = new DataProvider(UIConfig.getLianXuArrByNum(9));
         this._comboBox.enabled = false;
         this._resultTextField = new TextArea2();
         this._resultTextField.setSize(215,40);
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
         this._comboBoxLabel.text = CN.replaceString(LangUtil.get("COMMON_GE"),CN.COMMON_ITEM_NAMES[0]);
         this._comboBoxLabel.setPosition(this._comboBox.x + this._comboBox.width,this._checkBox3.y);
         this._resultBox.addChild(this._resultTextField);
         this._resultBox.addChild(this._checkBox3);
         this._resultBox.addChild(this._comboBoxLabel);
         this._resultBox.addChild(this._comboBox);
         this._comboBox.addEventListener(Event.CHANGE,this.comboBoxChangeHandler,false,0,true);
         this._upgradeBtn = new MButtonF();
         this._upgradeBtn.width = UIConfig.btn_width_four;
         this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[4];
         this._upgradeBtn.x = _width - this._upgradeBtn.width - UIConfig.BORDER_GAP;
         this._upgradeBtn.y = _height - this._upgradeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._upgradeBtn);
         this._upgradeBtn.addEventListener(MouseEvent.CLICK,this.upgradeHandler,false,0,true);
         this._tabBar.selectedIndex = 0;
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
      }
      
      public function composeMiji() : void
      {
         ProgressView.hideProgress(this);
         API.client.requestCanJuanHeCheng(this._itemData.uniqueId,this._checkBox3.selected ? int(this._comboBox.value) : 0);
      }
      
      private function comboBoxChangeHandler(param1:Event) : void
      {
         if(this._checkBox3.selected)
         {
            this.updateXingYunRatio();
            this.updateUserCfg();
         }
      }
      
      private function updateUserCfg() : void
      {
         UIConfig.userCfg.canJuan.useXingYunFu = this._checkBox3.selected;
         UIConfig.userCfg.canJuan.count = this._comboBox.selectedIndex;
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         super.onremoveFromStage(param1);
      }
      
      private function itemDatachanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this._fu4.itemCell.label = this._fu4.count + "";
         if(this._itemData)
         {
            _loc2_ = this._itemData.position;
            _loc3_ = this._itemData.id;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0));
            if(!this._itemData || this._itemData.id != _loc3_)
            {
               this.backItemToEquip();
               return;
            }
         }
         this.updateView();
      }
      
      private function clickDropBtnHandler(param1:Event) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_.text == CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[3])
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
         if(param1)
         {
            this.itemDatachanged(null);
         }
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
         if(ItemType.isItemJiNengCanJuan(param1.id))
         {
            this._itemData = param1;
            this._itemDropBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[3];
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            this.updateView();
            return true;
         }
         MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_4[3]),stage);
         return false;
      }
      
      override protected function onDatReady() : void
      {
         this.updateView();
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         var _loc3_:int = 0;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = API.dataCenter.stats.zq < this._configInfo.needZq ? "<font color=\'#ff0000\'>" + this._configInfo.needZq + "</font>" : this._configInfo.needZq + "";
            _loc2_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_1.replace("￥",_loc1_);
            _loc3_ = this._checkBox3.selected ? int(this._configInfo.prob + int(this._comboBox.value) * UIConfig.xingYunJingRatio) : int(this._configInfo.prob);
            _loc2_ = _loc2_.replace("$",_loc3_);
            this._fu1.itemCell.label = this._configInfo.needCnt - 1 + "";
            this._fu4.hasItem();
            this._itemDropBox.itemCell.label = "1";
            this._fu4.itemCell.label = API.dataCenter.isBagExistItem(this._fu4.itemCell.itemData.id) + "";
         }
         else
         {
            _loc2_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_1.replace("￥",0);
            _loc2_ = _loc2_.replace("$",0);
         }
         this._resultTextField.htmlText = _loc2_;
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         this.updateView();
         this.backItemToEquip();
      }
      
      private function backItemToEquip() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemData = null;
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         this._itemDropBox.itemCell.filters = this._itemDropBox.resultCell.filters = null;
         this._fu1.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._fu1.applyGrayFilter(false);
         this._fu4.applyGrayFilter();
         this._itemDropBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[2];
      }
   }
}

