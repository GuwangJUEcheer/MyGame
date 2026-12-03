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
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class YuLianUpgragePanel extends MUIComponent implements IEquipWindow
   {
      
      private var _itemDropBox:ItemDropBox;
      
      private var _descBox:VBox;
      
      private var _textField1:EquipLineTextArea;
      
      private var _textField2:EquipLineTextArea;
      
      private var _textField3:EquipLineTextArea;
      
      private var _configure:Object;
      
      private var _resultTextField:TextArea2;
      
      private var _itemData:EqpData;
      
      public function YuLianUpgragePanel()
      {
         super();
      }
      
      public function showView() : void
      {
         this._itemDropBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[0];
         this._textField1.setText(CN.YU_LIAN_JIN_JIE_DESCS[0]);
         this._textField2.setText(CN.YU_LIAN_JIN_JIE_DESCS[1]);
         this._textField3.setText(CN.YU_LIAN_JIN_JIE_DESCS[2]);
         this.updateDescription();
      }
      
      private function clickDropBtnHandler(param1:Event) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_.text == CN.YU_LIAN_DROP_BUTTON_NAMES[1])
         {
            this.backItemToEquip();
            this.showView();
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
            if(ItemFactory.isItemAYuLian(param1.id))
            {
               if(param1.nextId == 0)
               {
                  MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_11[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_11[2]),stage);
                  return false;
               }
               this._itemDropBox.itemCell.itemData = param1;
               this._itemDropBox.resultCell.itemData = ItemFactory.getEquipUpgradeItemData(param1 as EqpData);
               this._itemData = param1 as EqpData;
               this._itemDropBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[1];
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               this.setConfigure();
               this.updateDescription();
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               return true;
            }
            MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_4[4]),stage);
            return false;
         }
         return false;
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         if(this._itemData)
         {
            _loc1_ = this._itemData.position;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as EqpData;
            if(!this._itemData)
            {
               this.backItemToEquip();
               this.showView();
               return;
            }
            this._itemDropBox.itemCell.itemData = this._itemData;
            this._itemDropBox.resultCell.itemData = ItemFactory.getEquipUpgradeItemData(this._itemData as EqpData);
            this.setConfigure();
            this.updateDescription();
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemDropBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemDropBox.x = UIConfig.CONTENT_GAP;
         this._itemDropBox.y = UIConfig.CONTENT_GAP;
         this._itemDropBox.setSize(83,214);
         addChild(this._itemDropBox);
         this._descBox = new VBox();
         this._descBox.setPosition(this._itemDropBox.x + this._itemDropBox.width + UIConfig.CONTENT_GAP,this._itemDropBox.y);
         this._descBox.setSize(244,this._itemDropBox.height);
         this._descBox.verticalGap = 5;
         this._descBox.horizontalScrollPolicy = this._descBox.verticalScrollPolicy = "off";
         addChild(this._descBox);
         this._textField1 = new EquipLineTextArea();
         this._textField2 = new EquipLineTextArea();
         this._textField3 = new EquipLineTextArea();
         this._textField3.line.visible = false;
         this._textField1.setSize(244,75);
         this._textField2.setSize(244,75);
         this._textField3.setSize(244,52);
         this._descBox.addContentChild(this._textField1);
         this._descBox.addContentChild(this._textField2);
         this._descBox.addContentChild(this._textField3);
         this._resultTextField = new TextArea2();
         this._resultTextField.verticalAlign = this._resultTextField.horizontalAlign = true;
         this._resultTextField.algin = "center";
         this._resultTextField.hasGlow = true;
         this._resultTextField.setSkin(MPane_background);
         this._resultTextField.setSize(this._itemDropBox.width + this._descBox.width + UIConfig.CONTENT_GAP,83);
         this._resultTextField.setPosition(this._itemDropBox.x,this._itemDropBox.y + this._itemDropBox.height + UIConfig.BORDER_GAP);
         addChild(this._resultTextField);
      }
      
      public function effectFinishHandler() : void
      {
         ProgressView.hideProgress(this.parent.parent);
         API.client.requestSpecialStageUp(this._itemData.position);
      }
      
      public function submitToHandle() : void
      {
         if(this._itemData == null)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[4]));
            return;
         }
         if(this._itemData.nextId == 0)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_11[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_11[2]));
            return;
         }
         if(Boolean(this._configure) && API.dataCenter.cocoNuts < this._configure.needMoney)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         ProgressView.showProgress(this.parent.parent);
         EquipManager.getInstance().showLoadingBar(CN.YU_LIAN_JIN_JIE_NAME,this.effectFinishHandler);
      }
      
      private function setConfigure() : void
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         this._configure = ObjectAccessor.getFromObject(_loc1_,["special","stageup","stage" + (this._itemData.stage + 1)]);
      }
      
      private function updateDescription() : void
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         var _loc3_:String = null;
         if(Boolean(this._itemData) && Boolean(this._configure))
         {
            _loc1_ = int(this._configure.needMoney);
            _loc2_ = API.dataCenter.cocoNuts < _loc1_ ? "<font color=\'#ff0000\'>" + _loc1_ + "</font>" : _loc1_ + "";
            _loc3_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",_loc2_);
            _loc3_ = _loc3_.replace("$",this._configure.prob);
            this._resultTextField.htmlText = _loc3_;
         }
         else
         {
            _loc3_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",0);
            _loc3_ = _loc3_.replace("$",0);
            this._resultTextField.htmlText = _loc3_;
         }
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._itemDropBox.itemCell.label = " ";
         this._itemDropBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         UIConfig.isEnableDrag = true;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
      }
   }
}

