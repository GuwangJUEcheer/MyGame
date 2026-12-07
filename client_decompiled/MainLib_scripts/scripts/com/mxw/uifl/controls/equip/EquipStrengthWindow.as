package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.HuoDongInfo;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.huodong.HuoDongType;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipStrengthWindow extends UIWindow
   {
      
      private var _propWashPanel:EquipPropLianZhiPanel;
      
      private var _strengthBtn:MButton3;
      
      private var _huoDongList:Array;
      
      private var _upgradePanel:EquipUpgradeWindow;
      
      private var _configInfo:Object;
      
      private var _contentBox:MUIComponent;
      
      private var _itemPanel:EquipItemPanel;
      
      private var tabBtnWidthS:Array;
      
      private var _descBox:VBox;
      
      private var _contentBgSkin:DisplayObject;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _currentWindow:IEquipWindow;
      
      private var _textField:TextArea2;
      
      private var _itemData:EqpData;
      
      private var _tabBar:TabButtonBar;
      
      private var _keYinPanel:EquipKeYinPanel;
      
      private var tabBtnNameS:Array;
      
      private var _jingLianPanel:EquipBaiLianPanel;
      
      private var _mythAttrPanel:EquipMythAttrPanel;
      
      private var _mythResetPanel:EquipMythResetPanel;
      
      private var _specialAttrPanel:EquipSpecialAttrPanel;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _label:MLabel;
      
      private var _itemBox:ItemDropBox;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _caiLiao2:ItemCaiLiaoBox;
      
      private var _cursor:UpShelfCursor;
      
      private var _propRestPanel:EquipPropResetPanel;
      
      private var _autoStrengthCheckBox:MCheckBox;
      
      private var _specialCardPanel:EquipItemPanel;
      
      private var _lastTabIndex:int = 0;
      
      private var _ignoreTabSelection:Boolean = false;
      
      public function EquipStrengthWindow()
      {
         super(664,407);
         dats = [ImgType.ZhuangBei,ImgType.FuZhuWuPin];
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               API.ui.requestStrength(this._itemData.position,false);
               break;
            case 4:
               API.client.requestWashBorn(this._itemData.position);
         }
      }
      
      private function strengthLimit() : int
      {
         return this._itemData && this._itemData.reqLevel >= 160 && this._itemData.strengthLevel >= 11 ? 20 : 10;
      }
      
      private function hasStageMaterials() : Boolean
      {
         return !this._configInfo || !this._configInfo.stageItemCnt || API.dataCenter.isBagExistItem(this._configInfo.stageItemId) >= this._configInfo.stageItemCnt;
      }
      
      public function get specialAttrPanel() : EquipSpecialAttrPanel
      {
         return this._specialAttrPanel;
      }
      
      public function get mythAttrPanel() : EquipMythAttrPanel
      {
         return this._mythAttrPanel;
      }
      
      private function getCurrentTabName() : String
      {
         if(!this._tabBar || !this.tabBtnNameS || this._tabBar.selectedIndex < 0 || this._tabBar.selectedIndex >= this.tabBtnNameS.length)
         {
            return "";
         }
         return this.tabBtnNameS[this._tabBar.selectedIndex];
      }
      
      private function updateView() : void
      {
         var _loc3_:int = 0;
         if(!isDatReady())
         {
            return;
         }
         var _loc1_:String = "";
         var _loc2_:String = "";
         this._itemBox.itemCell.itemData = this._itemData;
         var _loc4_:String = this.getCurrentTabName();
         if(_loc4_ == "神话属性锻造")
         {
            if(!this._mythAttrPanel)
            {
               this._mythAttrPanel = new EquipMythAttrPanel();
               this._mythAttrPanel.showView();
            }
            this._currentWindow = this._mythAttrPanel;
            if(this._itemData)
            {
               this._currentWindow.validateItem(this._itemData);
            }
            this._itemData = null;
            return;
         }
         if(_loc4_ == "特性属性")
         {
            if(!this._specialAttrPanel)
            {
               this._specialAttrPanel = new EquipSpecialAttrPanel();
               this._specialAttrPanel.showView();
            }
            this._currentWindow = this._specialAttrPanel;
            if(this._itemData)
            {
               this._currentWindow.validateItem(this._itemData);
            }
            this._itemData = null;
            if(!this._specialCardPanel)
            {
               this._specialCardPanel = new EquipItemPanel();
               this._specialCardPanel.showTransformCardTab = true;
               this._specialCardPanel.clickItemFun = this.dropItemHandler;
               this._specialCardPanel.x = this._contentBox.x + this._contentBox.width + UIConfig.CONTENT_GAP;
               this._specialCardPanel.y = this._contentBox.y + UIConfig.CONTENT_GAP;
               addChild(this._specialCardPanel);
            }
            this._specialCardPanel.items = EquipManager.getInstance().getSpecialAttrItems();
            this._itemPanel.visible = false;
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._strengthBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[0];
               _loc3_ = this._itemData ? this._itemData.strengthLevel + 1 : 1;
               _loc3_ = Math.min(_loc3_,this.strengthLimit());
               this._configInfo = StringTool.getStrengthEquipConfig(_loc3_);
               if(!this._configInfo)
               {
                  return;
               }
               _loc1_ = StringTool.getItemString(this._configInfo.needItemId);
               this._descTextField.setText(CN.EQUIP_STRENGTH_DESC_TEMPLATE_3[0].replace(CN.REPLACE_FLAG,_loc1_));
               this._attentionTextField.setText(CN.EQUIP_STRENGTH_DESC_TEMPLATE_3[1].replace(CN.REPLACE_FLAG,_loc2_));
               this._label.text = CN.EQUIP_STRENGTH_DESC_TEMPLATE_3[2];
               break;
            case 1:
               if(!this._propRestPanel)
               {
                  this._propRestPanel = new EquipPropResetPanel();
                  this._propRestPanel.showView();
               }
               this._currentWindow = this._propRestPanel;
               if(this._itemData)
               {
                  this._propRestPanel.validateItem(this._itemData);
               }
               this._itemData = null;
               return;
            case 2:
               if(!this._propWashPanel)
               {
                  this._propWashPanel = new EquipPropLianZhiPanel();
                  this._propWashPanel.isWashProp = true;
                  this._propWashPanel.showView();
               }
               this._currentWindow = this._propWashPanel;
               if(this._itemData)
               {
                  this._propWashPanel.validateItem(this._itemData);
               }
               this._itemData = null;
               return;
            case 3:
               this._strengthBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[4];
               if(this._upgradePanel)
               {
                  this._upgradePanel.updateView();
               }
               return;
            case 4:
               this._strengthBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[0];
               if(this._itemData)
               {
                  this._configInfo = EquipManager.getInstance().getStrengthTianShengPropCfg(EquipmentPosition.getItemEquipPosition(this._itemData.id),this._itemData.stage);
               }
               else
               {
                  this._configInfo = EquipManager.getInstance().getStrengthTianShengPropCfg(-1,1);
                  this._configInfo.needItemCnt = 1;
               }
               if(!this._configInfo)
               {
                  return;
               }
               _loc1_ = StringTool.getItemString(this._configInfo.needItemId);
               this._descTextField.setText(CN.EQUIP_STRENGTH_DESC_TEMPLATE_7[0].replace(CN.REPLACE_FLAG,_loc1_));
               this._attentionTextField.setText(CN.EQUIP_STRENGTH_DESC_TEMPLATE_7[1].replace(CN.REPLACE_FLAG,_loc1_));
               this._label.text = CN.EQUIP_STRENGTH_DESC_TEMPLATE_7[2];
               break;
            case 5:
               if(!this._keYinPanel)
               {
                  this._keYinPanel = new EquipKeYinPanel();
                  this._keYinPanel.showView();
               }
               this._currentWindow = this._keYinPanel;
               if(this._itemData)
               {
                  this._currentWindow.validateItem(this._itemData);
               }
               this._itemData = null;
               return;
            case 6:
               if(!this._jingLianPanel)
               {
                  this._jingLianPanel = new EquipBaiLianPanel();
                  this._jingLianPanel.showView();
               }
               this._currentWindow = this._jingLianPanel;
               if(this._itemData)
               {
                  this._currentWindow.validateItem(this._itemData);
               }
               this._itemData = null;
               return;
            default:
               return;
         }
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         this._caiLiao1.itemCell.label = this._configInfo.needItemCnt + "";
         this._caiLiao1.label.text = _loc1_;
         this._caiLiao2.visible = this._tabBar.selectedIndex == 0 && Boolean(this._configInfo.stageItemCnt);
         if(this._caiLiao2.visible)
         {
            this._caiLiao2.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.stageItemId);
            this._caiLiao2.itemCell.label = this._configInfo.stageItemCnt + "";
            this._caiLiao2.label.text = StringTool.getItemString(this._configInfo.stageItemId);
            this._attentionTextField.setText("160级的六道装备，精炼到11星后可继续强化至20星。每次消耗" + this._configInfo.needItemCnt + "个强化灵珠和4个升阶灵珠，成功率30%，失败扣材料、不降星。20星基础属性为11星的10倍。");
         }
         this._textField.x = this._caiLiao2.visible ? 164 : 90;
         this._textField.setSize(this._caiLiao2.visible ? 175 : 240,60);
         this._autoStrengthCheckBox.x = this._textField.x;
         this._autoStrengthCheckBox.text = "自动强化到" + this.strengthLimit() + "星";
         this._descBox.invalidateLayout();
         this._strengthBtn.x = (_width - 304 - this._strengthBtn.width) / 2;
         this.updateXingYunRatio();
      }
      
      public function init(param1:int = 0, param2:ItemData = null) : void
      {
         this._tabBar.selectedIndex = param1;
         if(param2)
         {
            this._itemData = param2 as EqpData;
            this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
            UIConfig.isEnableDrag = false;
            this.requestHuoDong_activeList();
            this.updateView();
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         super.onremoveFromStage(param1);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.EQUIP_STRENGTH_WINDOW_TITLE;
         this.tabBtnWidthS = [UIConfig.btn_width_two,UIConfig.btn_width_five,UIConfig.btn_width_five,UIConfig.btn_width_two,UIConfig.btn_width_two,UIConfig.btn_width_two,UIConfig.btn_width_two,UIConfig.btn_width_six,UIConfig.btn_width_five,UIConfig.btn_width_five];
         this.tabBtnNameS = [LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_1"),LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_2"),LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_3"),LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_4"),LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_6"),LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_7"),LangUtil.get("EQUIPBAILIAN_JINGLIAN_BUTTON"),"神话属性锻造","神话重置","特性属性"];
         this.filtrateTabBtn();
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = UIConfig.BORDER_GAP + 5;
         this._tabBar.y = 38;
         this._tabBar.buttonSize = this.tabBtnWidthS;
         this._tabBar.dataProvider = this.tabBtnNameS;
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         this._contentBgSkin = new MYellow_background();
         this._contentBgSkin.width = _width - UIConfig.BORDER_GAP * 2;
         this._contentBgSkin.height = _height - 91;
         this._contentBgSkin.x = UIConfig.BORDER_GAP;
         this._contentBgSkin.y = this._tabBar.y + 20;
         addChild(this._contentBgSkin);
         this._contentBox = new MUIComponent();
         this._contentBox.setSize(this._contentBgSkin.width - 304,this._contentBgSkin.height);
         this._contentBox.setPosition(this._contentBgSkin.x,this._contentBgSkin.y);
         addChild(this._contentBox);
         addChild(this._tabBar);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._contentBox.addChild(this._itemBox);
         this._descBox = new VBox();
         this._descBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descBox.setSize(244,180);
         this._descBox.verticalGap = 5;
         this._descTextField = new EquipLineTextArea();
         this._descBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._descBox.addContentChild(this._attentionTextField);
         this._descBox.horizontalScrollPolicy = this._descBox.verticalScrollPolicy = "off";
         this._contentBox.addChild(this._descBox);
         this._descTextField.setSize(244,76);
         this._attentionTextField.setSize(244,94);
         this._label = new MGlowLabel();
         this._label.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 4);
         this._label.setSize(this._contentBox.width - UIConfig.CONTENT_GAP * 2,20);
         this._label.color = 16748800;
         this._label.align = "center";
         this._label.adjustContent = false;
         this._contentBox.addChild(this._label);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label.y + this._label.height + 4);
         this._caiLiaoBox.setSkin(MPane_background);
         this._contentBox.addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(true);
         this._caiLiao1.setSize(60,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._caiLiao2 = new ItemCaiLiaoBox(true);
         this._caiLiao2.setSize(72,64);
         this._caiLiao2.setPosition(78,UIConfig.BORDER_GAP);
         this._caiLiao2.visible = false;
         this._caiLiaoBox.addChild(this._caiLiao2);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(240,60);
         var _loc1_:TextFormat = this._textField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.leading = 4;
         this._textField.textFormat = _loc1_;
         this._textField.setPosition(90,23);
         this._textField.type = TextFieldType.DYNAMIC;
         this._caiLiaoBox.addChild(this._textField);
         this._autoStrengthCheckBox = new MCheckBoxF();
         this._autoStrengthCheckBox.x = 90;
         this._autoStrengthCheckBox.y = 75;
         this._autoStrengthCheckBox.text = "自动强化到10级";
         this._autoStrengthCheckBox.textColor = 16777215;
         this._caiLiaoBox.addChild(this._autoStrengthCheckBox);
         this._strengthBtn = new MButtonF();
         this._strengthBtn.width = UIConfig.btn_width_four;
         this._strengthBtn.y = _height - this._strengthBtn.height - UIConfig.BORDER_GAP;
         addChild(this._strengthBtn);
         this._strengthBtn.addEventListener(MouseEvent.CLICK,this.strengthHandler,false,0,true);
         this._itemPanel = new EquipItemPanel();
         this._itemPanel.x = this._contentBox.x + this._contentBox.width + UIConfig.CONTENT_GAP;
         this._itemPanel.y = this._contentBox.y + UIConfig.CONTENT_GAP;
         this._itemPanel.clickItemFun = this.dropItemHandler;
         addChild(this._itemPanel);
         this.refreshStrengthEquipItems();
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
      }
      
      private function refreshStrengthEquipItems() : void
      {
         if(!this._itemPanel)
         {
            return;
         }
         try
         {
            this._itemPanel.items = EquipManager.getInstance().getStrengthEquipItems();
         }
         catch(error:Error)
         {
            this._itemPanel.items = [];
         }
      }
      
      private function itemDatachanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._tabBar && this.tabBtnNameS && this.tabBtnNameS[this._tabBar.selectedIndex] == "特性属性")
         {
            if(this._specialCardPanel)
            {
               this._specialCardPanel.items = EquipManager.getInstance().getSpecialAttrItems();
            }
            this._itemPanel.visible = false;
         }
         else
         {
            this.refreshStrengthEquipItems();
            this._itemPanel.clickItemFun = this.dropItemHandler;
            this._itemPanel.visible = true;
            if(this._specialCardPanel)
            {
               this._specialCardPanel.visible = false;
            }
         }
         if(Boolean(this._upgradePanel) && Boolean(this._upgradePanel.parent))
         {
            this._upgradePanel.itemDatachanged(null);
            return;
         }
         if(Boolean(this._currentWindow) && Boolean(this._currentWindow.parent))
         {
            this._currentWindow.updateView();
            return;
         }
         if(this._itemData)
         {
            _loc2_ = this._itemData.position;
            _loc3_ = this._itemData.id;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0)) as EqpData;
            if(!this._itemData || this._itemData.id != _loc3_)
            {
               this.backItemToEquip();
               return;
            }
            if(this._tabBar.selectedIndex == 0 && this._autoStrengthCheckBox.selected)
            {
               if(this._itemData.strengthLevel < this.strengthLimit())
               {
                  var _loc4_:Object = StringTool.getStrengthEquipConfig(this._itemData.strengthLevel + 1);
                  if(_loc4_ && _loc4_.needMoney <= API.dataCenter.cocoNuts && _loc4_.needItemCnt <= this._caiLiao1.count && (!_loc4_.stageItemCnt || API.dataCenter.isBagExistItem(_loc4_.stageItemId) >= _loc4_.stageItemCnt))
                  {
                     EquipManager.getInstance().showLoadingBar(CN.STRENGTH_LOAGING_NAME,this.strengthEquip);
                     ProgressView.showProgress(this);
                     return;
                  }
               }
            }
         }
         this.updateView();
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
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if((this.getCurrentTabName() == "神话属性锻造" || this.getCurrentTabName() == "神话重置" || this.getCurrentTabName() == "特性属性") && this._currentWindow)
            {
               return this._currentWindow.validateItem(param1);
            }
            if(this._tabBar.selectedIndex == 3)
            {
               if(this._upgradePanel)
               {
                  this._upgradePanel.validateItem(param1);
               }
            }
            if(param1 is EqpData)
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
               this._itemData = param1 as EqpData;
               if(this._itemData.crashTime > 0)
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]),stage);
                  this._itemData = null;
                  return false;
               }
               if(this._tabBar.selectedIndex == 4)
               {
                  if(this._itemData.reqLevel < EquipManager.EQUIP_PROP_LIMIT_LEVEL)
                  {
                     MDialog.showMessageDialog(CN.replaceString(LangUtil.get("MENGHUAN_PROP_RESET_LEVEL_LIMIT"),EquipManager.EQUIP_PROP_LIMIT_LEVEL),stage);
                     this._itemData = null;
                     return false;
                  }
               }
               this.requestHuoDong_activeList();
               this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               this.updateView();
               return true;
            }
            MDialog.showMessageDialog(CN.EQUIP_STRENGTH_FAIL_PROMPT_1,stage);
         }
         return false;
      }
      
      override protected function onDatReady() : void
      {
         this.updateView();
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:HuoDongInfo = null;
         var _loc5_:* = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:String = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0;
         if(this._tabBar.selectedIndex == 4)
         {
            _loc1_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_7[3] + "\r" + _loc1_;
         }
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc2_ = Math.round(100 * this._itemData.bornAttrValue / this._itemData.baseAttrValue);
            _loc1_ = _loc1_.replace("p%",_loc2_);
            _loc1_ = _loc1_.replace("￥",this._configInfo.needMoney < API.dataCenter.cocoNuts ? this._configInfo.needMoney : "<font color=\'#ff0000\'>" + this._configInfo.needMoney + "</font>");
            _loc3_ = int(this._configInfo.prob);
            _loc4_ = null;
            if(this._tabBar.selectedIndex == 0 && !this._configInfo.stageItemCnt)
            {
               _loc6_ = this._huoDongList ? int(this._huoDongList.length) : 0;
               _loc7_ = 0;
               while(_loc7_ < _loc6_)
               {
                  if(this._huoDongList[_loc7_].huodongType == HuoDongType.EQUIP_STRENGTH_PROB)
                  {
                     _loc4_ = this._huoDongList[_loc7_];
                     break;
                  }
                  _loc7_++;
               }
            }
            _loc5_ = _loc3_ + "";
            if(_loc4_)
            {
               _loc5_ += "<font color=\'#ff0000\'>+" + _loc4_.huodongValue + "</font>";
            }
            _loc1_ = _loc1_.replace("$",_loc5_);
            if(this._caiLiao1.count >= this._configInfo.needItemCnt)
            {
               this._caiLiao1.applyGrayFilter(false);
            }
            else
            {
               this._caiLiao1.applyGrayFilter(true);
            }
         }
         else
         {
            _loc1_ = _loc1_.replace("p%",0);
            _loc1_ = _loc1_.replace("￥",0);
            _loc1_ = _loc1_.replace("$",0);
         }
         this._textField.htmlText = _loc1_;
         if(this._caiLiao2.visible && this._itemData)
         {
            this._caiLiao2.applyGrayFilter(!this.hasStageMaterials());
            this._textField.htmlText = "星级：" + this._itemData.strengthLevel + (this._itemData.strengthLevel < 20 ? " → " + (this._itemData.strengthLevel + 1) : "（强化已满）") + "<br/>成功率：30%<br/>失败不降星";
         }
      }
      
      public function operationResultHandler(... rest) : void
      {
         if(Boolean(this._currentWindow) && Boolean(this._currentWindow.parent))
         {
            this._currentWindow.operationResultHandler(rest);
         }
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         var _loc2_:String = null;
         if(this._ignoreTabSelection)
         {
            this._ignoreTabSelection = false;
            return;
         }
         if(Boolean(this._currentWindow) && Boolean(this._currentWindow.parent))
         {
            removeChild(this._currentWindow);
            this._currentWindow.backItemToEquip();
            this._currentWindow = null;
         }
         _loc2_ = this.getCurrentTabName();
         if(_loc2_ == "神话属性锻造" || _loc2_ == "神话重置" || _loc2_ == "特性属性")
         {
            this.destroyUpgradeEquipView();
            this.backItemToEquip();
            this._strengthBtn.visible = false;
            this._contentBox.visible = false;
            this._autoStrengthCheckBox.visible = false;
            if(_loc2_ == "神话属性锻造")
            {
               if(!this._mythAttrPanel)
               {
                  this._mythAttrPanel = new EquipMythAttrPanel();
                  this._mythAttrPanel.showView();
               }
               this._currentWindow = this._mythAttrPanel;
               this.refreshStrengthEquipItems();
               this._itemPanel.clickItemFun = this.dropItemHandler;
               this._itemPanel.visible = true;
               if(this._specialCardPanel)
               {
                  this._specialCardPanel.visible = false;
               }
            }
            else if(_loc2_ == "神话重置")
            {
               if(!this._mythResetPanel)
               {
                  this._mythResetPanel = new EquipMythResetPanel();
                  this._mythResetPanel.showView();
               }
               this._currentWindow = this._mythResetPanel;
               this.refreshStrengthEquipItems();
               this._itemPanel.clickItemFun = this.dropItemHandler;
               this._itemPanel.visible = true;
               if(this._specialCardPanel)
               {
                  this._specialCardPanel.visible = false;
               }
            }
            else
            {
               if(!this._specialAttrPanel)
               {
                  this._specialAttrPanel = new EquipSpecialAttrPanel();
                  this._specialAttrPanel.showView();
               }
               this._currentWindow = this._specialAttrPanel;
               if(!this._specialCardPanel)
               {
                  this._specialCardPanel = new EquipItemPanel();
                  this._specialCardPanel.showTransformCardTab = true;
                  this._specialCardPanel.clickItemFun = this.dropItemHandler;
                  this._specialCardPanel.x = this._contentBox.x + this._contentBox.width + UIConfig.CONTENT_GAP;
                  this._specialCardPanel.y = this._contentBox.y + UIConfig.CONTENT_GAP;
                  addChild(this._specialCardPanel);
               }
               this._specialCardPanel.items = EquipManager.getInstance().getSpecialAttrItems();
               this._specialCardPanel.visible = true;
               this._itemPanel.visible = false;
            }
            this._currentWindow.x = this._contentBgSkin.x;
            this._currentWindow.y = this._contentBgSkin.y;
            addChild(this._currentWindow as DisplayObject);
            this._currentWindow.updateView();
            this._lastTabIndex = this._tabBar.selectedIndex;
            return;
         }
         if(this._tabBar.selectedIndex == 3)
         {
            this._contentBox.visible = false;
            this._strengthBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[4];
            if(!this._upgradePanel)
            {
               this._upgradePanel = new EquipUpgradeWindow();
               this._upgradePanel.x = this._contentBgSkin.x;
               this._upgradePanel.y = this._contentBgSkin.y;
               this._upgradePanel.setSize(this._contentBox.width,this._contentBgSkin.height);
               this._upgradePanel.init();
            }
            addChild(this._upgradePanel);
            this._upgradePanel.updateView();
         }
         else
         {
            this.destroyUpgradeEquipView();
            this._contentBox.visible = true;
         }
         this.backItemToEquip();
         if(this._tabBar && this.tabBtnNameS && this.tabBtnNameS[this._tabBar.selectedIndex] == "特性属性")
         {
            if(this._specialCardPanel)
            {
               this._specialCardPanel.items = EquipManager.getInstance().getSpecialAttrItems();
               this._specialCardPanel.visible = true;
            }
            this._itemPanel.visible = false;
         }
         else
         {
            this.refreshStrengthEquipItems();
            this._itemPanel.clickItemFun = this.dropItemHandler;
            this._itemPanel.visible = true;
            if(this._specialCardPanel)
            {
               this._specialCardPanel.visible = false;
            }
         }
         this.updateView();
         if(this._currentWindow)
         {
            this._strengthBtn.visible = this._contentBox.visible = false;
            this._autoStrengthCheckBox.visible = false;
            this._currentWindow.x = this._contentBgSkin.x;
            this._currentWindow.y = this._contentBgSkin.y;
            addChild(this._currentWindow as DisplayObject);
         }
         else
         {
            this._strengthBtn.visible = true;
            this._autoStrengthCheckBox.visible = this._tabBar.selectedIndex == 0;
            if(this._tabBar.selectedIndex != 3)
            {
               this._contentBox.visible = true;
            }
         }
         this._lastTabIndex = this._tabBar.selectedIndex;
      }
      
      private function filtrateTabBtn() : void
      {
         var _loc1_:int = 0;
         if(SwitchController.TIANSHENG_OFF)
         {
            _loc1_ = this.tabBtnNameS.indexOf(LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_6"));
            this.tabBtnNameS.splice(_loc1_,1);
            this.tabBtnWidthS.splice(_loc1_,1);
         }
         if(SwitchController.KEYIN_OFF)
         {
            _loc1_ = this.tabBtnNameS.indexOf(LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_7"));
            this.tabBtnNameS.splice(_loc1_,1);
            this.tabBtnWidthS.splice(_loc1_,1);
         }
         if(this.tabBtnNameS.indexOf("特性属性") == -1)
         {
            this.tabBtnNameS.push("特性属性");
            this.tabBtnWidthS.push(UIConfig.btn_width_five);
         }
         if(this.tabBtnNameS.indexOf("神话重置") == -1)
         {
            _loc1_ = this.tabBtnNameS.indexOf("特性属性");
            if(_loc1_ < 0)
            {
               this.tabBtnNameS.push("神话重置");
               this.tabBtnWidthS.push(UIConfig.btn_width_five);
            }
            else
            {
               this.tabBtnNameS.splice(_loc1_,0,"神话重置");
               this.tabBtnWidthS.splice(_loc1_,0,UIConfig.btn_width_five);
            }
         }
         if(this.tabBtnNameS.indexOf("神话属性锻造") == -1)
         {
            _loc1_ = this.tabBtnNameS.indexOf("神话重置");
            if(_loc1_ < 0)
            {
               this.tabBtnNameS.push("神话属性锻造");
               this.tabBtnWidthS.push(UIConfig.btn_width_six);
            }
            else
            {
               this.tabBtnNameS.splice(_loc1_,0,"神话属性锻造");
               this.tabBtnWidthS.splice(_loc1_,0,UIConfig.btn_width_six);
            }
         }
         MythTabRemover.remove(this.tabBtnNameS,this.tabBtnWidthS);
      }
      
      private function destroyUpgradeEquipView() : void
      {
         if(Boolean(this._upgradePanel) && Boolean(this._upgradePanel.parent))
         {
            this._upgradePanel.backItemToEquip();
            this._upgradePanel.parent.removeChild(this._upgradePanel);
         }
      }
      
      private function strengthHandler(param1:MouseEvent) : void
      {
         if(this._tabBar.selectedIndex == 3)
         {
            this._upgradePanel.upgradeEquip();
            return;
         }
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(!this._configInfo)
         {
            return;
         }
         if(this._tabBar.selectedIndex == 0 && this._itemData.strengthLevel >= this.strengthLimit())
         {
            API.ui.addNotice(this.strengthLimit() == 20 ? "强化已达20星，请到精炼页用精炼锤精炼到25星。" : "强化已达10星，请到精炼页提升到11星。");
            return;
         }
         if(this._tabBar.selectedIndex == 4)
         {
            if(this._itemData.reqLevel < EquipManager.EQUIP_PROP_LIMIT_LEVEL)
            {
               var _temp_2:* = API.ui.addNoticeCN;
               LangUtil.get("MENGHUAN_PROP_RESET_LEVEL_LIMIT");
               _temp_2.replaceString(EquipManager.EQUIP_PROP_LIMIT_LEVEL);
               this._itemData = null;
               return;
            }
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
         if(this._tabBar.selectedIndex == 0 && !this.hasStageMaterials())
         {
            API.ui.addNotice("每次高星强化还需要4个升阶灵珠。");
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               EquipManager.getInstance().showLoadingBar(CN.STRENGTH_LOAGING_NAME,this.strengthEquip);
               ProgressView.showProgress(this);
               break;
            case 4:
               EquipManager.getInstance().showLoadingBar(CN.REBORN_TIAN_SHENG_PROP,this.strengthEquip);
               ProgressView.showProgress(this);
         }
      }
      
      private function requestHuoDong_activeList() : void
      {
         if(this._tabBar.selectedIndex == 0)
         {
            API.client.requestHuoDong_activeList();
         }
      }
      
      private function backItemToEquip() : void
      {
         this._itemData = null;
         if(this._upgradePanel)
         {
            this._upgradePanel.backItemToEquip();
         }
         if(this._currentWindow)
         {
            this._currentWindow.backItemToEquip();
         }
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
      }
      
      public function onHuodong_activeList(param1:Array) : void
      {
         this._huoDongList = param1;
         if(this._tabBar.selectedIndex == 3)
         {
            if(this._upgradePanel)
            {
               this._upgradePanel.onHuodong_activeList(param1);
            }
         }
         else if(this._tabBar.selectedIndex == 0)
         {
            this.updateXingYunRatio();
         }
      }
   }
}

