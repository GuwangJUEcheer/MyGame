package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.events.MouseEvent;
   
   public class SelectPlayerWindowInShuangxiuWindow extends SelectPlayerWindow
   {
      
      public function SelectPlayerWindowInShuangxiuWindow()
      {
         super();
         searchType = 4;
      }
      
      override protected function onMouseUpHandler(param1:MouseEvent) : void
      {
         if(mouseY >= startDragY)
         {
            return;
         }
         PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         this.stopDrag();
         UIConfig.isShuangxiupane = false;
         if(API.ui.content.shuangxiuWindow)
         {
            this.removeChild(API.ui.content.shuangxiuWindow);
            API.ui.content.shuangxiuWindow.x += this.x;
            API.ui.content.shuangxiuWindow.y += this.y;
            API.ui.content.setDOShow2(API.ui.content.shuangxiuWindow,true);
         }
      }
      
      override protected function onMouseDownHandler(param1:MouseEvent) : void
      {
         if(mouseY >= startDragY)
         {
            return;
         }
         if(param1.target is MButton3)
         {
            return;
         }
         super.onMouseDownHandler(param1);
         UIConfig.isShuangxiupane = true;
         if(API.ui.content.shuangxiuWindow)
         {
            API.ui.content.setDOShow2(API.ui.content.shuangxiuWindow,false);
            API.ui.content.shuangxiuWindow.x -= this.x;
            API.ui.content.shuangxiuWindow.y -= this.y;
            this.addChild(API.ui.content.shuangxiuWindow);
         }
      }
   }
}

