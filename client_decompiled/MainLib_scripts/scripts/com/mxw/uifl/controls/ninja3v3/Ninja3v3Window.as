package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObjectContainer;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class Ninja3v3Window extends UIWindow
   {
      
      private static const ORANGE:uint = 14252602;
      
      private static const GOLD:uint = 16757575;
      
      private static const TEXT:uint = 15258820;
      
      private static const MUTED:uint = 11111288;
      
      private static const TEAM_PAGE_SIZE:int = 4;
      
      private var _tabs:Array = [];
      
      private var _panels:Array = [];
      
      private var _data:Object;
      
      private var _status:TextField;
      
      private var _time:TextField;
      
      private var _seasonTime:TextField;
      
      private var _dailyTime:TextField;
      
      private var _registrationTime:TextField;
      
      private var _tournamentTime:TextField;
      
      private var _channelTime:TextField;
      
      private var _participantSummary:TextField;
      
      private var _personalSummary:TextField;
      
      private var _teamContent:Sprite;
      
      private var _teamPage:int;
      
      private var _rewardContent:Sprite;
      
      private var _bracketContent:Ninja3v3BracketPanel;
      
      private var _rankContent:Sprite;
      
      private var _rankHeaderFields:Array = [];
      
      private var _rankRows:Array = [];
      
      private var _rankSummary:TextField;
      
      private var _rankUpdated:TextField;
      
      private var _rankPlayerBtn:MButton3;
      
      private var _rankTeamBtn:MButton3;
      
      private var _rankPrevBtn:MButton3;
      
      private var _rankNextBtn:MButton3;
      
      private var _rankPageLabel:TextField;
      
      private var _rankData:Object;
      
      private var _bracketData:Object;
      
      private var _rankMode:int;
      
      private var _rankPage:int;
      
      private var _selectedTab:int;
      
      private var _matchBtn:MButton3;
      
      private var _matchingCancelBtn:MButton3;
      
      private var _matchingLabel:TextField;
      
      private var _timer:Timer;
      
      private var _refreshTick:int;
      
      private var _kickMemberId:int;
      
      public function Ninja3v3Window()
      {
         super(900,520,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "忍界大战 · 3v3  — 羁绊对决 —";
         createHeader();
         createTabs();
         createInfoPanel();
         createTeamPanel();
         createRewardPanel();
         createBracketPanel();
         createRankPanel();
         selectTab(0);
         var close:MButton3 = BaseUtil.getButton("关闭");
         close.width = 90;
         close.x = 405;
         close.y = 492;
         close.addEventListener(MouseEvent.CLICK,onBottomClose,false,0,true);
         addChild(close);
         _timer = new Timer(1000);
         _timer.addEventListener(TimerEvent.TIMER,onTimer,false,0,true);
         _timer.start();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(_timer)
         {
            _timer.stop();
         }
         hideMatchingOverlay();
         super.onCloseBtnClick(param1);
      }
      
      private function onBottomClose(param1:MouseEvent) : void
      {
         onCloseBtnClick(param1);
      }
      
      private function createHeader() : void
      {
         var header:Sprite = card(_contentBg.x + 8,_contentBg.y + 8,_contentBg.width - 16,48,2495246,0.92,ORANGE,0.45);
         addChild(header);
         header.addChild(label("忍界大战 · 羁绊对决",20,GOLD,true,20,5,390));
         header.addChild(label("NINJA BOND BATTLE",12,12029296,false,22,29,260));
         _status = label("等待服务器数据",12,TEXT,true,565,8,160,"right");
         _time = label("--:--:--",12,GOLD,true,735,8,115,"center");
         header.addChild(_status);
         header.addChild(_time);
      }
      
      private function createTabs() : void
      {
         var names:Array = ["活动说明","组队","活动奖励","晋级赛","实时排名"];
         var i:int = 0;
         while(i < names.length)
         {
            var btn:MButton3 = BaseUtil.getButton(names[i]);
            btn.name = String(i);
            btn.width = 135;
            btn.x = _contentBg.x + 50 + i * 160;
            btn.y = _contentBg.y + 62;
            btn.addEventListener(MouseEvent.CLICK,onTabClick,false,0,true);
            addChild(btn);
            _tabs.push(btn);
            i++;
         }
      }
      
      private function createInfoPanel() : void
      {
         var panel:Sprite = new Sprite();
         panel.x = _contentBg.x + 12;
         panel.y = _contentBg.y + 100;
         addChild(panel);
         _panels.push(panel);
         panel.addChild(card(0,0,548,330,1707273,0.88,ORANGE,0.3));
         panel.addChild(label("◆ 活动简介",18,GOLD,true,20,18,500));
         var intro:TextField = label("忍界大战·羁绊对决是3v3团队竞技活动。每位忍者将携手两位伙伴，与敌方小队展开激烈对决。活用忍术、体术与幻术，争夺“忍界之巅”的荣耀！",12,TEXT,false,20,52,505);
         intro.wordWrap = true;
         intro.multiline = true;
         intro.height = 72;
         panel.addChild(intro);
         panel.addChild(label("◆ 对战规则",18,GOLD,true,20,130,500));
         var rules:String = "⚔ 组队方式：3人成队，由队长发起匹配。\n" + "⚔ 战斗时长：每局5分钟，积分高者获胜。\n" + "⚔ 忍者选择：同队角色与战术自由搭配。\n" + "⚔ 积分规则：击败敌方忍者 +10 分。\n" + "⚔ 据点规则：每占领一处据点，每秒获得 +5 分。\n" + "⚔ 赛季统计：只有匹配赛累计积分、胜场、场次及奖励。\n" + "⚔ 战队挑战：属于普通切磋，不累计赛季数据和奖励。\n" + "⚔ 晋级规则：到时选出前八并随机抽签，锁榜后不再累计赛季数据。\n" + "⚔ 胜利条件：率先达到200分或结束时积分更高。";
         var ruleField:TextField = label(rules,12,13481895,false,20,162,510);
         ruleField.multiline = true;
         ruleField.wordWrap = true;
         ruleField.height = 145;
         panel.addChild(ruleField);
         panel.addChild(card(568,0,286,218,2823694,0.92,ORANGE,0.55));
         panel.addChild(label("活动时间",12,GOLD,false,588,12,240));
         _seasonTime = label("赛季：等待同步",12,GOLD,false,588,45,250);
         _dailyTime = label("比赛：等待同步",12,15263976,false,588,77,250);
         _registrationTime = label("报名：等待同步",12,15263976,false,588,109,250);
         _tournamentTime = label("晋级赛锁定：等待同步",12,15263976,false,588,141,250);
         _channelTime = label("参赛线路：等待同步",12,15263976,false,588,173,250);
         panel.addChild(_seasonTime);
         panel.addChild(_dailyTime);
         panel.addChild(_registrationTime);
         panel.addChild(_tournamentTime);
         panel.addChild(_channelTime);
         panel.addChild(card(568,228,286,102,1707273,0.88,ORANGE,0.25));
         panel.addChild(label("赛季数据",12,MUTED,false,588,237,240));
         _participantSummary = label("参与 0 人  ·  完成 0 场",12,6732650,false,588,263,240);
         _personalSummary = label("我的积分 0  ·  胜场 0",12,12954264,false,588,291,240);
         panel.addChild(_participantSummary);
         panel.addChild(_personalSummary);
      }
      
      private function createTeamPanel() : void
      {
         var panel:Sprite = new Sprite();
         panel.x = _contentBg.x + 12;
         panel.y = _contentBg.y + 100;
         addChild(panel);
         _panels.push(panel);
         _teamContent = panel;
         renderTeams();
      }
      
      private function createRewardPanel() : void
      {
         var panel:Sprite = new Sprite();
         panel.x = _contentBg.x + 12;
         panel.y = _contentBg.y + 100;
         addChild(panel);
         _panels.push(panel);
         _rewardContent = panel;
         renderRewards();
      }
      
      private function createBracketPanel() : void
      {
         var panel:Sprite = new Sprite();
         panel.x = _contentBg.x + 12;
         panel.y = _contentBg.y + 100;
         addChild(panel);
         _panels.push(panel);
         _bracketContent = new Ninja3v3BracketPanel();
         panel.addChild(_bracketContent);
         if(_bracketData)
         {
            _bracketContent.setData(_bracketData);
         }
      }
      
      private function createRankPanel() : void
      {
         var panel:Sprite = new Sprite();
         panel.x = _contentBg.x + 12;
         panel.y = _contentBg.y + 100;
         addChild(panel);
         _panels.push(panel);
         _rankContent = panel;
         panel.addChild(card(0,0,854,322,1315860,0.94,2236962,0.9));
         var titleBg:Shape = new Shape();
         titleBg.graphics.lineStyle(2,2236962);
         titleBg.graphics.beginFill(1644825,1);
         titleBg.graphics.drawRoundRect(0,0,210,32,8,8);
         titleBg.graphics.endFill();
         titleBg.x = 322;
         titleBg.y = 8;
         panel.addChild(titleBg);
         panel.addChild(rankLabel("赛季实时排名",15,16773836,true,322,13,210,24,"center"));
         _rankSummary = label("排名数据加载中...",12,6732650,false,18,13,292,"left");
         panel.addChild(_rankSummary);
         _rankUpdated = label("",11,6732650,false,608,14,132,"right");
         panel.addChild(_rankUpdated);
         var refresh:MButton3 = BaseUtil.getButton("刷新数据");
         refresh.width = 86;
         refresh.x = 752;
         refresh.y = 13;
         refresh.addEventListener(MouseEvent.CLICK,onRankRefresh,false,0,true);
         panel.addChild(refresh);
         _rankPlayerBtn = BaseUtil.getButton("个人排名");
         _rankPlayerBtn.name = "0";
         _rankPlayerBtn.width = 118;
         _rankPlayerBtn.x = 282;
         _rankPlayerBtn.y = 47;
         _rankPlayerBtn.addEventListener(MouseEvent.CLICK,onRankMode,false,0,true);
         panel.addChild(_rankPlayerBtn);
         _rankTeamBtn = BaseUtil.getButton("战队排名");
         _rankTeamBtn.name = "1";
         _rankTeamBtn.width = 118;
         _rankTeamBtn.x = 414;
         _rankTeamBtn.y = 47;
         _rankTeamBtn.addEventListener(MouseEvent.CLICK,onRankMode,false,0,true);
         panel.addChild(_rankTeamBtn);
         _rankPlayerBtn.selected = true;
         _rankPrevBtn = BaseUtil.getButton("上一页");
         _rankPrevBtn.width = 76;
         _rankPrevBtn.x = 291;
         _rankPrevBtn.y = 326;
         _rankPrevBtn.addEventListener(MouseEvent.CLICK,onRankPrevPage,false,0,true);
         panel.addChild(_rankPrevBtn);
         _rankNextBtn = BaseUtil.getButton("下一页");
         _rankNextBtn.width = 76;
         _rankNextBtn.x = 487;
         _rankNextBtn.y = 326;
         _rankNextBtn.addEventListener(MouseEvent.CLICK,onRankNextPage,false,0,true);
         panel.addChild(_rankNextBtn);
         _rankPageLabel = label("第 1/1 页",12,16773836,true,0,328,10,"left");
         _rankPageLabel.autoSize = TextFieldAutoSize.LEFT;
         _rankPageLabel.x = 427 - _rankPageLabel.width / 2;
         panel.addChild(_rankPageLabel);
         var headerBg:Shape = new Shape();
         headerBg.graphics.lineStyle(1,3355443);
         headerBg.graphics.beginFill(2171169,1);
         headerBg.graphics.drawRect(0,0,840,26);
         headerBg.graphics.endFill();
         headerBg.x = 7;
         headerBg.y = 76;
         panel.addChild(headerBg);
         var widths:Array = [60,210,80,130,100,100,160];
         var x:Number = 7;
         var i:int = 0;
         while(i < widths.length)
         {
            var header:TextField = rankLabel("",12,16577692,true,x,79,widths[i],20,"center");
            _rankHeaderFields.push(header);
            panel.addChild(header);
            x += widths[i];
            i++;
         }
         i = 0;
         while(i < 10)
         {
            var rowBg:Shape = new Shape();
            rowBg.graphics.beginFill(i % 2 == 0 ? 1513239 : 921102,0.42);
            rowBg.graphics.drawRect(0,0,840,20);
            rowBg.graphics.endFill();
            rowBg.x = 7;
            rowBg.y = 106 + i * 21;
            panel.addChild(rowBg);
            var fields:Array = [];
            x = 7;
            var j:int = 0;
            while(j < widths.length)
            {
               var field:TextField = rankLabel("",12,16577692,false,x,108 + i * 21,widths[j],18,"center");
               fields.push(field);
               panel.addChild(field);
               x += widths[j];
               j++;
            }
            _rankRows.push(fields);
            i++;
         }
         renderRankings();
      }
      
      public function setData(param1:Object) : void
      {
         _data = param1;
         if(_timer && !_timer.running)
         {
            _timer.start();
         }
         var qualifierLocked:Boolean = Boolean(param1.qualifierLocked);
         var statusColor:uint = qualifierLocked ? GOLD : (param1.open || param1.registrationOpen ? 6732650 : 11111288);
         _status.defaultTextFormat = new TextFormat("_sans",qualifierLocked ? 14 : 12,statusColor,!qualifierLocked,null,null,null,null,"right");
         _status.text = qualifierLocked ? "● 预选赛已锁榜" : (param1.open ? "● 比赛进行中" : (param1.registrationOpen ? "● 报名组队中" : "● 活动未开放"));
         _time.text = formatTime(param1.open ? param1.activityRemain : param1.registrationRemain);
         updateInfoPanel();
         renderTeams();
         renderRewards();
      }
      
      public function setQueueState(param1:int, param2:int) : void
      {
         if(_data)
         {
            _data.queueState = param1;
         }
         if(_matchBtn)
         {
            _matchBtn.text = param1 == 1 ? "取消匹配" : "开始匹配";
            _matchBtn.width = 105;
         }
         if(param1 == 1)
         {
            showMatchingOverlay();
         }
         else
         {
            hideMatchingOverlay();
         }
      }
      
      private function updateInfoPanel() : void
      {
         if(!_data)
         {
            return;
         }
         var panel:Sprite = _panels[0];
         var teamSize:int = Math.max(1,Math.min(3,int(_data.teamSize)));
         (panel.getChildAt(2) as TextField).text = "忍界大战·羁绊对决是" + teamSize + "v" + teamSize + "团队竞技活动。与伙伴组成队伍，与敌方小队展开激烈对决。活用忍术、体术与幻术，争夺“忍界之巅”的荣耀！";
         (panel.getChildAt(4) as TextField).text = "⚔ 组队方式：" + teamSize + "人成队，由队长发起匹配。\n" + "⚔ 战斗时长：每局5分钟，积分高者获胜。\n" + "⚔ 忍者选择：同队角色与战术自由搭配。\n" + "⚔ 积分规则：击败敌方忍者 +10 分。\n" + "⚔ 据点规则：每占领一处据点，每秒获得 +5 分。\n" + "⚔ 赛季统计：只有匹配赛累计积分、胜场、场次及奖励。\n" + "⚔ 战队挑战：属于普通切磋，不累计赛季数据和奖励。\n" + "⚔ 晋级规则：到时选出前八并随机抽签，锁榜后不再累计赛季数据。\n" + "⚔ 胜利条件：率先达到200分或结束时积分更高。";
         _seasonTime.text = "赛季：" + _data.seasonBegin + " — " + _data.seasonEnd;
         _dailyTime.text = "比赛：" + _data.dailyTime;
         _registrationTime.text = "报名：" + _data.registrationTime;
         _tournamentTime.text = "晋级赛锁定：" + _data.tournamentLockTime;
         _channelTime.text = "参赛线路：指定" + _data.requiredChannelId + "线";
         _participantSummary.text = "参与 " + _data.participantCount + " 人  ·  完成 " + _data.matchCount + " 场";
         _personalSummary.text = "我的积分 " + _data.score + "  ·  胜场 " + _data.wins;
      }
      
      private function renderTeams() : void
      {
         if(!_teamContent)
         {
            return;
         }
         clear(_teamContent);
         _teamContent.addChild(card(0,0,414,330,1707273,0.9,ORANGE,0.3));
         _teamContent.addChild(card(434,0,420,330,1707273,0.9,ORANGE,0.3));
         _teamContent.addChild(label(_data && _data.teamName ? "我方小队 · " + _data.teamName : "我方小队 · 尚未创建",17,TEXT,true,18,15,360));
         var teams:Array = _data && _data.otherTeams ? _data.otherTeams : [];
         _teamContent.addChild(label("其他队伍（共" + teams.length + "支）",17,TEXT,true,452,15,300));
         var members:Array = _data && _data.members ? _data.members : [];
         var teamSize:int = _data ? Math.max(1,Math.min(3,int(_data.teamSize))) : 3;
         var i:int = 0;
         while(i < teamSize)
         {
            if(i < members.length)
            {
               addMemberRow(_teamContent,members[i],18,50 + i * 67);
            }
            else
            {
               addEmptyRow(_teamContent,18,50 + i * 67,i);
            }
            i++;
         }
         var pageCount:int = teams.length > 0 ? int(Math.ceil(teams.length / TEAM_PAGE_SIZE)) : 1;
         if(_teamPage >= pageCount)
         {
            _teamPage = pageCount - 1;
         }
         if(_teamPage < 0)
         {
            _teamPage = 0;
         }
         var startIndex:int = _teamPage * TEAM_PAGE_SIZE;
         var endIndex:int = Math.min(teams.length,startIndex + TEAM_PAGE_SIZE);
         var teamList:Sprite = new Sprite();
         teamList.graphics.beginFill(0,0);
         teamList.graphics.drawRect(0,0,374,220);
         teamList.graphics.endFill();
         i = startIndex;
         while(i < endIndex)
         {
            addTeamRow(teamList,teams[i],0,(i - startIndex) * 56,i + 1);
            i++;
         }
         if(teams.length == 0)
         {
            teamList.addChild(label("当前线路暂无可显示的小队",12,MUTED,false,14,25,340,"center"));
         }
         var teamScroll:ScrollPane = new ScrollPane();
         teamScroll.x = 452;
         teamScroll.y = 50;
         teamScroll.width = 392;
         teamScroll.height = 220;
         teamScroll.focusEnabled = false;
         teamScroll.horizontalScrollPolicy = ScrollPolicy.OFF;
         teamScroll.verticalScrollPolicy = ScrollPolicy.OFF;
         teamScroll.source = teamList;
         _teamContent.addChild(teamScroll);
         teamScroll.update();
         var create:MButton3 = BaseUtil.getButton(_data && _data.partyId > 0 ? (_data.leaderId == API.dataCenter.stats.id ? "解散小队" : "退出小队") : "创建队伍");
         create.width = 105;
         create.x = 18;
         create.y = 285;
         create.enabled = Boolean(_data) && _data.queueState != 1;
         create.addEventListener(MouseEvent.CLICK,onCreateOrLeave,false,0,true);
         _teamContent.addChild(create);
         _matchBtn = BaseUtil.getButton(_data && _data.queueState == 1 ? "取消匹配" : "开始匹配");
         _matchBtn.width = 105;
         _matchBtn.x = 132;
         _matchBtn.y = 285;
         _matchBtn.enabled = Boolean(_data) && Boolean(_data.open) && _data.partyId > 0 && members.length == teamSize && Boolean(_data.channelEligible);
         _matchBtn.addEventListener(MouseEvent.CLICK,onMatch,false,0,true);
         _teamContent.addChild(_matchBtn);
         var invite:MButton3 = BaseUtil.getButton("邀请玩家");
         invite.width = 96;
         invite.x = 246;
         invite.y = 285;
         invite.enabled = Boolean(_data) && _data.partyId > 0 && _data.leaderId == API.dataCenter.stats.id && members.length < teamSize && _data.queueState != 1;
         invite.addEventListener(MouseEvent.CLICK,onInvite,false,0,true);
         _teamContent.addChild(invite);
         var teamPrev:MButton3 = BaseUtil.getButton("上一页");
         teamPrev.width = 70;
         teamPrev.x = 518;
         teamPrev.y = 300;
         teamPrev.enabled = _teamPage > 0;
         teamPrev.addEventListener(MouseEvent.CLICK,onTeamPrevPage,false,0,true);
         _teamContent.addChild(teamPrev);
         var teamPageLabel:TextField = label("第 " + (_teamPage + 1) + "/" + pageCount + " 页",12,GOLD,true,592,303,105,"center");
         _teamContent.addChild(teamPageLabel);
         var teamNext:MButton3 = BaseUtil.getButton("下一页");
         teamNext.width = 70;
         teamNext.x = 700;
         teamNext.y = 300;
         teamNext.enabled = _teamPage + 1 < pageCount;
         teamNext.addEventListener(MouseEvent.CLICK,onTeamNextPage,false,0,true);
         _teamContent.addChild(teamNext);
         var refresh:MButton3 = BaseUtil.getButton("刷新列表");
         refresh.width = 98;
         refresh.x = 746;
         refresh.y = 15;
         refresh.addEventListener(MouseEvent.CLICK,onRefresh,false,0,true);
         _teamContent.addChild(refresh);
         if(_data && _data.queueState == 1)
         {
            showMatchingOverlay();
         }
         else
         {
            hideMatchingOverlay();
         }
      }
      
      private function renderRewards() : void
      {
         if(!_rewardContent)
         {
            return;
         }
         destroyRewardIcons(_rewardContent);
         clear(_rewardContent);
         _rewardContent.addChild(card(0,0,854,330,1315860,0.94,2236962,0.75));
         _rewardContent.addChild(rankLabel("赛季奖励",17,GOLD,true,20,7,90,26,"left"));
         _rewardContent.addChild(label("完成目标即可领奖！",12,13481895,false,108,9,180,"left"));
         var rewards:Array = _data && _data.rewards ? _data.rewards : [];
         var rewardList:Sprite = new Sprite();
         var displayCount:int = rewards.length > 0 ? rewards.length : 6;
         var rows:int = Math.ceil(displayCount / 2);
         rewardList.graphics.beginFill(0,0);
         rewardList.graphics.drawRect(0,0,820,Math.max(263,rows * 87 - 6));
         rewardList.graphics.endFill();
         var i:int = 0;
         while(i < displayCount)
         {
            var x:Number = i % 2 * 414;
            var y:Number = int(i / 2) * 87;
            var reward:Object = i < rewards.length ? rewards[i] : null;
            addRewardCard(rewardList,reward,x,y,i);
            i++;
         }
         var rewardScroll:ScrollPane = new ScrollPane();
         rewardScroll.x = 7;
         rewardScroll.y = 38;
         rewardScroll.width = 840;
         rewardScroll.height = 263;
         rewardScroll.focusEnabled = false;
         rewardScroll.horizontalScrollPolicy = ScrollPolicy.OFF;
         rewardScroll.verticalScrollPolicy = ScrollPolicy.AUTO;
         rewardScroll.source = rewardList;
         _rewardContent.addChild(rewardScroll);
         rewardScroll.update();
         var all:MButton3 = BaseUtil.getButton("一键领取");
         all.width = 110;
         all.x = 728;
         all.y = 304;
         all.addEventListener(MouseEvent.CLICK,onClaimAll,false,0,true);
         _rewardContent.addChild(all);
      }
      
      private function addMemberRow(param1:Sprite, param2:Object, param3:Number, param4:Number) : void
      {
         param1.addChild(card(param3,param4,378,55,2758673,0.85,ORANGE,0.18));
         if(param2.face > 0)
         {
            var head:PortraitHead = new PortraitHead(false,47,47,PortraitHead.TYPE_CHAR);
            head.skin = param2.face;
            head.x = param3 + 5;
            head.y = param4 + 4;
            param1.addChild(head);
         }
         var canKick:Boolean = Boolean(_data) && _data.leaderId == API.dataCenter.stats.id && !param2.leader;
         param1.addChild(label(param2.name + (param2.leader ? "  [队长]" : ""),12,TEXT,true,param3 + 58,param4 + 7,canKick ? 150 : 195));
         param1.addChild(label("Lv." + param2.level + (param2.family ? "  家族:" + param2.family : ""),12,MUTED,false,param3 + 58,param4 + 31,canKick ? 150 : 210));
         param1.addChild(label(param2.online ? param2.channelId + "线 在线" : "离线",12,param2.online ? 6732650 : 10066329,true,param3 + (canKick ? 205 : 255),param4 + 18,canKick ? 72 : 68,"center"));
         var view:MButton3 = BaseUtil.getButton("查看");
         view.name = String(param2.charId);
         view.width = canKick ? 42 : 48;
         view.x = param3 + (canKick ? 280 : 325);
         view.y = param4 + 16;
         view.addEventListener(MouseEvent.CLICK,onViewPlayer,false,0,true);
         param1.addChild(view);
         if(canKick)
         {
            var kick:MButton3 = BaseUtil.getButton("踢出");
            kick.name = String(param2.charId);
            kick.width = 42;
            kick.x = param3 + 330;
            kick.y = param4 + 16;
            kick.enabled = Boolean(_data.registrationOpen) && Boolean(_data.channelEligible) && _data.queueState != 1;
            kick.addEventListener(MouseEvent.CLICK,onKickPlayer,false,0,true);
            param1.addChild(kick);
         }
      }
      
      private function addEmptyRow(param1:Sprite, param2:Number, param3:Number, param4:int) : void
      {
         var slot:Sprite = card(param2,param3,378,55,1182215,0.55,ORANGE,0.12);
         slot.name = String(param4);
         slot.buttonMode = true;
         slot.addEventListener(MouseEvent.MOUSE_OVER,onEmptyOver,false,0,true);
         slot.addEventListener(MouseEvent.MOUSE_OUT,onEmptyOut,false,0,true);
         slot.addEventListener(MouseEvent.CLICK,onEmptyClick,false,0,true);
         param1.addChild(slot);
         slot.addChild(label("＋ 等待成员加入（点击邀请）",12,8284250,false,65,18,245,"center"));
      }
      
      private function addTeamRow(param1:Sprite, param2:Object, param3:Number, param4:Number, param5:int) : void
      {
         param1.addChild(card(param3,param4,374,45,2758673,0.8,ORANGE,0.18));
         param1.addChild(label("No." + param5,12,GOLD,true,param3 + 7,param4 + 13,42,"center"));
         param1.addChild(label(param2.teamName,12,TEXT,false,param3 + 52,param4 + 4,170));
         var teamSize:int = _data ? Math.max(1,Math.min(3,int(_data.teamSize))) : 3;
         var full:Boolean = int(param2.memberCount) >= teamSize;
         param1.addChild(label("Lv." + param2.level + " · 成员 " + param2.memberCount + "/" + teamSize + "人" + (full ? " · 队伍完整" : ""),12,full ? 6732650 : MUTED,false,param3 + 52,param4 + 25,175));
         var detail:MButton3 = BaseUtil.getButton("查看");
         detail.name = String(param2.partyId);
         detail.width = 55;
         detail.x = param3 + 237;
         detail.y = param4 + 11;
         detail.addEventListener(MouseEvent.CLICK,onTeamDetail,false,0,true);
         param1.addChild(detail);
         var challenge:MButton3 = BaseUtil.getButton("切磋");
         challenge.name = String(param2.partyId);
         challenge.width = 62;
         challenge.x = param3 + 300;
         challenge.y = param4 + 11;
         challenge.addEventListener(MouseEvent.CLICK,onChallenge,false,0,true);
         param1.addChild(challenge);
      }
      
      private function addRewardCard(param1:Sprite, param2:Object, param3:Number, param4:Number, param5:int) : void
      {
         var complete:Boolean = Boolean(param2) && int(param2.current) >= int(param2.target);
         var claimedCount:int = Boolean(param2) && param2.hasOwnProperty("claimedCount") ? int(param2.claimedCount) : (Boolean(param2) && int(param2.status) == 2 ? 1 : 0);
         var claimLimit:int = Boolean(param2) && param2.hasOwnProperty("claimLimit") ? Math.max(1,int(param2.claimLimit)) : 1;
         var claimed:Boolean = Boolean(param2) && claimedCount >= claimLimit;
         var accent:uint = complete ? 6732650 : ORANGE;
         var rewardCard:Sprite = card(param3,param4,404,81,2232845,0.94,accent,complete ? 0.7 : 0.25);
         param1.addChild(rewardCard);
         var stripe:Shape = new Shape();
         stripe.graphics.beginFill(accent,complete ? 0.85 : 0.4);
         stripe.graphics.drawRoundRect(0,0,5,81,8,8);
         stripe.graphics.endFill();
         rewardCard.addChild(stripe);
         if(!param2)
         {
            rewardCard.addChild(rankLabel("等待奖励数据",12,MUTED,false,65,30,280,22,"center"));
            return;
         }
         var displayName:String = String(param2.name);
         if(int(param2.itemId) > 0)
         {
            var itemData:ItemData = ItemFactory.createSingleItem(int(param2.itemId));
            if(itemData)
            {
               itemData.count = Math.max(1,int(param2.itemCount));
               itemData.canTrade = false;
            }
            var icon:SimpleItemCell = new SimpleItemCell(true,true);
            icon.x = 16;
            icon.y = 20;
            rewardCard.addChild(icon);
            icon.itemData = itemData;
            icon.label = String(Math.max(1,int(param2.itemCount)));
            if(itemData && itemData.name)
            {
               displayName = itemData.name;
            }
         }
         else
         {
            var rewardIcon:Sprite = new Sprite();
            rewardIcon.x = 14;
            rewardIcon.y = 17;
            rewardIcon.graphics.lineStyle(1,GOLD,0.65);
            rewardIcon.graphics.beginFill(2823694,0.95);
            rewardIcon.graphics.drawCircle(23,23,22);
            rewardIcon.graphics.endFill();
            rewardIcon.addChild(rankLabel("奖",18,GOLD,true,0,10,46,26,"center"));
            rewardCard.addChild(rewardIcon);
         }
         rewardCard.addChild(rankLabel(displayName,14,complete ? 6732650 : GOLD,true,70,7,242,22,"left"));
         rewardCard.addChild(label(String(param2.description),12,13481895,false,70,27,310,"left"));
         var progressColor:uint = uint(complete ? 6732650 : 13085075);
         rewardCard.addChild(label("进度 " + param2.current + "/" + param2.target,12,progressColor,true,70,50,125,"left"));
         rewardCard.addChild(label("领取次数 " + claimedCount + "/" + claimLimit,12,claimed ? 6732650 : 13481895,claimed,195,50,116,"left"));
         var progressBg:Shape = new Shape();
         progressBg.graphics.beginFill(1118481,0.85);
         progressBg.graphics.drawRoundRect(0,0,235,4,4,4);
         progressBg.graphics.endFill();
         progressBg.x = 70;
         progressBg.y = 74;
         rewardCard.addChild(progressBg);
         var ratio:Number = int(param2.target) > 0 ? Math.min(1,Number(param2.current) / Number(param2.target)) : 0;
         var progressFill:Shape = new Shape();
         progressFill.graphics.beginFill(progressColor,0.95);
         progressFill.graphics.drawRoundRect(0,0,Math.max(2,235 * ratio),4,4,4);
         progressFill.graphics.endFill();
         progressFill.x = 70;
         progressFill.y = 74;
         progressFill.visible = ratio > 0;
         rewardCard.addChild(progressFill);
         var btn:MButton3 = BaseUtil.getButton(param2.status == 2 ? "已领完" : (param2.status == 1 ? "领取" : "未解锁"));
         btn.name = String(param2.index);
         btn.width = 76;
         btn.x = 317;
         btn.y = 50;
         btn.enabled = param2.status == 1;
         btn.addEventListener(MouseEvent.CLICK,onClaim,false,0,true);
         rewardCard.addChild(btn);
      }
      
      private function onTabClick(param1:MouseEvent) : void
      {
         selectTab(int(param1.currentTarget.name));
      }
      
      private function selectTab(param1:int) : void
      {
         _selectedTab = param1;
         var i:int = 0;
         while(i < _panels.length)
         {
            _panels[i].visible = i == param1;
            _tabs[i].selected = i == param1;
            i++;
         }
         if(param1 == 3)
         {
            _refreshTick = 0;
            API.client.requestNinja3v3Bracket();
         }
         else if(param1 == 4)
         {
            _refreshTick = 0;
            API.client.requestNinja3v3Rankings();
         }
      }
      
      public function setBracketData(param1:Object) : void
      {
         _bracketData = param1;
         _refreshTick = 0;
         if(_bracketContent)
         {
            _bracketContent.setData(param1);
         }
      }
      
      public function setRankData(param1:Object) : void
      {
         _rankData = param1;
         _refreshTick = 0;
         renderRankings();
      }
      
      private function onRankMode(param1:MouseEvent) : void
      {
         _rankMode = int(param1.currentTarget.name);
         _rankPage = 0;
         _rankPlayerBtn.selected = _rankMode == 0;
         _rankTeamBtn.selected = _rankMode == 1;
         renderRankings();
      }
      
      private function onRankRefresh(param1:MouseEvent) : void
      {
         _refreshTick = 0;
         API.client.requestNinja3v3Rankings();
      }
      
      private function onRankPrevPage(param1:MouseEvent) : void
      {
         if(_rankPage > 0)
         {
            var _loc3_:int = int(_rankPage - 1);
            _rankPage = _loc3_;
            renderRankings();
         }
      }
      
      private function onRankNextPage(param1:MouseEvent) : void
      {
         var source:Array = getCurrentRankSource();
         var pageCount:int = source && source.length > 0 ? int(Math.ceil(source.length / 10)) : 1;
         if(_rankPage + 1 < pageCount)
         {
            var _loc5_:int = int(_rankPage + 1);
            _rankPage = _loc5_;
            renderRankings();
         }
      }
      
      private function getCurrentRankSource() : Array
      {
         if(!_rankData)
         {
            return null;
         }
         if(_rankMode == 0)
         {
            return _rankData.players as Array;
         }
         return _rankData.teams as Array;
      }
      
      private function renderRankings() : void
      {
         if(!_rankContent || _rankRows.length == 0)
         {
            return;
         }
         var playerHeaders:Array = ["排名","角色名称","等级","赛季积分","胜场","场次","胜率"];
         var teamHeaders:Array = ["排名","战队名称","队长","人数","总积分","成员胜场","成员场次"];
         var headers:Array = _rankMode == 0 ? playerHeaders : teamHeaders;
         var i:int = 0;
         while(i < _rankHeaderFields.length)
         {
            TextField(_rankHeaderFields[i]).text = headers[i];
            i++;
         }
         var source:Array = getCurrentRankSource();
         var pageCount:int = source && source.length > 0 ? int(Math.ceil(source.length / 10)) : 1;
         if(_rankPage >= pageCount)
         {
            _rankPage = pageCount - 1;
         }
         var startIndex:int = _rankPage * 10;
         _rankPrevBtn.enabled = _rankPage > 0;
         _rankNextBtn.enabled = _rankPage + 1 < pageCount;
         _rankPageLabel.text = "第 " + (_rankPage + 1) + "/" + pageCount + " 页";
         _rankPageLabel.x = 427 - _rankPageLabel.width / 2;
         i = 0;
         while(i < _rankRows.length)
         {
            var fields:Array = _rankRows[i];
            var item:Object = source && startIndex + i < source.length ? source[startIndex + i] : null;
            if(!item)
            {
               var values:Array = [String(startIndex + i + 1),"虚位以待","-","-","-","-","-"];
            }
            else if(_rankMode == 0)
            {
               var rate:int = int(item.matches) > 0 ? int(Number(item.wins) * 100 / Number(item.matches)) : 0;
               values = [item.rank,item.name,item.level,item.score,item.wins,item.matches,rate + "%"];
            }
            else
            {
               values = [item.rank,item.teamName,item.leaderName,item.memberCount + "人",item.score,item.wins,item.matches];
            }
            var j:int = 0;
            while(j < fields.length)
            {
               TextField(fields[j]).text = String(values[j]);
               var topIndex:int = item ? int(item.rank) - 1 : -1;
               TextField(fields[j]).textColor = item && topIndex >= 0 && topIndex < 3 && (j == 0 || j == 1) ? topRankColor(topIndex) : 16577692;
               j++;
            }
            i++;
         }
         if(!_rankData)
         {
            _rankSummary.text = "排名数据加载中...";
            _rankUpdated.text = "";
            return;
         }
         var rank:int = _rankMode == 0 ? int(_rankData.myPlayerRank) : int(_rankData.myTeamRank);
         if(_rankMode == 0)
         {
            _rankSummary.text = "我的个人排名：" + (rank > 0 ? "第" + rank + "名" : "未上榜") + "　赛季积分：" + (_data ? _data.score : 0);
         }
         else
         {
            _rankSummary.text = "我的战队排名：" + (rank > 0 ? "第" + rank + "名" : "未上榜") + (_data && _data.teamName ? "　【" + _data.teamName + "】" : "　尚未加入战队");
         }
         _rankUpdated.text = "更新于 " + _rankData.updatedAt;
      }
      
      private function topRankColor(param1:int) : uint
      {
         return param1 == 0 ? 16724787 : (param1 == 1 ? 65382 : 8031487);
      }
      
      private function onMatch(param1:MouseEvent) : void
      {
         if(_data && _data.queueState == 1)
         {
            setQueueState(0,0);
            API.client.requestNinja3v3CancelMatching();
         }
         else
         {
            setQueueState(1,0);
            API.client.requestNinja3v3StartMatching();
         }
      }
      
      private function showMatchingOverlay() : void
      {
         if(_matchingCancelBtn)
         {
            if(_matchingCancelBtn.parent == this)
            {
               setChildIndex(_matchingCancelBtn,numChildren - 1);
            }
            return;
         }
         ProgressView.showProgress(this,0);
         _matchingLabel = label("正在匹配中",14,16777215,true,0,height / 2 + 24,width,"center");
         _matchingLabel.filters = BaseUtil.getGlowFilter(0);
         addChild(_matchingLabel);
         _matchingCancelBtn = BaseUtil.getButton("取消匹配");
         _matchingCancelBtn.width = 105;
         _matchingCancelBtn.x = _teamContent ? _teamContent.x + 132 : _contentBg.x + 144;
         _matchingCancelBtn.y = _teamContent ? _teamContent.y + 285 : _contentBg.y + 385;
         _matchingCancelBtn.addEventListener(MouseEvent.CLICK,onMatch,false,0,true);
         addChild(_matchingCancelBtn);
      }
      
      private function hideMatchingOverlay() : void
      {
         ProgressView.hideProgress(this);
         if(_matchingLabel)
         {
            if(_matchingLabel.parent)
            {
               _matchingLabel.parent.removeChild(_matchingLabel);
            }
            _matchingLabel = null;
         }
         if(_matchingCancelBtn)
         {
            _matchingCancelBtn.removeEventListener(MouseEvent.CLICK,onMatch);
            if(_matchingCancelBtn.parent)
            {
               _matchingCancelBtn.parent.removeChild(_matchingCancelBtn);
            }
            _matchingCancelBtn = null;
         }
      }
      
      private function onInvite(param1:MouseEvent) : void
      {
         Ninja3v3ClientManager.getInstance().openInviteWindow();
      }
      
      private function onCreateOrLeave(param1:MouseEvent) : void
      {
         if(!_data || _data.partyId == 0)
         {
            Ninja3v3ClientManager.getInstance().openCreateTeamWindow();
         }
         else if(_data.leaderId == API.dataCenter.stats.id)
         {
            MDialog.showMessageDialog("确定要解散当前3v3战队吗？\n\n解散后，全部成员会被移出，当前战队的积分、胜场和场次将永久清空；重新创建战队不会恢复这些战队数据。个人赛季数据和已经领取的奖励不受影响。",stage,confirmDisbandTeam,true,MDialog.OK | MDialog.CANCEL);
         }
         else
         {
            API.client.requestNinja3v3LeaveTeam();
         }
      }
      
      private function onEmptyClick(param1:MouseEvent) : void
      {
         if(_data && _data.partyId > 0 && _data.leaderId == API.dataCenter.stats.id && _data.queueState != 1)
         {
            Ninja3v3ClientManager.getInstance().openInviteWindow();
         }
      }
      
      private function onEmptyOver(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [new GlowFilter(ORANGE,0.9,7,7,2)];
      }
      
      private function onEmptyOut(param1:MouseEvent) : void
      {
         Sprite(param1.currentTarget).filters = [];
      }
      
      private function onViewPlayer(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(int(param1.currentTarget.name));
      }
      
      private function onKickPlayer(param1:MouseEvent) : void
      {
         _kickMemberId = int(param1.currentTarget.name);
         MDialog.showMessageDialog("确定要将该成员移出3v3小队吗？",stage,confirmKickPlayer,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function confirmKickPlayer(param1:int) : void
      {
         if(param1 == MDialog.OK && _kickMemberId > 0)
         {
            API.client.requestNinja3v3KickMember(_kickMemberId);
         }
         _kickMemberId = 0;
      }
      
      private function onTeamDetail(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3TeamDetail(int(param1.currentTarget.name));
      }
      
      private function onTeamPrevPage(param1:MouseEvent) : void
      {
         if(_teamPage > 0)
         {
            var _loc3_:int = int(_teamPage - 1);
            _teamPage = _loc3_;
            renderTeams();
         }
      }
      
      private function onTeamNextPage(param1:MouseEvent) : void
      {
         var teams:Array = _data && _data.otherTeams ? _data.otherTeams as Array : [];
         var pageCount:int = teams && teams.length > 0 ? int(Math.ceil(teams.length / TEAM_PAGE_SIZE)) : 1;
         if(_teamPage + 1 < pageCount)
         {
            var _loc5_:int = int(_teamPage + 1);
            _teamPage = _loc5_;
            renderTeams();
         }
      }
      
      private function onRefresh(param1:MouseEvent) : void
      {
         _teamPage = 0;
         API.client.requestNinja3v3RefreshTeams();
      }
      
      private function onClaim(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3ClaimReward(int(param1.currentTarget.name));
      }
      
      private function onClaimAll(param1:MouseEvent) : void
      {
         API.client.requestNinja3v3ClaimReward(-1);
      }
      
      private function onChallenge(param1:MouseEvent) : void
      {
         var targetPartyId:int = int(param1.currentTarget.name);
         var targetTeamName:String = "";
         var teams:Array = _data && _data.otherTeams ? _data.otherTeams as Array : null;
         var i:int = 0;
         while(teams && i < teams.length)
         {
            if(int(teams[i].partyId) == targetPartyId)
            {
               targetTeamName = teams[i].teamName ? String(teams[i].teamName) : "";
               break;
            }
            i++;
         }
         var declarationWindow:Ninja3v3ChallengeDeclarationWindow = new Ninja3v3ChallengeDeclarationWindow();
         declarationWindow.setData(targetPartyId,targetTeamName);
         PopUpMananger.centerWindow(declarationWindow,true);
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         if(_data)
         {
            if(_data.open && _data.activityRemain > 0)
            {
               var _loc2_:Object = _data;
               var _loc3_:Number = Number(_loc2_.activityRemain) - 1;
               _loc2_.activityRemain = _loc3_;
            }
            else if(_data.registrationOpen && _data.registrationRemain > 0)
            {
               _loc2_ = _data;
               _loc3_ = Number(_loc2_.registrationRemain) - 1;
               _loc2_.registrationRemain = _loc3_;
            }
            _time.text = formatTime(_data.open ? _data.activityRemain : _data.registrationRemain);
         }
         if(_selectedTab == 3 || _selectedTab == 4)
         {
            var _loc5_:int = int(_refreshTick + 1);
            _refreshTick = _loc5_;
            if(_refreshTick >= 15)
            {
               _refreshTick = 0;
               if(_selectedTab == 3)
               {
                  API.client.requestNinja3v3Bracket();
               }
               else
               {
                  API.client.requestNinja3v3Rankings();
               }
            }
         }
      }
      
      private function confirmDisbandTeam(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            API.client.requestNinja3v3DisbandTeam();
         }
      }
      
      private function card(param1:Number, param2:Number, param3:Number, param4:Number, param5:uint, param6:Number, param7:uint, param8:Number) : Sprite
      {
         var s:Sprite = new Sprite();
         s.x = param1;
         s.y = param2;
         s.graphics.lineStyle(1,param7,param8);
         s.graphics.beginFill(param5,param6);
         s.graphics.drawRoundRect(0,0,param3,param4,14,14);
         s.graphics.endFill();
         return s;
      }
      
      private function circle(param1:Number, param2:Number, param3:Number, param4:uint) : Sprite
      {
         var s:Sprite = new Sprite();
         s.x = param1 - param3;
         s.y = param2 - param3;
         s.graphics.beginFill(param4,1);
         s.graphics.drawCircle(param3,param3,param3);
         s.graphics.endFill();
         return s;
      }
      
      private function label(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:String = "left") : TextField
      {
         var tf:TextField = new TextField();
         tf.x = param5;
         tf.y = param6;
         tf.width = param7;
         tf.height = 24;
         tf.mouseEnabled = false;
         tf.selectable = false;
         tf.defaultTextFormat = new TextFormat("_sans",param2,param3,param4,null,null,null,null,param8);
         tf.text = param1;
         return tf;
      }
      
      private function rankLabel(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:Number, param9:String) : TextField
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
         result.filters = BaseUtil.getGlowFilter(6824704);
         return result;
      }
      
      private function clear(param1:Sprite) : void
      {
         while(param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
      }
      
      private function destroyRewardIcons(param1:DisplayObjectContainer) : void
      {
         var i:int = param1.numChildren - 1;
         while(i >= 0)
         {
            var child:* = param1.getChildAt(i);
            if(child is SimpleItemCell)
            {
               SimpleItemCell(child).destroy();
            }
            else if(child is DisplayObjectContainer)
            {
               destroyRewardIcons(child as DisplayObjectContainer);
            }
            i--;
         }
      }
      
      private function formatTime(param1:int) : String
      {
         var h:int = param1 / 3600;
         var m:int = param1 % 3600 / 60;
         var s:int = param1 % 60;
         return two(h) + ":" + two(m) + ":" + two(s);
      }
      
      private function two(param1:int) : String
      {
         return param1 < 10 ? "0" + param1 : String(param1);
      }
   }
}

