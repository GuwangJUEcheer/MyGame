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
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   
   public class EquipKeYinPanel extends MUIComponent implements IEquipWindow
   {
      
      private var _descBox:VBox;
      
      private var _label:MLabel;
      
      private var _textField:TextArea2;
      
      private var _helpBtn:MButton3;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _configInfo:Object;
      
      private var _helpWindow:EquipKeYinHelpWindow;
      
      private var _keYinBtn:MButton3;
      
      private var _itemBox:ItemDropBox;
      
      private var _caiLiao1:ItemCaiLiaoBox;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _itemData:EqpData;
      
      private var _descTextField:EquipLineTextArea;
      
      public function EquipKeYinPanel()
      {
         super();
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
      
      public function showView() : void
      {
         var _loc1_:String = "";
         this._itemBox.itemCell.itemData = this._itemData;
         this._configInfo = this.getKeYinCfg();
         _loc1_ = StringTool.getItemString(this._configInfo.needItemId);
         this._descTextField.setText(CN.replaceString(LangUtil.get("EQUIPLIANZHIWINDOW_KE_YIN_DESC_STR"),_loc1_));
         this._attentionTextField.setText(LangUtil.get("EQUIPLIANZHIWINDOW_KE_YIN_ATTENTION_STR"));
         this._label.text = LangUtil.get("EQUIPLIANZHIWINDOW_KE_YIN_LABEL");
         this._caiLiao1.itemCell.itemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         this._caiLiao1.label.text = _loc1_;
         this._descBox.invalidateLayout();
         this._caiLiao1.applyGrayFilter();
         this.updateXingYunRatio();
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._caiLiao1.itemCell.label = " ";
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._caiLiao1.applyGrayFilter();
      }
      
      private function drawViewNow() : void
      {
         this._itemBox.itemCell.itemData = this._itemData;
         this._configInfo = this.getKeYinCfg();
         this._caiLiao1.itemCell.label = this._configInfo.needItemCnt + "";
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
                  MDialog.showMessageDialog(LangUtil.get("HUIZHANG_STRENGTH_FAIL_PROMPT"),stage);
                  return false;
               }
               if(param1.crashTime > 0)
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]),stage);
                  return false;
               }
               if(EqpData(param1).aptitude == CocoEquip.APTITUDE_WHITE)
               {
                  MDialog.showMessageDialog(LangUtil.get("EQUIPLIANZHIWINDOW_WHITE_EQIP_NOT_KE_YIN"),stage);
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
         this.drawViewNow();
      }
      
      private function getKeYinCfg() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc2_:String = "stage" + (this._itemData ? this._itemData.stage : 1);
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc1_,["carve","req",_loc2_]);
         _loc3_.prob = 100;
         return _loc3_;
      }
      
      private function keYinHandler(param1:MouseEvent) : void
      {
         this.submitToHandle();
      }
      
      override protected function createChildren() : void
      {
         setSize(350,349);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = CN.EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES[0];
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemBox.height = 175;
         addChild(this._itemBox);
         this._descBox = new VBox();
         this._descBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descBox.setSize(244,180);
         this._descBox.verticalGap = 5;
         this._descTextField = new EquipLineTextArea();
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
         this._textField = new TextArea2();
         this._textField.verticalAlign = true;
         this._textField.hasGlow = true;
         this._textField.paddingLeft = this._textField.paddingRight = 0;
         this._textField.setSize(260,99);
         this._textField.setPosition(85,0);
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._caiLiaoBox.addChild(this._textField);
         this._keYinBtn = BaseUtil.getButton(LangUtil.get("EQUIPLIANZHIWINDOW_KE_YIN_BUTTON_NAME"),this.keYinHandler);
         this._keYinBtn.isScale9Grid = false;
         this._keYinBtn.width = UIConfig.btn_width_four;
         this._keYinBtn.x = 50;
         this._keYinBtn.y = _height - this._keYinBtn.height - UIConfig.BORDER_GAP;
         addChild(this._keYinBtn);
         this._helpBtn = BaseUtil.getButton(LangUtil.get("EQUIPLIANZHIWINDOW_KE_YIN_HELP_BUTTON_NAME"),this.helpHandler);
         this._helpBtn.isScale9Grid = false;
         this._helpBtn.width = UIConfig.btn_width_four;
         this._helpBtn.x = _width - this._helpBtn.width - 50;
         this._helpBtn.y = this._keYinBtn.y;
         addChild(this._helpBtn);
      }
      
      public function submitToHandle() : void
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
         if(this._configInfo.needItemCnt > this._caiLiao1.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.needItemId)));
            return;
         }
         EquipManager.getInstance().showLoadingBar(LangUtil.get("EQUIPLIANZHIWINDOW_KE_YIN"),this.strengthEquip);
         ProgressView.showProgress(this.parent);
      }
      
      private function helpHandler(param1:MouseEvent) : void
      {
         if(!this._helpWindow)
         {
            this._helpWindow = new EquipKeYinHelpWindow();
            this._helpWindow.x = _width;
            this._helpWindow.y = -58;
         }
         if(this._helpWindow.parent)
         {
            removeChild(this._helpWindow);
         }
         else
         {
            API.ui.content.setDOShow(UIConfig.EQUIP_STRENGTH_WINDOW,true);
            addChild(this._helpWindow);
         }
      }
      
      private function updateXingYunRatio() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc1_:String = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0;
         if(Boolean(this._itemData) && Boolean(this._configInfo))
         {
            _loc1_ = _loc1_.replace("￥",this._configInfo.needMoney < API.dataCenter.cocoNuts ? this._configInfo.needMoney : "<font color=\'#ff0000\'>" + this._configInfo.needMoney + "</font>");
            _loc2_ = int(this._configInfo.prob);
            _loc3_ = _loc2_ + "";
            _loc1_ = _loc1_.replace("$",_loc3_);
            if(this._itemData.carve_id != 0)
            {
               _loc4_ = LangUtil.get("MTOOL_MIYIN_SHUXING") + "：";
               _loc5_ = StringTool.getCarveValueConfig(this._itemData.carve_id);
               if(_loc5_)
               {
                  if(this._itemData.carve_value == _loc5_.value_max)
                  {
                     _loc4_ += "<font color=\'#00ff00\'>" + _loc5_.name + " " + MToolTipItem.getKeYinStr(this._itemData.carve_type) + this._itemData.carve_value + "%" + LangUtil.get("MTOOTIP_MANMENGHUAN_ZHI") + "</font>";
                  }
                  else
                  {
                     _loc4_ += "<font color=\'#00ff00\'>" + _loc5_.name + " " + MToolTipItem.getKeYinStr(this._itemData.carve_type) + this._itemData.carve_value + "% （" + LangUtil.get("MTOOL_ZUIDA") + _loc5_.value_max + "%）";
                  }
                  _loc1_ = _loc4_ + "<br>" + _loc1_;
               }
            }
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
      
      public function strengthEquip() : void
      {
         ProgressView.hideProgress(this.parent);
         API.client.requestKeYing(this._itemData.position,true);
      }
   }
}

