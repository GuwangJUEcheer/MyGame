package com.mxw.uifl.base.controls
{
   import flash.filters.GlowFilter;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class MTextInput2 extends ScrollTextField
   {
      
      private var _hasGlow:Boolean = false;
      
      public var glowColor:uint = 0;
      
      private var _enabelInput:Boolean;
      
      public function MTextInput2(param1:Boolean = true)
      {
         super();
         setSize(125,21);
         this._hasGlow = param1;
         this.aplyFilter();
      }
      
      public function set fontSize(param1:Number) : void
      {
         _textFormat.size = param1;
         this.textFormat = _textFormat;
      }
      
      override protected function updateScrollText() : void
      {
         if(!this._enabelInput)
         {
            super.updateScrollText();
         }
      }
      
      public function set color(param1:uint) : void
      {
         _textFormat.color = param1;
         this.textFormat = _textFormat;
      }
      
      public function set bold(param1:Boolean) : void
      {
         _textFormat.bold = param1;
         this.textFormat = _textFormat;
      }
      
      private function aplyFilter() : void
      {
         var _loc1_:GlowFilter = null;
         if(this._hasGlow)
         {
            _loc1_ = new GlowFilter();
            _loc1_.blurX = 3;
            _loc1_.blurY = 3;
            _loc1_.alpha = 1;
            _loc1_.strength = 6;
            _loc1_.color = this.glowColor;
            textField.filters = [_loc1_];
         }
      }
      
      public function set enableInput(param1:Boolean) : void
      {
         if(param1 != this._enabelInput)
         {
            this._enabelInput = param1;
            if(this._enabelInput)
            {
               textField.type = TextFieldType.INPUT;
               textField.selectable = true;
               _canScroll = false;
            }
            else
            {
               textField.type = TextFieldType.DYNAMIC;
               textField.selectable = false;
               callLater(this.updateScrollText);
            }
         }
      }
      
      public function set textFormat(param1:TextFormat) : void
      {
         if(param1)
         {
            _textFormat = param1;
            textField.setTextFormat(_textFormat);
            textField.defaultTextFormat = _textFormat;
         }
         callLater(onTextChanged);
      }
      
      public function set align(param1:String) : void
      {
         _textFormat.align = param1;
         this.textFormat = _textFormat;
      }
      
      public function set maxChars(param1:int) : void
      {
         textField.maxChars = param1;
      }
      
      public function set hasGlow(param1:Boolean) : void
      {
         this._hasGlow = param1;
         this.aplyFilter();
      }
      
      public function set restrict(param1:String) : void
      {
         textField.restrict = param1;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         paddingLeft = paddingRight = 3;
         background = new MTextInput_background();
         addChildAt(background,0);
         _textFormat.align = "center";
         textField.defaultTextFormat = _textFormat;
         textField.x = paddingLeft;
         textField.y = 3;
      }
      
      public function set displayAsPassword(param1:Boolean) : void
      {
         textField.displayAsPassword = param1;
      }
   }
}

