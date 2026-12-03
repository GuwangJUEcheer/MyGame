package com.mxw.uifl.base.core
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.utils.Dictionary;
   
   public class BUI extends Sprite
   {
      
      public static var inCallLaterPhase:Boolean = false;
      
      protected var _width:Number;
      
      protected var _enabled:Boolean;
      
      protected var callLaterMethods:Dictionary;
      
      protected var _height:Number;
      
      protected var invalidHash:Object;
      
      protected var _x:Number;
      
      protected var _y:Number;
      
      public function BUI()
      {
         super();
         this.invalidHash = {};
         this.callLaterMethods = new Dictionary();
         this._enabled = true;
         this.initUI();
         this.invalidate(Invalidation.ALL);
      }
      
      override public function get y() : Number
      {
         return this._y;
      }
      
      public function get enabled() : Boolean
      {
         return this._enabled;
      }
      
      public function set enabled(param1:Boolean) : void
      {
         if(param1 == this._enabled)
         {
            return;
         }
         this._enabled = param1;
         this.invalidate(Invalidation.STATE);
      }
      
      public function setSize(param1:Number, param2:Number, param3:Boolean = true) : void
      {
         this._width = param1;
         this._height = param2;
         this.invalidate(Invalidation.SIZE);
         if(param3)
         {
            dispatchEvent(new BUIEvent(BUIEvent.SIZE_CHANGE,false));
         }
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      override public function set y(param1:Number) : void
      {
         this.setPosition(this._x,param1);
      }
      
      override public function set height(param1:Number) : void
      {
         if(this._height == param1)
         {
            return;
         }
         this.setSize(this.width,param1);
      }
      
      override public function set width(param1:Number) : void
      {
         if(this._width == param1)
         {
            return;
         }
         this.setSize(param1,this.height);
      }
      
      protected function validate() : void
      {
         this.invalidHash = {};
      }
      
      protected function draw() : void
      {
         this.validate();
      }
      
      protected function callLater(param1:Function) : void
      {
         if(inCallLaterPhase)
         {
            return;
         }
         this.callLaterMethods[param1] = true;
         if(stage != null)
         {
            stage.addEventListener(Event.RENDER,this.callLaterDispatcher,false,0,true);
            stage.invalidate();
         }
         else
         {
            addEventListener(Event.ADDED_TO_STAGE,this.callLaterDispatcher,false,0,true);
         }
      }
      
      protected function validateNow() : void
      {
         this.invalidate(Invalidation.ALL,false);
         this.draw();
      }
      
      protected function initUI() : void
      {
         this.setPosition(0,0);
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      public function setPosition(param1:Number, param2:Number, param3:Boolean = true) : void
      {
         if(isNaN(param1) || isNaN(param2))
         {
            return;
         }
         this._x = param1;
         this._y = param2;
         super.x = Math.round(param1);
         super.y = Math.round(param2);
         if(param3)
         {
            dispatchEvent(new BUIEvent(BUIEvent.POSITION_CHANGE));
         }
      }
      
      protected function isInvalid(param1:String, ... rest) : Boolean
      {
         if(Boolean(this.invalidHash[param1]) || Boolean(this.invalidHash[Invalidation.ALL]))
         {
            return true;
         }
         while(rest.length > 0)
         {
            if(this.invalidHash[rest.pop()])
            {
               return true;
            }
         }
         return false;
      }
      
      override public function set x(param1:Number) : void
      {
         this.setPosition(param1,this._y);
      }
      
      public function drawNow() : void
      {
         this.draw();
      }
      
      private function callLaterDispatcher(param1:Event) : void
      {
         var _loc3_:Object = null;
         if(param1.type == Event.ADDED_TO_STAGE)
         {
            removeEventListener(Event.ADDED_TO_STAGE,this.callLaterDispatcher);
            stage.addEventListener(Event.RENDER,this.callLaterDispatcher,false,0,true);
            stage.invalidate();
            return;
         }
         param1.target.removeEventListener(Event.RENDER,this.callLaterDispatcher);
         if(stage == null)
         {
            addEventListener(Event.ADDED_TO_STAGE,this.callLaterDispatcher,false,0,true);
            return;
         }
         inCallLaterPhase = true;
         var _loc2_:Dictionary = this.callLaterMethods;
         for(_loc3_ in _loc2_)
         {
            _loc3_();
            delete _loc2_[_loc3_];
         }
         inCallLaterPhase = false;
      }
      
      override public function get x() : Number
      {
         return this._x;
      }
      
      public function invalidate(param1:String = "all", param2:Boolean = true) : void
      {
         this.invalidHash[param1] = true;
         if(param2)
         {
            this.callLater(this.draw);
         }
      }
   }
}

