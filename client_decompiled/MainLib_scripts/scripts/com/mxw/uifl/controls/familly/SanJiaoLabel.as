package com.mxw.uifl.controls.familly
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class SanJiaoLabel extends Sprite
   {
      
      public var sortField:String = "";
      
      private var _sanJiaoBtn:MButton3;
      
      private var _label:MGlowLabel;
      
      private var _clickFun:Function;
      
      public var selected:Boolean = false;
      
      public function SanJiaoLabel()
      {
         super();
         this._label = new MGlowLabel();
         this._label.color = UIConfig.UI_ZHONG_SE;
         this._label.adjustContent = false;
         this._label.align = "center";
         addChild(this._label);
         this._label.y = -1;
         this._sanJiaoBtn = new SanJiaoButton();
         addChild(this._sanJiaoBtn);
         this._sanJiaoBtn.y = 6;
         this._sanJiaoBtn.addEventListener(MouseEvent.CLICK,this.clickHandler,false,0,true);
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         if(this._clickFun != null)
         {
            this.selected = !this.selected;
            this._clickFun(this);
         }
      }
      
      public function setText(param1:String, param2:Function, param3:Number) : void
      {
         this._label.width = param3 - this._sanJiaoBtn.width - 2;
         this._label.text = param1;
         this._clickFun = param2;
         this._sanJiaoBtn.enabled = this._clickFun == null ? false : true;
         this._sanJiaoBtn.x = this._label.x + this._label.width + 1;
      }
   }
}

