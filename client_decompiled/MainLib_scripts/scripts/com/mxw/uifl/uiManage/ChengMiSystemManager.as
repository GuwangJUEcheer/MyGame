package com.mxw.uifl.uiManage
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.chat.MessagePosition;
   import com.mxw.uifl.controls.MessageTipPane2;
   import flash.events.TimerEvent;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   
   public class ChengMiSystemManager
   {
      
      public static const MAX_ONLINE_TIME:int = 5;
      
      private static const TIME_GAP:int = 60;
      
      private var _timer:Timer;
      
      private var _flags:Dictionary;
      
      public var currentOnlineTime:Number;
      
      public var isValidUser:Boolean;
      
      public function ChengMiSystemManager()
      {
         super();
         this.isValidUser = true;
         this._flags = new Dictionary(true);
      }
      
      public static function getInstance() : ChengMiSystemManager
      {
         return InstanceManager.createSingletonInstance(ChengMiSystemManager);
      }
      
      public function onFangChenmiOnlineSec(param1:int) : void
      {
         this.isValidUser = false;
         this.currentOnlineTime = param1;
         if(!this._timer)
         {
            this._timer = new Timer(TIME_GAP * 1000);
            this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler,false,0,true);
         }
         this._timer.stop();
         this._timer.reset();
         this._timer.start();
         this.updateTimeView();
      }
      
      public function onFangChenmiTimeout() : void
      {
         var _loc1_:String = CN.CHENGMI_SYSTEM_MANAGER_PROMTP_4;
         if(!this._flags["3"])
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_CHENG_MI,_loc1_);
            this._flags["3"] = true;
         }
         this.destroyChenMiView();
         if(this.currentOnlineTime / 60 < 3)
         {
            API.ui.content.smallMapWindow.updateChenMiView(CN.CHENGMI_SYSTEM_MANAGER_CURRENT_ONLINE_TIME);
         }
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         this.currentOnlineTime += TIME_GAP;
         this.updateTimeView();
      }
      
      public function destroyChenMiView() : void
      {
         if(this._timer)
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER,this.timerHandler);
            this._timer = null;
         }
      }
      
      private function showPromptView(param1:String) : void
      {
         API.ui.content.chatPane.addSysMsg(param1,MessagePosition.GENERAL);
         API.ui.addScrollAnnounce(param1);
         API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_CHENG_MI,param1);
      }
      
      private function updateTimeView() : void
      {
         var _loc1_:int = this.currentOnlineTime / 60;
         _loc1_ = _loc1_ < 1 ? 1 : _loc1_;
         var _loc2_:int = _loc1_ / 60;
         var _loc3_:String = CN.CHENGMI_SYSTEM_MANAGER_TIME;
         if(_loc1_ < 60)
         {
            _loc3_ += _loc1_ + CN.BIGUAN_WINDOW_MINUTE;
         }
         else
         {
            _loc3_ += _loc2_ + CN.BIGUAN_WINDOW_HOUR;
            _loc1_ -= _loc2_ * 60;
            if(_loc1_ > 0)
            {
               _loc3_ += _loc1_ + CN.BIGUAN_WINDOW_MINUTE;
            }
         }
         API.ui.content.smallMapWindow.updateChenMiView(_loc3_);
         var _loc4_:String = "";
         if(_loc2_ == 2)
         {
            if(_loc1_ >= 55)
            {
               _loc4_ = CN.CHENGMI_SYSTEM_MANAGER_PROMTP_1;
               if(!this._flags["2.55"])
               {
                  this._flags["2.55"] = true;
                  this.showPromptView(_loc4_);
               }
            }
            else
            {
               _loc4_ = CN.CHENGMI_SYSTEM_MANAGER_PROMTP_2;
               if(!this._flags["2"])
               {
                  this._flags["2"] = true;
                  this.showPromptView(_loc4_);
               }
            }
         }
         else if(_loc2_ == 1)
         {
            _loc4_ = CN.CHENGMI_SYSTEM_MANAGER_PROMTP_3;
            if(!this._flags["1"])
            {
               this._flags["1"] = true;
               this.showPromptView(_loc4_);
            }
         }
      }
   }
}

