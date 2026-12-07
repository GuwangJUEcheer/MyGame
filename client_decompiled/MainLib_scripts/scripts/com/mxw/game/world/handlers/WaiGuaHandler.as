package com.mxw.game.world.handlers
{
   import com.mxw.app.AppHandler;
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.IItem;
   import com.mxw.data.npc.NPCTalkCmdType;
   import com.mxw.game.world.World;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class WaiGuaHandler extends AbstractHandler
   {
      
      public var autoSellEquip:Boolean = false;
      
      public var equipStars:int = 4;
      
      private var _type:int;
      
      private var _loopQuest:QuestInfoData;
      
      private var _findNpc:int = -1;
      
      private var _tempId:int;
      
      private var _transferTime:Number = 0;
      
      public var questType:String = "";
      
      private var _standTime:Number = 0;
      
      public var isAuToQuest:Boolean;
      
      private var _callaterTime:int = 1300;
      
      private var _flag:Dictionary;
      
      public var isDebug:Boolean = false;
      
      public var useCash:Boolean = false;
      
      private var _lastQuestStauts:int = -1;
      
      private var _isFirst:Boolean = true;
      
      private var _requetCount:int = 0;
      
      private var _transferMapId:int;
      
      private var _requestItem:Object;
      
      private var _isTransfering:Boolean = false;
      
      public var autoBuyDrug:Boolean = false;
      
      private var _currentLoopId:int;
      
      public var autoTransfer:Boolean = false;
      
      private var _tempId2:int;
      
      private var _lastTime:int;
      
      private var _pathFinding:Boolean;
      
      private var _timeId:int;
      
      private const MAX_TIME:int = 60000;
      
      public var equipAptitude:int = 2;
      
      public var isConnected:Boolean = false;
      
      public function WaiGuaHandler()
      {
         super();
      }
      
      public static function getInstance() : WaiGuaHandler
      {
         return InstanceManager.createSingletonInstance(WaiGuaHandler);
      }
      
      private function startToCatchPet() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         for each(_loc1_ in this._loopQuest.pets)
         {
            _loc2_ = int(_loc1_["map"]);
            _loc3_ = int(_loc1_["mob"]);
            this.findPath(2,_loc3_,_loc2_);
         }
      }
      
      public function stop(param1:String) : void
      {
         if(this.questType != param1)
         {
            return;
         }
         this.isAuToQuest = false;
         this._flag = null;
         this._requestItem = null;
         this._findNpc = -1;
         this._currentLoopId = -1;
         this._isTransfering = false;
         this.reset();
         API.ui.content.questBtn.text = "start";
         API.ui.content.questBtn.selected = false;
         API.ui.content.closeNPCWindow();
         if(this._loopQuest)
         {
            AppHandler.getInstance().sendQuestStatus(this._loopQuest.order,this._loopQuest.totalOrder,false,this._loopQuest.questType);
         }
         this._loopQuest = null;
      }
      
      public function autoGetXiuXing(param1:Boolean) : void
      {
         SwitchController.AUTOGET_XIUXING = param1;
      }
      
      public function autoBuyLaMian() : void
      {
         if(Boolean(!this.autoBuyDrug) || Boolean(API.dataCenter.isPackgeFull()) || API.dataCenter.cocoNuts < 99 * 20)
         {
            return;
         }
         API.client.requestNpcShopBuyXiaoHao(true);
         API.ui.content.removeMessageTipPane2(MessageTipPane2.TYPE_HP_PILL_SHORTAGE);
      }
      
      private function callaterFindPath() : void
      {
         clearTimeout(this._timeId);
         this._pathFinding = true;
         this.findPathNow(this._type,this._tempId,this._tempId2);
      }
      
      public function autoBuyItemFromSC(param1:CashItemInfo) : void
      {
         if(!this.isAuToQuest)
         {
            return;
         }
         if(Boolean(param1) && param1.itemid == this._requestItem.id)
         {
            this._timeId = setTimeout(this.callaterAutoBuyItemFromSC,this._callaterTime,param1);
         }
      }
      
      public function autoBuyItemFromSD() : void
      {
         if(!this.isAuToQuest)
         {
            return;
         }
         if(this._requestItem)
         {
            this._timeId = setTimeout(this.callaterAutoBuyItemFromSD,this._callaterTime);
         }
      }
      
      public function autoTalkToNpc(param1:int, param2:Object) : void
      {
         if(!this.isAuToQuest)
         {
            return;
         }
         this._timeId = setTimeout(this.callaterTalkToNPC,this._callaterTime,param1,param2);
      }
      
      private function startToFindNpc() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         for each(_loc1_ in this._loopQuest.npcs)
         {
            _loc2_ = int(_loc1_["id"]);
            if(_loc2_)
            {
               this._findNpc = _loc2_;
               this.findPath(3,_loc2_,0);
               break;
            }
         }
      }
      
      public function onOfflineDaZuo() : void
      {
         API.client.requestStartHangOff();
      }
      
      public function set loopQuest(param1:QuestInfoData) : void
      {
         if(Boolean(param1) && param1.questType == this.questType)
         {
            this._loopQuest = param1;
            this._currentLoopId = this._loopQuest.order;
         }
      }
      
      private function callaterAutoBuyItemFromSC(param1:CashItemInfo) : void
      {
         clearTimeout(this._timeId);
         var _loc2_:int = param1.nowPrice * this._requestItem.count;
         if(Boolean(param1.isLiJin) && API.dataCenter.bandMoney >= _loc2_)
         {
            API.client.requestShopping(1,param1.sn,this._requestItem.count);
         }
         else if(API.dataCenter.cashMoney >= _loc2_)
         {
            API.client.requestShopping(0,param1.sn,this._requestItem.count);
         }
         else
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("BUYEQP_WINDOW_LACK_BALANCE"),LangUtil.get("COIN")));
            this.stop(this.questType);
         }
      }
      
      private function callaterAutoBuyItemFromSD() : void
      {
         clearTimeout(this._timeId);
         API.client.requestNPCShopBuyItem(this._requestItem.id,this._requestItem.count);
      }
      
      public function popUpTuiJianWidnow() : void
      {
         if(this._isFirst && API.dataCenter.stats.level >= 55 && Config.isTuiJianWaSai)
         {
            this._isFirst = false;
            if(!AppHandler.getInstance().isWasai())
            {
               setTimeout(this.callterPopUpWindow,1000);
            }
         }
      }
      
      public function autoSwitchSkill(param1:Boolean, param2:int) : void
      {
         SwitchController.AUTO_SWITCH_SKILL_TIME = param2 < 200 ? 200 : param2;
         SwitchController.AUTO_SWITCH_SKILL = param1;
      }
      
      private function reset() : void
      {
         this._lastQuestStauts = -1;
         this._lastTime = 0;
      }
      
      private function callaterTalkToNPC(param1:int, param2:Object) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         clearTimeout(this._timeId);
         if(param2.hasOwnProperty("selection"))
         {
            _loc3_ = param2.selection;
            for each(_loc4_ in _loc3_)
            {
               if(QuestDataManager.getInstance().getQuestType(_loc4_.tag.quest) != this.questType)
               {
                  continue;
               }
               switch(_loc4_.tag.status)
               {
                  case 0:
                     API.client.requestNPCMoreTalkEx(NPCTalkCmdType.SELECTION,int(_loc4_.value));
                     break;
                  case 1:
                     break;
                  case 2:
                     API.client.requestNPCMoreTalkEx(NPCTalkCmdType.SELECTION,int(_loc4_.value));
                     if(!this.isHasSubObject(this._loopQuest.equips))
                     {
                        this.onCompeleteQuest();
                     }
                     break;
                  case 3:
                  case 4:
                     API.client.requestNPCMoreTalkEx(NPCTalkCmdType.SELECTION,int(_loc4_.value));
               }
            }
         }
         if(param2.hasOwnProperty("menu"))
         {
            if(Boolean(this._requestItem) && param1 == this._requestItem["npc"])
            {
               API.client.requestNPCMoreTalkEx(NPCTalkCmdType.MENU,param2.menu[0].value);
            }
         }
         if(param2.hasOwnProperty("commit"))
         {
            API.client.requestNPCMoreTalkEx(NPCTalkCmdType.COMMIT,param2.commit[0].value);
            this.onCompeleteQuest();
         }
         if(param1 == this._findNpc)
         {
            API.client.requestNPCMoreTalkEx(NPCTalkCmdType.NEXT,1);
         }
      }
      
      public function onPackFull() : void
      {
         var _loc1_:IItem = null;
         if(this.autoSellEquip && Boolean(API.dataCenter.isPackgeFull()))
         {
            for each(_loc1_ in API.dataCenter.commonItems)
            {
               if(ItemType.isItemAZhuangBei(_loc1_.itemId))
               {
                  if(CocoEquip(_loc1_).aptitude <= this.equipAptitude && CocoEquip(_loc1_).strengthLevel <= this.equipStars)
                  {
                     API.client.requestNpcShopSellAllNormalEquips(this.equipAptitude,this.equipStars);
                     API.ui.content.removeMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
                     break;
                  }
               }
            }
         }
      }
      
      public function start(param1:String) : void
      {
         this.stop(this.questType);
         this.questType = param1;
         this.isAuToQuest = true;
         this._flag = new Dictionary(true);
         this._requestItem = null;
         this._findNpc = -1;
         this.loopQuest = this.getLoopQuestFromNotAccepted();
         if(!this._loopQuest)
         {
            this.loopQuest = this.getLoopQuestFromAccepted();
         }
         if(this._loopQuest)
         {
            API.ui.content.questBtn.text = "stop";
            API.ui.content.questBtn.selected = true;
            if(this._loopQuest.status == QuestInfoData.STATUS_NOT_ACCEPTED)
            {
               this.acceptQuest();
            }
            else if(this._loopQuest.status == QuestInfoData.STATUS_COMPLETED)
            {
               this.handQuest();
            }
            else
            {
               this.startQuest();
            }
            AppHandler.getInstance().sendQuestStatus(this._loopQuest.order,this._loopQuest.totalOrder,true,this._loopQuest.questType);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("AUTO_LOOP_QUEST_PROMPT"));
         }
      }
      
      private function isHasSubObject(param1:Object) : Boolean
      {
         var _loc2_:Object = null;
         if(param1)
         {
            var _loc3_:int = 0;
            var _loc4_:* = param1;
            for each(_loc2_ in _loc4_)
            {
               return true;
            }
         }
         return false;
      }
      
      private function findPathNow(param1:int, param2:int, param3:int = 0) : void
      {
         switch(param1)
         {
            case 1:
               this.movePlayerToMap(param2);
               break;
            case 2:
               this.pathFindToMob(param2,param3);
               break;
            case 3:
               this.movePlayerToNpc(param2);
         }
      }
      
      private function getLoopQuestFromAccepted() : QuestInfoData
      {
         var _loc4_:QuestInfoData = null;
         var _loc1_:Array = QuestDataManager.getInstance().startQuestions;
         var _loc2_:int = _loc1_ ? int(_loc1_.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if(_loc4_.questType == this.questType)
            {
               return _loc4_;
            }
            _loc3_++;
         }
         return null;
      }
      
      public function hasWaSaiStr(param1:String) : Boolean
      {
         if(param1)
         {
            if(param1.search(/\<wasai/) != -1 && param1.search(/\<\/wasai\>/) != -1)
            {
               return true;
            }
         }
         return false;
      }
      
      private function movePlayerToNpc(param1:int) : void
      {
         if(Boolean(World.getInstance().player.currFoothold) && [MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
         {
            World.getInstance().player.movementAction = MovementAction.STAND;
         }
         API.guajiHandler.isStart = false;
         API.targetHandler.toAttackAnemy = false;
         API.characterHandler.MovePlayerToNpc(param1);
      }
      
      public function onBeforeTalkToNpc(param1:int) : void
      {
         if(!this.isAuToQuest)
         {
            return;
         }
      }
      
      private function findPath(param1:int, param2:int, param3:int = 0) : void
      {
         this._type = param1;
         this._tempId = param2;
         this._tempId2 = param3;
         var _loc4_:int = param2;
         if(param1 == 2)
         {
            _loc4_ = param3;
         }
         else if(param1 == 3)
         {
            _loc4_ = StringTool.getNpcLocation(param2);
         }
         if(this.autoTransfer)
         {
            this.transferPlayer(_loc4_);
         }
         else
         {
            this.findPathNow(param1,param2,param3);
         }
      }
      
      public function onConnectSuccess() : void
      {
         this.isConnected = true;
         if(API.ui.content.itemFrame)
         {
            API.ui.content.itemFrame.updateDisplayList();
         }
      }
      
      public function trackerQuest(param1:String) : void
      {
         if(this.isDebug)
         {
            API.ui.content.questLog.text += param1 + "\r";
            TextField(API.ui.content.questLog).scrollV = TextField(API.ui.content.questLog).textHeight;
         }
      }
      
      public function onOfflineChat(param1:Boolean, param2:String) : void
      {
         var _loc5_:String = null;
         var _loc3_:Boolean = false;
         var _loc4_:int = Config.waisaiCfg.indexOf("offlineChat");
         if(_loc4_ != -1)
         {
            _loc5_ = Config.waisaiCfg.substr(_loc4_,13);
            _loc3_ = int(_loc5_.split(":")[1]) == 1;
         }
         if(param1 && _loc3_)
         {
            API.client.requestWisperToAllFriends(param2);
         }
      }
      
      private function getLoopQuestFromNotAccepted() : QuestInfoData
      {
         var _loc4_:QuestInfoData = null;
         var _loc1_:Array = QuestDataManager.getInstance().waitQuestions;
         var _loc2_:int = _loc1_ ? int(_loc1_.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if(_loc4_.questType == this.questType)
            {
               return _loc4_;
            }
            _loc3_++;
         }
         return null;
      }
      
      private function startToCollectEquips() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:* = this._loopQuest.equips;
         for each(_loc1_ in _loc3_)
         {
            if(API.dataCenter.isBagExistItem(_loc1_.id) >= _loc1_.count)
            {
               this.handQuest();
            }
            else if(_loc1_["npc"])
            {
               this._requestItem = _loc1_;
               this.findPath(3,_loc1_["npc"],0);
            }
            else if(Boolean(_loc1_["mob"]) && Boolean(_loc1_["map"]))
            {
               this.findPath(2,_loc1_["mob"],_loc1_["map"]);
            }
         }
      }
      
      private function startToKillMobs() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:* = this._loopQuest.mobs;
         for each(_loc1_ in _loc5_)
         {
            _loc2_ = int(_loc1_["map"]);
            _loc3_ = int(_loc1_["id"]);
            this.findPath(2,_loc3_,_loc2_);
         }
      }
      
      public function replaceWaSaiStr(param1:String) : String
      {
         var _loc2_:RegExp = null;
         if(param1)
         {
            _loc2_ = /\<wasai/;
            param1 = param1.replace(_loc2_,"<u><a");
            _loc2_ = /href=\'/;
            param1 = param1.replace(_loc2_,"href=\'event:[wasai]");
            _loc2_ = /href=\"/;
            param1 = param1.replace(_loc2_,"href=\"event:[wasai]");
            _loc2_ = /\<\/wasai\>/;
            param1 = param1.replace(_loc2_,"</a></u>");
         }
         return param1;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Character = null;
         if(!this.isAuToQuest || !this._loopQuest)
         {
            this.reset();
            return;
         }
         if(this._lastQuestStauts == this._loopQuest.status)
         {
            if(this._lastTime >= this.MAX_TIME)
            {
               if([MovementAction.SIT0,MovementAction.SIT1].indexOf(API.player.movementAction) != -1)
               {
                  this.reStart();
               }
               else
               {
                  this._lastTime = 0;
               }
            }
            else
            {
               this._lastTime += param1;
            }
         }
         else
         {
            this._lastQuestStauts = this._loopQuest.status;
            this._lastTime = 0;
         }
         if(this._isTransfering)
         {
            if(this._transferTime < 3000)
            {
               this._transferTime += param1;
            }
            else
            {
               API.client.requestMoveToMapPortal(this._transferMapId,0,true);
               this._transferTime = 0;
            }
         }
         if(this._pathFinding)
         {
            _loc2_ = World.getInstance().player;
            if(_loc2_.isPathFinding() || GuajiHandler.getInstance().isStart)
            {
               this._pathFinding = false;
               this._standTime = 0;
               return;
            }
            if(!_loc2_.isPathFinding())
            {
               if(this._standTime < 5000)
               {
                  this._standTime += param1;
               }
               else
               {
                  this.findPathNow(this._type,this._tempId,this._tempId2);
                  this._pathFinding = false;
                  this._standTime = 0;
               }
            }
            else
            {
               this._standTime = 0;
               this._pathFinding = false;
            }
         }
      }
      
      public function get loopQuest() : QuestInfoData
      {
         return this._loopQuest;
      }
      
      private function onCompeleteQuest() : void
      {
         if(this._currentLoopId >= this._loopQuest.totalOrder)
         {
            this.stop(this.questType);
         }
      }
      
      public function openWasai() : Boolean
      {
         var _loc3_:String = null;
         var _loc1_:Boolean = false;
         var _loc2_:int = Config.waisaiCfg.indexOf("openWaisai");
         if(_loc2_ != -1)
         {
            _loc3_ = Config.waisaiCfg.substr(_loc2_,12);
            _loc1_ = int(_loc3_.split(":")[1]) == 1;
         }
         return _loc1_;
      }
      
      public function autoSendMsgWorld(param1:String) : void
      {
         API.ui.content.chatPane.autoSendMsgWorld(param1);
      }
      
      private function transferPlayer(param1:int) : void
      {
         if(!this._isTransfering)
         {
            if(param1 == API.map.data.id)
            {
               this.findPathNow(this._type,this._tempId,this._tempId2);
            }
            else
            {
               if(API.player.isDie)
               {
                  return;
               }
               if(API.dataCenter.isBagExistItem(StringTool.getmapmoveInfo().itemid) == 0 && !API.dataCenter.isVIP)
               {
                  this.findPathNow(this._type,this._tempId,this._tempId2);
               }
               else if(API.map.nowInCopy)
               {
                  this.findPathNow(this._type,this._tempId,this._tempId2);
               }
               else if(API.map.nowInZhanChang)
               {
                  this.findPathNow(this._type,this._tempId,this._tempId2);
               }
               else
               {
                  API.guajiHandler.isStart = false;
                  this.callaterTransferPlayer(param1);
               }
            }
         }
      }
      
      private function pathFindToMob(param1:int, param2:int) : void
      {
         API.guajiHandler.isStart = false;
         API.targetHandler.toAttackAnemy = false;
         PathPindingGuajiHandler.getInstance().pathFindToMob(param2,param1);
      }
      
      private function startQuest() : void
      {
         if(!this._flag)
         {
            return;
         }
         if(!this._flag[this._currentLoopId + "1"])
         {
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this._loopQuest.questId);
            this._flag[this._currentLoopId + "1"] = true;
            if(this.isHasSubObject(this._loopQuest.mobs))
            {
               this.startToKillMobs();
            }
            else if(this.isHasSubObject(this._loopQuest.items))
            {
               this.startToCollectItems();
            }
            else if(this.isHasSubObject(this._loopQuest.equips))
            {
               this.startToCollectEquips();
            }
            else if(this.isHasSubObject(this._loopQuest.npcs))
            {
               this.startToFindNpc();
            }
            else if(this.isHasSubObject(this._loopQuest.pets))
            {
               this.startToCatchPet();
            }
            else
            {
               this.handQuest();
            }
         }
      }
      
      private function handQuest() : void
      {
         this._timeId = setTimeout(this.callaterHandQuest,this._callaterTime);
      }
      
      public function onTransferSuccess() : void
      {
         if(this.isAuToQuest && this._isTransfering)
         {
            this._isTransfering = false;
            this._timeId = setTimeout(this.callaterFindPath,5000);
         }
      }
      
      private function acceptQuest() : void
      {
         this._timeId = setTimeout(this.calaterAcceptQuest,this._callaterTime);
      }
      
      public function onConnectFail() : void
      {
         this.isConnected = false;
         this.useCash = this.autoTransfer = this.autoBuyDrug = this.autoSellEquip = false;
         SwitchController.AUTOGET_XIUXING = false;
         API.skillHandler.autoUpgradeSkill = false;
         SwitchController.AUTO_SWITCH_SKILL = false;
         if(API.ui.content.itemFrame)
         {
            API.ui.content.itemFrame.updateDisplayList();
         }
         this.stop(this.questType);
      }
      
      private function callaterTransferPlayer(param1:int) : void
      {
         clearTimeout(this._timeId);
         this._isTransfering = true;
         this._transferMapId = param1;
         API.client.requestMoveToMapPortal(param1,0,true);
      }
      
      private function startToCollectItems() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:* = this._loopQuest.items;
         for each(_loc1_ in _loc3_)
         {
            if(API.dataCenter.isBagExistItem(_loc1_.id) >= _loc1_.count)
            {
               this.handQuest();
            }
            else if(_loc1_["npc"])
            {
               this._requestItem = _loc1_;
               this.findPath(3,_loc1_["npc"],0);
            }
            else if(Boolean(_loc1_["mob"]) && Boolean(_loc1_["map"]))
            {
               this.findPath(2,_loc1_["mob"],_loc1_["map"]);
            }
            else if(_loc1_["cash"])
            {
               if(this.useCash)
               {
                  this._requestItem = _loc1_;
                  API.client.requestCashItemInfo(this._requestItem.id);
               }
               else
               {
                  API.ui.addNotice("需要购买商城道具，无法开启自动循环任务");
                  this.stop(this.questType);
               }
            }
         }
      }
      
      private function callterPopUpWindow() : void
      {
         FamillyPopUpWindow.popUpWindow(LangUtil.get("AUTOLOOPQUEST_PROMPT"),null,null,LangUtil.get("AUTOLOOPQUEST_NOTNEED_BUTTON"),this.callBackOkHandler,LangUtil.get("AUTOLOOPQUEST_NEED_BUTTON"),false);
      }
      
      private function callaterHandQuest() : void
      {
         clearTimeout(this._timeId);
         if(!this._flag)
         {
            return;
         }
         if(!this._flag[this._currentLoopId + "2"])
         {
            this._flag[this._currentLoopId + "2"] = true;
            this._findNpc = -1;
            this._requestItem = null;
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this._loopQuest.questId);
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,this._loopQuest.questId);
            this.findPath(3,this._loopQuest.endNpcId);
         }
      }
      
      public function onQuestInfoChanged(param1:QuestInfoData) : void
      {
         if(!this.isAuToQuest)
         {
            return;
         }
         if(Boolean(param1) && param1.questType == this.questType)
         {
            this.loopQuest = param1;
            if(this._loopQuest.status == QuestInfoData.STATUS_NOT_ACCEPTED)
            {
               this.acceptQuest();
            }
            else if(this._loopQuest.status == QuestInfoData.STATUS_COMPLETED)
            {
               this.handQuest();
            }
            else
            {
               this.startQuest();
            }
         }
      }
      
      public function autoUpgradeSkill(param1:Boolean) : void
      {
         API.skillHandler.autoUpgradeSkill = param1;
      }
      
      private function callBackOkHandler(param1:Object) : void
      {
         Util.goURL(Config.WaSaiUrl);
      }
      
      public function autoBuyNiuNai() : void
      {
         if(Boolean(!this.autoBuyDrug) || Boolean(API.dataCenter.isPackgeFull()) || API.dataCenter.cocoNuts < 99 * 20)
         {
            return;
         }
         API.client.requestNpcShopBuyXiaoHao(false);
         API.ui.content.removeMessageTipPane2(MessageTipPane2.TYPE_MP_PILL_SHORTAGE);
      }
      
      private function movePlayerToMap(param1:int) : void
      {
         API.guajiHandler.isStart = false;
         API.targetHandler.toAttackAnemy = false;
         API.characterHandler.MovePlayerToMap(param1);
      }
      
      private function calaterAcceptQuest() : void
      {
         clearTimeout(this._timeId);
         if(!this._flag)
         {
            return;
         }
         API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,this._loopQuest.questId);
         if(!this._flag[this._currentLoopId + "0"])
         {
            this._flag[this._currentLoopId + "0"] = true;
            AppHandler.getInstance().sendQuestStatus(this._loopQuest.order,this._loopQuest.totalOrder,true,this._loopQuest.questType);
            this.findPath(3,this._loopQuest.npcId);
         }
      }
      
      private function reStart() : void
      {
         if(this._requetCount < this._loopQuest.totalOrder * 0.2)
         {
            this.reset();
            this.start(this.questType);
            ++this._requetCount;
         }
         else
         {
            this.stop(this.questType);
            this._requetCount = 0;
         }
      }
   }
}

