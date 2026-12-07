package com.mxw.common.ui.passtimer
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class CommonPassTimer extends Sprite
   {
      
      private var _hour:int;
      
      private var _timer:Timer;
      
      private var _startStr:String;
      
      private var _second:int;
      
      private var _icon:DisplayObject;
      
      private var _lastTime:Number = -1;
      
      private var _isPassTime:Boolean;
      
      private var _passTime:int;
      
      private var _label:MGlowLabel;
      
      private var _minute:int;
      
      private var _overStr:String;
      
      public function CommonPassTimer(param1:String, param2:String, param3:Boolean, param4:DisplayObject = null)
      {
         super();
         this.mouseEnabled = false;
         this._startStr = param1;
         this._overStr = param2;
         this._isPassTime = param3;
         this._icon = param4;
         this.mouseChildren = this.mouseEnabled = false;
         this.initUI();
      }
      
      public function stop() : void
      {
         if(Boolean(this._timer) && this._timer.running == true)
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
         }
      }
      
      public function get passTime() : int
      {
         return this._passTime;
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc2_:Number = getTimer();
         var _loc3_:int = Math.floor((_loc2_ - this._lastTime) / 1000);
         this._lastTime = _loc2_;
         if(_loc3_ >= 1)
         {
            if(this._isPassTime)
            {
               this.daoJiShi(_loc3_);
            }
            else
            {
               this.zhengJiShi(_loc3_);
            }
         }
      }
      
      private function daoJiShi(param1:int) : void
      {
         if(this._passTime <= 0)
         {
            this.stop();
            this._label.text = this._overStr;
            return;
         }
         this._passTime -= param1;
         var _loc2_:int = this._passTime / 3600;
         var _loc3_:int = (this._passTime - _loc2_ * 3600) / 60;
         var _loc4_:int = this._passTime - _loc2_ * 3600 - _loc3_ * 60;
         this._label.text = CN.replaceString(this._startStr,this.formatNumber(_loc2_),this.formatNumber(_loc3_),this.formatNumber(_loc4_));
      }
      
      public function set passTime(param1:int) : void
      {
         if(this._isPassTime)
         {
            this._passTime = param1;
         }
         this._lastTime = getTimer();
      }
      
      private function drawLayout() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this._icon)
         {
            _loc1_ = this._icon.x;
            _loc2_ = this._icon.y + this._icon.height;
            this._label.setPosition(_loc1_,_loc2_);
         }
         this._label.width = this._label.textWidth + 5;
      }
      
      public function set color(param1:uint) : void
      {
         this._label.color = param1;
      }
      
      private function formatNumber(param1:int) : String
      {
         return param1 > 9 ? String(param1) : "0" + param1 + "";
      }
      
      private function initUI() : void
      {
         if(this._icon)
         {
            addChild(this._icon);
         }
         this._label = new MGlowLabel();
         this._label.adjustContent = false;
         this._label.color = UIConfig.UI_YELLOW;
         this._label.text = CN.replaceString(this._startStr,"00","00","00");
         this._label.width = 100;
         this._label.align = "center";
         addChild(this._label);
         if(!this._timer)
         {
            this._timer = new Timer(1000);
         }
         this.drawLayout();
      }
      
      private function zhengJiShi(param1:int) : void
      {
         this._passTime += param1;
         this._second += param1;
         if(this._second >= 60)
         {
            this._minute += 1;
            this._second = 0;
         }
         if(this._minute >= 60)
         {
            this._hour += 1;
            this._minute = 0;
         }
         this._label.text = CN.replaceString(this._startStr,this.formatNumber(this._hour),this.formatNumber(this._minute),this.formatNumber(this._second));
      }
      
      public function start() : void
      {
         if(Boolean(this._timer) && this._timer.running == false)
         {
            this._timer.addEventListener(TimerEvent.TIMER,this.onTimer);
            this.onTimer(null);
            if(this._lastTime == -1)
            {
               this._lastTime = getTimer();
            }
            this._timer.start();
         }
      }
      
      public function get label() : MGlowLabel
      {
         return this._label;
      }
   }
}

