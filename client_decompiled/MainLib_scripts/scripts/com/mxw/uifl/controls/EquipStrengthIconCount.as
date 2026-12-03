package com.mxw.uifl.controls
{
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class EquipStrengthIconCount extends Sprite
   {
      
      public var tf:TextField;
      
      public var background:Sprite;
      
      public function EquipStrengthIconCount()
      {
         super();
      }
      
      public function setData(param1:int) : void
      {
         this.tf.text = param1.toString();
      }
   }
}

