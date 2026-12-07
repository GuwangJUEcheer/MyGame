package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class Ninja3v3BracketPanel extends Sprite
   {
      
      private static const GOLD:uint = 16757575;
      
      private static const ORANGE:uint = 14252602;
      
      private static const TEXT:uint = 15258820;
      
      private static const MUTED:uint = 8947848;
      
      private static const GREEN:uint = 6732650;
      
      private static const PURPLE:uint = 12870655;
      
      private var _data:Object;
      
      private var _readyBtn:MButton3;
      
      public function Ninja3v3BracketPanel()
      {
         super();
         render();
      }
      
      public function setData(param1:Object) : void
      {
         _data = param1;
         render();
      }
      
      private function render() : void
      {
         clear();
         addChild(background(0,0,854,330,1315860,0.96,2236962,0.9));
         var refresh:MButton3 = BaseUtil.getButton("刷新对阵");
         refresh.width = 88;
         refresh.x = 650;
         refresh.y = 7;
         refresh.addEventListener(MouseEvent.CLICK,onRefresh,false,0,true);
         addChild(refresh);
         _readyBtn = BaseUtil.getButton(_data && Boolean(_data.myReady) ? "取消准备" : "晋级赛准备");
         _readyBtn.width = 102;
         _readyBtn.x = 744;
         _readyBtn.y = 7;
         _readyBtn.enabled = Boolean(_data) && Boolean(_data.canReady);
         _readyBtn.addEventListener(MouseEvent.CLICK,onReady,false,0,true);
         addChild(_readyBtn);
         if(!_data)
         {
            addChild(label("正在加载晋级赛数据……",14,MUTED,false,0,145,854,"center"));
            return;
         }
         var championSummary:Boolean = int(_data.state) == 3;
         var summary:TextField = label(summaryText(),championSummary ? 17 : 12,summaryColor(),!championSummary,216,championSummary ? 8 : 11,420,"center");
         if(championSummary)
         {
            var championName:String = String(_data.championTeamName);
            var championNameStart:int = summary.text.indexOf("【") + 1;
            if(championName.length > 0 && championNameStart > 0)
            {
               var championFormat:TextFormat = new TextFormat();
               championFormat.color = GREEN;
               championFormat.bold = false;
               summary.setTextFormat(championFormat,championNameStart,championNameStart + championName.length);
            }
         }
         addChild(summary);
         if(int(_data.state) < 2)
         {
            renderWaiting();
            return;
         }
         renderLines();
         addChild(label("八强",17,MUTED,false,10,30,190,"center"));
         addChild(label("半决赛",17,MUTED,false,245,64,190,"center"));
         addChild(label("总决赛",17,MUTED,false,480,132,190,"center"));
         renderMatch(findMatch(1,0),10,52,"八强①");
         renderMatch(findMatch(1,1),10,120,"八强②");
         renderMatch(findMatch(1,2),10,188,"八强③");
         renderMatch(findMatch(1,3),10,256,"八强④");
         renderMatch(findMatch(2,0),245,86,"半决赛①");
         renderMatch(findMatch(2,1),245,222,"半决赛②");
         renderMatch(findMatch(3,0),480,154,"总决赛");
         renderChampion();
      }
      
      private function renderWaiting() : void
      {
         var box:Sprite = background(107,75,640,190,1707273,0.9,ORANGE,0.35);
         addChild(box);
         var title:String = int(_data.state) == 0 ? "预选匹配赛进行中" : "预选赛已结束，等待生成八强对阵";
         box.addChild(label(title,20,GOLD,true,20,28,600,"center"));
         box.addChild(label("当前合格战队 " + _data.qualifiedCount + "/" + _data.requiredTeams,16,GREEN,true,20,75,600,"center"));
         box.addChild(label("抽签时间：" + _data.drawAt + "　排名前八随机配对，抽签后路线固定",12,MUTED,false,20,116,600,"center"));
         box.addChild(label("只有自动匹配赛累计预选积分；普通切磋不计入排名",12,MUTED,false,20,147,600,"center"));
      }
      
      private function renderLines() : void
      {
         var lines:Shape = new Shape();
         lines.graphics.lineStyle(2,ORANGE,0.55);
         connect(lines,200,81,245,115);
         connect(lines,200,217,245,251);
         connect(lines,200,149,245,115);
         connect(lines,200,285,245,251);
         connect(lines,435,115,480,183);
         connect(lines,435,251,480,183);
         connect(lines,670,183,700,183);
         addChild(lines);
      }
      
      private function connect(param1:Shape, param2:Number, param3:Number, param4:Number, param5:Number) : void
      {
         var middle:Number = (param2 + param4) / 2;
         param1.graphics.moveTo(param2,param3);
         param1.graphics.lineTo(middle,param3);
         param1.graphics.lineTo(middle,param5);
         param1.graphics.lineTo(param4,param5);
      }
      
      private function renderMatch(param1:Object, param2:Number, param3:Number, param4:String) : void
      {
         var own:Boolean = Boolean(param1) && (int(param1.teamAId) == int(_data.myTeamId) || int(param1.teamBId) == int(_data.myTeamId));
         var border:uint = own ? PURPLE : ORANGE;
         var box:Sprite = background(param2,param3,190,58,1968419,0.96,border,own ? 0.95 : 0.4);
         if(own)
         {
            box.filters = [new GlowFilter(PURPLE,0.65,5,5,2)];
         }
         addChild(box);
         if(!param1)
         {
            box.addChild(label("等待对阵",17,MUTED,false,0,17,190,"center"));
            return;
         }
         addTeamLine(box,param1,int(param1.teamAId),Boolean(param1.readyA),6);
         addTeamLine(box,param1,int(param1.teamBId),Boolean(param1.readyB),31);
      }
      
      private function addTeamLine(param1:Sprite, param2:Object, param3:int, param4:Boolean, param5:Number) : void
      {
         var winnerId:int = int(param2.winnerTeamId);
         var finished:Boolean = int(param2.status) == 2;
         var color:uint = finished ? (winnerId == param3 ? GREEN : MUTED) : (param3 == int(_data.myTeamId) ? PURPLE : TEXT);
         var name:String = teamName(param3);
         if(param4 && !finished)
         {
            name += " [备]";
         }
         var score:String = finished ? (String(param3 == int(param2.teamAId) ? param2.scoreA : param2.scoreB)) : "";
         param1.addChild(label(name,17,color,false,8,param5,140,"left"));
         param1.addChild(label(score,17,color,false,151,param5,32,"center"));
      }
      
      private function renderChampion() : void
      {
         var championId:int = int(_data.championTeamId);
         var box:Sprite = background(700,154,144,58,2495246,0.98,GOLD,0.85);
         box.filters = [new GlowFilter(GOLD,0.55,6,6,2)];
         addChild(box);
         box.addChild(label("忍界之巅",17,GOLD,false,0,3,144,"center"));
         box.addChild(label(championId > 0 ? teamName(championId) : "冠军待定",17,championId > 0 ? GREEN : MUTED,false,5,31,134,"center"));
      }
      
      private function findMatch(param1:int, param2:int) : Object
      {
         var matches:Array = _data && _data.matches ? _data.matches as Array : null;
         var i:int = 0;
         while(matches && i < matches.length)
         {
            if(int(matches[i].round) == param1 && int(matches[i].slot) == param2)
            {
               return matches[i];
            }
            i++;
         }
         return null;
      }
      
      private function teamName(param1:int) : String
      {
         if(param1 <= 0)
         {
            return "胜者待定";
         }
         var teams:Array = _data && _data.teams ? _data.teams as Array : null;
         var i:int = 0;
         while(teams && i < teams.length)
         {
            if(int(teams[i].teamId) == param1)
            {
               return String(teams[i].teamName);
            }
            i++;
         }
         return "未知战队";
      }
      
      private function summaryText() : String
      {
         if(int(_data.state) == 3)
         {
            return "本赛季总冠军：【" + _data.championTeamName + "】";
         }
         if(int(_data.state) == 2)
         {
            if(Boolean(_data.myQualified))
            {
               return Boolean(_data.myReady) ? "我的战队已准备，等待本轮开赛" : "我的战队已进入八强，请按比赛时间准备";
            }
            return "八强对阵已生成，可实时查看晋级结果" + nextRoundText();
         }
         return "前八战队将在锁榜后进行一次随机抽签";
      }
      
      private function nextRoundText() : String
      {
         var matches:Array = _data && _data.matches ? _data.matches as Array : null;
         var next:Object = null;
         var i:int = 0;
         while(matches && i < matches.length)
         {
            if(int(matches[i].status) == 0 && int(matches[i].teamAId) > 0 && int(matches[i].teamBId) > 0)
            {
               if(!next || int(matches[i].round) < int(next.round))
               {
                  next = matches[i];
               }
            }
            i++;
         }
         return next ? " · 下一轮 " + next.scheduledAt : "";
      }
      
      private function summaryColor() : uint
      {
         return int(_data.state) == 3 ? GOLD : (Boolean(_data.myQualified) ? PURPLE : TEXT);
      }
      
      private function onRefresh(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3Bracket();
      }
      
      private function onReady(param1:MouseEvent) : void
      {
         _readyBtn.enabled = false;
         API.client.requestNinja3v3TournamentReady();
      }
      
      private function background(param1:Number, param2:Number, param3:Number, param4:Number, param5:uint, param6:Number, param7:uint, param8:Number) : Sprite
      {
         var result:Sprite = new Sprite();
         result.x = param1;
         result.y = param2;
         result.graphics.lineStyle(1,param7,param8);
         result.graphics.beginFill(param5,param6);
         result.graphics.drawRoundRect(0,0,param3,param4,10,10);
         result.graphics.endFill();
         return result;
      }
      
      private function label(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:String) : TextField
      {
         var result:TextField = new TextField();
         result.x = param5;
         result.y = param6;
         result.width = param7;
         result.height = 22;
         result.mouseEnabled = false;
         result.selectable = false;
         result.defaultTextFormat = new TextFormat("_sans",param2,param3,param4,null,null,null,null,param8);
         result.text = param1;
         return result;
      }
      
      private function clear() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         _readyBtn = null;
      }
   }
}

