package com.mxw.uifl.controls.juedou
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.TimerManager;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.world.handlers.PVPHandler;
   import com.mxw.skills.effects.num.ColorNumber;
   import com.mxw.uifl.UIMain2;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.acticon.CueGirdIcon;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.controls.pvp.PvpManager;
   import com.mxw.uifl.events.CueEventIcon;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.utils.setTimeout;
   
   public class JueDouManager
   {
      
      private static const LEVEL:int = 45;
      
      public var rankIndex:int = -1;
      
      public var score:int;
      
      public var beginTime:int;
      
      private var _uiMain2:UIMain2;
      
      public var isJueDonIng:Boolean;
      
      private var _pvpMode:int;
      
      public var match:Boolean;
      
      public var endTime:int;
      
      private var _prizeList:Array;
      
      private var _resulePanel:ResultPanel;
      
      public var continuousWinCnt:int;
      
      public var maxContinuousWinCnt:int;
      
      public var maxContinuousWinToday:int;
      
      private var _curGrid:CueGirdIcon;
      
      public var jueDouStat:Array;
      
      public var winCnt:int;
      
      public var pkCnt:int;
      
      private var cn:ColorNumber;
      
      public var second:int;
      
      private var _protectTime:int;
      
      public var jueDouBuffArr:Array = [];
      
      public function JueDouManager()
      {
         super();
      }
      
      public static function getInstance() : JueDouManager
      {
         return InstanceManager.createSingletonInstance(JueDouManager);
      }
      
      public function onLocalPk_beginCountDown(param1:int) : void
      {
         this.isJueDonIng = true;
         this._uiMain2.setDOShow(UIConfig.JUEDOU_WINDOW,false);
         PvpManager.getInstance().onPk_showJueDouCountDown(param1,true);
         setTimeout(this.setMapButtonBoxVisible,param1 * 1000,!this.isJueDonIng);
      }
      
      private function removeCurGrid() : void
      {
         if(this._curGrid)
         {
            this._curGrid.destroy();
            this._curGrid = null;
         }
      }
      
      public function requestGainPrize(param1:int) : void
      {
         API.client.requestGainPrize(param1);
      }
      
      public function requestRegisterPk() : void
      {
         API.client.requestRegisterPk();
      }
      
      public function removeJueDouBuff() : void
      {
         var _loc1_:int = 0;
         for each(_loc1_ in this.jueDouBuffArr)
         {
            API.ui.content.buffPanel.removeBuff(_loc1_);
         }
      }
      
      private function requestSearchStat() : void
      {
         API.client.requestSearchStat();
      }
      
      public function onLocalPk_endCountDown(param1:int) : void
      {
         this.isJueDonIng = false;
         PvpManager.getInstance().onPk_showJueDouCountDown(param1,false);
         setTimeout(this.setMapButtonBoxVisible,param1 * 1000,!this.isJueDonIng);
      }
      
      public function isLingQu(param1:int) : Boolean
      {
         var _loc2_:Boolean = false;
         if(this._prizeList.indexOf(param1) != -1)
         {
            _loc2_ = true;
         }
         return _loc2_;
      }
      
      public function resizePosition() : void
      {
         if(this._resulePanel)
         {
            this._resulePanel.x = (Config.STAGE_WIDTH - this._resulePanel.width) / 2;
            this._resulePanel.y = (Config.STAGE_HEIGHT - this._resulePanel.height) / 2;
         }
         if(this.cn)
         {
            this.cn.x = (Config.STAGE_WIDTH - this.cn.width) / 2;
            this.cn.y = (Config.STAGE_HEIGHT - this.cn.height) / 2;
         }
      }
      
      public function requestRemoveMatch() : void
      {
         API.client.requestRemoveMatch();
      }
      
      private function onClickHandler(param1:CueEventIcon) : void
      {
         if(this.isJueDonIng)
         {
            API.ui.addNotice(LangUtil.get("JUEDOU_MATCH_INT"));
            return;
         }
         if(this._curGrid)
         {
            this._curGrid.removeFlash();
         }
         this.requestSearchStat();
      }
      
      public function onLocalPk_startPk(param1:int, param2:int, param3:int) : void
      {
         this._protectTime = param1;
         param2 = param2 > 5 ? 5 : param2;
         param3 = param3 > 5 ? 5 : param3;
         if(param2 > 0)
         {
            this.addJueDouBuff(param2,"Win");
         }
         else
         {
            this.removeJueDouBuff();
         }
         if(param3 > 0)
         {
            this.addJueDouBuff(param3,"Lose");
         }
         else
         {
            this.removeJueDouBuff();
         }
         TimerManager.getInstance().add(this.timerHandler);
      }
      
      private function setMapButtonBoxVisible(param1:Boolean) : void
      {
         API.ui.content.smallMapWindow.setMapButtonBoxVisible(param1);
      }
      
      private function setZhenYing(param1:Boolean) : void
      {
         if(param1)
         {
            this._pvpMode = API.pvpHandler.pvpMode;
            API.pvpHandler.pvpMode = PVPHandler.PVP_NONE;
            API.client.requestOpenPvp_changeMode(PVPHandler.PVP_NONE);
         }
         else
         {
            API.pvpHandler.pvpMode = this._pvpMode;
            API.client.requestOpenPvp_changeMode(this._pvpMode);
         }
      }
      
      public function onLocalPk_status(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Array, param7:int, param8:int, param9:int, param10:int) : void
      {
         this._prizeList = param6;
         this.pkCnt = param1;
         this.winCnt = param2;
         this.continuousWinCnt = param3;
         this.maxContinuousWinCnt = param5;
         this.maxContinuousWinToday = param10;
         this.score = param9;
         this.beginTime = param7;
         this.endTime = param8;
         this.jueDouStat = [param1,param2,param2,param2,param2,param2,param10,param10];
         this._uiMain2 = API.ui.content;
         var _loc11_:JueDouWindow = this._uiMain2.windowMap[UIConfig.JUEDOU_WINDOW];
         if(_loc11_)
         {
            _loc11_.updataView();
         }
         else
         {
            this._uiMain2.setDOShow(UIConfig.JUEDOU_WINDOW,true);
         }
      }
      
      private function timerHandler() : void
      {
         if(this.cn)
         {
            this.cn.filters = [];
            API.ui.content.removeChild(this.cn);
            this.cn = null;
         }
         this.cn = new ColorNumber(this._protectTime,ColorNumber.NoBlue0);
         this.cn.scaleX = this.cn.scaleY = 2;
         API.ui.content.addChild(this.cn);
         this.cn.x = (Config.STAGE_WIDTH - this.cn.width) / 2;
         this.cn.y = (Config.STAGE_HEIGHT - this.cn.height) / 2;
         this.cn.filters = [StyleUtil.getHueFilter(-61.6)];
         if(this._protectTime <= 0)
         {
            TimerManager.getInstance().remove(this.timerHandler);
            API.ui.content.removeChild(this.cn);
            this.cn = null;
            this.setZhenYing(true);
         }
         --this._protectTime;
      }
      
      public function onLocalPk_shutDown(param1:int) : void
      {
         if(param1 < 0 || API.dataCenter.stats.level < LEVEL)
         {
            return;
         }
         this.second = param1;
         if(!this._curGrid)
         {
            this._curGrid = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_JUEDOU_ICON,null);
            this._curGrid.visible = !SwitchController.JUEDOU_OFF;
            if(this._curGrid)
            {
               this._curGrid.addEventListener(CueEventIcon.JUEDOU_ICON,this.onClickHandler,false,0,true);
            }
            setTimeout(this.removeCurGrid,param1 * 1000);
         }
      }
      
      public function onLocalPk_matchStat(param1:Boolean) : void
      {
         this.match = param1;
      }
      
      private function addJueDouBuff(param1:int, param2:String) : void
      {
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         var _loc4_:String = "Pk" + param2 + param1.toString();
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc3_,_loc4_);
         if(_loc5_)
         {
            if(param2 == "Win")
            {
               _loc6_ = param1 + 910;
            }
            else
            {
               _loc6_ = param1 + 920;
            }
            this.jueDouBuffArr.push(_loc6_);
            _loc7_ = ObjectAccessor.getFromObject(_loc5_,"buffName") || "";
            _loc8_ = ObjectAccessor.getFromObject(_loc5_,"buffDesc") || "";
            _loc9_ = PicTool.getJueDouIcon(_loc4_);
            _loc10_ = {
               "skillId":_loc6_,
               "name":_loc7_,
               "remainTime":21000000001,
               "totalTime":21000000001,
               "desc":_loc8_,
               "icon":_loc9_,
               "pos":0
            };
            API.ui.content.buffPanel.addBuff(_loc10_);
         }
      }
      
      public function isJueDouZhong() : Boolean
      {
         if(this.isJueDonIng)
         {
            API.ui.addNotice(LangUtil.get("JUEDOU_MATCH_INT"));
         }
         return this.isJueDonIng;
      }
      
      public function onLocalPk_result(param1:Boolean, param2:int, param3:int) : void
      {
         if(Boolean(this._resulePanel) && Boolean(this._resulePanel.parent))
         {
            this._resulePanel.destroy();
            this._resulePanel.parent.removeChild(this._resulePanel);
            this._resulePanel = null;
         }
         this._resulePanel = new ResultPanel();
         this._resulePanel.x = (Config.STAGE_WIDTH - this._resulePanel.width) / 2;
         this._resulePanel.y = (Config.STAGE_HEIGHT - this._resulePanel.height) / 2;
         API.ui.content.addChild(this._resulePanel);
         this._resulePanel.updateView(param1,param2,param3);
         this.setZhenYing(false);
      }
   }
}

