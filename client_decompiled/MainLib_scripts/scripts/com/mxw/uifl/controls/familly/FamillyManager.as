package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.banghui.BanghuiCreateInfo;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.uifl.UIMain2;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.MPromptWindow;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.controls.MessageTipPane;
   import com.mxw.uifl.controls.famillyshop.FamillyShopWindow;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.uiManage.CueManage;
   import flash.geom.Point;
   import flash.utils.setTimeout;
   
   public class FamillyManager
   {
      
      public static const famillyListMenuNames:Array = [CN.FAMILLY_MANAGER_CHAKAN_ZUZHANG,CN.FAMILLY_MANAGER_CHAKAN_JIAZU,CN.POPUP_FRIEND,CN.FAMILLY_LIST_WINDOW_JOIN_JIAZU];
      
      public static const famillyMemberMenuNames:Array = [CN.TROOP_SHOW_CHAR_INFO_BTN,CN.POPUP_FRIEND];
      
      public static const famillyTanHeZhuZhang:String = CN.FAMILLY_MANAGER_TANHE_ZUZHANG;
      
      public static const famillyManagerMenuNames:Array = [CN.TROOP_SHOW_CHAR_INFO_BTN,CN.POPUP_FRIEND,"",CN.FAMILLY_MANAGER_RENMING_FU_ZUZHANG,CN.FAMILLY_MANAGER_RENMING_ZHANGLAO,CN.FAMILLY_MANAGER_RENMING_GUWEN,CN.FAMILLY_MANAGER_RENMING_JINGYING,CN.FAMILLY_MANAGER_RENMING_ZUYUAN,"",{
         "name":CN.FAMILLY_MANAGER_CHANRANG_ZUYUAN,
         "color":16711680
      }];
      
      public static const FAMILLY_LIST:int = 0;
      
      public static const FAMILLY_MEMBER:int = 1;
      
      public static const FAMILLY_MANAGER:int = 2;
      
      public static const RANK_ZHU_ZHANG:int = 1;
      
      public static const RANK_FU_ZHU_ZHANG:int = 2;
      
      public static const RANK_ZHANG_LAO:int = 3;
      
      public static const RANK_GU_WEN:int = 4;
      
      public static const RANK_JING_YING:int = 5;
      
      public static const RANK_ZHU_YUAN:int = 9999;
      
      public static const MAX_INSERT_FLAGS:int = 1;
      
      private var _isGetMemberList:Boolean;
      
      public var hasFamilly:Boolean;
      
      public var isManager:Boolean;
      
      public var flagList:Array;
      
      private var _menuRoot:int;
      
      private var _menu:MPopupMenu;
      
      public var memberList:Array = [];
      
      public var gongXianLeafValue:Number = 0;
      
      private var _dialog:MDialog;
      
      public var myFamillyInfo:Object;
      
      private var _uiMain:UIMain2;
      
      private var _famillyFlagWindow:FamillyFlagWindow;
      
      private var _famillyFlagHlepWindow:FamillyFlagHelpWindow;
      
      public var famillyList:Array;
      
      private var _loadPage:int;
      
      private var _myFlagCount:int;
      
      public function FamillyManager()
      {
         super();
         this._isGetMemberList = false;
      }
      
      public static function getInstance() : FamillyManager
      {
         return InstanceManager.createSingletonInstance(FamillyManager);
      }
      
      public function onBanghuiSummary(param1:Object) : void
      {
         if(this.myFamillyInfo.id == param1.banghui.id)
         {
            this.myFamillyInfo.level = param1.flag.level;
            this.myFamillyInfo.flagStyle = param1.flag.style;
            if(this.famillyWindow)
            {
               this.famillyWindow.setFaillyData(param1,true);
            }
         }
         else if(this.famillyWindow)
         {
            this.famillyWindow.setFaillyData(param1,false);
         }
      }
      
      private function applyHandler(param1:CueEvent) : void
      {
         var _loc2_:String = CN.FAMILLY_MANAGER_SHIFO_TONGGUO;
         MPromptWindow.popupHasPlayerInfoWindow(_loc2_,param1.data,CN.FAMILLY_MANAGER_SHENQING_RUZU,this.agreeAply,CN.FAMILLY_MANAGER_PIZHUN_RUZU,CN.DIALOG_BTN_DECLINE,this.rejectAply);
      }
      
      public function exitFamilly() : void
      {
         API.client.requestBanghuiLeave();
      }
      
      public function onRejectFamillyAplly(param1:Object) : void
      {
         API.ui.addNotice(param1.name + CN.FAMILLY_MANAGER_JUJUE_NI_RUAU);
      }
      
      public function get gongLingWindow() : ZhuGongLingWindow
      {
         return this._uiMain.windowMap[UIConfig.ZHU_GONG_LING_WINDOW];
      }
      
      public function onFamillyApply(param1:Object) : void
      {
         param1.playerName = param1.name;
         param1.famillyName = CN.FAMILLY_MANAGER_WU;
         param1.charId = param1.id;
         var _loc2_:CueGird = CueManage.getInstance().addMsg(CueGird.TYPE_FAMILY_APPLY,param1);
         if(_loc2_)
         {
            _loc2_.addEventListener(CueEvent.FAMILY_APPLY,this.applyHandler,false,0,true);
         }
      }
      
      public function onUpdateMemberData(param1:Object) : void
      {
         if(param1.id == API.dataCenter.stats.id)
         {
            this.myFamillyInfo.rank = param1.rank;
         }
         var _loc2_:int = int(this.memberList.length);
         var _loc3_:Boolean = false;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            if(param1.id == this.memberList[_loc4_].id)
            {
               this.memberList[_loc4_] = param1;
               _loc3_ = true;
               break;
            }
            _loc4_++;
         }
         if(!_loc3_)
         {
            this.memberList.push(param1);
         }
         if(this.membersWindow)
         {
            this.membersWindow.setMembers(this.memberList,this.isManager);
         }
      }
      
      public function get famillyPetWindow() : FamillyPetWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_PET_WINDOW];
      }
      
      public function onMemberOnline(param1:Object) : void
      {
         if(param1.id == API.dataCenter.stats.id)
         {
            this.myFamillyInfo.rank = param1.rank;
         }
         var _loc2_:Object = this.getMemberById(param1.id);
         if(_loc2_)
         {
            _loc2_.channelId = param1.channelId;
            _loc2_.rank = param1.rank;
            if(this.membersWindow)
            {
               this.membersWindow.setMembers(this.memberList,this.isManager);
            }
         }
      }
      
      public function onUpgradeFamilly(param1:Object) : void
      {
         if(this.famillyWindow)
         {
            this.famillyWindow.updateJiaHui(param1);
         }
         this.myFamillyInfo.level = param1.level;
         var _loc2_:Object = new Object();
         _loc2_.charId = API.dataCenter.stats.id;
         _loc2_.banghuiId = this.myFamillyInfo.id;
         _loc2_.banghuiName = this.myFamillyInfo.name;
         this.myFamillyInfo.flagStyle = _loc2_.flagStyle = param1.style;
         API.characterHandler.onBanghuiShowInfo(_loc2_);
      }
      
      public function init(param1:UIMain2) : void
      {
         this.initFamilly();
         this._uiMain = param1;
         this._menu = new MPopupMenu([]);
         this._menu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.cickMenuItemHandler,false,0,true);
      }
      
      private function inviteHandler(param1:CueEvent) : void
      {
         var _loc2_:String = CN.FAMILLY_MANAGER_YAOQING_NI_JIARU;
         MPromptWindow.popupHasPlayerInfoWindow(_loc2_,param1.data,CN.FAMILLY_MANAGER_YAOQING_RUZU,this.agreeInvite,CN.FAMILLY_MANAGER_TONGYI_JIARU,CN.DIALOG_BTN_DECLINE,this.rejectInvite);
      }
      
      public function tanHeZuZhang(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         if(this.hasFamilly)
         {
            if(this.isManager)
            {
               API.ui.addNotice(CN.FAMILLY_MANAGER_BUNENG_TANHE_ZIJI);
            }
            else
            {
               _loc2_ = ImgUtil.getImg(ImgType.BangHui,"kickLeaderDays");
               _loc3_ = 5;
               if(_loc2_)
               {
                  _loc3_ = int(_loc2_.day);
               }
               _loc4_ = CN.replaceString(CN.FAMILLY_MANAGER_HANHE_JIAZU_ZUZHANG,this.myFamillyInfo.leaderName,_loc3_);
               this._dialog = MDialog.showMessageDialog(_loc4_,null,this.sureToTanHeZuZhang,true,MDialog.OK | MDialog.CANCEL);
               this._dialog.data = param1;
            }
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_NI_MEIYOU_JIAZU);
         }
      }
      
      public function onBanghuiMemberList(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this.memberList = param1;
         if(this.membersWindow)
         {
            _loc2_ = int(this.memberList.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               if(API.dataCenter.stats.id == this.memberList[_loc3_].id)
               {
                  this.myFamillyInfo.rank = this.memberList[_loc3_].rank;
                  break;
               }
               _loc3_++;
            }
            this.membersWindow.setMembers(param1,this.isManager);
         }
      }
      
      public function get famillyFlagWindow() : FamillyFlagWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_FLAG_WINDOW];
      }
      
      public function getJiaHuiJiaChengString(param1:int) : String
      {
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.BangHui,"flag");
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,["" + param1,"attr"]);
         var _loc3_:* = "";
         if(_loc2_)
         {
            _loc3_ = CN.replaceString(CN.FAMILLY_MANAGER_JIAHUI_SHUXING_JIACHENG,param1,param1);
            _loc4_ = 0;
            for(_loc5_ in _loc2_)
            {
               if(_loc4_ > 0)
               {
                  _loc3_ += "，";
               }
               _loc3_ += this.getPropString(_loc5_,_loc2_[_loc5_]);
               _loc4_++;
            }
            _loc3_ += CN.FAMILLY_MANAGER_ALL_MAP_SHENGXIAO;
         }
         return _loc3_;
      }
      
      private function updateFlagView() : void
      {
         if(this.famillyFlagWindow)
         {
            this.famillyFlagWindow.setData(this.flagList);
         }
      }
      
      public function onAcceptFamillyInvite(param1:Object) : void
      {
         param1.playerName = param1.leaderName;
         param1.level = param1.leaderLevel;
         param1.job = param1.leaderJob;
         param1.face = param1.leaderFace;
         param1.famillyName = param1.name;
         param1.charId = param1.leaderId;
         var _loc2_:CueGird = CueManage.getInstance().addMsg(CueGird.TYPE_FAMILY_INVITE,param1);
         if(_loc2_)
         {
            _loc2_.addEventListener(CueEvent.FAMILY_INVITE,this.inviteHandler,false,0,true);
         }
      }
      
      public function searchPlayerResult(param1:Array) : void
      {
         if(this.searchPlayerWindow)
         {
            this.searchPlayerWindow.setData(param1);
         }
      }
      
      public function get famillyShopWindow() : FamillyShopWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_SHOP_WINDOW];
      }
      
      public function onTanHeZhuZhang() : void
      {
         var _loc1_:Object = this.getFamillyKickCfg();
         if(_loc1_)
         {
            if(API.dataCenter.isBagExistItem(_loc1_.id) > 0)
            {
               this.tanHeZuZhang(null);
            }
            else
            {
               API.ui.addNotice(CN.FAMILLY_MANAGER_NI_MEIYOU_TANHELING);
            }
         }
      }
      
      public function get upgradeWindow() : FamillyUpgradeWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_UPGRADE_WINDOW];
      }
      
      public function get famillyCreateWindow() : FamillyCreateWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_CREATE_WINDOW];
      }
      
      public function onBanghuiList(param1:int, param2:int, param3:int, param4:Array) : void
      {
         this.famillyList = this.famillyList.concat(param4);
         if(this.famillyList.length != param1)
         {
            this.preloadFamillyList(this._loadPage + 1);
         }
         else if(this.famillyListWindow)
         {
            this.famillyListWindow.setFamillyes(this.famillyList);
         }
      }
      
      public function onFlag_changeFlagHp(param1:int, param2:int, param3:int) : void
      {
         var _loc6_:MapFlagInfo = null;
         var _loc4_:int = this.flagList ? int(this.flagList.length) : 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this.flagList[_loc5_];
            if(_loc6_.map_id == param1)
            {
               _loc6_.flag_hp = param3;
               break;
            }
            _loc5_++;
         }
         this.updateFlagView();
      }
      
      public function onGongXianLingPaiResult(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         if(!param1.isMoney)
         {
            if(this.gongLingWindow)
            {
               this.gongLingWindow.onResult(param1.result);
            }
            if(param1.result)
            {
               API.ui.addNotice(CN.FAMILLY_MANAGER_GONGXIAN_SHU_SUCCESS);
            }
            else
            {
               API.ui.addNotice(CN.FAMILLY_MANAGER_GONGXIAN_SHU_FAIL);
            }
         }
         else if(param1.result)
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_GONGXIAN_MONEY_SUCCESS);
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_GONGXIAN_MONEY_FAIL);
         }
      }
      
      public function updateMyFamillyInfo(param1:Object) : void
      {
         this.myFamillyInfo.id = param1.id;
         this.myFamillyInfo.name = param1.name;
         this.myFamillyInfo.notice = param1.notice;
         this.myFamillyInfo.createTime = param1.createTime;
         this.myFamillyInfo.leaderId = param1.leaderId;
         this.myFamillyInfo.leaderName = param1.leaderName;
         if(API.dataCenter.stats.id == this.myFamillyInfo.leaderId)
         {
            this.isManager = true;
         }
         else
         {
            this.isManager = false;
         }
         this.hasFamilly = this.myFamillyInfo.id != 0;
         if(this.famillyListWindow)
         {
            this.famillyListWindow.init();
         }
         if(this.famillyWindow)
         {
            this.famillyWindow.updateFamilly(this.myFamillyInfo.id != 0 ? true : false);
         }
      }
      
      public function exitFamillyResult(param1:Object) : void
      {
         if(param1.id == API.dataCenter.stats.id)
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_TUICHU_JIAZU_SUCCESS);
            this.destroyWindowOnExitFamilly();
         }
         else
         {
            this.removeMember(param1.id);
            if(this.myFamillyInfo.leaderId == API.dataCenter.stats.id)
            {
               API.ui.addNotice(param1.name + CN.FAMILLY_MANAGER_TUICHU_JIAZU);
            }
         }
      }
      
      private function destroyWindowOnExitFamilly() : void
      {
         if(Boolean(this.famillyWindow) && Boolean(this.famillyWindow.parent))
         {
            API.client.requestBanghuiQueryBanghuiSummary(this.myFamillyInfo.id);
         }
         this._uiMain.setDOShow(UIConfig.FAMILLY_MEMBERS_WINDOW,false);
         this._uiMain.setDOShow(UIConfig.FAMILLY_GONG_XIAN_WINDOW,false);
         this._uiMain.setDOShow(UIConfig.FAMILLY_UPGRADE_WINDOW,false);
         this._uiMain.setDOShow(UIConfig.SEARCH_PLAYER_WINDOW,false);
         this._uiMain.setDOShow(UIConfig.ZHU_GONG_LING_WINDOW,false);
         this._uiMain.setDOShow(UIConfig.FAMILLY_PET_WINDOW,false);
         this.initFamilly();
         this.memberList = [];
      }
      
      public function getMapFlagFamillyId(param1:int) : int
      {
         var _loc4_:MapFlagInfo = null;
         var _loc2_:int = this.flagList ? int(this.flagList.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.flagList[_loc3_];
            if(_loc4_.map_id == param1)
            {
               return _loc4_.bang_id;
            }
            _loc3_++;
         }
         return 0;
      }
      
      public function rejectAply(param1:Object) : void
      {
         API.client.requestBanghuiRejectApply(param1.id);
      }
      
      public function getFamillyWarMaps() : Object
      {
         return ImgUtil.getImg(ImgType.BangHui,"flagmap");
      }
      
      public function showWindow(param1:String, param2:Boolean = true) : void
      {
         var _loc4_:Object = null;
         var _loc3_:MWindow = this._uiMain.windowMap[param1];
         if(param1 == UIConfig.ZHU_GONG_LING_WINDOW)
         {
            this._uiMain.centerTwoWindow(UIConfig.ZHU_GONG_LING_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
         else if(param1 == UIConfig.ZHU_GONG_MONEY_WINDOW)
         {
            _loc3_ = this._uiMain.createWindow(UIConfig.ZHU_GONG_MONEY_WINDOW);
            PopUpMananger.centerWindow(this.gongMoneyWindow,true);
            this.gongMoneyWindow.initView();
         }
         else if(param2)
         {
            this._uiMain.reverseDisplay(param1);
         }
         else
         {
            this._uiMain.setDOShow(param1,true);
         }
         _loc3_ = this._uiMain.windowMap[param1];
         if(_loc3_ == null)
         {
            return;
         }
         switch(param1)
         {
            case UIConfig.FAMILLY_LIST_WINDOW:
               this.getFamillyList();
               break;
            case UIConfig.FAMILLY_MEMBERS_WINDOW:
               if(!this._isGetMemberList || this.memberList.length == 0)
               {
                  this._isGetMemberList = true;
                  this.getMemberList();
                  break;
               }
               this.membersWindow.setMembers(this.memberList,this.isManager);
               break;
            case UIConfig.FAMILLY_UI_WINDOW:
               this.famillyWindow.initView();
               API.client.requestBanghuiQueryBanghuiSummary(this.myFamillyInfo.id);
               break;
            case UIConfig.FAMILLY_GONG_XIAN_WINDOW:
               API.client.requestBanghuiQueryBanghuiContribution(this.myFamillyInfo.id);
               this.gongXianWindow.initView();
               break;
            case UIConfig.FAMILLY_UPGRADE_WINDOW:
               _loc4_ = this.getFamillyUpgradeCfg();
               if(_loc4_)
               {
                  this.upgradeWindow.setData(_loc4_);
               }
               break;
            case UIConfig.FAMILLY_CREATE_WINDOW:
               this.famillyCreateWindow.initView();
               break;
            case UIConfig.FAMILLY_FLAG_WINDOW:
               API.client.requestQueryMapFlagList();
               break;
            case UIConfig.FAMILLY_PET_WINDOW:
               API.client.requestQueryBanghuiBossTime(this.myFamillyInfo.id);
               this.famillyPetWindow.initView();
         }
      }
      
      private function getMemberList() : void
      {
         API.client.requestBanghuiQueryBanghuiMemberList(this.myFamillyInfo.id);
         if(this.membersWindow)
         {
            this.membersWindow.initView();
         }
      }
      
      public function onMemberOffline(param1:Object) : void
      {
         var _loc2_:Object = this.getMemberById(param1.id);
         if(_loc2_)
         {
            _loc2_.channelId = -1;
            if(this.membersWindow)
            {
               this.membersWindow.setMembers(this.memberList,this.isManager);
            }
         }
      }
      
      private function removeMember(param1:int) : void
      {
         var _loc2_:int = int(this.memberList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(param1 == this.memberList[_loc3_].id)
            {
               this.memberList.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         if(this.membersWindow)
         {
            this.membersWindow.setMembers(this.memberList,this.isManager);
         }
      }
      
      private function getPropString(param1:String, param2:*) : String
      {
         var _loc3_:Array = param1.split("_");
         param1 = _loc3_[0];
         if(_loc3_.length > 1 && _loc3_[1] == "rate")
         {
            param2 += "%";
         }
         var _loc4_:String = "";
         if(param1 == "maxhp")
         {
            _loc4_ = CN.MAX_HP;
         }
         else if(param1 == "maxmp")
         {
            _loc4_ = CN.MAX_MP;
         }
         else if(param1 == "def")
         {
            _loc4_ = CN.CHARACTOR_DEF;
         }
         else if(param1 == "atk")
         {
            _loc4_ = CN.CHARACTOR_ATK;
         }
         else if(param1 == "avd")
         {
            _loc4_ = CN.CHARACTOR_AVD;
         }
         else if(param1 == "bsk")
         {
            _loc4_ = CN.CHARACTOR_BSK;
         }
         else
         {
            _loc4_ = param1;
         }
         return param2 + _loc4_;
      }
      
      public function getFamillyCreateCfg() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.BangHui,"flag");
         return ObjectAccessor.getFromObject(_loc1_,["1","cost"]);
      }
      
      public function getRankName(param1:int) : String
      {
         var _loc2_:* = "";
         switch(param1)
         {
            case 1:
               _loc2_ = "<font color=\'#a800ff\'>" + CN.COMMON_SHAIKH + "</font>";
               break;
            case 2:
               _loc2_ = "<font color=\'#1e90ff\'>" + CN.COMMON_SHAIKH_ASSISTANT + "</font>";
               break;
            case 3:
               _loc2_ = "<font color=\'#00ff00\'>" + CN.FAMILLY_MANAGER_ZHANGLAO + "</font>";
               break;
            case 4:
               _loc2_ = "<font color=\'#ffffff\'>" + CN.FAMILLY_MANAGER_GUWEN + "</font>";
               break;
            case 5:
               _loc2_ = "<font color=\'#ffffff\'>" + CN.FAMILLY_MANAGER_JINGYING + "</font>";
               break;
            default:
               _loc2_ = "<font color=\'#ffffff\'>" + CN.FAMILLY_MANAGER_ZUYUAN + "</font>";
         }
         return _loc2_;
      }
      
      public function createFamilly(param1:BanghuiCreateInfo) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Object = this.getFamillyCreateCfg();
         if(_loc2_)
         {
            _loc3_ = int(API.dataCenter.isBagExistItem(_loc2_.item[0].id));
            if(_loc2_.item[0].count > _loc3_)
            {
               API.ui.addNotice(CN.replaceString(CN.FAMILLY_MANAGER_SORRY_BUGOU,StringTool.getItemString(_loc2_.item[0].id)));
               return;
            }
            API.client.requestBanghuiCreate(param1);
         }
      }
      
      public function get membersWindow() : FamillyMembersWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_MEMBERS_WINDOW];
      }
      
      public function set myFlagCount(param1:int) : void
      {
         this._myFlagCount = param1;
         if(this.famillyFlagWindow)
         {
            this.famillyFlagWindow.updateTooltip();
         }
      }
      
      public function get gongMoneyWindow() : ZhuGongMoneyWindow
      {
         return this._uiMain.windowMap[UIConfig.ZHU_GONG_MONEY_WINDOW];
      }
      
      public function fireMember(param1:int, param2:String) : void
      {
         if(param1 != API.dataCenter.stats.id)
         {
            if(param1 == this.myFamillyInfo.leaderId)
            {
               API.ui.addNotice(CN.FAMILLY_MANAGER_BUNENG_KAICHU_ZUZHANG);
            }
            else
            {
               FamillyPopUpWindow.popUpWindow(CN.FAMILLY_MANAGER_BUNENG_QUEREN_KAICHU + param2,param1,this.sureToFire,CN.FAMILLY_MANAGER_KAICHU);
            }
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_BUNENG_KAICHU_ZIJI);
         }
      }
      
      public function joinFamilly(param1:int) : void
      {
         if(this.myFamillyInfo.id != 0)
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_SORRY_YOU_JIAZU);
            return;
         }
         API.client.requestBanghuiApply(param1);
      }
      
      public function invateToJoinFamilly(param1:int) : void
      {
         API.client.requestBanghuiInvite(param1);
      }
      
      public function getMemberById(param1:int) : Object
      {
         var _loc2_:int = int(this.memberList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(param1 == this.memberList[_loc3_].id)
            {
               return this.memberList[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function rejectInvite(param1:Object) : void
      {
         API.client.requestBanghuiRejectInvitation(param1.id);
      }
      
      private function getFamillyList() : void
      {
         this.famillyList = new Array();
         if(this.famillyListWindow)
         {
            this.famillyListWindow.initView();
            this.famillyListWindow.isInit = true;
         }
         this.preloadFamillyList(1);
      }
      
      public function get famillyWindow() : FamillyWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_UI_WINDOW];
      }
      
      public function getFamillyUpgradeCfg() : Object
      {
         if(!this.myFamillyInfo || this.myFamillyInfo.level >= 10)
         {
            return null;
         }
         return {
            "money":666,
            "item":[{"count":1},{"count":1},{"count":1},{"count":1}]
         };
      }
      
      public function showFamillyFlagView() : void
      {
         if(CharacterConfig.getInstance().banghuiAutoEnterFlagWindow)
         {
            this.showWindow(UIConfig.FAMILLY_FLAG_WINDOW);
         }
         else
         {
            this.showWindow(UIConfig.FAMILLY_FLAG_HELP_WINDOW);
         }
      }
      
      private function callaterShowMenu() : void
      {
         this._uiMain.setDOShow2(this._menu,true);
      }
      
      public function get famillyLevel() : int
      {
         return this.myFamillyInfo.level;
      }
      
      public function sureToTanHeZuZhang(param1:int) : void
      {
         if(!this._dialog)
         {
            return;
         }
         if(param1 == MDialog.OK)
         {
            if(this._dialog.data)
            {
               API.client.requestUseItem(this._dialog.data.position,this._dialog.data.id);
            }
            else
            {
               API.client.requestKickBanghuiLeader();
            }
         }
         this._dialog = null;
      }
      
      private function addFriend(param1:String, param2:int) : void
      {
         var _loc3_:FriendPaneEvent = null;
         if(API.dataCenter.friendListData.isFriend(param2))
         {
            MessageTipPane.getInstance().showMessage(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY);
         }
         else if(param1 == API.dataCenter.stats.name)
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_BUNEG_BA_ZIJI_JIA_HAOYOU);
         }
         else
         {
            _loc3_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
            _loc3_.groupName = "";
            _loc3_.friendName = param1;
            _loc3_.friendId = param2;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      public function searchPlayer(param1:String) : void
      {
         API.client.requestCharSearch(100,param1);
      }
      
      private function cickMenuItemHandler(param1:MPopupMenuEvent) : void
      {
         var _loc2_:String = param1.itemText;
         switch(this._menuRoot)
         {
            case FAMILLY_LIST:
               if(_loc2_ == famillyListMenuNames[0])
               {
                  if(this.famillyListWindow.list.selectedItem.channelId > 0)
                  {
                     API.ui.clickCharacter(this.famillyListWindow.list.selectedItem.leaderId);
                     break;
                  }
                  API.ui.addNotice(CN.ON_LINE_PLAYER);
                  break;
               }
               if(_loc2_ == famillyListMenuNames[1])
               {
                  this._uiMain.setDOShow(UIConfig.FAMILLY_UI_WINDOW,true);
                  this.famillyWindow.initView();
                  API.client.requestBanghuiQueryBanghuiSummary(this.famillyListWindow.list.selectedItem.id);
                  break;
               }
               if(_loc2_ == famillyListMenuNames[2])
               {
                  this.addFriend(this.famillyListWindow.list.selectedItem.leader,this.famillyListWindow.list.selectedItem.leaderId);
                  break;
               }
               if(_loc2_ == famillyListMenuNames[3])
               {
                  this.joinFamilly(this.famillyListWindow.list.selectedItem.id);
               }
               break;
            case FAMILLY_MEMBER:
               if(_loc2_ == famillyMemberMenuNames[0])
               {
                  if(this.membersWindow.list.selectedItem.channelId > 0)
                  {
                     API.ui.clickCharacter(this.membersWindow.list.selectedItem.id);
                     break;
                  }
                  API.ui.addNotice(CN.ON_LINE_PLAYER);
                  break;
               }
               if(_loc2_ == famillyMemberMenuNames[1])
               {
                  this.addFriend(this.membersWindow.list.selectedItem.name,this.membersWindow.list.selectedItem.id);
                  break;
               }
               if(_loc2_ == famillyTanHeZhuZhang)
               {
                  this.onTanHeZhuZhang();
               }
               break;
            case FAMILLY_MANAGER:
               if(_loc2_ == famillyManagerMenuNames[0])
               {
                  if(this.membersWindow.list.selectedItem.channelId > 0)
                  {
                     API.ui.clickCharacter(this.membersWindow.list.selectedItem.id);
                  }
                  else
                  {
                     API.ui.addNotice(CN.ON_LINE_PLAYER);
                  }
                  return;
               }
               if(this.membersWindow.list.selectedItem.id == this.myFamillyInfo.leaderId)
               {
                  API.ui.addNotice(CN.replaceString(CN.FAMILLY_MANAGER_BUNENG_DUIZIJI_CAOZUO,_loc2_));
                  return;
               }
               if(_loc2_ == famillyManagerMenuNames[1])
               {
                  this.addFriend(this.membersWindow.list.selectedItem.name,this.membersWindow.list.selectedItem.id);
                  break;
               }
               if(_loc2_ == famillyManagerMenuNames[9].name)
               {
                  FamillyPopUpWindow.popUpWindow(CN.replaceString(CN.FAMILLY_MANAGER_NI_QUEDING_CHANRANG,this.membersWindow.list.selectedItem.name),this.membersWindow.list.selectedItem,this.changeLeader,CN.FAMILLY_MANAGER_CHANRANG);
                  break;
               }
               if(_loc2_ == famillyManagerMenuNames[3])
               {
                  API.client.requestBanghuiChangeMemberRank(this.membersWindow.list.selectedItem.id,2);
                  break;
               }
               if(_loc2_ == famillyManagerMenuNames[4])
               {
                  API.client.requestBanghuiChangeMemberRank(this.membersWindow.list.selectedItem.id,3);
                  break;
               }
               if(_loc2_ == famillyManagerMenuNames[5])
               {
                  API.client.requestBanghuiChangeMemberRank(this.membersWindow.list.selectedItem.id,4);
                  break;
               }
               if(_loc2_ == famillyManagerMenuNames[6])
               {
                  API.client.requestBanghuiChangeMemberRank(this.membersWindow.list.selectedItem.id,5);
                  break;
               }
               if(_loc2_ == famillyManagerMenuNames[7])
               {
                  API.client.requestBanghuiChangeMemberRank(this.membersWindow.list.selectedItem.id,9999);
               }
         }
      }
      
      public function onUpdateGongXianLeafValue(param1:Object) : void
      {
         this.gongXianLeafValue = param1.contriValue;
         if(this.gongXianWindow)
         {
            this.gongXianWindow.setGongXianLeafValue(this.gongXianLeafValue);
         }
         if(this.famillyShopWindow)
         {
            this.famillyShopWindow.setGongXianLeafValue(this.gongXianLeafValue);
         }
      }
      
      public function fireMemberResult(param1:Object) : void
      {
         if(this.isManager)
         {
            API.ui.addNotice(param1.name + CN.FAMILLY_MANAGER_YIBEI_KAICHU);
         }
         else
         {
            API.ui.addNotice(param1.name + CN.FAMILLY_MANAGER_YIBEI_ZUZHANG_KAICHU);
         }
         this.removeMember(param1.id);
         if(param1.id == API.dataCenter.stats.id)
         {
            this.destroyWindowOnExitFamilly();
            API.dataCenter.guildId = 0;
         }
      }
      
      public function joinFamillyResult(param1:Object) : void
      {
         if(param1.id == API.dataCenter.stats.id && param1.id != this.myFamillyInfo.leaderId)
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_ADD_SUCCEED_JIAZU);
         }
         this.getMemberList();
      }
      
      public function checkNameResult(param1:Object) : void
      {
         this.famillyCreateWindow.checkNameResult(param1.result);
         if(param1.result)
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_KEYI_SHIYONG_NAME);
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_SORRY_ZHANYONG_NAME);
         }
      }
      
      public function disbandFamillyResult(param1:Object) : void
      {
         if(param1.id == this.myFamillyInfo.id)
         {
            if(this.isManager)
            {
               API.ui.addNotice(CN.FAMILLY_MANAGER_JIESAN_JIAZU_SUCCESS);
            }
            this._uiMain.setDOShow(UIConfig.FAMILLY_UI_WINDOW,false);
            this.destroyWindowOnExitFamilly();
            if(this.famillyListWindow)
            {
               this.getFamillyList();
            }
            API.dataCenter.guildId = 0;
         }
      }
      
      public function get myFlagCount() : int
      {
         return this._myFlagCount;
      }
      
      public function disbandFamilly() : void
      {
         API.client.requestBanghuiDisband();
      }
      
      public function onBanghuiCreateResult(param1:Object) : void
      {
         if(param1.result)
         {
            this.myFamillyInfo.id = param1.id;
            if(this.famillyCreateWindow)
            {
               this.famillyCreateWindow.onCloseBtnClick(null);
            }
            this._uiMain.setDOShow(UIConfig.FAMILLY_UI_WINDOW,true);
            this.famillyWindow.initView();
            API.client.requestBanghuiQueryBanghuiSummary(param1.id);
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_MANAGER_SORRY_FAIL);
         }
      }
      
      public function sureToFire(param1:Object) : void
      {
         API.client.requestBanghuiExpel(param1);
      }
      
      public function agreeAply(param1:Object) : void
      {
         API.client.requestBanghuiAcceptApply(param1.id);
      }
      
      public function onExitKuaFu() : void
      {
         this.initFamilly();
         setTimeout(this.getMemberListLater,500);
      }
      
      public function onFamillyPetData(param1:int, param2:int, param3:int, param4:Array) : void
      {
         if(this.famillyPetWindow)
         {
            this.famillyPetWindow.setData(param1,param2,param3,param4);
         }
      }
      
      public function get famillyListWindow() : FamillyListWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_LIST_WINDOW];
      }
      
      private function initFamilly() : void
      {
         this.myFamillyInfo = new Object();
         this.myFamillyInfo.id = 0;
         this.myFamillyInfo.name = "";
         this.myFamillyInfo.notice = "";
         this.myFamillyInfo.createTime = 0;
         this.myFamillyInfo.leaderId = 0;
         this.myFamillyInfo.leaderName = "";
         this.myFamillyInfo.level = 0;
         this.myFamillyInfo.rank = RANK_ZHU_YUAN;
         this.myFamillyInfo.flagStyle = 1000;
         this.myFamillyInfo.boss = {};
         this.hasFamilly = false;
         this.isManager = false;
      }
      
      public function agreeInvite(param1:Object) : void
      {
         API.client.requestBanghuiAcceptInvitation(param1.id);
      }
      
      public function updateGongXianInfo(param1:Object) : void
      {
         if(this.gongXianWindow)
         {
            this.gongXianWindow.setData(param1);
         }
      }
      
      public function studyFamillySkill(param1:Object) : void
      {
      }
      
      private function getFamillyKickCfg() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.BangHui,"cost");
         return ObjectAccessor.getFromObject(_loc1_,["kick","item","0"]);
      }
      
      public function onFlag_addFlagToPanel(param1:MapFlagInfo) : void
      {
         var _loc4_:MapFlagInfo = null;
         if(!this.flagList)
         {
            this.flagList = [];
         }
         var _loc2_:int = int(this.flagList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.flagList[_loc3_];
            if(_loc4_.map_id == param1.map_id)
            {
               this.flagList.splice(1,1,param1);
               return;
            }
            _loc3_++;
         }
         this.flagList.push(param1);
         this.updateFlagView();
      }
      
      private function getMemberListLater() : void
      {
         if(this.myFamillyInfo.id != 0)
         {
            this.getMemberList();
         }
      }
      
      public function onUpdateCharConfig() : void
      {
         var _loc1_:CharacterConfig = CharacterConfig.getInstance();
         if(this.membersWindow)
         {
            this.membersWindow.checkBox.selected = _loc1_.banghuiAutoAcceptMember;
         }
         if(this.famillyListWindow)
         {
            this.famillyListWindow.checkBox.selected = _loc1_.banghuiAutoAcceptInvite;
         }
      }
      
      public function showMainWindow() : MWindow
      {
         var _loc1_:String = null;
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return null;
         }
         if(Boolean(this.myFamillyInfo) && this.myFamillyInfo.id != 0)
         {
            _loc1_ = UIConfig.FAMILLY_UI_WINDOW;
         }
         else
         {
            _loc1_ = UIConfig.FAMILLY_LIST_WINDOW;
         }
         this.showWindow(_loc1_);
         return this._uiMain.windowMap[_loc1_];
      }
      
      public function isInWarMaps(param1:int) : Boolean
      {
         var _loc3_:Object = null;
         var _loc2_:Object = this.getFamillyWarMaps();
         for each(_loc3_ in _loc2_)
         {
            if(param1 == _loc3_.mapid)
            {
               return true;
            }
         }
         return false;
      }
      
      public function get gongXianWindow() : FamillyGongXianWindow
      {
         return this._uiMain.windowMap[UIConfig.FAMILLY_GONG_XIAN_WINDOW];
      }
      
      public function changeLeader(param1:Object) : void
      {
         API.client.requestBanghuiChangeLeader(param1.id);
      }
      
      private function preloadFamillyList(param1:int) : void
      {
         this._loadPage = param1;
         API.client.requestBanghuiQueryBanghuiList(100,param1);
      }
      
      public function get searchPlayerWindow() : SearchPlayerWindow
      {
         return this._uiMain.windowMap[UIConfig.SEARCH_PLAYER_WINDOW];
      }
      
      public function showMenu(param1:Point, param2:Array, param3:int) : void
      {
         this._menu.destroy();
         this._menuRoot = param3;
         this._menu.resetItem(param2);
         this._menu.x = param1.x + 10;
         this._menu.y = param1.y + 10;
         CallaterManager.callater(this.callaterShowMenu);
      }
      
      public function isATanHeLing(param1:int) : Boolean
      {
         var _loc2_:Object = this.getFamillyKickCfg();
         if(_loc2_)
         {
            if(param1 == _loc2_.id)
            {
               return true;
            }
         }
         return false;
      }
      
      public function onFlag_flagList(param1:Array) : void
      {
         this.flagList = param1;
         this.updateFlagView();
      }
   }
}

