package com.mxw.uifl.controls.equip
{
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ItemPanel extends MUIComponent
   {
      
      private static const COLUMN_COUNT:int = 2;
      
      private static const ROW_COUNT:int = 6;
      
      protected var _items:Array;
      
      protected var _pageBar:PageComponent;
      
      protected var _currentItems:Array;
      
      public var clickItemFun:Function;
      
      private var _itemRanderes:Array = [];
      
      private var _list:Sprite;
      
      protected var _tabBar:TabButtonBar;
      
      public function ItemPanel()
      {
         super();
      }
      
      public function set items(param1:Array) : void
      {
         this._items = param1;
         if(this._items)
         {
            this._currentItems = this._items;
            this.onTabChanged(null);
            callLater(this.refreshPage);
         }
      }
      
      protected function setTabName() : void
      {
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         var _loc2_:ItemPanelRanderer = param1.currentTarget as ItemPanelRanderer;
         if(this.clickItemFun != null)
         {
            this.clickItemFun(_loc2_.itemData,null);
         }
      }
      
      private function drawList(param1:Array) : void
      {
         var _loc3_:int;
         var _loc4_:int = 0;
         var _loc5_:ItemPanelRanderer = null;
         var _loc2_:int = int(param1.length);
         if(_loc2_ == 0 && this._itemRanderes.length == 0)
         {
            return;
         }
         _loc3_ = COLUMN_COUNT * ROW_COUNT;
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = null;
            if(_loc4_ >= this._itemRanderes.length)
            {
               if(_loc4_ < _loc2_)
               {
                  try
                  {
                     _loc5_ = new ItemPanelRanderer();
                     _loc5_.x = _loc4_ % COLUMN_COUNT * 137 + 8;
                     _loc5_.y = int(_loc4_ / COLUMN_COUNT) * 46 + 4;
                     this._list.addChild(_loc5_);
                     _loc5_.clickItemFun = this.clickItemFun;
                     this._itemRanderes.push(_loc5_);
                  }
                  catch(error:Error)
                  {
                     _loc5_ = null;
                  }
               }
            }
            else
            {
               _loc5_ = this._itemRanderes[_loc4_];
            }
            if(_loc5_)
            {
               _loc5_.clickItemFun = this.clickItemFun;
               if(_loc4_ < _loc2_)
               {
                  try
                  {
                     _loc5_.item = param1[_loc4_];
                     _loc5_.visible = true;
                  }
                  catch(error:Error)
                  {
                     _loc5_.visible = false;
                  }
               }
               else
               {
                  _loc5_.visible = false;
               }
            }
            _loc4_++;
         }
      }
      
      protected function updatePage(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc2_:Array = [];
         if(this._currentItems)
         {
            _loc3_ = int(this._currentItems.length);
            _loc4_ = (param1 - 1) * COLUMN_COUNT * ROW_COUNT;
            _loc5_ = _loc4_ + COLUMN_COUNT * ROW_COUNT;
            if(_loc5_ > _loc3_)
            {
               _loc5_ = _loc3_;
            }
            _loc2_ = this._currentItems.slice(_loc4_,_loc5_);
         }
         this.drawList(_loc2_);
      }
      
      public function refreshPage() : void
      {
         this.updatePage(this._pageBar.currentPage);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 6;
         addChild(this._tabBar);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.onTabChanged,false,0,true);
         this._list = new Sprite();
         _loc1_ = new MPane_background();
         _loc1_.width = 288;
         _loc1_.height = 283;
         this._list.y = 20;
         this._list.addChild(_loc1_);
         addChild(this._list);
         this._pageBar = new PageComponent(0);
         this._pageBar.x = 74;
         this._pageBar.y = this._list.y + this._list.height + 12;
         addChild(this._pageBar);
         this._pageBar.addEventListener(PageEvent.SET_PAGE,this.onPageChanged,false,0,true);
         callLater(this.setTabName);
      }
      
      public function destroy() : void
      {
         var _loc3_:ItemPanelRanderer = null;
         var _loc1_:int = this._itemRanderes ? int(this._itemRanderes.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._itemRanderes[_loc2_];
            _loc3_.removeEventListener(MouseEvent.CLICK,this.clickHandler);
            _loc3_.destroy();
            this._list.removeChild(_loc3_);
            _loc2_++;
         }
         removeAllChildren();
      }
      
      protected function onTabChanged(param1:Event) : void
      {
         var _loc2_:int = 0;
         if(this._currentItems)
         {
            _loc2_ = Math.ceil(this._currentItems.length / (COLUMN_COUNT * ROW_COUNT));
            this._pageBar.reset(_loc2_,1);
         }
         this.refreshPage();
      }
      
      private function onPageChanged(param1:PageEvent) : void
      {
         this.updatePage(param1.currentPage);
      }
   }
}

