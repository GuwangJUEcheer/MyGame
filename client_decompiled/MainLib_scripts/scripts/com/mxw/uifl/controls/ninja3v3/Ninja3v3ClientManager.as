package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.world.handlers.PVPHandler;
   
   public class Ninja3v3ClientManager
   {
      
      private static var _instance:Ninja3v3ClientManager;
      
      public var snapshot:Object;
      
      public var battleState:Object;
      
      public var bracket:Object;
      
      private var _questTrackerWasVisible:Boolean;
      
      private var _hasQuestTrackerState:Boolean;
      
      public function Ninja3v3ClientManager()
      {
         super();
      }
      
      public static function getInstance() : Ninja3v3ClientManager
      {
         if(!_instance)
         {
            _instance = new Ninja3v3ClientManager();
         }
         return _instance;
      }
      
      public function showWindow() : void
      {
         API.ui.content.reverseDisplay(UIConfig.NINJA_3V3_WINDOW);
         API.client.requestNinja3v3Snapshot();
      }
      
      public function onSnapshot(param1:Object) : void
      {
         snapshot = param1;
         if(window)
         {
            window.setData(param1);
         }
      }
      
      public function onQueueState(param1:int, param2:int, param3:String) : void
      {
         if(param3)
         {
            API.ui.addNotice(param3);
         }
         if(snapshot)
         {
            snapshot.queueState = param1;
         }
         if(window)
         {
            window.setQueueState(param1,param2);
         }
      }
      
      public function onRewardResult(param1:int, param2:int) : void
      {
         API.ui.addNotice(param2 > 0 ? "奖励领取成功" : "当前没有可领取的奖励");
      }
      
      public function onMatchCountdown(param1:int) : void
      {
         if(snapshot)
         {
            snapshot.queueState = 0;
         }
         if(window)
         {
            window.setQueueState(0,0);
         }
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_WINDOW,false);
         API.player.player_showCopyEnterClock(0,param1,false,"进入羁绊对决倒计时：");
      }
      
      public function onBattleStart(param1:Object) : void
      {
         battleState = param1;
         API.pvpHandler.pvpMode = PVPHandler.PVP_TEAM;
         if(API.ui.content.questTrackerWindow)
         {
            _questTrackerWasVisible = API.ui.content.questTrackerWindow.visible;
            _hasQuestTrackerState = true;
            API.ui.content.questTrackerWindow.visible = false;
         }
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_BATTLE_WINDOW,true);
         if(battleWindow)
         {
            battleWindow.setData(param1);
            battleWindow.resize();
         }
      }
      
      public function onBattleUpdate(param1:Object) : void
      {
         if(battleState)
         {
            param1.matchId = battleState.matchId;
            param1.team = battleState.team;
         }
         battleState = param1;
         if(battleWindow)
         {
            battleWindow.setData(param1);
         }
      }
      
      public function onBattleResult(param1:Object) : void
      {
         if(_hasQuestTrackerState && API.ui.content.questTrackerWindow)
         {
            API.ui.content.questTrackerWindow.visible = _questTrackerWasVisible;
         }
         _hasQuestTrackerState = false;
         var exitCountdown:int = param1 && int(param1.exitCountdown) > 0 ? int(param1.exitCountdown) : 8;
         API.player.player_showCopyEnterClock(0,exitCountdown,false,"离开羁绊对决倒计时：");
         API.world.bgFlagHandler.release();
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_BATTLE_WINDOW,false);
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_RESULT_WINDOW,true);
         var result:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_RESULT_WINDOW];
         if(result)
         {
            result.setData(param1);
         }
      }
      
      public function onFlags(param1:Array) : void
      {
         API.world.bgFlagHandler.release();
         if(battleState)
         {
            API.world.bgFlagHandler.setMyFlagColor(int(battleState.team) - 1);
         }
         var i:int = 0;
         while(i < param1.length)
         {
            API.world.bgFlagHandler.addFlag(param1[i]);
            i++;
         }
      }
      
      public function onFlagUpdate(param1:int, param2:int) : void
      {
         API.world.bgFlagHandler.updateFlag(param1,param2);
      }
      
      public function onChallenge(param1:int, param2:String, param3:String, param4:String, param5:int) : void
      {
         var teamName:String = param3;
         var teams:Array = snapshot && snapshot.otherTeams ? snapshot.otherTeams as Array : null;
         var team:Object = null;
         var i:int = 0;
         if(teamName == "" && teams)
         {
            while(i < teams.length)
            {
               team = teams[i];
               if(team && int(team.partyId) == param1)
               {
                  teamName = team.teamName ? String(team.teamName) : "";
                  break;
               }
               i++;
            }
         }
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_CHALLENGE_WINDOW,true);
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_CHALLENGE_WINDOW];
         if(view)
         {
            view.setData(param1,param2,teamName,param4,param5);
            API.ui.content.bringMWindowToTop(view);
         }
      }
      
      public function openInviteWindow() : void
      {
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_INVITE_WINDOW,true);
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_INVITE_WINDOW];
         if(view)
         {
            view.startRefresh();
            API.ui.content.bringMWindowToTop(view);
         }
      }
      
      public function openCreateTeamWindow() : void
      {
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_CREATE_TEAM_WINDOW,true);
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_CREATE_TEAM_WINDOW];
         if(view)
         {
            view.resetInput();
            API.ui.content.bringMWindowToTop(view);
         }
      }
      
      public function onSearchResults(param1:Array) : void
      {
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_INVITE_WINDOW];
         if(view)
         {
            view.setResults(param1);
         }
      }
      
      public function onTeamMembershipChanged(param1:int, param2:Boolean) : void
      {
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_INVITE_WINDOW];
         if(view)
         {
            view.updateMembership(param1,param2);
         }
      }
      
      public function onRankings(param1:Object) : void
      {
         if(window)
         {
            window.setRankData(param1);
         }
      }
      
      public function onBracket(param1:Object) : void
      {
         bracket = param1;
         if(window)
         {
            window.setBracketData(param1);
         }
      }
      
      public function onTeamInvite(param1:int, param2:String, param3:int, param4:String, param5:int) : void
      {
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_TEAM_INVITE_WINDOW,true);
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_TEAM_INVITE_WINDOW];
         if(view)
         {
            view.setData(param1,param2,param3,param4,param5);
            API.ui.content.bringMWindowToTop(view);
            if(API.ui.content.contains(view))
            {
               API.ui.content.setChildIndex(view,API.ui.content.numChildren - 1);
            }
         }
      }
      
      public function onTeamDetail(param1:Object) : void
      {
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_TEAM_DETAIL_WINDOW,true);
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_TEAM_DETAIL_WINDOW];
         if(view)
         {
            view.setData(param1);
            API.ui.content.bringMWindowToTop(view);
         }
      }
      
      public function onTeamApplication(param1:int, param2:int, param3:String, param4:int) : void
      {
         API.ui.content.setDOShow(UIConfig.NINJA_3V3_TEAM_INVITE_WINDOW,true);
         var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_TEAM_INVITE_WINDOW];
         if(view)
         {
            view.setApplicationData(param1,param2,param3,param4);
            API.ui.content.bringMWindowToTop(view);
            if(API.ui.content.contains(view))
            {
               API.ui.content.setChildIndex(view,API.ui.content.numChildren - 1);
            }
         }
      }
      
      public function get window() : *
      {
         return API.ui.content.windowMap[UIConfig.NINJA_3V3_WINDOW];
      }
      
      public function get battleWindow() : *
      {
         return API.ui.content.windowMap[UIConfig.NINJA_3V3_BATTLE_WINDOW];
      }
   }
}

