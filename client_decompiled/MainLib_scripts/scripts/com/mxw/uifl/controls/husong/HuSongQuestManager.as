package com.mxw.uifl.controls.husong
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.map.Map;
   import com.mxw.roles.Character;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.controls.BuffPane;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.controls.acticon.CueGirdIcon;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.events.CueEventIcon;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.BasicQuestInfoData;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import com.mxw.uifl.uiManage.CueManage;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class HuSongQuestManager
   {
      
      private static const HuSongMinLevel:int = 30;
      
      public static const MAXSTART:int = 4;
      
      private var _endNpcid:int;
      
      private var _huSongCurGrid:CueGirdIcon;
      
      public var isDoubleTime:Boolean;
      
      public var freeRefurbishCnt:int;
      
      public var husongTime:int;
      
      public var isInHuSong:Boolean;
      
      private var helpCharid:int;
      
      public var clickRefushBtn:Boolean;
      
      public var realExp:int;
      
      private var huIcon:ProgramButton;
      
      private var _huSongQuestCnt:int;
      
      public var curAddHp:int;
      
      public var refresh_count:int;
      
      public var showRefreshWindow:Boolean = false;
      
      private var familyCurGrid:CueGird;
      
      public var refreshCash:int;
      
      public var curQuestExp:int;
      
      private var prizeCardSp:PrizeCardSprite;
      
      public var richDegree:int;
      
      private var _oldRichDegree:int;
      
      public var curQuestZq:int;
      
      private var helpIcon:ProgramButton;
      
      private var _huSongQuestLoopCnt:int;
      
      private var _timeId:int;
      
      private var _quest:BasicQuestInfoData;
      
      public var showRefreshQuestWindow:Boolean = true;
      
      public var realZq:int;
      
      private var _isClickQuickBack:Boolean;
      
      public function HuSongQuestManager()
      {
         super();
         var _loc1_:Object = ImgUtil.getImg(ImgType.Mixin,"info");
         this.refreshCash = ObjectAccessor.getFromObject(_loc1_,["refresh_cash"]);
      }
      
      public static function getInstance() : HuSongQuestManager
      {
         return InstanceManager.createSingletonInstance(HuSongQuestManager);
      }
      
      private function removeCurGrid() : void
      {
         this.isDoubleTime = false;
         if(this._huSongCurGrid)
         {
            this._huSongCurGrid.destroy();
         }
      }
      
      public function showHuSongQuestWindowNow(param1:Boolean) : void
      {
         API.ui.content.showHuSongQuestWindow(param1);
         if(API.ui.content.huSongQuestWindow)
         {
            API.ui.content.huSongQuestWindow.updateview(this.richDegree);
         }
      }
      
      public function isCanStartQuest() : Boolean
      {
         var _loc1_:Boolean = true;
         if(API.dataCenter.stats.level < HuSongMinLevel)
         {
            _loc1_ = false;
            API.ui.addNotice(LangUtil.get("HUSONG_ENBLE_TIP_1"));
         }
         if(this._huSongQuestLoopCnt > this._huSongQuestCnt)
         {
            _loc1_ = false;
            API.ui.addNotice(LangUtil.get("HUSONG_ENBLE_TIP_2"));
         }
         return _loc1_;
      }
      
      public function showflamllyHelp() : void
      {
         var _loc1_:String = LangUtil.get("HUSONG_FAMILLY_HELP_TXT");
         this.showPopUpWindow(_loc1_,true,"help");
      }
      
      public function receiveDoubleHuSongStart(param1:int) : void
      {
         if(!this._huSongCurGrid)
         {
            this.isDoubleTime = true;
            this._huSongCurGrid = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_HUSONG_ICON,null);
            if(this._huSongCurGrid)
            {
               this._huSongCurGrid.addEventListener(CueEventIcon.HUSONG_ICON,this.huSongIconHandler,false,0,true);
            }
            setTimeout(this.removeCurGrid,param1 * 1000);
         }
      }
      
      public function requestRefurbishLevel() : void
      {
         if(this.isCanRefushQuest() == false)
         {
            return;
         }
         this.sendCmd();
      }
      
      public function receiveFanPaiResult(param1:int) : void
      {
         this.realExp = this.curQuestExp * param1;
         this.realZq = this.curQuestZq * param1;
         if(this.prizeCardSp)
         {
            this.prizeCardSp.updateCardValue();
         }
      }
      
      public function receiveOtherHuSong(param1:int, param2:int) : void
      {
         if(param1 == API.dataCenter.stats.id)
         {
            return;
         }
         var _loc3_:Character = API.characterHandler.getCharacter(param1);
         if(!_loc3_)
         {
            return;
         }
         _loc3_.setHuSongIcon(param2 - 1);
      }
      
      private function gotoQuestPoint() : void
      {
         var _loc1_:Array = null;
         if(this.quest)
         {
            _loc1_ = this.quest.getQuestPoint();
            if(_loc1_ != null)
            {
               API.ui.qusetClickText(_loc1_[0],_loc1_[1],_loc1_[2]);
            }
         }
         else if(this._endNpcid > 0)
         {
            API.ui.qusetClickText(3,this._endNpcid,0);
         }
      }
      
      private function addFamillyHelpIcon() : void
      {
         TraceUtil.debugTrace("hasFamilly : " + FamillyManager.getInstance().hasFamilly + "-isDoubleTime:" + this.isDoubleTime);
         if(FamillyManager.getInstance().hasFamilly && this.isDoubleTime)
         {
            TraceUtil.debugTrace("helpIcon ");
            this.helpIcon = new ProgramButton();
            this.helpIcon.style = {"upSkin":"UISwf_HuSongIcon_Help"};
            API.ui.content.addChild(this.helpIcon);
            this.helpIcon.x = this.huIcon.x - 45;
            this.helpIcon.y = this.huIcon.y;
            this.helpIcon.addEventListener(MouseEvent.CLICK,this.helpHandler,false,0,true);
            TraceUtil.debugTrace("helpIcon end");
         }
      }
      
      private function sendCmd() : void
      {
         API.client.requestMixin_fefresh(0);
      }
      
      public function showHuSongQuestWindow(param1:int, param2:int) : void
      {
         this._huSongQuestLoopCnt = param1;
         this._huSongQuestCnt = param2;
         this.requestMinxin_update();
         this.showHuSongQuestWindowNow(true);
      }
      
      public function addBuff(param1:int) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(param1 == 1)
         {
            _loc2_ = new UISwfMovieClipAgent("UISwf_HuSongIcon_Buff",true).mcIgnoreLoading;
            _loc3_ = 20 * 60;
            _loc4_ = {
               "type":BuffPane.TYPE_SKILL,
               "skillId":-9999,
               "name":LangUtil.get("HUSONG_BUFF_TITLE"),
               "remainTime":_loc3_,
               "totalTime":_loc3_,
               "desc":LangUtil.get("HUSONG_BUFF_DESC"),
               "icon":_loc2_,
               "pos":0
            };
            API.ui.content.buffPanel.autoRemove = true;
            API.ui.content.buffPanel.addBuff(_loc4_);
         }
         else
         {
            API.ui.content.buffPanel.removeBuff(-9999);
         }
      }
      
      public function enblePve() : Boolean
      {
         if(this.isInHuSong)
         {
            API.ui.addNotice(LangUtil.get("HUSONG_ENBLE_TXT"));
         }
         return this.isInHuSong;
      }
      
      private function huSongHandler(param1:MouseEvent) : void
      {
         this.showHuSongQuestWindowNow(true);
      }
      
      private function requestFamillyToHelp() : void
      {
         API.client.requestMixin_answerHelp(this.helpCharid);
      }
      
      private function showPopUpWindow(param1:String, param2:Boolean, param3:Object = null, param4:Boolean = true) : void
      {
         var _loc5_:FamillyPopUpWindow = FamillyPopUpWindow.popUpWindow(param1,param3,this.popOkHanlder,CN.COMMON_OK,null,CN.COMMON_CANCEL,param4);
         _loc5_.windowWidth = 200;
         if(param2 == false)
         {
            _loc5_.windowWidth = 400;
            _loc5_.hideCancelButton();
         }
      }
      
      public function requestFanPaiResult() : void
      {
         API.client.requestMinxin_getGain();
      }
      
      public function gotoStartQuestNpcPoint() : void
      {
         var _loc1_:Array = null;
         var _loc2_:QuestInfoData = null;
         clearTimeout(this._timeId);
         if(this.quest)
         {
            _loc1_ = [3,this.quest.npcId,0];
            API.ui.qusetClickText(_loc1_[0],_loc1_[1],_loc1_[2]);
         }
         else
         {
            _loc2_ = QuestDataManager.getInstance().findHuSongQuest();
            if(_loc2_)
            {
               _loc1_ = [3,_loc2_.npcId,0];
               API.ui.qusetClickText(_loc1_[0],_loc1_[1],_loc1_[2]);
            }
            else
            {
               API.ui.addNotice(LangUtil.get("HUSONG_ENBLE_TIP_2"));
            }
         }
      }
      
      public function receiveQuestResult(param1:int, param2:int, param3:String, param4:String) : void
      {
         this.huSongQuestOver();
         var _loc5_:String = "";
         if(param4 != "")
         {
            if(param3 == "")
            {
               _loc5_ = LangUtil.get("HUSONG_FAIL_TISHI_TXT_3");
               _loc5_ = CN.replaceString(_loc5_,param4,param1,param2);
            }
            else
            {
               _loc5_ = LangUtil.get("HUSONG_FAIL_TISHI_TXT");
               _loc5_ = CN.replaceString(_loc5_,param3,param4,param1,param2);
            }
         }
         else
         {
            _loc5_ = LangUtil.get("HUSONG_FAIL_TISHI_TXT_2");
            _loc5_ = CN.replaceString(_loc5_,param1,param2);
         }
         this.showPopUpWindow(_loc5_,false);
      }
      
      private function requestMoveToNpcMap() : void
      {
         var _loc1_:int = 0;
         if(this.quest)
         {
            if(API.dataCenter.isBagExistItem(16000010) > 0)
            {
               this._isClickQuickBack = true;
            }
            _loc1_ = StringTool.getNpcLocation(this.quest.npcId);
            API.client.requestMoveToNpcMap(this.quest.npcId,_loc1_);
         }
      }
      
      public function onTransferSuccess() : void
      {
         var _loc2_:int = 0;
         var _loc1_:int = Map.getInstance().data.id;
         if(this.quest)
         {
            _loc2_ = StringTool.getNpcLocation(this.quest.npcId);
         }
         if(this._isClickQuickBack && _loc1_ == _loc2_)
         {
            this._timeId = setTimeout(this.gotoStartQuestNpcPoint,2000);
         }
         this._isClickQuickBack = false;
      }
      
      public function requestMinxin_complete() : void
      {
         API.client.requestMinxin_complete();
      }
      
      public function huSongQuestOver() : void
      {
         this.isInHuSong = false;
         API.player.removeHuSongIcon();
         this.removeHuSongIcon();
         this.addBuff(0);
         this.showHuSongQuestWindowNow(false);
      }
      
      private function familyHelpHandler(param1:CueEvent) : void
      {
         var _loc2_:String = LangUtil.get("HUSONG_FAMILY_ZHIYUAN");
         this.showPopUpWindow(_loc2_,true,"familyhelp");
      }
      
      private function helpHandler(param1:MouseEvent) : void
      {
         this.showflamllyHelp();
      }
      
      public function isMaxStart() : Boolean
      {
         if(MAXSTART == this.richDegree)
         {
            return true;
         }
         return false;
      }
      
      public function set quest(param1:BasicQuestInfoData) : void
      {
         this._quest = param1;
      }
      
      public function daJieChengGong(param1:int, param2:int, param3:String, param4:String, param5:int) : void
      {
         var _loc6_:String = "";
         if(param5 > 3)
         {
            _loc6_ = LangUtil.get("HUSONG_DAJIE_CNT_OVER");
         }
         else if(param3 == "")
         {
            _loc6_ = LangUtil.get("HUSONG_DAJIE_SUC_TXT_1");
            _loc6_ = CN.replaceString(_loc6_,param4,param1,param2,param5,3);
         }
         else
         {
            _loc6_ = LangUtil.get("HUSONG_DAJIE_SUC_TXT");
            _loc6_ = CN.replaceString(_loc6_,param3,param4,param1,param2,param5,3);
         }
         this.showPopUpWindow(_loc6_,false,null,false);
      }
      
      public function startHuSong() : void
      {
         if(this.isCanStartQuest() == false)
         {
            return;
         }
         if(this.isInHuSong)
         {
            TraceUtil.debugTrace("护送点击自动寻路");
            this.showHuSongQuestWindowNow(false);
            this.gotoQuestPoint();
            TraceUtil.debugTrace("护送开始寻路");
         }
         else
         {
            TraceUtil.debugTrace("请求开始护送任务requestMinxin_start");
            API.client.requestMinxin_start();
            TraceUtil.debugTrace("请求开始护送任务requestMinxin_start 结束");
         }
      }
      
      public function receiveFamillyHelp(param1:int, param2:String) : void
      {
         if(param1 == API.dataCenter.stats.id || this.isInHuSong)
         {
            return;
         }
         this.helpCharid = param1;
         if(!this.familyCurGrid)
         {
            this.familyCurGrid = CueManage.getInstance().addMsg(CueGird.TYPE_HUSONG_FAMILY_HELP,null);
            if(this.familyCurGrid)
            {
               this.familyCurGrid.addEventListener(CueEvent.HUSONG_FAMILY_HELP,this.familyHelpHandler,false,0,true);
            }
         }
      }
      
      public function receiveRefurbishLevel(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this._oldRichDegree = this.richDegree;
         this._endNpcid = param1["npcid"];
         this.richDegree = param1["color"] - 1;
         this.curAddHp = param1["add_hp"];
         this.husongTime = param1["time_limit"];
         this.refresh_count = param1["refresh_count"];
         this.freeRefurbishCnt = param1["total_free_count"];
         this._huSongQuestCnt = param1["total_quest_count"];
         this.curQuestExp = param1["exp"];
         this.curQuestZq = param1["zq"];
         if(API.ui.content.huSongQuestWindow)
         {
            API.ui.content.huSongQuestWindow.updateview(this.richDegree);
            if(this.clickRefushBtn)
            {
               this.clickRefushBtn = false;
               if(this.richDegree > this._oldRichDegree)
               {
                  API.ui.addNotice(LangUtil.get("HUSONG_SHUAXIN_TXT"));
               }
               else
               {
                  API.ui.addNotice(LangUtil.get("HUSONG_SHUAXIN_TXT_1"));
               }
               API.ui.content.huSongQuestWindow.autoRefurbish();
            }
         }
      }
      
      private function requestMinxin_update() : void
      {
         API.client.requestMinxin_update();
      }
      
      private function requestFlamllyHelp() : void
      {
         API.client.requestMixin_askBanghuiHelp();
      }
      
      public function showHuSongNoticeWindow() : void
      {
         API.ui.content.showHuSongNoticeWindow();
      }
      
      public function get quest() : BasicQuestInfoData
      {
         return this._quest;
      }
      
      public function isCanRefushQuest() : Boolean
      {
         var _loc2_:String = null;
         var _loc1_:Boolean = true;
         if(this.isInHuSong)
         {
            _loc1_ = false;
         }
         if(this.freeRefurbishCnt - this.refresh_count <= 0)
         {
            if(API.dataCenter.cashMoney + API.dataCenter.bandMoney < this.refreshCash)
            {
               _loc1_ = false;
               API.ui.addNotice(LangUtil.get("HUSONG_ENBLE_TIP_3"));
            }
            else
            {
               this.showRefreshWindow = true;
               if(this.showRefreshQuestWindow)
               {
                  _loc1_ = false;
                  _loc2_ = CN.replaceString(LangUtil.get("HUSONG_REFRESH_CASH_TIP"),this.refreshCash);
                  MDialog.showCheckBoxDialog(_loc2_,false,this.sureToTiSheng,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
               }
               else
               {
                  _loc1_ = false;
                  this.sureToTiSheng(true);
               }
            }
         }
         if(this._huSongQuestLoopCnt > this._huSongQuestCnt)
         {
            _loc1_ = false;
            API.ui.addNotice(LangUtil.get("HUSONG_ENBLE_TIP_2"));
         }
         if(this.isMaxStart())
         {
            _loc1_ = false;
            API.ui.addNotice(LangUtil.get("HUSONG_REFUSH_TIP_1"));
         }
         return _loc1_;
      }
      
      private function addHuSongIcon() : void
      {
         TraceUtil.debugTrace("删除");
         this.removeHuSongIcon();
         TraceUtil.debugTrace("添加huIcon ");
         this.huIcon = new ProgramButton();
         this.huIcon.style = {"upSkin":"UISwf_HuSongIcon_BaoHu"};
         API.ui.content.addChild(this.huIcon);
         this.huIcon.addEventListener(MouseEvent.CLICK,this.huSongHandler,false,0,true);
         this.addFamillyHelpIcon();
         this.resizePosition();
      }
      
      private function popOkHanlder(param1:Object) : void
      {
         if(param1 == "help")
         {
            this.requestFlamllyHelp();
         }
         if(param1 == "complete")
         {
            this.requestMoveToNpcMap();
         }
         if(param1 == "familyhelp")
         {
            this.requestFamillyToHelp();
         }
      }
      
      private function huSongIconHandler(param1:CueEventIcon) : void
      {
         this._huSongCurGrid.removeFlash();
         this.showHuSongNoticeWindow();
      }
      
      public function startHuSongNow() : void
      {
         TraceUtil.debugTrace("护送任务开始 isInHuSong ",this.isInHuSong);
         if(!this.isInHuSong)
         {
            this.isInHuSong = true;
            TraceUtil.debugTrace("增加头顶图标 isInHuSong ",this.isInHuSong);
            API.player.setHuSongIcon(this.richDegree);
            TraceUtil.debugTrace("增加头顶图标ok isInHuSong ",this.isInHuSong);
            this.addHuSongIcon();
            TraceUtil.debugTrace("增加护字图标ok isInHuSong ",this.isInHuSong);
         }
         TraceUtil.debugTrace("开始关闭护送窗口 isInHuSong ",this.isInHuSong);
         this.showHuSongQuestWindowNow(false);
         TraceUtil.debugTrace("关闭护送窗口ok isInHuSong ",this.isInHuSong);
         this.gotoQuestPoint();
      }
      
      private function sureToTiSheng(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.showRefreshWindow = false;
         this.showRefreshQuestWindow = !param1;
         this.sendCmd();
      }
      
      public function huSongQuestcomplete() : void
      {
         this.huSongQuestOver();
         var _loc1_:String = LangUtil.get("HUSONG_COMPLETE_TXT");
         this.showPopUpWindow(_loc1_,true,"complete",false);
         if(Boolean(this.prizeCardSp) && Boolean(this.prizeCardSp.parent))
         {
            this.prizeCardSp.parent.removeChild(this.prizeCardSp);
            this.prizeCardSp = null;
         }
         this.prizeCardSp = new PrizeCardSprite();
         API.ui.content.addChild(this.prizeCardSp);
         this.prizeCardSp.x = (Config.STAGE_WIDTH - this.prizeCardSp.width) / 2;
         this.prizeCardSp.y = (Config.STAGE_HEIGHT - this.prizeCardSp.height) / 2;
      }
      
      public function resizePosition() : void
      {
         if(this.isInHuSong)
         {
            if(this.prizeCardSp)
            {
               this.prizeCardSp.x = (Config.STAGE_WIDTH - this.prizeCardSp.width) / 2;
               this.prizeCardSp.y = (Config.STAGE_HEIGHT - this.prizeCardSp.height) / 2;
            }
            if(this.huIcon)
            {
               this.huIcon.x = (Config.STAGE_WIDTH - this.huIcon.width) / 2 - 20;
               this.huIcon.y = Config.STAGE_HEIGHT - 180;
               if(this.helpIcon)
               {
                  this.helpIcon.x = this.huIcon.x - 50;
                  this.helpIcon.y = this.huIcon.y;
               }
            }
         }
      }
      
      public function removeHuSongIcon() : void
      {
         if(Boolean(this.helpIcon) && Boolean(this.helpIcon.parent))
         {
            this.helpIcon.removeEventListener(MouseEvent.CLICK,this.helpHandler);
            this.helpIcon.parent.removeChild(this.helpIcon);
            this.helpIcon = null;
         }
         if(Boolean(this.huIcon) && Boolean(this.huIcon.parent))
         {
            this.huIcon.removeEventListener(MouseEvent.CLICK,this.huSongHandler);
            this.huIcon.parent.removeChild(this.huIcon);
            this.huIcon = null;
         }
      }
   }
}

