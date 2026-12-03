package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class TextArea2 extends Box
   {
      
      public var textField:TextField;
      
      private var _hasGlow:Boolean;
      
      private var _type:String = "dynamic";
      
      public var adjustContent:Boolean = false;
      
      private var _textColor:uint;
      
      public function TextArea2(param1:uint = 16777215)
      {
         this._textColor = param1;
         _paddingBottom = _paddingLeft = _paddingRight = _paddingTop = 4;
         super();
         this.hasGlow = true;
      }
      
      public function set algin(param1:String) : void
      {
         var _loc2_:TextFormat = null;
         if(param1)
         {
            _loc2_ = this.textField.defaultTextFormat;
            _loc2_.align = param1;
            this.textFormat = _loc2_;
            callLater(this.onTextSizeChanged);
         }
      }
      
      override public function setSize(param1:Number, param2:Number, param3:Boolean = true) : void
      {
         super.setSize(param1,param2,param3);
         this.textField.width = _width - _paddingLeft - _paddingRight;
         this.textField.height = _height - _paddingTop - _paddingBottom;
      }
      
      public function get textFormat() : TextFormat
      {
         return this.textField.defaultTextFormat;
      }
      
      public function set textFormat(param1:TextFormat) : void
      {
         this.textField.defaultTextFormat = param1;
         this.textField.setTextFormat(param1);
         callLater(this.onTextSizeChanged);
      }
      
      public function set paddingV(param1:Number) : void
      {
         _paddingBottom = _paddingTop = param1;
      }
      
      public function set leading(param1:Number) : void
      {
         var _loc2_:TextFormat = this.textField.defaultTextFormat;
         _loc2_.leading = param1;
         this.textFormat = _loc2_;
      }
      
      private function createTf() : void
      {
         this.textField = new TextField();
         addChild(this.textField);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = this._textColor;
         _loc1_.size = 12;
         _loc1_.leading = 4;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         this.textField.defaultTextFormat = _loc1_;
         this.textField.multiline = true;
         this.textField.mouseWheelEnabled = false;
         this.textField.wordWrap = true;
         this.textField.type = this._type;
         this.textField.selectable = this._type == TextFieldType.INPUT;
         this.hasGlow = this._hasGlow;
      }
      
      public function set hasGlow(param1:Boolean) : void
      {
         this._hasGlow = param1;
         if(param1)
         {
            this.textField.filters = BaseUtil.getGlowFilter();
         }
         else
         {
            this.textField.filters = null;
         }
      }
      
      public function set text(param1:String) : void
      {
         if(param1)
         {
            this.textField.text = param1;
            this.onTextSizeChanged();
         }
      }
      
      override protected function createContainer() : void
      {
         this.createTf();
         _contenHolder = this.textField;
      }
      
      private function onTextSizeChanged() : void
      {
         if(this._type != TextFieldType.INPUT)
         {
            this.textField.height = this.textField.textHeight + 4;
            if(this.adjustContent)
            {
               height = this.textField.height + _paddingBottom + _paddingTop;
            }
         }
         invalidateLayout();
      }
      
      public function get text() : String
      {
         return this.textField.text;
      }
      
      public function set paddingH(param1:Number) : void
      {
         _paddingRight = _paddingLeft = param1;
      }
      
      public function set htmlText(param1:String) : void
      {
         if(param1)
         {
            param1 = param1.replace(/<br\/>/g,"\n");
            this.textField.htmlText = param1;
            this.onTextSizeChanged();
         }
      }
      
      public function set type(param1:String) : void
      {
         this._type = param1;
         if(this.textField)
         {
            this.textField.type = param1;
            if(param1 == TextFieldType.INPUT)
            {
               this.textField.selectable = true;
               this.textField.height = _height - _paddingTop - _paddingBottom;
            }
            else
            {
               this.textField.selectable = false;
            }
         }
      }
      
      public function get htmlText() : String
      {
         return this.textField.htmlText;
      }
   }
}

