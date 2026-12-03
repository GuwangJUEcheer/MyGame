package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class RankMenuCell2 extends Sprite
   {
      
      public var selectedBg:Sprite;
      
      private var _data:Object;
      
      public var label:MLabel;
      
      public var mouseOverBg:Sprite;
      
      public function RankMenuCell2()
      {
         super();
         this.initUI();
      }
      
      private function __onMouseOutHandler(param1:MouseEvent) : void
      {
         this.mouseOverBg.visible = false;
      }
      
      public function set titleLable(param1:String) : void
      {
         this.label.text = param1;
      }
      
      private function initUI() : void
      {
         this.selectedBg = new MSelected_background1();
         this.selectedBg.width = 90;
         this.selectedBg.height = 20;
         addChild(this.selectedBg);
         this.mouseOverBg = new MSelected_background1();
         this.mouseOverBg.width = 90;
         this.mouseOverBg.height = 20;
         addChild(this.mouseOverBg);
         this.label = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.label.adjustContent = false;
         this.label.align = TextFieldAutoSize.CENTER;
         this.label.x = 0;
         this.label.y = 0;
         this.label.width = 90;
         this.label.height = 18;
         addChild(this.label);
         this.selectedBg.visible = this.mouseOverBg.visible = false;
         this.addListener();
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
      }
      
      private function __onMouseOverHandler(param1:MouseEvent) : void
      {
         this.mouseOverBg.visible = true;
      }
      
      private function addListener() : void
      {
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOverHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOutHandler,false,0,true);
      }
      
      public function set selected(param1:Boolean) : void
      {
         this.selectedBg.visible = param1;
      }
      
      public function destroy() : void
      {
         removeEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOverHandler);
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOutHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function get selected() : Boolean
      {
         return this.selectedBg.visible;
      }
   }
}

