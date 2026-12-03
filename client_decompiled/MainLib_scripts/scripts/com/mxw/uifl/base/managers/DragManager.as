package com.mxw.uifl.base.managers
{
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.UIMainEvent;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.ui.Mouse;
   
   public class DragManager
   {
      
      private static var instance:DragManager;
      
      public static const ITEM_WINDOW:String = "itemWindow";
      
      public static const KUAFU_WINDOW:String = "kuaFuWindow";
      
      public static const EQUIP_WINDOW:String = "equipWindow";
      
      public static const SHOP_WINDOW:String = "shopWindow";
      
      public static const STORAGE_WINDOW:String = "storageWindow";
      
      public static const SKILL_WINDOW:String = "skillWindow";
      
      public static const TRADE_WINDOW:String = "tradeWindow";
      
      public static const KEYBOARD_CELL:String = "keyboardWindow";
      
      public static const KEYBOARD_BASE_LIST:String = "keyboardWindowBaseList";
      
      public static const SHORTCUT_COLUMN_PANE:String = "shortcutColumnPane";
      
      public static const ENCHASE_COLUMN_PANE:String = "ENCHASEColumnPane";
      
      public static const COMPOSE_GOODS_WINDOW:String = "composeGoodsWindow";
      
      public static const FORGE_WINDOW:String = "forgeWindow";
      
      public static const CONSORTCELLPANE:String = "ConsortCellPane";
      
      private var _dragData:*;
      
      private var _dragSource:String;
      
      private var _dragDataProxy:MovieClip;
      
      private var dragDataOwner:*;
      
      private var _dragTargetContainer:*;
      
      public function DragManager()
      {
         super();
      }
      
      public static function getInstance() : DragManager
      {
         if(instance == null)
         {
            instance = new DragManager();
         }
         return instance;
      }
      
      private function removeTransparentSprite() : void
      {
         var _loc1_:UIMainEvent = new UIMainEvent(UIMainEvent.UI_REMOVE_TRANSPARENT_SPRITE);
         UIMainEvent.dispatcher.dispatchEvent(_loc1_);
      }
      
      public function get dragTargetContainer() : *
      {
         return this._dragTargetContainer;
      }
      
      public function createTransparentSprite() : void
      {
         var _loc1_:UIMainEvent = new UIMainEvent(UIMainEvent.UI_CREATE_TRANSPARENT_SPRITE);
         UIMainEvent.dispatcher.dispatchEvent(_loc1_);
      }
      
      public function removeDragData() : void
      {
         this._dragSource = null;
         this._dragData = null;
      }
      
      private function dragDataProxyOnEnterFrame(param1:Event) : void
      {
         if(this._dragDataProxy != null)
         {
            this.setDragLocation();
         }
      }
      
      public function removeDragDataProxy(param1:Boolean = true) : void
      {
         if(this._dragDataProxy != null)
         {
            this.dragDataOwner.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
            this.dragDataOwner.removeChild(this._dragDataProxy);
            this._dragDataProxy = null;
            if(param1)
            {
               this.removeDragData();
            }
            this.dragDataOwner = null;
            this.removeTransparentSprite();
            if(UIConfig.isEnableMove)
            {
               UIConfig.isEnableMove = false;
               Mouse.show();
            }
         }
      }
      
      public function get dragSource() : *
      {
         return this._dragSource;
      }
      
      public function get dragDataProxy() : *
      {
         return this._dragDataProxy;
      }
      
      private function setDragLocation() : void
      {
         this._dragDataProxy.x = this.dragDataOwner.mouseX - this._dragDataProxy.width / 2;
         this._dragDataProxy.y = this.dragDataOwner.mouseY - this._dragDataProxy.height / 2;
      }
      
      public function createDragDataProxy(param1:*, param2:MovieClip, param3:Object, param4:String, param5:Object = null) : void
      {
         if(UIConfig.isSaleItem)
         {
            return;
         }
         this.dragDataOwner = param1;
         this._dragTargetContainer = param5;
         this._dragSource = param4;
         this._dragDataProxy = param2 ? BaseUtil.getMCCopy(param2) : null;
         this._dragDataProxy.alpha = 0.5;
         this._dragDataProxy.mouseChildren = false;
         this._dragDataProxy.mouseEnabled = false;
         this.setDragLocation();
         this._dragData = param3;
         param1.addChild(this._dragDataProxy);
         DepthManager.bringToTop(this._dragDataProxy);
         this.createTransparentSprite();
         this.setMouseMove();
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         if(this._dragDataProxy != null)
         {
            this.setDragLocation();
         }
      }
      
      public function set dragTargetContainer(param1:*) : void
      {
         this._dragTargetContainer = param1;
      }
      
      private function setMouseMove() : void
      {
         if(this.dragDataOwner)
         {
            this.dragDataOwner.addEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove,false,0,true);
         }
      }
      
      public function get dragData() : *
      {
         return this._dragData;
      }
   }
}

