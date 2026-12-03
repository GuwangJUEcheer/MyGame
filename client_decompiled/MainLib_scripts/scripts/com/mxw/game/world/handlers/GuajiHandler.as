package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.GuaJiSettingInfoData;
   import com.mxw.common.data.items.ConsumeData;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ArrayAD;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.tools.ItemType;
   import com.mxw.data.SkillReqTable;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.IItem;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.game.world.dropItems.DropItemSprite;
   import com.mxw.map.Map;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.Pet;
   import com.mxw.roles.controllers.KeyController;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.skills.SkillExecute;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import com.mxw.skills.skills.CommonAttack;
   import com.mxw.uifl.controls.ReliveWindow;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.controls.vip.VIPManager;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.Graphics;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class GuajiHandler extends AbstractHandler
   {
      
      private static const AUTO_SELL_INTERVAL:int = 500;
      
      private static const AUTO_UPGRADE_SKILL_INTERVAL:int = 1500;
      
      private static const AUTO_START_WARMUP:int = 800;
      
      private static const AUTO_HEAL_TRIGGER_RATIO:Number = 0.98;
      
      private static const AUTO_PARTY_HEAL_TRIGGER_PERCENT:int = 98;
      
      private static const WRONG_TARGET_RETRY_TIME:int = 1500;
      
      private var pastTime2:uint = 0;
      
      public var autoToCity:Boolean;
      
      private var _autoSellElapsed:int = 0;
      
      private var _autoSellEquip:Boolean = false;
      
      private var _autoUpgradeSkill:Boolean = false;
      
      private var _autoUpgradeSkillElapsed:int = 0;
      
      private var _isStart:Boolean = false;
      
      protected var statusTxt:TextField;
      
      public var isPickRecovery:Boolean;
      
      public var isPickMoney:Boolean;
      
      private var _toPickItems:Array;
      
      private var _percentMP:Number;
      
      private var _IsgoingHome:Boolean = false;
      
      private var _ignoreBattleTimeLimit:Boolean = false;
      
      private var _restoreAutoUpgradeSkill:Boolean = false;
      
      public var equipLevel:int;
      
      public var isPickEtc:Boolean;
      
      private var _fightArea:Rectangle;
      
      public var isUseBuff1:Boolean = false;
      
      public var isUseBuff2:Boolean = false;
      
      public var isUseBuff3:Boolean = false;
      
      public var isUseBuff4:Boolean = false;
      
      public var isUseBuff5:Boolean = false;
      
      public var isPickQuest:Boolean;
      
      protected var justComplete:Boolean = true;
      
      private var startPoint:Point;
      
      private var _lockMobId:int = -1;
      
      public var autoAlive:Boolean;
      
      private var i:int = 0;
      
      public var keepAwayFromBoss:Boolean;
      
      public var equipJob:int;
      
      public var useDoubleZQ:Boolean;
      
      public var isPetEat:Boolean;
      
      private var tempWrongTargets:Dictionary = new Dictionary();
      
      private var _percentHP:Number;
      
      private var wrongTargets:Dictionary = new Dictionary();
      
      private var _isCding:Boolean = false;
      
      private var dataCenter:DataCenter = DataCenter.getInstance();
      
      private var hpItems:Array;
      
      public var useHPType:int = 1;
      
      private var _lockMapId:int = -1;
      
      public var equipQuality:int;
      
      private var _totalTime:Number;
      
      public var pathFindTarget:*;
      
      private var _isPick:Boolean = true;
      
      public var isPickMaterial:Boolean;
      
      public var useMPType:int = 1;
      
      public var useDoubleExp:Boolean;
      
      private var _guaJiTip:MCFromDatDefine;
      
      public var useDoublePetExp:Boolean;
      
      public var isPickEqp:Boolean;
      
      private var mpItems:Array;
      
      private var _isSendBuff:Boolean;
      
      protected var status:String;
      
      protected var pastTime:int = 0;
      
      private var _previousAutoUpgradeSkill:Boolean = false;
      
      public function GuajiHandler()
      {
         super();
      }
      
      public static function getInstance() : GuajiHandler
      {
         return InstanceManager.createSingletonInstance(GuajiHandler);
      }
      
      public function set percentHP(param1:Number) : void
      {
         this._percentHP = param1;
      }
      
      private function useItemFromLittle(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:ItemData = null;
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            if(_loc3_.isFitMe(ItemData.FIT_ALL))
            {
               if(!KuaFuManager.getInstance().isInKuaFuBattle)
               {
                  if(!SkillHandler.getInstance().isItemCooling(_loc3_.id))
                  {
                     UI.getInstance().useItem(_loc3_);
                  }
                  break;
               }
               KuaFuManager.getInstance().useItem(_loc3_.position,_loc3_.id);
               break;
            }
            _loc2_++;
         }
      }
      
      public function signCurTgtWrong() : void
      {
         if(!this.pathFindTarget)
         {
            return;
         }
         this.tempWrongTargets[this.pathFindTarget] = true;
      }
      
      public function get lockAutoMapId() : int
      {
         return this._lockMapId;
      }
      
      public function setConfig() : void
      {
         var _loc1_:GuaJiSettingInfoData = CharacterConfig.getInstance();
         this.wrongTargets = new Dictionary();
         this.tempWrongTargets = new Dictionary();
         this._isSendBuff = false;
         this.justComplete = true;
         if(World.getInstance().player.landed)
         {
            this.startPoint = new Point(World.getInstance().player.x,World.getInstance().player.y);
         }
         else
         {
            this.startPoint = Map.getInstance().data.helper.getPointOnFootholdBelow(new Point(World.getInstance().player.x,World.getInstance().player.y));
         }
         this.fightArea = _loc1_.autoBattleRange;
         this.ItemsChanged();
         this.playerSkill = _loc1_.autoSkillId;
         this.petSkill = _loc1_.autoChongwuSkillId;
         this.isUseBuff1 = _loc1_.autoWulinEffect;
         this.isUseBuff2 = _loc1_.autoZhanYiEffect;
         this.isUseBuff3 = _loc1_.autoShouhu;
         this.isUseBuff4 = _loc1_.autoZaiSheng;
         this.isUseBuff5 = _loc1_.autoZhangXian;
         this._ignoreBattleTimeLimit = _loc1_.unlimitedAutoBattleTime;
         this.totalTime = _loc1_.autoBattleTime;
         this.autoToCity = _loc1_.autoDaZuo;
         this.keepAwayFromBoss = _loc1_.autoAvoidBoss;
         this.autoAlive = _loc1_.autoReply;
         this.percentHP = _loc1_.auotReplyHpValue / 100;
         this.percentMP = _loc1_.auotReplyMpValue / 100;
         this.useHPType = _loc1_.autoReplyHp ? (_loc1_.auotReplyHpType == 0 ? 1 : -1) : 0;
         this.useMPType = _loc1_.autoReplyMp ? (_loc1_.auotReplyMpType == 0 ? 1 : -1) : 0;
         this._autoUpgradeSkill = _loc1_.autoUpgradeSkill;
         this.useDoubleExp = _loc1_.autoUseEpDrug;
         this.useDoublePetExp = _loc1_.autoUseChongWuEpDrug;
         this.useDoubleZQ = _loc1_.autoUseZhenQiDrug;
         this.isPickEqp = _loc1_.autoCollect;
         this.equipJob = _loc1_.collectProfession * 100;
         this.equipLevel = _loc1_.collectLevel;
         this.equipQuality = _loc1_.collectQuality;
         this.isPickQuest = _loc1_.isCollectQuestion;
         this.isPickRecovery = _loc1_.isCollectDrug;
         this.isPickMoney = _loc1_.isCollectMoney;
         this._autoSellEquip = _loc1_.autoSellPickedEquip && VIPManager.getInstance().vipLevel >= VIPManager.GUAJI_AUTO_SELL_EQUIP_LEVEL;
         this.isPickMaterial = _loc1_.isCollectCaiLiao;
         this.isPickEtc = _loc1_.isCollectOthers;
         this.isPetEat = _loc1_.autoChongWuEat;
         this._IsgoingHome = false;
         this.applyAutoUpgradeSkillState();
      }
      
      public function set percentMP(param1:Number) : void
      {
         this._percentMP = param1;
      }
      
      public function clear() : void
      {
         if(!this._IsgoingHome)
         {
            this.isStart = false;
         }
      }
      
      public function get isStart() : Boolean
      {
         return this._isStart;
      }
      
      private function useItemFromBig(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:ConsumeData = null;
         _loc2_ = int(param1.length - 1);
         while(_loc2_ >= 0)
         {
            _loc3_ = param1[_loc2_];
            if(_loc3_.isFitMe(ItemData.FIT_ALL))
            {
               if(!KuaFuManager.getInstance().isInKuaFuBattle)
               {
                  if(!SkillHandler.getInstance().isItemCooling(_loc3_.id))
                  {
                     UI.getInstance().useItem(_loc3_);
                  }
                  break;
               }
               KuaFuManager.getInstance().useItem(_loc3_.position,_loc3_.id);
               break;
            }
            _loc2_--;
         }
      }
      
      private function mpSortFunc(param1:*, param2:*) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1.mpR)
         {
            _loc3_ = param1.mpR * this.dataCenter.stats.maxMp / 100;
         }
         else
         {
            _loc3_ = int(param1.mp);
         }
         if(param2.mpR)
         {
            _loc4_ = param2.mpR * this.dataCenter.stats.maxMp / 100;
         }
         else
         {
            _loc4_ = int(param2.mp);
         }
         return _loc3_ < _loc4_ ? -1 : 1;
      }
      
      public function set totalTime(param1:Number) : void
      {
         this._totalTime = param1 * 60 * 1000;
      }
      
      public function toExecutePickLogic() : Boolean
      {
         return this._isPick && (this.isPickEqp || this.isPickEtc || this.isPickMaterial || this.isPickMoney || this.isPickQuest || this.isPickRecovery);
      }
      
      private function applyAutoUpgradeSkillState() : void
      {
         if(!this._isStart)
         {
            return;
         }
         if(!this._restoreAutoUpgradeSkill)
         {
            this._previousAutoUpgradeSkill = SkillHandler.getInstance().autoUpgradeSkill;
            this._restoreAutoUpgradeSkill = true;
         }
         SkillHandler.getInstance().autoUpgradeSkill = this._autoUpgradeSkill;
      }
      
      private function processAutoSellBagFull(param1:int) : void
      {
         var _loc2_:IItem = null;
         if(!this._isStart || !this._autoSellEquip || !this.isPickEqp)
         {
            return;
         }
         if(!this.dataCenter.isPackgeFull())
         {
            this._autoSellElapsed = 0;
            return;
         }
         this._autoSellElapsed += param1;
         if(this._autoSellElapsed < AUTO_SELL_INTERVAL)
         {
            return;
         }
         this._autoSellElapsed = 0;
         for each(_loc2_ in this.dataCenter.commonItems)
         {
            if(this.shouldAutoSellPickedEquip(_loc2_))
            {
               Client.getInstance().requestNpcShopSellAllNormalEquips(CocoEquip.APTITUDE_GREEN,0);
               return;
            }
         }
      }
      
      private function processAutoUpgradeSkill(param1:int) : void
      {
         var _loc2_:SkillInfo = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(!this._isStart || !this._autoUpgradeSkill)
         {
            this._autoUpgradeSkillElapsed = 0;
            return;
         }
         this._autoUpgradeSkillElapsed += param1;
         if(this._autoUpgradeSkillElapsed < AUTO_UPGRADE_SKILL_INTERVAL)
         {
            return;
         }
         this._autoUpgradeSkillElapsed = 0;
         for each(_loc2_ in this.dataCenter.getSkillInfoList())
         {
            if(!(_loc2_.id == 0 || _loc2_.skillLevel <= 0 || _loc2_.skillLevel >= SkillReqTable.maxLevel))
            {
               _loc3_ = SkillReqTable.getSkillReqLevel(_loc2_.skillLevel + 1);
               _loc4_ = SkillReqTable.getSkillReqBreath(_loc2_.skillLevel + 1,_loc2_.id);
               _loc5_ = SkillReqTable.getSkillReqCoins(_loc2_.skillLevel + 1,_loc2_.id);
               if(_loc2_.masterLevel >= _loc4_ && this.dataCenter.stats.level >= _loc3_ && this.dataCenter.cocoNuts >= _loc5_)
               {
                  SkillHandler.getInstance().upgradeSkill(_loc2_.id);
                  return;
               }
            }
         }
      }
      
      private function restoreAutoUpgradeSkillState() : void
      {
         this._autoSellElapsed = 0;
         this._autoUpgradeSkillElapsed = 0;
         if(this._restoreAutoUpgradeSkill)
         {
            SkillHandler.getInstance().autoUpgradeSkill = this._previousAutoUpgradeSkill;
            this._restoreAutoUpgradeSkill = false;
         }
      }
      
      public function clearTempWrong() : void
      {
         this.tempWrongTargets = new Dictionary();
      }
      
      public function set lockAutoMapId(param1:int) : void
      {
         this._lockMapId = param1;
      }
      
      public function toPickItem(param1:DropItemSprite) : Boolean
      {
         var _loc3_:EqpData = null;
         var _loc2_:int = param1.itemid;
         if(ItemType.isItemAZhuangBei(_loc2_))
         {
            if(this.isPickEqp)
            {
               _loc3_ = ItemFactory.createSingleItem(_loc2_) as EqpData;
               if(!_loc3_)
               {
                  return false;
               }
               if(this.equipJob != 0 && _loc3_.reqJob != 0 && _loc3_.reqJob != this.equipJob)
               {
                  return false;
               }
               if(this.equipLevel != 0 && _loc3_.reqLevel < this.equipLevel)
               {
                  return false;
               }
               if(this.equipQuality != 0 && param1.equipAptitude < this.equipQuality)
               {
                  return false;
               }
               return DataCenter.getInstance().getEmptySlots().length > 0;
            }
            return false;
         }
         if(ItemType.isItemRenWuWuPin(_loc2_))
         {
            if(this.isPickQuest)
            {
               return DataCenter.getInstance().getEmptySlots().length > 0;
            }
            return false;
         }
         if(ItemType.isItemXiaoHaoHp(_loc2_) || ItemType.isItemXiaoHaoMp(_loc2_) || ItemType.isItemXiaoHaoHuoli(_loc2_))
         {
            if(this.isPickRecovery)
            {
               return DataCenter.getInstance().getEmptySlots().length > 0;
            }
            return false;
         }
         if(param1.isMeso)
         {
            if(this.isPickMoney)
            {
               return true;
            }
            return false;
         }
         if(ItemType.isItemCaiLiao(_loc2_))
         {
            if(this.isPickMaterial)
            {
               return DataCenter.getInstance().getEmptySlots().length > 0;
            }
            return false;
         }
         if(this.isPickEtc)
         {
            return DataCenter.getInstance().getEmptySlots().length > 0;
         }
         return false;
      }
      
      private function shouldAutoSellPickedEquip(param1:IItem) : Boolean
      {
         var _loc2_:CocoEquip = null;
         var _loc3_:int = 0;
         if(!(param1 is CocoEquip))
         {
            return false;
         }
         _loc2_ = param1 as CocoEquip;
         _loc3_ = int(_loc2_.itemId / 10000);
         if(!(_loc3_ >= 100 && _loc3_ <= 119 || _loc3_ >= 200 && _loc3_ <= 209))
         {
            return false;
         }
         if(_loc3_ == 121 || _loc3_ == 205)
         {
            return false;
         }
         if(_loc2_.aptitude >= CocoEquip.APTITUDE_PURPLE)
         {
            return false;
         }
         if(_loc2_.strengthLevel > 0)
         {
            return false;
         }
         if(Boolean(_loc2_.inlayList) && _loc2_.inlayList.length > 0)
         {
            return false;
         }
         return _loc2_.position > 0;
      }
      
      public function set fightArea(param1:int) : void
      {
         var _loc3_:Graphics = null;
         var _loc2_:int = 50;
         this._fightArea = new Rectangle(-param1 * _loc2_ / 2,-param1 * _loc2_ / 4,param1 * _loc2_,param1 * _loc2_ / 2);
         if(this.startPoint)
         {
            this._fightArea.offsetPoint(this.startPoint);
            if(Config.DEBUG_GUAJI)
            {
               _loc3_ = API.map.effectsLayer.graphics;
               _loc3_.clear();
               _loc3_.beginFill(255,0.3);
               _loc3_.drawRect(this._fightArea.x,this._fightArea.y,this._fightArea.width,this._fightArea.height);
               _loc3_.beginFill(16711680,1);
               _loc3_.drawCircle(this.startPoint.x,this.startPoint.y,5);
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var markItem:Function;
         var targetHandler:TargetHandler;
         var dropHanlder:DropItemHandler;
         var player:Character;
         var cd:int;
         var skillHandler:SkillHandler;
         var itemArr:Array = null;
         var itemToPick:DropItemSprite = null;
         var item:IItem = null;
         var itemId:int = 0;
         var id:int = 0;
         var kufuManager:KuaFuManager = null;
         var graphics:Graphics = null;
         var sourceItems:Array = null;
         var targetItems:Array = null;
         var oneItem:DropItemSprite = null;
         var monster:Monster = null;
         var monsters:Array = null;
         var nearPickRect:Rectangle = null;
         var needsSelfHeal:Boolean = false;
         var needsPartyHeal:Boolean = false;
         var supportSkillFired:Boolean = false;
         var time:int = param1;
         if(this.pastTime2 < AUTO_START_WARMUP)
         {
            this.pastTime2 += time;
            return;
         }
         ++this.i;
         player = World.getInstance().player;
         if((this.i & 3) == 0 && !player.isDie && this.useHPType && DataCenter.getInstance().getHPPercent() < this._percentHP)
         {
            kufuManager = KuaFuManager.getInstance();
            itemArr = new Array();
            if(kufuManager.isInKuaFuBattle)
            {
               ArrayAD.addToArray(itemArr,kufuManager.getHPMPItems("hp"));
            }
            else
            {
               ArrayAD.addToArray(itemArr,this.hpItems);
            }
            if(this.useHPType < 0)
            {
               this.useItemFromLittle(itemArr);
            }
            else
            {
               this.useItemFromBig(itemArr);
            }
            if(itemArr.length == 0)
            {
               API.ui.content.showTipNoHPItems();
            }
         }
         skillHandler = SkillHandler.getInstance();
         if((this.i & 3) == 0 && !player.isDie && this.useMPType && !skillHandler.isPlayerLoseMp() && DataCenter.getInstance().getMPPercent() < this._percentMP)
         {
            itemArr = new Array();
            kufuManager = KuaFuManager.getInstance();
            if(kufuManager.isInKuaFuBattle)
            {
               ArrayAD.addToArray(itemArr,kufuManager.getHPMPItems("mp"));
            }
            else
            {
               ArrayAD.addToArray(itemArr,this.mpItems);
            }
            if(this.useMPType < 0)
            {
               this.useItemFromLittle(itemArr);
            }
            else
            {
               this.useItemFromBig(itemArr);
            }
            if(itemArr.length == 0)
            {
               API.ui.content.showTipNoMPItems();
            }
         }
         if(!this._isStart)
         {
            return;
         }
         targetHandler = TargetHandler.getInstance();
         if((player.controller as KeyController).isDownMoveKey())
         {
            this.isStart = false;
            return;
         }
         if(player.isDie)
         {
            if(this.autoAlive)
            {
               if(ReliveWindow.getWindow())
               {
                  if(!ReliveWindow.getWindow().canOriginLive())
                  {
                     this.isStart = false;
                  }
                  else
                  {
                     ReliveWindow.getWindow().originLiveHandler(null);
                  }
               }
            }
            else
            {
               this.isStart = false;
            }
            return;
         }
         this.pastTime += time;
         if(!this._isSendBuff)
         {
            this._isSendBuff = true;
            Client.getInstance().requestHang_startHang();
         }
         this.processAutoUpgradeSkill(time);
         this.processAutoSellBagFull(time);
         if(!this._ignoreBattleTimeLimit && this.pastTime > this._totalTime)
         {
            if(!this.autoToCity)
            {
               this.isStart = false;
               return;
            }
            if(this.justComplete && [MovementAction.WALK,MovementAction.STAND].indexOf(player.movementAction) != -1)
            {
               if(Map.getInstance().data.id != 100000000)
               {
                  CharacterHandler.getInstance().MovePlayerToMap(100000000);
                  this._IsgoingHome = true;
                  if(Boolean(this._guaJiTip) && API.stage.contains(this._guaJiTip))
                  {
                     API.stage.removeChild(this._guaJiTip);
                  }
               }
               targetHandler.curTarget = null;
               this.justComplete = false;
            }
            if(Map.getInstance().data.id == 100000000)
            {
               HealHandler.getInstance().requestHealStart();
               this.isStart = false;
            }
            return;
         }
         dropHanlder = DropItemHandler.getInstance();
         if(!player.isGPathFinding() && !targetHandler.toAttackAnemy && (player.movementAction == MovementAction.STAND || player.movementAction == MovementAction.SIT0 || player.movementAction == MovementAction.LADDER || player.movementAction == MovementAction.ROPE))
         {
            markItem = function(param1:*, param2:int = 16711680):void
            {
            };
            this.status = "空闲";
            if(!this.startPoint && World.getInstance().player.grounded)
            {
               this.startPoint = new Point(World.getInstance().player.x,World.getInstance().player.y);
               this._fightArea.offsetPoint(this.startPoint);
               if(Config.DEBUG_GUAJI)
               {
                  graphics = API.map.effectsLayer.graphics;
                  graphics.clear();
                  graphics.beginFill(255,0.3);
                  graphics.drawRect(this._fightArea.x,this._fightArea.y,this._fightArea.width,this._fightArea.height);
                  graphics.beginFill(16711680,1);
                  graphics.drawCircle(this.startPoint.x,this.startPoint.y,5);
               }
            }
            if(this.toExecutePickLogic())
            {
               sourceItems = dropHanlder.getPickableDropItemsInRect(this._fightArea);
               targetItems = new Array();
               for each(oneItem in sourceItems)
               {
                  if(!this.toPickItem(oneItem))
                  {
                     markItem(oneItem,0);
                  }
                  else if(this.canPickItem(player,oneItem))
                  {
                     this.pickDropItem(oneItem);
                     markItem(oneItem,255);
                  }
                  else
                  {
                     targetItems.push(oneItem);
                     markItem(oneItem);
                  }
               }
               itemToPick = this.getNearestDropItem(targetItems,player);
               if(this.isWrong(itemToPick))
               {
                  itemToPick = null;
               }
               API.waiGuaHandler.onPackFull();
            }
            if(itemToPick)
            {
               this.status = "拾取";
               if(HealHandler.getInstance().nowInHeal)
               {
                  HealHandler.getInstance().requestHealStop();
               }
               if(player.pathFind(itemToPick.x,itemToPick.y - 5) != 1)
               {
                  if(Config.DEBUG)
                  {
                     throw new Error("挂机寻路失败， 目标物品坐标 x：" + itemToPick.x + "y:" + itemToPick.y);
                  }
                  this.signWrong(itemToPick);
               }
               this.pathFindTarget = itemToPick;
            }
            else
            {
               monster = player.lastAttacker;
               if(!(player.isHit && monster && !monster.isDie && SkillHandler.getInstance().canAttack(monster)))
               {
                  monster = null;
                  monsters = MonsterHandler.getInstance().getMonstersInFloor(player.floor,this._fightArea);
                  monsters = this.preferActiveQuestMonsters(monsters);
                  while(monsters.length > 0)
                  {
                     monster = CommonAttack.getNearestLifeObj(monsters) as Monster;
                     if(this.toAttackMonster(monster))
                     {
                        break;
                     }
                     monster = null;
                  }
                  if(!monster)
                  {
                     monsters = CommonAttack.toArray(MonsterHandler.getInstance().monsters);
                     monsters = this.preferActiveQuestMonsters(monsters);
                     while(monster = CommonAttack.getNearestMonsterInArea(monsters,this._fightArea))
                     {
                        if(this.toAttackMonster(monster))
                        {
                           break;
                        }
                        monster = null;
                     }
                     if(!monster || !monster.outerBodyRect)
                     {
                        monster = null;
                     }
                  }
               }
               if(monster)
               {
                  this.pathFindTarget = monster;
                  this.status = "打怪物";
                  targetHandler.viewTarget = monster;
                  SkillExecute.getInstance().checkAndFire(targetHandler.defaultSkill,true);
               }
               else
               {
                  this.status = "没有怪物";
                  if(GeomUtil.getDistance(player.x,player.y,this.startPoint.x,this.startPoint.y) > 50)
                  {
                     this.status += " 归位";
                     player.pathFind(this.startPoint.x,this.startPoint.y - 30);
                  }
                  this.pathFindTarget = this.startPoint;
               }
            }
         }
         if((this.i & 3) == 0 && player.isPathFinding())
         {
            if(this.toExecutePickLogic())
            {
               nearPickRect = player.outerBodyRect.clone();
               nearPickRect.inflate(90,55);
               sourceItems = dropHanlder.getPickableDropItemsInRect(nearPickRect);
               for each(oneItem in sourceItems)
               {
                  if(this.toPickItem(oneItem) && this.canPickItem(player,oneItem))
                  {
                     this.pickDropItem(oneItem);
                  }
               }
            }
         }
         cd = 2000;
         if(this.useDoubleExp && (this.i & 7) == 0)
         {
            itemId = 15002001;
            item = this.dataCenter.getItemById(itemId);
            if(item && !skillHandler.hasBuff(item.itemId) && !skillHandler.isItemCooling(itemId))
            {
               UI.getInstance().useItem(ItemFactory.IItem2ItemData(item));
               SkillHandler.getInstance().setItemCooltime(itemId,cd);
            }
         }
         if(this.useDoubleZQ && (this.i & 7) == 0)
         {
            itemId = 15002002;
            item = this.dataCenter.getItemById(itemId);
            if(item && !skillHandler.hasBuff(item.itemId) && !skillHandler.isItemCooling(itemId))
            {
               UI.getInstance().useItem(ItemFactory.IItem2ItemData(item));
               SkillHandler.getInstance().setItemCooltime(itemId,cd);
            }
         }
         if(this.useDoublePetExp && (this.i & 7) == 0)
         {
            itemId = 15002003;
            item = this.dataCenter.getItemById(itemId);
            if(item && !skillHandler.hasBuff(item.itemId) && !skillHandler.isItemCooling(itemId))
            {
               UI.getInstance().useItem(ItemFactory.IItem2ItemData(item));
               SkillHandler.getInstance().setItemCooltime(itemId,cd);
            }
         }
         if(this.isUseBuff1 && (this.i & 0x0F) == 0)
         {
            id = int(Job0["autoBuff1"]);
            if(!skillHandler.hasBuffOfSkill(id) && AbstractAttackSkill.canUseSkill(id))
            {
               SkillExecute.getInstance().checkAndFire(id,true);
            }
         }
         if(this.isUseBuff2 && (this.i & 0x0F) == 0)
         {
            id = int(Job0["autoBuff2"]);
            if(!skillHandler.hasBuffOfSkill(id) && AbstractAttackSkill.canUseSkill(id))
            {
               SkillExecute.getInstance().checkAndFire(id,true);
            }
         }
         if(this.isUseBuff3 && (this.i & 0x0F) == 0)
         {
            id = int(Job0["autoBuff3"]);
            if(!skillHandler.isCooling(id) && AbstractAttackSkill.canUseSkill(id))
            {
               SkillExecute.getInstance().checkAndFire(id,true);
            }
         }
         if((this.i & 0x0F) == 0)
         {
            needsSelfHeal = this.playerNeedsHealing();
            needsPartyHeal = needsSelfHeal || this.hasInjuredPartyMember();
         }
         if(this.isUseBuff4 && (this.i & 0x0F) == 0 && needsPartyHeal)
         {
            id = Job0.HEAL2;
            if(!skillHandler.isCooling(id) && AbstractAttackSkill.canUseSkill(id))
            {
               SkillExecute.getInstance().checkAndFire(id,true);
               supportSkillFired = true;
            }
         }
         if(this.isUseBuff5 && (this.i & 0x0F) == 0 && needsSelfHeal && !supportSkillFired)
         {
            id = Job0.HEAL1;
            if(!skillHandler.isCooling(id) && AbstractAttackSkill.canUseSkill(id))
            {
               SkillExecute.getInstance().checkAndFire(id,true);
            }
         }
         if(Config.DEBUG_GUAJI)
         {
            if(Boolean(this.statusTxt) && player.contains(this.statusTxt))
            {
               this.statusTxt.text = this.status;
            }
            else
            {
               this.statusTxt = new TextField();
               this.statusTxt.text = this.status || "";
               this.statusTxt.background = true;
               this.statusTxt.backgroundColor = 0;
               this.statusTxt.textColor = 16777215;
               this.statusTxt.multiline = false;
               player.addChild(this.statusTxt);
               this.statusTxt.x = -30;
               this.statusTxt.y = -100;
            }
         }
         else if(this.statusTxt)
         {
            player.removeChild(this.statusTxt);
            this.statusTxt = null;
         }
      }
      
      public function isWrong(param1:Object) : Boolean
      {
         var _loc2_:Number = Number(NaN);
         if(!param1)
         {
            return true;
         }
         if(this.tempWrongTargets[param1])
         {
            return true;
         }
         if(!this.wrongTargets[param1])
         {
            return false;
         }
         _loc2_ = Number(this.wrongTargets[param1]);
         if(_loc2_ <= 0)
         {
            return false;
         }
         if(getTimer() >= _loc2_)
         {
            delete this.wrongTargets[param1];
            return false;
         }
         return true;
      }
      
      private function hpSortFunc(param1:*, param2:*) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1.hpR)
         {
            _loc3_ = param1.hpR * this.dataCenter.stats.maxHp / 100;
         }
         else
         {
            _loc3_ = int(param1.hp);
         }
         if(param2.hpR)
         {
            _loc4_ = param2.hpR * this.dataCenter.stats.maxHp / 100;
         }
         else
         {
            _loc4_ = int(param2.hp);
         }
         return _loc3_ < _loc4_ ? -1 : 1;
      }
      
      public function set isStart(param1:Boolean) : void
      {
         var value:Boolean = param1;
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            return;
         }
         if(value && this._isCding)
         {
            return;
         }
         if(value)
         {
            this._isCding = true;
            setTimeout(function():void
            {
               _isCding = false;
            },1000);
         }
         if(value && KuaFuManager.getInstance().isInKuaFuBattle)
         {
            return;
         }
         if(value && value != this._isStart)
         {
            TargetHandler.getInstance().stopEverything();
            API.pvpHandler.notePvpMode();
            if(API.pvpHandler.pvpMode != 1)
            {
               API.client.requestOpenPvp_changeMode(1);
            }
         }
         else if(value != this._isStart)
         {
            setTimeout(API.pvpHandler.resumePvpMode,300);
            Client.getInstance().requestHang_stopHang();
         }
         if(this._isStart != value)
         {
            this._isStart = value;
            SwitchController.ON_HOOK = value;
            if(!value)
            {
               this.pastTime = 0;
               this.justComplete = true;
               this.restoreAutoUpgradeSkillState();
               TargetHandler.getInstance().clear();
               if(API.player)
               {
                  API.player.stopPathFind();
               }
            }
            if(value)
            {
               if(this._guaJiTip == null)
               {
                  this._guaJiTip = new MCFromDatDefine("Effect_guaJiZhong");
                  this._guaJiTip.autoTick = true;
                  this._guaJiTip.fps = 40;
                  this._guaJiTip.mouseEnabled = this._guaJiTip.mouseChildren = false;
               }
               API.stage.addChild(this._guaJiTip);
               this._guaJiTip.x = Config.STAGE_WIDTH / 2;
               this._guaJiTip.y = 110;
            }
            else if(Boolean(this._guaJiTip) && API.stage.contains(this._guaJiTip))
            {
               API.stage.removeChild(this._guaJiTip);
            }
         }
         if(value)
         {
            this.setConfig();
         }
      }
      
      public function resize() : void
      {
         if(Boolean(this._guaJiTip) && API.stage.contains(this._guaJiTip))
         {
            this._guaJiTip.x = Config.STAGE_WIDTH / 2;
            this._guaJiTip.y = 110;
         }
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         if(Boolean(this._toPickItems) && this._toPickItems.length > 0)
         {
            API.dropItemHandler.pickDropItem(this._toPickItems.shift());
            API.dropItemHandler.refreshPickTime();
         }
         else
         {
            this._toPickItems = null;
            API.stage.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         }
      }
      
      private function toAttackMonster(param1:Monster) : Boolean
      {
         return param1 != null && param1.mobInfo != null && !param1.isDie && !this.isWrong(param1) && (this.keepAwayFromBoss && param1.mobInfo.boss == 0 && !param1.isJingYing || !this.keepAwayFromBoss) && SkillHandler.getInstance().canAttack(param1);
      }
      
      private function preferActiveQuestMonsters(param1:Array) : Array
      {
         var _loc2_:Dictionary = new Dictionary();
         var _loc3_:QuestInfoData = null;
         var _loc4_:Object = null;
         var _loc5_:Monster = null;
         var _loc6_:Array = [];
         var _loc7_:int = Map.getInstance().data.id;
         for each(_loc3_ in QuestDataManager.getInstance().startQuestions)
         {
            if(!(_loc3_ == null || _loc3_.status == QuestInfoData.STATUS_COMPLETED))
            {
               for each(_loc4_ in _loc3_.mobs)
               {
                  if(int(_loc4_.finishedNum) < int(_loc4_.count) && (int(_loc4_.map) == 0 || int(_loc4_.map) == _loc7_))
                  {
                     _loc2_[int(_loc4_.id)] = true;
                  }
               }
               for each(_loc4_ in _loc3_.items)
               {
                  if(int(_loc4_.mob) > 0 && int(_loc4_.finishedNum) < int(_loc4_.count) && (int(_loc4_.map) == 0 || int(_loc4_.map) == _loc7_))
                  {
                     _loc2_[int(_loc4_.mob)] = true;
                  }
               }
               for each(_loc4_ in _loc3_.equips)
               {
                  if(int(_loc4_.mob) > 0 && int(_loc4_.finishedNum) < int(_loc4_.count) && (int(_loc4_.map) == 0 || int(_loc4_.map) == _loc7_))
                  {
                     _loc2_[int(_loc4_.mob)] = true;
                  }
               }
            }
         }
         for each(_loc5_ in param1)
         {
            if(_loc5_ != null && _loc2_[_loc5_.mobId])
            {
               _loc6_.push(_loc5_);
            }
         }
         return _loc6_.length > 0 ? _loc6_ : param1;
      }
      
      private function playerNeedsHealing() : Boolean
      {
         var _loc1_:Number = this.dataCenter.stats.maxHp;
         var _loc2_:Number = this.dataCenter.stats.hp;
         if(_loc1_ <= 0 || _loc2_ <= 0 || _loc2_ >= _loc1_)
         {
            return false;
         }
         return _loc2_ / _loc1_ < AUTO_HEAL_TRIGGER_RATIO;
      }
      
      private function hasInjuredPartyMember() : Boolean
      {
         var _loc1_:Character = null;
         var _loc2_:int = 0;
         for each(_loc1_ in CharacterHandler.getInstance().characters)
         {
            if(_loc1_ && this.dataCenter.isInTroop(_loc1_.objectId))
            {
               _loc2_ = _loc1_.getHpPercentage();
               if(_loc2_ > 0 && _loc2_ < AUTO_PARTY_HEAL_TRIGGER_PERCENT)
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      public function set lockAutoMobId(param1:int) : void
      {
         this._lockMobId = param1;
      }
      
      private function canPickItem(param1:Character, param2:DropItemSprite) : Boolean
      {
         return GeomUtil.getDistance(param2.x,param2.y,param1.x,param1.y) < 90;
      }
      
      public function set playerSkill(param1:int) : void
      {
         if(this._isStart)
         {
            TargetHandler.getInstance().defaultSkill = param1;
         }
      }
      
      public function get lockAutoMobId() : int
      {
         return this._lockMobId;
      }
      
      public function pickDropItem(param1:DropItemSprite) : void
      {
         if(!this._toPickItems)
         {
            this._toPickItems = new Array();
         }
         this._toPickItems.push(param1);
         API.stage.addEventListener(Event.ENTER_FRAME,this.onEnterFrame);
      }
      
      public function getNearestDropItem(param1:Array, param2:Character) : DropItemSprite
      {
         var _loc4_:DropItemSprite = null;
         var _loc5_:DropItemSprite = null;
         var _loc6_:int = 0;
         var _loc3_:int = int.MAX_VALUE;
         for each(_loc5_ in param1)
         {
            _loc6_ = GeomUtil.getDistance(_loc5_.x,_loc5_.y,param2.x,param2.y);
            if(_loc6_ < _loc3_)
            {
               _loc3_ = _loc6_;
               _loc4_ = _loc5_;
            }
         }
         return _loc4_;
      }
      
      public function signWrong(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this.wrongTargets[param1] = getTimer() + WRONG_TARGET_RETRY_TIME;
      }
      
      public function set petSkill(param1:int) : void
      {
         var _loc2_:Pet = PetHandler.getInstance().myPet;
         if(this._isStart && Boolean(_loc2_))
         {
            API.ui.content.menuPane.shortcutColumnPane.guaJiSavePetDefaultSkill(param1);
         }
      }
      
      public function ItemsChanged() : void
      {
         this.hpItems = ItemFactory.getHPItems().sort(this.hpSortFunc);
         this.mpItems = ItemFactory.getMPItems().sort(this.mpSortFunc);
      }
   }
}

