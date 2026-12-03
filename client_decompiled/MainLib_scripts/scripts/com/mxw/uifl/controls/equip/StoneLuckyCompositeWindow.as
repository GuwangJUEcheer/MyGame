package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.items.StoneData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.HBox;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import fl.data.DataProvider;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class StoneLuckyCompositeWindow extends MUIComponent implements IEquipWindow
   {
      
      public static const NEED_STONE_NUM:int = 3;
      
      public static const LUCKY_HELP_ITEM_ID:int = 16000556;
      
      public static const LUCKY_MAX_COUNT:int = 20;
      
      public static const LUCKY_RATIO_PER_CHARM:int = 3;
      
      private var _itemData:StoneData;
      
      private var _itemDropBox:ItemDropBox;
      
      private var _resultLabel:TextArea2;
      
      private var _boxBox:HBox;
      
      private var _box1:ItemCaiLiaoBox;
      
      private var _box2:ItemCaiLiaoBox;
      
      private var _box3:ItemCaiLiaoBox;
      
      private var _luckyBox:ItemCaiLiaoBox;
      
      private var _checkBox:MCheckBox;
      
      private var _comboBox:MComboBox;
      
      private var _comboBoxLabel:MGlowLabel;
      
      private var _descTextField:EquipLineTextArea;
      
      private var _resultTextField:TextArea2;
      
      private var _needMoney:Number;
      
      public function StoneLuckyCompositeWindow()
      {
         super();
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._descTextField = new EquipLineTextArea();
         this._descTextField.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._descTextField.setSize(308,70);
         addChild(this._descTextField);
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         this._itemDropBox.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemDropBox.x = UIConfig.CONTENT_GAP;
         this._itemDropBox.y = 87;
         this._itemDropBox.setSize(83,214);
         addChild(this._itemDropBox);
         this._resultLabel = new TextArea2();
         this._resultLabel.hasGlow = true;
         this._resultLabel.setSize(30,64);
         this._resultLabel.paddingH = this._resultLabel.paddingV = 0;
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
         this._boxBox.horizontalGap = 5;
         this._boxBox.setPosition(this._resultLabel.x + this._resultLabel.width,this._itemDropBox.y);
         this._boxBox.setSize(200,65);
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
         this._box1.applyGrayFilter(false);
         this._box2.applyGrayFilter(false);
         this._box3.applyGrayFilter(false);
         this._boxBox.invalidateDisplayList();
         this._boxBox.invalidateLayout();
         var row2Y:int = this._itemDropBox.y + 71;
         this._luckyBox = new ItemCaiLiaoBox();
         this._luckyBox.setSize(56,64);
         this._luckyBox.label.text = "幸运符";
         this._luckyBox.x = this._resultLabel.x;
         this._luckyBox.y = row2Y;
         addChild(this._luckyBox);
         this._checkBox = new MCheckBoxF();
         this._checkBox.isScale9Grid = false;
         this._checkBox.width = 100;
         this._checkBox.textColor = 16777215;
         this._checkBox.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._checkBox.x = this._luckyBox.x + this._luckyBox.width + 4;
         this._checkBox.y = row2Y + 22;
         this._checkBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler,false,0,true);
         addChild(this._checkBox);
         this._comboBox = new MComboBox();
         this._comboBox.width = 42;
         this._comboBox.x = this._checkBox.x + this._checkBox.width + 2;
         this._comboBox.y = this._checkBox.y - 4;
         this._comboBox.dataProvider = new DataProvider(UIConfig.getLianXuArrByNum(LUCKY_MAX_COUNT));
         this._comboBox.enabled = false;
         this._comboBox.addEventListener(Event.CHANGE,this.comboBoxChangeHandler,false,0,true);
         addChild(this._comboBox);
         this._comboBoxLabel = new MGlowLabel();
         this._comboBoxLabel.color = 16777215;
         this._comboBoxLabel.text = "张";
         this._comboBoxLabel.setPosition(this._comboBox.x + this._comboBox.width + 2,this._checkBox.y);
         addChild(this._comboBoxLabel);
         this._resultTextField = new TextArea2();
         this._resultTextField.paddingH = 4;
         this._resultTextField.hasGlow = true;
         this._resultTextField.setPosition(this._resultLabel.x,row2Y + 74);
         this._resultTextField.setSize(220,60);
         this._resultTextField.setSkin(MPane_background);
         addChild(this._resultTextField);
         _loc1_ = this._resultTextField.textFormat;
         _loc1_.color = 16777215;
         _loc1_.leading = 2;
         this._resultTextField.textFormat = _loc1_;
         this._resultTextField.type = TextFieldType.DYNAMIC;
         this._resultTextField.textField.selectable = false;
      }
      
      public function showView() : void
      {
         this._descTextField.setText(CN.EQUIP_STONE_LUCKY_DESC);
         this._itemDropBox.dropBtn.text = CN.EQUIP_STONE_DROP_ITEM_BTN_NAMES[0];
         this.refreshLuckyBox();
         this.updateDescription();
      }
      
      public function updateView() : void
      {
      }
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this._box1.itemCell.itemData = null;
         this._box2.itemCell.itemData = null;
         this._box3.itemCell.itemData = null;
         this.validateItem(param1);
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         var _loc2_:ItemData = null;
         if(!param1)
         {
            return false;
         }
         if(ItemFactory.isItemABaoShi(param1.id))
         {
            this._itemData = param1 as StoneData;
            if(this._itemData.nextId == 0)
            {
               MDialog.showMessageDialog(CN.IS_STONE_LEVEL_MAX,stage);
               this._itemData = null;
               return false;
            }
            EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
            this._itemDropBox.itemCell.itemData = this._itemData;
            _loc2_ = StoneData(ItemFactory.createSingleItem(this._itemData.nextId));
            this._itemDropBox.resultCell.itemData = _loc2_;
            this._itemDropBox.dropBtn.text = CN.EQUIP_STONE_DROP_ITEM_BTN_NAMES[1];
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            this.refreshLuckyBox();
            this.updateDescription();
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            return true;
         }
         MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_4[2]),stage);
         return false;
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
         this.itemDatachanged(null);
      }
      
      public function backItemToEquip() : void
      {
         this._itemData = null;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
         this._itemDropBox.dropBtn.text = CN.EQUIP_STONE_DROP_ITEM_BTN_NAMES[0];
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         UIConfig.isEnableDrag = true;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         this._box1.itemCell.itemData = null;
         this._box2.itemCell.itemData = null;
         this._box3.itemCell.itemData = null;
      }
      
      public function submitToHandle() : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[2]));
            return;
         }
         if(this._itemData.count < NEED_STONE_NUM)
         {
            API.ui.addNotice(CN.EQUIP_STONE_FAIL_PROMPT_1);
            return;
         }
         if(API.dataCenter.cocoNuts < this._needMoney)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         var _loc1_:int = this._checkBox.selected ? int(this._comboBox.value) : 0;
         if(_loc1_ > 0)
         {
            var _loc2_:int = int(API.dataCenter.isBagExistItem(LUCKY_HELP_ITEM_ID));
            if(_loc2_ < _loc1_)
            {
               API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(LUCKY_HELP_ITEM_ID)));
               return;
            }
         }
         EquipManager.getInstance().showLoadingBar(CN.STONE_LOAGING_NAME,this.composeStoneLucky);
         ProgressView.showProgress(this.parent.parent);
      }
      
      public function composeStoneLucky() : void
      {
         ProgressView.hideProgress(this.parent.parent);
         if(this._itemData)
         {
            var _loc1_:int = this._checkBox.selected ? int(this._comboBox.value) : 0;
            API.ui.requestMergeStoneLucky(this._itemData.position,_loc1_);
         }
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         this._comboBox.enabled = this._checkBox.selected;
         this.updateDescription();
      }
      
      private function comboBoxChangeHandler(param1:Event) : void
      {
         if(this._checkBox.selected)
         {
            this.updateDescription();
         }
      }
      
      private function clickDropBtnHandler(param1:Event) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_.text == CN.EQUIP_STONE_DROP_ITEM_BTN_NAMES[1])
         {
            this.backItemToEquip();
            this.showView();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("UpShelfCursor");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.validateItem;
            this._box1.itemCell.itemData = null;
            this._box2.itemCell.itemData = null;
            this._box3.itemCell.itemData = null;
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
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0)) as StoneData;
            if(Boolean(this._itemData) && this._itemData.id != _loc3_)
            {
               this.backItemToEquip();
               this.showView();
               return;
            }
         }
         this.refreshLuckyBox();
         this.updateDescription();
      }
      
      private function refreshLuckyBox() : void
      {
         var _loc1_:ItemData = ItemFactory.createSingleItem(LUCKY_HELP_ITEM_ID);
         this._luckyBox.itemCell.itemData = _loc1_;
         this._luckyBox.itemCell.label = API.dataCenter.isBagExistItem(LUCKY_HELP_ITEM_ID) + "";
      }
      
      private function updateDescription() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         if(this._itemData)
         {
            _loc1_ = StringTool.getBaoShiMergeZhenqi(this._itemData.stoneLevel + 1);
            this._needMoney = _loc1_;
            _loc2_ = StringTool.getBaoShiMergeRatio(this._itemData.stoneLevel + 1);
            if(EquipManager.getInstance().enableMergeStone && this._itemData.stoneLevel > 6)
            {
               _loc2_ = 100;
            }
            _loc3_ = this._checkBox.selected ? int(this._comboBox.value) : 0;
            _loc4_ = _loc2_ + _loc3_ * LUCKY_RATIO_PER_CHARM;
            if(_loc4_ > 100)
            {
               _loc4_ = 100;
            }
            this._itemDropBox.itemCell.label = this._itemData.count + "";
            _loc5_ = API.dataCenter.cocoNuts < _loc1_ ? "<font color=\'#ff0000\'>" + _loc1_ + "</font>" : _loc1_ + "";
            _loc6_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",_loc5_);
            _loc6_ = _loc6_.replace("$",_loc4_);
         }
         else
         {
            _loc6_ = CN.EQUIP_STRENGTH_DESC_TEMPLATE_0.replace("￥",0);
            _loc6_ = _loc6_.replace("$",0);
         }
         this._resultTextField.htmlText = _loc6_;
      }
   }
}

