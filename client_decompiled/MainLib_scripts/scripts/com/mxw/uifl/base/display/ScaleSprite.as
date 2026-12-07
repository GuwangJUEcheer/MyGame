package com.mxw.uifl.base.display
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   
   public class ScaleSprite extends Sprite
   {
      
      protected var _originWidth:int;
      
      protected var display:DisplayObject;
      
      protected var _originHeight:int;
      
      protected var _initWidth:int;
      
      protected var scaleBmp:ScaleBitmap;
      
      protected var _initHeight:int;
      
      public function ScaleSprite()
      {
         super();
         var _loc1_:Rectangle = getRect(parent);
         this._initWidth = _loc1_.width;
         this._initHeight = _loc1_.height;
         scaleX = scaleY = 1;
         this.display = removeChildAt(0) as DisplayObject;
         this._originWidth = this.display.width;
         this._originHeight = this.display.height;
         var _loc2_:Rectangle = scale9Grid;
         this.display.scale9Grid = _loc2_;
         addChild(this.display);
         this.display.width = this._initWidth;
         this.display.height = this._initHeight;
      }
      
      override public function get width() : Number
      {
         return this.scaleBmp ? this.scaleBmp.width : this.display.width;
      }
      
      override public function get height() : Number
      {
         return this.scaleBmp ? this.scaleBmp.height : this.display.height;
      }
      
      override public function set height(param1:Number) : void
      {
         if(this.scaleBmp)
         {
            this.scaleBmp.height = param1;
         }
         else if(this.display)
         {
            this.display.height = param1;
         }
      }
      
      override public function set width(param1:Number) : void
      {
         if(this.scaleBmp)
         {
            this.scaleBmp.width = param1;
         }
         else if(this.display)
         {
            this.display.width = param1;
         }
      }
   }
}

