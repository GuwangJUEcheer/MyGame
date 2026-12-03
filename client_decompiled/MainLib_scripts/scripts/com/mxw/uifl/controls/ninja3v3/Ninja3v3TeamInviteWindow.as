package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class Ninja3v3TeamInviteWindow extends UIWindow
   {
      
      private var _teamId:int;
      
      private var _applicantId:int;
      
      private var _mode:int;
      
      private var _remain:int;
      
      private var _teamName:String = "";
      
      private var _inviterName:String = "";
      
      private var _text:TextField;
      
      private var _timer:Timer;
      
      public function Ninja3v3TeamInviteWindow()
      {
         super(430,230,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "3v3小队邀请";
         _text = new TextField();
         _text.x = _contentBg.x + 25;
         _text.y = _contentBg.y + 30;
         _text.width = 360;
         _text.height = 75;
         _text.multiline = true;
         _text.wordWrap = true;
         _text.defaultTextFormat = new TextFormat("_sans",12,15258820,true,null,null,null,null,null,"center");
         addChild(_text);
         var accept:MButton3 = BaseUtil.getButton("接受邀请");
         accept.width = 105;
         accept.x = 108;
         accept.y = 202;
         accept.addEventListener(MouseEvent.CLICK,onAccept,false,0,true);
         addChild(accept);
         var refuse:MButton3 = BaseUtil.getButton("拒绝");
         refuse.width = 85;
         refuse.x = 237;
         refuse.y = 202;
         refuse.addEventListener(MouseEvent.CLICK,onRefuse,false,0,true);
         addChild(refuse);
         _timer = new Timer(1000);
         _timer.addEventListener(TimerEvent.TIMER,onTimer,false,0,true);
         _timer.start();
      }
      
      public function setData(param1:int, param2:String, param3:int, param4:String, param5:int) : void
      {
         _mode = 0;
         _teamId = param1;
         _teamName = param2;
         _inviterName = param4;
         _remain = param5;
         updateText();
         if(_timer && !_timer.running)
         {
            _timer.start();
         }
      }
      
      public function setApplicationData(param1:int, param2:int, param3:String, param4:int) : void
      {
         _mode = 1;
         _teamId = param1;
         _applicantId = param2;
         _inviterName = param3;
         _remain = param4;
         title = "3v3入队申请";
         updateText();
         if(_timer && !_timer.running)
         {
            _timer.start();
         }
      }
      
      private function onAccept(param1:MouseEvent) : void
      {
         var mode:int = _mode;
         var teamId:int = _teamId;
         var applicantId:int = _applicantId;
         closeSelf();
         if(mode == 1)
         {
            API.client.requestNinja3v3AcceptApplication(teamId,applicantId);
         }
         else
         {
            API.client.requestNinja3v3AcceptTeamInvite(teamId);
         }
      }
      
      private function onRefuse(param1:MouseEvent) : void
      {
         var mode:int = _mode;
         var teamId:int = _teamId;
         var applicantId:int = _applicantId;
         closeSelf();
         if(mode == 1)
         {
            API.client.requestNinja3v3RefuseApplication(teamId,applicantId);
         }
         else
         {
            API.client.requestNinja3v3RefuseTeamInvite(teamId);
         }
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         if(_remain > 0)
         {
            var _loc3_:int = int(_remain - 1);
            _remain = _loc3_;
         }
         updateText();
         if(_remain <= 0)
         {
            closeSelf();
         }
      }
      
      private function updateText() : void
      {
         if(_text)
         {
            if(_mode == 1)
            {
               _text.text = "玩家【" + _inviterName + "】申请加入你的3v3小队。\n剩余 " + _remain + " 秒";
            }
            else
            {
               title = "3v3小队邀请";
               _text.text = _inviterName + " 邀请你加入\n【" + _teamName + "】\n剩余 " + _remain + " 秒";
            }
         }
      }
      
      override protected function bringToTop() : void
      {
         if(parent && API.ui.content.contains(this))
         {
            API.ui.content.setChildIndex(this,API.ui.content.numChildren - 1);
            return;
         }
         super.bringToTop();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(_timer)
         {
            _timer.stop();
         }
         super.onCloseBtnClick(param1);
      }
      
      private function closeSelf() : void
      {
         onCloseBtnClick(null);
      }
   }
}

