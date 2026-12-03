package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.CopyType;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.GuideTipPane;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   public class SingleModeCopyWindow extends MWindow
   {
      
      private var passTime:int;
      
      private var timer:Timer;
      
      private var time:int;
      
      private var hours:int;
      
      private var minutes:int;
      
      private var _lastTime:Number;
      
      private var tipPane:GuideTipPane;
      
      private var say:TextField;
      
      private var minCostTime:TextField;
      
      private var useTimer:TextField;
      
      public function SingleModeCopyWindow(param1:int = 0)
      {
         super();
         this.init(param1);
         isRespondESCKey = false;
      }
      
      public function remove() : void
      {
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function init(param1:int) : void
      {
         this.mouseEnabled = this.mouseChildren = false;
         this.timer = new Timer(1000);
         this.timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         this.useTimer = new TextField();
         this.setTextFieldXYWH(this.useTimer,0,0,308,20);
      }
      
      private function __removeMessageTipPane2(param1:GuideTipPaneEvent) : void
      {
         if(this.tipPane.parent)
         {
            API.ui.content.removeChild(this.tipPane);
            this.tipPane = null;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.destroy();
         if(this.tipPane)
         {
            if(this.tipPane.parent)
            {
               this.tipPane.parent.removeChild(this.tipPane);
               this.tipPane = null;
            }
         }
         this.remove();
         if(isDestroy)
         {
            while(numChildren > 0)
            {
               removeChildAt(0);
            }
            API.ui.content.destroyUIWindow(windowName);
         }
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
      
      private function formatTime(param1:int = 0) : String
      {
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc2_:int = Math.floor(param1 / (60 * 60));
         param1 -= _loc2_ * (60 * 60);
         var _loc3_:int = Math.floor(param1 / 60);
         param1 -= _loc3_ * 60;
         var _loc4_:int = param1;
         if(_loc3_ < 10)
         {
            _loc5_ = "0" + _loc3_;
         }
         else
         {
            _loc5_ = "" + _loc3_;
         }
         if(_loc4_ < 10)
         {
            _loc6_ = "0" + _loc4_;
         }
         else
         {
            _loc6_ = "" + _loc4_;
         }
         return CN.replaceString(CN.SINGLE_MODEX_MIN_COST_TIMER,_loc2_,_loc5_,_loc6_);
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc2_:int = this.passTime + Math.max(0,Math.floor((Number(getTimer()) - this._lastTime) / 1000));
         this.hours = this.getPassTiems(_loc2_,0);
         this.minutes = this.getPassTiems(_loc2_,1);
         this.time = this.getPassTiems(_loc2_,2);
         this.useTimer.htmlText = CN.replaceString(CN.SINGLE_MODEX_USE_TIMER,this.hours,this.minutes,this.time);
      }
      
      public function getTimer() : Array
      {
         return [this.hours,this.minutes,this.time];
      }
      
      public function stopTimer() : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this.timer = null;
         }
      }
      
      override public function initWindow() : void
      {
      }
      
      private function getPassTiems(param1:int, param2:int = 2) : int
      {
         var _loc3_:int = Math.floor(param1 / (60 * 60));
         param1 -= _loc3_ * (60 * 60);
         var _loc4_:int = Math.floor(param1 / 60);
         param1 -= _loc4_ * 60;
         var _loc5_:int = param1;
         switch(param2)
         {
            case 0:
               return _loc3_;
            case 1:
               return _loc4_;
            case 2:
               return _loc5_;
            default:
               return 0;
         }
      }
      
      public function destroy() : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this.timer = null;
         }
         this.useTimer.text = "";
         this.minCostTime.text = "";
         this.say.text = "";
      }
      
      public function setData(param1:int, param2:int, param3:int, param4:int, param5:int = 0) : void
      {
         this.passTime = param4;
         this._lastTime = getTimer();
         this.hours = this.getPassTiems(param4,0);
         this.minutes = this.getPassTiems(param4,1);
         this.time = this.getPassTiems(param4,2);
         this.useTimer.htmlText = CN.replaceString(CN.SINGLE_MODEX_USE_TIMER,this.hours,this.minutes,this.time);
         this.timer.start();
         this.tipPane = new GuideTipPane();
         this.tipPane.setLocationCenter(true,false);
         this.tipPane.y = Config.STAGE_HEIGHT - 120 - this.tipPane.height;
         this.tipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__removeMessageTipPane2,false,0,true);
         API.ui.content.addChild(this.tipPane);
         this.minCostTime = new TextField();
         this.minCostTime.htmlText = this.formatTime(param5);
         this.setTextFieldXYWH(this.minCostTime,0,20,308,20);
         this.say = new TextField();
         this.say.htmlText = "";
         this.setTextFieldXYWH(this.say,0,40,308,20);
         this.useTimer.filters = this.minCostTime.filters = this.say.filters = BaseUtil.getGlowFilter();
         switch(param3)
         {
            case CopyType.JING_SU:
               this.tipPane.setTextData(LangUtil.get("JINGSU_COPY_TIP"));
               this.say.htmlText = LangUtil.get("JINGSU_COPY_FINISH");
               this.say.height = 150;
               break;
            case CopyType.LIAN_ZHAN:
            case CopyType.CHUANG_GUAN:
            case CopyType.TIAO_TAI:
            case CopyType.MULTI_SELECT:
            case CopyType.MOB_ARENA:
            case CopyType.TD:
            case CopyType.TD_20:
            case CopyType.COUPLE:
               this.tipPane.setTextData(CN.COPY_TIP);
               this.say.htmlText = CN.SINGLE_MODEX_SAY;
         }
      }
   }
}

