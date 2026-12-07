package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.ITick;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class RotateComponent extends Sprite implements ITick
   {
      
      private var _y:Number;
      
      private var _speed:int = 5;
      
      private var _rotateSource:DisplayObject;
      
      private var _x:Number;
      
      private var _rotate:int;
      
      public function RotateComponent(param1:DisplayObject)
      {
         super();
         if(param1)
         {
            this._rotateSource = param1;
            addChild(this._rotateSource);
            if(this._rotateSource is ByteArrayImage)
            {
               if(ByteArrayImage(this._rotateSource).imgReady)
               {
                  this.start();
               }
               else
               {
                  this._rotateSource.addEventListener(Event.COMPLETE,this.compelteHandler);
               }
            }
            else
            {
               this.start();
            }
         }
      }
      
      public function get source() : DisplayObject
      {
         return this._rotateSource;
      }
      
      private function compelteHandler(param1:Event) : void
      {
         this._rotateSource.removeEventListener(Event.COMPLETE,this.compelteHandler);
         this.start();
      }
      
      override public function get width() : Number
      {
         return this._rotateSource ? this._rotateSource.width : 0;
      }
      
      override public function get height() : Number
      {
         return this._rotateSource ? this._rotateSource.height : 0;
      }
      
      public function start() : void
      {
         this.x = this._x;
         this.y = this._y;
         if(this._rotateSource)
         {
            this._rotateSource.x = -this.width / 2;
            this._rotateSource.y = -this.height / 2;
         }
         API.customHander.addTick(this);
      }
      
      public function set speed(param1:Number) : void
      {
         this._speed = param1;
      }
      
      public function stop() : void
      {
         API.customHander.removeTick(this);
      }
      
      override public function set x(param1:Number) : void
      {
         this._x = param1;
         super.x = param1 + this.width / 2;
      }
      
      public function tick(param1:int) : void
      {
         this._rotate = (this._rotate + this._speed) % 360;
         this.rotation = this._rotate;
      }
      
      override public function set y(param1:Number) : void
      {
         this._y = param1;
         super.y = param1 + this.height / 2;
      }
   }
}

