package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class Ninja3v3TeamApplyWindow extends UIWindow
   {
      
      private var _teamId:int;
      
      private var _applicantId:int;
      
      private var _applicantName:String = "";
      
      private var _remain:int;
      
      private var _text:TextField;
      
      private var _timer:Timer;
      
      public function Ninja3v3TeamApplyWindow()
      {
         super(430,230,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "3v3入队申请";
         _text = new TextField();
         _text.x = _contentBg.x + 25;
         _text.y = _contentBg.y + 35;
         _text.width = 360;
         _text.height = 70;
         _text.multiline = true;
         _text.wordWrap = true;
         _text.mouseEnabled = false;
         _text.defaultTextFormat = new TextFormat("_sans",12,15258820,true,null,null,null,null,null,"center");
         addChild(_text);
         var accept:MButton3 = BaseUtil.getButton("同意入队");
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
      
      public function setData(param1:int, param2:int, param3:String, param4:int) : void
      {
         _teamId = param1;
         _applicantId = param2;
         _applicantName = param3;
         _remain = param4;
         updateText();
         if(_timer && !_timer.running)
         {
            _timer.start();
         }
      }
      
      private function updateText() : void
      {
         _text.text = "玩家【" + _applicantName + "】申请加入你的3v3小队。\n剩余 " + _remain + " 秒";
      }
      
      private function onAccept(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3AcceptApplication(_teamId,_applicantId);
         closeSelf();
      }
      
      private function onRefuse(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3RefuseApplication(_teamId,_applicantId);
         closeSelf();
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
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         closeSelf();
      }
      
      private function closeSelf() : void
      {
         if(_timer)
         {
            _timer.stop();
         }
         PopUpMananger.removeWindow(this);
      }
   }
}

