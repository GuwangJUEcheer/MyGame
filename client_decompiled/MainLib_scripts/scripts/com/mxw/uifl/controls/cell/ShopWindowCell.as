package com.mxw.uifl.controls.cell
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.display.MSprite;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class ShopWindowCell extends MSprite
   {
      
      public var coinMc:Sprite;
      
      protected var forbiddenIcon:Sprite;
      
      public var itemTooltip:MToolTipItem;
      
      private var value:*;
      
      private var itemObject:Object;
      
      public var itemIcon:Sprite;
      
      public var coinBg:Sprite;
      
      public var itemPrice:TextField;
      
      public var itemName:TextField;
      
      public function ShopWindowCell()
      {
         super();
         this.init();
      }
      
      private function onDatReady(param1:Event) : void
      {
         if(this.value)
         {
            this.value.removeEventListener(ItemData.COMPELTE,this.onDatReady);
            this.showIcon();
         }
      }
      
      private function getEquipedItem() : Object
      {
         var _loc1_:* = undefined;
         if(Boolean(this.value) && ItemType.isItemAZhuangBei(this.value.id))
         {
            _loc1_ = EquipmentPosition.getItemEquipPosition(this.value.id);
            if(BaseUtil.isNumber(_loc1_))
            {
               return API.dataCenter.getEquipedItemBySlot(_loc1_);
            }
         }
         return null;
      }
      
      private function init() : void
      {
         var _loc1_:TextFormat = null;
         this.itemIcon = new MGrid_background();
         this.itemIcon.x = 0;
         this.itemIcon.y = 0;
         addChild(this.itemIcon);
         this.coinBg = new MTextInput_background();
         this.coinBg.x = 41;
         this.coinBg.y = 20;
         this.coinBg.width = 69;
         this.coinBg.height = 21;
         addChild(this.coinBg);
         this.coinMc = new MIconGoldCoinF();
         this.coinMc.x = 42;
         this.coinMc.y = 22;
         addChild(this.coinMc);
         _loc1_ = new TextFormat();
         _loc1_.size = 12;
         _loc1_.color = 16777215;
         this.itemName = new TextField();
         this.itemName.selectable = this.itemName.mouseEnabled = false;
         this.itemName.x = this.itemIcon.width + 1;
         this.itemName.y = 3;
         this.itemName.width = 63;
         this.itemName.height = 16;
         this.itemName.setTextFormat(_loc1_);
         this.itemName.defaultTextFormat = _loc1_;
         this.itemName.filters = BaseUtil.getGlowFilter(0);
         this.itemName.autoSize = TextFieldAutoSize.LEFT;
         addChild(this.itemName);
         this.itemPrice = new TextField();
         this.itemPrice.selectable = this.itemPrice.mouseEnabled = false;
         this.itemPrice.x = 61;
         this.itemPrice.y = 23;
         this.itemPrice.width = 46;
         this.itemPrice.height = 16;
         this.itemPrice.setTextFormat(_loc1_);
         this.itemPrice.defaultTextFormat = _loc1_;
         this.itemPrice.filters = BaseUtil.getGlowFilter(0);
         this.itemPrice.autoSize = TextFieldAutoSize.LEFT;
         addChild(this.itemPrice);
      }
      
      public function removeData() : void
      {
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
         }
         this.value = null;
         this.itemName.text = "";
         this.itemPrice.text = "";
         this.buttonMode = false;
         this.removeToolTip();
         this.removeForbiddenIcon();
      }
      
      private function showIcon() : void
      {
         buttonMode = true;
         this.itemName.text = this.value.name;
         this.itemPrice.text = "" + this.value.price;
         var _loc1_:Sprite = PicTool.getItemPic(this.value.id,PicTool.ICON);
         _loc1_.x = (this.itemIcon.width - _loc1_.width) / 2;
         _loc1_.y = (this.itemIcon.height - _loc1_.height) / 2;
         this.itemIcon.addChild(_loc1_);
         this.checkIsFitMe();
         this.showToolTip();
      }
      
      public function checkIsFitMe() : void
      {
         if(this.value is ItemData)
         {
            if(ItemData(this.value).isFitMe())
            {
               if(this.forbiddenIcon)
               {
                  removeChild(this.forbiddenIcon);
                  this.forbiddenIcon = null;
               }
            }
            else if(!this.forbiddenIcon)
            {
               this.forbiddenIcon = new ForbiddenIconF();
               this.forbiddenIcon.mouseChildren = this.forbiddenIcon.mouseEnabled = false;
               this.forbiddenIcon.x = this.itemIcon.x + 3;
               this.forbiddenIcon.y = this.itemIcon.y + this.itemIcon.height - this.forbiddenIcon.height - 3;
               addChild(this.forbiddenIcon);
            }
         }
      }
      
      public function showToolTip() : void
      {
         this.value.isBuyPrice = true;
         this.itemTooltip = MToolTipItem.createToolTip(stage,this,this.value,this.getEquipedItem());
      }
      
      public function setCellValue(param1:*) : void
      {
         if(param1)
         {
            this.value = param1 as ItemData;
            if(this.value.isDatReady)
            {
               this.showIcon();
            }
            else
            {
               this.value.addEventListener(ItemData.COMPELTE,this.onDatReady);
            }
         }
      }
      
      protected function removeForbiddenIcon() : void
      {
         if(Boolean(this.forbiddenIcon) && contains(this.forbiddenIcon))
         {
            removeChild(this.forbiddenIcon);
            this.forbiddenIcon = null;
         }
      }
      
      public function getCellValue() : *
      {
         return this.value;
      }
      
      private function removeToolTip() : void
      {
         if(this.itemTooltip != null)
         {
            this.itemTooltip.removeTip();
            this.itemTooltip = null;
         }
      }
   }
}

