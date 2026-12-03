package com.mxw.net.client.handlers.channel
{
   import com.mxw.common.API;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.CharLookUpdateInfo;
   import com.mxw.data.CharSearchData;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.CharacterWarpInfo;
   import com.mxw.data.CocoStatItemList;
   import com.mxw.data.CoupleAttackInfo;
   import com.mxw.data.DamagePlayerInfo;
   import com.mxw.data.GainInfo;
   import com.mxw.data.Int32List;
   import com.mxw.data.Int8List;
   import com.mxw.data.ItemGainInfo;
   import com.mxw.data.MobDamageMobInfo;
   import com.mxw.data.MobSkillInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.MonsterSpawnInfo;
   import com.mxw.data.MoveMonsterInfo;
   import com.mxw.data.MoveMonsterResponse;
   import com.mxw.data.MovePlayerInfo;
   import com.mxw.data.NoteInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.PlayerMonsterSpawnInfo;
   import com.mxw.data.SpawnPlayerInfo;
   import com.mxw.data.TakeDamageInfo;
   import com.mxw.data.TakePetDamageInfo;
   import com.mxw.data.TakePlayerDamageInfo;
   import com.mxw.data.TargetInfo;
   import com.mxw.data.WarpToMapInfo;
   import com.mxw.data.boss.BossEnvInfo;
   import com.mxw.data.buff.BuffStatsInfo;
   import com.mxw.data.buff.CocoBuffStatList;
   import com.mxw.data.clock.ClockInfo;
   import com.mxw.data.enums.QuestStatus;
   import com.mxw.data.flower.FlowerCharInfo;
   import com.mxw.data.foreigneffect.ForeignEffectInfo;
   import com.mxw.data.huodongpanel.HuoDongPanelItemInfo;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoItem;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.ItemDropInfo;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.item.ItemSortInfo;
   import com.mxw.data.item.RemoveItemInfo;
   import com.mxw.data.item.ShowItemGainInChatInfo;
   import com.mxw.data.keymap.CocoKeyBinding;
   import com.mxw.data.keymap.CocoKeyChangeList;
   import com.mxw.data.movement.MovementList;
   import com.mxw.data.npc.NPCSpawnInfo;
   import com.mxw.data.npc.PlayerNPCSpawnInfo;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.data.quest.QuestData;
   import com.mxw.data.skill.MistSpawnInfo;
   import com.mxw.data.skill.SkillEffectInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.data.skill.SkillJingJie;
   import com.mxw.data.summon.MoveSummonInfo;
   import com.mxw.data.summon.RemoveSpecialMapobjectInfo;
   import com.mxw.data.summon.SpawnSpecialMapobjectInfo;
   import com.mxw.data.summon.SummonAttackInfo;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.data.wang.WangInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.enums.StatusInfoType;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.net.utils.ObjectUtil;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.char.ChangeNameWindow;
   import com.mxw.uifl.controls.worldBoss.WorldBossWindow;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class AllInOneProcessor extends AbstractProcessor
   {
      
      private static const TOWER_MAP_ID:int = 400000900;
      
      private var logger_:ILogger = Log.getLogger("AllInOneProcessor");
      
      public function AllInOneProcessor()
      {
         super();
      }
      
      public function requestChangeName(param1:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeUTF(param1);
         sendPacket(2330,_loc3_);
      }
      
      public function requestHistoryNames() : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(10);
         sendPacket(2330,_loc3_);
      }
      
      public function requestOtherHistoryNamesByName(charName:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(12);
         _loc3_.writeUTF(charName);
         sendPacket(2330,_loc3_);
      }
      
      public function requestMovePlayer(param1:int, param2:MovementList) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         param2.encode(_loc3_);
         sendPacket(SendOpCodes.MOVE_PLAYER,_loc3_);
      }
      
      protected function handleChangeNameResult(param1:ByteArray) : void
      {
         var errorCode:int = int(param1.readUnsignedByte());
         var message:String = param1.readUTF();
         var historyNames:Array = [];
         var j:int = 0;
         if(errorCode == 0)
         {
            API.dataCenter.name = message;
            API.ui.setCharacterData(API.dataCenter.getDataForCharacterInfoWindow());
            API.ui.addNotice("改名成功！请重新登陆！");
            PopUpMananger.removeWindow(ChangeNameWindow.getInstance());
         }
         else if(errorCode == 10)
         {
            var histCount:int = param1.readShort();
            j = 0;
            while(j < histCount)
            {
               historyNames.push(param1.readUTF());
               j++;
            }
            ChangeNameWindow.getInstance().setHistoryNames(historyNames);
         }
         else if(errorCode == 12)
         {
            var otherCount2:int = param1.readShort();
            var otherHistory2:Array = [];
            j = 0;
            while(j < otherCount2)
            {
               otherHistory2.push(param1.readUTF());
               j++;
            }
            var changeNameWin2:ChangeNameWindow = ChangeNameWindow.getInstance();
            changeNameWin2.setHistoryNames(otherHistory2);
            changeNameWin2.setOtherPlayerMode(message);
            PopUpMananger.centerWindow(changeNameWin2,true);
         }
      }
      
      public function requestCanJuanHeCheng(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(0);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CAN_JUAN_ACTION,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.NEWS,this.handleNewsPacket),new RegisterInfo(ReceiveOpCodes.EFFECT_SWITCH,this.handleEffectSwitchPacket),new RegisterInfo(ReceiveOpCodes.WARP_TO_MAP,this.handleWarpToMapPacket),new RegisterInfo(ReceiveOpCodes.WARP_CHAR_INFO,this.handleWarpCharInfoPacket),new RegisterInfo(ReceiveOpCodes.BAG_INFO,this.handleBagInfoPacket),new RegisterInfo(ReceiveOpCodes.EQUIPED_INFO,this.handleEquipedInfoPacket),new RegisterInfo(ReceiveOpCodes.EQUIPED_KUNCHONG,this.handleEquipedKunChongPacket),new RegisterInfo(ReceiveOpCodes.SKILL_MACRO,this.handleSkillMacroPacket),new RegisterInfo(ReceiveOpCodes.SHOW_NOTES,this.handleShowNotesPacket),new RegisterInfo(ReceiveOpCodes.ALLIANCE_OPERATION,this.handleAllianceOperationPacket),new RegisterInfo(ReceiveOpCodes.KEYMAP,this.handleKeyMapPacket),new RegisterInfo(ReceiveOpCodes.SHOW_STATUS_INFO,this.handleShowStatusInfoPacket),new RegisterInfo(ReceiveOpCodes.SPAWN_MONSTER,this.handleSpawnMonsterPacket),new RegisterInfo(ReceiveOpCodes
         .SPAWN_MONSTER_CONTROL,this.handleSpawnMonsterControlPacket),new RegisterInfo(ReceiveOpCodes.MOVE_PLAYER,this.handleMovePlayerPacket),new RegisterInfo(ReceiveOpCodes.MOB_ATTACK,this.handleMobRealAttackPacket),new RegisterInfo(ReceiveOpCodes.MOB_DAMAGE_MOB,this.handleMobDamageMob),new RegisterInfo(ReceiveOpCodes.CLOSE_RANGE_ATTACK,this.handleCloseRangeAttackPacket),new RegisterInfo(ReceiveOpCodes.RANGED_ATTACK,this.handleRangedAttackPacket),new RegisterInfo(ReceiveOpCodes.MAGIC_ATTACK,this.handleMagicAttackPacket),new RegisterInfo(ReceiveOpCodes.SHOW_MONSTER_HP,this.handleShowMonsterHpPacket),new RegisterInfo(ReceiveOpCodes.UPDATE_STATS,this.handleUpdateStatsPacket),new RegisterInfo(ReceiveOpCodes.UPDATE_FOREIGN_STATS,this.handleUpdateForeignStatsPacket),new RegisterInfo(ReceiveOpCodes.KILL_MONSTER,this.handleKillMonsterPacket),new RegisterInfo(ReceiveOpCodes.MOVE_MONSTER_RESPONSE,this.handleMoveMonsterResponsePacket),new RegisterInfo(ReceiveOpCodes.PLAYER_HINT,this.handlePlayerHintPacket)
         ,new RegisterInfo(ReceiveOpCodes.CHANGE_CHANNEL,this.handleChangeChannelPacket),new RegisterInfo(ReceiveOpCodes.CHANGE_CHANNEL_TO_PLAYER,this.handleChangeChannelToPlayerPacket),new RegisterInfo(ReceiveOpCodes.CHANGE_CHANNEL_TO_MAP,this.handleChangeChannelToMapPacket),new RegisterInfo(ReceiveOpCodes.SPAWN_PLAYER,this.handleSpawnPlayerPacket),new RegisterInfo(ReceiveOpCodes.REMOVE_PLAYER_FROM_MAP,this.handleRemovePlayerFromMapPacket),new RegisterInfo(ReceiveOpCodes.MOVE_MONSTER,this.handleMoveMonsterPacket),new RegisterInfo(ReceiveOpCodes.COOLDOWN,this.handleSkillCooldownPacket),new RegisterInfo(ReceiveOpCodes.ITEM_COOLDOWN,this.handleItemCooldownPacket),new RegisterInfo(ReceiveOpCodes.DROP_ITEM_FROM_MAPOBJECT,this.handleDropItemFromMapObjectPacket),new RegisterInfo(ReceiveOpCodes.REMOVE_ITEM_FROM_MAP,this.handleRemoveItemFromMapPacket),new RegisterInfo(ReceiveOpCodes.DAMAGE_PLAYER,this.handleDamagePlayerPacket),new RegisterInfo(ReceiveOpCodes.FACIAL_EXPRESSION,this.handleFacialExpressionPacket)
         ,new RegisterInfo(ReceiveOpCodes.GIVE_BUFF,this.handleGiveBuffPacket),new RegisterInfo(ReceiveOpCodes.CANCEL_BUFF,this.handleCancelBuffPacket),new RegisterInfo(ReceiveOpCodes.GIVE_FOREIGN_BUFF,this.handleGiveForeignBuffPacket),new RegisterInfo(ReceiveOpCodes.CANCEL_FOREIGN_BUFF,this.handleCancelForeignBuffPacket),new RegisterInfo(ReceiveOpCodes.SHOW_FOREIGN_EFFECT,this.handleShowForeinEffectPacket),new RegisterInfo(ReceiveOpCodes.SHOW_ITEM_GAIN_INCHAT,this.handleShowItemGainInChatPacket),new RegisterInfo(ReceiveOpCodes.APPLY_MONSTER_STATUS,this.handleApplyMonsterStatusPacket),new RegisterInfo(ReceiveOpCodes.CANCEL_MONSTER_STATUS,this.handleCancelMonsterStatusPacket),new RegisterInfo(ReceiveOpCodes.UPDATE_SKILLS,this.handleUpdateSkillsPacket),new RegisterInfo(ReceiveOpCodes.COMBO_EFFECE,this.handleShowComboPacket),new RegisterInfo(ReceiveOpCodes.SUMMON_ATTACK,this.handleSummonAttackPacket),new RegisterInfo(ReceiveOpCodes.SPAWN_NPC,this.handleSpawnNPCPacket),new RegisterInfo(ReceiveOpCodes
         .REMOVE_NPC,this.handleRemoveNpc),new RegisterInfo(ReceiveOpCodes.SPAWN_NPC_REQUEST_CONTROLLER,this.handleSpawnNPCRequestControllerPacket),new RegisterInfo(ReceiveOpCodes.PLAYER_NPC,this.handleSpawnPlayerNPCPacket),new RegisterInfo(ReceiveOpCodes.UPDATE_CHAR_LOOK,this.handleUpdateCharLookPacket),new RegisterInfo(ReceiveOpCodes.SPAWN_MIST,this.handleSpawnMistPacket),new RegisterInfo(ReceiveOpCodes.REMOVE_MIST,this.handleRemoveMistPacket),new RegisterInfo(ReceiveOpCodes.DAMAGE_MONSTER,this.handleDamageMonster),new RegisterInfo(ReceiveOpCodes.CHAR_INFO,this.handleCharInfoPacket),new RegisterInfo(ReceiveOpCodes.FAME_RESPONSE,this.handleFameResponsePacket),new RegisterInfo(ReceiveOpCodes.SPAWN_SPECIAL_MAPOBJECT,this.handleSpawnSpecialMapobject),new RegisterInfo(ReceiveOpCodes.REMOVE_SPECIAL_MAPOBJECT,this.handleRemoveSpecialMapobject),new RegisterInfo(ReceiveOpCodes.MOVE_SUMMON,this.handleMoveSummonPacket),new RegisterInfo(ReceiveOpCodes.SKILL_EFFECT,this.handleSkillEffect),new RegisterInfo(ReceiveOpCodes
         .CANCEL_SKILL_EFFECT,this.handleCancelSkillEffect),new RegisterInfo(ReceiveOpCodes.CLOCK,this.handleClock),new RegisterInfo(ReceiveOpCodes.BOSS_ENV,this.handleBossEnvInfo),new RegisterInfo(ReceiveOpCodes.SHOW_MAGNET,this.handleShowMegnet),new RegisterInfo(ReceiveOpCodes.MULTICHAT,this.handleMultiChatPacket),new RegisterInfo(ReceiveOpCodes.TUTORIAL_DISABLE_UI,this.handleLockUI),new RegisterInfo(ReceiveOpCodes.BACK_CHANNEL,this.handleBackChannelPacket),new RegisterInfo(ReceiveOpCodes.VISITED_MAPS,this.handleVisitedMaps),new RegisterInfo(ReceiveOpCodes.REMOVE_DROP_ITEM_OWNER,this.handleRemoveDropItemOwner),new RegisterInfo(ReceiveOpCodes.PLAYER_DEAD_BOX,this.handlePlayerDeadBox),new RegisterInfo(ReceiveOpCodes.CHAR_SEARCH,this.handleCharSearchResult),new RegisterInfo(ReceiveOpCodes.CHAR_CONFIG,this.handleCharConfig),new RegisterInfo(ReceiveOpCodes.TARGET_INFO,this.handleTargetInfo),new RegisterInfo(ReceiveOpCodes.USER_BALANCE,this.handleUserBalance),new RegisterInfo(ReceiveOpCodes.BIGUAN_INFO
         ,this.handleQueryBiguanResult),new RegisterInfo(ReceiveOpCodes.PERSON_MESSAGE,this.handlePersonMessage),new RegisterInfo(ReceiveOpCodes.PET_ATTACK,this.handlePetAttackPacket),new RegisterInfo(ReceiveOpCodes.COUPLE_ATTACK,this.handleCoupleAttackPacket),new RegisterInfo(ReceiveOpCodes.PLAYER_ATTACK,this.handlePlayerAttackInfo),new RegisterInfo(ReceiveOpCodes.PLAYER_DAMAGE_PLAYER,this.handlePlayerDamageByPlayer),new RegisterInfo(ReceiveOpCodes.PET_DAMAGE_PLAYER,this.handlePlayerDamageByPet),new RegisterInfo(ReceiveOpCodes.PLAYER_HP,this.handlePlayerHpInfo),new RegisterInfo(ReceiveOpCodes.UPDATE_INVENTORY,this.handleUpdateInvetory),new RegisterInfo(ReceiveOpCodes.SHOW_NPC_PANEL,this.handleShowNpcTriggerPanel),new RegisterInfo(ReceiveOpCodes.PET_INFO,this.handleForeignPetInfo),new RegisterInfo(ReceiveOpCodes.UPDATE_CHAR_SKILL_LEVEL,this.handleUpdateCharAllSkillLevel),new RegisterInfo(ReceiveOpCodes.PORTAL_PANEL,this.handleShowPortalPanel),new RegisterInfo(ReceiveOpCodes.PORTAL_STAT,this.handleUpdatePortalStat)
         ,new RegisterInfo(ReceiveOpCodes.WANG_LIST,this.handleWangList),new RegisterInfo(ReceiveOpCodes.CAN_JUAN_ACTION,this.handleCanJuan),new RegisterInfo(ReceiveOpCodes.HUO_DONG_PANEL,this.handleHuoDongPanel),new RegisterInfo(ReceiveOpCodes.UPDATE_SERVER_INFO,this.handleUpdateServerInfo),new RegisterInfo(ReceiveOpCodes.EQUIP_PICKUP,this.handleEquipPickup),new RegisterInfo(ReceiveOpCodes.CHANGE_WEATHER,this.handleWeatherChange),new RegisterInfo(ReceiveOpCodes.CHENMI,this.handleFangChenmi),new RegisterInfo(ReceiveOpCodes.PLAYER_PARAMS,this.handlePlayerParams),new RegisterInfo(ReceiveOpCodes.UPDATE_PLAYER_LEVEL,this.handlePlayerUpdateLevel),new RegisterInfo(ReceiveOpCodes.SKILL_CHANGE_TMP,this.handleTmpSkillChange),new RegisterInfo(ReceiveOpCodes.VIP,this.handleVipActions),new RegisterInfo(ReceiveOpCodes.MONSTER_TALK,this.handleMonsterTalk),new RegisterInfo(ReceiveOpCodes.IP_FAVORABLE,this.handleIpFavorable),new RegisterInfo(ReceiveOpCodes.SKILL_BACK,this.handleSkillBack),new RegisterInfo(ReceiveOpCodes
         .COOPERATOR,this.handleCooperator),new RegisterInfo(ReceiveOpCodes.ATTACK_COLOR,this.handleAttackColor),new RegisterInfo(ReceiveOpCodes.MOB_INVINCIBLE,this.handleMobInvincible),new RegisterInfo(ReceiveOpCodes.SPAWN_PORTAL,this.handleSpawnPortal),new RegisterInfo(ReceiveOpCodes.REMOVE_PORTAL,this.handleRemvoePortal),new RegisterInfo(2341,this.handleWorldBoss),new RegisterInfo(ReceiveOpCodes.TOWER_ACTION,this.handleTowerAction),new RegisterInfo(ReceiveOpCodes.BOUNTY_ACTION,this.handleBountyAction),new RegisterInfo(2330,this.handleChangeNameResult)];
      }
      
      public function requestMoveSummon(param1:MoveSummonInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getMoveSummonInfoRequestPacket(param1);
         sendPacket(SendOpCodes.MOVE_SUMMON,_loc2_);
      }
      
      protected function handleMoveMonsterResponsePacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var response:MoveMonsterResponse = new MoveMonsterResponse();
         try
         {
            response.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMoveMonsterResponse(response);
         }
      }
      
      protected function handleWorldBoss(param1:ByteArray) : void
      {
         var action:int = 0;
         var data:Object = null;
         var bytes:ByteArray = param1;
         WorldBossWindow.DEBUG_HANDLER_MARK = "ENTER";
         try
         {
            action = int(bytes.readUnsignedByte());
            data = DataUtil.readBufferAsObject(bytes);
            WorldBossWindow.DEBUG_HANDLER_MARK = "ACTION_" + action;
         }
         catch(e:Error)
         {
            WorldBossWindow.DEBUG_HANDLER_MARK = "ERROR";
            reportDecodingError(e);
            return;
         }
         if(channelListener && action == 0)
         {
            channelListener.onWorldBossPanel(data);
         }
      }
      
      protected function handleTowerAction(param1:ByteArray) : void
      {
         var action:int = 0;
         var data:Object = null;
         var level:int = 0;
         var bestMs:int = 0;
         var prepareSec:int = 0;
         var elapsedMs:int = 0;
         var canContinue:Boolean = false;
         var nextLevel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = int(bytes.readUnsignedByte());
            if(action == 0)
            {
               data = this.decodeTowerPanel(bytes);
            }
            else if(action == 1)
            {
               level = bytes.readInt();
               bestMs = bytes.readInt();
               if(bytes.bytesAvailable >= 4)
               {
                  prepareSec = bytes.readInt();
               }
            }
            else if(action == 2)
            {
               level = bytes.readInt();
               elapsedMs = bytes.readInt();
               bestMs = bytes.readInt();
               canContinue = bytes.readUnsignedByte() != 0;
               nextLevel = bytes.readInt();
            }
            else if(action == 4)
            {
               data = this.decodeTowerRecords(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(!channelListener)
         {
            return;
         }
         if(action == 0 && data)
         {
            channelListener.onTowerPanel(data);
         }
         else if(action == 1)
         {
            channelListener.onTowerChallengeStart(level,bestMs,prepareSec);
         }
         else if(action == 2)
         {
            channelListener.onTowerClearResult(level,elapsedMs,bestMs,canContinue,nextLevel);
         }
         else if(action == 3)
         {
            channelListener.onTowerHideHud();
         }
         else if(action == 4 && data)
         {
            channelListener.onTowerRecords(data);
         }
      }
      
      private function decodeTowerRecords(param1:ByteArray) : Object
      {
         var result:Object = {};
         var count:int = 0;
         var records:Array = null;
         var i:int = 0;
         var rec:Object = null;
         count = param1.readInt();
         records = [];
         i = 0;
         while(i < count)
         {
            rec = {};
            rec.level = param1.readInt();
            rec.bestMs = param1.readInt();
            rec.name = this.readPacketUTF(param1);
            records.push(rec);
            i++;
         }
         result.mine = records;
         result.records = records;
         count = param1.readInt();
         records = [];
         i = 0;
         while(i < count)
         {
            rec = {};
            rec.level = param1.readInt();
            rec.bestMs = param1.readInt();
            rec.name = this.readPacketUTF(param1);
            rec.holderName = this.readPacketUTF(param1);
            records.push(rec);
            i++;
         }
         result.global = records;
         return result;
      }
      
      private function decodeTowerPanel(param1:ByteArray) : Object
      {
         var result:Object = {};
         var level:Object = null;
         var monsterCount:int = 0;
         var monsters:Array = null;
         var rewardItemCount:int = 0;
         var rewardItems:Array = null;
         var rankCount:int = 0;
         var rankings:Array = null;
         var i:int = 0;
         var j:int = 0;
         var monster:Object = null;
         var item:Object = null;
         var rank:Object = null;
         var lookCount:int = 0;
         var looks:Array = null;
         result.progressMaxLevel = param1.readInt();
         result.challengeLevel = param1.readInt();
         result.maxLevel = param1.readInt();
         result.nextResetUnix = param1.readDouble();
         result.myRank = param1.readInt();
         result.allCompleted = param1.readUnsignedByte() == 1;
         result.prevLevelBestMs = param1.readInt();
         result.seasonOpen = param1.readUnsignedByte() == 1;
         result.remainingAttempts = param1.readInt();
         result.maxAttempts = param1.readInt();
         result.purchasedAttemptsToday = param1.readInt();
         result.vipPurchaseLimit = param1.readInt();
         result.purchaseCost = param1.readInt();
         result.seasonRange = this.readPacketUTF(param1);
         level = {};
         level.level = param1.readInt();
         level.name = this.readPacketUTF(param1);
         level.description = this.readPacketUTF(param1);
         param1.readInt();
         level.mapId = TOWER_MAP_ID;
         level.mapName = this.readPacketUTF(param1);
         level.bossId = param1.readInt();
         monsterCount = param1.readInt();
         monsters = [];
         i = 0;
         while(i < monsterCount)
         {
            monster = {};
            monster.mobId = param1.readInt();
            monster.name = this.readPacketUTF(param1);
            monster.count = param1.readInt();
            monster.isBoss = param1.readUnsignedByte() == 1;
            monsters.push(monster);
            i++;
         }
         level.monsters = monsters;
         level.reward = {};
         level.reward.gold = param1.readDouble();
         level.reward.zq = param1.readInt();
         level.reward.exp = param1.readDouble();
         rewardItemCount = param1.readInt();
         rewardItems = [];
         i = 0;
         while(i < rewardItemCount)
         {
            item = {};
            item.itemId = param1.readInt();
            item.count = param1.readInt();
            item.bind = param1.readInt();
            item.aptitude = param1.readInt();
            item.star = param1.readInt();
            rewardItems.push(item);
            i++;
         }
         level.reward.items = rewardItems;
         result.level = level;
         var milestoneCount:int = param1.readInt();
         var milestones:Array = [];
         var milestone:Object = null;
         var mItemCount:int = 0;
         var mItems:Array = null;
         i = 0;
         while(i < milestoneCount)
         {
            milestone = {};
            milestone.requiredLevel = param1.readInt();
            milestone.name = this.readPacketUTF(param1);
            milestone.canClaim = param1.readUnsignedByte() == 1;
            milestone.claimed = param1.readUnsignedByte() == 1;
            milestone.gold = param1.readDouble();
            milestone.zq = param1.readInt();
            milestone.exp = param1.readDouble();
            mItemCount = param1.readInt();
            mItems = [];
            j = 0;
            while(j < mItemCount)
            {
               mItems.push({
                  "itemId":param1.readInt(),
                  "count":param1.readInt(),
                  "bind":param1.readInt(),
                  "aptitude":param1.readInt(),
                  "star":param1.readInt()
               });
               j++;
            }
            milestone.items = mItems;
            milestones.push(milestone);
            i++;
         }
         result.milestones = milestones;
         rankCount = param1.readInt();
         rankings = [];
         i = 0;
         while(i < rankCount)
         {
            rank = {};
            rank.rank = param1.readInt();
            rank.charId = param1.readInt();
            rank.name = this.readPacketUTF(param1);
            rank.level = param1.readInt();
            rank.towerLevel = param1.readInt();
            rank.face = param1.readInt();
            rank.skinColor = param1.readInt();
            rank.lingFace = param1.readInt();
            rank.lingQiColor = param1.readInt();
            lookCount = int(param1.readUnsignedShort());
            looks = [];
            j = 0;
            while(j < lookCount)
            {
               looks.push({
                  "position":param1.readInt(),
                  "itemId":param1.readInt()
               });
               j++;
            }
            rank.looks = looks;
            rankings.push(rank);
            i++;
         }
         result.rankings = rankings;
         return result;
      }
      
      private function readPacketUTF(param1:ByteArray) : String
      {
         var len:int = int(param1.readUnsignedShort());
         if(len <= 0)
         {
            return "";
         }
         return param1.readUTFBytes(len);
      }
      
      private function writePacketUTF(param1:ByteArray, param2:String) : void
      {
         var text:String = param2 ? param2 : "";
         var tmp:ByteArray = new ByteArray();
         tmp.writeUTFBytes(text);
         param1.writeShort(tmp.length);
         if(tmp.length > 0)
         {
            param1.writeBytes(tmp,0,tmp.length);
         }
      }
      
      protected function handleCancelForeignBuffPacket(param1:ByteArray) : void
      {
         var charId:int = 0;
         var buffs:Int8List = null;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            buffs = new Int8List();
            buffs.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCancelForeignBuff(charId,buffs);
         }
      }
      
      protected function handleItemCooldownPacket(param1:ByteArray) : void
      {
         var itemId:int = 0;
         var coolType:int = 0;
         var coolTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemId = bytes.readInt();
            coolType = bytes.readInt();
            coolTime = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(coolTime <= 0)
            {
               channelListener.onItemCooldownCancel(itemId,coolType);
            }
            else
            {
               channelListener.onItemCooldown(itemId,coolType,coolTime);
            }
         }
      }
      
      public function requestReduceFame(param1:int) : void
      {
         this.requestGiveFame(param1,0);
      }
      
      public function requestHealOverTime(param1:int, param2:int) : void
      {
      }
      
      protected function handleTmpSkillChange(param1:ByteArray) : void
      {
         var skillChangeList:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var skillInfo:SkillInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            skillChangeList = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               skillInfo = new SkillInfo();
               skillInfo.id = bytes.readInt();
               skillInfo.skillLevel = bytes.readInt();
               skillInfo.masterLevel = 0;
               skillChangeList.push(skillInfo);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTmpSkillChange(skillChangeList);
         }
      }
      
      protected function handleApplyMonsterStatusPacket(param1:ByteArray) : void
      {
         var stats:BuffStatsInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleApplyMonsterStatusPacket");
         stats = new BuffStatsInfo();
         try
         {
            stats.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onApplyMonsterStatus(stats.objectId,stats.buffStatList,stats.delay);
         }
      }
      
      protected function handlePlayerParams(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 1:
               this.actionChargeUrlParams(bytes);
         }
      }
      
      public function requestItemSplit(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.ITEM_SPLIT,_loc3_);
      }
      
      public function requestSpecialMove(param1:SkillInfo, param2:Point = null, param3:Array = null, param4:int = 0) : void
      {
         var _loc5_:ByteArray = PacketCreator.getSpecialMoveRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.SPECIAL_MOVE,_loc5_);
      }
      
      public function requestRangedAttack(param1:AttackInfo, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getAttackInfoRequestPacket(param1);
         _loc4_.writeShort(param2);
         _loc4_.writeShort(param3);
         sendPacket(SendOpCodes.RANGED_ATTACK,_loc4_);
      }
      
      public function requestDistributeAp(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getDistributeApRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.DISTRIBUTE_AP,_loc5_);
      }
      
      public function requestMobDamageMob(param1:MobDamageMobInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.MOB_DAMAGE_MOB,_loc2_);
      }
      
      protected function handleDamageMonster(param1:ByteArray) : void
      {
         var oid:int = 0;
         var damage:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            oid = bytes.readInt();
            bytes.readByte();
            damage = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDamageMonster(oid,damage);
         }
      }
      
      protected function handleShowNotesPacket(param1:ByteArray) : void
      {
         var noteList:Array = null;
         var arrayCodec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            arrayCodec = new ArrayCodec(NoteInfo);
            arrayCodec.decode(bytes);
            noteList = arrayCodec.value;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowNotes(noteList);
         }
      }
      
      public function requestMultiChatForParty(param1:Int32List, param2:String, param3:*) : void
      {
         this.requestMultiChat(1,param1,param2,param3);
      }
      
      public function requestCategoryExtend() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.CS_REQ_CATEGORY_EXTEND,_loc1_);
      }
      
      public function requestShowCategoryGoods(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeInt(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.CS_REQ_CATEGORY,_loc5_);
      }
      
      protected function handleTargetInfo(param1:ByteArray) : void
      {
         var target:TargetInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            target = new TargetInfo();
            target.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTargetInfo(target);
         }
      }
      
      protected function handleDamagePlayerPacket(param1:ByteArray) : void
      {
         var damagePlayerInfo:DamagePlayerInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleDamagePlayerPacket");
         damagePlayerInfo = new DamagePlayerInfo();
         try
         {
            damagePlayerInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDamagePlayer(damagePlayerInfo);
         }
      }
      
      protected function handlePlayerDamageByPlayer(param1:ByteArray) : void
      {
         var playerid:int = 0;
         var bytes:ByteArray = param1;
         var damage:TakePlayerDamageInfo = new TakePlayerDamageInfo();
         try
         {
            playerid = bytes.readInt();
            damage.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerDamageByPlayer(playerid,damage);
         }
      }
      
      protected function handleSpawnPlayerNPCPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var playerNPC:PlayerNPCSpawnInfo = new PlayerNPCSpawnInfo();
         try
         {
            playerNPC.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpawnPlayerNPC(playerNPC);
         }
      }
      
      public function requestMoveToNpcMap(param1:int, param2:int, param3:Boolean = true) : void
      {
         this.requestMoveToNpcMapPortal(param1,param2,0,false,param3);
      }
      
      protected function handlePlayerDamageByPet(param1:ByteArray) : void
      {
         var playerid:int = 0;
         var bytes:ByteArray = param1;
         var damage:TakePetDamageInfo = new TakePetDamageInfo();
         try
         {
            playerid = bytes.readInt();
            damage.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerDamageByPet(playerid,damage);
         }
      }
      
      protected function handleMobDamageMob(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var damage:MobDamageMobInfo = new MobDamageMobInfo();
         try
         {
            damage.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMobDamageMob(damage);
         }
      }
      
      public function requestWisperToAllFriends(param1:String) : void
      {
         this.logger_.debug("requestWisperToAllFriends");
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.COOPERATOR,_loc2_);
      }
      
      protected function handleShowItemGainInChatPacket(param1:ByteArray) : void
      {
         var info:ShowItemGainInChatInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleShowItemGainInChatPacket");
         info = new ShowItemGainInChatInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowItemGainInChat(info);
         }
      }
      
      protected function handleUpdateStatsPacket(param1:ByteArray) : void
      {
         var statupdate:CocoStatItemList = null;
         var bytes:ByteArray = param1;
         try
         {
            statupdate = new CocoStatItemList();
            statupdate.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            this.logger_.debug("handleUpdateStatsPacket");
            channelListener.onUpdateStats(statupdate);
         }
      }
      
      public function requestMoveToNpcMapPortal(param1:int, param2:int, param3:int, param4:Boolean, param5:Boolean) : void
      {
         var _loc6_:ByteArray = PacketCreator.getMoveToNpcMapPacket(param1,param2,param3,param4,param5);
         sendPacket(SendOpCodes.MOVETO_NPCMAP,_loc6_);
      }
      
      public function requestVip_openMedicine() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      public function requestAddFame(param1:int) : void
      {
         this.requestGiveFame(param1,1);
      }
      
      public function requestMagicAttack(param1:AttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getAttackInfoRequestPacket(param1);
         sendPacket(SendOpCodes.MAGIC_ATTACK,_loc2_);
      }
      
      public function requestDistributeSp(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getDistributeSpRequestPacket(param1);
         sendPacket(SendOpCodes.DISTRIBUTE_SP,_loc2_);
      }
      
      public function requestVip_openStoreForWaSai() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      protected function handleAllianceOperationPacket(param1:ByteArray) : void
      {
      }
      
      protected function handleChangeChannelPacket(param1:ByteArray) : void
      {
         var buf:ByteArray = null;
         var ip:String = null;
         var port:int = 0;
         var channelId:int = 0;
         var timeStamp:int = 0;
         var channelType:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            buf = new ByteArray();
            bytes.readBytes(buf,0,4);
            ip = (buf[0] & 0xFF) + "." + (buf[1] & 0xFF) + "." + (buf[2] & 0xFF) + "." + (buf[3] & 0xFF);
            port = int(bytes.readUnsignedShort());
            channelId = bytes.readInt();
            timeStamp = bytes.readInt();
            channelType = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChangeChannel(ip,port,channelId,timeStamp,channelType);
         }
      }
      
      protected function handleHuoDongPanel(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var cnt:int = 0;
         var list:Array = null;
         var i:int = 0;
         var item:HuoDongPanelItemInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         try
         {
            switch(cmd)
            {
               case 0:
                  cnt = bytes.readInt();
                  list = new Array();
                  i = 0;
                  while(i < cnt)
                  {
                     item = new HuoDongPanelItemInfo();
                     item.decode(bytes);
                     list.push(item);
                     i++;
                  }
                  if(channelListener)
                  {
                     channelListener.onHuoDongPanelInfoList(list);
                  }
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
      }
      
      protected function handleGiveForeignBuffPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var stats:BuffStatsInfo = new BuffStatsInfo();
         try
         {
            stats.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onGiveForeignBuff(stats.objectId,stats.buffStatList,stats.delay);
         }
      }
      
      public function requestCoupleAttack(param1:CoupleAttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.COUPLE_ATTACK,_loc2_);
      }
      
      public function requestTakePetDamage(param1:TakePetDamageInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.PET_DAMAGE,_loc2_);
      }
      
      public function requestMultiChatForAlliance(param1:Int32List, param2:String, param3:*) : void
      {
         this.requestMultiChat(3,param1,param2,param3);
      }
      
      protected function handlePlayerHpInfo(param1:ByteArray) : void
      {
         var playerid:int = 0;
         var maxhp:int = 0;
         var hp:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerid = bytes.readInt();
            maxhp = bytes.readInt();
            hp = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerHpInfo(playerid,maxhp,hp);
         }
      }
      
      private function requestMultiChat(param1:int, param2:Int32List, param3:String, param4:*) : void
      {
         var _loc5_:ByteArray = PacketCreator.getMultiChatRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.MULTI_CHAT,_loc5_);
      }
      
      protected function handleSpawnNPCRequestControllerPacket(param1:ByteArray) : void
      {
         var npc:NPCSpawnInfo;
         var miniMap:Boolean = false;
         var bytes:ByteArray = param1;
         this.logger_.debug("spawn npc request controller");
         npc = new NPCSpawnInfo();
         try
         {
            npc.decode(bytes);
            miniMap = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpawnNPCRequestController(npc,miniMap);
         }
      }
      
      public function requestTargetCharacterInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc2_);
      }
      
      protected function handlePetAttackPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:PetAttackInfo = new PetAttackInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPetAttack(info);
         }
      }
      
      protected function handleVipActions(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var params:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            cmd = bytes.readInt();
            params = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 1:
               this.onVip_updateStatus(params);
               break;
            case 2:
               this.onVip_levelUpdateStatus(params);
               break;
            case 3:
               this.onVip_sweepResult(params);
               break;
            case 4:
               this.onVip_sweepClaimResult(params);
               break;
            case 5:
               this.onVip_pveSweepResult(params);
         }
      }
      
      public function requestHuoDongPanelList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.HUO_DONG_PANEL,_loc1_);
      }
      
      public function requestReviveToReturnMap() : void
      {
         var _loc1_:ByteArray = PacketCreator.getMakeAliveRequestPacket(0,0);
         sendPacket(SendOpCodes.MAKE_ALIVE,_loc1_);
      }
      
      protected function actionChargeUrlParams(param1:ByteArray) : void
      {
         var params:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            params = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChargeUrlParams(params);
         }
      }
      
      public function requestMonsterAttack(param1:MonsterAttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.MOVE_LIFE,_loc2_);
      }
      
      protected function handleAction_GiveFameResponse(param1:ByteArray) : void
      {
         var charname:String = null;
         var mode:int = 0;
         var newfame:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charname = bytes.readUTF();
            mode = bytes.readByte();
            newfame = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(mode != 0)
            {
               channelListener.onAddFameResponse(charname,newfame);
            }
            else
            {
               channelListener.onReduceFameResponse(charname,newfame);
            }
         }
      }
      
      protected function handleMonsterTalk(param1:ByteArray) : void
      {
         var mobOid:int = 0;
         var talk:String = null;
         var timeSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            mobOid = bytes.readInt();
            talk = bytes.readUTF();
            timeSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMonsterTalk(mobOid,talk,timeSec);
         }
      }
      
      public function requestPetAttack(param1:PetAttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.PET_ATTACK,_loc2_);
      }
      
      protected function handleAction_GiveFameErrorResponseNotThisMonth() : void
      {
         try
         {
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onGiveFameErrorResponseNotThisMonth();
         }
      }
      
      private function handleBackChannelPacket(param1:ByteArray) : void
      {
         var timeStamp:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            timeStamp = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBackChannel(timeStamp);
         }
      }
      
      public function requestSearchGoods(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int) : void
      {
         var _loc7_:ByteArray = PacketCreator.getEmptyPacket();
         _loc7_.writeInt(param1);
         _loc7_.writeUTF(param2);
         _loc7_.writeInt(param3);
         _loc7_.writeInt(param4);
         _loc7_.writeInt(param5);
         _loc7_.writeInt(param6);
         sendPacket(SendOpCodes.CS_SEARCH,_loc7_);
      }
      
      protected function handleCharConfig(param1:ByteArray) : void
      {
         var config:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            config = DataUtil.readBufferAsObject(bytes);
            if(config == null)
            {
               config = {};
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCharConfig(config);
         }
      }
      
      protected function handleShowPortalPanel(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var portalId:int = 0;
         var message:String = null;
         try
         {
            portalId = bytes.readInt();
            message = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowPortalPanel(portalId,message);
         }
      }
      
      protected function handleRemoveNpc(param1:ByteArray) : void
      {
         var npcOid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            npcOid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemoveNpc(npcOid);
         }
      }
      
      public function requestTakePlayerDamage(param1:TakePlayerDamageInfo) : void
      {
         this.logger_.debug("requestTakePlayerDamage, damageInfo = {0}",ObjectUtil.toString(param1));
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.PLAYER_DAMAGE,_loc2_);
      }
      
      protected function handleSpawnMistPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var mistInfo:MistSpawnInfo = new MistSpawnInfo();
         try
         {
            mistInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpawnMist(mistInfo);
         }
      }
      
      public function requestTargetMonsterInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc2_);
      }
      
      protected function handleUpdateServerInfo(param1:ByteArray) : void
      {
         var valid:Boolean = false;
         var channelId:int = 0;
         var load:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            valid = bytes.readBoolean();
            channelId = bytes.readInt();
            load = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateServerInfo(valid,channelId,load);
         }
      }
      
      public function requestVip_openStoreByYuanBao() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(6);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      public function requestCharSearch(param1:int, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getCharSearchRequestPacket(param1,param2);
         sendPacket(SendOpCodes.CHAR_SEARCH,_loc3_);
      }
      
      private function handleSpawnPortal(param1:ByteArray) : void
      {
         var type:int = 0;
         var objId:int = 0;
         var portalId:int = 0;
         var townId:int = 0;
         var targetId:int = 0;
         var pos:Point = null;
         var bytes:ByteArray = param1;
         try
         {
            type = bytes.readInt();
            objId = bytes.readInt();
            portalId = bytes.readInt();
            townId = bytes.readInt();
            targetId = bytes.readInt();
            pos = new Point();
            pos.x = bytes.readShort();
            pos.y = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCreatePortal(type,objId,portalId,townId,targetId,pos);
         }
      }
      
      public function requestUpdateCharConfig(param1:Object) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         DataUtil.writeObjectAsBuffer(_loc2_,param1);
         sendPacket(SendOpCodes.CHAR_CONFIG,_loc2_);
      }
      
      public function requestQueryCharConfig() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.CHAR_CONFIG,_loc1_);
      }
      
      protected function handleSpawnPlayerPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:SpawnPlayerInfo = new SpawnPlayerInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpawnPlayer(info);
         }
      }
      
      protected function handleCharSearchResult(param1:ByteArray) : void
      {
         var searchId:int = 0;
         var codec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            searchId = bytes.readInt();
            codec = new ArrayCodec(CharSearchData);
            codec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCharSearchResult(searchId,codec.value);
         }
      }
      
      protected function handleShowNpcTriggerPanel(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var npcId:int = 0;
         var panelId:int = 0;
         try
         {
            npcId = bytes.readInt();
            panelId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowNpcTriggerPanel(npcId,panelId);
         }
      }
      
      protected function handleSkillMacroPacket(param1:ByteArray) : void
      {
      }
      
      protected function handleRemovePlayerFromMapPacket(param1:ByteArray) : void
      {
         var cid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemovePlayerFromMap(cid);
         }
      }
      
      public function requestMonsterRemove(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.MOVE_LIFE,_loc2_);
      }
      
      private function handleAttackColor(param1:ByteArray) : void
      {
         var charId:int = 0;
         var color:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            color = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateCharAttackColor(charId,color);
         }
      }
      
      protected function handleAction_ReceiveFame(param1:ByteArray) : void
      {
         var charnameFrom:String = null;
         var mode:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charnameFrom = bytes.readUTF();
            mode = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(mode != 0)
            {
               channelListener.onReceiveAddFame(charnameFrom);
            }
            else
            {
               channelListener.onReceiveReduceFame(charnameFrom);
            }
         }
      }
      
      public function requestPlayerLoggedIn(param1:int, param2:int, param3:int, param4:int = -1, param5:int = -1) : void
      {
         var _loc6_:ByteArray = PacketCreator.getPlayerLoggedInRequestPacket(param1,param2,param3,param4,param5);
         sendPacket(SendOpCodes.PLAYER_LOGGEDIN,_loc6_);
      }
      
      public function requestSummonAttack(param1:SummonAttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSummonAttackInfoRequestPacket(param1);
         sendPacket(SendOpCodes.SUMMON_ATTACK,_loc2_);
      }
      
      protected function handleSummonAttackPacket(param1:ByteArray) : void
      {
         var summonAttackInfo:SummonAttackInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("summon attack");
         summonAttackInfo = new SummonAttackInfo();
         try
         {
            summonAttackInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSummonAttack(summonAttackInfo);
         }
      }
      
      public function requestMoveMonster(param1:MoveMonsterInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.MOVE_LIFE,_loc2_);
      }
      
      protected function handleRemoveItemFromMapPacket(param1:ByteArray) : void
      {
         var removeItemInfo:RemoveItemInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleRemoveItemFromMap");
         removeItemInfo = new RemoveItemInfo();
         try
         {
            removeItemInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemoveItemFromMap(removeItemInfo);
         }
      }
      
      public function requestDropCocoNuts(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getDropCocoNutsRequestPacket(param1);
         sendPacket(SendOpCodes.MESO_DROP,_loc2_);
      }
      
      public function requestVip_openMedicineForWaSai() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      public function requestHotGoods(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CS_REQ_HOT,_loc3_);
      }
      
      public function requestConformPortalPanel(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         sendPacket(SendOpCodes.PORTAL_PANEL,_loc3_);
      }
      
      public function requestTakeDamage(param1:TakeDamageInfo) : void
      {
         this.logger_.debug("requestTakeDamage, takeDamageInfo = {0}",ObjectUtil.toString(param1));
         var _loc2_:ByteArray = PacketCreator.getTakeDamageRequestPacket(param1);
         sendPacket(SendOpCodes.TAKE_DAMAGE,_loc2_);
      }
      
      public function requestVip_openStore() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      protected function handleUpdateInvetory(param1:ByteArray) : void
      {
         var type:int = 0;
         var itm:ItemSortInfo = null;
         var bytes:ByteArray = param1;
         var sortItems:Array = new Array();
         try
         {
            while(true)
            {
               type = bytes.readByte();
               if(type == 0)
               {
                  break;
               }
               itm = new ItemSortInfo();
               itm.decode(bytes);
               sortItems.push(itm);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateInventory(sortItems);
         }
      }
      
      public function requestCancelHide() : void
      {
         this.logger_.debug("requestCancelHide");
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.CANCEL_HIDE,_loc1_);
      }
      
      protected function handleClock(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var clockInfo:ClockInfo = new ClockInfo();
         try
         {
            clockInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onClockInfo(clockInfo);
         }
      }
      
      protected function handleEquipedKunChongPacket(param1:ByteArray) : void
      {
         var equipedItems:ItemList = null;
         var bytes:ByteArray = param1;
         try
         {
            equipedItems = new ItemList();
            equipedItems.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEquipedKunChong(equipedItems);
         }
      }
      
      public function requestRewashAp(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeShort(param1);
         _loc5_.writeShort(param2);
         _loc5_.writeShort(param3);
         _loc5_.writeShort(param4);
         sendPacket(SendOpCodes.REWASH_AP,_loc5_);
      }
      
      protected function handleMultiChatPacket(param1:ByteArray) : void
      {
         var type:int = 0;
         var name:String = null;
         var chattext:String = null;
         var tag:* = undefined;
         var bytes:ByteArray = param1;
         try
         {
            type = bytes.readByte();
            name = bytes.readUTF();
            chattext = bytes.readUTF();
            tag = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            switch(type)
            {
               case 0:
                  channelListener.onMultiChatForBuddy(name,chattext,tag);
                  break;
               case 1:
                  channelListener.onMultiChatForParty(name,chattext,tag);
                  break;
               case 2:
                  channelListener.onMultiChatForGuild(name,chattext,tag);
                  break;
               case 3:
                  channelListener.onMultiChatForAlliance(name,chattext,tag);
            }
         }
      }
      
      public function requestVisitedMaps() : void
      {
         var _loc1_:ByteArray = PacketCreator.getVisitedMapsPacket();
         sendPacket(SendOpCodes.VISITED_MAPS,_loc1_);
      }
      
      protected function handleQueryBiguanResult(param1:ByteArray) : void
      {
         var seconds:int = 0;
         var expGain:int = 0;
         var zqGain:int = 0;
         var problem:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            seconds = bytes.readInt();
            expGain = bytes.readInt();
            zqGain = bytes.readInt();
            problem = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onQueryBiguanResult(seconds,expGain,zqGain,problem);
         }
      }
      
      protected function handleUpdatePortalStat(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var mapId:int = 0;
         var portalId:int = 0;
         var stat:Boolean = true;
         var message:String = null;
         try
         {
            mapId = bytes.readInt();
            portalId = bytes.readInt();
            stat = bytes.readBoolean();
            message = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdatePortalStat(mapId,portalId,stat,message);
         }
      }
      
      public function requestKeymapChange(param1:CocoKeyChangeList) : void
      {
         this.logger_.debug("keymap change = {0}",ObjectUtil.toString(param1));
         var _loc2_:ByteArray = PacketCreator.getKeymapChangeRequestPacket(param1);
         sendPacket(SendOpCodes.CHANGE_KEYMAP,_loc2_);
      }
      
      public function requestMobSkill(param1:MobSkillInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.MOB_SKILL,_loc2_);
      }
      
      public function requestCashItemInfo(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CS_REQ_CASH_ITEM_INFO,_loc3_);
      }
      
      public function requestChangeChannel(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getChangeChannelRequestPacket(param1);
         sendPacket(SendOpCodes.CHANGE_CHANNEL,_loc2_);
      }
      
      public function requestUserBalanceDraw(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.USER_BALANCE,_loc2_);
      }
      
      protected function handleFameResponsePacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 0:
               this.handleAction_GiveFameResponse(bytes);
               break;
            case 5:
               this.handleAction_ReceiveFame(bytes);
               break;
            case 3:
               this.handleAction_GiveFameErrorResponseNotToday();
               break;
            case 4:
               this.handleAction_GiveFameErrorResponseNotThisMonth();
         }
      }
      
      public function requestWangList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.WANG_LIST,_loc1_);
      }
      
      public function requestWorldBossPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(2341,_loc1_);
      }
      
      public function requestTowerPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc1_);
      }
      
      public function requestTowerChallenge(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc2_);
      }
      
      public function requestTowerExit() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(5);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc1_);
      }
      
      public function requestTowerRefreshRank() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc1_);
      }
      
      public function requestTowerClaimMilestone(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc2_);
      }
      
      public function requestTowerRecords() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc1_);
      }
      
      public function requestTowerPurchaseAttempt() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(6);
         sendPacket(SendOpCodes.TOWER_ACTION,_loc1_);
      }
      
      public function requestBountyList(param1:int = 0, param2:String = "", param3:int = 0) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(0);
         bytes.writeByte(param1);
         this.writePacketUTF(bytes,param2 ? param2 : "");
         bytes.writeInt(param3);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountySearchTarget(param1:String) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(1);
         this.writePacketUTF(bytes,param1 ? param1 : "");
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyPublish(param1:int, param2:Number, param3:int, param4:int, param5:int, param6:Array, param7:Boolean = false, param8:String = "") : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         var items:Array = param6 ? param6 : [];
         var i:int = 0;
         var item:Object = null;
         bytes.writeByte(2);
         bytes.writeInt(param1);
         this.writePacketLong(bytes,param2);
         bytes.writeInt(param3);
         bytes.writeInt(param4);
         bytes.writeInt(param5);
         bytes.writeByte(items.length);
         i = 0;
         while(i < items.length)
         {
            item = items[i];
            bytes.writeShort(int(item.slot));
            bytes.writeInt(int(item.qty));
            i++;
         }
         bytes.writeByte(param7 ? 1 : 0);
         this.writePacketUTF(bytes,param8 ? param8 : "");
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyAccept(param1:Number) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(3);
         this.writePacketLong(bytes,param1);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyAbort(param1:Number) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(4);
         this.writePacketLong(bytes,param1);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyCancel(param1:Number) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(5);
         this.writePacketLong(bytes,param1);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyClaim(param1:Number) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(6);
         this.writePacketLong(bytes,param1);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyMine() : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(7);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      public function requestBountyTracking() : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(8);
         sendPacket(SendOpCodes.BOUNTY_ACTION,bytes);
      }
      
      protected function handleBountyAction(param1:ByteArray) : void
      {
         var action:int = 0;
         var data:Object = null;
         var list:Array = null;
         var code:int = 0;
         var bountyId:Number = 0;
         var msg:String = null;
         var killCount:int = 0;
         var required:int = 0;
         var completed:Boolean = false;
         var kind:int = 0;
         var extra:String = null;
         var extra2:String = null;
         var bytes:ByteArray = param1;
         try
         {
            action = int(bytes.readUnsignedByte());
            if(action == 0)
            {
               data = this.decodeBountyList(bytes);
            }
            else if(action == 1)
            {
               list = this.decodeBountySearch(bytes);
            }
            else if(action == 2)
            {
               code = bytes.readInt();
               bountyId = this.readPacketLong(bytes);
               msg = this.readPacketUTF(bytes);
            }
            else if(action == 3)
            {
               data = this.decodeBountyMine(bytes);
            }
            else if(action == 4)
            {
               bountyId = this.readPacketLong(bytes);
               killCount = bytes.readInt();
               required = bytes.readInt();
               completed = bytes.readUnsignedByte() != 0;
            }
            else if(action == 5)
            {
               data = {};
               data.bountyId = this.readPacketLong(bytes);
               data.targetName = this.readPacketUTF(bytes);
               data.gold = this.readPacketLong(bytes);
               data.yb = bytes.readInt();
               data.itemCount = bytes.readInt();
            }
            else if(action == 6)
            {
               kind = int(bytes.readUnsignedByte());
               bountyId = this.readPacketLong(bytes);
               extra = this.readPacketUTF(bytes);
               extra2 = this.readPacketUTF(bytes);
            }
            else if(action == 7)
            {
               list = this.decodeBountyTracking(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            if(action == 1 && channelListener)
            {
               channelListener.onBountySearch([]);
            }
            return;
         }
         if(!channelListener)
         {
            return;
         }
         if(action == 0 && data)
         {
            channelListener.onBountyList(data);
         }
         else if(action == 1)
         {
            channelListener.onBountySearch(list ? list : []);
         }
         else if(action == 2)
         {
            channelListener.onBountyOpResult(code,bountyId,msg);
         }
         else if(action == 3 && data)
         {
            channelListener.onBountyMine(data);
         }
         else if(action == 4)
         {
            channelListener.onBountyProgress(bountyId,killCount,required,completed);
         }
         else if(action == 5 && data)
         {
            channelListener.onBountyComplete(data);
         }
         else if(action == 6)
         {
            channelListener.onBountyPublisherNotify(kind,bountyId,extra,extra2);
         }
         else if(action == 7)
         {
            channelListener.onBountyTracking(list ? list : []);
         }
      }
      
      private function decodeBountyList(param1:ByteArray) : Object
      {
         var result:Object = {};
         result.filterType = param1.readUnsignedByte();
         result.page = param1.readInt();
         result.total = param1.readInt();
         result.items = this.decodeBountyViewList(param1);
         return result;
      }
      
      private function decodeBountyMine(param1:ByteArray) : Object
      {
         var result:Object = {};
         result.published = this.decodeBountyViewList(param1);
         result.accepted = this.decodeBountyViewList(param1);
         return result;
      }
      
      private function decodeBountySearch(param1:ByteArray) : Array
      {
         var count:int = param1.readInt();
         var list:Array = [];
         var i:int = 0;
         var row:Object = null;
         var charId:int = 0;
         if(count < 0 || count > 50)
         {
            count = 0;
         }
         i = 0;
         while(i < count)
         {
            row = {};
            charId = param1.readInt();
            row.id = charId;
            row.charId = charId;
            row.name = this.readPacketUTF(param1);
            row.level = param1.readInt();
            row.job = param1.readInt();
            row.online = param1.readUnsignedByte() != 0;
            row.channelId = param1.readInt();
            list.push(row);
            i++;
         }
         return list;
      }
      
      private function decodeBountyTracking(param1:ByteArray) : Array
      {
         var count:int = param1.readInt();
         var list:Array = [];
         var i:int = 0;
         var row:Object = null;
         if(count < 0 || count > 10)
         {
            count = 0;
         }
         while(i < count)
         {
            row = {};
            row.bountyId = this.readPacketLong(param1);
            row.targetId = param1.readInt();
            row.targetName = this.readPacketUTF(param1);
            row.online = param1.readUnsignedByte() != 0;
            row.channelId = param1.readInt();
            row.mapId = param1.readInt();
            row.inSafeArea = param1.readUnsignedByte() != 0;
            row.killCount = param1.readInt();
            row.requiredKills = param1.readInt();
            list.push(row);
            i++;
         }
         return list;
      }
      
      private function decodeBountyViewList(param1:ByteArray) : Array
      {
         var count:int = param1.readInt();
         var list:Array = [];
         var i:int = 0;
         i = 0;
         while(i < count)
         {
            list.push(this.decodeBountyView(param1));
            i++;
         }
         return list;
      }
      
      private function decodeBountyView(param1:ByteArray) : Object
      {
         var view:Object = {};
         var itemCount:int = 0;
         var items:Array = null;
         var i:int = 0;
         var isEquip:Boolean = false;
         var itemId:int = 0;
         var qty:int = 0;
         var coco:Object = null;
         view.bountyId = this.readPacketLong(param1);
         view.publisherId = param1.readInt();
         view.publisherName = this.readPacketUTF(param1);
         view.targetId = param1.readInt();
         view.targetName = this.readPacketUTF(param1);
         view.targetFace = param1.readInt();
         view.gold = this.readPacketLong(param1);
         view.yb = param1.readInt();
         view.requiredKills = param1.readInt();
         view.acceptCount = param1.readInt();
         view.expireAtUtc = this.readPacketLong(param1);
         view.createdAtUtc = this.readPacketLong(param1);
         view.status = param1.readUnsignedByte();
         view.myKillCount = param1.readInt();
         view.myAcceptStatus = param1.readUnsignedByte();
         view.winnerId = param1.readInt();
         view.winnerName = this.readPacketUTF(param1);
         view.claimed = param1.readUnsignedByte() != 0;
         view.maxKillCount = param1.readInt();
         view.publisherDepositYb = param1.readInt();
         view.publisherDepositSettled = param1.readUnsignedByte() != 0;
         view.acceptedAtExpiry = param1.readUnsignedByte() != 0;
         view.completionMessage = this.readPacketUTF(param1);
         itemCount = int(param1.readUnsignedByte());
         items = [];
         i = 0;
         while(i < itemCount)
         {
            itemId = param1.readInt();
            qty = param1.readInt();
            isEquip = param1.readUnsignedByte() != 0;
            if(isEquip)
            {
               coco = new CocoEquip();
            }
            else
            {
               coco = new CocoItem();
            }
            coco.decode(param1);
            if(qty > 0)
            {
               coco.quantity = qty;
            }
            items.push({
               "itemId":(itemId > 0 ? itemId : coco.itemId),
               "qty":(qty > 0 ? qty : coco.quantity),
               "item":coco
            });
            i++;
         }
         view.items = items;
         return view;
      }
      
      private function readPacketLong(param1:ByteArray) : Number
      {
         var lo:uint = param1.readUnsignedInt();
         var hi:int = param1.readInt();
         return hi * 4294967296 + lo;
      }
      
      private function writePacketLong(param1:ByteArray, param2:Number) : void
      {
         var lo:uint = uint(param2);
         var hi:int = int(param2 / 4294967296);
         if(param2 < 0)
         {
            hi = -1;
         }
         param1.writeUnsignedInt(lo);
         param1.writeInt(hi);
      }
      
      public function requestWorldBossClaimDamage(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeByte(param1);
         sendPacket(2341,_loc2_);
      }
      
      public function requestWorldBossClaimKill() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(2341,_loc1_);
      }
      
      public function requestWorldBossWorship(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(2341,_loc2_);
      }
      
      protected function handleGiveBuffPacket(param1:ByteArray) : void
      {
         var buffStatList:CocoBuffStatList;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleGiveBuffPacket");
         buffStatList = new CocoBuffStatList();
         try
         {
            buffStatList.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onGiveBuff(buffStatList);
         }
      }
      
      private function onVip_updateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onVip_updateStatus(param1);
         }
      }
      
      private function onVip_sweepResult(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onVip_sweepResult(param1);
         }
      }
      
      private function onVip_pveSweepResult(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onVip_pveSweepResult(param1);
         }
      }
      
      public function requestItemSort(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(param1);
         sendPacket(SendOpCodes.ITEM_SORT,_loc2_);
      }
      
      protected function handleKillMonsterPacket(param1:ByteArray) : void
      {
         var objectId:int = 0;
         var animation:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            objectId = bytes.readInt();
            animation = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onKillMonster(objectId,animation);
         }
      }
      
      protected function handleFangChenmi(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 1:
               this.actionFangChenmiOnlineSec(bytes);
               break;
            case 2:
               this.actionFangChenmiTimeout(bytes);
         }
      }
      
      protected function onPlayerDeadBox(param1:ByteArray) : void
      {
         var remainingSeconds:int = 0;
         var need:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainingSeconds = bytes.readInt();
            need = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerDeadBox(remainingSeconds,need);
         }
      }
      
      public function requestStartHangOff() : void
      {
         this.logger_.debug("requestStartHangOff");
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.COOPERATOR,_loc1_);
      }
      
      public function requestCheatReportMessage(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.CHEAT_REPORT,_loc2_);
      }
      
      protected function handleShowMegnet(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var monsterid:int = 0;
         var success:int = 0;
         try
         {
            monsterid = bytes.readInt();
            success = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowMagnet(monsterid,success);
         }
      }
      
      protected function handleCharInfoPacket(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         var charFullInfo:CharacterFullInfo = new CharacterFullInfo();
         var charSimpleInfo:CharacterSimpleInfo = new CharacterSimpleInfo();
         var flowerCharInfo:FlowerCharInfo = new FlowerCharInfo();
         try
         {
            cmd = int(bytes.readUnsignedByte());
            if(cmd == 0)
            {
               charFullInfo.decode(bytes);
            }
            else if(cmd == 1)
            {
               charSimpleInfo.decode(bytes);
            }
            else if(cmd == 2)
            {
               flowerCharInfo.decode(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(cmd == 0)
            {
               channelListener.onCharInfo(charFullInfo);
            }
            else if(cmd == 1)
            {
               channelListener.onCharSimpleInfo(charSimpleInfo);
            }
            else if(cmd == 2)
            {
               channelListener.onCharFlowerInfo(flowerCharInfo);
            }
         }
      }
      
      protected function handleNewsPacket(param1:ByteArray) : void
      {
         var cmd:int;
         var title:String;
         var subtitle:String;
         var count:int;
         var entries:Array = [];
         try
         {
            cmd = param1.readByte();
            if(cmd != 0)
            {
               return;
            }
            title = param1.readUTF();
            subtitle = param1.readUTF();
            count = int(param1.readUnsignedShort());
            while(entries.length < count)
            {
               entries.push(param1.readUTF());
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(API.ui && API.ui.content && API.ui.content.activityWindow)
         {
            API.ui.content.activityWindow.setNewsData(title,subtitle,entries);
         }
      }
      
      protected function handleEffectSwitchPacket(param1:ByteArray) : void
      {
         var cmd:int;
         var effectType:int;
         var value:int;
         var follow:Boolean;
         var count:int;
         var timer:Timer;
         var options:Array = [];
         try
         {
            cmd = param1.readByte();
            effectType = param1.readByte();
            value = param1.readInt();
            follow = param1.readByte() == 1;
            count = param1.readByte();
            while(options.length < count)
            {
               options.push({
                  "value":param1.readInt(),
                  "name":param1.readUTF()
               });
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(!UIConfig.effectSwitchOptions)
         {
            UIConfig.effectSwitchOptions = {};
         }
         if(!UIConfig.effectSwitchValue)
         {
            UIConfig.effectSwitchValue = {};
         }
         if(!UIConfig.effectSwitchFollow)
         {
            UIConfig.effectSwitchFollow = {};
         }
         UIConfig.effectSwitchOptions[effectType] = options;
         UIConfig.effectSwitchValue[effectType] = value;
         UIConfig.effectSwitchFollow[effectType] = follow;
         if(cmd == 0)
         {
            if(UIConfig.effectSwitchPendingPopup == effectType && API.ui && API.ui.content && API.ui.content.charactorInfoPane)
            {
               UIConfig.effectSwitchPendingPopup = 0;
               API.ui.content.charactorInfoPane.showEffectPickerWithOptions(effectType,options);
            }
            return;
         }
         if(effectType == 1)
         {
            API.characterHandler.updateXieLunYanState(-1,value);
         }
         else if(effectType == 2 && API.player)
         {
            API.player.setTotalSkillLevel(value >= 0 && value < SkillJingJie.AryJingJie.length ? SkillJingJie.AryJingJie[value] : 0);
         }
         timer = new Timer(2500,1);
         timer.addEventListener(TimerEvent.TIMER,function(param1:TimerEvent):void
         {
            if(UIConfig.effectSwitchValue && UIConfig.effectSwitchFollow && !UIConfig.effectSwitchFollow[1])
            {
               API.characterHandler.updateXieLunYanState(-1,UIConfig.effectSwitchValue[1]);
            }
            if(UIConfig.effectSwitchValue && UIConfig.effectSwitchFollow && !UIConfig.effectSwitchFollow[2] && API.player && UIConfig.effectSwitchValue[2] >= 0 && UIConfig.effectSwitchValue[2] < SkillJingJie.AryJingJie.length)
            {
               API.player.setTotalSkillLevel(SkillJingJie.AryJingJie[UIConfig.effectSwitchValue[2]]);
            }
         });
         timer.start();
      }
      
      public function requestShowCashShop(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SHOW_CASH_SHOP,_loc2_);
      }
      
      public function requestShopping(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.CS_REQ_SHOPPING,_loc4_);
      }
      
      protected function handleCoupleAttackPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:CoupleAttackInfo = new CoupleAttackInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCoupleAttack(info);
         }
      }
      
      protected function handleUpdateSkillsPacket(param1:ByteArray) : void
      {
         var skillInfo:SkillInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleUpdateSkillsPacket");
         skillInfo = new SkillInfo();
         try
         {
            skillInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateSkills(skillInfo);
         }
      }
      
      public function requestStopMonsterAggro(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.STOP_AGGRO,_loc2_);
      }
      
      protected function handleCancelBuffPacket(param1:ByteArray) : void
      {
         var buffs:Int8List = null;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleCancelBuffPacket");
         try
         {
            buffs = new Int8List();
            buffs.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCancelBuff(buffs);
         }
      }
      
      protected function handleShowForeinEffectPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var effect:ForeignEffectInfo = new ForeignEffectInfo();
         try
         {
            effect.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowForeignEffect(effect);
         }
      }
      
      protected function handleCancelSkillEffect(param1:ByteArray) : void
      {
         var characterid:int = 0;
         var skillid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            characterid = bytes.readInt();
            skillid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCancelSkillEffectInfo(characterid,skillid);
         }
      }
      
      public function requestStorageExtend() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.CS_REQ_STORAGE_EXTEND,_loc1_);
      }
      
      protected function handlePlayFilm(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var filmid:int = 0;
         try
         {
            filmid = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayFilm(filmid);
         }
      }
      
      public function requestMultiChatForGuild(param1:Int32List, param2:String, param3:*) : void
      {
         this.requestMultiChat(2,param1,param2,param3);
      }
      
      protected function actionFangChenmiTimeout(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onFangChenmiTimeout();
         }
      }
      
      protected function handlePlayerAttackInfo(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var attack:PlayerAttackInfo = new PlayerAttackInfo();
         try
         {
            attack.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerAttackInfo(attack);
         }
      }
      
      protected function handleShowComboPacket(param1:ByteArray) : void
      {
         var combo:int = 0;
         var bytes:ByteArray = param1;
         this.logger_.debug("show combo");
         try
         {
            combo = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowCombo(combo);
         }
      }
      
      public function requestSkillEffect(param1:SkillEffectInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSkillEffectInfoPacket(param1);
         sendPacket(SendOpCodes.SKILL_EFFECT,_loc2_);
      }
      
      protected function handleSpawnSpecialMapobject(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var summon:SpawnSpecialMapobjectInfo = new SpawnSpecialMapobjectInfo();
         try
         {
            summon.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpawnSpecialMapobject(summon);
         }
      }
      
      public function requestPlayerUpdate() : void
      {
         var _loc1_:ByteArray = PacketCreator.getPlayerUpdateRequestPacket();
         sendPacket(SendOpCodes.PLAYER_UPDATE,_loc1_);
      }
      
      protected function handleSkillCooldownPacket(param1:ByteArray) : void
      {
         var skillId:int = 0;
         var cooldownTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            skillId = bytes.readInt();
            cooldownTime = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(cooldownTime <= 0)
            {
               channelListener.onSkillCooldownCancel(skillId);
            }
            else
            {
               channelListener.onSkillCooldown(skillId,cooldownTime);
            }
         }
      }
      
      protected function handleForeignPetInfo(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var petid:int = 0;
         var pet:CocoPet = null;
         try
         {
            petid = bytes.readInt();
            if(petid >= 0)
            {
               pet = new CocoPet();
               pet.decode(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onForeignPetInfo(pet);
         }
      }
      
      private function handleRemvoePortal(param1:ByteArray) : void
      {
         var objId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            objId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemovePortal(objId);
         }
      }
      
      protected function handleLockUI(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var mode:int = 0;
         try
         {
            mode = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLockUI(mode);
         }
      }
      
      protected function handleUserBalance(param1:ByteArray) : void
      {
         var currAmount:int = 0;
         var leftAmount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            currAmount = bytes.readInt();
            leftAmount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUserBalance(currAmount,leftAmount);
         }
      }
      
      protected function handlePlayerUpdateLevel(param1:ByteArray) : void
      {
         var charId:int = 0;
         var level:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            level = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerUpdateLevel(charId,level);
         }
      }
      
      public function requestFeedBack(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getFeedBackPacket(param1);
         sendPacket(SendOpCodes.FEED_BACK,_loc2_);
      }
      
      protected function handleCooperator(param1:ByteArray) : void
      {
         var itemid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCooperatorItem(itemid);
         }
      }
      
      public function requestTargetFlagInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc2_);
      }
      
      protected function handleSpawnMonsterControlPacket(param1:ByteArray) : void
      {
         var type:int;
         var aggro:Boolean;
         var isPlayerMob:Boolean;
         var monster:MonsterSpawnInfo;
         var playerMob:PlayerMonsterSpawnInfo;
         var objectId:int = 0;
         var bytes:ByteArray = param1;
         if(bytes.bytesAvailable < 1 + 4)
         {
            reportDecodingError(new Error(""));
            return;
         }
         type = int(bytes.readUnsignedByte());
         if(type == 0)
         {
            objectId = bytes.readInt();
            if(channelListener)
            {
               channelListener.onStopControllingMonster(objectId);
            }
            return;
         }
         aggro = type == 1 ? false : true;
         monster = new MonsterSpawnInfo();
         playerMob = new PlayerMonsterSpawnInfo();
         isPlayerMob = false;
         try
         {
            isPlayerMob = bytes.readBoolean();
            if(isPlayerMob)
            {
               playerMob.decode(bytes);
            }
            else
            {
               monster.decode(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(isPlayerMob)
            {
               channelListener.onSpawnPlayerMonsterControl(aggro,playerMob);
            }
            else
            {
               channelListener.onSpawnMonsterControl(aggro,monster);
            }
         }
      }
      
      protected function handleCanJuan(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var result:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         try
         {
            switch(cmd)
            {
               case 0:
                  result = bytes.readBoolean();
                  if(channelListener)
                  {
                     channelListener.onCanJuanHeChengResult(result);
                  }
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
      }
      
      public function requestQueryBiguanGain() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.BIGUAN,_loc1_);
      }
      
      protected function handlePlayerDeadBox(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            switch(action)
            {
               case 1:
                  this.onPlayerDeadBox(bytes);
                  break;
               case 2:
                  this.onPlayerAliveCountdown(bytes);
            }
         }
      }
      
      public function requestUserBalanceQuery() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeInt(1);
         sendPacket(SendOpCodes.USER_BALANCE,_loc1_);
      }
      
      public function requestForeignPetInfo(param1:int, param2:Number) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeDouble(param2);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc3_);
      }
      
      protected function handleMoveMonsterPacket(param1:ByteArray) : void
      {
         var moveMonsterInfo:MoveMonsterInfo = null;
         var monsterAttackInfo:MonsterAttackInfo = null;
         var bytes:ByteArray = param1;
         var cmd:int = 0;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               try
               {
                  moveMonsterInfo = new MoveMonsterInfo();
                  moveMonsterInfo.decode(bytes);
               }
               catch(e:Error)
               {
                  reportDecodingError(e);
                  return;
               }
               if(channelListener)
               {
                  channelListener.onMoveMonster(moveMonsterInfo);
               }
               break;
            case 1:
               try
               {
                  monsterAttackInfo = new MonsterAttackInfo();
                  monsterAttackInfo.decode(bytes);
               }
               catch(e:Error)
               {
                  reportDecodingError(e);
                  return;
               }
               if(channelListener)
               {
                  channelListener.onMonsterAttackInfo(monsterAttackInfo);
               }
         }
      }
      
      public function requestCharSearchInMap(param1:int, param2:Object = null) : void
      {
         var _loc3_:ByteArray = PacketCreator.getCharSearchInMapRequestPacket(param1,param2);
         sendPacket(SendOpCodes.CHAR_SEARCH,_loc3_);
      }
      
      protected function handleUpdateCharAllSkillLevel(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var charId:int = 0;
         var level:int = 0;
         try
         {
            charId = bytes.readInt();
            level = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onForeignCharAllskillLevel(charId,level);
         }
      }
      
      protected function handleUpdateCharLookPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var updateInfo:CharLookUpdateInfo = new CharLookUpdateInfo();
         try
         {
            updateInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateCharLook(updateInfo);
         }
      }
      
      public function requestCloseRangeAttack(param1:AttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getAttackInfoRequestPacket(param1);
         sendPacket(SendOpCodes.CLOSE_RANGE_ATTACK,_loc2_);
      }
      
      public function requestCashMoney() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeInt(0);
         sendPacket(SendOpCodes.CS_REQ_MONEY,_loc1_);
      }
      
      public function requestCharFullInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc2_);
      }
      
      protected function handleWeatherChange(param1:ByteArray) : void
      {
         var weather:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            weather = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWeatherChange(weather);
         }
      }
      
      protected function handleUpdateForeignStatsPacket(param1:ByteArray) : void
      {
         var charId:int = 0;
         var statupdate:CocoStatItemList = null;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            statupdate = new CocoStatItemList();
            statupdate.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            this.logger_.debug("handleUpdateStatsPacket");
            channelListener.onUpdateForeignStats(charId,statupdate);
         }
      }
      
      private function onVip_levelUpdateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onVip_levelUpdateStatus(param1);
         }
      }
      
      private function onVip_sweepClaimResult(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onVip_sweepClaimResult(param1);
         }
      }
      
      public function requestPlayerAttackInfo(param1:PlayerAttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.PLAYER_ATTACK,_loc2_);
      }
      
      protected function handleMovePlayerPacket(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         var movePlayerInfo:MovePlayerInfo = new MovePlayerInfo();
         var charId:int = 0;
         var point:Point = new Point();
         try
         {
            cmd = bytes.readByte();
            switch(cmd)
            {
               case 0:
                  movePlayerInfo.decode(bytes);
                  break;
               case 1:
                  charId = bytes.readInt();
                  point.x = bytes.readShort();
                  point.y = bytes.readShort();
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(cmd == 0)
            {
               channelListener.onMovePlayer(movePlayerInfo);
            }
            else if(cmd == 1)
            {
               channelListener.onMovePlayerByServer(charId,point);
            }
         }
      }
      
      protected function handleEquipPickup(param1:ByteArray) : void
      {
         var action:int = 0;
         var itemId:int = 0;
         var uniqueId:Number = Number(NaN);
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
            itemId = bytes.readInt();
            uniqueId = bytes.readDouble();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEquipPickup(itemId,uniqueId);
         }
      }
      
      protected function handleMobRealAttackPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:AttackInfo = new AttackInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMobRealAttack(info);
         }
      }
      
      protected function handleSpawnMonsterPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var monster:MonsterSpawnInfo = new MonsterSpawnInfo();
         var playerMob:PlayerMonsterSpawnInfo = new PlayerMonsterSpawnInfo();
         var isPlayerMob:Boolean = false;
         try
         {
            isPlayerMob = bytes.readBoolean();
            if(isPlayerMob)
            {
               playerMob.decode(bytes);
            }
            else
            {
               monster.decode(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            if(isPlayerMob)
            {
               channelListener.onSpawnPlayerMonster(playerMob);
            }
            else
            {
               channelListener.onSpawnMonster(monster);
            }
         }
      }
      
      protected function handleWangList(param1:ByteArray) : void
      {
         var wangList:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var wang:WangInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            wangList = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               wang = new WangInfo();
               wang.decode(bytes);
               wangList.push(wang);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWangList(wangList);
         }
      }
      
      protected function handleMoveSummonPacket(param1:ByteArray) : void
      {
         var moveSummonInfo:MoveSummonInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("move summon");
         moveSummonInfo = new MoveSummonInfo();
         try
         {
            moveSummonInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMoveSummon(moveSummonInfo);
         }
      }
      
      protected function handleSkillBack(param1:ByteArray) : void
      {
         var skillId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            skillId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSkillBack(skillId);
         }
      }
      
      public function requestFlowerInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc2_);
      }
      
      public function requestMobAttack(param1:AttackInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getAttackInfoRequestPacket(param1);
         sendPacket(SendOpCodes.MOB_ATTACK,_loc2_);
      }
      
      public function requestReviveInplace(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getMakeAliveRequestPacket(1,param1);
         sendPacket(SendOpCodes.MAKE_ALIVE,_loc2_);
      }
      
      protected function handleRangedAttackPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:AttackInfo = new AttackInfo();
         var x:int = 0;
         var y:int = 0;
         try
         {
            info.decode(bytes);
            x = bytes.readShort();
            y = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRangedAttack(info,x,y);
         }
      }
      
      protected function handleVisitedMaps(param1:ByteArray) : void
      {
         var visitedMaps:Int32List;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleVisitedMaps");
         visitedMaps = new Int32List();
         try
         {
            visitedMaps.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onVisitedMaps(visitedMaps);
         }
      }
      
      protected function onPlayerAliveCountdown(param1:ByteArray) : void
      {
         var remainingSeconds:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainingSeconds = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerAliveCountdown(remainingSeconds);
         }
      }
      
      protected function handlePersonMessage(param1:ByteArray) : void
      {
         var type:int = 0;
         var data:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            type = bytes.readShort();
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPersonMessage(type,data);
         }
      }
      
      protected function handleShowMonsterHpPacket(param1:ByteArray) : void
      {
         var objectId:int = 0;
         var remainingHpPercentage:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            objectId = bytes.readInt();
            remainingHpPercentage = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowMonsterHp(objectId,remainingHpPercentage);
         }
      }
      
      protected function handleKeyMapPacket(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var i:int = 0;
         var key:int = 0;
         var binding:CocoKeyBinding = null;
         var bytes:ByteArray = param1;
         var keyMap:Dictionary = new Dictionary();
         try
         {
            cnt = bytes.readByte();
            i = 0;
            while(i < cnt)
            {
               key = bytes.readByte();
               binding = new CocoKeyBinding();
               binding.decode(bytes);
               if(binding.type != 0)
               {
                  keyMap[key] = binding;
               }
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onKeyMap(keyMap);
         }
      }
      
      protected function handleChangeChannelToPlayerPacket(param1:ByteArray) : void
      {
         var buf:ByteArray = null;
         var ip:String = null;
         var port:int = 0;
         var channelId:int = 0;
         var timeStamp:int = 0;
         var channelType:int = 0;
         var playerId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            buf = new ByteArray();
            bytes.readBytes(buf,0,4);
            ip = (buf[0] & 0xFF) + "." + (buf[1] & 0xFF) + "." + (buf[2] & 0xFF) + "." + (buf[3] & 0xFF);
            port = int(bytes.readUnsignedShort());
            channelId = bytes.readInt();
            timeStamp = bytes.readInt();
            channelType = bytes.readInt();
            playerId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChangeChannelToPlayer(ip,port,channelId,timeStamp,channelType,playerId);
         }
      }
      
      public function requestAnswerBiguanProblem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BIGUAN,_loc2_);
      }
      
      protected function handleAction_GiveFameErrorResponseNotToday() : void
      {
         try
         {
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onGiveFameErrorResponseNotToday();
         }
      }
      
      protected function handleBagInfoPacket(param1:ByteArray) : void
      {
         var commonItems:ItemList = null;
         var bytes:ByteArray = param1;
         try
         {
            commonItems = new ItemList();
            commonItems.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBagInfo(commonItems);
         }
      }
      
      protected function handleWarpCharInfoPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var channelId:int = bytes.readInt();
         var biguanSeconds:int = bytes.readInt();
         var charWarpInfo:CharacterWarpInfo = new CharacterWarpInfo();
         try
         {
            charWarpInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarpCharInfo(channelId,biguanSeconds,charWarpInfo);
         }
      }
      
      public function requestChangeMap(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getChangeMapRequestPacket(param1,param2,param3);
         sendPacket(SendOpCodes.CHANGE_MAP,_loc4_);
      }
      
      protected function handleEquipedInfoPacket(param1:ByteArray) : void
      {
         var equipedItems:ItemList = null;
         var bytes:ByteArray = param1;
         try
         {
            equipedItems = new ItemList();
            equipedItems.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEquipedInfo(equipedItems);
         }
      }
      
      protected function handleRemoveDropItemOwner(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var itemId:int = 0;
         try
         {
            itemId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemoveDropItemOwner(itemId);
         }
      }
      
      protected function handleBossEnvInfo(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var bossEnvInfo:BossEnvInfo = new BossEnvInfo();
         try
         {
            bossEnvInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBossEnvInfo(bossEnvInfo);
         }
      }
      
      protected function handleMobSkillInfo(param1:ByteArray) : void
      {
         var info:MobSkillInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            info = new MobSkillInfo();
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMobSkillInfo(info);
         }
      }
      
      protected function actionFangChenmiOnlineSec(param1:ByteArray) : void
      {
         var onlineSeconds:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            onlineSeconds = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onFangChenmiOnlineSec(onlineSeconds);
         }
      }
      
      protected function handleShowStatusInfoPacket(param1:ByteArray) : void
      {
         var cocoGainInfo:GainInfo = null;
         var zqGainInfo:GainInfo = null;
         var expGainInfo:GainInfo = null;
         var fameGainInfo:GainInfo = null;
         var itemGainInfo:ItemGainInfo = null;
         var mode:int = 0;
         var questInfo:QuestData = null;
         var bytes:ByteArray = param1;
         var infoType:int = int(bytes.readUnsignedByte());
         if(StatusInfoType.COCONUTS == infoType)
         {
            cocoGainInfo = new GainInfo();
            try
            {
               cocoGainInfo.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onShowCocoNutsGain(cocoGainInfo);
            }
         }
         else if(StatusInfoType.COCONUTS_BIND == infoType)
         {
            cocoGainInfo = new GainInfo();
            try
            {
               cocoGainInfo.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onShowCocoNutsBindGain(cocoGainInfo);
            }
         }
         else if(StatusInfoType.ZQ == infoType)
         {
            zqGainInfo = new GainInfo();
            try
            {
               zqGainInfo.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onShowZqGain(zqGainInfo);
            }
         }
         else if(StatusInfoType.EXPERIENCE == infoType)
         {
            expGainInfo = new GainInfo();
            try
            {
               expGainInfo.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onShowExpGain(expGainInfo);
            }
         }
         else if(StatusInfoType.FAME == infoType)
         {
            fameGainInfo = new GainInfo();
            try
            {
               fameGainInfo.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onShowFameGain(fameGainInfo);
            }
         }
         else if(StatusInfoType.ITEM == infoType)
         {
            itemGainInfo = new ItemGainInfo();
            try
            {
               itemGainInfo.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onShowItemGain(itemGainInfo);
            }
         }
         else if(StatusInfoType.GUILDPOINTS != infoType)
         {
            if(StatusInfoType.INVENTORY == infoType)
            {
               try
               {
                  mode = int(bytes.readUnsignedByte());
               }
               catch(e:Error)
               {
                  reportDecodingError(e);
                  return;
               }
               if(channelListener)
               {
                  channelListener.onShowInventoryStatus(mode);
               }
            }
            else if(StatusInfoType.QUEST == infoType)
            {
               questInfo = new QuestData();
               try
               {
                  questInfo.decode(bytes);
               }
               catch(e:Error)
               {
                  reportDecodingError(e);
                  return;
               }
               if(channelListener)
               {
                  if(QuestStatus.START == questInfo.questStatus)
                  {
                     if(questInfo.updateType == 0)
                     {
                        channelListener.onStartQuest(questInfo.questId);
                     }
                     else if(questInfo.mobIdCount > 0)
                     {
                        channelListener.onUpdateQuestMobKills(questInfo.questId,questInfo.mobKills);
                     }
                     else if(questInfo.itemIdCount > 0)
                     {
                        channelListener.onUpdateQuestItemUses(questInfo.questId,questInfo.itemUses);
                     }
                     else if(questInfo.copyIdCount > 0)
                     {
                        channelListener.onUpdateQuestCopyComplets(questInfo.questId,questInfo.copyCompletes);
                     }
                  }
                  else if(QuestStatus.COMPLET == questInfo.questStatus)
                  {
                     channelListener.onCompleteQuest(questInfo.questId,questInfo.timestamp.value);
                  }
                  else if(QuestStatus.FORFEIT == questInfo.questStatus)
                  {
                     channelListener.onForfeitQuest(questInfo.questId);
                  }
               }
            }
            else
            {
               TraceUtil.debugTrace("Error:没有这个 infoType = ",infoType);
            }
         }
      }
      
      protected function handleRemoveSpecialMapobject(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var summon:RemoveSpecialMapobjectInfo = new RemoveSpecialMapobjectInfo();
         try
         {
            summon.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemoveSpecialMapobject(summon);
         }
      }
      
      protected function handleDropItemFromMapObjectPacket(param1:ByteArray) : void
      {
         var dropInfo:ItemDropInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleDropItemFromMapObject");
         dropInfo = new ItemDropInfo();
         try
         {
            dropInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDropItemFromMap(dropInfo);
         }
      }
      
      public function requestBiguan(param1:Boolean) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeByte(param1 ? 1 : 0);
         sendPacket(SendOpCodes.BIGUAN,_loc2_);
      }
      
      public function requestNPCAnimation() : void
      {
      }
      
      protected function handleSpawnNPCPacket(param1:ByteArray) : void
      {
         var npcSpawnInfo:NPCSpawnInfo;
         var bytes:ByteArray = param1;
         this.logger_.debug("npc spawn");
         npcSpawnInfo = new NPCSpawnInfo();
         try
         {
            npcSpawnInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpawnNPC(npcSpawnInfo);
         }
      }
      
      protected function handleRemoveMistPacket(param1:ByteArray) : void
      {
         var oid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            oid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemoveMist(oid);
         }
      }
      
      protected function handleWarpToMapPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var warpToMapInfo:WarpToMapInfo = new WarpToMapInfo();
         try
         {
            warpToMapInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            this.logger_.debug(ObjectUtil.toString(warpToMapInfo));
            channelListener.onWarpToMap(warpToMapInfo);
         }
      }
      
      protected function handleChangeChannelToMapPacket(param1:ByteArray) : void
      {
         var buf:ByteArray = null;
         var ip:String = null;
         var port:int = 0;
         var channelId:int = 0;
         var timeStamp:int = 0;
         var channelType:int = 0;
         var mapId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            buf = new ByteArray();
            bytes.readBytes(buf,0,4);
            ip = (buf[0] & 0xFF) + "." + (buf[1] & 0xFF) + "." + (buf[2] & 0xFF) + "." + (buf[3] & 0xFF);
            port = int(bytes.readUnsignedShort());
            channelId = bytes.readInt();
            timeStamp = bytes.readInt();
            channelType = bytes.readInt();
            mapId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChangeChannelToMap(ip,port,channelId,timeStamp,channelType,mapId);
         }
      }
      
      public function requestCharSimpleInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CHAR_INFO_REQUEST,_loc2_);
      }
      
      protected function handleIpFavorable(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onIpFavorable();
         }
      }
      
      protected function handleCancelMonsterStatusPacket(param1:ByteArray) : void
      {
         var objectId:int = 0;
         var buffs:Int8List = null;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleCancelMonsterStatusPacket");
         try
         {
            objectId = bytes.readInt();
            buffs = new Int8List();
            buffs.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCancelMonsterStatus(objectId,buffs);
         }
      }
      
      private function requestGiveFame(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getGiveFameRequestPacket(param1,param2);
         sendPacket(SendOpCodes.GIVE_FAME,_loc3_);
      }
      
      protected function handleFacialExpressionPacket(param1:ByteArray) : void
      {
         var charId:int = 0;
         var expression:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            expression = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onFacialExpression(charId,expression);
         }
      }
      
      protected function handleMagicAttackPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:AttackInfo = new AttackInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMagicAttack(info);
         }
      }
      
      public function requestPlayerParams() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeInt(1);
         sendPacket(SendOpCodes.PLAYER_PARAMS,_loc1_);
      }
      
      private function handleMobInvincible(param1:ByteArray) : void
      {
         var mobOid:int = 0;
         var invincible:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            mobOid = bytes.readInt();
            invincible = bytes.readByte() == 1;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateMobInvincible(mobOid,invincible);
         }
      }
      
      protected function handlePlayerHintPacket(param1:ByteArray) : void
      {
         var hint:String = null;
         var width:int = 0;
         var height:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            hint = bytes.readUTF();
            width = bytes.readShort();
            height = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerHint(hint,width,height);
         }
      }
      
      protected function handleSkillEffect(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var effect:SkillEffectInfo = new SkillEffectInfo();
         try
         {
            effect.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSkillEffectInfo(effect);
         }
      }
      
      public function requestVip_openMedicineByYuanBao() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(5);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      public function requestVip_sweep(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.VIP,_loc2_);
      }
      
      public function requestVip_sweepClaim(param1:int, param2:int = 0) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(8);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.VIP,_loc3_);
      }
      
      public function requestVip_sweepLoadPending() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(9);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      public function requestVip_pveSweep() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(10);
         sendPacket(SendOpCodes.VIP,_loc1_);
      }
      
      protected function handleCloseRangeAttackPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var info:AttackInfo = new AttackInfo();
         try
         {
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCloseRangeAttack(info);
         }
      }
      
      public function requestMultiChatForBuddy(param1:Int32List, param2:String, param3:*) : void
      {
         this.requestMultiChat(0,param1,param2,param3);
      }
   }
}

