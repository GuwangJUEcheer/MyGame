package com.mxw.uifl.base.controls
{
   import com.mxw.common.ui.UIConfig;
   import flash.display.DisplayObject;
   import flash.text.TextField;
   
   public class UIWindow extends MWindow
   {
      
      protected var _height:Number;
      
      protected var _width:Number;
      
      private var _drawContentBg:Boolean = false;
      
      protected var _contentBg:DisplayObject;
      
      public function UIWindow(param1:Number, param2:Number, param3:Boolean = false)
      {
         this._width = param1;
         this._height = param2;
         this._drawContentBg = param3;
         this.drawSkin(param3);
         super();
         this.createChildren();
      }
      
      protected function drawSkin(param1:Boolean) : void
      {
         background = new MWindow_background();
         addChild(background);
         titleTextField = new TextField();
         closeBtn = new MWindowCloseBtnF();
         if(param1)
         {
            this._contentBg = new MYellow_background();
            this._contentBg.y = 38;
            this._contentBg.x = UIConfig.CONTENT_GAP;
            addChild(this._contentBg);
         }
         addChild(titleTextField);
         addChild(closeBtn);
         this.drawWindowLayout();
      }
      
      protected function createChildren() : void
      {
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
         this._width = param1;
         this._height = param2;
         this.drawWindowLayout();
      }
      
      override protected function drawWindowLayout() : void
      {
         background.width = this._width;
         background.height = this._height;
         super.drawWindowLayout();
         if(Boolean(this._contentBg) && this._drawContentBg)
         {
            this._contentBg.width = this._width - UIConfig.CONTENT_GAP * 2;
            this._contentBg.height = this._height - 68;
         }
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      public function setContentBgPos(param1:int, param2:int) : void
      {
         this._contentBg.x = param1;
         this._contentBg.y = param2;
      }
   }
}

