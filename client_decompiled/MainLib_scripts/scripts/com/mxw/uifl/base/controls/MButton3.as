package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.api.IButton;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class MButton3 extends Sprite implements IButton
   {
      
      public static const STATE_UP:String = "up";
      
      public static const STATE_OVER:String = "over";
      
      public static const STATE_DOWN:String = "down";
      
      public static const STATE_DISABLED:String = "disabled";
      
      private var _enabled:Boolean;
      
      protected var _text:String;
      
      private var _flickerTime:Timer;
      
      private var _flickerColor:uint = 16711680;
      
      public var intervalTime:Number = 1000;
      
      public var selectedUpSkin:DisplayObject;
      
      public var _canScroll:Boolean = false;
      
      private var _disabledTextFilter:Array = getGlowFilter(2039582);
      
      protected var _height:Number = 0;
      
      public var speed:Number = 2;
      
      private var _lastClikTime:Number = 0;
      
      private var _curSpeed:int = 3;
      
      public var _moveTextFiled:Bitmap;
      
      public var tf:TextField;
      
      public var _timer:Timer;
      
      private var _curBlue:int = 6;
      
      public var paddingRight:Number = 0;
      
      protected var _state:String;
      
      protected var _textColors:Object = {
         "up":16577692,
         "over":16777155,
         "down":11316658,
         "disabled":9671571
      };
      
      private var _textFilter:Array = getGlowFilter(6824704);
      
      public var upSkin:DisplayObject;
      
      public var _moveMask:Shape;
      
      protected var _isScale9Grid:Boolean = false;
      
      public var paddingLeft:Number = 0;
      
      protected var _width:Number = 0;
      
      public var _mask:Shape;
      
      protected var _selected:Boolean;
      
      public function MButton3()
      {
         super();
         this.init();
      }
      
      public static function getGlowFilter(param1:uint = 0, param2:Number = 2, param3:Number = 2) : Array
      {
         return [new GlowFilter(param1,1,param2,param3,10,1,false,false)];
      }
      
      private function mouseUpHandler(param1:MouseEvent) : void
      {
         this._state = STATE_UP;
         this.updateState();
         this.onClick();
      }
      
      protected function init() : void
      {
         var _loc1_:TextFormat = null;
         mouseChildren = false;
         if(!this.tf)
         {
            this.tf = new TextField();
            this.tf.y = 2;
         }
         this.tf.autoSize = TextFieldAutoSize.LEFT;
         this.tf.multiline = false;
         this.tf.selectable = false;
         this.tf.mouseEnabled = false;
         if(this.tf.defaultTextFormat)
         {
            _loc1_ = this.tf.defaultTextFormat;
            _loc1_.font = LangUtil.get("COMMON_FONT");
         }
         else
         {
            _loc1_ = new TextFormat(LangUtil.get("COMMON_FONT"),12);
         }
         this.tf.defaultTextFormat = _loc1_;
         this.tf.setTextFormat(_loc1_);
         this._state = STATE_UP;
         buttonMode = useHandCursor = this._enabled = true;
         if(this.selectedUpSkin == null)
         {
            this.selectedUpSkin = this.upSkin;
         }
         else
         {
            this.selectedUpSkin.visible = false;
         }
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         addChild(this.tf);
         this.setRealSize();
         this.drawSkin();
         this.updateState();
         this.measure();
         this.addMouseEventLisener();
      }
      
      private function rollOverHandler(param1:MouseEvent) : void
      {
         this._state = STATE_OVER;
         this.updateState();
         if(this._canScroll)
         {
            this.scrollText();
         }
      }
      
      public function get disabledTextColor() : uint
      {
         return this._textColors.disabled;
      }
      
      public function set textFilters(param1:Array) : void
      {
         this._textFilter = this.tf.filters = param1;
         this.updateState();
      }
      
      private function startMoveText() : void
      {
         this._moveTextFiled.visible = false;
         if(!this._timer)
         {
            this._timer = new Timer(100);
         }
         this._timer.addEventListener(TimerEvent.TIMER,this.moveText,false,0,true);
         this._timer.start();
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function set disabledTextColor(param1:uint) : void
      {
         this._textColors.disabled = param1;
         this.updateTextState();
      }
      
      private function onTimerHand(param1:TimerEvent) : void
      {
         this.filters = [new GlowFilter(this._flickerColor,1,this._curBlue,this._curBlue)];
         this._curBlue += this._curSpeed * 1;
         if(this._curBlue >= 25)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 6)
         {
            this._curSpeed *= -1;
         }
      }
      
      public function get textColor() : uint
      {
         return this._textColors.up;
      }
      
      public function showFlicker(param1:int = 3, param2:uint = 16711680) : void
      {
         this._curSpeed = param1;
         this._flickerColor = param2;
         if(this._flickerTime)
         {
            this._flickerTime.reset();
            this._flickerTime.start();
         }
         else
         {
            this._flickerTime = new Timer(50);
            this._flickerTime.start();
            this._flickerTime.addEventListener(TimerEvent.TIMER,this.onTimerHand);
         }
      }
      
      public function stopScrollText() : void
      {
         if(Boolean(this._moveTextFiled) && Boolean(this._moveTextFiled.parent))
         {
            removeChild(this._moveTextFiled);
         }
         this._moveTextFiled = null;
         if(Boolean(this._moveMask) && Boolean(this._moveMask.parent))
         {
            removeChild(this._moveMask);
         }
         this._moveMask = null;
         if(this._timer)
         {
            this._timer.stop();
            this._timer.reset();
            this._timer.removeEventListener(TimerEvent.TIMER,this.moveText);
         }
         this.updateTextLayout();
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this.drawSkin();
         }
      }
      
      protected function setRealSize() : void
      {
         if(this.upSkin)
         {
            this._width = this.upSkin.width || 0;
            this._height = this.upSkin.height || 0;
         }
      }
      
      public function setAllStatsColor(param1:uint, param2:uint, param3:uint, param4:uint) : void
      {
         this._textColors.up = param1;
         this._textColors.over = param2;
         this._textColors.down = param3;
         this._textColors.disabled = param4;
         this.updateTextState();
      }
      
      public function invalidateDisplayList() : void
      {
         CallaterManager.callater(this.updateDisplayList);
      }
      
      protected function updateScrollText() : void
      {
         var _loc1_:Graphics = null;
         if(this.tf.width > this._width - this.paddingLeft - this.paddingRight)
         {
            this._canScroll = true;
            if(!this._mask)
            {
               this._mask = new Shape();
               addChild(this._mask);
            }
            this.tf.mask = this._mask;
            this.updateTextLayout();
            this._mask.x = this.tf.x;
            this._mask.y = this.tf.y;
            _loc1_ = this._mask.graphics;
            _loc1_.clear();
            _loc1_.beginFill(0,0);
            _loc1_.drawRect(0,0,this._width - this.tf.x - 3 - this.paddingRight,this.tf.height);
            _loc1_.endFill();
         }
         else
         {
            this._canScroll = false;
            this.stopScrollText();
         }
      }
      
      override public function set height(param1:Number) : void
      {
         if(this._height != param1)
         {
            this._height = param1;
         }
      }
      
      protected function updateState() : void
      {
         this.updateTextState();
         var _loc1_:Array = new Array();
         if(this._state != MButton3.STATE_DISABLED)
         {
            _loc1_.push(StyleUtil.getLightFilter(StyleUtil.skinFilters[this._state]));
         }
         else
         {
            _loc1_.push(StyleUtil.getGrayFilter());
         }
         var _loc2_:DisplayObject = this._selected ? this.selectedUpSkin : this.upSkin;
         if(_loc2_)
         {
            _loc2_.filters = _loc1_;
         }
      }
      
      public function get enabled() : Boolean
      {
         return this._enabled;
      }
      
      protected function addMouseEventLisener() : void
      {
         addEventListener(MouseEvent.MOUSE_DOWN,this.mouseDownHandler);
         addEventListener(MouseEvent.ROLL_OUT,this.rollOutHandler);
         addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHandler);
         addEventListener(MouseEvent.ROLL_OVER,this.rollOverHandler);
         addEventListener(MouseEvent.MOUSE_UP,this.mouseUpHandler);
      }
      
      public function set text(param1:String) : void
      {
         this._text = param1;
         this.tf.text = this._text;
         this.measure(true);
      }
      
      public function hideFlicker() : void
      {
         if(this._flickerTime)
         {
            this._flickerTime.stop();
            this.filters = [];
         }
      }
      
      protected function measure(param1:Boolean = false) : void
      {
         var _loc2_:Number = 20;
         if(this._isScale9Grid)
         {
            _loc2_ = this.tf.width + 6;
         }
         else
         {
            _loc2_ = this._width;
         }
         this._width = _loc2_;
         if(param1)
         {
            this.updateDisplayList();
         }
         else
         {
            this.invalidateDisplayList();
         }
      }
      
      protected function createMoveTextField() : void
      {
         var _loc1_:Graphics = null;
         if(!this._moveTextFiled)
         {
            this._moveTextFiled = new Bitmap();
            addChild(this._moveTextFiled);
            this._moveMask = new Shape();
            this._moveMask.x = this.tf.x;
            this._moveMask.y = this.tf.y;
            addChild(this._moveMask);
            _loc1_ = this._moveMask.graphics;
            _loc1_.clear();
            _loc1_.beginFill(0,0);
            _loc1_.drawRect(0,0,this._width - this.tf.x - 3 - this.paddingRight,this.tf.height);
            _loc1_.endFill();
            this._moveTextFiled.mask = this._moveMask;
         }
      }
      
      private function mouseDownHandler(param1:MouseEvent) : void
      {
         this._state = STATE_DOWN;
         this.updateState();
      }
      
      protected function updateTextLayout() : void
      {
         if(this.tf.width > this._width)
         {
            this.tf.x = this.paddingLeft + 2;
         }
         else
         {
            this.tf.x = this.paddingLeft + (this._width - this.tf.width - this.paddingLeft - this.paddingRight) / 2;
         }
      }
      
      public function set downTextColor(param1:uint) : void
      {
         this._textColors.down = param1;
         this.updateTextState();
      }
      
      public function set textColor(param1:uint) : void
      {
         this.upTextColor = param1;
         this.overTextColor = param1;
         this.downTextColor = param1;
         this.disabledTextColor = param1;
         this.updateTextState();
      }
      
      private function rollOutHandler(param1:MouseEvent) : void
      {
         this._state = STATE_UP;
         this.updateState();
         this.stopScrollText();
      }
      
      public function set enabled(param1:Boolean) : void
      {
         if(this._enabled != param1)
         {
            this._enabled = param1;
            if(this._enabled)
            {
               this.addMouseEventLisener();
               this._state = STATE_UP;
            }
            else
            {
               this.removeMouseEventLisener();
               this._state = STATE_DISABLED;
            }
            mouseEnabled = useHandCursor = this._enabled;
            this.updateState();
         }
      }
      
      public function set overTextColor(param1:uint) : void
      {
         this._textColors.over = param1;
         this.updateTextState();
      }
      
      override public function set width(param1:Number) : void
      {
         if(this._width != param1)
         {
            this._width = param1 || 0;
            this.invalidateDisplayList();
         }
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      private function moveText(param1:TimerEvent) : void
      {
         this._moveTextFiled.visible = true;
         this.tf.x -= this.speed;
         this._moveTextFiled.x -= this.speed;
         if(this.tf.x <= -this.tf.width + this.paddingLeft)
         {
            this.tf.x = this.tf.width + this.paddingLeft;
         }
         if(this._moveTextFiled.x <= -this.tf.width + this.paddingLeft)
         {
            this._moveTextFiled.x = this.tf.width + this.paddingLeft;
         }
      }
      
      private function mouseOutHandler(param1:MouseEvent) : void
      {
         this.stopScrollText();
      }
      
      protected function updateTextState() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = this._textColors[this._state];
         this.tf.setTextFormat(_loc1_);
         this.tf.defaultTextFormat = _loc1_;
         this.tf.filters = this._enabled ? this._textFilter : this._disabledTextFilter;
      }
      
      private function scrollText() : void
      {
         this.stopScrollText();
         this.createMoveTextField();
         this.tf.mask = null;
         var _loc1_:BitmapData = new BitmapData(this.tf.width,this.tf.height,true,16777215);
         _loc1_.draw(this.tf);
         this.tf.mask = this._mask;
         this._moveTextFiled.bitmapData = _loc1_;
         this._moveTextFiled.x = this.tf.x + this.tf.width;
         this._moveTextFiled.y = this.tf.y + 2;
         this.startMoveText();
      }
      
      public function set upTextColor(param1:uint) : void
      {
         this._textColors.up = param1;
         this.updateTextState();
      }
      
      public function get overTextColor() : uint
      {
         return this._textColors.over;
      }
      
      public function set isScale9Grid(param1:Boolean) : void
      {
         if(this._isScale9Grid != param1)
         {
            this._isScale9Grid = param1;
            this.measure();
         }
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      private function delayClickHandler(param1:MouseEvent) : void
      {
         var _loc2_:Number = getTimer();
         if(_loc2_ - this._lastClikTime >= this.intervalTime)
         {
            this._lastClikTime = _loc2_;
         }
         else
         {
            param1.stopImmediatePropagation();
         }
      }
      
      protected function removeMouseEventLisener() : void
      {
         removeEventListener(MouseEvent.MOUSE_DOWN,this.mouseDownHandler);
         removeEventListener(MouseEvent.ROLL_OUT,this.rollOutHandler);
         removeEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHandler);
         removeEventListener(MouseEvent.ROLL_OVER,this.rollOverHandler);
         removeEventListener(MouseEvent.MOUSE_UP,this.mouseUpHandler);
      }
      
      public function get upTextColor() : uint
      {
         return this._textColors.up;
      }
      
      protected function drawSkin() : void
      {
         var _loc1_:DisplayObject = this._selected ? this.upSkin : this.selectedUpSkin;
         if(_loc1_)
         {
            _loc1_.visible = false;
         }
         var _loc2_:DisplayObject = this._selected ? this.selectedUpSkin : this.upSkin;
         if(_loc2_)
         {
            _loc2_.visible = true;
            if(!_loc2_.parent)
            {
               addChildAt(_loc2_,0);
            }
         }
         this.invalidateDisplayList();
      }
      
      public function set disabledTextFilters(param1:Array) : void
      {
         this._disabledTextFilter = param1;
         this.updateState();
      }
      
      protected function onClick() : void
      {
         this.stopScrollText();
      }
      
      public function set isDelay(param1:Boolean) : void
      {
         if(param1)
         {
            this._lastClikTime = 0;
            addEventListener(MouseEvent.CLICK,this.delayClickHandler,false,1000);
         }
         else
         {
            removeEventListener(MouseEvent.CLICK,this.delayClickHandler);
         }
      }
      
      protected function updateDisplayList() : void
      {
         if(this._width <= 0 || this._height <= 0)
         {
            return;
         }
         var _loc1_:DisplayObject = this._selected ? this.selectedUpSkin : this.upSkin;
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,this._width,this._height);
         graphics.endFill();
         if(!_loc1_)
         {
            return;
         }
         _loc1_.width = this._width;
         if(!this._isScale9Grid && this.tf.width > this._width - this.paddingLeft - this.paddingRight)
         {
            this.tf.x = this.paddingLeft + 2;
            this.updateScrollText();
         }
         else
         {
            this.tf.mask = null;
            this._canScroll = false;
            this.stopScrollText();
            this.tf.x = this.paddingLeft + (this._width - this.tf.width - this.paddingLeft - this.paddingRight) / 2;
         }
      }
   }
}

