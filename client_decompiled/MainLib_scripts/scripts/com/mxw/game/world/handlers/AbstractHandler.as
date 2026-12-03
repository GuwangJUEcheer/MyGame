package com.mxw.game.world.handlers
{
   import flash.display.MovieClip;
   
   public class AbstractHandler
   {
      
      protected var _container:MovieClip;
      
      public function AbstractHandler()
      {
         super();
      }
      
      public function get container() : MovieClip
      {
         return this._container;
      }
      
      public function set container(param1:MovieClip) : void
      {
         this._container = param1;
      }
      
      public function tick(param1:int) : void
      {
      }
   }
}

