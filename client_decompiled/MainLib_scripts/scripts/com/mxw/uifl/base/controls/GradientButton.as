package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   
   public class GradientButton extends MButton3
   {
      
      private var _gradientTextField:GradientTextField;
      
      public function GradientButton()
      {
         super();
      }
      
      override protected function init() : void
      {
         super.init();
         this._gradientTextField = new GradientTextField();
         addChild(this._gradientTextField);
      }
      
      public function layoutGradientTextField(param1:Number, param2:Number, param3:Number = 2) : void
      {
         this._gradientTextField.maxTextWidth = param1;
         this._gradientTextField.x = param2;
         this._gradientTextField.y = param3;
         this._gradientTextField.updateDisplayList();
      }
      
      override public function set text(param1:String) : void
      {
         _text = param1;
         this._gradientTextField.text = _text;
         if(this._gradientTextField.isCut)
         {
            MToolTipText.createToolTip(API.stage,this,_text);
         }
      }
   }
}

