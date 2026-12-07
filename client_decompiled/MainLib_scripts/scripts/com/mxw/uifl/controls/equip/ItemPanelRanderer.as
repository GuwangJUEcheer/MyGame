package com.mxw.uifl.controls.equip
{
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class ItemPanelRanderer extends Sprite
   {
      
      private var _descLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _background:DisplayObject;
      
      private var _itemCell:SimpleItemCell;
      
      private var _itemData:ItemData;
      
      private var _icon:MLabel;
      
      private var _clickLayer:Sprite;
      
      public var clickItemFun:Function;
      
      public function ItemPanelRanderer()
      {
         super();
         this.createChildren();
         useHandCursor = buttonMode = true;
      }
      
      public function destroy() : void
      {
         if(this._itemCell)
         {
            this._itemCell.destroy();
         }
         if(this._clickLayer)
         {
            this._clickLayer.removeEventListener(MouseEvent.CLICK,this.clickHandler);
         }
         this.clickItemFun = null;
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function createChildren() : void
      {
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,135,44);
         graphics.endFill();
         this._background = new MPane_background();
         this._background.width = 135;
         this._background.height = 44;
         addChild(this._background);
         this._nameLabel = BaseUtil.getLabel("");
         this._nameLabel.adjustContent = false;
         this._nameLabel.width = 86;
         this._nameLabel.setPosition(47,2);
         addChild(this._nameLabel);
         this._descLabel = BaseUtil.getLabel("");
         this._descLabel.adjustContent = false;
         this._descLabel.width = 40;
         this._descLabel.setPosition(this._nameLabel.x,this._nameLabel.y + 20);
         addChild(this._descLabel);
         this._icon = BaseUtil.getLabel(LangUtil.get("ZHUANGBEIWANFA_YI_ZHUANG_BEI"),UIConfig.UI_YELLOW);
         this._icon.width = 86;
         this._icon.bold = true;
         this._icon.setPosition(this._descLabel.x + this._descLabel.width + 4,this._nameLabel.y + 20);
         addChild(this._icon);
         this._icon.visible = false;
         this._clickLayer = new Sprite();
         this._clickLayer.graphics.beginFill(0,0.01);
         this._clickLayer.graphics.drawRect(0,0,135,44);
         this._clickLayer.graphics.endFill();
         this._clickLayer.useHandCursor = this._clickLayer.buttonMode = true;
         this._clickLayer.addEventListener(MouseEvent.CLICK,this.clickHandler);
         addChild(this._clickLayer);
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         param1.stopPropagation();
         if(this.clickItemFun != null && this._itemData)
         {
            this.clickItemFun(this._itemData,null);
         }
      }
      
      public function set item(param1:CocoEquip) : void
      {
         if(param1)
         {
            this._itemData = ItemFactory.getEqpItemData(param1);
            if(!this._itemData)
            {
               this.clearItem();
               return;
            }
            this.ensureItemCell();
            try
            {
               this._itemCell.itemData = this._itemData;
            }
            catch(error:Error)
            {
            }
            this._nameLabel.visible = true;
            try
            {
               this._nameLabel.text = this._itemData.name;
            }
            catch(error:Error)
            {
               this._nameLabel.text = "";
            }
            this._descLabel.text = " ";
            if(this._itemData is EqpData)
            {
               try
               {
                  this._descLabel.text = LangUtil.get("MENU_QIANGHUA") + EqpData(this._itemData).strengthLevel;
               }
               catch(error:Error)
               {
               }
            }
            this._icon.visible = false;
            try
            {
               this._icon.visible = EqpData(this._itemData).putOn;
            }
            catch(error:Error)
            {
            }
         }
         else
         {
            this.clearItem();
         }
      }
      
      private function ensureItemCell() : void
      {
         if(this._itemCell)
         {
            return;
         }
         try
         {
            this._itemCell = new SimpleItemCell(false,true);
            this._itemCell.x = 2;
            this._itemCell.y = 2;
            addChildAt(this._itemCell,1);
         }
         catch(error:Error)
         {
            this._itemCell = null;
         }
      }
      
      private function clearItem() : void
      {
         this._itemData = null;
         if(this._itemCell)
         {
            try
            {
               this._itemCell.itemData = null;
            }
            catch(error:Error)
            {
            }
         }
         this._nameLabel.visible = true;
         this._nameLabel.text = "";
         this._descLabel.text = "";
         this._icon.visible = false;
      }
      
      public function get itemData() : ItemData
      {
         return this._itemData;
      }
   }
}

