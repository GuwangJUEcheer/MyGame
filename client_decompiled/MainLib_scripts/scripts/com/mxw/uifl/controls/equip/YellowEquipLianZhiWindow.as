package com.mxw.uifl.controls.equip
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
   import com.mxw.data.enums.EquipAptitudeType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.uifl.base.controls.MButton3;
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
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class YellowEquipLianZhiWindow extends UIWindow
   {
      
      private var _itemBox:ItemDropBox;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _descBox:VBox;
      
      private var _contentBgSkin:DisplayObject;
      
      private var _textField:TextArea2;
      
      private var _itemData:EqpData;
      
      private var _tabBar:TabButtonBar;
      
      private var _strengthBtn:MButton3;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _configInfo:Object;
      
      private var _contentBox:MUIComponent;
      
      private var _cursor:UpShelfCursor;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _label:MLabel;
      
      private var _descTextField:EquipLineTextArea;
      
      public function YellowEquipLianZhiWindow()
      {
         super(376,407);
         dats = [ImgType.ZhuangBei,ImgType.FuZhuWuPin];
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
      
      private function getEquipJingLianCfg() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["changeTaleAttribute"]);
         if(_loc2_)
         {
            _loc2_.prob = 100;
            _loc2_.needMoney = 0;
         }
         return _loc2_;
      }
      
      override protected function onDatReady() : void
      {
         this.updateView();
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc1_:String = "";
         if(Boolean(this._tabBar.selectedIndex == 1) && Boolean(this._itemData) && this._itemData.aptitude == EquipAptitudeType.ORANGE)
         {
            _loc1_ = "<font color=\'#ffffff\'>" + LangUtil.get("MTOOTIP_ITEM_CHUANSHUO_SHUXING") + "：</font><font color=\'#fff000\'>" + ItemFactory.getBaseAttrName(this._itemData.taleAttrType) + " +" + this._itemData.taleAttrValue + "</font>\r";
         }
         _loc1_ += CN.EQUIP_STRENGTH_DESC_TEMPLATE_0;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = _loc1_.replace("￥",this._configInfo.needMoney < API.dataCenter.cocoNuts ? this._configInfo.needMoney : "<font color=\'#ff0000\'>" + this._configInfo.needMoney + "</font>");
            _loc2_ = int(this._configInfo.prob);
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
         }
         else
         {
            _loc1_ = _loc1_.replace("￥",0);
            _loc1_ = _loc1_.replace("$",0);
         }
         this._textField.htmlText = _loc1_;
      }
      
      private function strengthHandler(param1:MouseEvent) : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(this._configInfo.needMoney > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         if(this._itemData.crashTime != 0)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]));
            return;
         }
         if(this._configInfo.needItemCnt > this._caiLiao1.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.needItemId)));
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               if(this._itemData.aptitude != EquipAptitudeType.PURPLE)
               {
                  API.ui.addNotice(LangUtil.get("YELLOWEQUIP_PINGJI_ERROR"));
                  return;
               }
               if(this._itemData.strengthLevel < 10)
               {
                  API.ui.addNotice(LangUtil.get("YELLOWEQUIP_XING_ERROR"));
                  return;
               }
               if(this._itemData.reqLevel < EquipManager.EQUIP_PROP_LIMIT_LEVEL)
               {
                  API.ui.addNotice(LangUtil.get("YELLOWEQUIP_LEVEL_ERROR"));
                  return;
               }
               EquipManager.getInstance().showLoadingBar(CN.STRENGTH_LOAGING_NAME,this.strengthEquip);
               ProgressView.showProgress(this);
               break;
            case 1:
               if(this._itemData.aptitude != EquipAptitudeType.ORANGE)
               {
                  API.ui.addNotice(LangUtil.get("YELLOWEQUIP_JINGLIAN_ERROR"));
                  return;
               }
               EquipManager.getInstance().showLoadingBar(CN.STRENGTH_LOAGING_NAME,this.strengthEquip);
               ProgressView.showProgress(this);
         }
      }
      
      public function init(param1:int = 0, param2:ItemData = null) : void
      {
         this._tabBar.selectedIndex = param1;
         if(param2)
         {
            this._itemData = param2 as EqpData;
            this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[1];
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
      
      private function getEquipDaZaoCfg() : Object
      {
         var _loc3_:String = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["changeToOrange"]);
         if(_loc2_)
         {
            _loc2_.prob = 100;
            _loc2_.needMoney = 0;
            if(this._itemData)
            {
               _loc3_ = EquipmentPosition.getAttriNameFromPos(EquipmentPosition.getItemEquipPosition(this._itemData.id));
               if(_loc2_[_loc3_])
               {
                  _loc2_.needItemCnt = _loc2_[_loc3_].needItemCnt;
               }
            }
            else
            {
               _loc2_.needItemCnt = " ";
            }
         }
         return _loc2_;
      }
      
      private function updateView() : void
      {
         if(!isDatReady())
         {
            return;
         }
         var _loc1_:String = "";
         this._itemBox.itemCell.itemData = this._itemData;
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._caiLiao1.buyBtn.visible = false;
               this._caiLiao1.y = UIConfig.BORDER_GAP + 10;
               this._strengthBtn.text = LangUtil.get("YELLOWEQUIP_KAISHIDAZAO");
               this._configInfo = this.getEquipDaZaoCfg();
               if(!this._configInfo)
               {
                  return;
               }
               _loc1_ = StringTool.getItemString(this._configInfo.needItemId);
               this._descTextField.setText(CN.replaceString(LangUtil.get("YELLOWEQUIP_DAZAO_DESC"),_loc1_));
               this._attentionTextField.setText(LangUtil.get("YELLOWEQUIP_DAZAO_ATTENTION"));
               this._label.text = LangUtil.get("YELLOWEQUIP_DAZAO_LABEL");
               break;
            case 1:
               this._caiLiao1.buyBtn.visible = true;
               this._caiLiao1.y = UIConfig.BORDER_GAP;
               this._strengthBtn.text = LangUtil.get("YELLOWEQUIP_KAISHIJINGLIAN");
               this._configInfo = this.getEquipJingLianCfg();
               if(!this._configInfo)
               {
                  return;
               }
               _loc1_ = StringTool.getItemString(this._configInfo.needItemId);
               this._descTextField.setText(CN.replaceString(LangUtil.get("YELLOWEQUIP_RESET_DESC"),_loc1_));
               this._attentionTextField.setText(LangUtil.get("YELLOWEQUIP_RESET_ATTENTION"));
               this._label.text = LangUtil.get("YELLOWEQUIP_RESET_LABEL");
               break;
            default:
               return;
         }
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         this._caiLiao1.itemCell.label = this._configInfo.needItemCnt + "";
         this._caiLiao1.label.text = _loc1_;
         this._descBox.invalidateLayout();
         this.updateXingYunRatio();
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
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_7[0],LangUtil.get("EQUIPMENT_EQUIP_HZ")),stage);
                  return false;
               }
               if(param1.crashTime != 0)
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
               this.updateView();
               return true;
            }
            MDialog.showMessageDialog(CN.EQUIP_STRENGTH_FAIL_PROMPT_1,stage);
         }
         return false;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.EQUIP_STRENGTH_WINDOW_TITLE;
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = UIConfig.BORDER_GAP + 5;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = LangUtil.get("YELLOWEQUIP_TABBAR_NAMES").split(",");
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
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._contentBox.addChild(this._itemBox);
         this._descBox = new VBox();
         this._descBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descBox.setSize(258,180);
         this._descBox.verticalGap = 5;
         this._descTextField = new EquipLineTextArea();
         this._descBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._descBox.addContentChild(this._attentionTextField);
         this._descBox.horizontalScrollPolicy = this._descBox.verticalScrollPolicy = "off";
         this._contentBox.addChild(this._descBox);
         this._descTextField.width = this._attentionTextField.width = 258;
         this._descTextField.setSize(258,76);
         this._attentionTextField.setSize(258,95);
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
         this._caiLiao1.setSize(100,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._textField = new TextArea2();
         this._textField.verticalAlign = this._textField.horizontalAlign = true;
         this._textField.hasGlow = true;
         this._textField.setSize(240,this._caiLiaoBox.height);
         var _loc1_:TextFormat = this._textField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.align = "center";
         _loc1_.leading = 4;
         this._textField.textFormat = _loc1_;
         this._textField.setPosition(75,0);
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._caiLiaoBox.addChild(this._textField);
         this._strengthBtn = new MButtonF();
         this._strengthBtn.isScale9Grid = true;
         this._strengthBtn.y = _height - this._strengthBtn.height - UIConfig.BORDER_GAP;
         this._strengthBtn.x = (_width - this._strengthBtn.width) / 2;
         addChild(this._strengthBtn);
         this._strengthBtn.addEventListener(MouseEvent.CLICK,this.strengthHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         this.backItemToEquip();
         this.updateView();
      }
      
      private function backItemToEquip() : void
      {
         this._itemData = null;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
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
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               API.client.requestChangeToOrange(this._itemData.position);
               break;
            case 1:
               API.client.requestChangeTaleAttribute(this._itemData.position);
         }
      }
   }
}

