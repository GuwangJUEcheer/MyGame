package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   public class ShowShenQiPvpTime extends MWindow
   {
      
      public static var SHENQI_ZHANCHANG_TYPE:int = 0;
      
      public static var LINGDANG_ZHANCHAGN_TYPE:int = 1;
      
      public static var PVP_TYPE:int = 2;
      
      private var _isKuaFuView:Boolean;
      
      private var timer:Timer;
      
      private var _name:String;
      
      private var nameText:TextField;
      
      private var _type:int;
      
      private var timeText:TextField;
      
      private var leftTime:int;
      
      public function ShowShenQiPvpTime()
      {
         super();
         this.init();
         isRespondESCKey = false;
      }
      
      public function destroy() : void
      {
         if(this.timer)
         {
            this.timer.removeEventListener(TimerEvent.TIMER,this.__onTick);
            this.timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.__onTimerComplete);
            this.timer = null;
         }
         this.timeText.text = "";
         this.nameText.text = "";
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         this.destroy();
      }
      
      private function __onTick(param1:TimerEvent) : void
      {
         --this.leftTime;
         this.leftTime = this.leftTime <= 0 ? 0 : this.leftTime;
         var _loc2_:String = Math.floor(this.leftTime / 60) + "";
         _loc2_ = _loc2_.length < 2 ? "0" + _loc2_ : _loc2_;
         var _loc3_:String = int(this.leftTime % 60) + "";
         _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
         switch(this._type)
         {
            case SHENQI_ZHANCHANG_TYPE:
               this.timeText.text = CN.replaceString(CN.COUNTDOWN_ACTIVITY,_loc2_,_loc3_);
               break;
            case LINGDANG_ZHANCHAGN_TYPE:
               this.timeText.text = CN.replaceString(LangUtil.get("LINGDANG_ZHANCHANG_COUNTDOWN_TIME"),_loc2_,_loc3_);
               break;
            case PVP_TYPE:
               this.timeText.text = CN.replaceString(LangUtil.get("PVP_COUNTDOWN_TIME"),_loc2_,_loc3_);
         }
      }
      
      public function setData(param1:int, param2:String, param3:int, param4:int = 0) : void
      {
         this._type = param4;
         if(param3 > 0)
         {
            this.leftTime = param3;
            this.initTimer();
         }
         if(param1 == 0)
         {
            this.nameText.visible = false;
            this.timeText.y = 0;
         }
         else
         {
            this.nameText.y = 0;
            this.timeText.y = 20;
            this.nameText.visible = true;
            this.nameText.text = this._name + param2;
         }
         if(this._isKuaFuView)
         {
            this.nameText.height = this.nameText.textHeight + 6;
            this.timeText.y = this.nameText.height;
         }
         else
         {
            width = this.nameText.textWidth < 130 ? 130 : this.nameText.width;
         }
      }
      
      public function showKuaFuView() : void
      {
         this._name = LangUtil.get("KUAFU_CHIJIAN_MAN");
         this.nameText.width = 220;
         this._isKuaFuView = true;
      }
      
      private function initTimer() : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer = null;
         }
         this.timer = new Timer(1000,this.leftTime);
         this.timer.addEventListener(TimerEvent.TIMER,this.__onTick,false,0,true);
         this.timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.__onTimerComplete,false,0,true);
         this.timer.start();
      }
      
      private function init() : void
      {
         this.mouseEnabled = this.mouseChildren = false;
         this.nameText = new TextField();
         this.setTextFieldXYWH(this.nameText,0,0,308,20);
         this.nameText.multiline = this.nameText.wordWrap = true;
         this.timeText = new TextField();
         this.setTextFieldXYWH(this.timeText,0,20,308,20);
         this.nameText.filters = this.timeText.filters = BaseUtil.getGlowFilter();
         this._name = CN.CURRENT_SWORDSMAN;
      }
      
      public function setCountDownTime(param1:int, param2:int) : void
      {
         this.leftTime = param1;
         this._type = param2;
         this.initTimer();
         this.nameText.visible = false;
         this.timeText.y = 0;
      }
      
      private function setTextFieldXYWH(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:uint = 16748800) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         param1.textColor = param6;
         param1.mouseEnabled = false;
         addChild(param1);
      }
      
      private function __onTimerComplete(param1:TimerEvent) : void
      {
         this.onCloseBtnClick(null);
      }
   }
}

