package com.mxw.uifl.controls.copy
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.events.CopyWindowEvent;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.text.TextFieldAutoSize;
   
   public class PrizeBoxPropCell extends Sprite implements ICellRenderer
   {
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      private var itemNameBg:Sprite;
      
      private var itemIcon:ItemWindowCell;
      
      private var _selected:Boolean;
      
      private var itemName:MLabel;
      
      public function PrizeBoxPropCell()
      {
         super();
         this.createUi();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function doubleClick(param1:MSpriteEvent) : void
      {
         var _loc2_:CopyWindowEvent = new CopyWindowEvent(CopyWindowEvent.PRIZEBOX_ITEM);
         _loc2_.item = this._data;
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function set data(param1:Object) : void
      {
         this.removeData();
         if(param1)
         {
            this._data = param1;
            if(!this.itemIcon.hasEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK))
            {
               this.itemIcon.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.doubleClick,false,0,true);
            }
            param1 = param1 as ItemData;
            this.itemIcon.setCellValue(param1);
            this.itemName.text = param1.name;
            this.itemName.y = this.itemNameBg.y + (this.itemNameBg.height - this.itemName.height) >> 1;
         }
      }
      
      public function removeData() : void
      {
         this._data = null;
         this.itemName.text = "";
         if(this.itemIcon.hasEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK))
         {
            this.itemIcon.removeEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.doubleClick);
         }
         this.itemIcon.removeData();
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
      }
      
      private function createUi() : void
      {
         this.itemIcon = new ItemWindowCell();
         this.itemIcon.x = 0;
         this.itemIcon.y = 2;
         this.itemIcon.doubleClickEnabled = true;
         addChild(this.itemIcon);
         this.itemNameBg = new MPane_background();
         this.itemNameBg.width = 110;
         this.itemNameBg.height = 40;
         this.itemNameBg.x = this.itemIcon.x + this.itemIcon.width + 2;
         this.itemNameBg.y = this.itemIcon.y;
         addChild(this.itemNameBg);
         this.itemName = BaseUtil.getLabel("",16777215,true);
         this.itemName.adjustContent = false;
         this.itemName.width = this.itemNameBg.width;
         this.itemName.height = 20;
         this.itemName.x = this.itemNameBg.x;
         this.itemName.align = TextFieldAutoSize.CENTER;
         addChild(this.itemName);
      }
   }
}

