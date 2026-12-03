package com.mxw.game.world
{
   import com.mxw.common.gameCommon.config.Config;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.system.System;
   import flash.text.TextField;
   import flash.utils.getTimer;
   
   public class Engine extends MovieClip
   {
      
      protected static const STAGE_FRAME_RATE:int = 60;
      
      public var timeCount:int = 0;
      
      protected var lastLoopTime:int;
      
      protected var fpsTxt:TextField;
      
      protected var fixFrame:Boolean = false;
      
      protected var _frameTime:int = 8;
      
      protected var _fastFrameTime:int = 10;
      
      protected var _slowFrameTime:int = 100;
      
      public var drawBitmapHitAreaCount:int = 0;
      
      protected var _slowFrameRate:int = 10;
      
      protected var _frameRate:int = STAGE_FRAME_RATE;
      
      public var pause:Boolean = true;
      
      protected var pastFrame:int = 0;
      
      protected var pastTime:int;
      
      public function Engine()
      {
         super();
         this.lastLoopTime = getTimer();
         addEventListener(Event.ENTER_FRAME,this.loop);
      }
      
      protected function loop(param1:Event = null) : void
      {
         if(stage && stage.frameRate != STAGE_FRAME_RATE)
         {
            stage.frameRate = STAGE_FRAME_RATE;
         }
         var _loc2_:int = getTimer();
         if(this.fpsTxt)
         {
            addChild(this.fpsTxt);
            this.fpsTxt.x = (Config.STAGE_WIDTH - this.fpsTxt.width) / 2 - 150;
            if(int(_loc2_ / 1000) > int(this.lastLoopTime / 1000))
            {
               this.fpsTxt.text = "FPS:" + this.pastFrame.toString() + "\n" + "MEM:" + (System.totalMemory / 1000000).toFixed(3) + "(M)\ntimeCount:" + this.timeCount;
               this.pastFrame = 0;
            }
            else
            {
               ++this.pastFrame;
            }
         }
         this.pastTime += _loc2_ - this.lastLoopTime;
         this.lastLoopTime = _loc2_;
         if(this.pastTime < this._fastFrameTime)
         {
            return;
         }
         if(this.fixFrame)
         {
            while(this.pastTime > this._frameTime)
            {
               this.tick(this._frameTime);
               this.pastTime -= this._frameTime;
            }
         }
         else
         {
            if(this.pastTime > this._slowFrameTime)
            {
               this.tick(this._slowFrameTime);
            }
            else
            {
               this.tick(this.pastTime);
            }
            this.pastTime = 0;
         }
      }
      
      public function set frameRate(param1:int) : void
      {
         this._frameRate = param1;
         this._frameTime = 1000 / this._frameRate;
      }
      
      protected function tick(param1:int) : void
      {
      }
      
      public function get frameRate() : int
      {
         return this._frameRate;
      }
   }
}

