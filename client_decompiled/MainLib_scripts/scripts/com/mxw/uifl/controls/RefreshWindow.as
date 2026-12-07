package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class RefreshWindow extends MWindow
   {
      
      private var timer:Timer;
      
      private var refreshTimer:int;
      
      private var tf:MLabel;
      
      public function RefreshWindow()
      {
         super();
         this.init();
      }
      
      private function onRefreshBtn(param1:MouseEvent) : void
      {
         Config.refreshPage();
      }
      
      private function onCancelBtn(param1:MouseEvent) : void
      {
         if(this.timer)
         {
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this.timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.timerComplete);
            this.timer = null;
         }
         this.onCloseBtnClick(null);
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc2_:String = Math.floor(this.refreshTimer / 60) + "";
         _loc2_ = _loc2_.length < 2 ? "0" + _loc2_ : _loc2_;
         var _loc3_:String = int(this.refreshTimer % 60) + "";
         _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
         this.tf.htmlText = CN.replaceString(CN.REFRESH_WINDOW_DISCONNECT,_loc2_,_loc3_);
         --this.refreshTimer;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         var _loc4_:MButton3 = null;
         var _loc5_:MButton3 = null;
         background = new MWindowSmall_background();
         background.width = 324;
         background.height = 110;
         addChild(background);
         isRespondESCKey = false;
         _loc1_ = new MYellow_background();
         _loc1_.x = 6;
         _loc1_.y = 30;
         _loc1_.width = background.width - 10;
         _loc1_.height = 50;
         addChild(_loc1_);
         this.refreshTimer = Config.Refresh_Time;
         var _loc2_:String = Math.floor(this.refreshTimer / 60) + "";
         _loc2_ = _loc2_.length < 2 ? "0" + _loc2_ : _loc2_;
         var _loc3_:String = int(this.refreshTimer % 60) + "";
         _loc3_ = _loc3_.length < 2 ? "0" + _loc3_ : _loc3_;
         this.tf = BaseUtil.getLabel("",16777215,true);
         this.tf.adjustContent = false;
         this.tf.x = 11;
         this.tf.y = 45;
         this.tf.width = _loc1_.width - 6;
         this.tf.height = 20;
         this.tf.htmlText = CN.replaceString(CN.REFRESH_WINDOW_DISCONNECT,_loc2_,_loc3_);
         addChild(this.tf);
         this.timer = new Timer(1000,Config.Refresh_Time);
         this.timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         this.timer.start();
         this.timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.timerComplete);
         _loc4_ = new MButtonF();
         _loc4_.isScale9Grid = false;
         _loc4_.x = 50;
         _loc4_.y = _loc1_.y + _loc1_.height + 4;
         _loc4_.width = UIConfig.btn_width_four;
         _loc4_.text = CN.REFRESH_WINDOW_CHONGLIAN;
         _loc4_.addEventListener(MouseEvent.CLICK,this.onRefreshBtn,false,0,true);
         addChild(_loc4_);
         _loc5_ = new MButtonF();
         _loc5_.isScale9Grid = false;
         _loc5_.width = UIConfig.btn_width_four;
         _loc5_.text = CN.REFRESH_WINDOW_CANCEL;
         _loc5_.x = background.width - _loc5_.width - 50;
         _loc5_.y = _loc4_.y;
         _loc5_.addEventListener(MouseEvent.CLICK,this.onCancelBtn,false,0,true);
         addChild(_loc5_);
      }
      
      private function timerComplete(param1:TimerEvent) : void
      {
         this.onRefreshBtn(null);
         this.onCancelBtn(null);
      }
   }
}

