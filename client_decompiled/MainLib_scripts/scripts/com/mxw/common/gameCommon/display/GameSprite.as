package com.mxw.common.gameCommon.display
{
   import flash.display.Sprite;
   
   public class GameSprite extends Sprite
   {
      
      private var _luminous:Boolean;
      
      private var _brightness:int;
      
      private var _pastTime:int;
      
      public function GameSprite()
      {
         super();
      }
      
      protected function tickLuminous(param1:int) : void
      {
         this._pastTime += param1;
         if(this._luminous)
         {
            this.brightness = Math.floor(this._pastTime % 250 / 250 * 60) - 30;
         }
         else
         {
            this.brightness = 0;
         }
      }
      
      public function set brightness(param1:int) : void
      {
         if(this._brightness != param1)
         {
            this._brightness = param1;
            Color.setBrightness(this,param1);
         }
      }
      
      public function get luminous() : Boolean
      {
         return this._luminous;
      }
      
      public function set luminous(param1:Boolean) : void
      {
         this._luminous = param1;
      }
      
      public function get brightness() : int
      {
         return this._brightness;
      }
      
      public function tick(param1:int) : void
      {
         this.tickLuminous(param1);
      }
   }
}

