package com.mxw.uifl.base.controls
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class MToolTip extends Sprite
   {
      
      protected static const PADDING:int = 8;
      
      protected var _container:DisplayObjectContainer;
      
      private var _component:*;
      
      private var _setValue:Boolean = false;
      
      private var _isCreate:Boolean = false;
      
      public var back:Sprite;
      
      protected var _value:Object;
      
      public var tf:TextField;
      
      public function MToolTip()
      {
         super();
         mouseChildren = mouseEnabled = false;
         this.craeteUi();
      }
      
      private function closeTip() : void
      {
         if(this._container)
         {
            this._container.removeEventListener(MouseEvent.MOUSE_MOVE,this.__onMouseMove);
            if(this._container.contains(this))
            {
               this._container.removeChild(this);
            }
         }
      }
      
      public function removeTip() : void
      {
         var _loc1_:* = undefined;
         this.removeMouseListener();
         this.closeTip();
         while(numChildren > 0)
         {
            _loc1_ = getChildAt(numChildren - 1);
            removeChildAt(numChildren - 1);
            _loc1_ = null;
         }
      }
      
      private function __onMouseRollOut(param1:MouseEvent) : void
      {
         this._isCreate = false;
         this.closeTip();
      }
      
      public function removeMouseListener() : void
      {
         if(this._component && Boolean(this._component.hasEventListener(MouseEvent.MOUSE_OVER)))
         {
            this._component.removeEventListener(MouseEvent.MOUSE_OVER,this.__onMouseRollOver);
            this._component.removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseRollOut);
         }
      }
      
      private function __onMouseMove(param1:MouseEvent) : void
      {
         if(this._container)
         {
            this.setLocation();
         }
      }
      
      private function addMouseListener() : void
      {
         if(this._component && !this._component.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            this._component.addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseRollOver);
            this._component.addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseRollOut);
         }
      }
      
      protected function showTip() : void
      {
         if(this._container == null)
         {
            this._container = PopUpMananger.stage;
         }
         this.setLocation();
         if(this._container)
         {
            this._container.addChild(this);
            this._container.addEventListener(MouseEvent.MOUSE_MOVE,this.__onMouseMove);
         }
      }
      
      public function showToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null) : void
      {
         if(this._container == null)
         {
            this._container = param1;
         }
         this._component = param2;
         this._value = param3;
         this.addMouseListener();
      }
      
      protected function setValue() : void
      {
      }
      
      protected function setLocation() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Number = Number(NaN);
         if(this._container)
         {
            this.scaleX = this.scaleY = 1;
            if(this.height > Config.STAGE_HEIGHT - 8)
            {
               _loc3_ = (Config.STAGE_HEIGHT - 8) / this.height;
               this.scaleX = this.scaleY = _loc3_;
            }
            this.x = this._container.mouseX + 10;
            this.y = this._container.mouseY + 20;
            _loc1_ = Config.STAGE_WIDTH - this.width;
            _loc2_ = Config.STAGE_HEIGHT - this.height;
            this.x = this.x > _loc1_ ? _loc1_ : this.x;
            this.y = this.y > _loc2_ ? _loc2_ : this.y;
            this.x = this.x < 0 ? 0 : this.x;
            this.y = this.y < 0 ? 0 : this.y;
         }
      }
      
      protected function craeteUi() : void
      {
      }
      
      protected function __onMouseRollOver(param1:MouseEvent) : void
      {
         if(!this._setValue)
         {
            this._setValue = true;
            this.setValue();
         }
         if(!this._isCreate)
         {
            this._isCreate = true;
            this.showTip();
         }
      }
      
      public function pinBeside(param1:DisplayObject, param2:int = 8) : void
      {
         if(!this._setValue)
         {
            this._setValue = true;
            this.setValue();
         }
         this._isCreate = true;
         this.removeMouseListener();
         if(this._container == null)
         {
            this._container = PopUpMananger.stage;
         }
         if(this._container == null || param1 == null)
         {
            return;
         }
         this.x = param1.x + param1.width + param2;
         this.y = param1.y;
         if(this.x + this.width > Config.STAGE_WIDTH)
         {
            this.x = param1.x - this.width - param2;
         }
         if(this.x < 0)
         {
            this.x = 0;
         }
         if(this.y + this.height > Config.STAGE_HEIGHT)
         {
            this.y = Config.STAGE_HEIGHT - this.height;
         }
         if(this.y < 0)
         {
            this.y = 0;
         }
         if(this._container.contains(this))
         {
            this._container.removeChild(this);
         }
         this._container.addChild(this);
      }
   }
}

