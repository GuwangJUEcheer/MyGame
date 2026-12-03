package com.mxw.roles.avatar
{
   import com.mxw.common.tools.LangUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class RoleNamePane extends Sprite
   {
      
      private var _titleColor:uint;
      
      private var _text:String = "";
      
      private var _fontSize:int;
      
      private var _tf:TextField;
      
      private var _icon:Sprite;
      
      private var _title:String = "";
      
      private var _bg:Shape;
      
      private var _color:uint;
      
      private var _textColor:uint;
      
      public function RoleNamePane(param1:uint = 16776960, param2:int = 12)
      {
         super();
         this._fontSize = param2;
         this._textColor = this._color = param1;
         this._bg = new Shape();
         addChild(this._bg);
         this._tf = new TextField();
         this._tf.multiline = this._tf.wordWrap = false;
         this._tf.width = 140;
         this._tf.autoSize = TextFieldAutoSize.CENTER;
         this._tf.mouseEnabled = false;
         this._tf.selectable = false;
         this._tf.filters = this.getFilter();
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.font = LangUtil.get("COMMON_FONT");
         _loc3_.size = this._fontSize;
         _loc3_.color = this._color;
         _loc3_.align = TextFormatAlign.CENTER;
         this._tf.defaultTextFormat = _loc3_;
         this._tf.setTextFormat(_loc3_);
         addChild(this._tf);
      }
      
      public function copyVisualFrom(param1:RoleNamePane) : void
      {
         if(param1 == null)
         {
            return;
         }
         this._titleColor = param1._titleColor;
         this._text = param1._text;
         this._title = param1._title;
         this._color = param1._color;
         this._textColor = param1._textColor;
         this.icon = this.snapshotIcon(param1._icon);
         this.updateText();
      }
      
      private function snapshotIcon(param1:Sprite) : Sprite
      {
         var _loc2_:Rectangle = null;
         var _loc3_:BitmapData = null;
         var _loc4_:Matrix = null;
         var _loc5_:Sprite = null;
         var _loc6_:Bitmap = null;
         if(param1 == null)
         {
            return null;
         }
         _loc2_ = param1.getBounds(param1);
         if(_loc2_.width <= 0 || _loc2_.height <= 0)
         {
            return null;
         }
         _loc3_ = new BitmapData(Math.max(1,Math.ceil(_loc2_.width)),Math.max(1,Math.ceil(_loc2_.height)),true,0);
         _loc4_ = new Matrix();
         _loc4_.translate(-_loc2_.x,-_loc2_.y);
         _loc3_.draw(param1,_loc4_);
         _loc5_ = new Sprite();
         _loc6_ = new Bitmap(_loc3_);
         _loc6_.x = _loc2_.x;
         _loc6_.y = _loc2_.y;
         _loc5_.addChild(_loc6_);
         return _loc5_;
      }
      
      public function getTextColor() : uint
      {
         return this._color;
      }
      
      public function get PanelWidth() : Number
      {
         return this._icon == null ? this._tf.textWidth + 10 : 20 + this._tf.textWidth + 10;
      }
      
      private function updateLayout() : void
      {
         var _loc1_:Graphics = this._bg.graphics;
         _loc1_.clear();
         _loc1_.beginFill(0,0);
         _loc1_.drawRect(0,0,this._tf.textWidth + 5,this.paneHeight);
         _loc1_.endFill();
         this._bg.y = -this.paneHeight;
         if(this._icon)
         {
            this._icon.x = -this.PanelWidth / 2;
            this._icon.y = this._bg.y + 2;
            this._bg.x = this._icon.x + 20;
         }
         else
         {
            this._bg.x = -this.PanelWidth / 2;
         }
         this._tf.x = this._bg.x + 1;
         this._tf.y = this._bg.y + 4;
      }
      
      public function setTitle(param1:String, param2:uint) : void
      {
         this._title = param1;
         this._titleColor = param2;
         this.updateText();
      }
      
      public function set text(param1:String) : void
      {
         if(param1 != null)
         {
            this._text = param1;
            this.updateText();
         }
      }
      
      public function get icon() : Sprite
      {
         return this._icon;
      }
      
      private function updateText() : void
      {
         var _loc1_:String = null;
         if(this._title)
         {
            _loc1_ = "<font color=\'#" + this._titleColor.toString(16) + "\'>[" + this._title + "]</font><font color=\'#" + this._textColor.toString(16) + "\'>" + this._text + "</font>";
         }
         else
         {
            _loc1_ = "</font><font color=\'#" + this._textColor.toString(16) + "\'>" + this._text + "</font>";
         }
         this._tf.htmlText = _loc1_;
         this._tf.width = this._tf.textWidth + 10;
         this._tf.height = this._tf.textHeight + 10;
         this.updateLayout();
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function get paneHeight() : Number
      {
         return this._tf.textHeight + 10;
      }
      
      public function setTextColor(param1:uint) : void
      {
         this._textColor = param1;
         this.updateText();
      }
      
      private function getFilter() : Array
      {
         var _loc1_:GlowFilter = new GlowFilter();
         _loc1_.blurX = 3;
         _loc1_.blurY = 3;
         _loc1_.alpha = 1;
         _loc1_.strength = 6;
         _loc1_.color = 0;
         return [_loc1_];
      }
      
      public function set icon(param1:Sprite) : void
      {
         if(Boolean(this._icon) && this._icon.parent == this)
         {
            removeChild(this._icon);
         }
         this._icon = null;
         if(param1)
         {
            this._icon = param1;
            addChild(this._icon);
         }
         this.updateLayout();
      }
   }
}

