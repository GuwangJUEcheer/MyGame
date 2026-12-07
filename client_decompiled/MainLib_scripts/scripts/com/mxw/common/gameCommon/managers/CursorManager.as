package com.mxw.common.gameCommon.managers
{
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.ui.Mouse;
   import flash.utils.Dictionary;
   
   public class CursorManager
   {
      
      private var container:DisplayObjectContainer = null;
      
      private var _root:DisplayObjectContainer = null;
      
      private var tigger2Cursor:Dictionary = new Dictionary(true);
      
      public var currentCursor:DisplayObject = null;
      
      private var isUICursor:Boolean;
      
      public function CursorManager()
      {
         super();
         this.container = new Sprite();
         this.container.mouseEnabled = false;
         this.container.tabEnabled = false;
         this.container.mouseChildren = false;
      }
      
      public static function getInstance() : CursorManager
      {
         return InstanceManager.createSingletonInstance(CursorManager);
      }
      
      public function hideCursorCommon(param1:*) : void
      {
         param1 = InstanceManager.createSingletonInstance(param1);
         if(param1 != this.currentCursor)
         {
            return;
         }
         this.hideCurrentCursor(true);
      }
      
      public function set root(param1:DisplayObjectContainer) : void
      {
         if(this._root == null)
         {
            this._root = param1;
            this._root.addChild(this.container);
         }
         else
         {
            TraceUtil.debugTrace("Error:root只允许设置一次，之后不允许修改。");
         }
      }
      
      private function handleTriggerOut(param1:MouseEvent) : void
      {
         var _loc2_:InteractiveObject = param1.currentTarget as InteractiveObject;
         var _loc3_:DisplayObject = this.tigger2Cursor[_loc2_] as DisplayObject;
         if(_loc3_)
         {
            this.hideCursor(_loc3_);
         }
      }
      
      public function showCursorUI(param1:*, param2:Boolean = true) : void
      {
         this.isUICursor = true;
         this.showCursorCommon(param1,param2);
      }
      
      public function hideCurrentCursor(param1:Boolean = false) : void
      {
         if(param1)
         {
            if(this.container != null)
            {
               if(this.currentCursor != null && this.container.contains(this.currentCursor))
               {
                  this.container.removeChild(this.currentCursor);
               }
            }
            this.currentCursor = null;
            Mouse.show();
            if(this.root != null)
            {
               this.root.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.handleMove);
            }
            this.isUICursor = false;
         }
      }
      
      private function changeState(param1:String) : void
      {
         switch(param1)
         {
            case "":
         }
      }
      
      public function hideCursorUI(param1:*) : void
      {
         this.hideCursorCommon(param1);
         this.isUICursor = false;
      }
      
      private function handleMove(param1:MouseEvent) : void
      {
         this.container.x = this.container.parent.mouseX;
         this.container.y = this.container.parent.mouseY;
         DepthManager.bringToTop(this.container);
         if(param1 != null)
         {
            param1.updateAfterEvent();
         }
      }
      
      public function get root() : DisplayObjectContainer
      {
         return this._root;
      }
      
      public function register(param1:InteractiveObject, param2:*) : void
      {
         if(param2 != null)
         {
            this.tigger2Cursor[param1] = InstanceManager.createSingletonInstance(param2);
            param1.addEventListener(MouseEvent.ROLL_OVER,this.handleTriggerOver,false);
            param1.addEventListener(MouseEvent.ROLL_OUT,this.handleTriggerOut,false);
            param1.addEventListener(MouseEvent.MOUSE_UP,this.handleTriggerUp,false);
         }
         else
         {
            this.handleTriggerOut(null);
            param1.removeEventListener(MouseEvent.ROLL_OVER,this.handleTriggerOver,false);
            param1.removeEventListener(MouseEvent.ROLL_OUT,this.handleTriggerOut,false);
            param1.removeEventListener(MouseEvent.MOUSE_UP,this.handleTriggerUp,false);
            delete this.tigger2Cursor[param1];
         }
      }
      
      private function handleTriggerOver(param1:MouseEvent) : void
      {
         var _loc2_:InteractiveObject = param1.currentTarget as InteractiveObject;
         var _loc3_:DisplayObject = this.tigger2Cursor[_loc2_] as DisplayObject;
         if(Boolean(_loc3_) && !param1.buttonDown)
         {
            this.showCursor(_loc3_);
         }
      }
      
      private function handleTriggerUp(param1:MouseEvent) : void
      {
         var _loc2_:InteractiveObject = param1.currentTarget as InteractiveObject;
         var _loc3_:DisplayObject = this.tigger2Cursor[_loc2_] as DisplayObject;
         if(Boolean(_loc3_) && _loc2_.hitTestPoint(param1.stageX,param1.stageY,true))
         {
            this.showCursor(_loc3_);
         }
      }
      
      public function hideCursor(param1:*) : void
      {
         if(!this.isUICursor)
         {
            this.hideCursorCommon(param1);
         }
      }
      
      public function showCursor(param1:*, param2:Boolean = true) : void
      {
         if(!this.isUICursor)
         {
            this.showCursorCommon(param1,param2);
         }
      }
      
      public function unregister(param1:InteractiveObject) : void
      {
         this.register(param1,null);
      }
      
      public function showCursorCommon(param1:*, param2:Boolean = true) : void
      {
         param1 = InstanceManager.createSingletonInstance(param1);
         if(param2)
         {
            Mouse.hide();
         }
         else
         {
            Mouse.show();
         }
         if(param1 == this.currentCursor)
         {
            return;
         }
         if(this.container != null)
         {
            if(this.currentCursor != param1)
            {
               if(this.currentCursor != null)
               {
                  this.container.removeChild(this.currentCursor);
               }
               this.currentCursor = param1;
               this.container.addChild(this.currentCursor);
            }
            DepthManager.bringToTop(this.container);
            this.root.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.handleMove,false);
            this.handleMove(null);
         }
      }
   }
}

