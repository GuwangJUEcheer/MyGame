package com.mxw.uifl.controls.equip
{
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.events.MouseEvent;
   
   public class TransformCardSwapWindow extends UIWindow
   {
      
      public function TransformCardSwapWindow()
      {
         super(280,200,true);
      }
      
      override protected function createChildren() : void
      {
         title = "变身卡属性互换";
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
      }
   }
}

