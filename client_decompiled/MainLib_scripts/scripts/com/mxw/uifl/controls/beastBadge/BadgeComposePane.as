package com.mxw.uifl.controls.beastBadge
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.equip.ItemDropBox;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class BadgeComposePane extends Sprite
   {
      
      private var _fu1:ItemCaiLiaoBox;
      
      private var _height:uint;
      
      private var _width:uint;
      
      private var _configInfo:Object;
      
      private var _tipLabel:TextArea2;
      
      private var _itemBox:ItemDropBox;
      
      private var _itemData:*;
      
      public function BadgeComposePane(param1:uint, param2:uint)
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
         if(_loc2_.text == LangUtil.get("BEASTBADGE_GET_BTN"))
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
         this.validateItem(param1);
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(!param1)
         {
            return false;
         }
         if(ItemType.isHuiZhang(param1.id))
         {
            if(param1.crashTime > 0)
            {
               MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_10[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_10[2]),stage);
               return false;
            }
            if(EqpData(param1).nextId == 0)
            {
               MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_11[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_11[1]),stage);
               return false;
            }
            this._itemData = param1 as EqpData;
            this._itemBox.dropBtn.text = LangUtil.get("BEASTBADGE_GET_BTN");
            CursorManager.getInstance().hideCursorUI("UpShelfCursor");
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
            UIConfig.isEnableDrag = false;
            this.updateView();
            return true;
         }
         MDialog.showMessageDialog(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_4[0],LangUtil.get("EQUIPMENT_EQUIP_HZ")),stage);
         return false;
      }
      
      public function upgradeEquipWhenLoaded() : void
      {
         ProgressView.hideProgress(this.parent);
         API.client.requestStageUpHuiZhang(this._itemData.position);
      }
      
      private function init() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:MPane_background = null;
         var _loc4_:TextArea2 = null;
         this._tipLabel = new TextArea2(UIConfig.UI_ORANGE);
         this._tipLabel.htmlText = LangUtil.get("BEASTBADGE_CREATE_TIP");
         this._tipLabel.adjustContent = false;
         this._tipLabel.width = 330;
         this._tipLabel.height = 100;
         this._tipLabel.setPosition(UIConfig.TEXT_GAP,UIConfig.TEXT_GAP);
         addChild(this._tipLabel);
         _loc1_ = new LineHPicF();
         _loc1_.x = 10;
         _loc1_.y = 100;
         _loc1_.width = this._width - 8;
         addChild(_loc1_);
         this._itemBox = new ItemDropBox(true);
         this._itemBox.itemCell.dropItemFun = this.dropItemHandler;
         this._itemBox.dropBtn.text = LangUtil.get("BEASTBADGE_INPUT_BTN");
         this._itemBox.setPosition(10,_loc1_.y + 5);
         this._itemBox.setSize(80,this._height - _loc1_.y - 10);
         addChild(this._itemBox);
         _loc2_ = new MPane_background();
         _loc2_.width = this._width - this._itemBox.width - 20;
         _loc2_.height = 80;
         _loc2_.y = this._itemBox.y + this._itemBox.height - _loc2_.height;
         _loc2_.x = this._itemBox.x + this._itemBox.width + 5;
         addChild(_loc2_);
         var _loc3_:TextArea2 = new TextArea2(UIConfig.UI_ORANGE);
         _loc3_.htmlText = LangUtil.get("BEASTBADGE_CREATE_TIP1");
         _loc3_.adjustContent = false;
         _loc3_.width = _loc2_.width;
         _loc3_.height = 45;
         _loc3_.setPosition(_loc2_.x + 2,_loc2_.y - _loc3_.height);
         addChild(_loc3_);
         _loc4_ = new TextArea2(UIConfig.UI_ORANGE);
         _loc4_.htmlText = LangUtil.get("BEASTBADGE_CREATE_TIP2");
         _loc4_.adjustContent = false;
         _loc4_.width = _loc2_.width;
         _loc4_.height = _loc2_.height;
         _loc4_.setPosition(_loc2_.x + 2,_loc2_.y + 2);
         addChild(_loc4_);
         this._fu1 = new ItemCaiLiaoBox(false);
         this._fu1.setSize(70,88);
         this._fu1.setPosition(this._itemBox.x + this._itemBox.width + 20,_loc1_.y + 10);
         this._fu1.label.text = LangUtil.get("BEASTBADGE_STONE");
         addChild(this._fu1);
         this.addEventListeners();
         this.showView();
      }
      
      private function addEventListeners() : void
      {
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
      }
      
      public function updateView(param1:Event = null) : void
      {
         this._configInfo = StringTool.getHuiZhangStageUpconfig(this._itemData ? EqpData(this._itemData).id : 2);
         this._itemBox.itemCell.itemData = this._itemData;
         var _loc2_:ItemData = this._itemData ? ItemFactory.getHuiZhangUpgradeItemData(this._itemData as EqpData) : null;
         this._itemBox.resultCell.itemData = _loc2_;
         if(!this._configInfo)
         {
            return;
         }
         var _loc3_:ItemData = ItemFactory.createSingleItem(this._configInfo.needItemId);
         this._fu1.itemCell.itemData = _loc3_;
         this._fu1.itemCell.label = String(this._configInfo.needItemCnt);
         this.validateCaiLiao();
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
      
      private function validateCaiLiao() : void
      {
         if(Boolean(this._configInfo) && this._fu1.count >= this._configInfo.needItemCnt)
         {
            this._fu1.applyGrayFilter(false);
         }
         else
         {
            this._fu1.applyGrayFilter(true);
         }
      }
      
      public function upgradeEquip() : void
      {
         if(!this._itemData)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_6[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_6[1]));
            return;
         }
         if(this._itemData.nextId == 0)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_11[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_11[1]));
            return;
         }
         if(this._fu1.count < this._configInfo.needItemCnt)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configInfo.needItemId)));
            return;
         }
         if(this._configInfo.needMoney > API.dataCenter.cocoNuts)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         EquipManager.getInstance().showLoadingBar(CN.STAGE_UP_LOAGING_NAME,this.upgradeEquipWhenLoaded);
         ProgressView.showProgress(this.parent);
      }
      
      public function itemDatachanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         if(this._itemData)
         {
            _loc2_ = int(this._itemData.position);
            this._itemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc2_,0)) as EqpData;
            if(!this._itemData)
            {
               this.backItemToEquip();
               return;
            }
         }
         this.updateView();
      }
      
      private function romoveEventListeners() : void
      {
         this._itemBox.dropBtn.addEventListener(MouseEvent.CLICK,this.clickDropBtnHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDatachanged);
      }
      
      public function backItemToEquip() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._itemData = null;
         this._itemBox.itemCell.itemData = null;
         this._itemBox.resultCell.itemData = null;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         this._fu1.applyGrayFilter();
         this._fu1.itemCell.itemData = null;
         this._itemBox.dropBtn.text = LangUtil.get("BEASTBADGE_INPUT_BTN");
      }
   }
}

