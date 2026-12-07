package com.mxw.uifl.base.controls
{
   import com.mxw.uifl.base.core.BUI;
   import flash.text.TextFormat;
   
   public class FormItem2 extends MUIComponent
   {
      
      private var _contentField:BUI;
      
      private var _input:Boolean;
      
      public var titleLabel:MLabel;
      
      public var gap:Number = 4;
      
      public function FormItem2(param1:Boolean = true)
      {
         this._input = param1;
         super();
      }
      
      public function get contentField() : MTextInput2
      {
         return this._contentField as MTextInput2;
      }
      
      public function get contentLabel() : MLabel
      {
         return this._contentField as MLabel;
      }
      
      public function set contentText(param1:String) : void
      {
         if(param1)
         {
            if(this._input)
            {
               MTextInput2(this._contentField).htmlText = param1;
            }
            else
            {
               MGlowLabel(this._contentField).htmlText = param1;
            }
         }
      }
      
      public function set titleColor(param1:uint) : void
      {
         this.titleLabel.color = param1;
      }
      
      public function set title(param1:String) : void
      {
         if(param1)
         {
            this.titleLabel.htmlText = param1;
         }
      }
      
      public function set contentColor(param1:uint) : void
      {
         if(this._input)
         {
            MTextInput2(this._contentField).color = param1;
         }
         else
         {
            MGlowLabel(this._contentField).color = param1;
         }
      }
      
      public function setTitleAndContentSize(param1:Number, param2:Number) : void
      {
         setSize(param1 + param2 + this.gap,20);
         this.titleLabel.width = param1;
         this._contentField.width = param2;
         this._contentField.x = this.titleLabel.x + this.titleLabel.width + this.gap;
      }
      
      public function set contentTextFormat(param1:TextFormat) : void
      {
         if(this._input)
         {
            MTextInput2(this._contentField).textFormat = param1;
         }
         else
         {
            MGlowLabel(this._contentField).textFormat = param1;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this.titleLabel = new MGlowLabel();
         this.titleLabel.adjustContent = false;
         this.titleLabel.showTip = false;
         addChild(this.titleLabel);
         if(this._input)
         {
            this._contentField = new MTextInput2();
            addChild(this._contentField);
         }
         else
         {
            this._contentField = new MGlowLabel();
            MGlowLabel(this._contentField).adjustContent = false;
            MGlowLabel(this._contentField).showTip = false;
            addChild(this._contentField);
         }
      }
      
      public function set titleTextFormat(param1:TextFormat) : void
      {
         this.titleLabel.textFormat = param1;
      }
   }
}

