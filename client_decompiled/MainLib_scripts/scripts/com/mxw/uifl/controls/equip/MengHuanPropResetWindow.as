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
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipAptitudeType;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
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
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class MengHuanPropResetWindow extends UIWindow
   {
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _descBox:Sprite;
      
      private var _contentBgSkin:DisplayObject;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _caiLiaoItem:ItemData;
      
      private var _textField:TextArea2;
      
      private var _tabBar:TabButtonBar;
      
      private var _itemData:EqpData;
      
      private var _strengthBtn:MButton3;
      
      private var _contentBox:MUIComponent;
      
      private var _propItemList:Array = [];
      
      private var _label:MLabel;
      
      private var _itemBox:ItemDropBox;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _cursor:UpShelfCursor;
      
      private var _selectedProp:PropItem;
      
      private var _previewPropItem:PropItem;
      
      public function MengHuanPropResetWindow()
      {
         super(360,432);
         dats = [ImgType.ZhuangBei,ImgType.FuZhuWuPin];
      }
      
      public function showPropPanle(param1:ItemData) : void
      {
         this._tabBar.selectedIndex = 0;
         this._caiLiaoItem = param1;
         this._caiLiao1.itemCell.itemData = this._caiLiaoItem;
         this._caiLiao1.itemCell.label = "1";
         this._caiLiao1.label.text = this._caiLiaoItem.name;
         this.updateView();
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      private function backItemToEquip() : void
      {
         this._itemData = null;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this.destroyPropView();
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         super.onremoveFromStage(param1);
      }
      
      private function drawPropView() : void
      {
         var _loc3_:Object = null;
         var _loc4_:PropItem = null;
         this.destroyPropView();
         var _loc1_:int = this._itemData.plusAttrList ? int(this._itemData.plusAttrList.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = new Object();
            _loc3_.subAttrType = this._itemData.plusAttrList[_loc2_].subAttrType;
            _loc3_.subArrtValue = this._itemData.plusAttrList[_loc2_].subArrtValue;
            _loc3_.subMaxValue = ItemFactory.getEquipMaxPropValue(this._itemData.id,this._itemData.stage,_loc3_.subAttrType);
            _loc3_.index = _loc2_ + 1;
            _loc4_ = new PropItem(_loc3_);
            _loc4_.y = _loc2_ * 20;
            _loc4_.checkBox.addEventListener(MouseEvent.CLICK,this.selectedPropHandler);
            this._descBox.addChild(_loc4_);
            this._propItemList.push(_loc4_);
            _loc2_++;
         }
      }
      
      private function updateView() : void
      {
         var _loc2_:int = 0;
         var _loc3_:PropItem = null;
         var _loc4_:Object = null;
         this._itemBox.itemCell.itemData = this._itemData;
         if(this._itemData)
         {
            this._caiLiao1.hasItem();
         }
         else
         {
            this._caiLiao1.applyGrayFilter();
         }
         var _loc1_:int = int(this._propItemList.length);
         if(_loc1_ > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               _loc3_ = this._propItemList[_loc2_];
               _loc4_ = new Object();
               _loc4_.subAttrType = this._itemData.plusAttrList[_loc2_].subAttrType;
               _loc4_.subArrtValue = this._itemData.plusAttrList[_loc2_].subArrtValue;
               _loc4_.subMaxValue = ItemFactory.getEquipMaxPropValue(this._itemData.id,this._itemData.stage,_loc4_.subAttrType);
               _loc4_.index = _loc2_ + 1;
               _loc3_.prop = _loc4_;
               _loc2_++;
            }
         }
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
               this._itemData = param1 as EqpData;
               if(this._itemData.crashTime > 0)
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]),stage);
                  this._itemData = null;
                  return false;
               }
               if([EquipAptitudeType.PURPLE,EquipAptitudeType.ORANGE].indexOf(this._itemData.aptitude) == -1)
               {
                  MDialog.showMessageDialog(LangUtil.get("MENGHUANPROPRESETWINDOW_FANG_RU_ZI_ZHAUNG"),stage);
                  this._itemData = null;
                  return false;
               }
               this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               this.drawPropView();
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
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         title = LangUtil.get("MENGHUANPROPRESETWINDOW_TITLE");
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = UIConfig.BORDER_GAP + 5;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = [LangUtil.get("MENGHUANPROPRESETWINDOW_TBA_BUTTON_NAME_1")];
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
         this._itemBox = new ItemDropBox();
         this._itemBox.height = 200;
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._contentBox.addChild(this._itemBox);
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setSize(244,75);
         this._descTextField.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._contentBox.addChild(this._descTextField);
         this._descBox = new Sprite();
         this._descBox.x = this._descTextField.x;
         this._descBox.y = this._descTextField.y + 75;
         this._contentBox.addChild(this._descBox);
         _loc1_ = new LineHPicF();
         _loc1_.width = this._descTextField.width;
         _loc1_.x = this._descTextField.x;
         _loc1_.y = this._itemBox.y + this._itemBox.height - 2;
         this._contentBox.addChild(_loc1_);
         this._label = new MGlowLabel();
         this._label.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 2);
         this._label.setSize(this._contentBox.width - UIConfig.CONTENT_GAP * 2,20);
         this._label.color = 16748800;
         this._label.align = "center";
         this._label.adjustContent = false;
         this._contentBox.addChild(this._label);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label.y + this._label.height + 6);
         this._caiLiaoBox.setSkin(MPane_background);
         this._contentBox.addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(true);
         this._caiLiao1.setSize(70,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(240,60);
         var _loc2_:TextFormat = this._textField.textFormat;
         _loc2_.color = 16777215;
         _loc2_.leading = 4;
         this._textField.textFormat = _loc2_;
         this._textField.setPosition(90,23);
         this._caiLiaoBox.addChild(this._textField);
         this._previewPropItem = new PropItem(null,false);
         this._previewPropItem.x = this._textField.x + 2;
         this._previewPropItem.y = this._textField.y + 32;
         this._caiLiaoBox.addChild(this._previewPropItem);
         this._previewPropItem.visible = false;
         this._strengthBtn = new MButtonF();
         this._strengthBtn.width = UIConfig.btn_width_four;
         this._strengthBtn.text = LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_2");
         this._strengthBtn.x = (_width - this._strengthBtn.width) / 2;
         this._strengthBtn.y = _height - this._strengthBtn.height - UIConfig.BORDER_GAP;
         addChild(this._strengthBtn);
         this._strengthBtn.addEventListener(MouseEvent.CLICK,this.strengthHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         if(!isDatReady())
         {
            return;
         }
         var _loc2_:String = "";
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
               this._descTextField.setText(LangUtil.get("MENGHUANPROPRESETWINDOW_DESC"));
               this._label.text = LangUtil.get("MENGHUANPROPRESETWINDOW_LABEL");
               this._textField.htmlText = CN.replaceString(LangUtil.get("MENGHUANPROPRESETWINDOW_NEED_DESC"),"100");
         }
         this._caiLiao1.label.text = _loc2_;
         this.updateView();
      }
      
      private function selectedPropHandler(param1:MouseEvent) : void
      {
         if(this._selectedProp)
         {
            this._selectedProp.checkBox.selected = false;
         }
         this._selectedProp = MCheckBox(param1.currentTarget).parent as PropItem;
         this._selectedProp.checkBox.selected = true;
         this._previewPropItem.prop = {
            "subAttrType":this._selectedProp.prop.subAttrType,
            "subArrtValue":this._selectedProp.prop.subMaxValue,
            "subMaxValue":this._selectedProp.prop.subMaxValue
         };
         this._previewPropItem.visible = true;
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
      
      private function strengthHandler(param1:MouseEvent) : void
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
         if(!this._caiLiao1.hasItem())
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],this._caiLiao1.label.text));
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               if([EquipAptitudeType.PURPLE,EquipAptitudeType.ORANGE].indexOf(this._itemData.aptitude) == -1)
               {
                  API.ui.addNotice(LangUtil.get("MENGHUANPROPRESETWINDOW_FANG_RU_ZI_ZHAUNG"));
                  return;
               }
               if(!this._selectedProp || this._selectedProp.isFull)
               {
                  API.ui.addNotice(LangUtil.get("MENGHUANPROPRESETWINDOW_NO_SELECTED"));
                  return;
               }
               EquipManager.getInstance().showLoadingBar(CN.RESET_LOAGING_NAME,this.strengthEquip);
               ProgressView.showProgress(this);
         }
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               API.client.requestFullPlusValue(this._itemData.position,this._caiLiaoItem.position,this._selectedProp.prop.index);
         }
      }
      
      private function destroyPropView() : void
      {
         var _loc1_:PropItem = null;
         while(this._descBox.numChildren > 0)
         {
            _loc1_ = this._descBox.removeChildAt(0) as PropItem;
            _loc1_.checkBox.removeEventListener(MouseEvent.CLICK,this.selectedPropHandler);
            _loc1_.destroy();
         }
         this._previewPropItem.visible = false;
         this._selectedProp = null;
         this._propItemList = [];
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
            }
         }
         this.updateView();
      }
   }
}

