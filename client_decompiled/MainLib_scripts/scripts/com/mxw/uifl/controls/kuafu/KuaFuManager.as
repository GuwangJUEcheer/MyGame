package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ConsumeData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.inventory.MoveAndMergeInventoryItemInfo;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.data.war.PlayerStatics;
   import com.mxw.data.war.War3V3EndStatics;
   import com.mxw.data.war.War3V3Statics;
   import com.mxw.data.war.WarWorldcupResultInfo;
   import com.mxw.game.SpeedChecker;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.game.world.handlers.RelationShipHandler;
   import com.mxw.roles.Character;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.uiManage.CueManage;
   import flash.geom.Point;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   
   public class KuaFuManager
   {
      
      public static const CHANNELTYPE_KUA_FU:int = 1;
      
      public static const CHANNELTYPE_JINGJI:int = 2;
      
      public static const CHANNELTYPE_LIANSAI:int = 3;
      
      public static const KUA_FU_LEVEL:int = 60;
      
      public static const KUA_FU_PET_STAGE:int = 7;
      
      public static const YELLOW_TEAM:int = 0;
      
      public static const BLUE_TEAM:int = 1;
      
      public static const RANK_32QIANG:int = 0;
      
      public static const RANK_16QIANG:int = 1;
      
      public static const RANK_8QIANG:int = 2;
      
      public static const RANK_4QIANG:int = 3;
      
      public static const RANK_2QIANG:int = 4;
      
      public static const RANK_GUANJUN:int = 5;
      
      public var zhuWeiId:int;
      
      public var viewCharId:int;
      
      public var entetBattleTime:Number = 0;
      
      public var zhuWeiRound:int;
      
      private var _channelType:int;
      
      private var _tempChannelType:int;
      
      public var battleChannel:int = -1;
      
      private var _isItemsChanged:Boolean = false;
      
      private var zhongRenInfo:ZhongRenExamInfo = ZhongRenExamInfo.getInstance();
      
      public var itemList:Array;
      
      private var _hpItems:Array;
      
      public var team:int;
      
      private var _dataProtector:DataProtector = new DataProtector(5,[0,0,0,0,0]);
      
      public var maxLoad:int;
      
      public var shenQiPerson:String = "";
      
      public var shenQiRate:int = 1;
      
      public var serverList:Array;
      
      public var isJingJiApply:Boolean = false;
      
      public var zhongRenStartTime:int = 0;
      
      public var expRate:int = 1;
      
      private var _mpItems:Array;
      
      public var currentCharInfo:CharacterFullInfo;
      
      public var isPopupZhuWeiView:Boolean = true;
      
      public var jingJiInfo:War3V3Statics;
      
      private var _timeId:int;
      
      public function KuaFuManager()
      {
         super();
         this.itemList = [];
      }
      
      public static function getInstance() : KuaFuManager
      {
         return InstanceManager.createSingletonInstance(KuaFuManager);
      }
      
      public function get kuaFuPackage() : KuaFuPackage
      {
         return API.ui.content.windowMap[UIConfig.KUA_FU_PACKAGE];
      }
      
      public function showBattleRuleWindow() : void
      {
         var _loc1_:BattleRuleWindow = null;
         if(this.canEnterBattle)
         {
            API.ui.content.setDOShow(UIConfig.BATTLE_RULE_WINDOW,true);
            _loc1_ = API.ui.content.windowMap[UIConfig.BATTLE_RULE_WINDOW];
            _loc1_.resize();
         }
      }
      
      public function onWarBag_moveItem(param1:int, param2:int) : void
      {
         var _loc3_:ItemData = null;
         var _loc4_:ItemData = null;
         var _loc5_:int = int(this.itemList.length);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            if(this.itemList[_loc6_].position == param1)
            {
               _loc3_ = this.itemList[_loc6_];
            }
            else if(this.itemList[_loc6_].position == param2)
            {
               _loc4_ = this.itemList[_loc6_];
            }
            _loc6_++;
         }
         _loc3_.position = param2;
         this.updatePackageOneCell(_loc3_);
         if(_loc4_)
         {
            _loc4_.position = param1;
            this.updatePackageOneCell(_loc4_);
         }
         else
         {
            this.deletePackageOneCell(param1);
         }
         this._isItemsChanged = true;
      }
      
      private function onEnterJingJiChang() : void
      {
         this.updateSmallMapChar(this.jingJiInfo);
         API.ui.content.smallMapWindow.onEnterJingJiChang();
         API.ui.content.setDOShow(UIConfig.KUAFU_JINGJI_INFO_WINDOW,true);
         var _loc1_:KuaFuJingJiInfoWindow = API.ui.content.windowMap[UIConfig.KUAFU_JINGJI_INFO_WINDOW];
         _loc1_.init();
         _loc1_.setData(this.jingJiInfo);
         API.dropItemHandler.isStrict = true;
      }
      
      public function onWarWorldCup_popFlyNotice(param1:int) : void
      {
         var _loc2_:CueGird = CueManage.getInstance().addMsg(CueGird.TYPE_JOIN_ZHONGREN,param1);
         if(_loc2_)
         {
            _loc2_.addEventListener(CueEvent.JOIN_ZHONGREN,this.joinHandler,false,0,true);
         }
      }
      
      public function onWar3V3_statics_end(param1:War3V3EndStatics) : void
      {
         API.ui.content.setDOShow(UIConfig.KUAFU_JINGJI_RESULT_WINDOW,true);
         var _loc2_:KuaFuJingJiResultWindow = API.ui.content.windowMap[UIConfig.KUAFU_JINGJI_RESULT_WINDOW];
         _loc2_.setData(param1);
      }
      
      public function get kuaFuChannelWindow() : KuaFuChannelWindow
      {
         return API.ui.content.windowMap[UIConfig.KUAFU_CHANNEL_WINDOW];
      }
      
      public function onWarBag_updateInventory(param1:ItemList) : void
      {
         if(param1)
         {
            this.itemList = ItemFactory.ItemList2Array(param1);
            this._isItemsChanged = true;
         }
         this.updatePackageAll();
      }
      
      private function updatePackageAll() : void
      {
         if(this.kuaFuPackage)
         {
            this.kuaFuPackage.updatePackageAll();
         }
      }
      
      public function onLevelChanged() : void
      {
      }
      
      private function onEnterKuaFuZhan() : void
      {
         API.ui.content.setDOShow(UIConfig.KUA_FU_PACKAGE,false);
         API.ui.content.setDOShow(UIConfig.KUA_FU_SERVERLIST_WINDOW,false);
         if(this.kuaFuChannelWindow)
         {
            this.kuaFuChannelWindow.setChannel(this.battleChannel);
         }
         if(this.kuaFuPackage)
         {
            this.kuaFuPackage.updateBattleName();
         }
         this.showBattleRuleWindow();
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      private function onExitJingJiChang() : void
      {
         API.ui.content.setDOShow(UIConfig.KUAFU_JINGJI_RESULT_WINDOW,false);
         API.ui.content.setDOShow(UIConfig.KUA_FU_PACKAGE,false);
         API.ui.content.setDOShow(UIConfig.KUAFU_JINGJI_INFO_WINDOW,false);
         API.ui.content.setDOShow(UIConfig.KUAFU_FLAG_SCORE_WINDOW,false);
         API.ui.content.smallMapWindow.onExitJingJiChang();
         this.updateSmallMapChar(this.jingJiInfo);
         API.dropItemHandler.isStrict = false;
      }
      
      public function onWarPanel_championFullInfo(param1:CharacterFullInfo) : void
      {
         this.currentCharInfo = param1;
         if(this.kuaFuActivityWindow)
         {
            this.kuaFuActivityWindow.setCharData(param1);
         }
         if(this.viewCharId == this.currentCharInfo.cid)
         {
            API.client.onCharInfo(this.currentCharInfo);
            this.viewCharId = -1;
         }
      }
      
      public function onCharSimpleInfo(param1:CharacterSimpleInfo) : void
      {
         if(this.kuaFuActivityWindow)
         {
            this.kuaFuActivityWindow.setSimpleCharData(param1);
         }
      }
      
      public function onWarBag_removeItem(param1:int) : void
      {
         var _loc2_:int = int(this.itemList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.itemList[_loc3_].position == param1)
            {
               this.itemList.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         this.deletePackageOneCell(param1);
         this._isItemsChanged = true;
      }
      
      public function get battleGold() : int
      {
         return this._dataProtector.readIndex(3);
      }
      
      public function onWarPanel_updateBangShenQi(param1:int, param2:String) : void
      {
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         this.shenQiPerson = param2;
         if(param1 == 0)
         {
            this.shenQiRate = 1;
            this.updateRuleWindow();
            return;
         }
         var _loc3_:Array = API.dataCenter.shenQiItems;
         if(!_loc3_)
         {
            this.shenQiRate = 1;
            this.updateRuleWindow();
            return;
         }
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length)
         {
            if(_loc3_[_loc5_].position != -100)
            {
               _loc4_ = int(_loc3_[_loc5_].itemId);
            }
            _loc5_++;
         }
         var _loc6_:Object = ImgUtil.getImg(ImgType.War,"shenqi");
         var _loc7_:Object = ObjectAccessor.getFromObject(_loc6_,"items");
         if(_loc7_)
         {
            for each(_loc10_ in _loc7_)
            {
               if(_loc10_.itemid == param1)
               {
                  _loc8_ = _loc10_;
               }
               if(_loc10_.itemid == _loc4_)
               {
                  _loc9_ = _loc10_;
               }
            }
            if(_loc9_)
            {
               if(_loc9_.expRateLeader < _loc8_.expRateNornal)
               {
                  this.shenQiRate = _loc8_.expRateNornal;
               }
               else
               {
                  this.shenQiRate = _loc9_.expRateLeader;
               }
            }
            else
            {
               this.shenQiRate = _loc8_.expRateNornal;
            }
         }
      }
      
      public function getHPMPItems(param1:String = "hp") : Array
      {
         var _loc2_:Array = null;
         if(this._isItemsChanged)
         {
            this._isItemsChanged = false;
            this._hpItems = this.getHPItems().sort(this.hpSortFunc);
            this._mpItems = this.getMPItems().sort(this.mpSortFunc);
         }
         if(param1 == "hp")
         {
            _loc2_ = this._hpItems;
         }
         else
         {
            _loc2_ = this._mpItems;
         }
         return _loc2_;
      }
      
      private function getZhongRenBiSaiAllTime(param1:int) : void
      {
         var _loc4_:* = undefined;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc2_:Date = new Date(param1 * 1000);
         var _loc3_:Object = ImgUtil.getImg(ImgType.WarWorldcup,"open");
         if(_loc3_)
         {
            this.zhongRenInfo.fightMiuntes = _loc3_["fightMinutes"];
            this.zhongRenInfo.preparationMiuntes = _loc3_["preparationMinutes"];
            this.zhongRenInfo.roundRestMinutes = _loc3_["roundRestMinutes"];
            _loc3_ = ObjectAccessor.getFromObject(_loc3_,["timePoints"]);
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = _loc4_["signBegin"];
               _loc6_ = _loc5_.split(" ");
               _loc7_ = String(_loc6_[0]).split("-");
               _loc8_ = int(_loc7_[0]);
               _loc9_ = int(_loc7_[1]);
               _loc10_ = int(_loc7_[2]);
               if(_loc2_.fullYear == _loc8_ && _loc2_.month + 1 == _loc9_ && _loc2_.date == _loc10_)
               {
                  this.zhongRenInfo.signBegin = this.zhongRenInfo.getStringTimeMilliseconds(_loc4_["signBegin"]);
                  this.zhongRenInfo.groupBegin = this.zhongRenInfo.getStringTimeMilliseconds(_loc4_["groupBegin"]);
                  this.zhongRenInfo.revivalBegin = this.zhongRenInfo.getStringTimeMilliseconds(_loc4_["revivalBegin"]);
                  this.zhongRenInfo.roundsBegin = this.zhongRenInfo.getStringTimeMilliseconds(_loc4_["roundsBegin"]);
                  break;
               }
            }
         }
      }
      
      public function useItem(param1:int, param2:int) : void
      {
         if(!API.skillHandler.isItemCooling(param2))
         {
            API.client.requestWarBag_useItem(param1,param2);
         }
      }
      
      private function onExitKuaFuZhan() : void
      {
         API.ui.content.setDOShow(UIConfig.BATTLE_RULE_WINDOW,false);
         API.ui.content.setDOShow(UIConfig.KUA_FU_PACKAGE,false);
         API.ui.content.setDOShow(UIConfig.KUA_FU_SERVERLIST_WINDOW,false);
      }
      
      public function get battleExp() : int
      {
         return this._dataProtector.readIndex(2);
      }
      
      public function setItemCooltime(param1:int, param2:int) : void
      {
         var _loc3_:ItemData = null;
         for each(_loc3_ in this.itemList)
         {
            if(_loc3_.coolType == param1 && ItemType.isItemXiaoHao(_loc3_.itemId))
            {
               API.skillHandler.setItemCooltime(_loc3_.itemId,param2 * 1000);
            }
         }
      }
      
      private function mpSortFunc(param1:*, param2:*) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1.mpR)
         {
            _loc3_ = param1.mpR * API.dataCenter.stats.maxMp / 100;
         }
         else
         {
            _loc3_ = int(param1.mp);
         }
         if(param2.mpR)
         {
            _loc4_ = param2.mpR * API.dataCenter.stats.maxMp / 100;
         }
         else
         {
            _loc4_ = int(param2.mp);
         }
         return _loc3_ < _loc4_ ? -1 : 1;
      }
      
      private function deletePackageOneCell(param1:int) : void
      {
         if(this.kuaFuPackage)
         {
            this.kuaFuPackage.deletePackageOneCell(param1);
         }
      }
      
      public function get isInKuaFuBattle() : Boolean
      {
         return this._dataProtector.readIndex(0) == 1;
      }
      
      public function onWar3V3_statics_during(param1:War3V3Statics) : void
      {
         if(!this.jingJiInfo)
         {
            this.updateSmallMapChar(param1);
         }
         var _loc2_:KuaFuJingJiInfoWindow = API.ui.content.windowMap[UIConfig.KUAFU_JINGJI_INFO_WINDOW];
         if(_loc2_)
         {
            _loc2_.setData(param1);
         }
         if(!this.jingJiInfo || this.jingJiInfo.blueFlagCnt != param1.blueFlagCnt)
         {
            this.updateJifen(param1.yellowFlagCnt,param1.blueFlagCnt);
         }
         this.jingJiInfo = param1;
      }
      
      public function onWarPanel_warServerInfo(param1:Array, param2:int) : void
      {
         this.serverList = param1;
         this.maxLoad = param2;
         if(!this.kuaFuChannelWindow)
         {
            this.showEnterBattleView();
         }
         if(this.kuaFuChannelWindow)
         {
            this.kuaFuChannelWindow.setData(param1,param2);
         }
      }
      
      public function onEnterBattle(param1:int) : void
      {
         this.battleChannel = param1;
         this.entetBattleTime = getTimer();
         API.ui.content.closeWindowOnEnterBattle();
         switch(this._channelType)
         {
            case KuaFuManager.CHANNELTYPE_KUA_FU:
               this.onEnterKuaFuZhan();
               break;
            case KuaFuManager.CHANNELTYPE_JINGJI:
               this.onEnterJingJiChang();
               break;
            case KuaFuManager.CHANNELTYPE_LIANSAI:
               this.onEnterLianSai();
         }
      }
      
      private function sureToPopWin(param1:Object) : void
      {
         API.client.requestWarWorldcup_playerLeave();
      }
      
      public function onWarWorldCup_popWin() : void
      {
         var _loc1_:String = LangUtil.get("ZHONGREN_PK_WIN");
         FamillyPopUpWindow.popUpWindow(_loc1_,null,this.sureToPopWin);
      }
      
      public function inKuaFuBattle() : Boolean
      {
         if(this.isInKuaFuBattle)
         {
            API.ui.addNotice(LangUtil.get("KUAFU_IN_BATTLE_PROMPT"));
         }
         return this.isInKuaFuBattle;
      }
      
      private function updateSmallMapChar(param1:War3V3Statics) : void
      {
         var _loc4_:PlayerStatics = null;
         var _loc5_:Character = null;
         if(!param1)
         {
            return;
         }
         var _loc2_:int = param1.arr ? int(param1.arr.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.arr[_loc3_];
            if(_loc4_.playerId == API.dataCenter.stats.id)
            {
               _loc5_ = API.player;
               if(this.isInKuaFuBattle)
               {
                  API.smallMapHandler.updateMyPlayerStat(_loc4_.team == KuaFuManager.YELLOW_TEAM ? 5 : 1);
               }
               else
               {
                  API.smallMapHandler.updateMyPlayerStat(5);
               }
            }
            else
            {
               _loc5_ = API.characterHandler.getCharacter(_loc4_.playerId);
               if(_loc5_)
               {
                  if(this.isInKuaFuBattle)
                  {
                     _loc5_.setCharState(_loc4_.team == KuaFuManager.YELLOW_TEAM ? 5 : 1);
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
      
      public function onWarPanel_updateWarChampionList(param1:Array) : void
      {
         if(this.kuaFuActivityWindow)
         {
            ProgressView.hideProgress(this.kuaFuActivityWindow);
            this.kuaFuActivityWindow.setKuaFuBattleData(param1);
         }
      }
      
      public function onOpenPvp_warfieldStat(param1:int, param2:String, param3:int) : void
      {
         if(this.battleRuleWindow)
         {
            this.battleRuleWindow.onOpenPvp_warfieldStat(param1,param2,param3);
         }
      }
      
      public function onWarBag_moveAndMergeItem(param1:MoveAndMergeInventoryItemInfo) : void
      {
         var _loc2_:ItemData = null;
         var _loc3_:int = 0;
         var _loc4_:int = int(this.itemList.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            if(this.itemList[_loc5_].position == param1.src)
            {
               _loc3_ = _loc5_;
            }
            else if(this.itemList[_loc5_].position == param1.dst)
            {
               _loc2_ = this.itemList[_loc5_];
            }
            _loc5_++;
         }
         var _loc6_:ItemData = this.itemList[_loc3_];
         if(!_loc6_ || !_loc2_)
         {
            return;
         }
         if(_loc6_.count + _loc2_.count > param1.total)
         {
            _loc6_.count = _loc6_.count + _loc2_.count - param1.total;
            this.updatePackageOneCell(_loc6_);
         }
         else
         {
            this.itemList.splice(_loc3_,1);
            this.deletePackageOneCell(param1.src);
         }
         _loc2_.count = param1.total;
         this.updatePackageOneCell(_loc2_);
         this._isItemsChanged = true;
      }
      
      public function set battleGold(param1:int) : void
      {
         this._dataProtector.writeIndex(3,param1);
      }
      
      public function onPaiHang_hideResult(param1:int, param2:int, param3:Array) : void
      {
         if(this.kuaFuActivityWindow)
         {
            ProgressView.hideProgress(this.kuaFuActivityWindow);
            this.kuaFuActivityWindow.setJingJiData(param3);
         }
      }
      
      public function showZhuWeiSureWindow(param1:Point, param2:WarWorldcupResultInfo) : void
      {
         var _loc3_:ZhongRenZhuWeiWindow = null;
         if(this.zhuWeiRound == 1)
         {
            if(this.isPopupZhuWeiView)
            {
               API.ui.content.setDOShow(UIConfig.ZHONGREN_ZHU_WEI_WINDOW,true);
               _loc3_ = API.ui.content.windowMap[UIConfig.ZHONGREN_ZHU_WEI_WINDOW];
               if(_loc3_)
               {
                  _loc3_.x = param1.x - _loc3_.width;
                  _loc3_.y = param1.y;
                  _loc3_.zhuWeiData = param2;
               }
            }
            else if(param2)
            {
               API.client.requestWarWorldcup_zhuWei(param2.charId);
            }
         }
         else if(this.zhuWeiRound == 2 && param2.charId == this.zhuWeiId)
         {
            API.client.requestWarWorldcup_enterZhuWei();
         }
      }
      
      private function getHPItems() : Array
      {
         var _loc1_:ConsumeData = null;
         var _loc3_:ItemData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in this.itemList)
         {
            if(ItemType.isItemXiaoHaoHp(_loc3_.itemId))
            {
               _loc1_ = _loc3_ as ConsumeData;
               if(_loc1_.isFitMe())
               {
                  _loc2_.push(_loc1_);
               }
            }
         }
         return _loc2_;
      }
      
      public function onWarPanel_updateAreaExpRate(param1:int) : void
      {
         this.expRate = param1;
         this.updateRuleWindow();
      }
      
      public function set battleJingHua(param1:int) : void
      {
         this._dataProtector.writeIndex(4,param1);
      }
      
      public function onWarPanel_updateGainInfo(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.battleExp = param1;
         this.battleGold = param3;
         this.battleJingHua = param4;
         this.jiFen = param2;
         if(this.kuaFuPackage)
         {
            this.kuaFuPackage.onWarPanel_updateGainInfo(param1,param2,param3,param4);
         }
      }
      
      public function set battleExp(param1:int) : void
      {
         this._dataProtector.writeIndex(2,param1);
      }
      
      public function onWarWorldCup_updateCupResults(param1:Array, param2:int, param3:int, param4:int, param5:int) : void
      {
         this.getZhongRenBiSaiAllTime(param2);
         this.zhongRenStartTime = param2;
         this.zhuWeiRound = param3;
         this.zhuWeiId = param4;
         var _loc6_:ZhongRenResultWindow = API.ui.content.windowMap[UIConfig.ZHONGREN_RESULT_WINDOW];
         if(_loc6_)
         {
            _loc6_.onWarWorldCup_updateCupResults(param1,param5);
         }
         var _loc7_:KuaFuActivityWindow = API.ui.content.windowMap[UIConfig.KUA_FU_ACTIVITY_WINDOW];
         if(_loc7_)
         {
            ProgressView.hideProgress(_loc7_);
            _loc7_.onWarWorldCup_updateCupResults(param1);
         }
      }
      
      public function getJingJiStat(param1:int) : int
      {
         var _loc4_:PlayerStatics = null;
         if(!this.jingJiInfo)
         {
            return 0;
         }
         var _loc2_:int = this.jingJiInfo.arr ? int(this.jingJiInfo.arr.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.jingJiInfo.arr[_loc3_];
            if(_loc4_.playerId == param1)
            {
               if(this.isInKuaFuBattle)
               {
                  return _loc4_.team == KuaFuManager.YELLOW_TEAM ? 5 : 1;
               }
               return 0;
            }
            _loc3_++;
         }
         return 0;
      }
      
      private function onEnterLianSai() : void
      {
         API.ui.content.setDOShow(UIConfig.KUA_FU_PACKAGE,false);
      }
      
      public function onWar3V3_SomeoneLeaveMatching(param1:int) : void
      {
         if(this.isJingJiApply)
         {
            this.isJingJiApply = false;
            API.ui.content.smallMapWindow.onPiPeiFail();
            if(!this.isInKuaFuBattle)
            {
               API.ui.addNotice(LangUtil.get("KUAFU_PIPEI_FAIL"));
            }
         }
      }
      
      public function set isInKuaFuBattle(param1:Boolean) : void
      {
         if(param1)
         {
            SpeedChecker.MAX_FORBID_NUM = 20;
         }
         else
         {
            SpeedChecker.MAX_FORBID_NUM = 30;
         }
         this._dataProtector.writeIndex(0,param1 ? 1 : 0);
      }
      
      public function set jiFen(param1:int) : void
      {
         this._dataProtector.writeIndex(1,param1);
      }
      
      private function setPlayerNameColorNow() : void
      {
         var _loc3_:PlayerStatics = null;
         var _loc4_:Character = null;
         if(!this.jingJiInfo)
         {
            return;
         }
         var _loc1_:int = this.jingJiInfo.arr ? int(this.jingJiInfo.arr.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.jingJiInfo.arr[_loc2_];
            if(_loc3_.playerId == API.dataCenter.stats.id)
            {
               _loc4_ = API.player;
               if(this.isInKuaFuBattle)
               {
                  _loc4_.setNameColor(_loc3_.team == KuaFuManager.YELLOW_TEAM ? UIConfig.UI_YELLOW : UIConfig.UI_BLUE);
               }
               else
               {
                  _loc4_.resetNameColor();
               }
            }
            else
            {
               _loc4_ = API.characterHandler.getCharacter(_loc3_.playerId);
               if(_loc4_)
               {
                  if(this.isInKuaFuBattle)
                  {
                     _loc4_.setNameColor(_loc3_.team == KuaFuManager.YELLOW_TEAM ? UIConfig.UI_YELLOW : UIConfig.UI_BLUE);
                  }
                  else
                  {
                     _loc4_.resetNameColor();
                  }
               }
            }
            _loc2_++;
         }
      }
      
      public function onWarWorldCup_popRule() : void
      {
         API.ui.content.setDOShow(UIConfig.KUA_FU_ACTIVITY_WINDOW,true);
         var _loc1_:KuaFuActivityWindow = API.ui.content.windowMap[UIConfig.KUA_FU_ACTIVITY_WINDOW];
         if(_loc1_)
         {
            _loc1_.changeToTab(2);
         }
      }
      
      private function updateJifen(param1:int, param2:int) : void
      {
         var _loc3_:KuaFuFlagScoreWindow = API.ui.content.windowMap[UIConfig.KUAFU_FLAG_SCORE_WINDOW];
         if(!_loc3_)
         {
            API.ui.content.setDOShow(UIConfig.KUAFU_FLAG_SCORE_WINDOW,true);
            _loc3_ = API.ui.content.windowMap[UIConfig.KUAFU_FLAG_SCORE_WINDOW];
            _loc3_.resize();
         }
         _loc3_.updateScore(param1,param2);
      }
      
      public function showKuaFuActivityWindow() : void
      {
         if(int(API.map.data.id).toString().substr(0,1) != "4")
         {
            API.ui.content.reverseDisplay(UIConfig.KUA_FU_ACTIVITY_WINDOW);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("KUAFU_IN_SHENQI_ERROR"));
         }
      }
      
      private function hpSortFunc(param1:*, param2:*) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1.hpR)
         {
            _loc3_ = param1.hpR * API.dataCenter.stats.maxHp / 100;
         }
         else
         {
            _loc3_ = int(param1.hp);
         }
         if(param2.hpR)
         {
            _loc4_ = param2.hpR * API.dataCenter.stats.maxHp / 100;
         }
         else
         {
            _loc4_ = int(param2.hp);
         }
         return _loc3_ < _loc4_ ? -1 : 1;
      }
      
      public function sureToCancelJingJiApply(param1:Function, ... rest) : void
      {
         var _loc3_:KuaFuJingJiSureWindow = null;
         if(this.isJingJiApply)
         {
            API.ui.content.setDOShow(UIConfig.KUAFU_JINGJI_SURE_WINDOW,true);
            _loc3_ = API.ui.content.windowMap[UIConfig.KUAFU_JINGJI_SURE_WINDOW];
            _loc3_.setCallBack(param1,rest);
         }
      }
      
      private function onExitLianSai() : void
      {
         API.ui.content.setDOShow(UIConfig.KUA_FU_PACKAGE,false);
         API.ui.content.setDOShow(UIConfig.ZHONGREN_DESCRIPTION_WINDOW,false);
      }
      
      private function updateRuleWindow() : void
      {
         if(this.battleRuleWindow)
         {
            this.battleRuleWindow.updateRuleText();
         }
      }
      
      public function showEnterBattleView() : void
      {
         if(this.canEnterBattle)
         {
            if(HuSongQuestManager.getInstance().enblePve())
            {
               return;
            }
            API.ui.content.setDOShow(UIConfig.KUA_FU_PACKAGE,true);
            API.ui.content.setDOShow(UIConfig.KUA_FU_SERVERLIST_WINDOW,true);
            API.ui.content.setDOShow(UIConfig.ITEM_WINDOW2_F,true);
            this.kuaFuPackage.x = (Config.STAGE_WIDTH - this.kuaFuPackage.width - this.serverListWindow.width - API.ui.content.itemFrame.width - 2) / 2;
            this.serverListWindow.x = this.kuaFuPackage.x + this.kuaFuPackage.width + 1;
            API.ui.content.itemFrame.x = this.serverListWindow.x + this.serverListWindow.width + 1;
            this.kuaFuPackage.y = this.serverListWindow.y = API.ui.content.itemFrame.y = (Config.STAGE_HEIGHT - this.kuaFuPackage.height) / 2;
         }
      }
      
      public function onExitBattle() : void
      {
         this.isInKuaFuBattle = false;
         this.onExitBattleNow();
      }
      
      public function onWar3V3_StartInfo(param1:int) : void
      {
         clearTimeout(this._timeId);
         this.isJingJiApply = false;
         this.team = param1;
      }
      
      public function get canEnterBattle() : Boolean
      {
         var _loc5_:int = 0;
         var _loc1_:int = 0;
         var _loc2_:Array = PetDataManage.getInstance().getList();
         var _loc3_:int = _loc2_ ? int(_loc2_.length) : 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = PetAddValue.getPetJieValue(_loc2_[_loc4_].itemId);
            if(_loc5_ > _loc1_)
            {
               _loc1_ = _loc5_;
            }
            _loc4_++;
         }
         if(API.dataCenter.stats.level < KUA_FU_LEVEL)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("KUAFU_ENTETBATTLE_PROMPT_1"),KUA_FU_LEVEL));
            return false;
         }
         if(_loc1_ < KUA_FU_PET_STAGE)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("KUAFU_ENTETBATTLE_PROMPT_2"),KUA_FU_PET_STAGE));
            return false;
         }
         if(!FamillyManager.getInstance().hasFamilly)
         {
            API.ui.addNotice(LangUtil.get("KUAFU_ENTETBATTLE_PROMPT_3"));
            return false;
         }
         return true;
      }
      
      public function set channelType(param1:int) : void
      {
         if(param1 == 0)
         {
            this._tempChannelType = this._channelType;
         }
         this._channelType = param1;
         this.isInKuaFuBattle = this._channelType != 0;
      }
      
      public function get battleJingHua() : int
      {
         return this._dataProtector.readIndex(4);
      }
      
      private function getMPItems() : Array
      {
         var _loc1_:ConsumeData = null;
         var _loc3_:ItemData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in this.itemList)
         {
            if(ItemType.isItemXiaoHaoMp(_loc3_.itemId))
            {
               _loc1_ = _loc3_ as ConsumeData;
               if(_loc1_.isFitMe())
               {
                  _loc2_.push(_loc1_);
               }
            }
         }
         return _loc2_;
      }
      
      private function joinHandler(param1:CueEvent) : void
      {
         API.ui.content.setDOShow(UIConfig.ZHONGREN_JOIN_WINDOW,true);
         var _loc2_:ZhongRenJoinWindow = API.ui.content.windowMap[UIConfig.ZHONGREN_JOIN_WINDOW];
         if(_loc2_)
         {
            _loc2_.setData(param1.data as int);
         }
      }
      
      public function get jiFen() : int
      {
         return this._dataProtector.readIndex(1);
      }
      
      public function get serverListWindow() : KuaFuServerListWindow
      {
         return API.ui.content.windowMap[UIConfig.KUA_FU_SERVERLIST_WINDOW];
      }
      
      public function onWarBag_addItem(param1:int, param2:IItem) : void
      {
         var _loc3_:ItemData = ItemFactory.IItem2ItemData(param2);
         _loc3_.position = param1;
         this.itemList.push(_loc3_);
         this.updatePackageOneCell(_loc3_);
         this._isItemsChanged = true;
      }
      
      public function onWar3V3_CountDown(param1:int, param2:int) : void
      {
         if(param2 == 0)
         {
            this.isJingJiApply = true;
            API.ui.content.closeRemitKuafu3v3Window();
            API.ui.content.smallMapWindow.piPeiDuiWu(param1);
         }
         else if(param2 == 1)
         {
            API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("START_3V3_DAOJISHI"));
         }
         else if(param2 == 2)
         {
            API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("ENDING_3V3_DAOJISHI"));
         }
      }
      
      public function get channelType() : int
      {
         return this._channelType;
      }
      
      private function onExitBattleNow() : void
      {
         API.ui.content.onExiteBattle();
         FamillyManager.getInstance().onExitKuaFu();
         RelationShipHandler.getInstance().onPartyDisband(0,0);
         switch(this._tempChannelType)
         {
            case KuaFuManager.CHANNELTYPE_KUA_FU:
               this.onExitKuaFuZhan();
               break;
            case KuaFuManager.CHANNELTYPE_JINGJI:
               this.onExitJingJiChang();
               break;
            case KuaFuManager.CHANNELTYPE_LIANSAI:
               this.onExitLianSai();
         }
         this._tempChannelType = this._channelType;
      }
      
      public function get battleRuleWindow() : BattleRuleWindow
      {
         return API.ui.content.windowMap[UIConfig.BATTLE_RULE_WINDOW];
      }
      
      public function viewCharInfo(param1:int) : void
      {
         if(Boolean(this.currentCharInfo) && this.currentCharInfo.cid == param1)
         {
            API.client.onCharInfo(this.currentCharInfo);
            this.viewCharId = -1;
         }
         else
         {
            this.viewCharId = param1;
         }
      }
      
      private function updatePackageOneCell(param1:ItemData) : void
      {
         if(this.kuaFuPackage)
         {
            this.kuaFuPackage.updatePackageOneCell(param1);
         }
      }
      
      public function showKuaFuPackageWindow() : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUA_FU_PACKAGE);
         if(this.kuaFuPackage && this.kuaFuPackage.parent)
         {
            API.client.requestWarPanel_getGainInfo();
         }
      }
      
      public function onWarWorldCup_getInvicible(param1:int) : void
      {
         API.ui.content.setDOShow(UIConfig.ZHONGREN_DESCRIPTION_WINDOW,true);
         var _loc2_:ZhongRenDescriptionWindow = API.ui.content.windowMap[UIConfig.ZHONGREN_DESCRIPTION_WINDOW];
         if(_loc2_)
         {
            _loc2_.onWarWorldCup_getInvicible(param1);
            _loc2_.resize();
         }
      }
      
      public function get kuaFuResultWindow() : KuaFuJingJiResultWindow
      {
         return API.ui.content.windowMap[UIConfig.KUAFU_JINGJI_RESULT_WINDOW];
      }
      
      public function get kuaFuActivityWindow() : KuaFuActivityWindow
      {
         return API.ui.content.windowMap[UIConfig.KUA_FU_ACTIVITY_WINDOW];
      }
      
      public function setPlayerNameColor() : void
      {
         CallaterManager.callater(this.setPlayerNameColorNow);
      }
      
      public function onWarBag_updateItem(param1:int, param2:IItem) : void
      {
         var _loc3_:ItemData = ItemFactory.IItem2ItemData(param2);
         _loc3_.position = param1;
         var _loc4_:int = int(this.itemList.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            if(this.itemList[_loc5_].position == param1)
            {
               this.itemList.splice(_loc5_,1,_loc3_);
               break;
            }
            _loc5_++;
         }
         this.updatePackageOneCell(_loc3_);
      }
      
      public function setCoolDownEffect(param1:int, param2:int, param3:int) : void
      {
         if(this.kuaFuPackage)
         {
            this.kuaFuPackage.setCoolDownEffect(param1,param2,param3);
         }
      }
   }
}

