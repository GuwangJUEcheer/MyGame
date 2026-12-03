package com.mxw.game
{
   import flash.display.Sprite;
   import flash.utils.getTimer;
   
   public class SpeedChecker extends Sprite
   {
      
      public static var MAX_FORBID_NUM:int = 30;
      
      private var playerPastTime:int = 0;
      
      private var _num:int = 0;
      
      private var playerLastTime:int = 0;
      
      private var systemPastTime:int = 0;
      
      private var lastTickTime:int = -2147483648;
      
      private var systemLastTime:int = 0;
      
      private var TICK_TIME:int = 50;
      
      private var _speed:Number = 1;
      
      public function SpeedChecker()
      {
         super();
      }
      
      public function get erronNum() : int
      {
         return this._num;
      }
      
      public function get forbid() : Boolean
      {
         return this.erronNum >= MAX_FORBID_NUM;
      }
      
      public function tick(param1:int) : void
      {
         if(this.lastTickTime == int.MIN_VALUE)
         {
            this.lastTickTime = getTimer();
         }
         var _loc2_:int = getTimer();
         if(_loc2_ - this.lastTickTime >= this.TICK_TIME)
         {
            this.lastTickTime = _loc2_;
            var _loc3_:int = new Date().time;
            var _loc4_:int = getTimer();
            if(this.systemLastTime != 0)
            {
               this.systemPastTime = _loc3_ - this.systemLastTime;
               this.systemLastTime = _loc3_;
               this.playerPastTime = _loc4_ - this.playerLastTime;
               this.playerLastTime = _loc4_;
               this._speed = Number(this.playerPastTime) / Number(this.systemPastTime);
               if(this._speed >= 1.1 || this._speed <= 0.8)
               {
                  ++this._num;
               }
               else if(this._num < MAX_FORBID_NUM)
               {
                  this._num = 0;
               }
            }
            else
            {
               this.systemLastTime = _loc3_;
               this.playerLastTime = _loc4_;
            }
            return;
         }
      }
      
      public function get speed() : Number
      {
         return this._speed;
      }
   }
}

