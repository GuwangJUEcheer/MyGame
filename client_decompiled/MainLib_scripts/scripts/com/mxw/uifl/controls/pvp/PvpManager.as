package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.chat.ChatMessage;
   import com.mxw.data.pk.BattleReportItem;
   import com.mxw.data.pk.PkAwardStat;
   import com.mxw.data.pk.PkCharInfo;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.controls.ShowShenQiPvpTime;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.uiManage.CueManage;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class PvpManager
   {
      
      public static const PVP_ENTER_LEVEL:int = 30;
      
      private static const MAX_ZHANBAO_COUNT:int = 5;
      
      private static const MENU_NAMES:Array = [LangUtil.get("TROOP_SHOW_CHAR_INFO_BTN")];
      
      public var isPking:Boolean;
      
      public var isOpen:Boolean = true;
      
      public var isCDTip:Boolean = true;
      
      public var awardLevel:int = -1;
      
      public var isTiaoZhan:Boolean;
      
      private var _menu:MPopupMenu;
      
      public var candidateList:Array;
      
      public var isAddCountTip:Boolean = true;
      
      private var _reportsList:Array;
      
      private var _pvpRemainSeconds:int;
      
      public var pkInfo:PkCharInfo;
      
      public var jingJiNotice:ChatMessage;
      
      public var pkLevel:int;
      
      public var awardStat:int;
      
      public var isTiaoZhanTip:Boolean = true;
      
      private var _recentReports:Array;
      
      public var pvpAppStartTime:Number;
      
      public function PvpManager()
      {
         super();
         this._reportsList = [];
      }
      
      public static function getInstance() : PvpManager
      {
         return InstanceManager.createSingletonInstance(PvpManager);
      }
      
      private function clickGridHandler(param1:CueEvent) : void
      {
         API.ui.content.setDOShow(UIConfig.PVP_ZHANBAO_WINDOW,true);
         var _loc2_:PvpZhanBaoWindow = API.ui.content.windowMap[UIConfig.PVP_ZHANBAO_WINDOW];
         _loc2_.setZhanBao(param1.data as BattleReportItem);
      }
      
      public function showPvpRankWindow() : void
      {
         API.ui.content.reverseDisplay(UIConfig.PVP_RANK_WINDOW);
         var _loc1_:PvpRankWindow = API.ui.content.windowMap[UIConfig.PVP_RANK_WINDOW];
         if(_loc1_)
         {
            API.client.PK_searchHeroPaiHang();
         }
      }
      
      public function onPk_showPaiHangPrize(param1:int, param2:int) : void
      {
         var _loc3_:String = CN.replaceString(LangUtil.get("PVP_PAIMING_PRIZE_TIP"),param1,param2);
         var _loc4_:FamillyPopUpWindow = FamillyPopUpWindow.popUpWindow(_loc3_,null,null,"",null,"",false);
         _loc4_.hideCancelButton();
      }
      
      public function onPk_panelInfo(param1:int, param2:Array, param3:Array, param4:PkCharInfo) : void
      {
         this.pvpAppStartTime = getTimer();
         this.pkLevel = param1;
         this.candidateList = param2;
         this.reportsList = param3;
         this.pkInfo = param4;
         var _loc5_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc5_)
         {
            _loc5_.onPk_panelInfo(param1,param2,this._reportsList,param4);
         }
      }
      
      public function onPk_showJueDouCountDown(param1:int, param2:Boolean) : void
      {
         if(param2)
         {
            API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("PVP_ENTER_JUEDOU_DAOJISHI"));
         }
         else
         {
            API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("PVP_OVER_JUEDOU_DAOJISHI"));
         }
      }
      
      private function callaterShowMenu() : void
      {
         API.ui.content.setDOShow2(this._menu,true);
      }
      
      public function onPk_updateAwardStat(param1:int, param2:int) : void
      {
         this.awardLevel = param1;
         this.awardStat = param2;
         if(param2 == PkAwardStat.NOT_AWARDED)
         {
            API.ui.content.smallMapWindow.smallMapButtonBox.showHaiPangPrizeButton(true);
         }
         else
         {
            API.ui.content.smallMapWindow.smallMapButtonBox.showHaiPangPrizeButton(false);
         }
      }
      
      public function getZhanBao(param1:BattleReportItem) : String
      {
         var _loc9_:String = null;
         if(!param1)
         {
            return "";
         }
         var _loc2_:String = "";
         var _loc3_:Number = Math.abs(BaseUtil.getLeftTime(param1.timeStamp));
         var _loc4_:int = _loc3_ / (60 * 60 * 24);
         var _loc5_:int = _loc3_ / (60 * 60);
         var _loc6_:int = _loc3_ / 60;
         var _loc7_:String = "";
         if(_loc4_ > 0)
         {
            if(_loc4_ < 2)
            {
               _loc2_ = LangUtil.get("COMMON_ZUOTIAN");
            }
            else
            {
               _loc2_ = _loc4_ + LangUtil.get("COMMON_TIAN") + LangUtil.get("PVP_ZHANBAO_TIAN");
            }
         }
         else if(_loc5_ > 0)
         {
            _loc2_ = _loc5_ + LangUtil.get("BIGUAN_WINDOW_HOUR") + LangUtil.get("PVP_ZHANBAO_TIAN");
         }
         else if(_loc6_ > 0)
         {
            _loc2_ = _loc6_ + LangUtil.get("BIGUAN_WINDOW_MINUTE") + LangUtil.get("PVP_ZHANBAO_TIAN");
            if(_loc6_ <= 5)
            {
               _loc7_ = "<font color=\'#00ff00\'>" + LangUtil.get("PVP_ZHANBAO") + "</font> ";
            }
         }
         else
         {
            _loc7_ = "<font color=\'#00ff00\'>" + LangUtil.get("PVP_ZHANBAO") + "</font> ";
            _loc2_ = int(_loc3_) + LangUtil.get("COMMON_MIAO") + LangUtil.get("PVP_ZHANBAO_TIAN");
         }
         var _loc8_:Boolean = param1.winnerId == API.dataCenter.stats.id;
         _loc7_ += "<font color=\'#ffffff\'>" + _loc2_ + "</font>";
         if(param1.challenger == API.dataCenter.stats.id)
         {
            _loc9_ = "<font color=\'#FF5498\'> " + (_loc8_ ? param1.loserName : param1.winnerName) + "</font>";
            _loc7_ += "<font color=\'#ffffff\'>" + CN.replaceString(LangUtil.get("PVP_TIAOZHAN_NI"),_loc9_) + "</font>";
         }
         else
         {
            _loc7_ += "<font color=\'#FF5498\'> " + (_loc8_ ? param1.loserName : param1.winnerName) + "</font>";
            _loc7_ = _loc7_ + ("<font color=\'#ffffff\'>" + LangUtil.get("PVP_ZHANBAO_NAME") + "</font>");
         }
         if(_loc8_)
         {
            _loc7_ += "<font color=\'#fff000\'>" + LangUtil.get("PVP_ZHANBAO_SUCCESS") + "</font>";
            if(param1.challenger == API.dataCenter.stats.id)
            {
               _loc7_ += "<font color=\'#ffffff\'>" + LangUtil.get("PVP_SHENGJI") + param1.resultPkLevel + "</font>";
            }
            else
            {
               _loc7_ += "<font color=\'#ffffff\'>" + LangUtil.get("PVP_ZHANBAO_BUBIAN") + "</font>";
            }
         }
         else
         {
            _loc7_ += "<font color=\'#00ff00\'>" + LangUtil.get("PVP_ZHANBAO_FAIL") + "</font>";
            if(param1.challenger == API.dataCenter.stats.id)
            {
               _loc7_ += "<font color=\'#ffffff\'>" + LangUtil.get("PVP_ZHANBAO_BUBIAN") + "</font>";
            }
            else
            {
               _loc7_ += "<font color=\'#ffffff\'>" + LangUtil.get("PVP_ZHANBAO_JIANGDI") + param1.resultPkLevel + "</font>";
            }
         }
         return _loc7_;
      }
      
      private function onStartPk() : void
      {
         API.ui.content.closeWindowOnEnterBattle();
         API.ui.content.setDOShow(UIConfig.PVP_WINDOW,false);
         API.ui.content.setDOShow(UIConfig.PVP_RANK_WINDOW,false);
         API.ui.content.showLeftCountDownView(this._pvpRemainSeconds,ShowShenQiPvpTime.PVP_TYPE);
         API.petHandler.showMyPet(false);
      }
      
      public function on_muyevsxiao_prizePopup(param1:int, param2:int) : void
      {
         API.ui.content.setDOShow(UIConfig.MUVSXIAORESULTWINDOW,true);
         var _loc3_:MuVsXiaoResultWindow = API.ui.content.windowMap[UIConfig.MUVSXIAORESULTWINDOW];
         _loc3_.on_muyevsxiao_prizePopup(param1,param2);
      }
      
      private function cickMenuItemHandler(param1:MPopupMenuEvent) : void
      {
         var _loc2_:BattleReportItem = BattleReportItem(param1.object);
         switch(param1.index)
         {
            case 0:
               if(_loc2_.winnerId == API.dataCenter.stats.id)
               {
                  API.ui.clickCharacter(_loc2_.loserId);
               }
               else
               {
                  API.ui.clickCharacter(_loc2_.winnerId);
               }
               break;
            case 1:
            case 2:
         }
      }
      
      public function onPk_updateBattleReports(param1:Array) : void
      {
         this.reportsList = param1;
         var _loc2_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc2_)
         {
            _loc2_.onPk_updateBattleReports(this._reportsList);
         }
      }
      
      public function onPk_showBattleRemainTime(param1:int) : void
      {
         this._pvpRemainSeconds = param1;
      }
      
      private function addReport(param1:BattleReportItem) : void
      {
         var _loc2_:int = int(this._reportsList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(param1.timeStamp == BattleReportItem(this._reportsList[_loc3_]).timeStamp)
            {
               this._reportsList[_loc3_] = param1;
               return;
            }
            _loc3_++;
         }
         this._reportsList.push(param1);
      }
      
      public function onPk_showZhongRenBattleCountDown(param1:int) : void
      {
         API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("PVP_OVER_ZHONGRENKAOSHI_DAOJISHI"));
      }
      
      public function onPk_showBattleCountDown(param1:int) : void
      {
         API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("PVP_ENTER_JINGJICHANG_DAOJISHI"));
      }
      
      public function updateJingJiNotice(param1:ChatMessage) : void
      {
         var _loc2_:PvpWindow = null;
         if(param1)
         {
            this.jingJiNotice = param1;
            _loc2_ = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
            if(_loc2_)
            {
               _loc2_.updateJingJiNotice(param1);
            }
         }
      }
      
      private function onEndPk() : void
      {
         API.ui.content.onExiteBattle();
         API.petHandler.showMyPet(true);
      }
      
      public function onPk_showHeroList(param1:Array) : void
      {
         var _loc2_:PvpRankWindow = API.ui.content.windowMap[UIConfig.PVP_RANK_WINDOW];
         if(_loc2_)
         {
            _loc2_.setData(param1);
         }
      }
      
      public function showPvpWindow() : void
      {
         API.ui.content.reverseDisplay(UIConfig.PVP_WINDOW);
         var _loc1_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc1_)
         {
            _loc1_.initView();
            _loc1_.updateJingJiNotice(this.jingJiNotice);
         }
      }
      
      public function on_muyevsxiao_prizeResult(param1:int) : void
      {
         if(param1 == 1)
         {
            API.ui.addNotice(LangUtil.get("MUVSXIAO_LINGQU_SUCCESS"));
         }
         else
         {
            API.ui.addNotice(LangUtil.get("MUVSXIAO_LINGQU_FAIL"));
         }
      }
      
      public function onPk_challengedReport(param1:BattleReportItem) : void
      {
         var _loc5_:CueGird = null;
         this.addReport(param1);
         this.sortReport();
         var _loc2_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc2_)
         {
            _loc2_.onPk_updateBattleReports(this._reportsList);
         }
         if(!this._recentReports)
         {
            this._recentReports = new Array();
         }
         var _loc3_:int = int(this._recentReports.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(BattleReportItem(this._recentReports[_loc4_].data).timeStamp == param1.timeStamp)
            {
               return;
            }
            _loc4_++;
         }
         if(this._recentReports.length > 3)
         {
            _loc5_ = this._recentReports.shift();
            CueManage.getInstance().delMsg(_loc5_.id);
         }
         _loc5_ = CueManage.getInstance().addMsg(CueGird.TYPE_ZHANBAO,param1);
         this._recentReports.push(_loc5_);
         _loc5_.addEventListener(CueEvent.PVP_ZHANBAO,this.clickGridHandler,false,0,true);
      }
      
      public function onPk_updateCandidates(param1:Array) : void
      {
         this.candidateList = param1;
         var _loc2_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc2_)
         {
            _loc2_.onPk_updateCandidates(param1);
         }
      }
      
      public function showMenu(param1:Point, param2:Object) : void
      {
         if(!this._menu)
         {
            this._menu = new MPopupMenu(MENU_NAMES);
            this._menu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.cickMenuItemHandler,false,0,true);
         }
         this._menu.setData(param2);
         this._menu.x = param1.x + 10;
         this._menu.y = param1.y + 10;
         CallaterManager.callater(this.callaterShowMenu);
      }
      
      public function onEnterMap(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pk,"common");
         if(_loc2_)
         {
            _loc3_ = int(_loc2_.mapid);
            if(param1 == _loc3_ && !this.isPking)
            {
               this.isPking = true;
               this.onStartPk();
               return;
            }
            if(param1 != _loc3_ && this.isPking)
            {
               this.isPking = false;
               this.onEndPk();
               return;
            }
         }
      }
      
      public function onPk_updatePkInfo(param1:PkCharInfo) : void
      {
         this.pvpAppStartTime = getTimer();
         this.pkInfo = param1;
         var _loc2_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc2_)
         {
            _loc2_.onPk_updatePkInfo(param1);
         }
      }
      
      private function sortReport() : void
      {
         this._reportsList.sortOn("timeStamp",Array.NUMERIC | Array.DESCENDING);
         if(this._reportsList.length > MAX_ZHANBAO_COUNT)
         {
            this._reportsList = this._reportsList.slice(0,MAX_ZHANBAO_COUNT);
         }
      }
      
      public function onPk_showBattlePrize(param1:Boolean, param2:int) : void
      {
         API.ui.content.setDOShow(UIConfig.PVP_RESULT_WINDOW,true);
         var _loc3_:PvpResultWindow = API.ui.content.windowMap[UIConfig.PVP_RESULT_WINDOW];
         _loc3_.onResult(param1,param2);
      }
      
      public function set reportsList(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(!param1)
         {
            return;
         }
         if(!this._reportsList || this._reportsList.length == 0)
         {
            this._reportsList = param1;
         }
         else
         {
            _loc2_ = int(param1.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               this.addReport(param1[_loc3_]);
               _loc3_++;
            }
         }
         this.sortReport();
      }
      
      public function onPk_updatePkLevel(param1:int) : void
      {
         this.pkLevel = param1;
         var _loc2_:PvpWindow = API.ui.content.windowMap[UIConfig.PVP_WINDOW];
         if(_loc2_)
         {
            _loc2_.onPk_updatePkLevel(param1);
         }
      }
      
      public function get reportsList() : Array
      {
         return this._reportsList;
      }
   }
}

