package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class PetQianLiTiShengWindow extends UIWindow
   {
      
      public static const REQUEST_STAGE:int = 8;
      
      public static var useAllNext:Boolean = false;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _descBox:Sprite;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _previewPropLabel:MLabel;
      
      private var _caiLiaoItem:ItemData;
      
      private var _textField:TextArea2;
      
      private var _tabBar:TabButtonBar;
      
      private var _strengthBtn:MButton3;
      
      private var _unlockBtn:MButton3;
      
      private var _contentBox:MUIComponent;
      
      private var _propItemList:Array = [];
      
      private var _cursor:UpShelfCursor;
      
      private var _petData:PetAddValue = new PetAddValue(PetDataManage.getInstance().getAttachPet());
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _contentBgSkin:DisplayObject;
      
      private var _selectedProp:PropItem;
      
      public function PetQianLiTiShengWindow()
      {
         super(340,402);
         dats = [ImgType.ZhuangBei,ImgType.FuZhuWuPin];
      }
      
      public function showPanel(param1:ItemData) : void
      {
         this._caiLiaoItem = param1;
         this._caiLiao1.itemCell.itemData = this._caiLiaoItem;
         this._caiLiao1.itemCell.label = useAllNext ? String(this._caiLiaoItem.quantity) : "1";
         this._caiLiao1.label.text = this._caiLiaoItem.name;
         this.drawPropView();
         this.updateView();
         this._tabBar.selectedIndex = 0;
      }
      
      private function drawPropView() : void
      {
         this.destroyPropView();
         var _loc1_:Object = {
            "name":LangUtil.get("PETWINDOW_GONGJIQIANLI"),
            "value":this._petData.petData.potentialRealApAtk,
            "maxValue":this._petData.petData.potentialTotalApAtk,
            "type":"atk"
         };
         var _loc2_:PropItem = new PropItem(_loc1_);
         _loc2_.checkBox.addEventListener(MouseEvent.CLICK,this.selectedPropHandler);
         this._descBox.addChild(_loc2_);
         this._propItemList.push(_loc2_);
         var _loc3_:Object = {
            "name":LangUtil.get("PETWINDOW_JIANSHENQIANLI"),
            "value":this._petData.petData.potentialRealApStr,
            "maxValue":this._petData.petData.potentialTotalApStr,
            "type":"str"
         };
         var _loc4_:PropItem = new PropItem(_loc3_);
         _loc4_.checkBox.addEventListener(MouseEvent.CLICK,this.selectedPropHandler);
         _loc4_.y = 20;
         this._descBox.addChild(_loc4_);
         this._propItemList.push(_loc4_);
         var _loc5_:Object = {
            "name":LangUtil.get("PETWINDOW_FANGYUQIANLI"),
            "value":this._petData.petData.potentialRealApDef,
            "maxValue":this._petData.petData.potentialTotalApDef,
            "type":"def"
         };
         var _loc6_:PropItem = new PropItem(_loc5_);
         _loc6_.checkBox.addEventListener(MouseEvent.CLICK,this.selectedPropHandler);
         _loc6_.y = 40;
         this._descBox.addChild(_loc6_);
         this._propItemList.push(_loc6_);
         var _loc7_:Object = {
            "name":LangUtil.get("PETWINDOW_LINGQIAOQIANLI"),
            "value":this._petData.petData.potentialRealApDex,
            "maxValue":this._petData.petData.potentialTotalApDex,
            "type":"dex"
         };
         var _loc8_:PropItem = new PropItem(_loc7_);
         _loc8_.checkBox.addEventListener(MouseEvent.CLICK,this.selectedPropHandler);
         _loc8_.y = 60;
         this._descBox.addChild(_loc8_);
         this._propItemList.push(_loc8_);
      }
      
      private function unlockHandler(param1:MouseEvent) : void
      {
         MDialog.showMessageDialog("花费10000元宝，让当前附身通灵兽能使用的通灵潜力符上限增加1000张（按大符折算）？",API.stage,this.unlockConfirmed,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function unlockConfirmed(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            API.client.requestUseItem(0,15023005);
         }
      }
      
      private function strengthHandler(param1:MouseEvent) : void
      {
         if(!this._caiLiao1.hasItem())
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],this._caiLiao1.label.text));
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               if(this._petData)
               {
                  if(this._petData.jie < PetQianLiTiShengWindow.REQUEST_STAGE)
                  {
                     API.ui.addNotice(CN.replaceString(LangUtil.get("PETQIANLITISHENGWINDOW_NOENOUGH_STAGE"),PetQianLiTiShengWindow.REQUEST_STAGE + ""));
                     return;
                  }
                  if(!this._selectedProp)
                  {
                     API.ui.addNotice(LangUtil.get("PETQIANLITISHENGWINDOW_NO_SELECTED"));
                     return;
                  }
                  EquipManager.getInstance().showLoadingBar(LangUtil.get("PETQIANLITISHENGWINDOW_PROGRESS"),this.strengthEquip);
                  ProgressView.showProgress(this);
                  break;
               }
               API.ui.addNotice(LangUtil.get("PETQIANLITISHENGWINDOW_NO_ATTACH_PET"));
               return;
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         super.onremoveFromStage(param1);
      }
      
      private function selectedPropHandler(param1:MouseEvent) : void
      {
         if(this._selectedProp)
         {
            this._selectedProp.checkBox.selected = false;
         }
         this._selectedProp = MCheckBox(param1.currentTarget).parent as PropItem;
         this._selectedProp.checkBox.selected = true;
         this._previewPropLabel.htmlText = CN.replaceString(LangUtil.get("PETQIANLITISHENGWINDOW_PREVIEW_QIANLI"),this._selectedProp.prop.name,this.getQianliByType(this._selectedProp.prop.type));
      }
      
      private function updateView() : void
      {
         this._caiLiao1.hasItem();
         if(this._petData)
         {
            if(this._propItemList.length > 3)
            {
               PropItem(this._propItemList[0]).updateData(this._petData.petData.potentialRealApAtk,this._petData.petData.potentialTotalApAtk);
               PropItem(this._propItemList[1]).updateData(this._petData.petData.potentialRealApStr,this._petData.petData.potentialTotalApStr);
               PropItem(this._propItemList[2]).updateData(this._petData.petData.potentialRealApDef,this._petData.petData.potentialTotalApDef);
               PropItem(this._propItemList[3]).updateData(this._petData.petData.potentialRealApDex,this._petData.petData.potentialTotalApDex);
            }
         }
         else
         {
            this.destroyPropView();
         }
      }
      
      private function getQianliByType(param1:String = "atk") : int
      {
         if(!this._caiLiaoItem)
         {
            return 100;
         }
         var _loc2_:Object = ImgUtil.getImg(ImgType.TeShuWuPin,this._caiLiaoItem.id);
         var _loc3_:int = int(ObjectAccessor.getFromObject(_loc2_,["spec","params",param1]));
         return _loc3_;
      }
      
      override protected function onDatReady() : void
      {
         this.updateView();
      }
      
      private function backItemToEquip() : void
      {
         this._petData = null;
         this._caiLiao1.applyGrayFilter();
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("PETQIANLITISHENGWINDOW_TITLE");
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = UIConfig.BORDER_GAP + 5;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = [LangUtil.get("PETQIANLITISHENGWINDOW_TBA_BUTTON_NAME_1")];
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
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setSize(this._contentBgSkin.width - UIConfig.CONTENT_GAP * 2,108);
         this._descTextField.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._contentBox.addChild(this._descTextField);
         this._descBox = new Sprite();
         this._descBox.x = this._descTextField.x;
         this._descBox.y = this._descTextField.y + 112;
         this._contentBox.addChild(this._descBox);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._descTextField.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._descTextField.y + 198);
         this._caiLiaoBox.setSkin(MPane_background);
         this._contentBox.addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(false);
         this._caiLiao1.verticalGap = 4;
         this._caiLiao1.setSize(70,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(240,60);
         var _loc1_:TextFormat = this._textField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.leading = 4;
         this._textField.textFormat = _loc1_;
         this._textField.setPosition(90,23);
         this._caiLiaoBox.addChild(this._textField);
         this._previewPropLabel = BaseUtil.getLabel("");
         this._previewPropLabel.adjustContent = false;
         this._previewPropLabel.width = 220;
         this._previewPropLabel.x = this._textField.x + 2;
         this._previewPropLabel.y = this._textField.y + 30;
         this._caiLiaoBox.addChild(this._previewPropLabel);
         this._strengthBtn = new MButtonF();
         this._strengthBtn.width = UIConfig.btn_width_five;
         this._strengthBtn.text = LangUtil.get("PETQIANLITISHENGWINDOW_BUTTON_NAME");
         this._strengthBtn.x = 60;
         this._strengthBtn.y = _height - this._strengthBtn.height - UIConfig.BORDER_GAP;
         addChild(this._strengthBtn);
         this._strengthBtn.addEventListener(MouseEvent.CLICK,this.strengthHandler,false,0,true);
         this._unlockBtn = new MButtonF();
         this._unlockBtn.width = 130;
         this._unlockBtn.text = "元宝解锁上限";
         this._unlockBtn.x = this._strengthBtn.x + this._strengthBtn.width + 14;
         this._unlockBtn.y = this._strengthBtn.y;
         addChild(this._unlockBtn);
         this._unlockBtn.addEventListener(MouseEvent.CLICK,this.unlockHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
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
         this._previewPropLabel.htmlText = " ";
         this._selectedProp = null;
         this._propItemList = [];
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         if(!isDatReady())
         {
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._descTextField.setText(CN.replaceString(LangUtil.get("PETQIANLITISHENGWINDOW_DESC"),this.getQianliByType() + "",REQUEST_STAGE + ""));
               this._textField.htmlText = CN.replaceString(LangUtil.get("MENGHUANPROPRESETWINDOW_NEED_DESC"),"100");
         }
         this.updateView();
      }
      
      public function petDataChanged() : void
      {
         var _loc1_:Number = this._petData ? this._petData.petData.uniqueId : 0;
         if(PetDataManage.getInstance().getAttachPet())
         {
            this._petData = new PetAddValue(PetDataManage.getInstance().getAttachPet());
            if(this._petData.petData.uniqueId != _loc1_)
            {
               this.drawPropView();
            }
         }
         else
         {
            this._petData = null;
         }
         this.updateView();
      }
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               API.client.requestUseItem(API.dataCenter.getItemById(this._caiLiaoItem.id).position,this._caiLiaoItem.id,{"potent":this._selectedProp.prop.type},useAllNext);
         }
      }
      
      private function itemDatachanged(param1:Event) : void
      {
         this.updateView();
      }
   }
}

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
   
   public function PropItem(param1:Object)
   {
      super();
      this._prop = param1;
      this._label1 = BaseUtil.getLabel("");
      this._label1.adjustContent = false;
      this._label1.width = 134;
      this._label1.color = UIConfig.UI_ZHI_SE;
      addChild(this._label1);
      this._label2 = BaseUtil.getLabel("");
      this._label2.adjustContent = false;
      this._label2.width = 105;
      this._label2.color = UIConfig.UI_GREEN;
      this._label2.setPosition(135,0);
      addChild(this._label2);
      this.checkBox = new MCheckBoxF();
      this.checkBox.text = " ";
      this.checkBox.x = 240;
      this.checkBox.y = 3;
      addChild(this.checkBox);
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
   
   private function updateView() : void
   {
      if(!this._prop)
      {
         return;
      }
      this._label1.text = this._prop.name + " +" + this._prop.value;
      this._label2.htmlText = CN.replaceString(LangUtil.get("PETQIANLITISHENGWINDOW_MAX_QIANLI"),this._prop.maxValue + "");
   }
   
   public function updateData(param1:int, param2:int) : void
   {
      this._prop.value = param1;
      this._prop.maxValue = param2;
      this.updateView();
   }
}
