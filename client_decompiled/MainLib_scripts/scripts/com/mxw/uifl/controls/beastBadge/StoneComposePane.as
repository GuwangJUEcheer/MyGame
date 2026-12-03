package com.mxw.uifl.controls.beastBadge
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.items.StoneData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.equip.ItemDropBox;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class StoneComposePane extends Sprite
   {
      
      private var _height:int;
      
      private var _width:int;
      
      private var _itemDropBox:ItemDropBox;
      
      private var _successCell:SimpleItemCell;
      
      private var _leftCell:SimpleItemCell;
      
      private var _configInfo:Object;
      
      private var _itemData:StoneData;
      
      public function StoneComposePane(param1:uint, param2:uint)
      {
         super();
         this._width = param1;
         this._height = param2;
         this.init();
      }
      
      public function showView() : void
      {
         this.backItemToEquip();
         this.updateView();
      }
      
      private function clickDropBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.currentTarget as MButton3;
         if(_loc2_.text == LangUtil.get("CREATESTONE_GET_BTN"))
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
      
      public function dropItemHandler(param1:ItemData, param2:SimpleItemCell) : void
      {
         this._successCell.itemData = null;
         this._leftCell.itemData = null;
         this.validateItem(param1);
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         var _loc2_:ItemData = null;
         if(!param1)
         {
            return false;
         }
         if(ItemType.isItemHuiZhangShi(param1.id))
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
            this._itemDropBox.itemCell.label = String(this._itemData.count);
            _loc2_ = StoneData(ItemFactory.createSingleItem(this._itemData.nextId));
            this._itemDropBox.resultCell.itemData = _loc2_;
            this._itemDropBox.dropBtn.text = LangUtil.get("CREATESTONE_GET_BTN");
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            API.client.requestHuoDong_activeList();
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            return true;
         }
         MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],LangUtil.get("BEASTBADGE_STONE")),stage);
         return false;
      }
      
      public function updateResultAndLeftCel(param1:int, param2:int, param3:int, param4:int) : void
      {
         this._successCell.itemData = ItemFactory.createSingleItem(param2);
         this._successCell.itemData.count = param1;
         this._successCell.label = param1.toString();
         this._leftCell.itemData = ItemFactory.createSingleItem(param4);
         this._leftCell.itemData.count = param3;
         this._leftCell.label = param3.toString();
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
      }
      
      public function updateView(param1:Event = null) : void
      {
         this._configInfo = StringTool.getStageUpEquipConfig(this._itemData ? int(EqpData(this._itemData).stage + 1) : 2);
         this._itemDropBox.itemCell.itemData = this._itemData;
         var _loc2_:ItemData = this._itemData ? ItemFactory.getEquipUpgradeItemData(this._itemData as EqpData) : null;
         this._itemDropBox.resultCell.itemData = _loc2_;
      }
      
      private function init() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:MPane_background = null;
         var _loc5_:TextArea2 = null;
         var _loc1_:TextArea2 = new TextArea2(UIConfig.UI_ORANGE);
         _loc1_.htmlText = LangUtil.get("CREATESTONE_TIP");
         _loc1_.adjustContent = false;
         _loc1_.width = 330;
         _loc1_.height = 100;
         _loc1_.setPosition(UIConfig.TEXT_GAP,UIConfig.TEXT_GAP);
         addChild(_loc1_);
         _loc2_ = new LineHPicF();
         _loc2_.x = 10;
         _loc2_.y = 100;
         _loc2_.width = this._width - 8;
         addChild(_loc2_);
         this._itemDropBox = new ItemDropBox(true);
         this._itemDropBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemDropBox.dropBtn.text = LangUtil.get("CREATESTONE_INPUT_BTN");
         this._itemDropBox.setPosition(10,_loc2_.y + 5);
         this._itemDropBox.setSize(80,this._height - _loc2_.y - 10);
         this._itemDropBox.dropBtn.width = UIConfig.btn_width_four + 5;
         addChild(this._itemDropBox);
         _loc3_ = new MPane_background();
         _loc3_.width = this._width - this._itemDropBox.width - 20;
         _loc3_.height = 80;
         _loc3_.y = this._itemDropBox.y + this._itemDropBox.height - _loc3_.height;
         _loc3_.x = this._itemDropBox.x + this._itemDropBox.width + 5;
         addChild(_loc3_);
         var _loc4_:TextArea2 = new TextArea2(UIConfig.UI_GREEN);
         _loc4_.htmlText = LangUtil.get("CREATESTONE_TIP1");
         _loc4_.adjustContent = false;
         _loc4_.width = _loc3_.width;
         _loc4_.height = 45;
         _loc4_.setPosition(_loc3_.x + 2,_loc3_.y - _loc4_.height);
         addChild(_loc4_);
         _loc5_ = new TextArea2(UIConfig.UI_WHITE);
         _loc5_.htmlText = LangUtil.get("CREATESTONE_TIP2");
         _loc5_.adjustContent = false;
         _loc5_.width = _loc3_.width;
         _loc5_.height = _loc3_.height;
         _loc5_.setPosition(_loc3_.x + 3,_loc3_.y + 2);
         addChild(_loc5_);
         var _loc6_:MGlowLabel = this.createLabel(_loc3_.x + 10,this._itemDropBox.y + 2,LangUtil.get("CREATESTONE_RESULT"));
         _loc6_.setSize(18,50);
         var _loc7_:MGlowLabel = this.createLabel(_loc6_.x + 40,this._itemDropBox.y + 2,LangUtil.get("CREATESTONE_SUCCESS"));
         _loc7_.setSize(50,15);
         var _loc8_:MGlowLabel = this.createLabel(_loc6_.x + 100,this._itemDropBox.y + 2,LangUtil.get("CREATESTONE_LEFT"));
         _loc8_.setSize(50,15);
         this._successCell = new SimpleItemCell();
         this._successCell.setPosition(_loc7_.x + 1,_loc7_.y + 18);
         addChild(this._successCell);
         this._leftCell = new SimpleItemCell();
         this._leftCell.setPosition(_loc8_.x + 1,_loc8_.y + 18);
         addChild(this._leftCell);
         this.addEventListensers();
         this.showView();
      }
      
      private function createLabel(param1:Number, param2:Number, param3:String) : MGlowLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.color = UIConfig.UI_ORANGE;
         _loc4_.setPosition(param1,param2);
         _loc4_.adjustContent = false;
         _loc4_.bold = true;
         _loc4_.text = param3;
         addChild(_loc4_);
         return _loc4_;
      }
      
      public function submitToHandle() : void
      {
         if(this._itemData)
         {
            if(this._itemData.count < 3)
            {
               API.ui.addNotice(CN.EQUIP_STONE_FAIL_PROMPT_1);
               return;
            }
            EquipManager.getInstance().showLoadingBar(CN.STONE_LOAGING_NAME,this.composeStone);
            ProgressView.showProgress(this.parent.parent);
         }
         else
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],LangUtil.get("BEASTBADGE_STONE")));
         }
      }
      
      public function dispose() : void
      {
         this._itemData = null;
         this.romoveEventListeners();
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      public function composeStone() : void
      {
         ProgressView.hideProgress(this.parent.parent);
         if(this._itemData)
         {
            API.client.requestMergeHuiZhangStone(this._itemData.position);
         }
      }
      
      private function addEventListensers() : void
      {
         this._itemDropBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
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
         }
      }
      
      private function romoveEventListeners() : void
      {
         this._itemDropBox.dropBtn.removeEventListener(MouseEvent.CLICK,this.clickDropBtnHandler);
      }
      
      private function backItemToEquip() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemData = null;
         this._itemDropBox.itemCell.itemData = null;
         this._itemDropBox.resultCell.itemData = null;
         this._successCell.itemData = null;
         this._leftCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._itemDropBox.dropBtn.text = LangUtil.get("CREATESTONE_INPUT_BTN");
      }
   }
}

