package com.mxw.map.renders
{
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.map.data.Back;
   import flash.display.MovieClip;
   import flash.geom.Rectangle;
   
   public class MapBackGroup extends MovieClip
   {
      
      protected var _cellWidth:Number;
      
      protected var _stageHeight:Number;
      
      protected var _stageWidth:Number;
      
      protected var _data:Back;
      
      public var startCameraX:int;
      
      public var startCameraY:int;
      
      public var offsetX:int = 0;
      
      public var offsetY:int = 0;
      
      protected var _minX:int;
      
      protected var _minY:int;
      
      public var startX:int;
      
      public var startY:int;
      
      protected var _cellHeight:Number;
      
      protected var _maxX:int;
      
      private var __curCameraX:Number;
      
      private var __curCameraY:Number;
      
      protected var _maxY:int;
      
      protected var _scrollRect:Rectangle;
      
      public var images:Array = [];
      
      public function MapBackGroup()
      {
         super();
      }
      
      protected function drawHorizontal() : void
      {
         var _loc1_:MapBackRender = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc1_ = this.createBackRender();
         if(_loc1_.image != null)
         {
            this._cellWidth = Math.abs(_loc1_.image.displayContent.x) * 2;
            _loc2_ = Math.ceil(this._stageWidth / this._cellWidth) + 2;
            _loc3_ = 1;
            while(_loc3_ < _loc2_)
            {
               _loc1_ = this.createBackRender();
               _loc1_.x = this._cellWidth * _loc3_;
               _loc1_.y = 0;
               _loc3_++;
            }
            this.startX = this._data.x - Math.ceil((this._data.x - this._minX) / this._cellWidth) * this._cellWidth;
            this.startY = this._data.y;
            x = this.startCameraX + this.startX;
            y = this.startCameraY + this.startY;
         }
      }
      
      public function initRect(param1:int, param2:int, param3:int, param4:int) : void
      {
         this._minX = param1;
         this._maxX = param2;
         this._minY = param3;
         this._maxY = param4;
         this._stageWidth = this._maxX - this._minX;
         this._stageHeight = this._maxY - this._minY;
      }
      
      protected function updatePosition() : void
      {
         var _loc2_:int = 0;
         var _loc1_:int = this.__curCameraX - this.startCameraX;
         _loc2_ = this.__curCameraY - this.startCameraY;
         x = 0 + this.startCameraX + this.startX + _loc1_ * (1 + this.data.rx / 100);
         y = 0 + this.startCameraY + this.startY + _loc2_ * (1 + this.data.ry / 100);
      }
      
      public function tick(param1:int) : void
      {
      }
      
      override public function set scrollRect(param1:Rectangle) : void
      {
         this._scrollRect = param1;
         this.__curCameraX = this._scrollRect ? this._scrollRect.x + this._scrollRect.width / 2 : 0;
         this.__curCameraY = this._scrollRect ? this._scrollRect.y + this._scrollRect.height : 0;
         this.updatePosition();
      }
      
      public function get data() : Back
      {
         return this._data;
      }
      
      protected function drawFullScreen() : void
      {
         var _loc1_:MapBackRender = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         _loc1_ = this.createBackRender();
         if(_loc1_.image != null)
         {
            this._cellWidth = Math.abs(_loc1_.image.displayContent.x) * 2;
            this._cellHeight = Math.abs(_loc1_.image.displayContent.y) * 2;
            _loc2_ = Math.ceil(this._stageWidth / this._cellWidth) + 2;
            _loc3_ = Math.ceil(this._stageHeight / this._cellHeight) + 2;
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               _loc5_ = 1;
               while(_loc5_ < _loc3_)
               {
                  _loc1_ = this.createBackRender();
                  _loc1_.x = this._cellWidth * _loc4_;
                  _loc1_.y = this._cellHeight * _loc5_;
                  _loc5_++;
               }
               _loc4_++;
            }
            this.startX = this._data.x - Math.ceil((this._data.x - this._minX) / this._cellWidth) * this._cellWidth;
            this.startY = this._data.y - Math.ceil((this._data.y - this._minY) / this._cellHeight) * this._cellHeight;
            x = this.startCameraX + this.startX;
            y = this.startCameraY + this.startY;
         }
      }
      
      protected function draw() : void
      {
         var _loc1_:int = MathAD.mod(this._data.type,8);
         switch(_loc1_)
         {
            case 0:
               this.drawNormal();
               break;
            case 1:
            case 4:
               this.drawHorizontal();
               break;
            case 2:
            case 5:
               this.drawVertical();
               break;
            case 3:
            case 6:
            case 7:
               this.drawFullScreen();
         }
      }
      
      protected function drawNormal() : void
      {
         var _loc1_:MapBackRender = null;
         _loc1_ = this.createBackRender();
         this.startX = this._data.x;
         this.startY = this._data.y;
         x = this.startCameraX + this.data.x;
         y = this.startCameraY + this.data.y;
      }
      
      public function set data(param1:Back) : void
      {
         this._data = param1;
         this.draw();
      }
      
      override public function get scrollRect() : Rectangle
      {
         return this._scrollRect;
      }
      
      protected function drawVertical() : void
      {
         var _loc1_:MapBackRender = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc1_ = this.createBackRender();
         if(_loc1_.image != null)
         {
            this._cellHeight = Math.abs(_loc1_.image.displayContent.y) * 2;
            _loc2_ = Math.ceil(this._stageHeight / this._cellHeight) + 2;
            _loc3_ = 1;
            while(_loc3_ < _loc2_)
            {
               _loc1_ = this.createBackRender();
               _loc1_.x = 0;
               _loc1_.y = this._cellHeight * _loc3_;
               _loc3_++;
            }
            this.startX = this._data.x;
            this.startY = this._data.y - Math.ceil((this._data.y - this._minY) / this._cellHeight) * this._cellHeight;
            x = this.startCameraX + this.startX;
            y = this.startCameraY + this.startY;
         }
      }
      
      protected function createBackRender() : MapBackRender
      {
         var _loc1_:MapBackRender = null;
         _loc1_ = new MapBackRender(this.data);
         if(this.data.f != 0)
         {
            _loc1_.scaleX = -1;
         }
         _loc1_.alpha = this.data.a / 255;
         addChild(_loc1_);
         this.images.push(_loc1_);
         return _loc1_;
      }
   }
}

