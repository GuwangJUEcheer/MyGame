package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.core.BUI;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class MLabel extends BUI
   {
      
      private var _text:String;
      
      private var _textFormat:TextFormat;
      
      private var _toolTip:MToolTip;
      
      private var _canScroll:Boolean = false;
      
      private var _moveMask:Shape;
      
      public var speed:Number = 2;
      
      private var _mask:Shape;
      
      public var textField:TextField;
      
      private var _timer:Timer;
      
      private var _htmlText:String;
      
      public var showTip:Boolean = false;
      
      private var _isHtmlText:Boolean = false;
      
      public var adjustContent:Boolean = true;
      
      protected var _moveTextFiled:Bitmap;
      
      private var _maxTextWidth:Number;
      
      public var enableScrollText:Boolean = true;
      
      public function MLabel()
      {
         super();
         _x = 0;
         _y = 0;
         this.setSize(0,20);
         mouseChildren = false;
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_OUT,this.outHandler,false,0,true);
      }
      
      override public function setSize(param1:Number, param2:Number, param3:Boolean = true) : void
      {
         super.setSize(param1,param2,param3);
         if(isNaN(param1) || isNaN(param2))
         {
            return;
         }
         this.drawMask();
         if(!this.adjustContent && this.textField.text != "")
         {
            this.updateScrollText();
         }
         var _loc4_:Graphics = graphics;
         _loc4_.clear();
         _loc4_.beginFill(16777215,0);
         _loc4_.drawRect(0,0,_width,_height);
         _loc4_.endFill();
      }
      
      public function set textFormat(param1:TextFormat) : void
      {
         if(param1)
         {
            this._textFormat = param1;
            this.textField.setTextFormat(this._textFormat);
            this.textField.defaultTextFormat = this._textFormat;
            callLater(this.updateLayout);
         }
      }
      
      private function destroyToolTip() : void
      {
         if(this._toolTip)
         {
            this._toolTip.removeTip();
            this._toolTip = null;
         }
      }
      
      public function set bold(param1:Boolean) : void
      {
         this._textFormat.bold = param1;
         this.textFormat = this._textFormat;
      }
      
      private function cutText() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:int = 0;
         if(!this._isHtmlText)
         {
            _loc1_ = this.textField.width - 20;
            _loc2_ = this.textField.getCharIndexAtPoint(_loc1_,4);
            if(_loc2_ != -1)
            {
               this.textField.text = this._text.substring(0,_loc2_) + "...";
            }
         }
      }
      
      public function set align(param1:String) : void
      {
         this._textFormat.align = param1;
         this.textFormat = this._textFormat;
      }
      
      public function get maxTextWidth() : Number
      {
         return this._maxTextWidth;
      }
      
      public function get borderColor() : uint
      {
         return this.textField.borderColor;
      }
      
      public function get textWidth() : Number
      {
         return this.textField.textWidth;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         this.stopScrollText();
      }
      
      private function moveText(param1:TimerEvent) : void
      {
         this._moveTextFiled.visible = true;
         this.textField.x -= this.speed;
         this._moveTextFiled.x -= this.speed;
         if(this.textField.x <= -this.textField.width)
         {
            this.textField.x = this.textField.width;
         }
         if(this._moveTextFiled.x <= -this.textField.width)
         {
            this._moveTextFiled.x = this.textField.width;
         }
      }
      
      public function set underline(param1:Boolean) : void
      {
         this._textFormat.underline = param1;
         this.textFormat = this._textFormat;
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
      
      private function setToolTip() : void
      {
         var _loc1_:TextField = null;
         if(this.showTip)
         {
            if(this._isHtmlText)
            {
               _loc1_ = new TextField();
               _loc1_.htmlText = this._htmlText;
               this._toolTip = MToolTipText.createToolTip(stage,this,_loc1_.text);
            }
            else
            {
               this._toolTip = MToolTipText.createToolTip(stage,this,this._text);
            }
         }
      }
      
      override protected function initUI() : void
      {
         if(!this.textField)
         {
            this.createTextField();
         }
         this.textField.x = 0;
         this.textField.y = 2;
         this.textField.wordWrap = false;
         this.textField.multiline = false;
         this.textField.selectable = false;
         this.textField.type = TextFieldType.DYNAMIC;
         if(this.textField.defaultTextFormat)
         {
            this._textFormat = this.textField.defaultTextFormat;
         }
         else
         {
            this._textFormat = new TextFormat();
            this._textFormat.size = 12;
            this._textFormat.color = UIConfig.COMMON_TEXT_COLOR;
         }
         this._textFormat.font = LangUtil.get("COMMON_FONT");
         this.textField.defaultTextFormat = this._textFormat;
         this._mask = new Shape();
         addChild(this._mask);
         this.textField.mask = this._mask;
      }
      
      private function scrollText() : void
      {
         this.stopScrollText();
         if(!this.enableScrollText)
         {
            this.cutText();
            return;
         }
         this.createMoveTextField();
         this.textField.mask = null;
         var _loc1_:BitmapData = new BitmapData(this.textField.width,this.textField.height,true,16777215);
         _loc1_.draw(this.textField);
         this.textField.mask = this._mask;
         this._moveTextFiled.bitmapData = _loc1_;
         this._moveTextFiled.x = this.textField.x + this.textField.width;
         this._moveTextFiled.y = this.textField.y;
         this.startMoveText();
      }
      
      public function set maxTextWidth(param1:Number) : void
      {
         if(!isNaN(param1))
         {
            this._maxTextWidth = param1;
            if(this.textField.text)
            {
               this.updateLayout();
            }
         }
      }
      
      public function get border() : Boolean
      {
         return this.textField.border;
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      private function createTextField() : void
      {
         this.textField = new TextField();
         this.textField.width = 0;
         this.textField.height = 20;
         this.textField.textColor = UIConfig.COMMON_TEXT_COLOR;
         addChild(this.textField);
      }
      
      public function set borderColor(param1:uint) : void
      {
         this.textField.borderColor = param1;
      }
      
      public function updateScrollText() : void
      {
         this.destroyToolTip();
         if(this.textField.textWidth > width)
         {
            if(this.enableScrollText)
            {
               this.textField.width = this.textField.textWidth + 6;
               this._canScroll = true;
            }
            else
            {
               this.textField.width = width - this.textField.x;
               this.cutText();
               this._canScroll = false;
            }
            this.setToolTip();
         }
         else
         {
            this._canScroll = false;
            this.textField.width = width - this.textField.x;
            this.stopScrollText();
         }
      }
      
      public function set color(param1:uint) : void
      {
         this._textFormat.color = param1;
         this.textFormat = this._textFormat;
      }
      
      private function drawMask() : void
      {
         var _loc1_:Graphics = this._mask.graphics;
         _loc1_.clear();
         _loc1_.beginFill(16777215,0);
         _loc1_.drawRect(0,0,_width,_height);
         _loc1_.endFill();
      }
      
      private function updateLayout() : void
      {
         var _loc1_:Number = NaN;
         this.textField.x = 0;
         this.textField.height = this.textField.textHeight + 4;
         if(this.adjustContent)
         {
            this._canScroll = false;
            this.destroyToolTip();
            this.stopScrollText();
            this.textField.width = this.textField.textWidth + 6;
            _loc1_ = this.textField.textHeight;
            if(!isNaN(this._maxTextWidth) && this.textField.width > this._maxTextWidth)
            {
               this.setSize(this._maxTextWidth,_loc1_ > _height ? _loc1_ : _height);
               this.setToolTip();
               callLater(this.cutText);
            }
            else
            {
               this.setSize(this.textField.textWidth + 4,_loc1_ > _height ? _loc1_ : _height);
            }
         }
         else
         {
            this.updateScrollText();
         }
      }
      
      public function set border(param1:Boolean) : void
      {
         this.textField.border = param1;
      }
      
      public function set text(param1:String) : void
      {
         if(param1 != null)
         {
            this._text = param1;
            this._isHtmlText = false;
            this.textField.text = this._text;
            this.updateLayout();
         }
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         if(this._canScroll)
         {
            this.scrollText();
         }
      }
      
      public function set fontSize(param1:Number) : void
      {
         this._textFormat.size = param1;
         this.textFormat = this._textFormat;
      }
      
      protected function createMoveTextField() : void
      {
         var _loc1_:Graphics = null;
         if(!this._moveTextFiled)
         {
            this._moveTextFiled = new Bitmap();
            addChild(this._moveTextFiled);
            this._moveMask = new Shape();
            addChild(this._moveMask);
            _loc1_ = this._moveMask.graphics;
            _loc1_.clear();
            _loc1_.beginFill(16777215,0);
            _loc1_.drawRect(0,0,_width,_height);
            _loc1_.endFill();
            this._moveTextFiled.mask = this._moveMask;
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
         this.textField.x = 0;
      }
      
      public function set htmlText(param1:String) : void
      {
         if(param1)
         {
            this._htmlText = param1;
            this._isHtmlText = true;
            this.textField.htmlText = this._htmlText;
            this.updateLayout();
         }
      }
      
      public function set type(param1:String) : void
      {
         this.textField.type = param1;
      }
      
      public function get htmlText() : String
      {
         return this._htmlText;
      }
   }
}

