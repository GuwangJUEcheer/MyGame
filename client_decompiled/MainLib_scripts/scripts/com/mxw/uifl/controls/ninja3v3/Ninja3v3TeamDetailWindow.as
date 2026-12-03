package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class Ninja3v3TeamDetailWindow extends UIWindow
   {
      
      private static const GOLD:uint = 16757575;
      
      private static const ORANGE:uint = 14252602;
      
      private static const TEXT:uint = 15258820;
      
      private static const MUTED:uint = 11111288;
      
      private var _body:Sprite;
      
      private var _teamId:int;
      
      private var _timer:Timer;
      
      private var _applyBtn:MButton3;
      
      public function Ninja3v3TeamDetailWindow()
      {
         super(680,450,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "羁绊对决 · 小队详情";
         _body = new Sprite();
         _body.x = _contentBg.x + 16;
         _body.y = _contentBg.y + 12;
         addChild(_body);
         _applyBtn = BaseUtil.getButton("申请入队");
         _applyBtn.width = 112;
         _applyBtn.x = 219;
         _applyBtn.y = 422;
         _applyBtn.addEventListener(MouseEvent.CLICK,onApply,false,0,true);
         addChild(_applyBtn);
         var close:MButton3 = BaseUtil.getButton("关闭");
         close.width = 96;
         close.x = 355;
         close.y = 422;
         close.addEventListener(MouseEvent.CLICK,onCloseBottom,false,0,true);
         addChild(close);
         _timer = new Timer(10000);
         _timer.addEventListener(TimerEvent.TIMER,onRefresh,false,0,true);
         _timer.start();
      }
      
      public function setData(param1:Object) : void
      {
         clear();
         _teamId = param1 ? int(param1.partyId) : 0;
         var own:Object = Ninja3v3ClientManager.getInstance().snapshot;
         var expectedSize:int = own && own.teamSize ? Math.max(1,Math.min(3,int(own.teamSize))) : 3;
         if(!param1 || _teamId == 0)
         {
            renderMissing();
            _applyBtn.text = "无法申请";
            _applyBtn.enabled = false;
            return;
         }
         var members:Array = param1.members ? param1.members as Array : [];
         var ownPartyId:int = own ? int(own.partyId) : 0;
         if(ownPartyId == _teamId)
         {
            _applyBtn.text = "我的小队";
            _applyBtn.enabled = false;
         }
         else if(ownPartyId > 0)
         {
            _applyBtn.text = "已有小队";
            _applyBtn.enabled = false;
         }
         else if(members.length >= expectedSize)
         {
            _applyBtn.text = "队伍已满";
            _applyBtn.enabled = false;
         }
         else
         {
            _applyBtn.text = "申请入队";
            _applyBtn.enabled = true;
         }
         renderHeader(param1,members,expectedSize);
         _body.addChild(label("◆ 小队阵容",14,GOLD,true,8,91,180,22,"left"));
         var line:Shape = new Shape();
         line.graphics.lineStyle(1,ORANGE,0.35);
         line.graphics.moveTo(112,104);
         line.graphics.lineTo(628,104);
         _body.addChild(line);
         var i:int = 0;
         while(i < expectedSize)
         {
            if(i < members.length)
            {
               addMember(members[i],i * 214,116);
            }
            else
            {
               addEmptyMember(i * 214,116,i + 1);
            }
            i++;
         }
      }
      
      private function renderHeader(param1:Object, param2:Array, param3:int) : void
      {
         var header:Sprite = card(0,0,636,80,2495246,0.95,GOLD,0.45,14);
         _body.addChild(header);
         var crest:Sprite = new Sprite();
         crest.x = 20;
         crest.y = 14;
         crest.graphics.lineStyle(2,GOLD,0.9);
         crest.graphics.beginFill(2823694,1);
         crest.graphics.drawCircle(26,26,26);
         crest.graphics.endFill();
         crest.addChild(label("忍",20,16777215,true,0,13,52,28,"center"));
         header.addChild(crest);
         header.addChild(label(String(param1.teamName),21,GOLD,true,88,10,395,28,"left"));
         var leaderName:String = "未知";
         var onlineCount:int = 0;
         var i:int = 0;
         while(i < param2.length)
         {
            if(param2[i].leader)
            {
               leaderName = String(param2[i].name);
            }
            if(param2[i].online)
            {
               onlineCount++;
            }
            i++;
         }
         header.addChild(label("队长【" + leaderName + "】　成员 " + param2.length + "/" + param3 + "　在线 " + onlineCount + "人",12,MUTED,false,90,44,400,22,"left"));
         var full:Boolean = param2.length >= param3;
         var pill:Sprite = card(508,22,108,34,1707273,0.96,6732650,0.7,16);
         pill.addChild(label(full ? "阵容完整" : "正在招募",12,6732650,true,0,7,108,20,"center"));
         header.addChild(pill);
      }
      
      private function addMember(param1:Object, param2:Number, param3:Number) : void
      {
         var leader:Boolean = Boolean(param1.leader);
         var row:Sprite = card(param2,param3,202,228,leader ? 2758673 : 2232845,0.94,leader ? GOLD : ORANGE,leader ? 0.7 : 0.28,12);
         row.name = "member_" + param1.charId;
         row.addEventListener(MouseEvent.MOUSE_OVER,onMemberOver,false,0,true);
         row.addEventListener(MouseEvent.MOUSE_OUT,onMemberOut,false,0,true);
         _body.addChild(row);
         var stripe:Shape = new Shape();
         stripe.graphics.beginFill(leader ? GOLD : ORANGE,leader ? 0.8 : 0.4);
         stripe.graphics.drawRoundRect(0,0,202,5,10,10);
         stripe.graphics.endFill();
         row.addChild(stripe);
         if(param1.face > 0)
         {
            var head:PortraitHead = new PortraitHead(false,72,72,PortraitHead.TYPE_CHAR);
            head.skin = param1.face;
            head.x = 65;
            head.y = 16;
            row.addChild(head);
         }
         else
         {
            var face:Sprite = new Sprite();
            face.x = 65;
            face.y = 16;
            face.graphics.lineStyle(1,MUTED,0.5);
            face.graphics.beginFill(1118481,0.7);
            face.graphics.drawCircle(36,36,35);
            face.graphics.endFill();
            face.addChild(label("忍",22,MUTED,true,0,22,72,30,"center"));
            row.addChild(face);
         }
         if(leader)
         {
            var badge:Sprite = card(137,12,54,22,6769449,0.95,GOLD,0.8,10);
            badge.addChild(label("队长",11,GOLD,true,0,3,54,18,"center"));
            row.addChild(badge);
         }
         row.addChild(label(String(param1.name),15,leader ? GOLD : TEXT,true,10,94,182,24,"center"));
         row.addChild(label("Lv." + param1.level,12,13085075,true,10,121,182,20,"center"));
         row.addChild(label(param1.family ? "家族 · " + param1.family : "暂无家族",12,MUTED,false,10,145,182,20,"center"));
         row.addChild(label(param1.online ? param1.channelId + "线 · 在线" : "当前离线",12,param1.online ? 6732650 : 10066329,true,10,170,182,20,"center"));
         var view:MButton3 = BaseUtil.getButton("查看角色");
         view.name = String(param1.charId);
         view.width = 86;
         view.x = 58;
         view.y = 198;
         view.enabled = param1.online;
         view.addEventListener(MouseEvent.CLICK,onView,false,0,true);
         row.addChild(view);
      }
      
      private function addEmptyMember(param1:Number, param2:Number, param3:int) : void
      {
         var row:Sprite = card(param1,param2,202,228,1182215,0.55,ORANGE,0.14,12);
         _body.addChild(row);
         var circle:Sprite = new Sprite();
         circle.x = 65;
         circle.y = 34;
         circle.graphics.lineStyle(1,MUTED,0.35);
         circle.graphics.beginFill(1118481,0.45);
         circle.graphics.drawCircle(36,36,35);
         circle.graphics.endFill();
         circle.addChild(label("＋",30,MUTED,false,0,17,72,40,"center"));
         row.addChild(circle);
         row.addChild(label("第" + param3 + "席",13,MUTED,true,10,119,182,22,"center"));
         row.addChild(label("等待队员加入",12,8284250,false,10,148,182,22,"center"));
      }
      
      private function renderMissing() : void
      {
         var panel:Sprite = card(0,0,636,344,1707273,0.9,ORANGE,0.25,14);
         _body.addChild(panel);
         panel.addChild(label("！",44,GOLD,true,0,82,636,56,"center"));
         panel.addChild(label("该小队已不存在",18,TEXT,true,0,150,636,30,"center"));
         panel.addChild(label("可能已经解散，或赛季数据发生变化。",12,MUTED,false,0,190,636,24,"center"));
      }
      
      private function onMemberOver(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [new GlowFilter(ORANGE,0.65,5,5,1.5)];
      }
      
      private function onMemberOut(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [];
      }
      
      private function onView(param1:MouseEvent) : void
      {
         var charId:int = int(param1.currentTarget.name);
         onCloseBtnClick(null);
         API.ui.clickCharacter(charId);
      }
      
      private function onApply(param1:MouseEvent) : void
      {
         if(_teamId > 0 && _applyBtn.enabled)
         {
            API.client.requestNinja3v3ApplyTeam(_teamId);
            onCloseBtnClick(null);
         }
      }
      
      private function onCloseBottom(param1:MouseEvent) : void
      {
         onCloseBtnClick(param1);
      }
      
      private function onRefresh(param1:TimerEvent) : void
      {
         if(_teamId > 0)
         {
            API.client.requestNinja3v3TeamDetail(_teamId);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(_timer)
         {
            _timer.stop();
         }
         super.onCloseBtnClick(param1);
      }
      
      private function card(param1:Number, param2:Number, param3:Number, param4:Number, param5:uint, param6:Number, param7:uint, param8:Number, param9:Number) : Sprite
      {
         var result:Sprite = new Sprite();
         result.x = param1;
         result.y = param2;
         result.graphics.lineStyle(1,param7,param8);
         result.graphics.beginFill(param5,param6);
         result.graphics.drawRoundRect(0,0,param3,param4,param9,param9);
         result.graphics.endFill();
         return result;
      }
      
      private function label(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:Number, param9:String) : TextField
      {
         var format:TextFormat = new TextFormat();
         format.font = "_sans";
         format.size = param2;
         format.color = param3;
         format.bold = param4;
         format.align = param9;
         var result:TextField = new TextField();
         result.x = param5;
         result.y = param6;
         result.width = param7;
         result.height = param8;
         result.mouseEnabled = false;
         result.selectable = false;
         result.defaultTextFormat = format;
         result.text = param1;
         return result;
      }
      
      private function clear() : void
      {
         while(_body.numChildren > 0)
         {
            _body.removeChildAt(0);
         }
      }
   }
}

