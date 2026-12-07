package com.mxw.uifl.controls.pet
{
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import flash.display.Sprite;
   
   public class TextTip extends Sprite
   {
      
      private var _toolTip:MToolTipText;
      
      private var _textStr:String = "";
      
      private var _width:Number;
      
      private var _text:MGlowLabel;
      
      public function TextTip(param1:String, param2:String, param3:Number, param4:String = "#ff0000", param5:Boolean = false, param6:Boolean = false)
      {
         super();
         this._width = param3;
         this._text = new MGlowLabel();
         this._text.y = -2;
         this._text.adjustContent = false;
         this._text.showTip = false;
         this._text.width = param3;
         this._textStr = param1;
         if(param6)
         {
            param1 = "<b>" + param1 + "</b>";
         }
         if(param5)
         {
            param1 = "<u>" + param1 + "</u>";
         }
         if(param2)
         {
            this._toolTip = MToolTipText.createToolTip(stage,this,param2);
         }
         this._text.htmlText = "<font color=\'" + param4 + "\'>" + param1 + "</font>";
         this.addChild(this._text);
      }
      
      public function destroy() : void
      {
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      public function get text() : String
      {
         return this._textStr;
      }
   }
}

