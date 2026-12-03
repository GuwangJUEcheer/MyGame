package com.mxw.uifl.base.controls
{
   import com.mxw.common.gameCommon.utils.BatchUtil;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.api.IButton;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.utils.getTimer;
   
   public class MButton extends Sprite implements IButton
   {
      
      private static const STATE_UP:String = "up";
      
      private static const STATE_OVER:String = "over";
      
      private static const STATE_DOWN:String = "down";
      
      public static const STATE_DISABLED:String = "disabled";
      
      protected var _selected:Boolean = false;
      
      protected var _enabled:Boolean = true;
      
      private var _state:String;
      
      public var tf:TextField;
      
      public var disabledSkin:Sprite;
      
      private var _textFilter:Array;
      
      public var selectedOverSkin:Sprite;
      
      public var selectedUpSkin:Sprite;
      
      public var upSkin:Sprite;
      
      public var intervalTime:Number = 1000;
      
      protected var _isScale9Grid:Boolean = false;
      
      public var downSkin:Sprite;
      
      private var _disabledTextFilter:Array = getGlowFilter(2039582);
      
      protected var _width:Number;
      
      protected var _realWidth:Number;
      
      private var _lastClikTime:Number = 0;
      
      public var selectedDisabledSkin:Sprite;
      
      private var _paddingRight:Number = 7;
      
      protected var backs:Object;
      
      public var overSkin:Sprite;
      
      private var _paddingLeft:Number = 7;
      
      public var selectedDownSkin:Sprite;
      
      protected var textColors:Object = {
         "up":16577692,
         "over":16777155,
         "down":11316658,
         "disabled":9671571
      };
      
      public function MButton()
      {
         super();
         this.init();
      }
      
      public static function getGlowFilter(param1:uint = 0, param2:Number = 2, param3:Number = 2) : Array
      {
         return [new GlowFilter(param1,1,param2,param3,10,1,false,false)];
      }
      
      public function get upTextColor() : uint
      {
         return this.textColors.up;
      }
      
      public function set isDelay(param1:Boolean) : void
      {
         if(param1)
         {
            this._lastClikTime = getTimer();
            addEventListener(MouseEvent.CLICK,this.clickHandler,false,1000);
         }
         else
         {
            removeEventListener(MouseEvent.CLICK,this.clickHandler);
         }
      }
      
      public function set overTextColor(param1:uint) : void
      {
         this.textColors.over = param1;
         this.drawState();
      }
      
      override public function set width(param1:Number) : void
      {
         this._width = Math.round(param1);
         this.drawSize();
      }
      
      protected function init() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:TextFormat = null;
         this.backs = {
            "up":this.upSkin,
            "over":this.overSkin,
            "down":this.downSkin,
            "disabled":this.disabledSkin,
            "selectedUp":this.selectedUpSkin,
            "selectedOver":this.selectedOverSkin,
            "selectedDown":this.selectedDownSkin,
            "selectedDisabled":this.selectedDisabledSkin
         };
         for(_loc1_ in this.backs)
         {
            if(this.backs[_loc1_] == null)
            {
               delete this.backs[_loc1_];
            }
         }
         focusRect = false;
         tabEnabled = false;
         buttonMode = true;
         mouseChildren = false;
         this._realWidth = width;
         this._state = STATE_UP;
         if(this.tf)
         {
            _loc2_ = new TextFormat();
            _loc2_.size = 12;
            _loc2_.font = LangUtil.get("COMMON_FONT");
            _loc2_.leftMargin = _loc2_.rightMargin = 0;
            this.tf.setTextFormat(_loc2_);
            this.tf.defaultTextFormat = _loc2_;
            this.tf.selectable = false;
            this._textFilter = this.tf.filters = getGlowFilter(6824704);
         }
         this.drawState();
      }
      
      protected function drawText() : void
      {
         var _loc1_:TextField = new TextField();
         _loc1_.type = TextFieldType.INPUT;
         _loc1_.autoSize = TextFieldAutoSize.LEFT;
         _loc1_.multiline = false;
         _loc1_.wordWrap = false;
         _loc1_.text = this.tf.text;
         var _loc2_:Number = _loc1_.width;
         this.tf.width = _loc2_;
         this._width = _loc2_ + (this._paddingLeft - 3) + (this._paddingRight - 5) + 1;
         this.drawSize();
      }
      
      public function set paddingRight(param1:Number) : void
      {
         this._paddingRight = param1;
         this.drawSize();
      }
      
      public function get state() : String
      {
         return this._state;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set textFilters(param1:Array) : void
      {
         this._textFilter = this.tf.filters = param1;
      }
      
      private function onRollOver(param1:MouseEvent) : void
      {
         this.state = STATE_OVER;
      }
      
      private function clickHandler(param1:MouseEvent) : void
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
      
      protected function addEvent() : void
      {
         this.addEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         this.addEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         this.addEventListener(MouseEvent.MOUSE_DOWN,this.onPress);
         this.addEventListener(MouseEvent.MOUSE_UP,this.onRelease);
      }
      
      public function set state(param1:String) : void
      {
         if(this._state != param1)
         {
            this._state = param1;
            this.drawState();
         }
      }
      
      protected function drawState() : void
      {
         var _loc2_:DisplayObject = null;
         if(this._enabled)
         {
            this.addEvent();
         }
         else
         {
            this.removeEvent();
         }
         var _loc1_:String = this.enabled ? this.state : STATE_DISABLED;
         if(this.tf != null)
         {
            this.tf.textColor = this.textColors[_loc1_];
         }
         if(this._selected)
         {
            _loc1_ = "selected" + _loc1_.substr(0,1).toUpperCase() + _loc1_.substr(1);
         }
         for each(_loc2_ in this.backs)
         {
            if(contains(_loc2_))
            {
               removeChild(_loc2_);
            }
         }
         if(this.backs[_loc1_])
         {
            addChildAt(this.backs[_loc1_] as DisplayObject,0);
         }
      }
      
      public function set enabled(param1:Boolean) : void
      {
         if(this._enabled != param1)
         {
            this._enabled = param1;
            mouseEnabled = param1;
            if(this.tf)
            {
               if(this._enabled)
               {
                  this.tf.filters = this._textFilter;
               }
               else
               {
                  this.tf.filters = this._disabledTextFilter ? this._disabledTextFilter : this._textFilter;
               }
            }
            this.drawState();
         }
      }
      
      public function get text() : String
      {
         if(this.tf != null)
         {
            return this.tf.text;
         }
         return "";
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this.drawState();
         }
      }
      
      public function get _textColor() : uint
      {
         return this.textColors.up;
      }
      
      public function get disabledTextColor() : uint
      {
         return this.textColors.disabled;
      }
      
      public function set upTextColor(param1:uint) : void
      {
         this.textColors.up = param1;
         this.drawState();
      }
      
      public function get enabled() : Boolean
      {
         return this._enabled;
      }
      
      public function get overTextColor() : uint
      {
         return this.textColors.over;
      }
      
      public function set disabledTextColor(param1:uint) : void
      {
         this.textColors.disabled = param1;
         this.drawState();
      }
      
      public function set isScale9Grid(param1:Boolean) : void
      {
         this._isScale9Grid = param1;
         this.drawSize();
      }
      
      private function onPress(param1:MouseEvent) : void
      {
         this.state = STATE_DOWN;
      }
      
      public function setAllStatsColor(param1:uint, param2:uint, param3:uint, param4:uint) : void
      {
         this.textColors.up = param1;
         this.textColors.over = param2;
         this.textColors.down = param3;
         this.textColors.disabled = param4;
         this.drawState();
      }
      
      private function onRelease(param1:MouseEvent) : void
      {
         this.state = STATE_UP;
         this.onClick();
      }
      
      public function set text(param1:String) : void
      {
         if(this.tf != null)
         {
            this.tf.text = param1;
            this.drawText();
         }
      }
      
      public function set disabledTextFilters(param1:Array) : void
      {
         this._disabledTextFilter = param1;
      }
      
      protected function drawSize() : void
      {
         if(this._isScale9Grid)
         {
            if(this.tf)
            {
               this.tf.x = this._paddingLeft - 3;
               this.tf.width = this._width - (this._paddingLeft - 3) - (this._paddingRight - 5);
            }
            BatchUtil.eachChange(this.backs,{"width":this._width});
         }
         else
         {
            if(this.tf)
            {
               this.tf.width = this._realWidth;
            }
            BatchUtil.eachChange(this.backs,{"width":this._realWidth});
         }
      }
      
      public function set downTextColor(param1:uint) : void
      {
         this.textColors.down = param1;
         this.drawState();
      }
      
      protected function onClick() : void
      {
      }
      
      public function get isScale9Grid() : Boolean
      {
         return this._isScale9Grid;
      }
      
      public function set _textColor(param1:uint) : void
      {
         this.upTextColor = param1;
         this.overTextColor = param1;
         this.downTextColor = param1;
         this.disabledTextColor = param1;
      }
      
      protected function removeEvent() : void
      {
         this.removeEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         this.removeEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         this.removeEventListener(MouseEvent.MOUSE_DOWN,this.onPress);
         this.removeEventListener(MouseEvent.MOUSE_UP,this.onRelease);
      }
      
      public function set htmlText(param1:String) : void
      {
         if(this.tf != null)
         {
            this.tf.htmlText = param1;
            this.drawText();
         }
      }
      
      private function onRollOut(param1:MouseEvent) : void
      {
         this.state = STATE_UP;
      }
      
      public function set paddingLeft(param1:Number) : void
      {
         this._paddingLeft = param1;
         this.drawSize();
      }
   }
}

