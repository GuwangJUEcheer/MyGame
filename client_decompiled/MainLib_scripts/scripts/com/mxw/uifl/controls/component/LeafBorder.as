package com.mxw.uifl.controls.component
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class LeafBorder extends MUIComponent
   {
      
      private var _bg:DisplayObject;
      
      private var _padding:Number;
      
      private var _label:Sprite;
      
      private var _rightIcon:DisplayObject;
      
      private var _leftIcon:DisplayObject;
      
      public function LeafBorder(param1:Number)
      {
         this._padding = param1;
         super();
      }
      
      public function set labelText(param1:String) : void
      {
         if(!this._label)
         {
            this._label = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
            addChild(this._label);
         }
         MLabel(this._label).text = param1;
         invalidateDisplayList();
      }
      
      private function loadComplete(param1:Event) : void
      {
         removeEventListener(Event.COMPLETE,this.loadComplete);
         invalidateDisplayList();
      }
      
      public function set label(param1:String) : void
      {
         this._label = BaseUtil.getImageText(param1) as Sprite;
         addChild(this._label);
         if(this._label.numChildren == 0)
         {
            this._label.addEventListener(Event.COMPLETE,this.loadComplete);
         }
         else
         {
            invalidateDisplayList();
         }
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         this._bg.width = _width;
         this._bg.height = _height;
         this._leftIcon.x = this._padding;
         this._rightIcon.x = _width - this._rightIcon.width - this._padding;
         if(Boolean(this._label) && this._label.numChildren > 0)
         {
            this._label.x = (_width - this._label.width) / 2;
            this._label.y = -this._label.height + 1;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._bg = new MPane_background();
         addChild(this._bg);
         this._leftIcon = new LeftXiaoBiao();
         addChild(this._leftIcon);
         this._leftIcon.y = 8 - this._leftIcon.height;
         this._rightIcon = new RightXiaoBiao();
         addChild(this._rightIcon);
         this._rightIcon.y = this._leftIcon.y;
      }
   }
}

