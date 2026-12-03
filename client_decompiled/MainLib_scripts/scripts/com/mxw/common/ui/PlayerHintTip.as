package com.mxw.common.ui
{
   import com.mxw.common.ui.textParser.StructuredText;
   import flash.display.DisplayObjectContainer;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   
   public class PlayerHintTip extends Sprite
   {
      
      public static const HINT_WIDTH:Number = 350;
      
      public static const HINT_HEIGHT:Number = 30;
      
      private var _bg:Shape;
      
      private var _container:DisplayObjectContainer;
      
      private var _hintStr:String;
      
      private var _crtCloseTimeOut:int = -1;
      
      private var _textParser:StructuredText = null;
      
      public function PlayerHintTip()
      {
         super();
         this._crtCloseTimeOut = -1;
         this._bg = new Shape();
         addChild(this._bg);
         var _loc1_:Graphics = this._bg.graphics;
         _loc1_.clear();
         _loc1_.lineStyle(1,7700077);
         _loc1_.beginFill(14350071,0.6);
         _loc1_.drawRoundRect(0,0,HINT_WIDTH,HINT_HEIGHT,4);
         _loc1_.endFill();
      }
      
      public function set container(param1:DisplayObjectContainer) : void
      {
         this._container = param1;
      }
      
      public function get hintStr() : String
      {
         return this._hintStr;
      }
      
      public function show() : void
      {
         if(this._container)
         {
            this._container.addChild(this);
         }
      }
      
      public function hide() : void
      {
         if(Boolean(this._container) && this._container.contains(this))
         {
            this._container.removeChild(this);
         }
      }
      
      public function set hintStr(param1:String) : void
      {
         this._hintStr = param1;
         if(null != this._textParser)
         {
            if(contains(this._textParser))
            {
               removeChild(this._textParser);
            }
            this._textParser = null;
         }
         this._textParser = new StructuredText(param1,350);
         addChild(this._textParser);
         this.positionItems();
      }
      
      private function positionItems() : void
      {
         var _loc1_:Number = NaN;
         if(this._textParser)
         {
            _loc1_ = this._textParser.textWidth;
            this._textParser.x = HINT_WIDTH / 2 - _loc1_ / 2;
            this._textParser.y = 8;
         }
      }
   }
}

