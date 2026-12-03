package com.mxw.uifl.base.controls
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.CountDownTimeEvent;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class MCountDownTimeLabel extends Sprite
   {
      
      private var _timer:Timer;
      
      private var _time:int;
      
      private var _label:String;
      
      private var _type:int;
      
      private var timeTf:TextField;
      
      public function MCountDownTimeLabel()
      {
         super();
         this.init();
      }
      
      private function timerComplete(param1:TimerEvent) : void
      {
         this._timer.removeEventListener(TimerEvent.TIMER,this.tick);
         this._timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.timerComplete);
         this._timer.stop();
         this._timer = null;
         var _loc2_:CountDownTimeEvent = new CountDownTimeEvent(CountDownTimeEvent.ISCOMPLETE);
         dispatchEvent(_loc2_);
      }
      
      public function setTextFieldColor(param1:uint) : void
      {
         this.timeTf.textColor = param1;
      }
      
      public function createCountDownBar(param1:String, param2:int = 0, param3:int = 0) : void
      {
         this._label = param1;
         this._time = param2;
         this._type = param3;
         this.startCoundDown();
         if(param2 <= 0)
         {
            this.timerComplete(null);
         }
      }
      
      private function startCoundDown() : void
      {
         if(!this._timer && this._type != 0)
         {
            this._timer = new Timer(1000,this._time);
            this._timer.addEventListener(TimerEvent.TIMER,this.tick,false,0,true);
            this._timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.timerComplete,false,0,true);
            this._timer.start();
         }
         this.timeTf.text = this._label + " " + this.getTimer(this._time);
         this.doLayout();
      }
      
      private function getTimer(param1:int) : String
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Date = null;
         var _loc2_:String = "";
         if(param1 > 0)
         {
            if(this._type == 0)
            {
               _loc6_ = new Date(param1);
               _loc2_ = _loc6_.hours + ":" + _loc6_.minutes;
            }
            else if(this._type == 1)
            {
               _loc3_ = Math.floor(param1 / 3600) + "";
               _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
               _loc4_ = Math.floor(param1 % 3600 / 60) + "";
               _loc4_ = _loc4_.length < 2 ? "0" + _loc4_ : _loc4_;
               _loc5_ = int(param1 % 60) + "";
               _loc5_ = _loc5_.length < 2 ? "0" + _loc5_ : _loc5_;
               _loc2_ = _loc3_ + "：" + _loc4_ + "：" + _loc5_;
            }
            else if(this._type == 2)
            {
               _loc3_ = Math.floor(param1 / 3600) + "";
               _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
               _loc4_ = Math.floor(param1 / 60) + "";
               _loc4_ = _loc4_.length < 2 ? "0" + _loc4_ : _loc4_;
               _loc5_ = int(param1 % 60) + "";
               _loc5_ = _loc5_.length < 2 ? "0" + _loc5_ : _loc5_;
               _loc2_ = _loc3_ + LangUtil.get("COMMON_SHI") + _loc4_ + LangUtil.get("COMMON_FEN") + _loc5_ + LangUtil.get("COMMON_MIAO");
            }
         }
         return _loc2_;
      }
      
      private function init() : void
      {
         var _loc1_:TextFormat = null;
         if(!this.timeTf)
         {
            _loc1_ = new TextFormat();
            _loc1_.color = 65280;
            _loc1_.size = 12;
            this.timeTf = new TextField();
            this.timeTf.mouseEnabled = false;
            this.timeTf.filters = BaseUtil.getGlowFilter();
            this.timeTf.setTextFormat(_loc1_);
            this.timeTf.defaultTextFormat = _loc1_;
            this.timeTf.height = 20;
            addChild(this.timeTf);
         }
      }
      
      private function doLayout() : void
      {
         if(this.timeTf)
         {
            this.timeTf.width = this.timeTf.textWidth + 6;
            this.timeTf.height = this.timeTf.textHeight + 4;
         }
      }
      
      private function tick(param1:TimerEvent) : void
      {
         --this._time;
         this.timeTf.text = this._label + " " + this.getTimer(this._time);
         this.doLayout();
      }
   }
}

