package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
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
   
   public class ScrollTextField extends MUIComponent
   {
      
      protected var _timer:Timer;
      
      public var speed:Number = 2;
      
      public var paddingRight:Number = 0;
      
      public var textField:TextField;
      
      protected var _mask:Shape;
      
      protected var _text:String;
      
      protected var _htmlText:String;
      
      protected var _textFormat:TextFormat;
      
      public var adjustContent:Boolean;
      
      protected var _moveTextFiled:Bitmap;
      
      protected var _maxTextWidth:Number;
      
      public var paddingLeft:Number = 0;
      
      protected var _moveMask:Shape;
      
      protected var _canScroll:Boolean = false;
      
      public function ScrollTextField()
      {
         super();
         height = 20;
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler);
      }
      
      protected function updateScrollText() : void
      {
         if(this.textField.width > width)
         {
            this._canScroll = true;
            if(!this._mask)
            {
               this._mask = new Shape();
               addChild(this._mask);
            }
            this.textField.mask = this._mask;
            this._mask.x = this.textField.x;
            this._mask.y = this.textField.y;
         }
         else
         {
            this._canScroll = false;
            this.stopScrollText();
         }
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         if(this._canScroll)
         {
            this.scrollText();
         }
      }
      
      public function get htmlText() : String
      {
         return this.textField.htmlText;
      }
      
      override protected function updateDisplayList() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Graphics = null;
         super.updateDisplayList();
         this.textField.x = this.paddingLeft;
         if(!this.adjustContent)
         {
            _loc1_ = this.textField.textWidth + 4;
            if(_loc1_ > _width - this.paddingLeft - this.paddingRight)
            {
               this.textField.width = _loc1_;
            }
            else
            {
               this.textField.width = _width - this.paddingLeft - this.paddingRight;
            }
            this.updateScrollText();
         }
         else
         {
            this.stopScrollText();
         }
         if(this._mask)
         {
            _loc2_ = this._mask.graphics;
            _loc2_.clear();
            _loc2_.beginFill(0,0);
            _loc2_.drawRect(0,0,_width - this.paddingLeft - this.paddingRight,_height - this._mask.y);
            _loc2_.endFill();
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this.textField = new TextField();
         this.textField.width = 0;
         this.textField.height = 20;
         this.textField.x = this.paddingLeft;
         this.textField.wordWrap = false;
         this.textField.multiline = false;
         this.textField.selectable = false;
         this.textField.type = TextFieldType.DYNAMIC;
         this._textFormat = new TextFormat();
         this._textFormat.size = 12;
         this._textFormat.align = "left";
         this._textFormat.color = 16777215;
         this._textFormat.font = LangUtil.get("COMMON_FONT");
         this.textField.defaultTextFormat = this._textFormat;
         addChild(this.textField);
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
      
      protected function createMoveTextField() : void
      {
         var _loc1_:Graphics = null;
         if(!this._moveTextFiled)
         {
            this._moveTextFiled = new Bitmap();
            addChild(this._moveTextFiled);
            this._moveMask = new Shape();
            this._moveMask.x = this.textField.x;
            this._moveMask.y = this.textField.y;
            addChild(this._moveMask);
            _loc1_ = this._moveMask.graphics;
            _loc1_.clear();
            _loc1_.beginFill(0,0);
            _loc1_.drawRect(0,0,_width - this.paddingLeft - this.paddingRight,this.textField.height);
            _loc1_.endFill();
            this._moveTextFiled.mask = this._moveMask;
         }
      }
      
      public function set text(param1:String) : void
      {
         if(param1)
         {
            this._text = param1;
            this.textField.text = this._text;
            this.onTextChanged();
         }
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
      
      protected function scrollText() : void
      {
         this.stopScrollText();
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
      
      public function get text() : String
      {
         return this.textField.text;
      }
      
      protected function onTextChanged() : void
      {
         this.textField.height = this.textField.textHeight + 4;
         var _loc1_:Number = this.textField.textWidth + 4;
         if(this.adjustContent)
         {
            width = this.paddingLeft + _loc1_ + this.paddingRight;
            this.textField.width = _loc1_;
         }
         else
         {
            callLater(this.updateDisplayList);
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
         this.textField.x = this.paddingLeft;
      }
      
      public function set htmlText(param1:String) : void
      {
         if(param1)
         {
            this._htmlText = param1;
            this.textField.htmlText = this._htmlText;
            this.onTextChanged();
         }
      }
   }
}

