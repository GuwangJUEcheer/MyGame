package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.items.StoneData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class GouYuResetPanel extends MUIComponent implements IEquipWindow
   {
      
      private var _label:MLabel;
      
      private var _descBox:VBox;
      
      private var _textField:TextArea2;
      
      private var _configure:Object;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _cursor:UpShelfCursor;
      
      private var _itemBox:ItemDropBox;
      
      private var _itemData:StoneData;
      
      private var _descTextField:EquipLineTextArea;
      
      public function GouYuResetPanel()
      {
         super();
      }
      
      private function clickDropBtnHandler(param1:Event) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_.text == CN.YU_LIAN_DROP_BUTTON_NAMES[3])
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
      
      public function showView() : void
      {
         this._descTextField.setText(CN.YU_LIAN_GOU_YU_RESET_DESCS[0]);
         this._attentionTextField.setText(CN.YU_LIAN_GOU_YU_RESET_DESCS[1]);
         this._label.htmlText = CN.YU_LIAN_GOU_YU_RESET_DESCS[2];
         this._itemBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[2];
         this.updateDescription();
      }
      
      private function updateDescription() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         if(this._itemData)
         {
            this._itemBox.itemCell.label = "1";
            _loc1_ = API.dataCenter.cocoNuts < this._configure.needMoney ? "<font color=\'#ff0000\'>" + this._configure.needMoney + "</font>" : this._configure.needMoney + "";
            _loc2_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",_loc1_);
            _loc2_ = _loc2_.replace("$",this._configure.prob);
            _loc2_ = LangUtil.get("GOU_YU_SHU_XING") + "<font color=\'#00ff00\'>" + this._itemData.gouyu_attribute + "</font>\r" + _loc2_;
         }
         else
         {
            _loc2_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",0);
            _loc2_ = _loc2_.replace("$",0);
         }
         this._textField.htmlText = _loc2_;
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if(ItemFactory.isItemAGouYu(param1.id))
            {
               if(param1.count > 1)
               {
                  MDialog.showMessageDialog(CN.EQUIP_STRENGTH_FAIL_PROMPT_15,stage);
                  return false;
               }
               this._itemBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[3];
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               this._itemData = param1 as StoneData;
               this._itemBox.itemCell.itemData = param1;
               this._itemBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[3];
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               this.setConfigure();
               this.updateDescription();
               return true;
            }
            MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_4[5]),stage);
            return false;
         }
         return false;
      }
      
      public function submitToHandle() : void
      {
         if(this._itemData == null)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[5]));
            return;
         }
         this.effectFinishHandler();
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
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
         this._label.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 2);
         this._label.setSize(this._itemBox.width + this._descBox.width + UIConfig.CONTENT_GAP,20);
         this._label.color = 16748800;
         this._label.align = "center";
         this._label.adjustContent = false;
         addChild(this._label);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label.width,99);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label.y + this._label.height + 6);
         this._caiLiaoBox.setSkin(MPane_background);
         addChild(this._caiLiaoBox);
         this._textField = new TextArea2();
         this._textField.verticalAlign = this._textField.horizontalAlign = true;
         this._textField.hasGlow = true;
         this._textField.setSize(this._caiLiaoBox.width,this._caiLiaoBox.height);
         var _loc1_:TextFormat = this._textField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.align = "center";
         _loc1_.leading = 4;
         this._textField.textFormat = _loc1_;
         this._textField.setPosition(0,0);
         this._caiLiaoBox.addChild(this._textField);
         this.setConfigure();
      }
      
      private function setConfigure() : void
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         this._configure = ObjectAccessor.getFromObject(_loc1_,["jade","change","level" + (this._itemData ? this._itemData.stoneLevel : 1)]);
      }
      
      public function effectFinishHandler() : void
      {
         API.client.requestChangeJade(this._itemData.position);
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         if(this._itemData)
         {
            _loc1_ = this._itemData.position;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as StoneData;
            if(!this._itemData)
            {
               this.backItemToEquip();
               this.showView();
               return;
            }
            this._itemBox.itemCell.itemData = this._itemData;
            this.updateDescription();
         }
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._itemBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[2];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemBox.itemCell.itemData = null;
         UIConfig.isEnableDrag = true;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         this.updateDescription();
      }
   }
}

