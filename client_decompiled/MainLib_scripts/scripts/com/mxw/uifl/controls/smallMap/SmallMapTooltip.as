package com.mxw.uifl.controls.smallMap
{
   import com.mxw.common.gameCommon.language.CN;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class SmallMapTooltip extends Sprite
   {
      
      private var _bg:Shape;
      
      private var _text:String;
      
      private var _fontSize:int;
      
      private var _tf:TextField;
      
      private var _textcolor:uint;
      
      private const BG_RIM:int = 5;
      
      private var _bgColor:uint;
      
      public function SmallMapTooltip(param1:uint = 16776960, param2:int = 12, param3:uint = 0)
      {
         super();
         this._fontSize = param2;
         this._textcolor = param1;
         this._bgColor = param3;
         this._bg = new Shape();
         addChild(this._bg);
         this._tf = new TextField();
         this._tf.autoSize = TextFieldAutoSize.CENTER;
         this._tf.mouseEnabled = false;
         this._tf.selectable = false;
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.font = CN.COMMON_FONT;
         _loc4_.size = this._fontSize;
         _loc4_.color = this._textcolor;
         this._tf.defaultTextFormat = _loc4_;
         this._tf.filters = [new GlowFilter(0,1,2,2,4)];
         addChild(this._tf);
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function set text(param1:String) : void
      {
         var _loc2_:Graphics = null;
         if(param1 != null)
         {
            this._text = param1;
            this._tf.text = this._text;
            _loc2_ = this._bg.graphics;
            _loc2_.clear();
            _loc2_.beginFill(this._bgColor,0.7);
            _loc2_.drawRoundRect(0,0,this._tf.width + this.BG_RIM * 2,this._tf.height + this.BG_RIM * 2,10);
            _loc2_.endFill();
            this._tf.x = this.BG_RIM;
            this._tf.y = this.BG_RIM;
         }
      }
   }
}

