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
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.HBox;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class GouYuCompositePanel extends MUIComponent implements IEquipWindow
   {
      
      private var _itemDropBox:ItemDropBox;
      
      private var _resultLabel:TextArea2;
      
      private var _attenionField:TextArea2;
      
      private var _boxBox:HBox;
      
      private var _box1:ItemCaiLiaoBox;
      
      private var _box2:ItemCaiLiaoBox;
      
      private var _box3:ItemCaiLiaoBox;
      
      private var _box4:ItemCaiLiaoBox;
      
      private var _configure:Object;
      
      private var _resultTextField:TextArea2;
      
      private var _itemData:StoneData;
      
      private var _descTextField:EquipLineTextArea;
      
      public function GouYuCompositePanel()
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
         var _loc2_:ItemData = null;
         if(param1[0] > 0)
         {
            _loc2_ = ItemFactory.createSingleItem(param1[1]);
            this._box1.itemCell.itemData = _loc2_;
            _loc2_.count = param1[0];
            this._box1.itemCell.label = param1[0] + "";
         }
         else
         {
            this._box1.itemCell.itemData = null;
         }
         if(param1[3] > 0)
         {
            _loc2_ = ItemFactory.createSingleItem(param1[4]);
            this._box2.itemCell.itemData = _loc2_;
            _loc2_.count = param1[3];
            this._box2.itemCell.label = param1[3] + "";
         }
         else
         {
            this._box2.itemCell.itemData = null;
         }
         if(param1[6] > 0)
         {
            _loc2_ = ItemFactory.createSingleItem(param1[7]);
            this._box3.itemCell.itemData = _loc2_;
            _loc2_.count = param1[6];
            this._box3.itemCell.label = param1[6] + "";
         }
         else
         {
            this._box3.itemCell.itemData = null;
         }
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         this.updateView();
      }
      
      public function updateView() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this._itemData)
         {
            _loc1_ = this._itemData.position;
            _loc2_ = this._itemData.id;
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc1_,0)) as StoneData;
            if(Boolean(this._itemData) && this._itemData.id != _loc2_)
            {
               this.backItemToEquip();
               this.showView();
               return;
            }
            this.updateDescription();
         }
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this.validateItem(param1);
      }
      
      public function showView() : void
      {
         this._box4.itemCell.itemData = ItemFactory.createSingleItem(this._configure.needItemId);
         this._box4.itemCell.label = " ";
         this._itemDropBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[2];
         this._descTextField.setText(CN.YU_LIAN_GOU_YU_COMPOSITE_DESCS[0]);
         this._attenionField.htmlText = CN.YU_LIAN_GOU_YU_COMPOSITE_DESCS[1];
         this.updateDescription();
      }
      
      private function updateDescription() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         var _loc3_:int = 0;
         if(this._itemData)
         {
            _loc1_ = API.dataCenter.cocoNuts < this._configure.needMoney ? "<font color=\'#ff0000\'>" + this._configure.needMoney + "</font>" : this._configure.needMoney + "";
            _loc2_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",_loc1_);
            if(this._itemDropBox.itemCell.itemData)
            {
               this._itemDropBox.itemCell.label = this._itemData.count + "";
            }
            _loc3_ = this.getNeedItemCout();
            this._box4.itemCell.label = _loc3_ + "";
            if(this._box4.count < _loc3_)
            {
               this._box4.applyGrayFilter();
            }
            else
            {
               this._box4.applyGrayFilter(false);
            }
            _loc2_ = _loc2_.replace("$",this._configure.prob);
            this._resultTextField.htmlText = _loc2_;
         }
         else
         {
            _loc2_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",0);
            _loc2_ = _loc2_.replace("$",0);
            this._box4.itemCell.label = " ";
            this._box4.applyGrayFilter();
         }
         this._resultTextField.htmlText = CN.YU_LIAN_GOU_YU_COMPOSITE_DESCS[2] + "<br/>" + _loc2_;
      }
      
      public function submitToHandle() : void
      {
         if(this._itemData == null)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[5]));
            return;
         }
         if(this._itemData.count < 3)
         {
            API.ui.addNotice(CN.EQUIP_STRENGTH_FAIL_PROMPT_16);
            return;
         }
         if(this.getNeedItemCout() > this._box4.count)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],this._box4.label.text));
            return;
         }
         ProgressView.showProgress(this.parent.parent);
         EquipManager.getInstance().showLoadingBar(CN.GOU_YU_COMPOSITE_NAME,this.effectFinishHandler);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descTextField.width = 336;
         this._descTextField.setSize(336,75);
         addChild(this._descTextField);
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemDropBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemDropBox.x = UIConfig.CONTENT_GAP;
         this._itemDropBox.y = 87;
         this._itemDropBox.setSize(83,220);
         addChild(this._itemDropBox);
         this._resultLabel = new TextArea2();
         this._resultLabel.paddingH = this._resultLabel.paddingV = 0;
         this._resultLabel.setSize(27,70);
         this._resultLabel.hasGlow = true;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 12;
         _loc1_.leading = 2;
         _loc1_.bold = true;
         _loc1_.color = 16748800;
         this._resultLabel.textFormat = _loc1_;
         this._resultLabel.x = this._itemDropBox.x + this._itemDropBox.width + 4;
         this._resultLabel.y = this._itemDropBox.y;
         addChild(this._resultLabel);
         this._resultLabel.text = CN.EQUIP_STONE_TEXTS[0];
         this._boxBox = new HBox();
         this._boxBox.horizontalGap = 3;
         this._boxBox.setPosition(this._resultLabel.x + this._resultLabel.width - 10,this._itemDropBox.y - 4);
         this._boxBox.setSize(240,90);
         addChild(this._boxBox);
         this._box1 = new ItemCaiLiaoBox();
         this._box1.setSize(56,64);
         this._box1.label.text = CN.EQUIP_STONE_TEXTS[1];
         this._boxBox.addContentChild(this._box1);
         this._box2 = new ItemCaiLiaoBox();
         this._box2.setSize(56,64);
         this._box2.label.text = CN.EQUIP_STONE_TEXTS[2];
         this._boxBox.addContentChild(this._box2);
         this._box3 = new ItemCaiLiaoBox();
         this._box3.setSize(56,64);
         this._box3.label.text = CN.EQUIP_STONE_TEXTS[3];
         this._boxBox.addContentChild(this._box3);
         this._box4 = new ItemCaiLiaoBox(true);
         this._box4.setSize(60,88);
         this._box4.label.text = CN.EQUIP_STONE_TEXTS[4];
         this._boxBox.addContentChild(this._box4);
         this._box1.applyGrayFilter(false);
         this._box2.applyGrayFilter(false);
         this._box3.applyGrayFilter(false);
         this._box4.applyGrayFilter();
         this._boxBox.invalidateDisplayList();
         this._boxBox.invalidateLayout();
         this._attenionField = new TextArea2();
         this._attenionField.paddingH = 4;
         this._attenionField.hasGlow = true;
         this._attenionField.setPosition(this._resultLabel.x,this._resultLabel.y + this._resultLabel.height + 13);
         this._attenionField.setSize(247,75);
         this._attenionField.setSkin(MPane_background);
         addChild(this._attenionField);
         this._resultTextField = new TextArea2();
         this._resultTextField.paddingH = 4;
         this._resultTextField.hasGlow = true;
         this._resultTextField.setPosition(this._resultLabel.x,this._attenionField.y + this._attenionField.height + UIConfig.BORDER_GAP);
         this._resultTextField.setSize(247,58);
         this._resultTextField.setSkin(MPane_background);
         addChild(this._resultTextField);
         _loc1_ = this._attenionField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.leading = 2;
         this._resultTextField.textFormat = this._attenionField.textFormat = _loc1_;
         this.setConfigure();
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if(ItemFactory.isItemAGouYu(param1.id))
            {
               if(param1.nextId == 0)
               {
                  MDialog.showMessageDialog(CN.EQUIP_STRENGTH_FAIL_PROMPT_17,stage);
                  return false;
               }
               CursorManager.getInstance().hideCursorUI("UpShelfCursor");
               this._itemData = param1 as StoneData;
               this._itemDropBox.itemCell.itemData = param1;
               this._box4.itemCell.itemData = ItemFactory.createSingleItem(this._configure.needItemId);
               this._itemDropBox.resultCell.itemData = StoneData(ItemFactory.createSingleItem(param1.nextId));
               this._itemDropBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[3];
               this.setConfigure();
               this.updateDescription();
               UIConfig.isDropItem = false;
               UIConfig.dropValidateFun = null;
               UIConfig.isEnableDrag = false;
               return true;
            }
            MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_4[5]),stage);
            return false;
         }
         return false;
      }
      
      private function setConfigure() : void
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         this._configure = ObjectAccessor.getFromObject(_loc1_,["jade","merge","level" + (this._itemData ? this._itemData.stoneLevel + 1 : 2)]);
         this._configure.needMoney = 0;
      }
      
      private function getNeedItemCout() : int
      {
         var _loc1_:int = this._configure.needItemCnt * Math.floor(this._itemData.count / 3);
         return _loc1_ > 0 ? _loc1_ : int(this._configure.needItemCnt);
      }
      
      public function effectFinishHandler() : void
      {
         ProgressView.hideProgress(this.parent.parent);
         API.client.requestMergeJade(this._itemData.position);
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         this._itemDropBox.dropBtn.text = CN.YU_LIAN_DROP_BUTTON_NAMES[2];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         this._box1.itemCell.itemData = null;
         this._box2.itemCell.itemData = null;
         this._box3.itemCell.itemData = null;
         this._box4.itemCell.label = " ";
         this._box4.applyGrayFilter();
         UIConfig.isEnableDrag = true;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
      }
   }
}

