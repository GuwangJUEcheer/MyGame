package com.mxw.uifl.controls.equip
{
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.DisplayObject;
   import flash.text.TextFormat;
   
   public class EquipLineTextArea extends MUIComponent
   {
      
      private var _color:uint;
      
      public var line:DisplayObject;
      
      private var _textField:TextArea2;
      
      public function EquipLineTextArea(param1:uint = 16777215)
      {
         this._color = param1;
         super();
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._textField = new TextArea2();
         this._textField.paddingH = this._textField.paddingV = 0;
         this._textField.hasGlow = true;
         addChild(this._textField);
         this.setFormat();
         this.line = new LineHPicF();
         addChild(this.line);
      }
      
      public function setText(param1:String, param2:Boolean = true) : void
      {
         if(!param1)
         {
            return;
         }
         if(param2)
         {
            param1 = param1.replace(/<br\/>/g,"\n");
            this._textField.htmlText = param1;
         }
         else
         {
            this._textField.text = param1;
         }
         this.updateDisplayList();
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         this.line.width = _width;
         this.line.y = this._textField.y + this._textField.height + 2;
      }
      
      public function setFormat() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = this._color;
         _loc1_.size = 12;
         _loc1_.leading = 4;
         this._textField.textFormat = _loc1_;
      }
      
      override public function setSize(param1:Number, param2:Number, param3:Boolean = true) : void
      {
         super.setSize(param1,param2,param3);
         this._textField.setSize(_width,_height - 4);
      }
   }
}

