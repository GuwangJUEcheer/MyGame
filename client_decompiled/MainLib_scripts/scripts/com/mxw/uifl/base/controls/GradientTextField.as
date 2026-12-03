package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.external.ExternalInterface;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class GradientTextField extends Sprite
   {
      
      private var _display:Shape;
      
      private var _text:String;
      
      public var textField:TextField;
      
      private var _colors:Array = [16643440,16751683];
      
      private var _textFormat:TextFormat;
      
      private var _ratios:Array = [0,255];
      
      private var _alphas:Array = [1,1];
      
      private var _ruffleFallback:Boolean;
      
      public var isCut:Boolean;
      
      private var _maxTextWidth:Number;
      
      public function GradientTextField(param1:Number = 0, param2:TextFormat = null)
      {
         super();
         this._maxTextWidth = param1;
         if(param2)
         {
            this._textFormat = param2;
         }
         this.createChildren();
         mouseChildren = false;
      }
      
      public function set ratios(param1:Array) : void
      {
         if(param1)
         {
            this._ratios = param1;
         }
      }
      
      public function set text(param1:String) : void
      {
         if(param1 != null)
         {
            this._text = param1;
            this.textField.text = param1;
            this.updateDisplayList();
            if(this.textField.textWidth + 4 > this._maxTextWidth)
            {
               this.isCut = true;
            }
            else
            {
               this.isCut = false;
            }
         }
      }
      
      private function detectRuffle() : Boolean
      {
         try
         {
            return ExternalInterface.available && ExternalInterface.call("narutoIsRuffle") === true;
         }
         catch(error:Error)
         {
         }
         return false;
      }
      
      private function getRuffleTextColor() : uint
      {
         if(this._colors.length > 1 && uint(this._colors[0]) == 16643440 && uint(this._colors[1]) == 16751683)
         {
            return 5908992;
         }
         return uint(this._colors[0]);
      }
      
      private function createChildren() : void
      {
         this._ruffleFallback = this.detectRuffle();
         this._display = new Shape();
         addChild(this._display);
         this.textField = new TextField();
         this.textField.wordWrap = false;
         this.textField.multiline = false;
         this.textField.selectable = false;
         if(this._maxTextWidth > 0)
         {
            this.textField.width = this._maxTextWidth;
         }
         else
         {
            this.textField.autoSize = TextFieldAutoSize.LEFT;
         }
         if(!this._textFormat)
         {
            this._textFormat = new TextFormat();
            this._textFormat.size = 12;
            this._textFormat.font = LangUtil.get("COMMON_FONT");
         }
         else if(!this._textFormat.font)
         {
            this._textFormat.font = LangUtil.get("COMMON_FONT");
         }
         this.textField.defaultTextFormat = this._textFormat;
         this.textField.setTextFormat(this._textFormat);
         addChild(this.textField);
         if(this._ruffleFallback)
         {
            this._display.visible = false;
            this.textField.cacheAsBitmap = false;
            this.textField.textColor = this.getRuffleTextColor();
            this.filters = [];
         }
         else
         {
            this._display.cacheAsBitmap = true;
            this.textField.cacheAsBitmap = true;
            this._display.mask = this.textField;
            this.filters = MButton3.getGlowFilter();
         }
      }
      
      public function set colors(param1:Array) : void
      {
         if(param1)
         {
            this._colors = param1;
            if(this._ruffleFallback && this._colors.length > 0)
            {
               this.textField.textColor = this.getRuffleTextColor();
            }
         }
      }
      
      public function set maxTextWidth(param1:Number) : void
      {
         this._maxTextWidth = param1;
         if(this._maxTextWidth > 0)
         {
            this.textField.width = this._maxTextWidth;
         }
      }
      
      public function set alphas(param1:Array) : void
      {
         if(param1)
         {
            this._alphas = param1;
         }
      }
      
      public function updateDisplayList() : void
      {
         var _loc1_:Number = Number(NaN);
         if(!this._text)
         {
            return;
         }
         var _loc2_:Number = this.textField.textHeight + 4;
         this.textField.height = _loc2_;
         if(this._maxTextWidth > 0)
         {
            _loc1_ = this._maxTextWidth;
         }
         else
         {
            _loc1_ = this.textField.textWidth + 6;
         }
         if(this._ruffleFallback)
         {
            return;
         }
         var _loc3_:Matrix = new Matrix();
         _loc3_.createGradientBox(_loc1_,_loc2_,Math.PI / 2);
         var _loc4_:Graphics = this._display.graphics;
         _loc4_.clear();
         _loc4_.beginGradientFill(GradientType.LINEAR,this._colors,this._alphas,this._ratios,_loc3_);
         _loc4_.drawRect(0,0,_loc1_,_loc2_);
         _loc4_.endFill();
      }
   }
}

