package com.mxw.uifl.controls.kunChong
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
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
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.equip.EquipLineTextArea;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.equip.ItemDropBox;
   import com.mxw.uifl.controls.familly.ProgressView;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class KunChongStrengthWindow extends UIWindow
   {
      
      private var _itemBox:ItemDropBox;
      
      private var _label:MLabel;
      
      private var _zlsCheckBox:MCheckBox;
      
      private var _lastLevel:int;
      
      private var _jhyObj:Object;
      
      private var _strengthBtn:MButton3;
      
      private var _configInfo:Object;
      
      private var _contentBox:MUIComponent;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _jhyComboBox:MComboBox;
      
      private var _descBox:VBox;
      
      private var _contentBgSkin:DisplayObject;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _jhyCell:ItemCaiLiaoBox;
      
      private var _itemData:EqpData;
      
      private var _zlsCell:ItemCaiLiaoBox;
      
      private var _textField:TextArea2;
      
      private var _autoCheckBox:MCheckBox;
      
      private var _zlsObj:Object;
      
      private var _tabBar:TabButtonBar;
      
      private var _timeId:int;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _cursor:UpShelfCursor;
      
      private var _jhyCheckBox:MCheckBox;
      
      public function KunChongStrengthWindow()
      {
         super(360,407);
         dats = [ImgType.ZhuangBei,ImgType.FuZhuWuPin];
      }
      
      private function updateView() : void
      {
         var _loc1_:Object = null;
         if(!isDatReady())
         {
            return;
         }
         this._itemBox.itemCell.itemData = this._itemData;
         this._autoCheckBox.enabled = this._itemData ? true : false;
         this._jhyComboBox.enabled = this._jhyCheckBox.selected;
         if(this._itemData)
         {
            this._zlsCheckBox.enabled = this._itemData.strengthLevel >= 10 ? true : false;
            if(!this._zlsCheckBox.enabled)
            {
               this._zlsCheckBox.selected = false;
            }
         }
         else
         {
            this._zlsCheckBox.enabled = this._zlsCheckBox.selected = false;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               _loc1_ = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
               this._configInfo = ObjectAccessor.getFromObject(_loc1_,["KunChong","strength",this._itemData ? this._itemData.strengthLevel + 1 : 1]);
               this._itemBox.resultCell.itemData = this.getNextLevelData();
               this._zlsObj = ObjectAccessor.getFromObject(_loc1_,["KunChong","guarantee"]);
               this._jhyObj = ObjectAccessor.getFromObject(_loc1_,["KunChong","help"]);
               if(this._zlsObj)
               {
                  this._zlsCell.itemCell.itemData = ItemFactory.createSingleItem(this._zlsObj["guaranteeId"]);
                  this._zlsCell.label.text = StringTool.getItemString(this._zlsObj["guaranteeId"]);
               }
               if(this._jhyObj)
               {
                  this._jhyCell.itemCell.itemData = ItemFactory.createSingleItem(this._jhyObj["helpItemId"]);
                  this._jhyCell.label.text = StringTool.getItemString(this._jhyObj["helpItemId"]);
               }
               this.updateFilter();
               this.updateXingYunRatio();
               return;
            default:
               return;
         }
      }
      
      public function init(param1:int = 0, param2:ItemData = null) : void
      {
         this._tabBar.selectedIndex = param1;
         if(param2)
         {
            this._itemData = param2 as EqpData;
            if(this._itemData)
            {
               this._itemBox.dropBtn.text = LangUtil.get("KUNCHONG_STRENGTH_QUCHUKUNCHONG");
            }
            else
            {
               this._itemBox.dropBtn.text = LangUtil.get("KUNCHONG_STRENGTH_FANGRUKUNCHONG");
            }
            UIConfig.isEnableDrag = false;
            this.updateView();
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         super.onremoveFromStage(param1);
      }
      
      private function clearAutoQiangHua() : void
      {
         clearTimeout(this._timeId);
         this._autoCheckBox.selected = false;
      }
      
      private function updateFilter() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(this._zlsObj)
         {
            _loc1_ = 1;
            _loc2_ = int(this._zlsObj["guaranteeId"]);
            if(_loc1_ <= 0)
            {
               return;
            }
            _loc3_ = int(API.dataCenter.isBagExistItem(_loc2_));
            this._zlsCell.itemCell.label = _loc3_ + "";
            if(_loc3_ < _loc1_)
            {
               this._zlsCell.applyGrayFilter();
            }
            else
            {
               this._zlsCell.applyGrayFilter(false);
            }
         }
         if(this._jhyObj)
         {
            _loc4_ = int(this._jhyObj["helpItemId"]);
            _loc3_ = int(API.dataCenter.isBagExistItem(_loc4_));
            this._jhyCell.itemCell.label = _loc3_ + "";
            if(_loc3_ <= 0)
            {
               this._jhyCell.applyGrayFilter();
            }
            else
            {
               this._jhyCell.applyGrayFilter(false);
            }
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("KUNCHONG_STRENGTH_BUTTON_NAME");
         var _loc1_:Array = [LangUtil.get("EQUIP_STRENGTH_TAB_NAMES_1")];
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = UIConfig.BORDER_GAP + 5;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = _loc1_;
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         this._contentBgSkin = new MYellow_background();
         this._contentBgSkin.width = _width - UIConfig.BORDER_GAP * 2;
         this._contentBgSkin.height = _height - 91;
         this._contentBgSkin.x = UIConfig.BORDER_GAP;
         this._contentBgSkin.y = this._tabBar.y + 20;
         addChild(this._contentBgSkin);
         this._contentBox = new MUIComponent();
         this._contentBox.setSize(this._contentBgSkin.width,this._contentBgSkin.height);
         this._contentBox.setPosition(this._contentBgSkin.x,this._contentBgSkin.y);
         addChild(this._contentBox);
         addChild(this._tabBar);
         this._itemBox = new ItemDropBox(true);
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = LangUtil.get("KUNCHONG_STRENGTH_FANGRUKUNCHONG");
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemBox.setSize(83,180);
         this._contentBox.addChild(this._itemBox);
         this._descBox = new VBox();
         this._descBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descBox.setSize(244,186);
         this._descBox.verticalGap = 5;
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setText(LangUtil.get("KUNCHONG_STRENGTH_DESC"));
         this._descBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._attentionTextField.setText(LangUtil.get("KUNCHONG_STRENGTH_ATTENTION"));
         this._descBox.addContentChild(this._attentionTextField);
         this._descBox.horizontalScrollPolicy = this._descBox.verticalScrollPolicy = "off";
         this._contentBox.addChild(this._descBox);
         this._descTextField.setSize(244,76);
         this._attentionTextField.setSize(244,100);
         this._label = new MGlowLabel();
         this._label.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 2);
         this._label.setSize(this._contentBox.width - UIConfig.CONTENT_GAP * 2,20);
         this._label.color = 16748800;
         this._label.align = "center";
         this._label.adjustContent = false;
         this._contentBox.addChild(this._label);
         this._label.text = LangUtil.get("KUNCHONG_STRENGTH_LABEL_TEXT");
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label.width,100);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label.y + this._label.height);
         this._caiLiaoBox.setSkin(MPane_background);
         this._contentBox.addChild(this._caiLiaoBox);
         this._zlsCell = new ItemCaiLiaoBox(true);
         this._zlsCell.setPosition(2,10);
         this._zlsCell.width = 60;
         this._zlsCell.label.text = "";
         this._caiLiaoBox.addChild(this._zlsCell);
         this._jhyCell = new ItemCaiLiaoBox(true);
         this._jhyCell.setPosition(50,10);
         this._jhyCell.width = 60;
         this._jhyCell.label.text = "";
         this._caiLiaoBox.addChild(this._jhyCell);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(200,50);
         var _loc2_:TextFormat = this._textField.textFormat;
         _loc2_.color = 16777215;
         _loc2_.leading = 4;
         this._textField.textFormat = _loc2_;
         this._textField.setPosition(120,10);
         this._textField.type = TextFieldType.DYNAMIC;
         this._caiLiaoBox.addChild(this._textField);
         this._zlsCheckBox = new MCheckBoxF();
         this._zlsCheckBox.text = LangUtil.get("KUNCHONG_QIANGHUA_ZLS");
         this._zlsCheckBox.x = 125;
         this._zlsCheckBox.y = 50;
         this._caiLiaoBox.addChild(this._zlsCheckBox);
         this._jhyCheckBox = new MCheckBoxF();
         this._jhyCheckBox.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._jhyCheckBox.x = 125;
         this._jhyCheckBox.y = 70;
         this._caiLiaoBox.addChild(this._jhyCheckBox);
         this._jhyCheckBox.addEventListener(MouseEvent.CLICK,this.updateXingYunHankdler,false,0,true);
         this._jhyComboBox = new MComboBox();
         this._jhyComboBox.dataProvider = new DataProvider([1,2,3,4,5,6,7,8,9]);
         this._jhyComboBox.width = 40;
         this._jhyComboBox.height = 20;
         this._jhyComboBox.x = 220;
         this._jhyComboBox.y = 70;
         this._caiLiaoBox.addChild(this._jhyComboBox);
         this._jhyComboBox.addEventListener(Event.CHANGE,this.updateXingYunHankdler,false,0,true);
         var _loc3_:MLabel = new MGlowLabel();
         _loc3_.adjustContent = false;
         _loc3_.width = 60;
         _loc3_.x = this._jhyComboBox.x + this._jhyComboBox.width;
         _loc3_.y = 70;
         _loc3_.text = LangUtil.get("KUNCHONG_QIANHUA_GJHY");
         this._caiLiaoBox.addChild(_loc3_);
         this._autoCheckBox = new MCheckBoxF();
         this._autoCheckBox.text = LangUtil.get("KUNCHONG_QIANGHUA_AUTO");
         this._autoCheckBox.x = UIConfig.CONTENT_GAP;
         this._autoCheckBox.y = _height - this._autoCheckBox.height - UIConfig.BORDER_GAP;
         addChild(this._autoCheckBox);
         this._autoCheckBox.enabled = false;
         this._autoCheckBox.addEventListener(MouseEvent.CLICK,this.autoQiangHuaHankdler);
         this._strengthBtn = new MButtonF();
         this._strengthBtn.width = UIConfig.btn_width_four;
         this._strengthBtn.text = LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_1");
         this._strengthBtn.y = _height - this._strengthBtn.height - UIConfig.BORDER_GAP;
         this._strengthBtn.x = (_width - this._strengthBtn.width) / 2;
         addChild(this._strengthBtn);
         this._strengthBtn.addEventListener(MouseEvent.CLICK,this.strengthHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         this._tabBar.selectedIndex = 0;
         this.updateView();
      }
      
      public function strengthEquip() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         ProgressView.hideProgress(this);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._lastLevel = this._itemData.strengthLevel;
               _loc1_ = this._zlsCheckBox.selected;
               _loc2_ = this._jhyCheckBox.selected ? int(this._jhyComboBox.selectedIndex + 1) : 0;
               if(this._zlsObj)
               {
                  _loc3_ = int(API.dataCenter.isBagExistItem(this._zlsObj["guaranteeId"]));
               }
               if(this._jhyObj)
               {
                  _loc4_ = int(API.dataCenter.isBagExistItem(this._jhyObj["helpItemId"]));
               }
               if(_loc1_)
               {
                  if(_loc3_ <= 0)
                  {
                     API.ui.addNotice(LangUtil.get("KUNCHONG_TIP1"));
                     return;
                  }
               }
               if(this._jhyCheckBox.selected)
               {
                  if(_loc4_ < this._jhyComboBox.selectedIndex + 1)
                  {
                     API.ui.addNotice(LangUtil.get("KUNCHONG_TIP2"));
                     return;
                  }
               }
               API.client.requestStrengthKunChong(this._itemData.position,_loc1_,_loc2_);
         }
      }
      
      private function itemDatachanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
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
         }
         this.updateView();
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         if(this._itemData)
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
            if(ItemType.isItemAKunChong(param1.id))
            {
               this._itemData = param1 as EqpData;
               this._itemBox.dropBtn.text = LangUtil.get("KUNCHONG_STRENGTH_QUCHUKUNCHONG");
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               this.updateView();
               return true;
            }
            MDialog.showMessageDialog(LangUtil.get("KUNCHONG_STRENGTH_NOT_KUNCHONG"),stage);
            return false;
         }
         return false;
      }
      
      private function updateXingYunHankdler(param1:Event) : void
      {
         this._jhyComboBox.enabled = this._jhyCheckBox.selected;
         this.updateXingYunRatio();
      }
      
      override protected function onDatReady() : void
      {
         this.updateView();
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc1_:String = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_0");
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc2_ = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
            _loc3_ = ObjectAccessor.getFromObject(_loc2_,["KunChong","needMoneyFactor",this._itemData.aptitude - 1]);
            _loc4_ = this._configInfo.needMoney * _loc3_ / 100;
            _loc1_ = _loc1_.replace("￥",_loc4_ < API.dataCenter.cocoNuts ? _loc4_ : "<font color=\'#ff0000\'>" + _loc4_ + "</font>");
            if(this._jhyCheckBox.selected)
            {
               _loc5_ = this._jhyComboBox.selectedIndex + 1;
               if(this._jhyObj)
               {
                  _loc6_ = _loc5_ * this._jhyObj["probUp"] + this._configInfo.ratio;
               }
               _loc6_ = _loc6_ > 100 ? 100 : _loc6_;
               _loc1_ = _loc1_.replace("$",_loc6_);
            }
            else
            {
               _loc1_ = _loc1_.replace("$",this._configInfo.ratio);
            }
         }
         else
         {
            _loc1_ = _loc1_.replace("￥",0);
            _loc1_ = _loc1_.replace("$",0);
         }
         this._textField.htmlText = _loc1_;
      }
      
      private function canStrngthKunChong() : Boolean
      {
         if(!this._itemData)
         {
            API.ui.addNotice(LangUtil.get("KUNCHONG_STRENGTH_PROMPT"));
            return false;
         }
         if(!this._configInfo)
         {
            API.ui.addNotice(LangUtil.get("KUNCHONG_STRENGTH_TOP_PROMPT"));
            return false;
         }
         if(this._configInfo.needMoney > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return false;
         }
         return true;
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         this.backItemToEquip();
         this.updateView();
      }
      
      private function strengthHandler(param1:MouseEvent = null) : void
      {
         if(!this.canStrngthKunChong())
         {
            this.clearAutoQiangHua();
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               EquipManager.getInstance().showLoadingBar(LangUtil.get("KUNCHONG_STRENGTH_PROGRESS"),this.strengthEquip,400);
               ProgressView.showProgress(this);
         }
      }
      
      private function getNextLevelData() : EqpData
      {
         var _loc1_:EqpData = null;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = new EqpData(this._itemData.id);
            _loc1_.strengthInfo = this._itemData.strengthInfo ? this._itemData.strengthInfo.concat([1]) : [1];
            _loc1_.strengthLevel = this._itemData.strengthLevel + 1;
            _loc1_.strengthValue = this._configInfo.addRatio * this._itemData.baseAttrValue / 100;
            _loc1_.baseAttrType = this._itemData.baseAttrType;
            _loc1_.baseAttrValue = this._itemData.baseAttrValue;
            _loc1_.aptitude = this._itemData.aptitude;
            _loc1_.price = this._itemData.price;
            return _loc1_;
         }
         return null;
      }
      
      private function autoQiangHuaHankdler(param1:MouseEvent) : void
      {
         if(!this._autoCheckBox.selected)
         {
            this.clearAutoQiangHua();
         }
         else if(Boolean(this._itemData) && this._itemData.strengthLevel > 9)
         {
            this.clearAutoQiangHua();
            API.ui.addNotice(LangUtil.get("KUNCHONG_QIANGHUA_ENOUGH_LEVEL10"));
         }
      }
      
      public function onStengthResult(param1:int, param2:int) : void
      {
         if(!this._itemData || param1 != this._itemData.position)
         {
            this.backItemToEquip();
            return;
         }
         if(param2 == 1)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("KUNCHONG_QIANGHUA_SUCCESS"),this._lastLevel + 1));
         }
         else if(this._lastLevel > 7)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("KUNCHONG_QIANGHUA_FAIL_LEVEL10"),API.dataCenter.stats.name));
         }
         else
         {
            API.ui.addNotice(LangUtil.get("KUNCHONG_QIANGHUA_FAIL"));
         }
         if(this._autoCheckBox.selected)
         {
            if(param2 == 1 && this._lastLevel >= 9)
            {
               this.clearAutoQiangHua();
            }
            else if(this._lastLevel < 10)
            {
               this._timeId = setTimeout(this.strengthHandler,500);
            }
         }
         this.updateFilter();
      }
      
      private function backItemToEquip() : void
      {
         this._itemData = null;
         this._itemBox.dropBtn.text = LangUtil.get("KUNCHONG_STRENGTH_FANGRUKUNCHONG");
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         this._itemBox.resultCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._autoCheckBox.enabled = false;
         this._zlsCheckBox.enabled = this._zlsCheckBox.selected = false;
         this.clearAutoQiangHua();
      }
   }
}

