package com.mxw.uifl.controls.yueliShenfu
{
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class YueliShenfuCell extends MCell
   {
      
      public var btn:MButton3;
      
      public var numberBg:Sprite;
      
      private var _count:int;
      
      public var tf:TextField;
      
      public function YueliShenfuCell()
      {
         super();
         this.init();
      }
      
      override public function setCellValue(param1:*) : void
      {
         this._count = param1;
         this.setText();
      }
      
      private function setText() : void
      {
         this.tf.htmlText = "<font color=\"#ffffff\">" + this._count + "</font>";
         this.resizeTextFieldBg();
      }
      
      private function init() : void
      {
         this.tf.mouseEnabled = this.numberBg.mouseEnabled = false;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.btn.addEventListener(MouseEvent.CLICK,this.onClickBtn);
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         SwitchController.showYueliShenfuWindow();
      }
      
      private function resizeTextFieldBg() : void
      {
         this.numberBg.width = this.tf.textWidth + 6;
         this.numberBg.height = this.tf.textHeight;
         this.numberBg.width = this.numberBg.width > 13 ? this.numberBg.width : 13;
         this.numberBg.height = this.numberBg.height > 13 ? this.numberBg.height : 13;
         this.tf.x = this.numberBg.x + (this.numberBg.width - this.tf.width) / 2;
         this.tf.y = this.numberBg.y + (this.numberBg.height - this.tf.height) / 2;
      }
   }
}

