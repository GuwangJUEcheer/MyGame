package com.mxw.game.world
{
   import com.mxw.map.IMap;
   import flash.display.DisplayObject;
   import flash.geom.Rectangle;
   
   public class Camera
   {
      
      protected var _useTween:Boolean = false;
      
      public var selfFrameRate:Boolean = false;
      
      protected var _rect:Rectangle;
      
      public var pastTime:int = 0;
      
      protected var _innerRect:Rectangle = new Rectangle(0,0,256,256);
      
      protected var _focusRect:Rectangle = new Rectangle(0,0,0,60);
      
      public var frameTime:int = 33;
      
      protected var _map:IMap;
      
      public var frameRate:int = 30;
      
      protected var _focusObject:DisplayObject;
      
      private var firstTickCamera:Boolean = true;
      
      public function Camera(param1:Number, param2:Number, param3:Number, param4:Number)
      {
         super();
         this._rect = new Rectangle(param1,param2,param3,param4);
      }
      
      public function get y() : Number
      {
         return this._rect.y;
      }
      
      public function gotoFocusObjectCenter(param1:Boolean = false) : void
      {
         var _loc2_:int = this._focusObject.x - this._rect.width / 2;
         var _loc3_:int = this._focusObject.y - this._rect.height / 2 - 128;
         if(this._map.viewRect != null && this._map.viewRect.left != int.MIN_VALUE)
         {
            _loc2_ = Math.max(this._map.viewRect.left,_loc2_);
            _loc2_ = Math.min(this._map.viewRect.right - this._rect.width,_loc2_);
            if(this._map.viewRect.height > 0)
            {
               _loc3_ = Math.max(this._map.viewRect.top,_loc3_);
               _loc3_ = Math.min(this._map.viewRect.bottom - this._rect.height,_loc3_);
            }
         }
         var _loc4_:int = _loc2_ - this._rect.x;
         var _loc5_:int = _loc3_ - this._rect.y;
         if(_loc4_ == 0 && _loc5_ == 0)
         {
            this._map.scrollRect = this._rect;
            return;
         }
         if(Math.abs(_loc4_) >= 2)
         {
            if(param1)
            {
               this._rect.x += Math.floor(_loc4_ / 2);
            }
            else
            {
               this._rect.x = _loc2_;
            }
         }
         else
         {
            this._rect.x = _loc2_;
         }
         if(Math.abs(_loc5_) >= 2)
         {
            if(param1)
            {
               this._rect.y += Math.floor(_loc5_ / 2);
            }
            else
            {
               this._rect.y = _loc3_;
            }
         }
         else
         {
            this._rect.y = _loc3_;
         }
         this._map.scrollRect = this._rect;
      }
      
      public function gotoFocusObject(param1:Boolean = false) : void
      {
         this._focusRect.x = this._focusObject.x;
         this._focusRect.y = this._focusObject.y - this._focusRect.height;
         if(!this._innerRect.containsRect(this._focusRect))
         {
            if(this._focusRect.x <= this._innerRect.x)
            {
               --this._focusRect.x;
            }
            if(this._focusRect.x >= this._innerRect.right)
            {
               this._innerRect.x = this._focusRect.x - this._innerRect.width + 1;
            }
            if(this._focusRect.y <= this._innerRect.y)
            {
               --this._focusRect.y;
            }
            if(this._focusRect.bottom >= this._innerRect.bottom)
            {
               this._innerRect.y = this._focusRect.bottom - this._innerRect.height + 1;
            }
         }
         var _loc2_:int = (this._innerRect.left + this._innerRect.right) / 2 - this._rect.width / 2;
         var _loc3_:int = (this._innerRect.top + this._innerRect.bottom) / 2 - this._rect.height / 2;
         if(this._map.viewRect != null && this._map.viewRect.left != int.MIN_VALUE)
         {
            _loc2_ = Math.max(this._map.viewRect.left,_loc2_);
            _loc2_ = Math.min(this._map.viewRect.right - this._rect.width,_loc2_);
            if(this._map.viewRect.height > 0)
            {
               _loc3_ = Math.max(this._map.viewRect.top,_loc3_);
               _loc3_ = Math.min(this._map.viewRect.bottom - this._rect.height,_loc3_);
            }
         }
         var _loc4_:int = _loc2_ - this._rect.x;
         var _loc5_:int = _loc3_ - this._rect.y;
         if(_loc4_ == 0 && _loc5_ == 0 && !this.firstTickCamera)
         {
            return;
         }
         if(Math.abs(_loc4_) >= 2)
         {
            if(param1)
            {
               this._rect.x += Math.floor(_loc4_ / 2);
            }
            else
            {
               this._rect.x = _loc2_;
            }
         }
         else
         {
            this._rect.x = _loc2_;
         }
         if(Math.abs(_loc5_) >= 2)
         {
            if(param1)
            {
               this._rect.y += Math.floor(_loc5_ / 2);
            }
            else
            {
               this._rect.y = _loc3_;
            }
         }
         else
         {
            this._rect.y = _loc3_;
         }
         this._map.scrollRect = this._rect;
         this.firstTickCamera = false;
      }
      
      public function tick(param1:int) : void
      {
         if(this.selfFrameRate)
         {
            this.pastTime += param1;
            if(this.pastTime > this.frameTime)
            {
               this.gotoFocusObject(this._useTween);
               this.pastTime = 0;
            }
         }
         else
         {
            this.gotoFocusObject(this._useTween);
         }
      }
      
      public function setRect(param1:Rectangle, param2:Boolean = false) : void
      {
         this._rect = param1;
         this.gotoFocusObjectCenter(param2);
      }
      
      public function set y(param1:Number) : void
      {
         this._rect.y = param1;
         this._map.scrollRect = this._rect;
      }
      
      public function setFocusObject(param1:DisplayObject) : void
      {
         this._focusObject = param1;
      }
      
      public function set x(param1:Number) : void
      {
         this._rect.x = param1;
         this._map.scrollRect = this._rect;
      }
      
      public function setViewMap(param1:IMap) : void
      {
         this._map = param1;
      }
      
      public function get x() : Number
      {
         return this._rect.x;
      }
   }
}

