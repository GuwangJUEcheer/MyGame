package com.mxw.common
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class TimerManager
   {
      
      private static var _instance:TimerManager;
      
      private var _timer:Timer;
      
      private var _funQuene:Array = [];
      
      public function TimerManager()
      {
         super();
         if(_instance != null)
         {
            throw new Error("DMX TimerManager is a single model");
         }
      }
      
      public static function getInstance() : TimerManager
      {
         if(_instance == null)
         {
            _instance = new TimerManager();
         }
         return _instance;
      }
      
      public function add(param1:Function) : void
      {
         if(this._timer == null)
         {
            this._timer = new Timer(1000);
            this._timer.addEventListener(TimerEvent.TIMER,this.__onTick,false,0,true);
            this._timer.start();
         }
         var _loc2_:int = this._funQuene.indexOf(param1);
         param1();
         if(_loc2_ >= 0)
         {
            return;
         }
         this._funQuene.push(param1);
      }
      
      public function remove(param1:Function) : void
      {
         var _loc2_:int = this._funQuene.indexOf(param1);
         if(_loc2_ >= 0)
         {
            this._funQuene.splice(_loc2_,1);
         }
         if(this._funQuene.length == 0)
         {
            if(this._timer)
            {
               this._timer.stop();
               if(this._timer.hasEventListener(TimerEvent.TIMER))
               {
                  this._timer.removeEventListener(TimerEvent.TIMER,this.__onTick);
               }
               this._timer = null;
            }
         }
      }
      
      private function __onTick(param1:TimerEvent) : void
      {
         var _loc2_:uint = this._funQuene.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._funQuene[_loc3_])
            {
               this._funQuene[_loc3_]();
            }
            _loc3_++;
         }
      }
      
      private function __onTimerComplete(param1:TimerEvent) : void
      {
      }
   }
}

