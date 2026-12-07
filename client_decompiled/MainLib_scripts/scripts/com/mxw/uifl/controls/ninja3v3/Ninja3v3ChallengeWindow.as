package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class Ninja3v3ChallengeWindow extends UIWindow
   {
      
      private static const GOLD:uint = 16757575;
      
      private static const TEXT:uint = 15258820;
      
      private static const ORANGE:uint = 16750848;
      
      private var _partyId:int;
      
      private var _leaderName:String = "";
      
      private var _teamName:String = "";
      
      private var _headline:TextField;
      
      private var _detail:TextField;
      
      private var _countdown:TextField;
      
      private var _timer:Timer;
      
      private var _remain:int = 30;
      
      public function Ninja3v3ChallengeWindow()
      {
         super(440,275,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "羁绊对决 · 切磋邀请";
         var card:Sprite = new Sprite();
         card.x = 18;
         card.y = 48;
         card.graphics.lineStyle(1,11376422,0.85);
         card.graphics.beginFill(1118481,0.72);
         card.graphics.drawRoundRect(0,0,404,172,12,12);
         card.graphics.endFill();
         card.graphics.lineStyle(1,11376422,0.35);
         card.graphics.moveTo(22,43);
         card.graphics.lineTo(382,43);
         addChild(card);
         _headline = createLabel(10,10,384,28,18,GOLD,true);
         _headline.filters = [new GlowFilter(0,0.9,3,3,3)];
         card.addChild(_headline);
         _detail = createLabel(20,52,364,78,13,TEXT,false);
         _detail.multiline = true;
         _detail.wordWrap = true;
         card.addChild(_detail);
         _countdown = createLabel(10,141,384,22,12,ORANGE,true);
         card.addChild(_countdown);
         var accept:MButton3 = BaseUtil.getButton("接受切磋");
         accept.width = 110;
         accept.x = 102;
         accept.y = 247;
         accept.addEventListener(MouseEvent.CLICK,onAccept,false,0,true);
         addChild(accept);
         var refuse:MButton3 = BaseUtil.getButton("暂不接受");
         refuse.width = 110;
         refuse.x = 232;
         refuse.y = 247;
         refuse.addEventListener(MouseEvent.CLICK,onRefuse,false,0,true);
         addChild(refuse);
         _timer = new Timer(1000);
         _timer.addEventListener(TimerEvent.TIMER,onTimer,false,0,true);
      }
      
      private function createLabel(param1:Number, param2:Number, param3:Number, param4:Number, param5:int, param6:uint, param7:Boolean) : TextField
      {
         var result:TextField = new TextField();
         result.x = param1;
         result.y = param2;
         result.width = param3;
         result.height = param4;
         result.mouseEnabled = false;
         result.selectable = false;
         result.defaultTextFormat = new TextFormat("_sans",param5,param6,param7,null,null,null,null,"center");
         return result;
      }
      
      public function setData(param1:int, param2:String, param3:String = "", param4:String = "", param5:int = 30) : void
      {
         _partyId = param1;
         _leaderName = param2;
         _teamName = param3;
         _remain = param5 > 0 ? param5 : 30;
         _headline.text = _teamName != "" ? "【" + _teamName + "】向你发起切磋" : "【" + _leaderName + "】的小队向你发起切磋";
         _detail.text = "【" + (_teamName != "" ? _teamName : "对方战队") + "】的队长【" + _leaderName + "】的挑战宣言：\n“" + (param4 != "" ? param4 : "愿以羁绊之名，与你一决胜负！") + "”\n普通切磋不累计赛季积分、胜场、场次和奖励。";
         updateCountdown();
         _timer.reset();
         _timer.start();
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         if(_remain > 0)
         {
            var _loc3_:int = int(_remain - 1);
            _remain = _loc3_;
         }
         updateCountdown();
         if(_remain <= 0)
         {
            closeSelf();
         }
      }
      
      private function updateCountdown() : void
      {
         _countdown.text = _remain > 0 ? "切磋邀请将在 " + _remain + " 秒后失效" : "切磋邀请已失效";
      }
      
      private function onAccept(param1:MouseEvent) : void
      {
         var partyId:int = _partyId;
         closeSelf();
         API.client.requestNinja3v3AcceptChallenge(partyId);
      }
      
      private function onRefuse(param1:MouseEvent) : void
      {
         var partyId:int = _partyId;
         closeSelf();
         API.client.requestNinja3v3RefuseChallenge(partyId);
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

