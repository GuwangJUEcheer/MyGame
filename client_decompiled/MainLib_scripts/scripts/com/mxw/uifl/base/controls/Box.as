package com.mxw.uifl.base.controls
{
   import com.mxw.uifl.base.controls.scrollBar.SmallScrollBar;
   import fl.controls.ScrollBar;
   import fl.controls.ScrollBarDirection;
   import fl.events.ScrollEvent;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.setTimeout;
   
   public class Box extends MUIComponent
   {
      
      public static const AUTO:String = "auto";
      
      public static const ON:String = "on";
      
      public static const OFF:String = "off";
      
      protected var _contentHeight:Number = 0;
      
      private var _horizontalAlign:Boolean;
      
      private var _hScrollBarVisible:Boolean;
      
      public var overShowScrollBar:Boolean = true;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingTop:Number = 0;
      
      protected var _hScrollBar:ScrollBar;
      
      protected var _contentWidth:Number = 0;
      
      protected var _verticalAlign:Boolean;
      
      private var _vScrollBarVisible:Boolean;
      
      private var _isScrollLeft:Boolean = false;
      
      private var _horizontalScrollPolicy:String = "auto";
      
      protected var _contenHolder:DisplayObject;
      
      protected var _mask:Shape;
      
      protected var _vScrollBar:ScrollBar;
      
      private var _verticalScrollPolicy:String = "auto";
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      public function Box()
      {
         super();
         addEventListener(MouseEvent.MOUSE_WHEEL,this.mouseWheelHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.rollOutHandler);
         addEventListener(MouseEvent.ROLL_OVER,this.rollOverHandler);
      }
      
      private function rollOutHandler(param1:MouseEvent) : void
      {
         if(this.overShowScrollBar)
         {
            this._hScrollBar.visible = false;
            this._vScrollBar.visible = false;
         }
      }
      
      public function set paddingTop(param1:Number) : void
      {
         if(param1 != this._paddingTop)
         {
            this._paddingTop = param1;
            invalidateDisplayList();
         }
      }
      
      public function set horizontalAlign(param1:Boolean) : void
      {
         this._horizontalAlign = param1;
         invalidateDisplayList();
      }
      
      public function get paddingRight() : Number
      {
         return this._paddingRight;
      }
      
      public function get paddingTop() : Number
      {
         return this._paddingTop;
      }
      
      private function rollOverHandler(param1:MouseEvent) : void
      {
         if(this.overShowScrollBar)
         {
            this._hScrollBar.visible = this._hScrollBarVisible;
            this._vScrollBar.visible = this._vScrollBarVisible;
         }
      }
      
      override protected function createChildren() : void
      {
         this.createContainer();
         this._mask = new Shape();
         addChild(this._mask);
         this._contenHolder.mask = this._mask;
         if(this.overShowScrollBar)
         {
            this._vScrollBar = new SmallScrollBar();
            this._hScrollBar = new SmallScrollBar();
         }
         else
         {
            this._vScrollBar = new ScrollBar();
            this._hScrollBar = new ScrollBar();
         }
         this._vScrollBar.width = 19;
         this._vScrollBar.height = 1;
         this._vScrollBar.direction = ScrollBarDirection.VERTICAL;
         this._vScrollBar.lineScrollSize = 4;
         this._vScrollBar.visible = false;
         this._vScrollBar.addEventListener(ScrollEvent.SCROLL,this.verticalScrollHandler,false,0,true);
         addChild(this._vScrollBar);
         this._hScrollBar.direction = ScrollBarDirection.HORIZONTAL;
         this._hScrollBar.lineScrollSize = 4;
         this._hScrollBar.visible = false;
         this._hScrollBar.width = 1;
         this._hScrollBar.addEventListener(ScrollEvent.SCROLL,this.horizontalScrollHandler,false,0,true);
         addChild(this._hScrollBar);
      }
      
      public function set paddingRight(param1:Number) : void
      {
         if(param1 != this._paddingRight)
         {
            this._paddingRight = param1;
            invalidateDisplayList();
         }
      }
      
      private function horizontalScrollHandler(param1:ScrollEvent) : void
      {
         this.setHorizontalScrollPosition(param1.position);
      }
      
      public function get paddingBottom() : Number
      {
         return this._paddingBottom;
      }
      
      protected function setVerticalScrollPosition(param1:Number) : void
      {
         this._contenHolder.y = -param1 + this.paddingTop;
      }
      
      public function get verticalAlign() : Boolean
      {
         return this._verticalAlign;
      }
      
      protected function mouseWheelHandler(param1:MouseEvent) : void
      {
         if(!this._vScrollBar.visible || this._contentHeight <= _height)
         {
            return;
         }
         this._vScrollBar.scrollPosition -= param1.delta * this._vScrollBar.pageScrollSize;
         this.setVerticalScrollPosition(this._vScrollBar.scrollPosition);
      }
      
      public function get maxVerticalScrollPosition() : Number
      {
         return this._vScrollBar.maxScrollPosition;
      }
      
      public function set paddingBottom(param1:Number) : void
      {
         if(param1 != this._paddingBottom)
         {
            this._paddingBottom = param1;
            invalidateDisplayList();
         }
      }
      
      public function removeAllContent() : void
      {
         while(DisplayObjectContainer(this._contenHolder).numChildren > 0)
         {
            DisplayObjectContainer(this._contenHolder).removeChildAt(0);
         }
         this.invalidateLayout();
      }
      
      protected function updateScrollBar() : void
      {
         var _loc1_:Number = _width - this._paddingLeft - this._paddingRight;
         var _loc2_:Number = _height - this._paddingTop - this._paddingBottom;
         if(this._verticalScrollPolicy == Box.ON)
         {
            this._vScrollBar.visible = true;
         }
         else if(this._verticalScrollPolicy == Box.OFF)
         {
            this._vScrollBar.visible = false;
         }
         if(this._verticalScrollPolicy == Box.AUTO)
         {
            if(this._contentHeight > _loc2_)
            {
               this._vScrollBarVisible = true;
            }
            else
            {
               this._vScrollBarVisible = false;
            }
         }
         if(this._horizontalScrollPolicy == Box.ON)
         {
            this._hScrollBarVisible = true;
         }
         else if(this._horizontalScrollPolicy == Box.OFF)
         {
            this._hScrollBarVisible = false;
         }
         if(this._horizontalScrollPolicy == Box.AUTO)
         {
            if(this._contentWidth > _loc1_)
            {
               this._hScrollBarVisible = true;
            }
            else
            {
               this._hScrollBarVisible = false;
            }
         }
         if(!this.overShowScrollBar)
         {
            this._hScrollBar.visible = this._hScrollBarVisible;
            this._vScrollBar.visible = this._vScrollBarVisible;
         }
         var _loc3_:Number = this._contentWidth;
         var _loc4_:Number = this._contentHeight;
         if(this._vScrollBarVisible || this._hScrollBarVisible)
         {
            _loc3_ = this._vScrollBarVisible ? _loc1_ - this._vScrollBar.width : _loc1_;
            _loc4_ = this._hScrollBarVisible ? _loc2_ - this._hScrollBar.height : _loc2_;
            this._hScrollBar.width = _loc3_;
            this._vScrollBar.height = _loc4_;
         }
         if(this._contentHeight > _loc2_)
         {
            this._vScrollBar.setScrollProperties(_loc2_,0,this._contentHeight - _loc2_,this._vScrollBar.lineScrollSize);
         }
         if(this._contentWidth > _loc1_)
         {
            this._hScrollBar.setScrollProperties(this._contentWidth,0,this._contentWidth - _loc1_,this._hScrollBar.lineScrollSize);
         }
         this._hScrollBar.validateNow();
         this._vScrollBar.validateNow();
         var _loc5_:Graphics = this._mask.graphics;
         _loc5_.clear();
         _loc5_.beginFill(65280,0.5);
         _loc5_.drawRect(0,0,this._contentWidth,_loc4_);
         _loc5_.endFill();
      }
      
      public function get paddingLeft() : Number
      {
         return this._paddingLeft;
      }
      
      public function get horizontalAlign() : Boolean
      {
         return this._horizontalAlign;
      }
      
      public function invalidateLayout() : void
      {
         callLater(this.updateLayout);
      }
      
      public function removeContentChild(param1:DisplayObject) : DisplayObject
      {
         if(DisplayObjectContainer(this._contenHolder).contains(param1))
         {
            DisplayObjectContainer(this._contenHolder).removeChild(param1);
         }
         this.invalidateLayout();
         return param1;
      }
      
      public function get verticalPosition() : Number
      {
         return this._vScrollBar.scrollPosition;
      }
      
      private function __scrollToBottom() : void
      {
         this._vScrollBar.scrollPosition = this._vScrollBar.maxScrollPosition;
      }
      
      public function set horizontalPosition(param1:Number) : void
      {
         this._hScrollBar.scrollPosition = param1;
      }
      
      protected function setHorizontalScrollPosition(param1:Number) : void
      {
         this._contenHolder.x = -param1 + this.paddingLeft;
      }
      
      public function set verticalAlign(param1:Boolean) : void
      {
         this._verticalAlign = param1;
         invalidateDisplayList();
      }
      
      protected function updateLayout() : void
      {
         this._contentWidth = this._contenHolder.width;
         this._contentHeight = this._contenHolder.height;
         this.updateDisplayList();
         this.updateScrollBar();
      }
      
      public function addContentChild(param1:DisplayObject) : DisplayObject
      {
         DisplayObjectContainer(this._contenHolder).addChild(param1);
         this.invalidateLayout();
         return param1;
      }
      
      protected function createContainer() : void
      {
         this._contenHolder = new Sprite();
         addChild(this._contenHolder);
      }
      
      private function verticalScrollHandler(param1:ScrollEvent) : void
      {
         this.setVerticalScrollPosition(param1.position);
      }
      
      public function set horizontalScrollPolicy(param1:String) : void
      {
         if(this._horizontalScrollPolicy != param1)
         {
            this._horizontalScrollPolicy = param1;
         }
      }
      
      public function get horizontalPosition() : Number
      {
         return this._hScrollBar.scrollPosition;
      }
      
      public function set paddingLeft(param1:Number) : void
      {
         if(param1 != this._paddingLeft)
         {
            this._paddingLeft = param1;
            invalidateDisplayList();
         }
      }
      
      public function set verticalScrollPolicy(param1:String) : void
      {
         if(this._verticalScrollPolicy != param1)
         {
            this._verticalScrollPolicy = param1;
         }
      }
      
      public function scrollToBottom() : void
      {
         setTimeout(this.__scrollToBottom,100);
      }
      
      public function get maxHorizontalScrollPosition() : Number
      {
         return this._hScrollBar.maxScrollPosition;
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         var _loc1_:Number = _width - this._paddingLeft - this._paddingRight;
         var _loc2_:Number = _height - this._paddingTop - this._paddingBottom;
         if(this._contentWidth < _loc1_ && this._horizontalAlign)
         {
            this._contenHolder.x = (_width - this._contentWidth) / 2;
         }
         else
         {
            this._contenHolder.x = this._isScrollLeft ? this._vScrollBar.x + this._vScrollBar.width : this._paddingLeft;
         }
         if(this._contentHeight < _loc2_ && this._verticalAlign)
         {
            this._contenHolder.y = (_height - this._contentHeight) / 2;
         }
         else
         {
            this._contenHolder.y = this._paddingTop;
         }
         this._mask.x = this._contenHolder.x;
         this._mask.y = this._contenHolder.y;
         this._vScrollBar.x = this._isScrollLeft ? this._paddingLeft : _width - this._vScrollBar.width - this._paddingRight;
         this._vScrollBar.y = this._paddingTop;
         this._hScrollBar.y = _height - this._hScrollBar.height - this._paddingBottom;
         this._hScrollBar.x = this._paddingLeft;
      }
      
      public function set isScrollLeft(param1:Boolean) : void
      {
         this._isScrollLeft = param1;
         invalidateDisplayList();
      }
      
      public function set verticalPosition(param1:Number) : void
      {
         this._vScrollBar.scrollPosition = param1;
      }
   }
}

