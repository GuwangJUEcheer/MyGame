package com.mxw.uifl.base.display
{
   import com.mxw.uifl.base.events.MSpriteEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class MSprite extends Sprite
   {
      
      protected var lastClickTime:int;
      
      protected var _doubleClickInterval:int = 250;
      
      protected var clickCount:int = 0;
      
      protected var _doubleClickEnabled:Boolean = false;
      
      protected var clickTimeout:int;
      
      protected var _mouseEnabled:Boolean = true;
      
      public function MSprite()
      {
         super();
         addEventListener(MouseEvent.CLICK,this.clickHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_DOWN,this.downHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_UP,this.upHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_MOVE,this.moveHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_OUT,this.outHandler,false,0,true);
      }
      
      protected function moveHandler(param1:MouseEvent) : void
      {
         dispatchEvent(new MSpriteEvent(MSpriteEvent.MSPRITE_MOVE));
      }
      
      protected function downHandler(param1:MouseEvent) : void
      {
         dispatchEvent(new MSpriteEvent(MSpriteEvent.MSPRITE_DOWN));
      }
      
      override public function get doubleClickEnabled() : Boolean
      {
         return this._doubleClickEnabled;
      }
      
      protected function singleClickHandler(param1:MouseEvent) : void
      {
         dispatchEvent(new MSpriteEvent(MSpriteEvent.MSPRITE_CLICK));
         this.clickCount = 0;
      }
      
      protected function doubleClickHandler(param1:MouseEvent) : void
      {
         dispatchEvent(new MSpriteEvent(MSpriteEvent.MSPRITE_DOUBLE_CLICK));
      }
      
      override public function set doubleClickEnabled(param1:Boolean) : void
      {
         this._doubleClickEnabled = param1;
      }
      
      override public function get mouseEnabled() : Boolean
      {
         return this._mouseEnabled;
      }
      
      protected function clickHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(this._mouseEnabled)
         {
            if(this._doubleClickEnabled)
            {
               ++this.clickCount;
               _loc2_ = getTimer();
               if(this.clickCount == 1)
               {
                  this.lastClickTime = _loc2_;
                  this.clickTimeout = setTimeout(this.singleClickHandler,this.doubleClickInterval,param1);
               }
               else if(this.clickCount == 2)
               {
                  if(_loc2_ - this.lastClickTime < this.doubleClickInterval)
                  {
                     clearTimeout(this.clickTimeout);
                     this.doubleClickHandler(param1);
                     this.clickCount = 0;
                  }
               }
            }
            else
            {
               this.singleClickHandler(param1);
            }
         }
      }
      
      public function get doubleClickInterval() : int
      {
         return this._doubleClickInterval;
      }
      
      protected function outHandler(param1:MouseEvent) : void
      {
         dispatchEvent(new MSpriteEvent(MSpriteEvent.MSPRITE_OUT));
      }
      
      protected function upHandler(param1:MouseEvent) : void
      {
         dispatchEvent(new MSpriteEvent(MSpriteEvent.MSPRITE_UP));
      }
      
      override public function set mouseEnabled(param1:Boolean) : void
      {
         this._mouseEnabled = param1;
      }
      
      public function set doubleClickInterval(param1:int) : void
      {
         this._doubleClickInterval = param1;
      }
   }
}

