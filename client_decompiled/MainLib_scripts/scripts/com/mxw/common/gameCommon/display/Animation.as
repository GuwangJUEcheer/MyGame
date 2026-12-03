package com.mxw.common.gameCommon.display
{
   import com.mxw.common.gameCommon.enums.Direction;
   import flash.display.DisplayObject;
   
   public class Animation extends GameSprite implements IAnimation
   {
      
      protected var _direction:int = 1;
      
      protected var _crtDelays:Array;
      
      protected var _isPlaying:Boolean;
      
      protected var _flipable:Boolean = true;
      
      protected var _waitingRes:Boolean;
      
      protected var _actionEnd:Boolean = false;
      
      protected var _crtTotalFrame:int;
      
      protected var _action:int = -1;
      
      protected var _pastTime:int;
      
      protected var _crtAllActions:Array;
      
      protected var _invalid:Boolean;
      
      protected var _frame:int;
      
      protected var _toLoopThisAction:Boolean = true;
      
      public function Animation()
      {
         super();
         this._waitingRes = false;
         this._direction = Direction.LEFT;
      }
      
      public function stop() : void
      {
         this._isPlaying = false;
      }
      
      public function get delay() : int
      {
         return 100;
      }
      
      public function set direction(param1:int) : void
      {
         if(this._direction == param1)
         {
            return;
         }
         this._direction = param1;
         if(this._direction == Direction.LEFT)
         {
            scaleX = 1;
         }
         else if(this._flipable)
         {
            scaleX = -1;
         }
      }
      
      public function get direction() : int
      {
         return this._direction;
      }
      
      protected function weatherToRender() : void
      {
         if(this._invalid || this._waitingRes)
         {
            this.render();
            this._invalid = false;
         }
      }
      
      public function set flipable(param1:Boolean) : void
      {
         this._flipable = param1;
      }
      
      public function get totalFrames() : int
      {
         return 0;
      }
      
      public function gotoAndStop(param1:int) : void
      {
         this.frame = param1;
         this._isPlaying = false;
      }
      
      public function get allActions() : Array
      {
         return null;
      }
      
      public function resume() : void
      {
         this._isPlaying = true;
      }
      
      public function play() : void
      {
         this._pastTime = 0;
         this._isPlaying = true;
         this.frame = 0;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         if(this._isPlaying)
         {
            this._pastTime += param1;
            _loc2_ = this.delay;
            if(this._pastTime > _loc2_)
            {
               if(this.frame >= this.totalFrames - 1)
               {
                  this._actionEnd = true;
                  if(!this._toLoopThisAction)
                  {
                     this._isPlaying = false;
                  }
               }
               else
               {
                  this._actionEnd = false;
               }
               if(this._toLoopThisAction)
               {
                  if(this.totalFrames > 1)
                  {
                     if(this.frame >= this.totalFrames - 1)
                     {
                        this.gotoAndStop(0);
                     }
                     else
                     {
                        this.nextFrame();
                     }
                  }
               }
               else if(this.totalFrames > 1)
               {
                  if(!this._actionEnd)
                  {
                     this.nextFrame();
                  }
               }
               this._pastTime -= _loc2_;
            }
            else
            {
               this._actionEnd = false;
            }
            this._isPlaying = true;
         }
         this.weatherToRender();
      }
      
      public function get action() : int
      {
         return this._action;
      }
      
      public function addFrameScript(... rest) : void
      {
      }
      
      public function loopThisAction() : Boolean
      {
         return this._toLoopThisAction;
      }
      
      public function setLoopThisAction(param1:Boolean) : void
      {
         this._toLoopThisAction = param1;
      }
      
      public function setAction(param1:int, param2:Boolean = true, param3:Boolean = false) : void
      {
         if(this._action != param1 || param3)
         {
            this._action = param1;
            this._frame = 0;
            this._pastTime = 0;
            this._invalid = true;
            this._actionEnd = false;
         }
         this._toLoopThisAction = param2;
      }
      
      public function nextFrame() : void
      {
         if(this.frame < this.totalFrames - 1)
         {
            this.gotoAndStop(this.frame + 1);
         }
      }
      
      public function render() : void
      {
      }
      
      public function actionEnd() : Boolean
      {
         return this._actionEnd;
      }
      
      public function get flipable() : Boolean
      {
         return this._flipable;
      }
      
      public function gotoAndPlay(param1:int) : void
      {
         this.frame = param1;
         this._isPlaying = true;
      }
      
      public function get interactiveSprite() : DisplayObject
      {
         return null;
      }
      
      public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return false;
      }
      
      public function set frame(param1:int) : void
      {
         if(this._frame != param1)
         {
            this._invalid = true;
            this._frame = param1;
         }
      }
      
      public function reset() : void
      {
         this._action = -1;
         this._waitingRes = false;
         this._direction = Direction.LEFT;
      }
      
      public function get frame() : int
      {
         return this._frame;
      }
      
      public function prevFrame() : void
      {
         if(this.frame > 0)
         {
            this.gotoAndStop(this.frame - 1);
         }
      }
   }
}

