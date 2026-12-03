package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   public class XiuxingViewBar extends MWindow
   {
      
      public static var LIMIT_LEVEL:int = 30;
      
      private var tooltip:MToolTipText;
      
      private var timer:Timer;
      
      private var maxCount:int = 10;
      
      private var _status:Object;
      
      private var _index:int;
      
      private var problemId:int;
      
      private var btn:MButton3;
      
      private var yuanbaoCount:int;
      
      private var data:Object;
      
      private var tf:TextField;
      
      private var leftTime:Number;
      
      public function XiuxingViewBar()
      {
         super();
         this.init();
         isDrag = false;
         isRespondESCKey = false;
      }
      
      private function onClickTf(param1:TextEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(!API.ui.content.tiwenWindow2)
         {
            API.ui.content.showTiwenWindow2(this.problemId);
         }
      }
      
      private function set btnVisible(param1:Boolean) : void
      {
         if(Config.FORBID_XIAOFEI)
         {
            this.btn.visible = false;
         }
         else
         {
            this.btn.visible = param1;
         }
      }
      
      public function get leaveTimer() : Number
      {
         return this.leftTime;
      }
      
      private function init() : void
      {
         this.tf = new TextField();
         this.tf.height = 20;
         this.tf.x = 0;
         this.tf.y = 0;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.selectable = false;
         addChild(this.tf);
         this.btn = new MArrowBtn2F();
         this.btn.y = 2;
         this.btn.addEventListener(MouseEvent.CLICK,this.onClickBtn);
         this.btnVisible = false;
         addChild(this.btn);
         this.tooltip = MToolTipText.createToolTip(stage,this.btn,CN.replaceString(CN.XIUXING_VIEW_BAR_TIP,this.yuanbaoCount));
      }
      
      private function calculateYuanbao() : void
      {
         var _loc1_:int = 0;
         this.yuanbaoCount = Math.ceil(this.leftTime / this.data.timesec * this.data.cash);
         if(this.yuanbaoCount != _loc1_)
         {
            this.tooltip.text = CN.replaceString(CN.XIUXING_VIEW_BAR_TIP,this.yuanbaoCount);
         }
         _loc1_ = this.yuanbaoCount;
      }
      
      private function onTick(param1:TimerEvent) : void
      {
         var _loc2_:String = Math.floor(this.leftTime / 60) + "";
         _loc2_ = _loc2_.length < 2 ? "0" + _loc2_ : _loc2_;
         var _loc3_:String = int(this.leftTime % 60) + "";
         _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
         this.tf.htmlText = CN.replaceString(CN.XIUXING_VIEW_BAR_COOLING_COUNTDOWN,_loc2_,_loc3_);
         this.calculateYuanbao();
         --this.leftTime;
         this.draw();
         if(this.leftTime <= 0)
         {
            this.onTimerComplete(null);
         }
      }
      
      public function setData(param1:Object) : void
      {
         this._status = param1;
         this._index = param1.index;
         this.maxCount = param1.count;
         if(param1.index >= param1.count)
         {
            this.tf.htmlText = CN.replaceString(CN.XIUXING_VIEW_BAR_COUNT_WHITE,this._index,this.maxCount);
            this.tf.removeEventListener(TextEvent.LINK,this.onClickTf);
            return;
         }
         this.data = StringTool.getXiuXingInfoObject(param1.index);
         this.leftTime = param1.remaining;
         this.problemId = param1.problem;
         this.calculateYuanbao();
         if(this.leftTime > 0)
         {
            if(this.timer == null)
            {
               this.timer = new Timer(1000,this.leftTime);
               this.timer.addEventListener(TimerEvent.TIMER,this.onTick);
               this.timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
               this.timer.start();
            }
         }
         else
         {
            this.removeTimer();
            this.onTimerComplete(null);
         }
      }
      
      private function removeTimer() : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTick);
            this.timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
            this.timer = null;
         }
      }
      
      private function draw() : void
      {
         this.btnVisible = true;
         this.tf.width = this.tf.textWidth + 6;
         this.btn.x = this.tf.width + 3;
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(UIConfig.isclearCd_clew)
         {
            API.client.requestXiuXing_clearCooldown();
            return;
         }
         this.calculateYuanbao();
         UIConfig.clearCd_yuanbaoCount = this.yuanbaoCount;
         PopUpMananger.centerWindow(API.ui.content.createWindow(UIConfig.CLEAR_UP_CD_WINDOW),true);
      }
      
      private function onTimerComplete(param1:TimerEvent) : void
      {
         this.removeTimer();
         this.btnVisible = false;
         this.tf.htmlText = CN.replaceString(CN.XIUXING_VIEW_BAR_COUNT_GREEN,this._index,this.maxCount);
         if(SwitchController.autoGetXiuxingshouyi())
         {
            return;
         }
         if(!this.tf.hasEventListener(TextEvent.LINK))
         {
            this.tf.addEventListener(TextEvent.LINK,this.onClickTf,false,0,true);
         }
      }
   }
}

