package com.mxw.common.ui
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class CommonToolTip extends Sprite implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      private var _leading:int;
      
      private var _text:String;
      
      private var _tf:TextField;
      
      private var _fontSize:int;
      
      private var _textcolor:uint;
      
      private var _bgColor:uint;
      
      private var _bg:Shape;
      
      protected var _inLayerNow:Boolean = false;
      
      private var _defaultWidth:Number;
      
      protected var _aLayerDepth:int;
      
      public function CommonToolTip(param1:uint = 16776960, param2:int = 12, param3:uint = 0, param4:Number = 140, param5:int = 3)
      {
         super();
         this._fontSize = param2;
         this._textcolor = param1;
         this._bgColor = param3;
         this._defaultWidth = param4;
         this._leading = param5;
         this._bg = new Shape();
         addChild(this._bg);
         this._tf = new TextField();
         this._tf.multiline = this._tf.wordWrap = true;
         this._tf.width = this._defaultWidth;
         this._tf.autoSize = TextFieldAutoSize.CENTER;
         this._tf.mouseEnabled = false;
         this._tf.selectable = false;
         var _loc6_:TextFormat = new TextFormat();
         _loc6_.font = CN.COMMON_FONT;
         _loc6_.size = this._fontSize;
         _loc6_.color = this._textcolor;
         _loc6_.align = TextFormatAlign.CENTER;
         _loc6_.leading = this._leading;
         this._tf.defaultTextFormat = _loc6_;
         this._tf.setTextFormat(_loc6_);
         addChild(this._tf);
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      public function set text(param1:String) : void
      {
         var _loc2_:Graphics = null;
         if(param1 != null)
         {
            this._text = param1;
            this._tf.htmlText = this._text;
            _loc2_ = this._bg.graphics;
            _loc2_.clear();
            _loc2_.beginFill(this._bgColor,0.7);
            _loc2_.drawRect(0,0,this._tf.textWidth + 8,this._tf.textHeight + 10);
            _loc2_.endFill();
            this._bg.x = -(this._tf.textWidth + 10) / 2;
            this._bg.y = -this._tf.textHeight - 9;
            this._tf.x = -this._defaultWidth / 2;
            this._tf.y = -this._tf.textHeight - 5;
         }
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function get foothodY() : int
      {
         return 0;
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.TOP;
      }
      
      public function get paneHeight() : Number
      {
         return this._tf.textHeight + 10;
      }
      
      public function get panelWidth() : Number
      {
         return this._tf.textWidth + 10;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      public function get text() : String
      {
         return this._text;
      }
   }
}

