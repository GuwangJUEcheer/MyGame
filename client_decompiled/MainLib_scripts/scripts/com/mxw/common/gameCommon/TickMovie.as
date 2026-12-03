package com.mxw.common.gameCommon
{
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.utils.getTimer;
   
   public class TickMovie extends MovieClip implements ITick
   {
      
      protected var _direction:Number = Direction.LEFT;
      
      public var _actionEnd:Boolean = false;
      
      protected var _autoTick:Boolean = false;
      
      protected var _motion:String;
      
      protected var _frameTime:int = 10;
      
      protected var _pastTime:int = 0;
      
      protected var lastLoopTime:int;
      
      protected var _once:Boolean = false;
      
      protected var _fps:int = 120;
      
      protected var _totalTime:int;
      
      public var pause:Boolean = false;
      
      protected var _content:MovieClip;
      
      public function TickMovie()
      {
         super();
      }
      
      public function get once() : Boolean
      {
         return this._once;
      }
      
      public function set once(param1:Boolean) : void
      {
         this._once = param1;
      }
      
      public function actionEnd() : Boolean
      {
         return this._actionEnd;
      }
      
      public function set fps(param1:int) : void
      {
         this._fps = param1;
         this._frameTime = 1000 / this._fps;
         if(this._content)
         {
            this.calculate();
         }
      }
      
      public function set autoTick(param1:Boolean) : void
      {
         this._autoTick = param1;
         if(this._autoTick)
         {
            this.lastLoopTime = getTimer();
            addEventListener(Event.ENTER_FRAME,this.loop);
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.loop);
         }
      }
      
      public function set frame(param1:int) : void
      {
         this._content.gotoAndStop(param1);
      }
      
      public function tick(param1:int) : void
      {
         this._pastTime += param1;
         this.tickAnimation(this._pastTime);
      }
      
      public function get motion() : String
      {
         return this._motion;
      }
      
      protected function calculate() : void
      {
         this._totalTime = this._content.totalFrames * this._frameTime;
      }
      
      public function tickAnimation(param1:int) : void
      {
         if(this.pause)
         {
            return;
         }
         var _loc2_:int = this._pastTime / this._frameTime % this._content.totalFrames + 1;
         if(this.once)
         {
            if(this._pastTime > this._content.totalFrames * this._frameTime)
            {
               this._actionEnd = true;
               this.pause = true;
            }
            else
            {
               this._content.gotoAndStop(_loc2_);
            }
         }
         else
         {
            this._content.gotoAndStop(_loc2_);
         }
      }
      
      private function loop(param1:Event) : void
      {
         var _loc2_:int = this.lastLoopTime;
         var _loc3_:int = getTimer();
         this.lastLoopTime = _loc3_;
         this.tick(_loc3_ - _loc2_);
      }
      
      public function get frame() : int
      {
         return this._content.currentFrame;
      }
      
      public function hasReachedAnimationEnd() : Boolean
      {
         return this._pastTime > this._totalTime;
      }
      
      public function get autoTick() : Boolean
      {
         return this._autoTick;
      }
      
      public function get totalTime() : int
      {
         return this._totalTime;
      }
      
      public function get content() : MovieClip
      {
         return this._content;
      }
      
      public function set motion(param1:String) : void
      {
         if(this._motion == param1)
         {
            return;
         }
         this._motion = param1;
         if(this._content != null)
         {
            removeChild(this._content);
            this._content = null;
         }
         this._content = InstanceManager.createInstance(param1);
         this._content.gotoAndStop(1);
         addChildAt(this._content,0);
         if(this._direction == Direction.LEFT)
         {
            this._content.scaleX = 1;
         }
         else
         {
            this._content.scaleX = -1;
         }
         this.calculate();
      }
      
      public function set direction(param1:Number) : void
      {
         if(this._direction == param1)
         {
            return;
         }
         this._direction = param1;
         if(this._direction == Direction.LEFT)
         {
            this._content.scaleX = 1;
         }
         else
         {
            this._content.scaleX = -1;
         }
      }
      
      public function get direction() : Number
      {
         return this._direction;
      }
   }
}

