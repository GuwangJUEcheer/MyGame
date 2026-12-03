package swap
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class Swappable extends EventDispatcher implements ISwappable
   {
      
      protected var _target1:DisplayObject = null;
      
      protected var _container:DisplayObjectContainer = null;
      
      protected var _target2:DisplayObject = null;
      
      protected var _isSwapping:Boolean;
      
      protected var _hasDirecSet:Boolean = false;
      
      protected var _duration:Number;
      
      public function Swappable()
      {
         super();
         this.initSwap();
      }
      
      public function get target1() : DisplayObject
      {
         return this._target1;
      }
      
      protected function initSwap() : void
      {
         this._duration = 2000;
         this._isSwapping = false;
      }
      
      public function goon() : void
      {
         dispatchEvent(new Event("SwapGoon"));
      }
      
      public function get container() : DisplayObjectContainer
      {
         return this._container;
      }
      
      public function get duration() : Number
      {
         return this._duration;
      }
      
      public function get isSwapping() : Boolean
      {
         return this._isSwapping;
      }
      
      public function get target2() : DisplayObject
      {
         return this._target2;
      }
      
      public function set container(param1:DisplayObjectContainer) : void
      {
         this._container = param1;
      }
      
      public function end() : void
      {
         dispatchEvent(new Event("SwapOver"));
      }
      
      public function set duration(param1:Number) : void
      {
         this._duration = param1;
      }
      
      public function start() : void
      {
         if(this._target1 == null || this._target2 == null || this._container == null)
         {
            throw new Error("target1,target2,container有一个为空，无法start");
         }
         dispatchEvent(new Event("SwapStart"));
      }
      
      public function set target1(param1:DisplayObject) : void
      {
         this._target1 = param1;
      }
      
      public function set target2(param1:DisplayObject) : void
      {
         this._target2 = param1;
      }
      
      public function pause() : void
      {
         dispatchEvent(new Event("SwapPause"));
      }
   }
}

