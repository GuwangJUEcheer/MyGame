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
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import fl.data.DataProvider;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class EquipBaiLianPanel extends MUIComponent implements IEquipWindow
   {
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _selectTypeLabel:MLabel;
      
      private var _jingLianBtn:MButton3;
      
      private var _ratioMbar:MBar;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _callId:int;
      
      private var _descBox:VBox;
      
      private var _itemData:EqpData;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _ratioLabel:MLabel;
      
      private var _comboBox:MComboBox;
      
      private var _autoJingLianBtn:MButton3;
      
      private var _configure:Object;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _label:MLabel;
      
      private var _itemBox:ItemDropBox;
      
      private var _autoToFullCheckBox:MCheckBox;
      
      private var _autoToFullRunning:Boolean = false;
      
      public function EquipBaiLianPanel()
      {
         super();
      }
      
      private function autoJingLianHandler(param1:MouseEvent) : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         this._autoJingLianBtn.selected = !this._autoJingLianBtn.selected;
         this.startAutoJingLian();
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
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
         this.updateViewNow();
      }
      
      public function autoJingLian() : void
      {
         this._callId = setTimeout(this.startAutoJingLian,900);
      }
      
      private function startAutoJingLian() : void
      {
         if(this._autoJingLianBtn.selected || this._autoToFullRunning)
         {
            if(this._itemData)
            {
               this.updateView();
               if(this._itemData && this._comboBox.selectedIndex == 0 && this._itemData.forgeAdditiveRatio >= 100)
               {
                  API.ui.addNotice("附加属性已满，自动精炼停止");
                  this.stopAutoToFull();
                  this.clearLayerTimeOut();
                  return;
               }
            }
            if(!this._configure || this._configure.needItemCnt > this._caiLiao1.count)
            {
               this.stopAutoToFull();
               this.clearLayerTimeOut();
               return;
            }
            if(this.startJingLian())
            {
               if(this._autoJingLianBtn.selected)
               {
                  this._autoJingLianBtn.text = LangUtil.get("EQUIPBAILIAN_CANCEL_JINGLIAN_BUTTON");
               }
            }
            else
            {
               this.clearLayerTimeOut();
            }
         }
         else
         {
            this.clearLayerTimeOut();
         }
      }
      
      private function sureToRequest() : void
      {
         switch(this._comboBox.selectedIndex)
         {
            case 1:
               API.client.requestForgeStrength(this._itemData.position);
               break;
            case 0:
               API.client.requestForgeAdditive(this._itemData.position);
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(350,349);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_1");
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemBox.height = 175;
         addChild(this._itemBox);
         this._descBox = new VBox();
         this._descBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descBox.setSize(244,180);
         this._descBox.verticalGap = 5;
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setText(LangUtil.get("EQUIPBAILIAN_OP_DESC"));
         this._descBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._descBox.addContentChild(this._attentionTextField);
         this._descBox.horizontalScrollPolicy = this._descBox.verticalScrollPolicy = "off";
         addChild(this._descBox);
         this._descTextField.setSize(244,76);
         this._attentionTextField.setSize(244,94);
         this._label = new MGlowLabel();
         this._label.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 4);
         this._label.setSize(width - UIConfig.CONTENT_GAP * 2,20);
         this._label.color = 16748800;
         this._label.align = "center";
         this._label.adjustContent = false;
         this._label.text = LangUtil.get("EQUIPBAILIAN_PROMPT");
         addChild(this._label);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label.y + this._label.height + 4);
         this._caiLiaoBox.setSkin(MPane_background);
         addChild(this._caiLiaoBox);
         this._caiLiao1 = new ItemCaiLiaoBox(true);
         this._caiLiao1.setSize(60,64);
         this._caiLiao1.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._caiLiaoBox.addChild(this._caiLiao1);
         this._selectTypeLabel = BaseUtil.getLabel(LangUtil.get("EQUIPBAILIAN_SELECTED_LABEL"),UIConfig.UI_ZHONG_SE);
         this._selectTypeLabel.adjustContent = false;
         this._selectTypeLabel.width = 64;
         this._selectTypeLabel.setPosition(this._caiLiao1.x + this._caiLiao1.width + 20,this._caiLiao1.y + 25);
         this._caiLiaoBox.addChild(this._selectTypeLabel);
         this._comboBox = new MComboBox();
         this._comboBox.width = 105;
         var _loc1_:Array = LangUtil.get("EQUIPBAILIAN_JINGLIAN_TYPE").split(",");
         this._comboBox.dataProvider = new DataProvider(_loc1_);
         this._comboBox.x = this._selectTypeLabel.x + this._selectTypeLabel.width + 2;
         this._comboBox.y = this._selectTypeLabel.y;
         this._caiLiaoBox.addChild(this._comboBox);
         this._comboBox.addEventListener(Event.CHANGE,this.onSelectedTypeHandler);
         this._ratioLabel = BaseUtil.getLabel(LangUtil.get("EQUIPBAILIAN_SUCCESS_LABEL"),UIConfig.UI_ZHONG_SE);
         this._ratioLabel.adjustContent = false;
         this._ratioLabel.width = 64;
         this._ratioLabel.setPosition(this._selectTypeLabel.x,this._selectTypeLabel.y + 23);
         this._caiLiaoBox.addChild(this._ratioLabel);
         this._ratioMbar = new MBarExpF();
         this._ratioMbar.x = this._selectTypeLabel.x + 20;
         this._ratioMbar.y = this._comboBox.y + 24;
         this._ratioMbar.removeChild(this._ratioMbar.label);
         this._ratioMbar.showTitle = false;
         this._ratioMbar.width = 100;
         this._caiLiaoBox.addChild(this._ratioMbar);
         this._autoToFullCheckBox = new MCheckBoxF();
         this._autoToFullCheckBox.x = 90;
         this._autoToFullCheckBox.y = 75;
         this._autoToFullCheckBox.text = "自动精炼至满属性";
         this._autoToFullCheckBox.textColor = 16777215;
         this._caiLiaoBox.addChild(this._autoToFullCheckBox);
         var _loc2_:MLabel = new MGlowLabel();
         _loc2_.text = "勾选后点击精炼";
         _loc2_.color = 65280;
         _loc2_.adjustContent = true;
         _loc2_.x = this._autoToFullCheckBox.x + 120;
         _loc2_.y = this._autoToFullCheckBox.y;
         this._caiLiaoBox.addChild(_loc2_);
         this._jingLianBtn = BaseUtil.getButton(LangUtil.get("EQUIPBAILIAN_JINGLIAN_BUTTON"),this.jingLianHandler);
         this._jingLianBtn.isScale9Grid = false;
         this._jingLianBtn.width = UIConfig.btn_width_two;
         this._jingLianBtn.x = 50;
         this._jingLianBtn.y = _height - this._jingLianBtn.height - UIConfig.BORDER_GAP;
         addChild(this._jingLianBtn);
         this._autoJingLianBtn = BaseUtil.getButton(LangUtil.get("EQUIPBAILIAN_AUTO_JINGLIAN_BUTTON"),this.autoJingLianHandler);
         this._autoJingLianBtn.isScale9Grid = false;
         this._autoJingLianBtn.width = UIConfig.btn_width_four;
         this._autoJingLianBtn.x = _width - this._autoJingLianBtn.width - 50;
         this._autoJingLianBtn.y = this._jingLianBtn.y;
         addChild(this._autoJingLianBtn);
         this._comboBox.selectedIndex = 0;
      }
      
      public function clearLayerTimeOut() : void
      {
         this._autoJingLianBtn.selected = false;
         this._autoJingLianBtn.text = LangUtil.get("EQUIPBAILIAN_AUTO_JINGLIAN_BUTTON");
         this.stopAutoToFull();
         clearTimeout(this._callId);
      }
      
      private function stopAutoToFull() : void
      {
         this._autoToFullRunning = false;
         this._jingLianBtn.text = LangUtil.get("EQUIPBAILIAN_JINGLIAN_BUTTON");
      }
      
      private function jingLianHandler(param1:MouseEvent) : void
      {
         if(this._autoToFullRunning)
         {
            this.stopAutoToFull();
            return;
         }
         this.clearLayerTimeOut();
         if(this._autoToFullCheckBox.selected)
         {
            this._autoToFullRunning = true;
            this._jingLianBtn.text = "停止";
         }
         this.startJingLian();
      }
      
      private function onForgeStrength(param1:int) : void
      {
         if(param1 == 1)
         {
            API.ui.addNotice(LangUtil.get("EQUIPBAILIAN_JINGLIAN_SUCCESS"));
            if(this._autoToFullRunning)
            {
               this.autoJingLian();
               return;
            }
            this.clearLayerTimeOut();
         }
         else
         {
            API.ui.addNotice(LangUtil.get("EQUIPBAILIAN_JINGLIAN_FAIL"));
            if(this._autoJingLianBtn.selected || this._autoToFullRunning)
            {
               this.autoJingLian();
            }
         }
      }
      
      private function onSelectedTypeHandler(param1:Event) : void
      {
         var _loc3_:Object = null;
         this.clearLayerTimeOut();
         switch(this._comboBox.selectedIndex)
         {
            case 1:
               this.updateStarConfig();
               break;
            case 0:
               _loc3_ = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
               this._configure = ObjectAccessor.getFromObject(_loc3_,["forgeAdditive"]);
               this._attentionTextField.setText(LangUtil.get("EQUIPBAILIAN_TISHENG_SHUXING_DESC"));
         }
         var _loc2_:ItemData = ItemFactory.createSingleItem(this._configure.needItemId);
         this._caiLiao1.itemCell.itemData = _loc2_;
         this._caiLiao1.label.text = _loc2_.name;
         this._ratioMbar.setData(this._configure.prob,100);
         this.updateViewNow();
      }
      
      public function showView() : void
      {
         this.onSelectedTypeHandler(null);
      }
      
      private function onForgeAdditive(param1:int) : void
      {
         if(param1 == 1)
         {
            API.ui.addNotice(LangUtil.get("EQUIPBAILIAN_JINGLIAN_SUCCESS"));
            if(this._autoToFullRunning)
            {
               this.autoJingLian();
               return;
            }
            this.clearLayerTimeOut();
         }
         else
         {
            API.ui.addNotice(LangUtil.get("EQUIPBAILIAN_JINGLIAN_FAIL"));
            if(this._autoJingLianBtn.selected || this._autoToFullRunning)
            {
               this.autoJingLian();
            }
         }
      }
      
      private function startJingLian() : Boolean
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return false;
         }
         if(!this._configure)
         {
            return false;
         }
         if(this._itemData.crashTime > 0)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]));
            return false;
         }
         if([EquipAptitudeType.ORANGE,EquipAptitudeType.PURPLE].indexOf(EqpData(this._itemData).aptitude) == -1 || EqpData(this._itemData).strengthLevel < 10)
         {
            API.ui.addNotice(LangUtil.get("EQUIPBAILIAN_CAB_NOT_DAZAO"));
            return false;
         }
         if(this._configure.needItemCnt > this._caiLiao1.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configure.needItemId)));
            return false;
         }
         switch(this._comboBox.selectedIndex)
         {
            case 1:
               if(this._itemData.strengthLevel != 10 && !(this._itemData.reqLevel >= 160 && this._itemData.strengthLevel >= 20 && this._itemData.strengthLevel < 25))
               {
                  API.ui.addNotice("星级精炼需要10星装备，或160级的20星以上、未满25星的装备。");
                  return false;
               }
               if(this._autoJingLianBtn.selected)
               {
                  this.sureToRequest();
                  break;
               }
               EquipManager.getInstance().showLoadingBar(LangUtil.get("EQUIPBAILIAN_JINGLIAN_PROGRESS"),this.sureToRequest);
               break;
            case 0:
               if(this._autoJingLianBtn.selected || this._autoToFullRunning)
               {
                  this.sureToRequest();
                  break;
               }
               EquipManager.getInstance().showLoadingBar(LangUtil.get("EQUIPBAILIAN_JINGLIAN_PROGRESS"),this.sureToRequest);
         }
         return true;
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = this._itemBox.dropBtn;
         if(_loc2_.text == LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_2"))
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
      
      public function operationResultHandler(param1:Object) : void
      {
         if(param1[0] == 0)
         {
            this.onForgeStrength(param1[1]);
         }
         else if(param1[0] == 1)
         {
            this.onForgeAdditive(param1[1]);
         }
      }
      
      public function submitToHandle() : void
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
               if([EquipAptitudeType.ORANGE,EquipAptitudeType.PURPLE].indexOf(EqpData(param1).aptitude) == -1 || (param1 as EqpData).strengthLevel < 10)
               {
                  MDialog.showMessageDialog(LangUtil.get("EQUIPBAILIAN_CAB_NOT_DAZAO"),stage);
                  return false;
               }
               this._itemData = param1 as EqpData;
               this._itemBox.dropBtn.text = LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_2");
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
      
      private function updateViewNow() : void
      {
         if(this._comboBox.selectedIndex == 1)
         {
            this.updateStarConfig();
         }
         if(this._itemData)
         {
            this._itemBox.itemCell.itemData = this._itemData;
         }
         if(this._configure)
         {
            if(this._itemData)
            {
               this._caiLiao1.applyGrayFilter(this._configure.needItemCnt > this._caiLiao1.count);
            }
            else
            {
               this._caiLiao1.applyGrayFilter();
            }
            this._caiLiao1.itemCell.label = this._configure.needItemCnt;
         }
      }

      private function updateStarConfig() : void
      {
         var highStars:Boolean = this._itemData && this._itemData.reqLevel >= 160 && this._itemData.strengthLevel >= 20;
         this._configure = StringTool.getStrengthEquipConfig(highStars ? Math.min(25,this._itemData.strengthLevel + 1) : 11);
         this._attentionTextField.setText(highStars ? "20星起可精炼到25星。每次消耗1个精炼锤，成功率" + this._configure.prob + "%，失败保留星级。每精炼一星，属性大幅提升（约加基础属性的4.65倍）。" : LangUtil.get("EQUIPBAILIAN_TISHENG_XINGSHU_DESC"));
         this._ratioMbar.setData(this._configure.prob,100);
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._itemBox.itemCell.itemData = null;
         this._caiLiao1.applyGrayFilter();
         this.clearLayerTimeOut();
         this._itemBox.dropBtn.text = LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_1");
      }
   }
}

