package com.mxw.uifl.base.managers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import flash.geom.Point;
   
   public class MenuManager
   {
      
      private var _menuClickFunction:Function;
      
      private var _menuData:*;
      
      private var _menu:MPopupMenu;
      
      public function MenuManager()
      {
         super();
      }
      
      public static function getInstance() : MenuManager
      {
         return InstanceManager.createSingletonInstance(MenuManager);
      }
      
      public function hideMenu() : void
      {
         if(this._menu)
         {
            this._menu.destroy();
         }
      }
      
      private function cickMenuItemHandler(param1:MPopupMenuEvent) : void
      {
         var _loc2_:String = param1.itemText;
         if(this._menuClickFunction != null)
         {
            this._menuClickFunction(_loc2_);
            return;
         }
         switch(_loc2_)
         {
            case LangUtil.get("MENU_FADAOLIAOTIANKUANG"):
               if(this._menuData)
               {
                  API.ui.content.chatPane.insertShowItem(this._menuData);
               }
         }
      }
      
      private function callaterShowMenu() : void
      {
         API.ui.content.addChild(this._menu);
      }
      
      public function showMenu(param1:Array, param2:Point, param3:* = null, param4:Function = null) : void
      {
         this._menuData = param3;
         this._menuClickFunction = param4;
         if(!this._menu)
         {
            this._menu = new MPopupMenu([]);
            this._menu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.cickMenuItemHandler,false,0,true);
         }
         this._menu.destroy();
         this._menu.resetItem(param1);
         this._menu.x = param2.x;
         this._menu.y = param2.y;
         CallaterManager.callater(this.callaterShowMenu);
      }
   }
}

