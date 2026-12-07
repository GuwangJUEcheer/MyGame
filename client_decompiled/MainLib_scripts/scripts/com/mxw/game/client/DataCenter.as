package com.mxw.game.client
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.HunjieData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.data.skills.Job100;
   import com.mxw.common.data.skills.Job200;
   import com.mxw.common.data.skills.Job300;
   import com.mxw.common.data.skills.Job400;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.TimeAD;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.CharacterStats;
   import com.mxw.data.CharacterWarpInfo;
   import com.mxw.data.CocoStatItem;
   import com.mxw.data.CocoStatItemList;
   import com.mxw.data.ExpTable;
   import com.mxw.data.SkillReqTable;
   import com.mxw.data.WarpToMapInfo;
   import com.mxw.data.enums.CocoJob;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.item.ItemSortInfo;
   import com.mxw.data.party.PartyCharacter;
   import com.mxw.data.party.PartyStatus;
   import com.mxw.data.quest.CompletedQuestList;
   import com.mxw.data.quest.StartedQuestList;
   import com.mxw.data.skill.SkillCooldownInfo;
   import com.mxw.data.skill.SkillCooldownInfoList;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.data.skill.SkillInfoList;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.game.world.handlers.CharacterHandler;
   import com.mxw.game.world.handlers.GuajiHandler;
   import com.mxw.game.world.handlers.PVPHandler;
   import com.mxw.game.world.handlers.SkillHandler;
   import com.mxw.roles.Character;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.numericalValue.CharacterAttribute;
   import com.mxw.roles.numericalValue.FightValue;
   import com.mxw.roles.numericalValue.PlayerPointPolicy;
   import com.mxw.skills.effects.Effect;
   import com.mxw.skills.effects.EffectInfo;
   import com.mxw.uifl.biguan.XianfaViewBar;
   import com.mxw.uifl.biguan.XiuxingViewBar;
   import com.mxw.uifl.buddy.BuddyGroup;
   import com.mxw.uifl.buddy.BuddyListData;
   import com.mxw.uifl.buddy.BuddyMemeber;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.jingMai.TongshuSource;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.uiManage.ItemManager;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class DataCenter
   {
      
      private static var _instance:DataCenter;
      
      public static const ITEM_PUBLIC_CD:Number = 500;
      
      public static const SKILL_PUBLIC_CD:Number = 500;
      
      public var petDataManager:PetDataManage;
      
      public var addedSkillLevelList:Dictionary = new Dictionary();
      
      public var equippedItems:ItemList;
      
      public var friendListData:BuddyListData;
      
      private var _blockFriends:Array = [];
      
      public var addedJobSkillLevel:int = 10;
      
      public var channelList:Array;
      
      public var hunjieItems:ItemList;
      
      public var selectInfoWindowCharInfoData:Array = [];
      
      private var _dataProtector:DataProtector = new DataProtector(4,[0,0,0,0]);
      
      public var guildId:int = 0;
      
      public var selectedSkill:int;
      
      public var partyStatus:PartyStatus = null;
      
      public var storageSlots:int;
      
      public var keyMap:Dictionary;
      
      public var gameStartTime:Number;
      
      public var name:String;
      
      public var isVIP:Boolean = false;
      
      public var commonItems:ItemList = new ItemList();
      
      public var activityPrizes:Object;
      
      public var selectInfoWindowNoticeData:Array = [];
      
      public var stats:CharacterStats;
      
      public var completedQuestList:CompletedQuestList;
      
      public var otherSkillInfoList:SkillInfoList;
      
      public var nowInCopy:Boolean;
      
      public var friendGroupList:Array;
      
      public var isInitUpdate:Boolean = true;
      
      public var storageItemArray:ItemList;
      
      public var firstInitTime:int;
      
      public var curEfforName:String;
      
      public var spawnPoint:int;
      
      public var addedPassiveStats:CharacterAttribute = new CharacterAttribute();
      
      public var shenQiItems:ItemList;
      
      public var addedSkillLevel:int = 0;
      
      public var addedBuffStats:CharacterAttribute = new CharacterAttribute();
      
      public var kunChongItems:ItemList;
      
      public var isGuiBingUser:Boolean = false;
      
      public var isMergeWorld:Boolean;
      
      public var isBuffReleaser:Boolean = false;
      
      public var commonSlots:int;
      
      public var taLevel:int;
      
      public var xinFuData:Object;
      
      public var guildName:String;
      
      public var startedQuestList:StartedQuestList;
      
      public var startedQuestInfos:Array;
      
      private var _systemTime:Number = 4.9e-324;
      
      public var petInfoForCharInfoPadList:Array = [];
      
      public var curPlayerShopId:int = -1;
      
      public var isShopOwner:Boolean = false;
      
      public var selectGiftItemType:Boolean;
      
      public var addedPetAttribute:CharacterAttribute = new CharacterAttribute();
      
      public var skillCooldownInfoList:SkillCooldownInfoList;
      
      public var petData:Array = [];
      
      public var firstCZData:Object;
      
      public var channelId:int;
      
      public var addedStats:CharacterAttribute = new CharacterAttribute();
      
      public var selectGiftItem:Object;
      
      public var addedTaoZhuangAttribute:CharacterAttribute = new CharacterAttribute();
      
      private var lunHuiYanSkill:Array = [2020,2021,2022,2023,2024];
      
      public var shituData:Object;
      
      private const _key:int = MathAD.rnd(1000,2000);
      
      public var storageNuts:Number;
      
      public var buddyCapacity:int;
      
      public var lingQiItems:ItemList = new ItemList();
      
      public var renJuItems:ItemList = new ItemList();
      
      public var addedWorldSkillLevel:int = 20;
      
      public var fuqiAndHunjieSkillId:Array = [3301,3302,3303,3304,3305,3306];
      
      protected var skillInfoList:SkillInfoList;
      
      public var worldMapOpen:Array = [];
      
      public var _spouseId:int;
      
      public function DataCenter()
      {
         super();
         this.initClass();
      }
      
      public static function getInstance() : DataCenter
      {
         if(_instance == null)
         {
            _instance = InstanceManager.createSingletonInstance(DataCenter);
         }
         return _instance;
      }
      
      public function getOtherSlotFromList(param1:Array, param2:int) : EqpData
      {
         var _loc3_:EqpData = null;
         for each(_loc3_ in param1)
         {
            if(_loc3_.position == param2)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function isPartyLeader(param1:int) : Boolean
      {
         return this.isInTroop(param1) && Boolean(this.partyStatus) && param1 == this.partyStatus.leaderId;
      }
      
      public function isItemAt_ItemWidnow(param1:int) : Boolean
      {
         return param1 > 0;
      }
      
      public function updatePassiveSkills() : void
      {
         var _loc1_:SkillInfo = null;
         for each(_loc1_ in this.skillInfoList)
         {
            this.applyPassiveSkill(_loc1_);
         }
      }
      
      public function updateHeartBreak() : void
      {
         var _loc3_:Number = Number(NaN);
         var _loc1_:int = this.stats.maxHp / 20;
         var _loc2_:int = this.stats.maxHp / 12;
         if(this.stats.hp < _loc2_)
         {
            _loc3_ = 0;
            if(this.stats.hp < _loc1_)
            {
               _loc3_ = 1;
            }
            else
            {
               _loc3_ = (this.stats.hp - _loc1_) * 1 / (_loc2_ - _loc1_);
            }
            API.world.showHeartBreak(true,_loc3_);
         }
         else
         {
            API.world.showHeartBreak(false);
         }
      }
      
      public function updateCommonItems(param1:IItem) : void
      {
         var _loc4_:IItem = null;
         var _loc2_:int = int(this.commonItems.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.commonItems[_loc3_];
            if(_loc4_.position == param1.position)
            {
               this.commonItems.splice(_loc3_,1,param1);
            }
            _loc3_++;
         }
      }
      
      public function getItemFromList(param1:int, param2:ItemList) : ItemList
      {
         var _loc5_:IItem = null;
         var _loc3_:ItemList = new ItemList();
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            _loc5_ = param2[_loc4_];
            if(_loc5_.itemId == param1)
            {
               _loc3_.push(_loc5_);
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function getBaseAvd() : int
      {
         return int(22 + 2 * (this.stats.level - 1) + 2 * this.stats.ap_DEX);
      }
      
      public function canStudySkill(param1:int, param2:int = -1) : Boolean
      {
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc3_:int = SkillDataTool.getSkillReqLevel(param1);
         var _loc4_:int = SkillDataTool.getSkillReqBook(param1);
         var _loc5_:int = param2 == -1 ? this.stats.level : param2;
         var _loc6_:Boolean = _loc5_ >= _loc3_ && Boolean(this.getItemById(_loc4_));
         if(_loc6_)
         {
            _loc7_ = SkillDataTool.getSkillReqMai(param1);
            if(_loc7_ > 0)
            {
               if(_loc7_ > JingMaiSource.getInstance().getThroughMaiNumber())
               {
                  _loc6_ = false;
               }
            }
         }
         if(_loc6_)
         {
            _loc8_ = SkillDataTool.getSkillReqXielunyan(param1);
            _loc9_ = TongshuSource.getInstance()._stage;
            if(_loc8_ > _loc9_)
            {
               _loc6_ = false;
            }
         }
         return _loc6_;
      }
      
      public function isInTroopByName(param1:String) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:PartyCharacter = null;
         if(null == this.partyStatus)
         {
            return false;
         }
         if(Boolean(this.partyStatus.partyCharacters) && this.partyStatus.partyCharacters.length > 0)
         {
            _loc2_ = false;
            for each(_loc3_ in this.partyStatus.partyCharacters)
            {
               if(_loc3_.partyCharName == param1)
               {
                  _loc2_ = true;
                  break;
               }
            }
            return _loc2_;
         }
         if(param1 == this.stats.name)
         {
            return true;
         }
         return false;
      }
      
      public function getBaseWlkSpeed() : int
      {
         return 100;
      }
      
      public function createAutoDistributeTable() : CocoStatItemList
      {
         var _loc1_:CocoStatItemList = new CocoStatItemList();
         var _loc2_:CocoStatItem = new CocoStatItem();
         var _loc3_:Object = PlayerPointPolicy.createAutoAPData();
         _loc2_.type = CocoStatType.AP_PHY;
         _loc2_.value = _loc3_.luck;
         _loc1_.push(_loc2_);
         _loc2_ = new CocoStatItem();
         _loc2_.type = CocoStatType.AP_ATK;
         _loc2_.value = _loc3_.strength;
         _loc1_.push(_loc2_);
         _loc2_ = new CocoStatItem();
         _loc2_.type = CocoStatType.AP_DEX;
         _loc2_.value = _loc3_.intelligence;
         _loc1_.push(_loc2_);
         _loc2_ = new CocoStatItem();
         _loc2_.type = CocoStatType.AP_DEF;
         _loc2_.value = _loc3_.dexterity;
         _loc1_.push(_loc2_);
         return _loc1_;
      }
      
      public function getItemByUniqueIdFromList(param1:ItemList, param2:Number) : IItem
      {
         var _loc3_:IItem = null;
         for each(_loc3_ in param1)
         {
            if(_loc3_.uniqueId == param2)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function isItemAt_CharWindow(param1:int) : Boolean
      {
         return MathAD.isInRange(param1,-199,-1);
      }
      
      public function getSkillInfoList() : SkillInfoList
      {
         return this.skillInfoList;
      }
      
      public function storageUpdateNewItemList(param1:Array) : ItemList
      {
         var _loc5_:ItemSortInfo = null;
         var _loc6_:IItem = null;
         var _loc2_:ItemList = new ItemList();
         var _loc3_:int = 0;
         var _loc4_:int = int(param1.length);
         while(_loc3_ < _loc4_)
         {
            _loc5_ = param1[_loc3_];
            _loc6_ = this.getItemFromUniqueIdStorage(_loc5_.uniqueId);
            if(_loc6_)
            {
               _loc6_.position = _loc5_.position;
               _loc6_.quantity = _loc5_.quantity;
            }
            _loc2_.push(_loc6_);
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function initClass() : void
      {
         this.petDataManager = PetDataManage.getInstance();
      }
      
      private function updateHunjieList(param1:ItemList, param2:int, param3:int, param4:IItem) : void
      {
         var _loc6_:IItem = null;
         var _loc5_:* = 0;
         while(_loc5_ < param1.length)
         {
            _loc6_ = param1[_loc5_];
            if(_loc6_.position == param2)
            {
               if(param3 == 0)
               {
                  param1.splice(_loc5_,1);
                  _loc5_--;
               }
               else if(param3 > 0 && Boolean(param4))
               {
                  param1.splice(_loc5_,1,param4);
               }
               else
               {
                  _loc6_.quantity = param3;
               }
               return;
            }
            _loc5_++;
         }
         if(_loc5_ == param1.length && param3 > 0)
         {
            param1.push(param4);
         }
      }
      
      public function createSkillObject(param1:SkillInfo, param2:int = -1) : Object
      {
         var _loc6_:Boolean = false;
         var _loc3_:Object = new Object();
         var _loc4_:int = param1.id;
         var _loc5_:int = param1.skillLevel;
         _loc3_["id"] = _loc4_;
         _loc3_["name"] = StringTool.getSkillString(_loc4_);
         if(this.lunHuiYanSkill.indexOf(_loc4_) != -1)
         {
            _loc3_["floor"] = "";
            _loc3_["isLunHuiYanSkill"] = true;
            _loc3_["jieDuanMing"] = "";
         }
         else
         {
            _loc3_["floor"] = _loc5_;
         }
         _loc3_["coolDownSecond"] = TimeAD.seconds2DayHourMinute(FightValue.getSkillCooltime(_loc4_,_loc5_) / 1000);
         _loc3_["reqMp"] = SkillDataTool.getSkillMp(_loc4_,_loc5_);
         _loc3_["reqZQ"] = SkillDataTool.getSkillConsumeZQ(_loc4_,_loc5_);
         _loc3_["type"] = SkillDataTool.getSkillType(_loc4_);
         _loc3_["attackTarget"] = SkillDataTool.getSkillTarget(_loc4_);
         _loc3_["attackRange"] = CN.SKILL_ATTACK_DISTANCE[SkillDataTool.getSkillRange(_loc4_)];
         _loc3_["effectInstruction"] = this.getSkillDesc(_loc4_,_loc5_);
         var _loc7_:int = this.fuqiAndHunjieSkillId.indexOf(_loc4_);
         _loc6_ = _loc7_ == -1 ? true : false;
         _loc3_["teshuSkill"] = _loc6_;
         _loc3_["isStudied"] = _loc5_ > 0;
         _loc3_["isCanStudy"] = this.canStudySkill(_loc4_,param2);
         _loc3_["isCanUpgrade"] = this.canUpgradeSkill(_loc4_,_loc5_ + 1);
         _loc3_["studyReqLevel"] = SkillDataTool.getSkillReqLevel(_loc4_);
         _loc3_["studyReqSkillId"] = SkillDataTool.getSkillReqBook(_loc4_);
         _loc3_["studyReqBanggong"] = SkillDataTool.getSkillReqBanggong(_loc4_);
         _loc3_["studyReqMai"] = SkillDataTool.getSkillReqMai(_loc4_);
         _loc3_["studyReqXielunyan"] = SkillDataTool.getSkillReqXielunyan(_loc4_);
         _loc3_["studyReqInstruction"] = StringTool.getSkillString(_loc4_,"gain") || "缺少字段";
         _loc3_["upgradeReqLevel"] = SkillReqTable.getSkillReqLevel(_loc5_ + 1);
         _loc3_["upgradeReqCoin"] = SkillReqTable.getSkillReqCoins(_loc5_ + 1,_loc4_);
         _loc3_["upgradeCurrentBreath"] = param1.masterLevel;
         _loc3_["upgradeReqTotalBreath"] = SkillDataTool.getSkillReqZQ(_loc4_,_loc5_ + 1);
         if(_loc4_ >= Job0.couple1 && _loc4_ <= Job0.couple6)
         {
            _loc3_["notUpgradable"] = true;
            _loc3_["isCanUpgrade"] = false;
            _loc3_["autoMaster"] = true;
            _loc3_["studyReqSkillId"] = -1;
         }
         else if(_loc4_ >= Job0.LunHuiYan1 && _loc4_ <= Job0.LunHuiYan5)
         {
            _loc3_["notUpgradable"] = true;
         }
         return _loc3_;
      }
      
      public function setAddedSkillLevelList(param1:Array) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:SkillInfo = null;
         for(_loc2_ in this.addedSkillLevelList)
         {
            delete this.addedSkillLevelList[_loc2_];
         }
         for each(_loc3_ in param1)
         {
            this.addedSkillLevelList[_loc3_.id] = _loc3_.skillLevel;
         }
      }
      
      public function checkSkillInfoMemory() : Boolean
      {
         var _loc1_:SkillInfo = null;
         for each(_loc1_ in this.skillInfoList)
         {
            if(!_loc1_.checkMemory() || _loc1_.ce)
            {
               return false;
            }
         }
         return true;
      }
      
      public function addBlockPriend(param1:*) : void
      {
         this._blockFriends.push(param1);
      }
      
      public function getItemType(param1:int) : int
      {
         var _loc2_:int = 0;
         if(MathAD.isInRange(param1,-49,-1))
         {
            _loc2_ = ItemType.EQUIPPED;
         }
         if(MathAD.isInRange(param1,-105,-100))
         {
            _loc2_ = ItemType.ShenQi;
         }
         if(this.isItemAt_KunChongPanel(param1))
         {
            _loc2_ = ItemType.KunChong;
         }
         if(param1 == -50)
         {
            _loc2_ = ItemType.HunJie;
         }
         if(param1 == -23)
         {
            _loc2_ = ItemType.LIngQi;
         }
         if(param1 == -24)
         {
            _loc2_ = ItemType.RenJu;
         }
         return _loc2_;
      }
      
      public function removeBlockFriend(param1:int) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < this._blockFriends.length)
         {
            if(this._blockFriends[_loc2_]["id"] == param1)
            {
               this._blockFriends.splice(_loc2_,1);
            }
            _loc2_++;
         }
      }
      
      public function createPetSkillObject(param1:int, param2:int) : Object
      {
         var _loc3_:Object = new Object();
         _loc3_["id"] = param1;
         _loc3_["name"] = StringTool.getPetSkillString(param1);
         _loc3_["isStudied"] = param2 > 0;
         _loc3_["floor"] = param2;
         _loc3_["coolDownSecond"] = (SkillDataTool.getPetSkillCooltime(param1,param2) / 1000).toPrecision(2) + LangUtil.get("COMMON_MIAO");
         _loc3_["reqMp"] = "无";
         _loc3_["type"] = SkillDataTool.getPetSkillType(param1);
         _loc3_["attackTarget"] = SkillDataTool.getPetSkillTarget(param1);
         _loc3_["attackRange"] = SkillDataTool.getPetSkillRange(param1);
         _loc3_["effectInstruction"] = StringTool.getPetSkillString(param1,"desc");
         _loc3_["studyReqSkillId"] = SkillDataTool.getPetSkillReqBook(param1);
         _loc3_["studyReqLevel"] = SkillDataTool.getPetSkillReqLevel(param1);
         return _loc3_;
      }
      
      public function getStorageItems() : Object
      {
         return {
            "commonSlots":this.storageSlots,
            "itemCount":this.storageItemArray.length,
            "goldCoin":this.storageNuts,
            "items":ItemFactory.ItemList2Array(this.storageItemArray)
         };
      }
      
      public function getPetSkillLevel(param1:int) : int
      {
         return 1;
      }
      
      public function get cocoNuts() : Number
      {
         return this._dataProtector.readNumber(0);
      }
      
      public function updateByWarpToMapInfo(param1:WarpToMapInfo) : void
      {
         this.stats.hp = param1.characterHp;
         this.stats.mapId = param1.mapId;
         this.spawnPoint = param1.spawnPoint;
         this.channelId = param1.channelId;
      }
      
      public function getSwfNamesForSkills() : Array
      {
         return [];
      }
      
      public function getBeibaoEnlargeItemCount() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = int(this.commonItems.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.commonItems[_loc3_].itemId == StringTool.get_FuZhuWuPin_id_KZF())
            {
               _loc1_ += this.commonItems[_loc3_].quantity;
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      public function getMPPercent() : Number
      {
         return this.stats.mp / this.stats.maxMp;
      }
      
      public function checkBagFull(param1:Array) : Boolean
      {
         return this.commonItems.length >= this.commonSlots;
      }
      
      public function get spouseId() : int
      {
         return this._spouseId;
      }
      
      public function set cashMoney(param1:Number) : void
      {
         this._dataProtector.writeNumber(2,param1);
      }
      
      public function resetItemFrameSlotNum(param1:int) : void
      {
         this.commonSlots = param1;
      }
      
      public function updateEquipItem(param1:IItem) : void
      {
         var _loc4_:IItem = null;
         var _loc2_:int = int(this.equippedItems.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.equippedItems[_loc3_];
            if(_loc4_.position == param1.position)
            {
               this.equippedItems.splice(_loc3_,1,param1);
            }
            _loc3_++;
         }
      }
      
      public function updateSpecialEquipItem(param1:IItem, param2:ItemList) : void
      {
         var _loc5_:IItem = null;
         var _loc3_:int = int(param2.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = param2[_loc4_];
            if(_loc5_.position == param1.position)
            {
               param2.splice(_loc4_,1,param1);
               return;
            }
            _loc4_++;
         }
         param2.push(param1);
      }
      
      public function isInTroop(param1:int) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:PartyCharacter = null;
         if(null == this.partyStatus)
         {
            return false;
         }
         if(Boolean(this.partyStatus.partyCharacters) && this.partyStatus.partyCharacters.length > 0)
         {
            _loc2_ = false;
            for each(_loc3_ in this.partyStatus.partyCharacters)
            {
               if(_loc3_.partyCharId == param1)
               {
                  _loc2_ = true;
                  break;
               }
            }
            return _loc2_;
         }
         if(param1 == this.stats.id)
         {
            return true;
         }
         return false;
      }
      
      public function getAddedSkillLevel(param1:int) : int
      {
         var _loc2_:int = 0;
         if(!Job0.isCoupleSkill(param1))
         {
            _loc2_ = this.addedSkillLevel + int(this.addedSkillLevelList[param1]);
            if(Job0.isWorldSkill(param1))
            {
               _loc2_ += this.addedWorldSkillLevel;
            }
            else if(Job0.isJobSkill(param1))
            {
               _loc2_ += this.addedJobSkillLevel;
            }
         }
         else
         {
            _loc2_ = 0;
         }
         return _loc2_;
      }
      
      public function getFirstItemById(param1:int) : IItem
      {
         var _loc3_:IItem = null;
         var _loc2_:Array = this.commonItems.concat().sortOn("position",Array.NUMERIC);
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_.itemId == param1)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function getBaseHp() : int
      {
         return int(240 + 8 * this.stats.ap_PHY + 25 * (this.stats.level - 1));
      }
      
      public function getSkillIdsForJob(param1:int, param2:int) : Array
      {
         var _loc3_:Array = [];
         switch(param2)
         {
            case 0:
               _loc3_.push(Job0.Passive1);
               _loc3_.push(Job0.Passive2);
               _loc3_.push(Job0.Passive3);
               _loc3_.push(Job0.Passive4);
               _loc3_.push(Job0.Passive5);
               _loc3_.push(Job0.Passive6);
               switch(param1)
               {
                  case 0:
                  case 100:
                     _loc3_.push(Job100.Attack1);
                     _loc3_.push(Job100.Attack2);
                     _loc3_.push(Job100.Attack3);
                     break;
                  case 200:
                     _loc3_.push(Job200.Attack1);
                     _loc3_.push(Job200.Attack2);
                     _loc3_.push(Job200.Attack3);
                     break;
                  case 300:
                     _loc3_.push(Job300.Attack1);
                     _loc3_.push(Job300.Attack2);
                     _loc3_.push(Job300.Attack3);
                     break;
                  case 400:
                     _loc3_.push(Job400.Attack1);
                     _loc3_.push(Job400.Attack2);
                     _loc3_.push(Job400.Attack3);
               }
               _loc3_.push(Job0.ProbDefence1);
               _loc3_.push(Job0.ProbDefence2);
               _loc3_.push(Job0.ProbDefence3);
               _loc3_.push(Job0.ProbAttack1);
               _loc3_.push(Job0.ProbAttack2);
               _loc3_.push(Job0.ProbAttack3);
               break;
            case 1:
               _loc3_.push(3000);
               _loc3_.push(3001);
               _loc3_.push(3002);
               _loc3_.push(3003);
               _loc3_.push(Job0.flashJump);
               _loc3_.push(Job0.flashMove);
               _loc3_.push(Job0.Debuff1);
               _loc3_.push(Job0.Debuff2);
               _loc3_.push(Job0.Debuff5);
               _loc3_.push(Job0.Debuff4);
               _loc3_.push(Job0.Debuff3);
               _loc3_.push(Job0.darkSight);
               _loc3_.push(Job0.Def1);
               _loc3_.push(Job0.Def2);
               _loc3_.push(Job0.Def5);
               _loc3_.push(Job0.Def4);
               _loc3_.push(Job0.Def3);
               _loc3_.push(Job0.deDarkSight);
               break;
            case 2:
               _loc3_.push(Job0.JINSHU_ADD_AVD);
               _loc3_.push(Job0.JINSHU_ADD_BSK);
               _loc3_.push(Job0.JINSHU_ADD_ATK_SPEED);
               _loc3_.push(Job0.JINSHU_YUE_DU);
               _loc3_.push(Job0.JINSHU_TIAN_ZHAO);
               _loc3_.push(Job0.feint6);
               _loc3_.push(Job0.feint7);
               _loc3_.push(Job0.feint8);
               _loc3_.push(Job0.feint9);
               _loc3_.push(Job0.feint10);
               _loc3_.push(Job0.feint11);
               _loc3_.push(Job0.feint12);
               _loc3_.push(Job0.feint13);
               break;
            case 3:
               _loc3_.push(Job0.FamilyAcv1);
               _loc3_.push(Job0.FamilyPsv1);
               _loc3_.push(Job0.FamilyAcv2);
               _loc3_.push(Job0.FamilyPsv2);
               _loc3_.push(Job0.FamilyAcv3);
               _loc3_.push(Job0.FamilyPsv3);
               _loc3_.push(Job0.FamilyAcv4);
               _loc3_.push(Job0.FamilyPsv4);
               _loc3_.push(Job0.couple3);
               _loc3_.push(Job0.couple4);
               _loc3_.push(Job0.couple5);
               _loc3_.push(Job0.couple6);
               break;
            case 4:
               _loc3_.push(Job0.SpecialSkill1);
               _loc3_.push(Job0.SpecialSkill2);
               _loc3_.push(Job0.SpecialSkill3);
               _loc3_.push(Job0.SpecialSkill4);
               _loc3_.push(Job0.SpecialSkill5);
         }
         return _loc3_;
      }
      
      public function getItemByUniqueId(param1:Number) : IItem
      {
         return this.getItemByUniqueIdFromList(this.commonItems,param1);
      }
      
      public function get isJumpTwo() : Boolean
      {
         var _loc1_:Boolean = this.getSkillLevel(Job0.dantian7) > 0;
         _loc1_ &&= !SkillHandler.getInstance().isCooling(Job0.dantian7);
         Util.CE_Mark();
         return _loc1_;
      }
      
      public function getStorageItemBySlotFromList(param1:int) : IItem
      {
         var _loc2_:IItem = null;
         for each(_loc2_ in this.storageItemArray)
         {
            if(_loc2_.position == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function getItemFromUniqueIdStorage(param1:Number) : IItem
      {
         var _loc4_:IItem = null;
         var _loc2_:int = 0;
         var _loc3_:int = int(this.storageItemArray.length);
         while(_loc2_ < _loc3_)
         {
            _loc4_ = this.storageItemArray[_loc2_];
            if(_loc4_.uniqueId == param1)
            {
               return _loc4_;
            }
            _loc2_++;
         }
         return _loc4_;
      }
      
      public function removeQuest(param1:int) : void
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this.startedQuestInfos)
         {
            if(_loc2_.questId == param1)
            {
               this.startedQuestInfos.splice(this.startedQuestInfos.indexOf(_loc2_));
               break;
            }
         }
      }
      
      public function addSkillInfoList(param1:Array) : void
      {
         var _loc3_:SkillInfo = null;
         var _loc4_:Boolean = false;
         var _loc5_:SkillInfo = null;
         var _loc6_:* = undefined;
         var _loc2_:Boolean = false;
         for each(_loc3_ in param1)
         {
            _loc4_ = false;
            for each(_loc5_ in this.skillInfoList)
            {
               if(_loc5_.id == _loc3_.id)
               {
                  _loc5_.skillLevel = _loc3_.skillLevel;
                  _loc5_.masterLevel = _loc3_.masterLevel;
                  _loc6_ = this.createSkillObject(_loc3_);
                  if(UI.getInstance().content.skillWindow)
                  {
                     UI.getInstance().content.skillWindow.updateSingleData(_loc6_);
                  }
                  UI.getInstance().content.menuPane.updateCharSkill(_loc5_.id);
                  _loc4_ = true;
                  break;
               }
            }
            if(!_loc4_)
            {
               _loc2_ = true;
               this.skillInfoList.push(_loc3_);
               _loc6_ = this.createSkillObject(_loc3_);
               if(UI.getInstance().content.skillWindow)
               {
                  UI.getInstance().content.skillWindow.updateSingleData(_loc6_);
               }
               UI.getInstance().content.menuPane.updateCharSkill(_loc3_.id);
            }
         }
      }
      
      public function removeCoupleSkills() : void
      {
         this.removeSkillInfoList([Job0.couple1,Job0.couple2,Job0.couple3,Job0.couple4,Job0.couple5,Job0.couple6]);
         UI.getInstance().content.menuPane.removeSkillData(Job0.couple1);
         UI.getInstance().content.menuPane.removeSkillData(Job0.couple5);
         UI.getInstance().content.menuPane.removeSkillData(Job0.couple6);
         CharacterConfig.getInstance().updateKeyData(DataCenter.getInstance().keyMap);
         CharacterConfig.getInstance().synch();
      }
      
      public function isPackgeFull() : Boolean
      {
         return this.commonItems.length >= this.commonSlots;
      }
      
      public function getItemIndex(param1:int, param2:int) : int
      {
         return -1;
      }
      
      public function setSkillStudyState(param1:int = -1) : void
      {
         var _loc3_:Object = null;
         var _loc2_:Object = this.getDataForSkill();
         var _loc4_:Boolean = false;
         for each(_loc3_ in _loc2_.groups1)
         {
            if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy) && (SkillDataTool.getSkillReqBook(_loc3_.id) == param1 || param1 == -1))
            {
               _loc4_ = true;
               break;
            }
         }
         if(!_loc4_)
         {
            for each(_loc3_ in _loc2_.groups2)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy) && (SkillDataTool.getSkillReqBook(_loc3_.id) == param1 || param1 == -1))
               {
                  _loc4_ = true;
                  break;
               }
            }
         }
         if(!_loc4_)
         {
            for each(_loc3_ in _loc2_.groups3)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy) && (SkillDataTool.getSkillReqBook(_loc3_.id) == param1 || param1 == -1))
               {
                  _loc4_ = true;
                  break;
               }
            }
         }
         if(!_loc4_)
         {
            for each(_loc3_ in _loc2_.groups4)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy) && (SkillDataTool.getSkillReqBook(_loc3_.id) == param1 || param1 == -1))
               {
                  _loc4_ = true;
                  break;
               }
            }
         }
         if(!_loc4_)
         {
            for each(_loc3_ in _loc2_.groups5)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy) && (SkillDataTool.getSkillReqBook(_loc3_.id) == param1 || param1 == -1))
               {
                  _loc4_ = true;
                  break;
               }
            }
         }
         if(_loc4_)
         {
            API.ui.content.removeSkillRightTips(MessageTipPane2.TYPE_NEW_SKILL,param1);
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_NEW_SKILL,param1);
         }
      }
      
      public function addStorageItem(param1:IItem) : void
      {
         var _loc2_:int = int(this.storageItemArray.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.storageItemArray[_loc3_].position == param1.position)
            {
               this.storageItemArray.splice(_loc3_,1,param1);
               return;
            }
            _loc3_++;
         }
         this.storageItemArray.push(param1);
      }
      
      public function isSkillCanUpgrade(param1:Object) : Boolean
      {
         if(!param1.notUpgradable && param1.floor > 0 && param1.floor < SkillReqTable.maxLevel && param1.upgradeCurrentBreath >= param1.upgradeReqTotalBreath && param1.floor < this.stats.level && param1.upgradeReqCoin <= this.cocoNuts)
         {
            return true;
         }
         return false;
      }
      
      public function getAutoDistributeData() : Object
      {
         return PlayerPointPolicy.createAutoAPData();
      }
      
      public function getEmptySlots(param1:int = 0) : Array
      {
         return this.getEmptySlotsInList(this.commonItems,this.commonSlots);
      }
      
      private function getBagPileEmptyPosition(param1:ItemList, param2:int, param3:int) : int
      {
         var _loc4_:IItem = null;
         var _loc5_:ItemData = null;
         for each(_loc4_ in param1)
         {
            _loc5_ = ItemFactory.IItem2ItemData(_loc4_);
            if(_loc4_.position > 0 && _loc4_.itemId == param2 && _loc4_.quantity + param3 <= _loc5_.maxCount)
            {
               return _loc5_.position;
            }
         }
         return -1;
      }
      
      public function resetStorageSlotNum(param1:int) : void
      {
         this.storageSlots = param1;
      }
      
      public function updateChannelData(param1:Boolean, param2:int, param3:int) : void
      {
         var _loc6_:Object = null;
         var _loc4_:int = this.channelList ? int(this.channelList.length) : 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this.channelList[_loc5_];
            if(_loc6_.channelId == param2)
            {
               if(param1)
               {
                  _loc6_.load = param3;
               }
               else
               {
                  this.channelList.splice(_loc5_,1);
               }
               return;
            }
            _loc5_++;
         }
         if(param1 && Boolean(this.channelList))
         {
            this.channelList.push({
               "channelId":param2,
               "load":param3
            });
         }
      }
      
      public function initEquippedItems(param1:ItemList) : void
      {
         this.equippedItems = param1;
      }
      
      private function updateItemCount(param1:ItemList, param2:int, param3:int, param4:IItem) : void
      {
         var _loc7_:IItem = null;
         var _loc8_:SkillInfo = null;
         var _loc9_:int = 0;
         var _loc10_:Object = null;
         var _loc5_:* = UI.getInstance().content.skillWindow;
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            _loc7_ = param1[_loc6_];
            if(_loc7_.position == param2)
            {
               if(param3 == 0)
               {
                  param1.splice(param1.indexOf(_loc7_),1);
                  if(this.selectedSkill != 0)
                  {
                     _loc8_ = this.getSkillInfo(this.selectedSkill);
                     if(_loc8_.skillLevel < 1)
                     {
                        _loc9_ = SkillDataTool.getSkillReqBook(this.selectedSkill);
                        if(_loc9_ == _loc7_.itemId && Boolean(_loc5_))
                        {
                           _loc5_.refreshDetailData();
                        }
                     }
                  }
                  return;
               }
               _loc7_.quantity = param3;
               break;
            }
            _loc6_++;
         }
         if(_loc6_ == param1.length && param3 > 0)
         {
            param1.push(param4);
            if(this.selectedSkill != 0)
            {
               _loc8_ = this.getSkillInfo(this.selectedSkill);
               if(_loc8_.skillLevel < 1)
               {
                  _loc9_ = SkillDataTool.getSkillReqBook(this.selectedSkill);
                  if(_loc9_ == param4.itemId && Boolean(_loc5_))
                  {
                     _loc5_.refreshDetailData();
                  }
               }
            }
            _loc10_ = SkillHandler.getInstance().getCooltimeByCoolType(ItemFactory.IItem2ItemData(param4).coolType);
            if(_loc10_)
            {
               SkillHandler.getInstance().setItemCooltime(param4.itemId,_loc10_["totalTime"],_loc10_["remainingTime"]);
            }
         }
      }
      
      public function getBaseAtkSpeed() : int
      {
         return 160;
      }
      
      public function getMinSlotOfItemsWithId(param1:int) : int
      {
         var _loc3_:IItem = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in this.commonItems)
         {
            if(_loc3_.itemId == param1)
            {
               _loc2_.push(_loc3_.position);
            }
         }
         _loc2_.sort(Array.NUMERIC);
         if(_loc2_.length > 0)
         {
            return _loc2_[0];
         }
         return -1;
      }
      
      public function applayConsumeItemCooltime() : void
      {
         var _loc1_:IItem = null;
         for each(_loc1_ in this.commonItems)
         {
            if(ItemType.isItemXiaoHao(_loc1_.itemId) && !SkillHandler.getInstance().isItemCooling(_loc1_.itemId))
            {
               SkillHandler.getInstance().setItemCooltime(_loc1_.itemId,ITEM_PUBLIC_CD);
            }
         }
      }
      
      public function getItemsById(param1:int, param2:int) : ItemList
      {
         return this.getItemFromList(param1,this.commonItems);
      }
      
      public function getSkillCooldownInfo(param1:int) : SkillCooldownInfo
      {
         var _loc3_:SkillCooldownInfo = null;
         var _loc2_:Array = this.skillCooldownInfoList;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_ = _loc2_[_loc4_];
            if(_loc3_.skillId == param1)
            {
               break;
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function createAutoDistributePoints() : Object
      {
         var _loc1_:int = this.stats.remainingAp;
         return {
            "strength":0,
            "dexterity":0,
            "intelligence":0,
            "luck":_loc1_
         };
      }
      
      public function initSkillCDInfo() : void
      {
         var _loc4_:SkillCooldownInfo = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:int = int(this.skillCooldownInfoList.length);
         var _loc2_:SkillHandler = SkillHandler.getInstance();
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc4_ = this.skillCooldownInfoList[_loc3_];
            _loc5_ = _loc4_.timePassSeconds * 1000;
            _loc6_ = SkillDataTool.getSkillCooltime(_loc4_.skillId,this.getSkillLevel(_loc4_.skillId));
            _loc7_ = _loc6_ - _loc5_;
            if(_loc7_ > 0)
            {
               _loc2_.setSkillCooltime(_loc4_.skillId,_loc7_,_loc6_);
            }
            _loc3_++;
         }
      }
      
      public function getItemById(param1:int, param2:int = 0) : IItem
      {
         switch(param2)
         {
            case ItemType.EQUIPPED:
               return this.getItemByIdFromList(this.equippedItems,param1);
            default:
               return this.getItemByIdFromList(this.commonItems,param1);
         }
      }
      
      public function set cocoNuts(param1:Number) : void
      {
         this._dataProtector.writeNumber(0,param1);
      }
      
      public function get curEquipStage() : int
      {
         var _loc1_:int = 1;
         var _loc2_:int = this.playerLevel;
         if(_loc2_ >= 20)
         {
            _loc1_ = 2;
         }
         if(_loc2_ >= 40)
         {
            _loc1_ = 3;
         }
         if(_loc2_ >= 60)
         {
            _loc1_ = 4;
         }
         if(_loc2_ >= 80)
         {
            _loc1_ = 5;
         }
         if(_loc2_ >= 100)
         {
            _loc1_ = 6;
         }
         return _loc1_;
      }
      
      public function getPetByUniqueId(param1:Number) : CocoPet
      {
         var _loc2_:CocoPet = null;
         for each(_loc2_ in this.petData)
         {
            if(_loc2_.uniqueId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function get playerJob() : int
      {
         return this.stats.job;
      }
      
      public function set spouseId(param1:int) : void
      {
         this._spouseId = param1;
      }
      
      public function get playerLevel() : int
      {
         return this.stats.level;
      }
      
      public function set bandMoney(param1:Number) : void
      {
         this._dataProtector.writeNumber(3,param1);
      }
      
      public function getCommonItemCanTrade(param1:int) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:IItem = null;
         for each(_loc3_ in this.commonItems)
         {
            if(_loc3_.itemId == param1)
            {
               return _loc3_.canTrade == 1;
            }
         }
         return false;
      }
      
      public function getDataForCharacterInfoWindow() : Object
      {
         var _loc1_:Object = {};
         _loc1_.id = this.stats.id;
         _loc1_.name = this.stats.name;
         _loc1_.job = JobTool.getJobString(this.stats.job);
         _loc1_.level = this.stats.level;
         _loc1_.family = this.guildName;
         _loc1_.spouse = "";
         _loc1_.hp = this.stats.hp;
         _loc1_.maxHp = this.stats.maxHp;
         _loc1_.mp = this.stats.mp;
         _loc1_.maxMp = this.stats.maxMp;
         _loc1_.experience = this.stats.experience;
         _loc1_.maxExp = ExpTable.getExpNeededForLevel(this.stats.level);
         _loc1_.breath = this.stats.zq;
         _loc1_.fame = this.stats.crime;
         _loc1_.ability = this.stats.remainingAp;
         _loc1_.ap_atk = this.stats.ap_ATK;
         _loc1_.ap_def = this.stats.ap_DEF;
         _loc1_.ap_dex = this.stats.ap_DEX;
         _loc1_.ap_phy = this.stats.ap_PHY;
         _loc1_.atk = int(FightValue.atk);
         _loc1_.def = int(FightValue.def);
         _loc1_.bsk = int(FightValue.bsk);
         _loc1_.avd = int(FightValue.avd);
         _loc1_.attackSpeed = int(FightValue.attackSpeed);
         _loc1_.moveSpeed = int(FightValue.walkSpeed);
         _loc1_.damageReflect = this.stats.damageReflect;
         _loc1_.damageReduce = this.stats.damageReduce;
         _loc1_.ignoreDef = this.stats.ignoreDef;
         _loc1_.equippedItems = Boolean(this.equippedItems) ? ItemFactory.createInitEqpedItems(this.equippedItems) : [];
         return _loc1_;
      }
      
      public function getQuest(param1:int) : *
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this.startedQuestInfos)
         {
            if(_loc2_.questId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function autoDistributeAP() : void
      {
         UI.getInstance().onConfirmDistributePoints(null);
      }
      
      public function getAttackSkills() : Array
      {
         var _loc3_:int = 0;
         var _loc1_:Array = [];
         switch(this.stats.job)
         {
            case CocoJob.NINJA_FIRE:
               _loc1_.push(Job100.Attack1);
               _loc1_.push(Job100.Attack2);
               _loc1_.push(Job100.Attack3);
               break;
            case CocoJob.NINJA_WATER:
               _loc1_.push(Job200.Attack1);
               _loc1_.push(Job200.Attack2);
               _loc1_.push(Job200.Attack3);
               break;
            case CocoJob.NINJA_LIGHTING:
               _loc1_.push(Job300.Attack1);
               _loc1_.push(Job300.Attack2);
               _loc1_.push(Job300.Attack3);
               break;
            case CocoJob.NINJA_WIND:
               _loc1_.push(Job400.Attack1);
               _loc1_.push(Job400.Attack2);
               _loc1_.push(Job400.Attack3);
         }
         _loc1_.push(Job0.Debuff1);
         _loc1_.push(Job0.Debuff2);
         _loc1_.push(Job0.Debuff3);
         _loc1_.push(Job0.Debuff4);
         _loc1_.push(Job0.Debuff5);
         _loc1_.push(Job0.FamilyAcv1);
         _loc1_.push(Job0.FamilyAcv2);
         _loc1_.push(Job0.FamilyAcv3);
         _loc1_.push(Job0.FamilyAcv4);
         _loc1_.push(Job0.JINSHU_YUE_DU);
         _loc1_.push(Job0.JINSHU_TIAN_ZHAO);
         var _loc2_:Array = [0];
         for each(_loc3_ in _loc1_)
         {
            if(this.getSkillLevel(_loc3_) > 0)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public function getPetAttackSkills() : Array
      {
         var _loc2_:CocoPet = null;
         var _loc3_:SkillInfo = null;
         var _loc1_:Array = [];
         for each(_loc2_ in this.petData)
         {
            if(_loc2_.status == CocoPet.STATUS_ATTACK)
            {
               for each(_loc3_ in _loc2_.skills)
               {
                  if(SkillDataTool.getPetSkillType(_loc3_.id) == 0 && !SkillDataTool.isPetSkillForPlayer(_loc3_.id))
                  {
                     _loc1_.push(_loc3_.id);
                  }
               }
            }
         }
         return _loc1_;
      }
      
      public function updateSkill(param1:SkillInfo) : SkillInfo
      {
         var _loc2_:SkillInfo = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:String = null;
         for each(_loc2_ in this.skillInfoList)
         {
            if(_loc2_.id == param1.id)
            {
               if(_loc2_.masterLevel != param1.masterLevel)
               {
                  _loc3_ = param1.masterLevel - _loc2_.masterLevel;
                  if(_loc3_ > 0 && SkillDataTool.isSkillXinfa(_loc2_.id))
                  {
                     _loc4_ = StringTool.getSkillString(_loc2_.id);
                     _loc5_ = CN.replaceString(LangUtil.get("SKILL_SHU_LIAN_DU"),_loc4_);
                     API.player.player_addAttriChangeTip(_loc5_,_loc3_,true,CocoStatType.ZQ);
                     UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_XINFA_GET,_loc4_,_loc3_));
                  }
                  _loc2_.masterLevel = param1.masterLevel;
               }
               _loc2_.skillLevel = param1.skillLevel;
               return _loc2_;
            }
         }
         this.skillInfoList.push(param1);
         if(UI.getInstance().content.guajiWindow)
         {
            UI.getInstance().content.guajiWindow.updateSkills();
         }
         if(UI.getInstance().content.xinfaWindow)
         {
            UI.getInstance().content.xinfaWindow.setData();
         }
         return param1;
      }
      
      public function getItemCountWithId(param1:int, param2:int) : int
      {
         var _loc5_:IItem = null;
         var _loc3_:ItemList = this.getItemsById(param1,param2);
         var _loc4_:int = 0;
         for each(_loc5_ in _loc3_)
         {
            _loc4_ += _loc5_.quantity;
         }
         return _loc4_;
      }
      
      public function set systemTime(param1:Number) : void
      {
         this.gameStartTime = getTimer();
         this._systemTime = param1;
      }
      
      private function getBagCommonEmptyPosition(param1:ItemList, param2:int) : int
      {
         var _loc4_:IItem = null;
         var _loc5_:int = 0;
         var _loc3_:ItemList = new ItemList();
         for each(_loc4_ in param1)
         {
            if(_loc4_.position > 0)
            {
               _loc3_.push(_loc4_);
            }
         }
         if(Boolean(_loc3_) && _loc3_.length > 0)
         {
            _loc3_.sortOn("position",Array.NUMERIC);
            _loc5_ = 0;
            while(_loc5_ < _loc3_.length)
            {
               if(_loc3_[_loc5_].position - 1 != _loc5_)
               {
                  return _loc5_ + 1;
               }
               _loc5_++;
            }
            if(param2 > _loc3_.length)
            {
               return _loc3_.length + 1;
            }
            return -1;
         }
         return 1;
      }
      
      public function setFriendChannel(param1:int, param2:int) : void
      {
         var _loc3_:BuddyGroup = null;
         var _loc4_:BuddyMemeber = null;
         for each(_loc3_ in this.friendGroupList)
         {
            for each(_loc4_ in _loc3_.members)
            {
               if(_loc4_.id == param1)
               {
                  if(_loc4_.channelId == -1 && param2 > 0)
                  {
                     API.ui.addNotice(_loc4_.name + LangUtil.get("DATACENTER_IS_ONLINE"));
                  }
                  else if(_loc4_.channelId > 0 && param2 == -1)
                  {
                     API.ui.addNotice(_loc4_.name + LangUtil.get("DATACENTER_IS_OFFLINE"));
                  }
                  _loc4_.channelId = param2;
                  return;
               }
            }
         }
      }
      
      public function getEquipedItemById(param1:int) : ItemData
      {
         var _loc2_:* = undefined;
         if(param1 > 0)
         {
            _loc2_ = EquipmentPosition.getItemEquipPosition(param1);
            if(typeof _loc2_ == "number" || _loc2_ is Number)
            {
               return this.getEquipedItemBySlot(_loc2_);
            }
         }
         return null;
      }
      
      public function addCoupleSkillsToSkillInfoList(param1:SkillInfoList, param2:int = -1) : void
      {
         var _loc5_:int = 0;
         var _loc6_:SkillInfo = null;
         var _loc3_:int = param2 == -1 ? this.stats.level : param2;
         var _loc4_:int = 3;
         while(_loc4_ < 7)
         {
            _loc5_ = int(Job0["couple" + _loc4_]);
            if(SkillDataTool.getSkillReqLevel(_loc5_) > _loc3_)
            {
               break;
            }
            _loc6_ = new SkillInfo();
            _loc6_.id = _loc5_;
            _loc6_.skillLevel = 1;
            param1.push(_loc6_);
            _loc4_++;
         }
      }
      
      public function getDataForSkill(param1:SkillInfoList = null, param2:int = -1, param3:int = -1) : Object
      {
         var _loc8_:Array = null;
         var _loc9_:SkillInfoList = null;
         var _loc10_:SkillInfo = null;
         var _loc11_:Object = null;
         var _loc4_:Object = {};
         var _loc5_:int = param2 == -1 ? this.stats.job : param2;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < 5)
         {
            _loc8_ = [];
            _loc4_["groups" + (_loc6_ + 1)] = _loc8_;
            _loc9_ = this.getSkillInfoListForJob(_loc5_,_loc6_,param1);
            _loc7_ = 0;
            while(_loc7_ < _loc9_.length)
            {
               _loc10_ = _loc9_[_loc7_];
               _loc11_ = this.createSkillObject(_loc10_,param3);
               _loc8_.push(_loc11_);
               _loc7_++;
            }
            _loc6_++;
         }
         return _loc4_;
      }
      
      public function getSkillInfoListForJob(param1:int, param2:int, param3:SkillInfoList = null) : SkillInfoList
      {
         var id:int = 0;
         var job:int = param1;
         var page:int = param2;
         var othersSkillInfoList:SkillInfoList = param3;
         var createSkillInfo:Function = function(param1:int):SkillInfo
         {
            var _loc4_:SkillInfo = null;
            var _loc2_:SkillInfo = new SkillInfo();
            _loc2_.id = param1;
            _loc2_.skillLevel = 0;
            if(param1 == 0)
            {
               _loc2_.skillLevel = 1;
            }
            var _loc3_:SkillInfoList = othersSkillInfoList == null ? skillInfoList : othersSkillInfoList;
            for each(_loc4_ in _loc3_)
            {
               if(_loc4_.id == _loc2_.id)
               {
                  _loc2_.skillLevel = _loc4_.skillLevel;
                  _loc2_.masterLevel = _loc4_.masterLevel;
               }
            }
            return _loc2_;
         };
         var skillList:SkillInfoList = new SkillInfoList();
         var ids:Array = this.getSkillIdsForJob(job,page);
         for each(id in ids)
         {
            skillList.push(createSkillInfo(id));
         }
         return skillList;
      }
      
      public function get cashMoney() : Number
      {
         return this._dataProtector.readNumber(2);
      }
      
      public function getItemByOtherSlot(param1:int, param2:int = 0) : EqpData
      {
         switch(param2)
         {
            case 0:
               return this.getOtherSlotFromList(UIConfig.otherEquipData,param1);
            case 1:
               return this.getOtherSlotFromList(UIConfig.rankEquipData,param1);
            default:
               return null;
         }
      }
      
      private function simpleExchangeSlots(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:IItem = this.getItemBySlot(param2,param1);
         var _loc5_:IItem = this.getItemBySlot(param3,param1);
         if(_loc5_)
         {
            _loc5_.position = param2;
         }
         _loc4_.position = param3;
      }
      
      public function getBaseDef() : int
      {
         return int(32 + 2 * (this.stats.level - 1) + 2 * this.stats.ap_DEF);
      }
      
      public function getStartedQuest(param1:int) : *
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this.startedQuestList)
         {
            if(param1 == _loc2_.id)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      private function getItemIndexFromList(param1:Array, param2:int) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_].position == param2)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return -1;
      }
      
      public function updateItenDataCanTrade(param1:int, param2:Boolean) : void
      {
         var _loc5_:IItem = null;
         if(param1 < 0)
         {
            return;
         }
         var _loc3_:int = int(this.commonItems.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.commonItems[_loc4_];
            if(_loc5_.position == param1)
            {
               _loc5_.canTrade = param2 == true ? 1 : 0;
            }
            _loc4_++;
         }
      }
      
      public function removeEquipedItem(param1:int) : void
      {
         var _loc3_:IItem = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.equippedItems.length)
         {
            _loc3_ = this.equippedItems[_loc2_];
            if(_loc3_.itemId == param1)
            {
               this.equippedItems.splice(_loc2_,1);
               break;
            }
            _loc2_++;
         }
      }
      
      public function getPlayerNameInParty(param1:int) : String
      {
         var _loc3_:PartyCharacter = null;
         var _loc2_:String = null;
         if(Boolean(this.partyStatus) && Boolean(this.partyStatus.partyCharacters))
         {
            for each(_loc3_ in this.partyStatus.partyCharacters)
            {
               if(_loc3_.partyCharId == param1)
               {
                  _loc2_ = _loc3_.partyCharName;
                  break;
               }
            }
         }
         return _loc2_;
      }
      
      public function getEquipedItemBySlot(param1:int) : ItemData
      {
         var _loc2_:IItem = null;
         if(param1 == EquipmentPosition.HunJie)
         {
            _loc2_ = this.getItemBySlotFromList(this.hunjieItems,param1);
         }
         else
         {
            _loc2_ = this.getItemBySlotFromList(this.equippedItems,param1);
         }
         if(_loc2_)
         {
            if(param1 == EquipmentPosition.HunJie)
            {
               return ItemFactory.IItem2ItemData(_loc2_) as HunjieData;
            }
            return ItemFactory.IItem2ItemData(_loc2_) as EqpData;
         }
         return null;
      }
      
      public function isBlocked(param1:int, param2:String = "") : Boolean
      {
         var _loc3_:int = 0;
         if(param1 != -1)
         {
            _loc3_ = 0;
            while(_loc3_ < this._blockFriends.length)
            {
               if(this._blockFriends[_loc3_]["id"] == param1)
               {
                  return true;
               }
               _loc3_++;
            }
            return false;
         }
         _loc3_ = 0;
         while(_loc3_ < this._blockFriends.length)
         {
            if(this._blockFriends[_loc3_]["name"] == param2)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function addCoupleSkills(param1:int) : void
      {
         var _loc5_:* = undefined;
         var _loc6_:SkillInfo = null;
         var _loc7_:int = 0;
         var _loc8_:SkillInfo = null;
         var _loc2_:Array = [];
         var _loc3_:HunjieData = ItemFactory.createSingleItem(param1) as HunjieData;
         if(_loc3_ != null)
         {
            for each(_loc5_ in _loc3_.exceptionList)
            {
               _loc6_ = new SkillInfo();
               _loc6_.skillLevel = _loc5_.skillLevel;
               _loc6_.id = _loc5_.skillId;
               _loc2_.push(_loc6_);
            }
         }
         var _loc4_:int = 3;
         while(_loc4_ < 7)
         {
            _loc7_ = int(Job0["couple" + _loc4_]);
            if(SkillDataTool.getSkillReqLevel(_loc7_) > this.stats.level)
            {
               break;
            }
            _loc8_ = new SkillInfo();
            _loc8_.id = _loc7_;
            _loc8_.skillLevel = 1;
            _loc2_.push(_loc8_);
            _loc4_++;
         }
         this.addSkillInfoList(_loc2_);
      }
      
      public function initCommonItems(param1:ItemList) : void
      {
         this.commonItems = param1;
         GuajiHandler.getInstance().ItemsChanged();
      }
      
      public function getItemBySlotFromList(param1:ItemList, param2:int) : IItem
      {
         var _loc3_:IItem = null;
         for each(_loc3_ in param1)
         {
            if(_loc3_.position == param2)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function getBaseMp() : int
      {
         return int(80 + 4 * this.stats.ap_PHY + 6 * (this.stats.level - 1));
      }
      
      public function get nowEquipShiZhuang() : Boolean
      {
         var _loc1_:int = this.stats.face;
         var _loc2_:String = ImgUtil.lpad(_loc1_,8);
         return _loc2_.charAt(0) != "0";
      }
      
      public function getBaseBsk() : int
      {
         return int(50 + 4 * (this.stats.ap_DEX / 5) + this.stats.ap_DEX % 5 - this.stats.ap_DEX % 5 / 3);
      }
      
      public function setItemCount(param1:int, param2:int, param3:int, param4:IItem = null) : void
      {
         switch(param2)
         {
            case ItemType.EQUIPPED:
               this.updateItemCount(this.equippedItems,param1,param3,param4);
               break;
            case ItemType.ShenQi:
               this.updateItemCount(this.shenQiItems,param1,param3,param4);
               break;
            case ItemType.HunJie:
               this.updateHunjieList(this.hunjieItems,param1,param3,param4);
               break;
            case ItemType.LIngQi:
               ItemManager.getInstance().moveItem_LingQi(param1,param3);
               break;
            case ItemType.RenJu:
               ItemManager.getInstance().moveItem_RenJu(param1,param3);
               break;
            default:
               this.updateItemCount(this.commonItems,param1,param3,param4);
               GuajiHandler.getInstance().ItemsChanged();
         }
      }
      
      private function getItemByIdFromList(param1:ItemList, param2:int) : IItem
      {
         var _loc3_:IItem = null;
         for each(_loc3_ in param1)
         {
            if(_loc3_.itemId == param2)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function getFirstTypePassivizeSkills() : Array
      {
         var _loc2_:Object = null;
         var _loc3_:SkillInfo = null;
         var _loc1_:Array = [];
         for each(_loc3_ in this.skillInfoList)
         {
            if(SkillDataTool.isSkillXinfa(_loc3_.id))
            {
               _loc2_ = this.createSkillObject(_loc3_);
               _loc1_.push(_loc2_);
            }
         }
         return _loc1_;
      }
      
      public function updateTaoZhuangAddedAttribute() : void
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc1_:CharacterAttribute = new CharacterAttribute();
         var _loc2_:Array = ItemFactory.ItemList2Array(this.equippedItems);
         var _loc3_:Object = ObjectAccessor.getFromObject(ImgUtil.getImg(ImgType.Etc,"EquipSystem"),["taozhuang"]);
         var _loc4_:Array = [];
         if(ItemFactory.isAllPurple(_loc2_))
         {
            _loc4_.push(_loc3_["quanzi"]);
         }
         if(ItemFactory.isFullStar(_loc2_))
         {
            _loc4_.push(_loc3_["manxin"]);
         }
         if(ItemFactory.isFullStone(_loc2_))
         {
            _loc4_.push(_loc3_["manrong"]);
         }
         if(ItemFactory.isSameStage(_loc2_))
         {
            _loc4_.push(_loc3_["dengjie"]);
         }
         for each(_loc5_ in _loc4_)
         {
            for each(_loc6_ in _loc5_)
            {
               _loc7_ = _loc6_["type"];
               _loc8_ = int(_loc6_["valueProb"]);
               switch(_loc7_)
               {
                  case "maxmp":
                  case "maphp":
                     break;
                  case "atk":
                     _loc1_.ATKR = _loc8_;
                     break;
                  case "avd":
                     _loc1_.AVDR = _loc8_;
                     break;
                  case "def":
                     _loc1_.DEFR = _loc8_;
                     break;
                  case "bsk":
                     _loc1_.BSKR = _loc8_;
               }
            }
         }
         this.addedTaoZhuangAttribute = _loc1_;
      }
      
      public function getPetMaxLevel() : int
      {
         var _loc2_:Array = null;
         var _loc1_:int = int(this.petData.length);
         if(_loc1_ > 0)
         {
            _loc2_ = this.petData.concat().sortOn("level",Array.DESCENDING | Array.NUMERIC);
            return _loc2_[0].level;
         }
         return 0;
      }
      
      public function get bandMoney() : Number
      {
         return this._dataProtector.readNumber(3);
      }
      
      public function canUpgradeSkill(param1:int, param2:int) : Boolean
      {
         var _loc3_:int = SkillReqTable.getSkillReqLevel(param2);
         var _loc4_:int = SkillReqTable.getSkillReqBreath(param2,param1);
         var _loc5_:int = SkillReqTable.getSkillReqCoins(param2,param1);
         var _loc6_:Boolean = this.stats.level >= _loc3_;
         _loc6_ &&= this.stats.zq >= _loc4_;
         return _loc6_ && this.cocoNuts >= _loc5_;
      }
      
      public function updateInventoryNewItemList(param1:Array) : ItemList
      {
         var _loc6_:ItemSortInfo = null;
         var _loc7_:IItem = null;
         var _loc2_:ItemList = this.commonItems;
         var _loc3_:ItemList = new ItemList();
         var _loc4_:int = 0;
         var _loc5_:int = int(param1.length);
         while(_loc4_ < _loc5_)
         {
            _loc6_ = param1[_loc4_];
            _loc7_ = this.getItemByUniqueId(_loc6_.uniqueId);
            if(_loc7_ != null)
            {
               _loc7_.position = _loc6_.position;
               _loc7_.quantity = _loc6_.quantity;
               _loc3_.push(_loc7_);
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function getHPPercent() : Number
      {
         return this.stats.hp / this.stats.maxHp;
      }
      
      public function setItemsCoolWithCoolType(param1:int, param2:int) : void
      {
         var _loc5_:ItemData = null;
         var _loc6_:IItem = null;
         var _loc3_:ItemData = new ItemData(param1);
         var _loc4_:int = _loc3_.coolType;
         if(_loc4_ == 0 || !ItemType.isItemXiaoHao(param1))
         {
            SkillHandler.getInstance().setItemCooltime(_loc3_.itemId,param2 * 1000);
            return;
         }
         for each(_loc6_ in this.commonItems)
         {
            _loc5_ = ItemFactory.IItem2ItemData(_loc6_);
            if(_loc5_.coolType == _loc4_ && ItemType.isItemXiaoHao(_loc6_.itemId))
            {
               SkillHandler.getInstance().setItemCooltime(_loc6_.itemId,param2 * 1000);
            }
         }
         KuaFuManager.getInstance().setItemCooltime(_loc4_,param2);
      }
      
      public function get systemTime() : Number
      {
         return this._systemTime;
      }
      
      public function isItemAt_KunChongPanel(param1:int) : Boolean
      {
         return MathAD.isInRange(param1,-203,-200);
      }
      
      public function updateCommonItems2(param1:ItemData) : void
      {
         var _loc4_:IItem = null;
         var _loc2_:int = int(this.commonItems.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this.commonItems[_loc3_];
            if(_loc4_.position == param1.position)
            {
               this.commonItems.splice(_loc3_,1,param1);
            }
            _loc3_++;
         }
      }
      
      public function getSkillLevel(param1:int) : int
      {
         if(param1 == 0)
         {
            return 1;
         }
         var _loc2_:SkillInfo = this.getSkillInfo(param1);
         var _loc3_:int = _loc2_.skillLevel;
         if(_loc3_ > 0)
         {
            _loc3_ += this.getAddedSkillLevel(param1);
         }
         return _loc3_;
      }
      
      public function set cocoNutsBind(param1:Number) : void
      {
         this._dataProtector.writeNumber(1,param1);
      }
      
      public function removeSkillInfoList(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         var _loc4_:SkillInfo = null;
         var _loc5_:* = undefined;
         for each(_loc2_ in param1)
         {
            _loc3_ = false;
            for each(_loc4_ in this.skillInfoList)
            {
               if(_loc4_.id == _loc2_)
               {
                  _loc4_.skillLevel = 0;
                  _loc4_.masterLevel = 0;
                  _loc3_ = true;
                  _loc5_ = this.createSkillObject(_loc4_);
                  if(UI.getInstance().content.skillWindow)
                  {
                     UI.getInstance().content.skillWindow.updateSingleData(_loc5_);
                  }
                  break;
               }
            }
         }
      }
      
      public function updatePlayerStats(param1:CocoStatItemList) : void
      {
         var _loc2_:CocoStatItem = null;
         if(this.firstInitTime == 0)
         {
            this.firstInitTime = getTimer();
         }
         else if(this.isInitUpdate && getTimer() - this.firstInitTime > 5000)
         {
            this.isInitUpdate = false;
         }
         for each(_loc2_ in param1)
         {
            this.updateOneStatu(_loc2_);
         }
      }
      
      public function getSkillObject(param1:int) : Object
      {
         var _loc2_:SkillInfo = this.getSkillInfo(param1);
         return this.createSkillObject(_loc2_);
      }
      
      public function getPetCanStudySkills(param1:int, param2:Array) : Array
      {
         var _loc4_:SkillInfo = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc3_:Array = [];
         for each(_loc4_ in param2)
         {
            _loc3_.push(_loc4_.id);
         }
         _loc5_ = [];
         _loc6_ = PicTool.getPetObject(param1);
         _loc7_ = ObjectAccessor.getFromObject(_loc6_,["skills"]);
         for each(_loc8_ in _loc7_)
         {
            if(_loc8_.hasOwnProperty("skillid"))
            {
               _loc9_ = int(_loc8_["skillid"]);
               if(_loc3_.indexOf(_loc9_) == -1)
               {
                  _loc5_.push(_loc9_);
               }
            }
         }
         return _loc5_;
      }
      
      public function getCharacterInfo(param1:CharacterFullInfo) : Object
      {
         var charInfo:CharacterFullInfo = param1;
         var charInfo2CharStats:Function = function(param1:CharacterFullInfo):CharacterStats
         {
            var _loc2_:CharacterStats = new CharacterStats();
            _loc2_.id = param1.cid;
            _loc2_.hp = param1.hp;
            _loc2_.mp = param1.mp;
            _loc2_.job = param1.job;
            _loc2_.level = param1.level;
            _loc2_.experience = param1.exp;
            return _loc2_;
         };
         var ret:Object = {};
         ret.id = charInfo.cid;
         ret.name = charInfo.charName;
         ret.job = JobTool.getJobString(charInfo.job);
         ret.level = charInfo.level;
         ret.face = charInfo.face;
         ret.family = charInfo.familyName;
         ret.hp = charInfo.hp;
         ret.maxHp = charInfo.maxHp;
         ret.mp = charInfo.mp;
         ret.maxMp = charInfo.maxMp;
         ret.experience = charInfo.exp;
         ret.maxExp = charInfo.expTotalNeed != 0 ? charInfo.expTotalNeed : 1;
         ret.breath = charInfo.zq;
         ret.fame = charInfo.crime;
         ret.ability = 0;
         ret.spouse = charInfo.spouseName;
         ret.atk = charInfo.atk;
         ret.def = charInfo.def;
         ret.bsk = charInfo.bsk;
         ret.avd = charInfo.avd;
         ret.attackSpeed = charInfo.atkSpeed;
         ret.moveSpeed = charInfo.wlkSpeed;
         ret.skillLevel = charInfo.skillLevel;
         ret.jingmaiLevel = charInfo.jingmaiLevel;
         ret.jinmaiTotalLevel = charInfo.jinmaiTotalLevel;
         ret.chengjiuPoints = charInfo.chengjiuPoints;
         ret.petLimit = charInfo.petLimit;
         ret.petList = charInfo.petList;
         ret.anqiLevel = charInfo.anqiLevel;
         ret.anqiMaster = charInfo.anqiMaster;
         ret.anqiStage = charInfo.anqiStage;
         ret.spiritList = charInfo.spiritList;
         ret.xielunyanStage = charInfo.xielunyanStage;
         ret.xielunyanCount = charInfo.xielunyanCount;
         ret.rouquanState = charInfo.rouquanState;
         ret.rouquanEatCount = charInfo.rouquanEatCount;
         ret.lunhuiyanStage = charInfo.lunhuiyanStage;
         ret.lunhuiyanEatCount = charInfo.lunhuiyanEatCount;
         ret.lunhuiSkills = charInfo.lunhuiSkills;
         ret.kunChongItems = ItemFactory.createInitEqpedItems(charInfo.kunChongItems);
         ret.jieYinState = charInfo.jieyinState;
         ret.jieYinEatCount = charInfo.jieyinEatCount;
         ret.damageReflect = charInfo.damageReflect;
         ret.damageReduce = charInfo.damageReduce;
         ret.ignoreDef = charInfo.ignoreDef;
         ret.equippedItems = ItemFactory.createInitEqpedItems(charInfo.equippedItems);
         ret.roleCatalog = charInfo.roleCatalog;
         ret.petCatalog = charInfo.petCatalog;
         ret.roleCollected = charInfo.roleCollected;
         ret.petCollected = charInfo.petCollected;
         return ret;
      }
      
      private function updateOneStatu(param1:CocoStatItem) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Number = Number(NaN);
         var _loc6_:EffectInfo = null;
         var _loc7_:Effect = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Character = null;
         var _loc12_:PortraitHead = null;
         var _loc13_:int = 0;
         var _loc14_:Number = Number(NaN);
         var _loc15_:* = undefined;
         var _loc2_:* = UI.getInstance().content;
         switch(param1.type)
         {
            case CocoStatType.CRIME:
               _loc3_ = param1.value - this.stats.crime;
               if(_loc3_ > 0 || _loc3_ < 0)
               {
                  if(!this.isInitUpdate)
                  {
                     API.player.player_addAttriChangeTip(CN.CHARACTOR_POPULAR,_loc3_ > 0 ? _loc3_ : -_loc3_,_loc3_ > 0 ? true : false,CocoStatType.CRIME);
                     UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_CRIMBE_GET,_loc3_ > 0 ? "+" + _loc3_ : _loc3_));
                  }
               }
               this.stats.crime = param1.value;
               UI.getInstance().setCharacterData(this.getDataForCharacterInfoWindow());
               PVPHandler.getInstance().checkAddCrimeBuff(this.stats.crime);
               PVPHandler.getInstance().setCharNameByCrime(this.stats.id,this.stats.crime,true);
               break;
            case CocoStatType.EXP:
               _loc4_ = param1.value - this.stats.experience;
               if(_loc4_ > 0)
               {
                  if(!this.isInitUpdate)
                  {
                     API.player.player_addAttriChangeTip(CN.CHARACTOR_EXP,_loc4_,true,CocoStatType.EXP);
                     UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_EXT,"+" + _loc4_));
                  }
               }
               _loc5_ = ExpTable.getExpNeededForLevel(this.stats.level);
               param1.value = param1.value > 0 ? param1.value : 0;
               this.stats.experience = param1.value;
               UI.getInstance().content.menuPane.setEXP(param1.value,_loc5_);
               break;
            case CocoStatType.HP:
               if(this.stats == null)
               {
                  _loc13_ = 0;
               }
               else
               {
                  _loc13_ = param1.value - this.stats.hp;
               }
               if(_loc13_ == 0)
               {
                  break;
               }
               if(_loc13_ > 0 && !this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_HP,_loc13_,true,CocoStatType.HP);
               }
               this.stats.hp = param1.value > 0 ? int(param1.value) : 0;
               this.stats.maxHp = Math.max(this.stats.hp,this.stats.maxHp);
               UI.getInstance().content.charactorInfoPane.setHP(this.stats.hp,this.stats.maxHp);
               API.player.checkDie(this.stats.hp);
               this.updateHeartBreak();
               break;
            case CocoStatType.MAXHP:
               _loc13_ = param1.value - this.stats.maxHp;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_MAX_HP,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.MAXHP);
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_MAXHP_GET,_loc13_ > 0 ? "+" + _loc13_ : _loc13_));
               }
               this.stats.maxHp = param1.value;
               this.stats.hp = Math.min(this.stats.hp,this.stats.maxHp);
               UI.getInstance().content.charactorInfoPane.setHP(this.stats.hp,this.stats.maxHp);
               break;
            case CocoStatType.MP:
               _loc13_ = param1.value - this.stats.mp;
               if(_loc13_ > 0)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_MP,_loc13_,true,CocoStatType.MP);
               }
               this.stats.mp = param1.value > 0 ? int(param1.value) : 0;
               this.stats.maxMp = Math.max(this.stats.mp,this.stats.maxMp);
               UI.getInstance().content.charactorInfoPane.setMP(this.stats.mp,this.stats.maxMp);
               break;
            case CocoStatType.MAXMP:
               _loc13_ = param1.value - this.stats.maxMp;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_MAX_MP,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.MAXMP);
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_MAXMP_GET,_loc13_ > 0 ? "+" + _loc13_ : _loc13_));
               }
               this.stats.maxMp = param1.value;
               this.stats.mp = Math.min(this.stats.mp,this.stats.maxMp);
               UI.getInstance().content.charactorInfoPane.setMP(this.stats.mp,this.stats.maxMp);
               break;
            case CocoStatType.JOB:
               this.stats.job = param1.value;
               UI.getInstance().setSkillData(this.getDataForSkill());
               UI.getInstance().content.charactorInfoPane.setProfession(JobTool.getJobString(param1.value));
               _loc6_ = new EffectInfo("Effect_jobChange",API.player.x,API.player.y,null,null,false);
               _loc6_.target = API.player;
               _loc7_ = new Effect(_loc6_);
               API.world.effectHandler.add(_loc7_);
               break;
            case CocoStatType.LEVEL:
               if(this.stats.level == param1.value)
               {
                  break;
               }
               this.stats.level = param1.value;
               UI.getInstance().content.charactorInfoPane.setLevel(this.stats.level);
               UI.getInstance().setCharacterData(this.getDataForCharacterInfoWindow());
               UI.getInstance().content.showUpLevelGuideTipPane(this.stats.level);
               if(UI.getInstance().content.itemFrame.parent)
               {
                  UI.getInstance().content.itemFrame.updateCurrentCategoryBagData();
               }
               if(UI.getInstance().content.itemFrame.parent)
               {
                  UI.getInstance().content.itemFrame.checkIsFitMe();
               }
               if(this.spouseId != 0)
               {
                  this.addCoupleSkills(0);
               }
               if(_loc2_.skillWindow)
               {
                  this.setSkillStudyState();
                  _loc2_.skillWindow.setStudyState();
                  _loc2_.skillWindow.refreshUpgradeState();
                  _loc2_.skillWindow.refreshDetailData();
               }
               _loc6_ = new EffectInfo("Effect_levelUp",API.player.x,API.player.y,null,null,false);
               _loc6_.target = API.player;
               _loc7_ = new Effect(_loc6_);
               API.world.effectHandler.add(_loc7_);
               if(API.ui.content.charactorInfoPane)
               {
                  API.ui.content.charactorInfoPane.updateYuelishenfuVisible();
               }
               if(API.ui.content.smallMapWindow)
               {
                  API.ui.content.smallMapWindow.updateYuelishenfuVisible();
                  if(UIConfig.yuelishenfu_status)
                  {
                     API.ui.content.smallMapWindow.updateYuelishenfuData(UIConfig.yuelishenfu_status.count - UIConfig.yuelishenfu_status.index);
                  }
               }
               if(API.ui.content.bailianWindow)
               {
                  API.ui.content.bailianWindow.updateYiZhiButtonVisible();
               }
               API.ui.content.smallMapWindow.onLevelChanged();
               if(API.ui.content.charWindow)
               {
                  API.ui.content.charWindow.onLevelChanged();
               }
               if(param1.value >= XiuxingViewBar.LIMIT_LEVEL)
               {
                  if(!API.ui.content.xiuxingViewBar && Boolean(UIConfig.clearCd_status))
                  {
                     API.ui.content.showXiuxingWindow(UIConfig.clearCd_status);
                  }
               }
               if(param1.value >= XianfaViewBar.LIMIT_LEVEL)
               {
                  if(!API.ui.content.xianfaViewBar && Boolean(UIConfig.xianfa_status))
                  {
                     API.ui.content.showXianfaWindow(UIConfig.xianfa_status);
                  }
               }
               API.world.earthquake();
               break;
            case CocoStatType.COCONUTS:
               _loc8_ = param1.value - this.cocoNuts;
               if(_loc8_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_MONEY_GET,_loc8_ > 0 ? "+" + _loc8_ : _loc8_));
               }
               this.cocoNuts = param1.value;
               if(_loc2_.itemFrame)
               {
                  _loc2_.itemFrame.setGoldCoin(param1.value);
               }
               if(_loc2_.skillWindow)
               {
                  _loc2_.skillWindow.refreshUpgradeState();
                  _loc2_.skillWindow.refreshDetailData();
               }
               if(API.ui.content.famillyManager.gongMoneyWindow)
               {
                  API.ui.content.famillyManager.gongMoneyWindow.initView();
               }
               break;
            case CocoStatType.COCONUTS_BIND:
               _loc9_ = param1.value - this.cocoNutsBind;
               if(_loc9_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_BIND_MONEY_GET,_loc9_ > 0 ? "+" + _loc9_ : _loc9_));
               }
               this.cocoNutsBind = param1.value;
               break;
            case CocoStatType.CASH_BIND:
               _loc10_ = param1.value - this.bandMoney;
               if(!_loc10_)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_BAND_MONEY_GET,_loc10_ > 0 ? "+" + _loc10_ : _loc10_));
               }
               this.bandMoney = param1.value;
               if(UI.getInstance().content.itemFrame)
               {
                  UI.getInstance().content.itemFrame.setBandMoney(param1.value);
               }
               if(_loc2_.cashShopWindow)
               {
                  _loc2_.cashShopWindow.updateBandMoney(param1.value);
               }
               break;
            case CocoStatType.AVAILABLEAP:
               if(this.stats.level > 7)
               {
                  if(param1.value > 0)
                  {
                     if(this.stats.remainingAp != param1.value)
                     {
                        API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_CHAR_POINTS);
                     }
                  }
                  else
                  {
                     API.ui.content.removeMessageTipPane2(MessageTipPane2.TYPE_CHAR_POINTS);
                  }
               }
               this.stats.remainingAp = param1.value;
               if(_loc2_.charWindow)
               {
                  _loc2_.charWindow.setAbilityPoint(this.stats.remainingAp);
               }
               break;
            case CocoStatType.AP_ATK:
               this.stats.ap_ATK = param1.value;
               break;
            case CocoStatType.AP_DEF:
               this.stats.ap_DEF = param1.value;
               break;
            case CocoStatType.AP_DEX:
               this.stats.ap_DEX = param1.value;
               break;
            case CocoStatType.AP_PHY:
               this.stats.ap_PHY = param1.value;
               break;
            case CocoStatType.FACE:
               _loc11_ = API.player;
               this.stats.face = param1.value;
               _loc12_ = new PortraitHead();
               _loc12_.skin = param1.value;
               API.ui.content.charactorInfoPane.setCharacterImage(_loc12_);
               _loc11_.characterAnimation.face = param1.value;
               if(_loc2_.charWindow)
               {
                  _loc2_.charWindow.setMyImgChar(param1.value);
               }
               break;
            case CocoStatType.ZQ:
               _loc13_ = param1.value - this.stats.zq;
               if(_loc13_ != 0)
               {
                  if(!this.isInitUpdate)
                  {
                     UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_ZQ_GET,_loc13_ > 0 ? "+" + _loc13_ : _loc13_));
                     API.player.player_addAttriChangeTip(CN.CHARACTOR_BREATH,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ZQ);
                  }
                  this.stats.zq = param1.value;
                  if(_loc2_.skillWindow)
                  {
                     _loc2_.skillWindow.refreshUpgradeState();
                     _loc2_.skillWindow.refreshDetailData();
                  }
               }
               break;
            case CocoStatType.ATK:
               _loc13_ = param1.value - this.stats.sec_atk;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_ATK,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ATK);
               }
               this.stats.sec_atk = param1.value;
               break;
            case CocoStatType.DEF:
               _loc13_ = param1.value - this.stats.sec_def;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_DEF,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ATK);
               }
               this.stats.sec_def = param1.value;
               break;
            case CocoStatType.BSK:
               _loc13_ = param1.value - this.stats.sec_bsk;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_BSK,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ATK);
               }
               this.stats.sec_bsk = param1.value;
               break;
            case CocoStatType.AVD:
               _loc13_ = param1.value - this.stats.sec_avd;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_AVD,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ATK);
               }
               this.stats.sec_avd = param1.value;
               break;
            case CocoStatType.ATK_SPEED:
               _loc13_ = param1.value - this.stats.sec_atkSpeed;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_ATKS,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ATK);
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_ATKS,(_loc13_ > 0 ? "+" : "") + _loc13_));
               }
               this.stats.sec_atkSpeed = param1.value;
               UI.getInstance().setSkillData(this.getDataForSkill());
               UI.getInstance().content.menuPane.updateAllCharSkill();
               break;
            case CocoStatType.WLK_SPEED:
               _loc13_ = param1.value - this.stats.sec_wlkSpeed;
               if(_loc13_ == 0)
               {
                  break;
               }
               if(!this.isInitUpdate)
               {
                  UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_WLKS,(_loc13_ > 0 ? "+" : "") + _loc13_));
                  API.player.player_addAttriChangeTip(CN.CHARACTOR_WLKS,Math.abs(_loc13_),_loc13_ > 0,CocoStatType.ATK);
               }
               this.stats.sec_wlkSpeed = param1.value;
               _loc14_ = SkillHandler.getInstance().getWalkSpeedFactor();
               World.getInstance().player.walkSpeedFactor = _loc14_;
               if(API.petHandler.attackPet)
               {
                  API.petHandler.attackPet.walkSpeedFactor = _loc14_;
               }
               if(API.petHandler.myFuShenPet)
               {
                  API.petHandler.myFuShenPet.walkSpeedFactor = _loc14_;
               }
               break;
            case CocoStatType.PET_LIMIT:
               PetDataManage.curSoltNum = param1.value;
               _loc15_ = UI.getInstance().content.petWindow;
               if(_loc15_)
               {
                  _loc15_.updateShouLanList();
               }
               break;
            case CocoStatType.ADD_SKILL_LEVEL:
               if(this.addedSkillLevel != param1.value)
               {
                  this.addedSkillLevel = param1.value;
                  UI.getInstance().setSkillData(this.getDataForSkill());
               }
               break;
            case CocoStatType.ADD_JOB_SKILL_LEVEL:
               if(this.addedJobSkillLevel != param1.value)
               {
                  this.addedJobSkillLevel = param1.value;
                  UI.getInstance().setSkillData(this.getDataForSkill());
               }
               break;
            case CocoStatType.ADD_WORLD_SKILL_LEVEL:
               if(this.addedWorldSkillLevel != param1.value)
               {
                  this.addedWorldSkillLevel = param1.value;
                  UI.getInstance().setSkillData(this.getDataForSkill());
               }
               break;
            case CocoStatType.TOTAL_CHARGE:
               break;
            case CocoStatType.ANQI_TRIGGER:
               SkillHandler.getInstance().addedSLJRate = param1.value;
               JingMaiSource.getInstance().onShouLiJianTriggleChanged();
               break;
            case CocoStatType.DAMAGE_REFLECT:
               this.stats.damageReflect = param1.value;
               break;
            case CocoStatType.DAMAGE_REDUCE:
               this.stats.damageReduce = param1.value;
               break;
            case CocoStatType.IGNORE_DEF:
               this.stats.ignoreDef = param1.value;
         }
         UI.getInstance().setCharacterData(this.getDataForCharacterInfoWindow());
      }
      
      public function getSkillDesc(param1:int, param2:int = 1) : String
      {
         var _loc3_:String = StringTool.getSkillString(param1,"desc");
         if(!_loc3_)
         {
            return "";
         }
         var _loc4_:Object = SkillDataTool.getSkillData(param1);
         var _loc5_:Number = ObjectAccessor.getFromObject(_loc4_,["info","type_attack","effect","valueBase"]);
         var _loc6_:Number = ObjectAccessor.getFromObject(_loc4_,["info","type_attack","effect","valueLevel"]);
         var _loc7_:Number = ObjectAccessor.getFromObject(_loc4_,["info","type_attr","valueLevel"]);
         var _loc8_:Number = ObjectAccessor.getFromObject(_loc4_,["info","type_defence","defProbLevel"]);
         var _loc9_:Number = ObjectAccessor.getFromObject(_loc4_,["info","type_attack","trigger","probLevel"]);
         var _loc10_:Number = ObjectAccessor.getFromObject(_loc4_,["info","type_attack","effect","timeLevel"]);
         var _loc11_:int = ObjectAccessor.getFromObject(_loc4_,["triggerSkill"]);
         var _loc12_:String = StringTool.getSkillString(_loc11_);
         if(_loc3_.indexOf("valueBase") > -1)
         {
            _loc3_ = _loc3_.replace("valueBase",((_loc5_ + 100) / 100).toPrecision(2));
         }
         if(_loc3_.indexOf("valueLevel") > -1)
         {
            _loc3_ = _loc3_.replace("valueLevel",_loc6_.toPrecision(2));
         }
         if(_loc3_.indexOf("attrLevel") > -1)
         {
            _loc3_ = _loc3_.replace("attrLevel",_loc7_.toPrecision(2));
         }
         if(_loc3_.indexOf("valueTotal") > -1)
         {
            _loc3_ = _loc3_.replace("valueTotal",(_loc7_ * param2).toPrecision(2));
         }
         if(_loc3_.indexOf("defLevel") > -1)
         {
            _loc3_ = _loc3_.replace("defLevel",_loc8_.toPrecision(2));
         }
         if(_loc3_.indexOf("probLevel") > -1)
         {
            _loc3_ = _loc3_.replace("probLevel",_loc9_.toPrecision(2));
         }
         if(_loc3_.indexOf("timeLevel") > -1)
         {
            _loc3_ = _loc3_.replace("timeLevel",(_loc10_ / 1000).toPrecision(2));
         }
         if(_loc3_.indexOf("triggerSkill") > -1)
         {
            _loc3_ = _loc3_.replace("triggerSkill",_loc12_);
         }
         return _loc3_.replace(/\r/g,"");
      }
      
      public function getBaseAtk() : int
      {
         return int(52 + 2 * (this.stats.level - 1) + 8 * (this.stats.ap_ATK / 5) + this.stats.ap_ATK % 5 + (this.stats.ap_ATK % 5 + 1) / 2);
      }
      
      public function exchangeSlots(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:IItem = null;
         var _loc5_:IItem = null;
         if(this.isItemAt_ItemWidnow(param2) && this.isItemAt_ItemWidnow(param3))
         {
            this.simpleExchangeSlots(param1,param2,param3);
         }
         else if(this.isItemAt_CharWindow(param2) && this.isItemAt_ItemWidnow(param3))
         {
            _loc4_ = this.getItemBySlot(param2,param1);
            _loc4_.position = param3;
            this.equippedItems.splice(this.equippedItems.indexOf(_loc4_),1);
            this.addedStats.remove(_loc4_ as CocoEquip);
            _loc5_ = this.getItemBySlot(param3,param1);
            if(_loc5_)
            {
               this.addedStats.append(_loc5_ as CocoEquip);
               _loc5_.position = param2;
               this.commonItems.splice(this.commonItems.indexOf(_loc5_),1);
               this.equippedItems.push(_loc5_);
            }
            this.commonItems.push(_loc4_);
         }
         else if(this.isItemAt_ItemWidnow(param2) && this.isItemAt_CharWindow(param3))
         {
            _loc4_ = this.getItemBySlot(param2,param1);
            _loc4_.position = param3;
            this.addedStats.append(_loc4_ as CocoEquip);
            this.commonItems.splice(this.commonItems.indexOf(_loc4_),1);
            _loc5_ = this.getItemBySlot(param3,param1);
            if(_loc5_)
            {
               this.addedStats.remove(_loc5_ as CocoEquip);
               _loc5_.position = param2;
               this.equippedItems.splice(this.equippedItems.indexOf(_loc5_),1);
               this.commonItems.push(_loc5_);
            }
            this.equippedItems.push(_loc4_);
         }
         else if(this.isItemAt_ItemWidnow(param2) && this.isItemAt_KunChongPanel(param3))
         {
            _loc4_ = this.getItemBySlot(param2,param1);
            _loc4_.position = param3;
            this.addedStats.append(_loc4_ as CocoEquip);
            this.commonItems.splice(this.commonItems.indexOf(_loc4_),1);
            _loc5_ = this.getItemBySlot(param3,param1);
            if(_loc5_)
            {
               this.addedStats.remove(_loc5_ as CocoEquip);
               _loc5_.position = param2;
               this.kunChongItems.splice(this.kunChongItems.indexOf(_loc5_),1);
               this.commonItems.push(_loc5_);
            }
            this.kunChongItems.push(_loc4_);
         }
         else if(this.isItemAt_KunChongPanel(param2) && this.isItemAt_ItemWidnow(param3))
         {
            _loc4_ = this.getItemBySlot(param2,param1);
            _loc4_.position = param3;
            this.kunChongItems.splice(this.kunChongItems.indexOf(_loc4_),1);
            this.addedStats.remove(_loc4_ as CocoEquip);
            _loc5_ = this.getItemBySlot(param3,param1);
            if(_loc5_)
            {
               this.addedStats.append(_loc5_ as CocoEquip);
               _loc5_.position = param2;
               this.commonItems.splice(this.commonItems.indexOf(_loc5_),1);
               this.kunChongItems.push(_loc5_);
            }
            this.commonItems.push(_loc4_);
         }
      }
      
      public function getDataForMiniMapWindow() : Object
      {
         var _loc1_:Object = {};
         var _loc2_:int = this.stats.mapId;
         var _loc3_:Object = ImgUtil.getImg("Map",_loc2_);
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc3_,["miniMap"]);
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc3_,["miniMap","canvas","value"]);
         var _loc6_:ByteArrayImage = new ByteArrayImage();
         _loc6_.data = _loc5_;
         _loc1_.zone = StringTool.getMapString(_loc2_);
         _loc1_.name = StringTool.getMapString(_loc2_);
         _loc1_.image = _loc6_;
         _loc1_.width = _loc4_.width / 16;
         _loc1_.height = _loc4_.height / 16;
         return _loc1_;
      }
      
      public function getBagEmptyPositionById(param1:int, param2:int = 1) : int
      {
         var _loc4_:ItemList = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc3_:int = ItemType.getTypeFromId(param1);
         _loc4_ = this.commonItems;
         _loc5_ = this.commonSlots;
         if(ItemType.isItemAZhuangBei(param1))
         {
            return this.getBagCommonEmptyPosition(_loc4_,_loc5_);
         }
         _loc6_ = this.getBagPileEmptyPosition(_loc4_,param1,param2);
         if(_loc6_ == -1)
         {
            return this.getBagCommonEmptyPosition(_loc4_,_loc5_);
         }
         return _loc6_;
      }
      
      public function canInviteTroop() : Boolean
      {
         if(this.nowInCopy)
         {
            return false;
         }
         if(!this.isInTroop(this.stats.id))
         {
            return true;
         }
         if(this.stats.id == this.partyStatus.leaderId && this.partyStatus.partyCharacters.length < 6)
         {
            return true;
         }
         return false;
      }
      
      public function get cocoNutsBind() : Number
      {
         return this._dataProtector.readNumber(1);
      }
      
      public function get playerId() : int
      {
         return this.stats.id;
      }
      
      public function __onLoadItemObj(param1:DatManagerEvent) : void
      {
         if(param1.datType != "Item")
         {
            return;
         }
         if(SkillDataTool.getSkillReqLevel(Job0.AddAttack) != -1)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.__onLoadItemObj);
            API.ui.setSkillData(this.getDataForSkill());
         }
      }
      
      public function getTotalSkillLevel() : int
      {
         var _loc2_:SkillInfo = null;
         var _loc1_:int = 0;
         for each(_loc2_ in this.skillInfoList)
         {
            _loc1_ += _loc2_.skillLevel;
         }
         return _loc1_;
      }
      
      public function applaySkillCooltime() : void
      {
         var _loc1_:SkillInfo = null;
         for each(_loc1_ in this.skillInfoList)
         {
            if(!SkillHandler.getInstance().isCooling(_loc1_.id) && _loc1_.id != Job0.dantian7)
            {
               SkillHandler.getInstance().setSkillPublicCooltime(_loc1_.id,SKILL_PUBLIC_CD);
            }
            if((_loc1_.id == Job0.flashJump || _loc1_.id == Job0.flashMove) && SkillHandler.getInstance().getSkillCooltime(_loc1_.id) < SKILL_PUBLIC_CD)
            {
               SkillHandler.getInstance().setSkillPublicCooltime(_loc1_.id,SKILL_PUBLIC_CD);
            }
         }
      }
      
      public function getItemBySlot(param1:int, param2:int) : IItem
      {
         param2 = this.getItemType(param1);
         switch(param2)
         {
            case ItemType.EQUIPPED:
               return this.getItemBySlotFromList(this.equippedItems,param1);
            case ItemType.ShenQi:
               return this.getItemBySlotFromList(this.shenQiItems,param1);
            case ItemType.HunJie:
               return this.getItemBySlotFromList(this.hunjieItems,param1);
            case ItemType.KunChong:
               return this.getItemBySlotFromList(this.kunChongItems,param1);
            case ItemType.LIngQi:
               return this.getItemBySlotFromList(this.lingQiItems,param1);
            case ItemType.RenJu:
               return this.getItemBySlotFromList(this.renJuItems,param1);
            default:
               return this.getItemBySlotFromList(this.commonItems,param1);
         }
      }
      
      public function isDataForSkillReady() : Boolean
      {
         if(SkillDataTool.getSkillReqLevel(Job0.AddAttack) == -1)
         {
            return false;
         }
         return true;
      }
      
      private function getEmptySlotsInList(param1:ItemList, param2:int) : Array
      {
         var _loc3_:IItem = null;
         var _loc4_:Array = [];
         var _loc5_:int = 1;
         while(_loc5_ <= param2)
         {
            _loc3_ = this.getItemBySlotFromList(param1,_loc5_);
            if(!_loc3_)
            {
               _loc4_.push(_loc5_);
            }
            _loc5_++;
         }
         return _loc4_;
      }
      
      public function getSkillInfo(param1:int) : SkillInfo
      {
         var _loc3_:SkillInfo = null;
         var _loc4_:int = 0;
         var _loc2_:Array = this.skillInfoList;
         if(_loc2_)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc2_.length)
            {
               _loc3_ = _loc2_[_loc4_];
               if(_loc3_.id == param1)
               {
                  return _loc3_;
               }
               _loc4_++;
            }
         }
         _loc3_ = new SkillInfo();
         _loc3_.id = param1;
         return _loc3_;
      }
      
      public function updateByCharWarpInfo(param1:CharacterWarpInfo) : void
      {
         this.stats = param1.stats;
         this.buddyCapacity = param1.buddyCapacity;
         this.name = param1.name;
         this.cocoNuts = param1.cocoNuts;
         this.bandMoney = param1.cash_bind;
         this.commonSlots = param1.commonSlots;
         this.shenQiItems = param1.shenqiItems;
         this.hunjieItems = param1.ringItems;
         this.lingQiItems = param1.lingQiItems;
         this.renJuItems = param1.renJuItems;
         this.addedStats.setData(this.equippedItems);
         this.skillInfoList = param1.skillInfoList;
         this.skillCooldownInfoList = param1.skillCooldownInfoList;
         this.initSkillCDInfo();
         this.startedQuestList = param1.startedQuestList;
         this.completedQuestList = param1.completedQuestList;
         this.storageSlots = param1.storageSlotLimit;
      }
      
      public function isBagExistItem(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc3_:ItemList = null;
         var _loc4_:int = 0;
         var _loc5_:IItem = null;
         _loc3_ = this.commonItems;
         _loc4_ = this.commonSlots;
         for each(_loc5_ in _loc3_)
         {
            if(_loc5_.itemId == param1)
            {
               _loc2_ += _loc5_.quantity;
            }
         }
         return _loc2_;
      }
      
      public function getDartId() : int
      {
         if(this.getItemById(2000014))
         {
            return 2000014;
         }
         return 0;
      }
      
      public function updateOtherPlayerStats(param1:int, param2:CocoStatItemList) : void
      {
         var _loc3_:CocoStatItem = null;
         var _loc4_:Character = null;
         var _loc5_:EffectInfo = null;
         for each(_loc3_ in param2)
         {
            switch(_loc3_.type)
            {
               case CocoStatType.CRIME:
                  _loc4_ = CharacterHandler.getInstance().getCharacter(param1);
                  if(Boolean(_loc4_) && Boolean(_loc4_.charinfo))
                  {
                     _loc4_.charinfo.crime = _loc3_.value;
                     PVPHandler.getInstance().setCharNameByCrime(param1,_loc3_.value,false);
                  }
                  break;
               case CocoStatType.LEVEL:
                  _loc4_ = CharacterHandler.getInstance().getCharacter(param1);
                  if(Boolean(_loc4_) && Boolean(_loc4_.charinfo))
                  {
                     _loc4_.charinfo.level = _loc3_.value;
                     _loc5_ = new EffectInfo("Effect_levelUp",_loc4_.x,_loc4_.y,null,null,false);
                     _loc5_.target = _loc4_;
                     API.world.effectHandler.add(new Effect(_loc5_));
                  }
            }
         }
      }
      
      public function removeStorageItme(param1:int) : void
      {
         var _loc2_:int = int(this.storageItemArray.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.storageItemArray[_loc3_].position == param1)
            {
               this.storageItemArray.splice(_loc3_,1);
               return;
            }
            _loc3_++;
         }
      }
      
      public function applyPassiveSkill(param1:SkillInfo, param2:CharacterAttribute = null) : Boolean
      {
         var _loc3_:Boolean = false;
         var _loc4_:CharacterAttribute = param2 ? param2 : this.addedPassiveStats;
         var _loc5_:Object = SkillDataTool.getSkillAttr(param1.id);
         if(_loc5_)
         {
            _loc3_ = true;
            switch(_loc5_["type"])
            {
               case "atk":
                  _loc4_.ATK = param1.skillLevel * _loc5_["value"];
                  break;
               case "bsk":
                  _loc4_.BSK = param1.skillLevel * _loc5_["value"];
                  break;
               case "avd":
                  _loc4_.AVD = param1.skillLevel * _loc5_["value"];
                  break;
               case "def":
                  _loc4_.DEF = param1.skillLevel * _loc5_["value"];
            }
         }
         return _loc3_;
      }
   }
}

