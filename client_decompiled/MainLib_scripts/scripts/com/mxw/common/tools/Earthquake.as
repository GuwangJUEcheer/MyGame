package com.mxw.common.tools
{
   import com.mxw.common.gameCommon.config.SysCfg;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class Earthquake
   {
      
      private static var _displayObject:*;
      
      private static var _timer:Timer;
      
      private static var _intensityOffset:int;
      
      private static var _originalX:int;
      
      private static var _intensity:int;
      
      private static var _originalY:int;
      
      private static const FRAME_RATE:int = 20;
      
      public function Earthquake()
      {
         super();
      }
      
      private static function resetImage(param1:TimerEvent = null) : void
      {
         _displayObject.x = _originalX;
         _displayObject.y = _originalY;
         cleanup();
      }
      
      public static function go(param1:*, param2:Number = 10, param3:Number = 1) : void
      {
         if(SysCfg.getInstance().forbidEarthQuake)
         {
            return;
         }
         if(_timer)
         {
            _timer.stop();
            _timer.removeEventListener(TimerEvent.TIMER,quake);
            _timer.removeEventListener(TimerEvent.TIMER_COMPLETE,resetImage);
            resetImage();
         }
         _displayObject = param1;
         _originalX = param1.x;
         _originalY = param1.y;
         _intensity = param2;
         _intensityOffset = param2 / 2;
         var _loc4_:int = int(1000 / FRAME_RATE);
         var _loc5_:int = int(param3 * 1000 / _loc4_);
         _timer = new Timer(_loc4_,_loc5_);
         _timer.addEventListener(TimerEvent.TIMER,quake);
         _timer.addEventListener(TimerEvent.TIMER_COMPLETE,resetImage);
         _timer.start();
      }
      
      private static function cleanup() : void
      {
         if(_timer)
         {
            _timer.stop();
            _timer.removeEventListener(TimerEvent.TIMER,quake);
            _timer.removeEventListener(TimerEvent.TIMER_COMPLETE,resetImage);
         }
         _timer = null;
         _displayObject = null;
      }
      
      private static function quake(param1:TimerEvent) : void
      {
         var _loc2_:int = _originalX + Math.random() * _intensity - _intensityOffset;
         var _loc3_:int = _originalY + Math.random() * _intensity - _intensityOffset;
         _displayObject.x = _loc2_;
         _displayObject.y = _loc3_;
      }
   }
}