import com.mxw.common.data.items.ItemFactory;
import com.mxw.common.gameCommon.language.CN;
import com.mxw.common.tools.LangUtil;
import com.mxw.common.ui.UIConfig;
import com.mxw.uifl.base.controls.MCheckBox;
import com.mxw.uifl.base.controls.MLabel;
import com.mxw.uifl.base.utils.BaseUtil;
import flash.display.Sprite;

class PropItem extends Sprite
{
   
   private var _prop:Object;
   
   public var checkBox:MCheckBox;
   
   private var _label1:MLabel;
   
   private var _label2:MLabel;
   
   public function PropItem(param1:Object, param2:Boolean = true)
   {
      super();
      this._prop = param1;
      this._label1 = BaseUtil.getLabel("");
      this._label1.adjustContent = false;
      this._label1.width = 104;
      this._label1.color = UIConfig.UI_ZHI_SE;
      addChild(this._label1);
      this._label2 = BaseUtil.getLabel("");
      this._label2.adjustContent = false;
      this._label2.width = 105;
      this._label2.setPosition(105,0);
      addChild(this._label2);
      this.checkBox = new MCheckBoxF();
      this.checkBox.text = " ";
      this.checkBox.x = 210;
      this.checkBox.y = 3;
      if(param2)
      {
         addChild(this.checkBox);
      }
      this.updateView();
   }
   
   public function destroy() : void
   {
      while(numChildren > 0)
      {
         removeChildAt(0);
      }
   }
   
   public function get prop() : Object
   {
      return this._prop;
   }
   
   public function set prop(param1:Object) : void
   {
      if(param1)
      {
         this._prop = param1;
         this.updateView();
      }
   }
   
   private function updateView() : void
   {
      if(!this._prop)
      {
         return;
      }
      this._label1.text = ItemFactory.getBaseAttrName(this._prop.subAttrType) + " +" + this._prop.subArrtValue;
      if(Boolean(this.isFull) || this.checkBox.parent == null)
      {
         this._label2.color = UIConfig.UI_ORANGE;
         this._label2.text = LangUtil.get("MENGHUANPROPRESETWINDOW_FULL_MENGHUAN_PROP");
         this.checkBox.visible = false;
      }
      else
      {
         this._label2.color = UIConfig.UI_GREEN;
         this._label2.text = CN.replaceString(LangUtil.get("MENGHUANPROPRESETWINDOW_MAX_PROP"),this._prop.subMaxValue + "");
         this.checkBox.visible = true;
      }
   }
   
   public function get isFull() : Boolean
   {
      return this._prop.subArrtValue >= this._prop.subMaxValue;
   }
}
