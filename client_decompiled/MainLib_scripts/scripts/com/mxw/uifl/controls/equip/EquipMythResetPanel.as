package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.VBox;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class EquipMythResetPanel extends MUIComponent implements IEquipWindow
   {
      
      private var _itemBox:ItemDropBox;
      
      private var _itemData:EqpData;
      
      private var _introBox:VBox;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _attentionTextField:EquipLineTextArea;
      
      private var _label1:MGlowLabel;
      
      private var _caiLiaoBox:MUIComponent;
      
      private var _textField:TextArea2;
      
      private var _resetWuxingBtn:MButton3;
      
      private var _resetForgeBtn:MButton3;
      
      public function EquipMythResetPanel()
      {
         super();
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:TextFormat = null;
         super.createChildren();
         setSize(350,349);
         this._itemBox = new ItemDropBox();
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = "放入装备";
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemBox.height = 175;
         addChild(this._itemBox);
         this._introBox = new VBox();
         this._introBox.setPosition(this._itemBox.x + this._itemBox.width + UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._introBox.setSize(244,180);
         this._introBox.verticalGap = 8;
         this._descTextField = new EquipLineTextArea();
         this._introBox.addContentChild(this._descTextField);
         this._attentionTextField = new EquipLineTextArea();
         this._introBox.addContentChild(this._attentionTextField);
         this._introBox.horizontalScrollPolicy = this._introBox.verticalScrollPolicy = "off";
         addChild(this._introBox);
         this._descTextField.setSize(244,88);
         this._attentionTextField.setSize(244,82);
         this._label1 = new MGlowLabel();
         this._label1.text = "神话重置说明";
         this._label1.setPosition(UIConfig.CONTENT_GAP,this._itemBox.y + this._itemBox.height + 4);
         this._label1.setSize(width - UIConfig.CONTENT_GAP * 2,20);
         this._label1.color = 16748800;
         this._label1.align = "center";
         this._label1.adjustContent = false;
         addChild(this._label1);
         this._caiLiaoBox = new MUIComponent();
         this._caiLiaoBox.setSize(this._label1.width,72);
         this._caiLiaoBox.setPosition(UIConfig.CONTENT_GAP,this._label1.y + this._label1.height + 6);
         this._caiLiaoBox.setSkin(MPane_background);
         addChild(this._caiLiaoBox);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.setSize(300,56);
         _loc1_ = this._textField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.leading = 4;
         this._textField.textFormat = _loc1_;
         this._textField.setPosition(20,10);
         this._textField.type = TextFieldType.DYNAMIC;
         this._textField.textField.selectable = false;
         this._caiLiaoBox.addChild(this._textField);
         this._resetWuxingBtn = BaseUtil.getButton("五行重置",this.resetWuxingHandler);
         this._resetWuxingBtn.width = UIConfig.btn_width_four;
         this._resetWuxingBtn.x = 55;
         this._resetWuxingBtn.y = _height - this._resetWuxingBtn.height - UIConfig.BORDER_GAP;
         addChild(this._resetWuxingBtn);
         this._resetForgeBtn = BaseUtil.getButton("锻造重置",this.resetForgeHandler);
         this._resetForgeBtn.width = UIConfig.btn_width_four;
         this._resetForgeBtn.x = _width - this._resetForgeBtn.width - 55;
         this._resetForgeBtn.y = this._resetWuxingBtn.y;
         addChild(this._resetForgeBtn);
      }
      
      public function showView() : void
      {
         this.updateView();
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:EqpData = null;
         if(this._itemData)
         {
            _loc1_ = this._itemData.position;
            _loc2_ = this._itemData.id;
            _loc3_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as EqpData;
            if(_loc3_ && (_loc2_ <= 0 || _loc3_.id == _loc2_))
            {
               this._itemData = _loc3_;
               this._itemBox.itemCell.itemData = this._itemData;
            }
            else
            {
               this.clearSelectedItem();
            }
         }
         this.updateDescription();
      }
      
      private function updateDescription() : void
      {
         this._descTextField.setText("<font color=\'#ff9100\'>神话重置说明：</font><br/>1：五行重置仅重置当前装备五行属性<br/>2：锻造重置将清除整件装备的神话锻造成果<br/><font color=\'#ffffff\'>当前五行属性：</font><font color=\'#00ff00\'>" + this.getCurrentWuxingText() + "</font>");
         this._attentionTextField.setText("<font color=\'#ff9100\'>注意：</font><br/><font color=\'#ffffff\'>请先放入一件已经进行过神话锻造的装备。<br/>重置功能会消耗专用材料。<br/>重置需消耗一定量的金币。</font>");
         this._textField.htmlText = "五行重置：仅变更五行，不清除神话属性<br/>锻造重置：清空神话属性、次数、特技和五行<br/>本次操作金币消耗：5,000,000";
      }
      
      private function getCurrentWuxingText() : String
      {
         var _loc1_:String = null;
         if(!this._itemData)
         {
            return "未放入装备";
         }
         switch(this._itemData.mythWuxing)
         {
            case 1:
               _loc1_ = "水";
               break;
            case 2:
               _loc1_ = "风";
               break;
            case 3:
               _loc1_ = "火";
               break;
            case 4:
               _loc1_ = "土";
               break;
            case 5:
               _loc1_ = "雷";
               break;
            default:
               return "无";
         }
         if(this._itemData.mythWuxingLevel > 0)
         {
            _loc1_ += " Lv." + this._itemData.mythWuxingLevel;
         }
         return _loc1_;
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         var _loc2_:EqpData = null;
         if(param1)
         {
            _loc2_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(param1.position,0)) as EqpData;
            this._itemData = _loc2_ ? _loc2_ : param1 as EqpData;
            if(!this._itemData || this._itemData.mythForgeCount <= 0)
            {
               MDialog.showMessageDialog("只有已进行神话锻造的装备才可重置",stage);
               return false;
            }
            this._itemBox.itemCell.itemData = this._itemData;
            this._itemBox.dropBtn.text = "取回装备";
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            this.updateDescription();
            return true;
         }
         return false;
      }
      
      public function operationResultHandler(param1:Object) : void
      {
      }
      
      public function submitToHandle() : void
      {
      }
      
      public function backItemToEquip() : void
      {
         this.clearSelectedItem();
         this.updateDescription();
      }
      
      private function clearSelectedItem() : void
      {
         this._itemData = null;
         this._itemBox.itemCell.itemData = null;
         this._itemBox.dropBtn.text = "放入装备";
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         if(this._itemBox.dropBtn.text == "取回装备")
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
      
      private function resetWuxingHandler(param1:MouseEvent) : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice("请先放入需要五行重置的装备");
            return;
         }
         API.client.requestResetMythWuxing(this._itemData.position);
      }
      
      private function resetForgeHandler(param1:MouseEvent) : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice("请先放入需要锻造重置的装备");
            return;
         }
         API.client.requestResetMythForge(this._itemData.position);
      }
   }
}

