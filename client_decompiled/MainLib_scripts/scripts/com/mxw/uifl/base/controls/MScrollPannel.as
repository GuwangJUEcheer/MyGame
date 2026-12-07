package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import fl.containers.ScrollPane;
   import flash.events.KeyboardEvent;
   
   public class MScrollPannel extends ScrollPane
   {
      
      public function MScrollPannel()
      {
         super();
         MToolTipText.createToolTip(PopUpMananger.stage,verticalScrollBar,LangUtil.get("MSCROLL_PANNEL_TIP"));
      }
      
      override protected function keyDownHandler(param1:KeyboardEvent) : void
      {
      }
      
      override protected function drawLayout() : void
      {
         super.drawLayout();
         this._verticalScrollBar.move(-_verticalScrollBar.width,_verticalScrollBar.y);
      }
   }
}

