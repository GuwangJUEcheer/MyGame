package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ItemCaiLiaoBox extends MUIComponent
   {
      
      public var verticalGap:Number = 0;
      
      private var _showBuyBtn:Boolean;
      
      public var label:MLabel;
      
      public var itemCell:SimpleItemCell;
      
      public var buyBtn:MButton3;
      
      private var _image:Sprite;
      
      public function ItemCaiLiaoBox(param1:Boolean = false)
      {
         this._showBuyBtn = param1;
         super();
      }
      
      public function applyGrayFilter(param1:Boolean = true) : void
      {
         this.itemCell.filters = param1 ? Style.getDisableFilter() : null;
      }
      
      private function buyHandler(param1:MouseEvent) : void
      {
         if(!this.itemCell.itemData)
         {
            return;
         }
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this.itemCell.itemData.id;
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function hasItem() : Boolean
      {
         if(this.count > 0)
         {
            this.itemCell.filters = null;
            return true;
         }
         this.itemCell.filters = Style.getDisableFilter();
         return false;
      }
      
      public function get count() : int
      {
         return this.itemCell.itemData ? int(API.dataCenter.isBagExistItem(this.itemCell.itemData.id)) : 0;
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         this.label.width = _width;
         if(this._image)
         {
            if(this._image.numChildren > 0)
            {
               this._image.x = (_width - this._image.width) / 2;
               this.itemCell.setPosition((_width - this.itemCell.width) / 2,this._image.height + 2 + this.verticalGap);
            }
         }
         else
         {
            this.itemCell.setPosition((_width - this.itemCell.width) / 2,20 + this.verticalGap);
         }
         if(this.buyBtn)
         {
            this.buyBtn.y = this.itemCell.y + this.itemCell.height + 3;
            this.buyBtn.x = (_width - this.buyBtn.width) / 2;
         }
      }
      
      public function setImage(param1:String) : void
      {
         if(param1)
         {
            if(Boolean(this._image) && Boolean(this._image.parent))
            {
               removeChild(this._image);
            }
            this._image = BaseUtil.getImageText(param1) as Sprite;
            addChild(this._image);
            if(this._image.numChildren == 0)
            {
               this._image.addEventListener(Event.COMPLETE,this.loadComplete);
            }
            else
            {
               invalidateDisplayList();
            }
         }
      }
      
      public function destroy() : void
      {
         this.itemCell.destroy();
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this.itemCell = new SimpleItemCell();
         addChild(this.itemCell);
         this.label = new MGlowLabel();
         this.label.color = UIConfig.UI_ORANGE;
         this.label.bold = true;
         this.label.fontSize = 12;
         this.label.enableScrollText = true;
         this.label.showTip = false;
         this.label.adjustContent = false;
         this.label.align = "center";
         this.label.x = 0;
         addChild(this.label);
         if(this._showBuyBtn)
         {
            this.buyBtn = new MButtonF();
            this.buyBtn.width = UIConfig.btn_width_two;
            this.buyBtn.text = LangUtil.get("SHOP_BUY");
            addChild(this.buyBtn);
            this.buyBtn.addEventListener(MouseEvent.CLICK,this.buyHandler,false,0,true);
         }
         this.updateDisplayList();
      }
      
      private function loadComplete(param1:Event) : void
      {
         removeEventListener(Event.COMPLETE,this.loadComplete);
         invalidateDisplayList();
      }
   }
}

