package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.passtimer.CommonPassTimer;
   import com.mxw.data.muyebattle.MuYeBattlePlayerInfo;
   import com.mxw.game.world.handlers.PVPHandler;
   import com.mxw.roles.Character;
   import com.mxw.uifl.controls.acticon.CueGirdIcon;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.events.CueEventIcon;
   import flash.utils.setTimeout;
   
   public class MuYeDaZhanManager
   {
      
      public static const TEAM_1:int = 1;
      
      public static const TEAM_2:int = 2;
      
      private static const LIANZHAN_WU:int = 0;
      
      private static const LIANZHAN_JING:int = 1;
      
      private static const LIANZHAN_DUIZHANG:int = 2;
      
      private static const LIANZHAN_DAOSHI:int = 3;
      
      private static const LIANZHAN_CHUANREN:int = 4;
      
      public var team1KillCnt:int;
      
      public var overRank:int;
      
      public var isInMuYeDaZhan:Boolean;
      
      private var _famePoint:int;
      
      public var overMoney:int;
      
      public var team2JiFen:int;
      
      private var _curGrid:CueGirdIcon;
      
      private var _oldPlayerId:int;
      
      public var team1Num:int;
      
      private var _lianZhanMc:MuYeZhanLianZhanMC;
      
      private var totalZYPlayerArr:Array;
      
      public var combo:int;
      
      public var totalZhenYingArr:Array;
      
      public var overExp:int;
      
      private var _pvpMode:int;
      
      private var _iconPasstmOver:CommonPassTimer;
      
      public var overKillCnt:int;
      
      public var team1JiFen:int;
      
      private var _iconPasstm:CommonPassTimer;
      
      public var team2Num:int;
      
      public var totalPlayerArr:Array;
      
      private var _passTime:int;
      
      public var totalJiFen:int;
      
      public var geRenJiFen:int;
      
      public var team2KillCnt:int;
      
      public var overFrame:int;
      
      private var _teamNameArr:Array;
      
      public function MuYeDaZhanManager()
      {
         super();
      }
      
      public static function getInstance() : MuYeDaZhanManager
      {
         return InstanceManager.createSingletonInstance(MuYeDaZhanManager);
      }
      
      public function openGeRenInfo(param1:Object) : void
      {
         API.ui.content.showMuYeZhanDouResultWindow();
      }
      
      public function onMuyeBattle_leavePlayer(param1:int) : void
      {
         if(!this.isInMuYeDaZhan)
         {
            return;
         }
         if(param1 == API.dataCenter.stats.id)
         {
            API.ui.content.smallMapWindow.setMapButtonBoxVisible(true);
            this.isInMuYeDaZhan = false;
            API.pvpHandler.pvpMode = this._pvpMode;
            this.hideUIview(false);
            this.removeLianZhan();
            API.player.resetNameColor();
            API.player.resetCharView();
         }
         this.setHongMingName(param1);
         var _loc2_:Array = [];
         var _loc3_:uint = 0;
         while(_loc3_ < this.totalPlayerArr.length)
         {
            if(this.totalPlayerArr[_loc3_].playerID == param1)
            {
               _loc2_.push(this.totalPlayerArr[_loc3_]);
               this.updateSmallMapChar(_loc2_);
               this.totalPlayerArr.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         this.updateRankByJiFen();
      }
      
      private function syncTime(param1:int) : void
      {
         if(this._iconPasstmOver.passTime != param1)
         {
            this._iconPasstmOver.stop();
            this._iconPasstmOver.passTime = param1;
            this._iconPasstmOver.start();
         }
      }
      
      public function getPlayerState(param1:int) : int
      {
         var _loc2_:int = this.getPlayerZhenYing(param1);
         return _loc2_ == 1 ? 5 : 1;
      }
      
      public function updatePlayer() : void
      {
         var _loc1_:int = int(this.totalPlayerArr.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.updatePlayerNow(this.totalPlayerArr[_loc2_]);
            _loc2_++;
         }
      }
      
      private function removeLianZhan() : void
      {
         if(Boolean(this._lianZhanMc) && Boolean(this._lianZhanMc.parent))
         {
            this._lianZhanMc.parent.removeChild(this._lianZhanMc);
            this._lianZhanMc = null;
         }
      }
      
      public function getTeamRankById(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc5_:MuYeBattlePlayerInfo = null;
         var _loc6_:uint = 0;
         var _loc7_:MuYeBattlePlayerInfo = null;
         var _loc3_:int = this.getPlayerZhenYing(param1);
         if(_loc3_ == -1)
         {
            return _loc2_;
         }
         var _loc4_:Array = [];
         for each(_loc5_ in this.totalPlayerArr)
         {
            if(_loc5_.team == _loc3_)
            {
               _loc4_.push(_loc5_);
            }
         }
         _loc4_.sortOn("jifen",Array.DESCENDING | Array.NUMERIC);
         _loc6_ = 0;
         while(_loc6_ < _loc4_.length)
         {
            _loc4_[_loc6_]["rank"] = _loc6_ + 1;
            _loc6_++;
         }
         for each(_loc7_ in _loc4_)
         {
            if(_loc7_.playerID == param1)
            {
               _loc2_ = int(_loc7_.rank);
            }
         }
         return _loc2_;
      }
      
      public function showMuYeZhanRuleWindow() : void
      {
         API.ui.content.showMuYeRuleWindow();
      }
      
      private function onClickHandler(param1:CueEventIcon) : void
      {
         if(!this._iconPasstm)
         {
            return;
         }
         if(API.dataCenter.channelId != 3)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("HUODONGZHIGUAN_ICON_6_TIP"),3));
            return;
         }
         if(this._curGrid)
         {
            this._curGrid.removeFlash();
         }
         this.requestZhanChangWindowInfo();
      }
      
      private function setHongMingName(param1:int) : void
      {
         if(param1 == API.dataCenter.stats.id)
         {
            API.pvpHandler.setCharNameByCrime(param1,API.dataCenter.stats.crime,true);
         }
         var _loc2_:Character = API.characterHandler.getCharacter(param1);
         if(!_loc2_)
         {
            return;
         }
         if(_loc2_.charinfo)
         {
            API.pvpHandler.setCharNameByCrime(param1,_loc2_.charinfo.crime,false);
         }
      }
      
      private function createZhenYingRank() : void
      {
         var _loc2_:MuYeBattlePlayerInfo = null;
         this.totalZhenYingArr = [];
         this._teamNameArr = [LangUtil.get("MUYEBATTLE_TEAM1_NAME"),LangUtil.get("MUYEBATTLE_TEAM2_NAME")];
         var _loc1_:uint = 0;
         while(_loc1_ < 2)
         {
            _loc2_ = new MuYeBattlePlayerInfo();
            _loc2_.name = this._teamNameArr[_loc1_];
            _loc2_.jifen = this.getTeam1JiFenCnt(_loc1_ + 1);
            _loc2_.team = _loc1_ + 1;
            this.totalZhenYingArr.push(_loc2_);
            _loc1_++;
         }
         this.totalZhenYingArr.sortOn("jifen",Array.DESCENDING | Array.NUMERIC);
         _loc1_ = 0;
         while(_loc1_ < this.totalZhenYingArr.length)
         {
            this.totalZhenYingArr[_loc1_]["rank"] = _loc1_ + 1;
            _loc1_++;
         }
         this.updateZhanKuangView();
      }
      
      private function updateZhanKuangView() : void
      {
         if(this.muYeZhanDouWindow)
         {
            this.muYeZhanDouWindow.updateview();
         }
      }
      
      public function onMuyeBattle_updatePlayerPoint(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:MuYeBattlePlayerInfo = null;
         for each(_loc4_ in this.totalPlayerArr)
         {
            if(_loc4_.playerID == param1)
            {
               _loc4_.jifen = param2;
               _loc4_.title = param3;
               this.setPlayerChengHao(_loc4_);
               break;
            }
         }
         this.updateRankByJiFen();
      }
      
      private function updateSmallMapChar(param1:Array) : void
      {
         var _loc4_:MuYeBattlePlayerInfo = null;
         var _loc5_:Character = null;
         if(!param1)
         {
            return;
         }
         var _loc2_:int = param1 ? int(param1.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1[_loc3_];
            if(_loc4_.playerID == API.dataCenter.stats.id)
            {
               _loc5_ = API.player;
               if(this.isInMuYeDaZhan)
               {
                  API.smallMapHandler.updateMyPlayerStat(_loc4_.team == MuYeDaZhanManager.TEAM_1 ? 5 : 1);
               }
               else
               {
                  API.smallMapHandler.updateMyPlayerStat(5);
               }
            }
            else
            {
               _loc5_ = API.characterHandler.getCharacter(_loc4_.playerID);
               if(_loc5_)
               {
                  if(this.isInMuYeDaZhan)
                  {
                     _loc5_.setCharState(_loc4_.team == MuYeDaZhanManager.TEAM_1 ? 5 : 1);
                  }
                  else
                  {
                     _loc5_.updateCharState();
                  }
               }
            }
            _loc3_++;
         }
      }
      
      private function addPassTime(param1:int) : void
      {
         if(!this._iconPasstmOver)
         {
            this._iconPasstmOver = new CommonPassTimer(LangUtil.get("MUYEBATTLE_SHENGYU_TIME"),LangUtil.get("MUYEBATTLE_JIESHU_TXT"),true);
            this._iconPasstmOver.label.fontSize = 24;
            this._iconPasstmOver.label.width = 400;
            this._iconPasstmOver.label.height = 40;
            this._iconPasstmOver.passTime = param1;
            this._iconPasstmOver.start();
            API.ui.content.addChild(this._iconPasstmOver);
            this._iconPasstmOver.x = Config.STAGE_WIDTH - this._iconPasstmOver.width >> 1;
            this._iconPasstmOver.y = Config.STAGE_HEIGHT - this._iconPasstmOver.height >> 2;
            this._iconPasstmOver.mouseChildren = this._iconPasstmOver.mouseEnabled = false;
         }
      }
      
      public function getTeam1JiFenCnt(param1:int) : int
      {
         var _loc3_:MuYeBattlePlayerInfo = null;
         var _loc2_:int = 0;
         for each(_loc3_ in this.totalPlayerArr)
         {
            if(_loc3_.team == param1)
            {
               _loc2_ += _loc3_.jifen;
            }
         }
         return _loc2_;
      }
      
      private function setLianZhanShu(param1:int) : void
      {
         if(!this._lianZhanMc)
         {
            this._lianZhanMc = new MuYeZhanLianZhanMC();
            API.ui.content.addChild(this._lianZhanMc);
            this._lianZhanMc.x = 200;
            this._lianZhanMc.y = 56;
            this._lianZhanMc.setCount(param1);
         }
         setTimeout(this.setLianZhanNow,500,param1);
      }
      
      public function requestQuitZhanChang() : void
      {
         API.client.requestMuyeBattle_leave();
      }
      
      public function updateGeRenInfo() : void
      {
         var _loc1_:MuYeBattlePlayerInfo = null;
         for each(_loc1_ in this.totalPlayerArr)
         {
            if(_loc1_.playerID == API.dataCenter.stats.id)
            {
               SelfZhanDouInfo.getInstance().rank = _loc1_.rank;
            }
         }
      }
      
      private function updateRankByJiFen() : void
      {
         this.totalPlayerArr.sortOn("jifen",Array.DESCENDING | Array.NUMERIC);
         var _loc1_:uint = 0;
         while(_loc1_ < this.totalPlayerArr.length)
         {
            this.totalPlayerArr[_loc1_]["rank"] = _loc1_ + 1;
            _loc1_++;
         }
         this.updateGeRenInfo();
         this.createZhenYingRank();
      }
      
      public function onMuyeBattle_enterPlayer(param1:MuYeBattlePlayerInfo) : void
      {
         var _loc2_:int = 0;
         var _loc3_:uint = 0;
         if(param1)
         {
            _loc2_ = -1;
            _loc3_ = 0;
            while(_loc3_ < this.totalPlayerArr.length)
            {
               if(this.totalPlayerArr[_loc3_].playerID == param1.playerID)
               {
                  _loc2_ = int(_loc3_);
                  break;
               }
               _loc3_++;
            }
            if(_loc2_ == -1)
            {
               this.totalPlayerArr.push(param1);
            }
            else
            {
               this.totalPlayerArr.splice(_loc2_,1,param1);
            }
            this.updateRankByJiFen();
            setTimeout(this.updatePlayerNow,3000,param1);
         }
      }
      
      private function updateChengHao(param1:MuYeBattlePlayerInfo, param2:String, param3:uint) : void
      {
         if(param1.playerID == API.dataCenter.stats.id)
         {
            if(this.isInMuYeDaZhan)
            {
               API.player.setNameChengHao(param2,param3);
            }
            else
            {
               API.player.setNameChengHao(null,param3);
            }
         }
         var _loc4_:Character = API.characterHandler.getCharacter(param1.playerID);
         if(!_loc4_)
         {
            return;
         }
         if(this.isInMuYeDaZhan)
         {
            _loc4_.setNameChengHao(param2,param3);
         }
         else
         {
            _loc4_.setNameChengHao(null,param3);
         }
      }
      
      private function updatePlayerNow(param1:MuYeBattlePlayerInfo) : void
      {
         this.setPlayerState(param1);
         this.setPlayerNameColor(param1);
         this.setPlayerChengHao(param1);
      }
      
      private function setLianZhanNow(param1:int) : void
      {
         this._lianZhanMc.setCount(param1);
      }
      
      public function getTeamRenShuCnt(param1:int) : int
      {
         var _loc3_:MuYeBattlePlayerInfo = null;
         var _loc2_:int = 0;
         for each(_loc3_ in this.totalPlayerArr)
         {
            if(_loc3_.team == param1)
            {
               _loc2_ += 1;
            }
         }
         return _loc2_;
      }
      
      public function openRongYuShop() : void
      {
         API.ui.content.setCashShopVisible(7);
      }
      
      private function setPlayerState(param1:MuYeBattlePlayerInfo) : void
      {
         var _loc2_:int = param1.team == 1 ? 5 : 1;
         if(param1.playerID == API.dataCenter.stats.id)
         {
            if(this.isInMuYeDaZhan)
            {
               API.smallMapHandler.updateMyPlayerStat(_loc2_);
            }
            else
            {
               API.smallMapHandler.updateMyPlayerStat(5);
            }
         }
         var _loc3_:Character = API.characterHandler.getCharacter(param1.playerID);
         if(!_loc3_)
         {
            return;
         }
         if(this.isInMuYeDaZhan)
         {
            _loc3_.setCharState(_loc2_);
         }
         else
         {
            _loc3_.updateCharState();
         }
      }
      
      public function action_showBattleResult(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int) : void
      {
         this.removeLianZhan();
         this.removeCurGrid();
         this.hideUIview(false);
         this.isInMuYeDaZhan = false;
         API.ui.content.smallMapWindow.setMapButtonBoxVisible(true);
         API.pvpHandler.pvpMode = this._pvpMode;
         API.player.resetNameColor();
         API.player.resetCharView();
         this.setHongMingName(API.dataCenter.stats.id);
         this.updateSmallMapChar(this.totalPlayerArr);
         this.overKillCnt = param1;
         this.overFrame = param2;
         this.overRank = param3;
         this.overMoney = param4;
         this.overExp = param5;
         this.team1KillCnt = param6;
         this.team2KillCnt = param7;
         this.combo = param8;
         this.totalJiFen = param9;
         var _loc10_:String = CN.replaceString(LangUtil.get("MUYEBATTLE_OVER"),param1,param2,param3,param4,param5);
         var _loc11_:FamillyPopUpWindow = FamillyPopUpWindow.popUpWindow(_loc10_,null,this.openGeRenInfo,LangUtil.get("MUYEBATTLE_XIANGQING_BTN"));
         _loc11_.windowWidth = 300;
         _loc11_.hideCancelButton();
      }
      
      public function get passTime() : int
      {
         this._passTime = this._iconPasstm.passTime;
         return this._passTime;
      }
      
      private function setPlayerChengHao(param1:MuYeBattlePlayerInfo) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:String = null;
         switch(param1.title)
         {
            case LIANZHAN_WU:
               this.updateChengHao(param1,null,_loc2_);
               break;
            case LIANZHAN_JING:
               _loc2_ = UIConfig.UI_GREEN;
               _loc3_ = LangUtil.get("MUYEBATTLE_LIANZHAN_JING");
               this.updateChengHao(param1,_loc3_,_loc2_);
               break;
            case LIANZHAN_DUIZHANG:
               _loc2_ = UIConfig.UI_BLUE;
               _loc3_ = LangUtil.get("MUYEBATTLE_LIANZHAN_DUIZHANG");
               this.updateChengHao(param1,_loc3_,_loc2_);
               break;
            case LIANZHAN_DAOSHI:
               _loc2_ = UIConfig.UI_ZHI_SE;
               _loc3_ = LangUtil.get("MUYEBATTLE_LIANZHAN_DAOSHI");
               this.updateChengHao(param1,_loc3_,_loc2_);
               break;
            case LIANZHAN_CHUANREN:
               _loc2_ = UIConfig.UI_ORANGE;
               _loc3_ = LangUtil.get("MUYEBATTLE_LIANZHAN_CHUANREN");
               this.updateChengHao(param1,_loc3_,_loc2_);
         }
      }
      
      public function set famePoint(param1:int) : void
      {
         this._famePoint = param1;
      }
      
      private function removeCurGrid() : void
      {
         if(Boolean(this._iconPasstm) && Boolean(this._iconPasstm.parent))
         {
            this._iconPasstm.stop();
            this._iconPasstm.parent.removeChild(this._iconPasstm);
         }
         if(this._curGrid)
         {
            this._curGrid.destroy();
         }
         API.ui.content.showMuYeZhangChangWindow(false);
      }
      
      public function onMuyeBattle_updateFamePoint(param1:int) : void
      {
         this.famePoint = param1;
         if(Boolean(API.ui.content) && Boolean(API.ui.content.cashShopWindow))
         {
            API.ui.content.cashShopWindow.updateRongYu(param1);
         }
      }
      
      public function requestZhanChangWindowInfo() : void
      {
         API.client.requestMuyeBattle_clickIcon();
      }
      
      public function setFirstTitle(param1:int) : void
      {
         this.removeMuYeZhanTitle(this._oldPlayerId);
         this.setMuYeZhanTitle(param1);
         this._oldPlayerId = param1;
      }
      
      public function isSameZhenYing(param1:int) : Boolean
      {
         var _loc2_:int = this.getSelfZhenYing();
         var _loc3_:int = this.getPlayerZhenYing(param1);
         if(_loc2_ == -1 || _loc3_ == -1)
         {
            return false;
         }
         return _loc2_ == _loc3_;
      }
      
      public function onMuyeBattle_totalList(param1:Array) : void
      {
         API.ui.content.showMuYeZhangChangWindow(false);
         API.ui.content.smallMapWindow.setMapButtonBoxVisible(false);
         this._pvpMode = API.pvpHandler.pvpMode;
         API.pvpHandler.pvpMode = PVPHandler.PVP_ZHENYING;
         this.isInMuYeDaZhan = true;
         this.totalPlayerArr = param1;
         setTimeout(this.updatePlayer,3000);
         this.updateRankByJiFen();
         this.hideUIview(true);
         this.updateSmallMapChar(param1);
      }
      
      private function setMuYeZhanTitle(param1:int) : void
      {
         if(param1 == API.dataCenter.stats.id)
         {
            API.player.updateMuYeZhanTitle();
         }
         var _loc2_:Character = API.characterHandler.getCharacter(param1);
         if(!_loc2_)
         {
            return;
         }
         _loc2_.updateMuYeZhanTitle();
      }
      
      public function onMuyeBattle_stopBattleRemainSec(param1:int) : void
      {
         this.addPassTime(param1);
      }
      
      public function removeMuYeZhanTitle(param1:int) : void
      {
         if(param1 == API.dataCenter.stats.id)
         {
            API.player.removeMuYeZhanTitle();
         }
         var _loc2_:Character = API.characterHandler.getCharacter(param1);
         if(!_loc2_)
         {
            return;
         }
         _loc2_.removeMuYeZhanTitle();
      }
      
      public function requestEnterZhanChang() : void
      {
         if(this.passTime > 0)
         {
            API.ui.addNotice(LangUtil.get("MUYEBATTLE_TISHI"));
            return;
         }
         API.client.requestMuyeBattle_enter();
      }
      
      public function resize() : void
      {
         this._iconPasstmOver.x = API.stage.stageWidth - this._iconPasstmOver.width >> 1;
         this._iconPasstmOver.y = API.stage.stageHeight - this._iconPasstmOver.height >> 2;
      }
      
      public function receiveZhanChangWindowInfo(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         this.team1Num = param1;
         this.team2Num = param2;
         this.geRenJiFen = param3;
         this.team1JiFen = param4;
         this.team2JiFen = param5;
         API.ui.content.showMuYeZhangChangWindow(true);
      }
      
      public function getPlayerZhenYing(param1:int) : int
      {
         var _loc2_:MuYeBattlePlayerInfo = null;
         for each(_loc2_ in this.totalPlayerArr)
         {
            if(_loc2_.playerID == param1)
            {
               return _loc2_.team as int;
            }
         }
         return -1;
      }
      
      public function get famePoint() : int
      {
         return this._famePoint;
      }
      
      private function get muYeZhanDouWindow() : ZhanDouInfoWindow
      {
         if(API.ui.content.muYeZhanDouWindow)
         {
            return API.ui.content.muYeZhanDouWindow;
         }
         return null;
      }
      
      public function getSelfZhenYing() : int
      {
         var _loc1_:MuYeBattlePlayerInfo = null;
         for each(_loc1_ in this.totalPlayerArr)
         {
            if(_loc1_.playerID == API.dataCenter.stats.id)
            {
               return _loc1_.team as int;
            }
         }
         return -1;
      }
      
      public function onMuyeBattle_selfStatic(param1:int, param2:int, param3:int) : void
      {
         SelfZhanDouInfo.getInstance().killCnt = param1;
         SelfZhanDouInfo.getInstance().jifen = param2;
         this.updateZhanKuangView();
         if(param3 > 0)
         {
            this.setLianZhanShu(param3);
         }
         else
         {
            this.removeLianZhan();
         }
      }
      
      public function showMuYeBattleCountDown(param1:int) : void
      {
         this.syncTime(param1);
         API.player.player_showCopyEnterClock(0,param1,false,LangUtil.get("PVP_OVER_MUYEBATTLE_DAOJISHI"));
      }
      
      public function showMuYeDaZhanIcon(param1:int, param2:int) : void
      {
         this._passTime = param1;
         if(!this._curGrid)
         {
            this._curGrid = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_MUYE_BATTLE,null);
            if(this._curGrid)
            {
               this._curGrid.addEventListener(CueEventIcon.MUYE_BATTLE,this.onClickHandler,false,0,true);
               this._curGrid.addEventListener(CueEventIcon.TWEEN_ONCOMPLETE,this.tweenCompleteHandler,false,0,true);
            }
            setTimeout(this.removeCurGrid,param2 * 1000);
         }
      }
      
      private function tweenCompleteHandler(param1:CueEventIcon) : void
      {
         this._curGrid.removeEventListener(CueEventIcon.TWEEN_ONCOMPLETE,this.tweenCompleteHandler);
         this._iconPasstm = new CommonPassTimer("%1:%2:%3",LangUtil.get("MUYEBATTLE_ICON_DEAC"),true);
         this._iconPasstm.x = 0;
         this._iconPasstm.y = 45;
         this._iconPasstm.passTime = this._passTime;
         this._iconPasstm.start();
         this._iconPasstm.mouseChildren = this._iconPasstm.mouseEnabled = false;
         this._curGrid.addChild(this._iconPasstm);
      }
      
      private function setPlayerNameColor(param1:MuYeBattlePlayerInfo) : void
      {
         var _loc4_:Character = null;
         var _loc2_:uint = param1.team == 1 ? UIConfig.UI_YELLOW : UIConfig.UI_BLUE;
         var _loc3_:String = param1.team == MuYeDaZhanManager.TEAM_1 ? LangUtil.get("KUAFU3V3_HUANGDUI") : LangUtil.get("KUAFU3V3_LANDUI");
         if(param1.playerID == API.dataCenter.stats.id)
         {
            if(this.isInMuYeDaZhan)
            {
               API.player.setNameColor(_loc2_);
               API.player.setCharView(_loc3_);
            }
            else
            {
               API.player.resetNameColor();
               API.player.resetCharView();
            }
         }
         _loc4_ = API.characterHandler.getCharacter(param1.playerID);
         if(!_loc4_)
         {
            return;
         }
         if(this.isInMuYeDaZhan)
         {
            _loc4_.setNameColor(_loc2_);
            _loc4_.setCharView(_loc3_);
         }
         else
         {
            _loc4_.resetNameColor();
            _loc4_.resetCharView();
         }
      }
      
      public function hideUIview(param1:Boolean) : void
      {
         API.ui.content.questTrackerWindow.visible = !param1;
         API.ui.content.showMuYeZhanDouInfoWindow(param1);
         if(API.ui.content.troopHPPane)
         {
            API.ui.content.troopHPPane.visible = !param1;
         }
         if(!param1)
         {
            if(this.muYeZhanDouWindow)
            {
               this.muYeZhanDouWindow.quitZhanDou();
            }
            if(Boolean(this._iconPasstmOver) && Boolean(this._iconPasstmOver.parent))
            {
               this._iconPasstmOver.stop();
               this._iconPasstmOver.parent.removeChild(this._iconPasstmOver);
               this._iconPasstmOver = null;
            }
         }
      }
   }
}

