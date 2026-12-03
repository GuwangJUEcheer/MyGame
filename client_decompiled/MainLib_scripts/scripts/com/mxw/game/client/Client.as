package com.mxw.game.client
{
   import com.mxw.app.AppHandler;
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.GuaJiSettingInfoData;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.ImgManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.storage.LocalGUID;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.TimeAD;
   import com.mxw.common.tools.Earthquake;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilCore;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.tools.colorEffect.Darkness;
   import com.mxw.common.ui.CommonLoading;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.AnQiDamageInfo;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.CharApInfo;
   import com.mxw.data.CharLookUpdateInfo;
   import com.mxw.data.CharSearchData;
   import com.mxw.data.CharXieOnlineInfo;
   import com.mxw.data.CharacterCreateInfo;
   import com.mxw.data.CharacterEntry;
   import com.mxw.data.CharacterEntryList;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.CharacterLook;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.CharacterWarpInfo;
   import com.mxw.data.CocoStatItem;
   import com.mxw.data.CocoStatItemList;
   import com.mxw.data.CoupleAttackInfo;
   import com.mxw.data.DamagePlayerInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.GainInfo;
   import com.mxw.data.Int32List;
   import com.mxw.data.ItemGainInfo;
   import com.mxw.data.ItemNode;
   import com.mxw.data.MagnetMonster;
   import com.mxw.data.MobDamage;
   import com.mxw.data.MobDamageMobInfo;
   import com.mxw.data.MobJingYingInfo;
   import com.mxw.data.MobSkillInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.MonsterSpawnInfo;
   import com.mxw.data.MoveMonsterInfo;
   import com.mxw.data.MoveMonsterResponse;
   import com.mxw.data.MovePlayerInfo;
   import com.mxw.data.NoteInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.PlayerMonsterSpawnInfo;
   import com.mxw.data.ServerList;
   import com.mxw.data.ServerMessage;
   import com.mxw.data.SpawnPlayerInfo;
   import com.mxw.data.TakeDamageInfo;
   import com.mxw.data.TakePetDamageInfo;
   import com.mxw.data.TakePlayerDamageInfo;
   import com.mxw.data.TargetInfo;
   import com.mxw.data.WarpToMapInfo;
   import com.mxw.data.banghui.BanghuiCreateInfo;
   import com.mxw.data.baoxiang.BaoXiang;
   import com.mxw.data.boss.BossEnvInfo;
   import com.mxw.data.buddy.BuddyEntry;
   import com.mxw.data.buddy.BuddyEntryList;
   import com.mxw.data.buff.CocoBuffStat;
   import com.mxw.data.buff.CocoBuffStatList;
   import com.mxw.data.buff.SystemBuffStat;
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.cashshop.MoneyInfo;
   import com.mxw.data.chat.ChannelChatInfo;
   import com.mxw.data.chat.ChatMessage;
   import com.mxw.data.chat.ChatMessageType;
   import com.mxw.data.chat.ChatTextInfo;
   import com.mxw.data.chat.WhisperFindData;
   import com.mxw.data.chat.WhisperReply;
   import com.mxw.data.chat.WhisperText;
   import com.mxw.data.clock.ClockInfo;
   import com.mxw.data.copy.CopyPlayerInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.equip.EquipStatInfo;
   import com.mxw.data.event.EventStatus;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.data.flower.FlowerCharInfo;
   import com.mxw.data.foreigneffect.ForeignEffectInfo;
   import com.mxw.data.inventory.AddInventorySlotInfo;
   import com.mxw.data.inventory.ClearInventoryItemInfo;
   import com.mxw.data.inventory.DropInventoryItemInfo;
   import com.mxw.data.inventory.DropInventoryItemUpdateInfo;
   import com.mxw.data.inventory.MoveAndMergeInventoryItemInfo;
   import com.mxw.data.inventory.MoveAndMergeWithRestInventoryItemInfo;
   import com.mxw.data.inventory.MoveInventoryItemInfo;
   import com.mxw.data.inventory.ScrolledItemInfo;
   import com.mxw.data.inventory.UpdateEquipSlotInfo;
   import com.mxw.data.inventory.UpdateInventorySlotInfo;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemDropInfo;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.item.RemoveItemInfo;
   import com.mxw.data.item.ShowItemGainInChatInfo;
   import com.mxw.data.keymap.CocoKeyChange;
   import com.mxw.data.keymap.CocoKeyChangeList;
   import com.mxw.data.mai.MaiLevelupInfo;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.data.movement.MovementList;
   import com.mxw.data.muyebattle.MuYeBattlePlayerInfo;
   import com.mxw.data.npc.NPCSpawnInfo;
   import com.mxw.data.npc.NPCTalkAcceptDecline;
   import com.mxw.data.npc.NPCTalkJobTransfer;
   import com.mxw.data.npc.NPCTalkMessage;
   import com.mxw.data.npc.NPCTalkNumber;
   import com.mxw.data.npc.NPCTalkSelection;
   import com.mxw.data.npc.NPCTalkStyle;
   import com.mxw.data.npc.NPCTalkText;
   import com.mxw.data.npc.NPCTalkYesNo;
   import com.mxw.data.npc.PlayerNPCSpawnInfo;
   import com.mxw.data.npc.cmd.NPCTalkCommand;
   import com.mxw.data.party.PartyCharacter;
   import com.mxw.data.party.PartyMemberStats;
   import com.mxw.data.party.PartyStatus;
   import com.mxw.data.pet.MovePetInfo;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.data.pet.PetChatInfo;
   import com.mxw.data.pet.PetSpawnInfo;
   import com.mxw.data.pet.PetStatItemList;
   import com.mxw.data.pk.BattleReportItem;
   import com.mxw.data.pk.PkCharInfo;
   import com.mxw.data.pve.PvePlayerInfo;
   import com.mxw.data.quest.CopyCompleteInfo;
   import com.mxw.data.quest.MobKillInfoList;
   import com.mxw.data.quest.QuestStatusInfo;
   import com.mxw.data.reactor.ReactorInfo;
   import com.mxw.data.shop.NPCShopInfo;
   import com.mxw.data.shop.SaleInfo;
   import com.mxw.data.shop.SecretShopInfo;
   import com.mxw.data.shop.ShopConfirmInfo;
   import com.mxw.data.shop.VisitorInfo;
   import com.mxw.data.skill.MistSpawnInfo;
   import com.mxw.data.skill.SkillEffectInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.data.skill.SkillInfoList;
   import com.mxw.data.spirit.CocoSpirit;
   import com.mxw.data.stall.StallItemInfo;
   import com.mxw.data.storage.OpenStorageInfo;
   import com.mxw.data.storage.UpdateCocoNutsStorageInfo;
   import com.mxw.data.summon.MoveSummonInfo;
   import com.mxw.data.summon.RemoveSpecialMapobjectInfo;
   import com.mxw.data.summon.SpawnSpecialMapobjectInfo;
   import com.mxw.data.summon.SummonAttackInfo;
   import com.mxw.data.utils.MobDamageItem;
   import com.mxw.data.war.War3V3EndStatics;
   import com.mxw.data.war.War3V3Statics;
   import com.mxw.data.war.WarFlag;
   import com.mxw.game.GameKey;
   import com.mxw.game.SwfCal;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.game.world.handlers.AttackHandler;
   import com.mxw.game.world.handlers.BgFlagHandler;
   import com.mxw.game.world.handlers.CharacterHandler;
   import com.mxw.game.world.handlers.ChestHandler;
   import com.mxw.game.world.handlers.DamageHandler;
   import com.mxw.game.world.handlers.DropItemHandler;
   import com.mxw.game.world.handlers.FlagHandler;
   import com.mxw.game.world.handlers.GuajiHandler;
   import com.mxw.game.world.handlers.HealHandler;
   import com.mxw.game.world.handlers.MonsterHandler;
   import com.mxw.game.world.handlers.MuVsXiaoHandler;
   import com.mxw.game.world.handlers.NPCHandler;
   import com.mxw.game.world.handlers.PVPHandler;
   import com.mxw.game.world.handlers.PetHandler;
   import com.mxw.game.world.handlers.RelationShipHandler;
   import com.mxw.game.world.handlers.SkillHandler;
   import com.mxw.game.world.handlers.TargetHandler;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.map.data.MapObject;
   import com.mxw.map.data.Portal;
   import com.mxw.map.renders.MapObjectRender;
   import com.mxw.net.client.ChannelClient;
   import com.mxw.net.client.IChannelClientListener;
   import com.mxw.net.client.ILoginClientListener;
   import com.mxw.net.client.LoginClient;
   import com.mxw.net.utils.ObjectUtil;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.PlayerMonster;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.controllers.CommandController;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.numericalValue.FightValue;
   import com.mxw.skills.effects.AbstractSkillEffect;
   import com.mxw.skills.effects.LunhuiyanJingpoEffect;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.controls.JobTransferWindow;
   import com.mxw.uifl.controls.MapSwaper;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.ReliveWindow;
   import com.mxw.uifl.controls.SamllMapSwaper;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.acticon.ActivityShowStartIconManager;
   import com.mxw.uifl.controls.activityTask.ActivityTaskManager;
   import com.mxw.uifl.controls.activityoldplayer.OldPlayerActivityManager;
   import com.mxw.uifl.controls.char.HokageCharmColorWindow;
   import com.mxw.uifl.controls.char.HokageCharmWindow;
   import com.mxw.uifl.controls.equip.EquipJinJieManager;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.famillyshop.FamillyShopManager;
   import com.mxw.uifl.controls.friends.FriendWindow2;
   import com.mxw.uifl.controls.friends.ShituListManage;
   import com.mxw.uifl.controls.huodong.chunjiehuodong.ChunJieHuoDongManager;
   import com.mxw.uifl.controls.huodong.kuafuchongzhi.KuaFuChargeManager;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.jieYin.JieYinManager;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.jingMai.TongshuSource;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.kunChong.KunChongManager;
   import com.mxw.uifl.controls.lingQi.LingQiFaceSelectWindow;
   import com.mxw.uifl.controls.lingQi.LingQiManager;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanManager;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.controls.mentoring.AcceptPrenticeOrTeacherWindow;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.controls.mystery.MysteryManager;
   import com.mxw.uifl.controls.pet.PetWindow;
   import com.mxw.uifl.controls.pvp.PvpManager;
   import com.mxw.uifl.controls.rank2.RankWindowManager;
   import com.mxw.uifl.controls.renJu.RenJuManager;
   import com.mxw.uifl.controls.rouQuan.RouQuanManager;
   import com.mxw.uifl.controls.spousal.ProposalWindowController;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.controls.stall.StallDataManager;
   import com.mxw.uifl.controls.troop.ConsorPaneController;
   import com.mxw.uifl.controls.troop.UpdateHunjieWindowController;
   import com.mxw.uifl.controls.twoPassword.TwoPasswordManager;
   import com.mxw.uifl.controls.vip.VIPManager;
   import com.mxw.uifl.controls.worldBoss.WorldBossWindow;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import com.mxw.uifl.keyboard.ShortCutFacotry;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import com.mxw.uifl.uiManage.ChengMiSystemManager;
   import com.mxw.uifl.uiManage.CueManage;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import com.mxw.uifl.uiManage.ItemManager;
   import com.mxw.uifl.utils.CharacterInfoDecorator;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.utils.*;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class Client implements ILoginClientListener, IChannelClientListener
   {
      
      private static const _logger:ILogger = Log.getLogger("Client");
      
      private static const KILL_MONSTERS_PER_SLICE:int = 6;
      
      private static const KILL_MONSTER_SLICE_MS:int = 16;
      
      private var _pendingMonsterKills:Array = [];
      
      private var _pendingMonsterKillIds:Object = {};
      
      private var _killMonsterDrainTimer:uint = 0;
      
      private var _targetMap:int = -1;
      
      private var _playerId:int = -1;
      
      private var nowChangingChannel:Boolean = false;
      
      private var _chanelIp:String;
      
      private var serverIPTimeStamp:int;
      
      public var charIdSelected:int;
      
      private var _channelType:int;
      
      private var serverIPTime:int;
      
      private var curUpdateEquipItem:Object;
      
      public var serverArr:Array = new Array();
      
      public var serverList:ServerList;
      
      public var localTest:Boolean = false;
      
      private var _channelId:int;
      
      protected var loginClient:LoginClient;
      
      private var serverIPChannelId:int;
      
      private var canUpdateSkill:Object;
      
      private var _tempWarpToMapInfo:WarpToMapInfo;
      
      private var _channelPort:int;
      
      private var _exitBattleIng:Boolean;
      
      protected var channelClient:ChannelClient;
      
      private var _edoControlVisual:Boolean = false;
      
      private var _pendingLingQiFace:int = -1;
      
      private var _pendingLingQiColor:int = -1;
      
      private var _weatherSnowLayer:Sprite;
      
      private var _weatherSnowflakes:Array = [];
      
      private var _weatherSnowType:int = 0;
      
      private var _weatherSnowFrame:int = 0;
      
      private var _weatherCurrentType:int = 0;
      
      private var _weatherDynamicRender:MapObjectRender;
      
      private var _weatherDynamicObjectRenders:Array;
      
      private var _weatherDynamicTickableRenders:Array;
      
      public function Client()
      {
         super();
         this.initClass();
      }
      
      public static function getInstance() : Client
      {
         return InstanceManager.createSingletonInstance(Client);
      }
      
      public function requestMoveSummon(param1:MoveSummonInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMoveSummon(param1);
         }
      }
      
      public function reqeustEnlargetStorageWithItem(param1:int, param2:Boolean = false) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestQianDaoOneDayPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestQianDaoOneDayPrize();
         }
      }
      
      public function onSpirit_removeSpiritItem(param1:int) : void
      {
         YiZhiManager.getInstance().onSpirit_removeSpiritItem(param1);
      }
      
      public function requestPetMove(param1:Number, param2:Point, param3:MovementList) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetMove(param1,param2,param3);
         }
      }
      
      public function requestSpirit_pickUpOne(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_pickUpOne(param1);
         }
      }
      
      public function onFriend_sendDongFail(param1:Object) : void
      {
      }
      
      public function onPvePaiHangInfo(param1:Array) : void
      {
      }
      
      public function onSpirit_updateSpiritInventory(param1:Boolean, param2:Array) : void
      {
         YiZhiManager.getInstance().onSpirit_updateSpiritInventory(param1,param2);
      }
      
      public function requestRangedAttack(param1:AttackInfo, param2:int, param3:int) : void
      {
         var _loc4_:MobDamage = null;
         if(this.channelClient)
         {
            this.applyClientPveAttack(param1);
            if(param1.allDamage)
            {
               for each(_loc4_ in param1.allDamage)
               {
                  API.monsterHandler.placeAggroAtPlayer(_loc4_.mobId);
                  API.monsterHandler.invalidPosition(_loc4_.mobId);
               }
            }
            this.channelClient.allInOneProcessor.requestRangedAttack(param1,param2,param3);
         }
      }
      
      public function onSpawnMonsterControl(param1:Boolean, param2:MonsterSpawnInfo) : void
      {
         API.world.monsterHandler.addControl(param1,param2.objectId,param2);
      }
      
      public function onWarPanel_championFullInfo(param1:CharacterFullInfo) : void
      {
         KuaFuManager.getInstance().onWarPanel_championFullInfo(param1);
      }
      
      public function Friend_requestAddFriend(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestAddFriend(param1);
         }
      }
      
      public function onUpdateServerInfo(param1:Boolean, param2:int, param3:int) : void
      {
         var _loc4_:* = API.ui.content.changeChannelFrame;
         if(!API.dataCenter.channelList)
         {
            API.dataCenter.channelList = [];
         }
         API.dataCenter.updateChannelData(param1,param2,param3);
         if(_loc4_)
         {
            _loc4_.updateChannelData(param1,param2,param3);
         }
      }
      
      public function onWangList(param1:Array) : void
      {
         var _loc2_:* = API.ui.content;
         _loc2_.setDOShow(UIConfig.WANG_BOSS_WINDOW,true);
         if(_loc2_.wangBossWindow)
         {
            _loc2_.wangBossWindow.setData(param1);
         }
      }
      
      public function onWorldBossPanel(param1:Object) : void
      {
         WorldBossWindow.DEBUG_UI_MARK = "CLIENT_PANEL";
         var _loc2_:* = API.ui.content;
         var _loc3_:* = _loc2_.worldBossWindow;
         if(_loc3_)
         {
            WorldBossWindow.DEBUG_UI_MARK = "CLIENT_SETDATA";
            _loc3_.setData(param1);
         }
         else
         {
            WorldBossWindow.DEBUG_UI_MARK = "CLIENT_NO_WINDOW";
         }
      }
      
      public function onTowerPanel(param1:Object) : void
      {
         var _loc2_:* = API.ui.content;
         var _loc3_:* = null;
         _loc2_.setDOShow(UIConfig.TOWER_WINDOW,true);
         try
         {
            _loc3_ = _loc2_.createWindow(UIConfig.TOWER_WINDOW);
         }
         catch(error:Error)
         {
            _loc3_ = _loc2_.towerWindow;
         }
         if(_loc3_)
         {
            _loc3_.setData(param1);
         }
      }
      
      public function onTowerChallengeStart(param1:int, param2:int, param3:int) : void
      {
         try
         {
            API.ui.content.startTowerChallengeHud(param1,param2,param3);
         }
         catch(error:Error)
         {
         }
      }
      
      public function onTowerClearResult(param1:int, param2:int, param3:int, param4:Boolean, param5:int) : void
      {
         try
         {
            API.ui.content.showTowerClearResult(param1,param2,param3,param4,param5);
         }
         catch(error:Error)
         {
         }
      }
      
      public function onTowerHideHud() : void
      {
         try
         {
            API.ui.content.hideTowerChallengeHud();
         }
         catch(error:Error)
         {
         }
      }
      
      public function onTowerRecords(param1:Object) : void
      {
         var _loc2_:* = API.ui.content;
         var _loc3_:* = null;
         _loc2_.setDOShow(UIConfig.TOWER_RECORDS_WINDOW,true);
         try
         {
            _loc3_ = _loc2_.createWindow(UIConfig.TOWER_RECORDS_WINDOW);
         }
         catch(error:Error)
         {
            _loc3_ = _loc2_.towerRecordsWindow;
         }
         if(_loc3_)
         {
            _loc3_.setData(param1);
         }
      }
      
      public function onBountyList(param1:Object) : void
      {
         var win:* = this.ensureBountyWindow(true);
         if(win)
         {
            win.setListData(param1);
         }
      }
      
      public function onBountySearch(param1:Array) : void
      {
         var view:*;
         var win:* = this.ensureBountyWindow(false);
         if(win)
         {
            win.setSearchResults(param1);
         }
         view = null;
         try
         {
            view = API.ui.content.windowMap[UIConfig.BOUNTY_SEARCH_WINDOW];
         }
         catch(e:Error)
         {
            view = null;
         }
         if(view && view.setResults is Function)
         {
            view.setResults(param1);
         }
      }
      
      public function onBountyOpResult(param1:int, param2:Number, param3:String) : void
      {
         var win:* = this.ensureBountyWindow(true);
         if(win)
         {
            win.onOpResult(param1,param2,param3);
         }
         this.requestBountyTracking();
      }
      
      public function onBountyMine(param1:Object) : void
      {
         var win:* = this.ensureBountyWindow(true);
         if(win)
         {
            win.setMineData(param1);
         }
      }
      
      public function onBountyProgress(param1:Number, param2:int, param3:int, param4:Boolean) : void
      {
         var win:* = this.ensureBountyWindow(false);
         if(win)
         {
            win.onProgress(param1,param2,param3,param4);
         }
         this.requestBountyTracking();
      }
      
      public function onBountyComplete(param1:Object) : void
      {
         var win:* = this.ensureBountyWindow(false);
         if(win)
         {
            win.onComplete(param1);
         }
         this.requestBountyTracking();
      }
      
      public function onBountyPublisherNotify(param1:int, param2:Number, param3:String, param4:String) : void
      {
         var win:* = this.ensureBountyWindow(false);
         if(win)
         {
            win.onPublisherNotify(param1,param2,param3,param4);
         }
      }
      
      public function onBountyTracking(param1:Array) : void
      {
         var tracker:* = null;
         try
         {
            tracker = API.ui.content.bountyTrackerWindow;
         }
         catch(e:Error)
         {
            tracker = null;
         }
         if(tracker && tracker.setTrackingData is Function)
         {
            tracker.setTrackingData(param1 ? param1 : []);
         }
      }
      
      private function ensureBountyWindow(param1:Boolean = true) : *
      {
         var content:* = API.ui.content;
         var win:* = null;
         try
         {
            win = content.bountyWindow;
         }
         catch(e0:Error)
         {
            win = null;
         }
         if(!win)
         {
            try
            {
               win = content.createWindow(UIConfig.BOUNTY_WINDOW);
            }
            catch(error:Error)
            {
               win = null;
            }
         }
         if(param1 && win)
         {
            try
            {
               if(!win.parent)
               {
                  content.setDOShow(UIConfig.BOUNTY_WINDOW,true);
               }
               else if(content.bringMWindowToTop)
               {
                  content.bringMWindowToTop(win);
               }
            }
            catch(eShow:Error)
            {
            }
         }
         return win;
      }
      
      public function onRemoveSpecialMapobject(param1:RemoveSpecialMapobjectInfo) : void
      {
      }
      
      public function requestUnflagQuest(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestUnflagQuest(param1);
         }
      }
      
      public function requestChunjieHuodong_requestSubmitMultigainCard() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestSubmitMultigainCard();
         }
      }
      
      public function onCancelForeignBuff(param1:int, param2:Array) : void
      {
         API.skillHandler.cancelOhterPlayerBuff(param1,param2);
      }
      
      public function onAddFameResponse(param1:String, param2:int) : void
      {
      }
      
      public function onNPCTalkNum(param1:NPCTalkNumber) : void
      {
      }
      
      public function requestMultiChatForAlliance(param1:Int32List, param2:String, param3:* = null) : void
      {
      }
      
      public function requestResetStrength(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestResetStrength(param1,param2);
         }
      }
      
      private function __mai_request__() : void
      {
      }
      
      public function requestVip_openStoreForWaSai() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_openStoreForWaSai();
         }
      }
      
      public function onUpateStoneMerge(param1:int, param2:int, param3:int) : void
      {
         UI.getInstance().content.addStoneMergeBuff(param1,param2,param3);
      }
      
      public function onOpenNPCShop(param1:NPCShopInfo) : void
      {
         API.ui.openNpcShop(param1);
      }
      
      public function requestDoubleHealAccept(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.healProcessor.requestDoubleHealAccept(param1);
         }
      }
      
      public function onPetEffect(param1:Number, param2:int) : void
      {
         API.petHandler.addPetFlashEffect(param1);
      }
      
      private function __reactor_response__() : void
      {
      }
      
      public function requestSearchGoods(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestSearchGoods(param1,param2,param3,param4,param5,param6);
         }
      }
      
      public function onMuyeBattle_showBattleResult(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int) : void
      {
         MuYeDaZhanManager.getInstance().action_showBattleResult(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      public function onReactorSpawn(param1:ReactorInfo) : void
      {
      }
      
      public function onTutor_requestTutor(param1:Object) : void
      {
         ShituListManage.getIntance().onTutor_requestTutor(param1);
      }
      
      public function requestUpdateCharConfig(param1:Object) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestUpdateCharConfig(param1);
         }
      }
      
      public function requestChangeName(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestChangeName(param1);
         }
      }
      
      public function requestSecretShopBuy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestSecretShopBuy(param1);
         }
      }
      
      public function onOpenPvp_flagwarStopUnprotected(param1:int) : void
      {
         PVPHandler.getInstance().removeFlagNoProtection(param1);
      }
      
      public function onCancelSkillEffectInfo(param1:int, param2:int) : void
      {
      }
      
      public function onPetEvolutionResult(param1:int, param2:Number, param3:int) : void
      {
         API.petHandler.onPetEvolutionResult(param1,param2,param3);
      }
      
      public function onTradeStart(param1:VisitorInfo, param2:VisitorInfo) : void
      {
         var _loc3_:Object = {
            "myId":param1.charId,
            "myName":param1.name,
            "descriptionArea":CN.TRADE_DESCRIPTION_AREA,
            "tabelList":[]
         };
         var _loc4_:Object = {"name":param2.name};
         if(param1.playerSlot == 0)
         {
            API.ui.content.setTradeWindowVisible();
         }
         else
         {
            API.ui.content.setTradeWindowVisible();
         }
         if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.setOtherData(_loc4_);
         }
      }
      
      public function onFriend_receiveHongBaoCount(param1:int, param2:int) : void
      {
         MarryTableManager.getInstance().receiveHongBaoCount(param1,param2);
      }
      
      public function onHuoyueduUpdateGotLevel(param1:int) : void
      {
         if(param1 > -1)
         {
            ActivityTaskManager.getInstance().updateGotLevel(param1);
         }
      }
      
      public function Tutor_requestQueryTutors() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestQueryTutors();
         }
      }
      
      public function requestPetChangeSavvy(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetChangeSavvy(param1,param2);
         }
      }
      
      public function onRemovePlayerFromMap(param1:int) : void
      {
         API.characterHandler.removeCharacter(param1);
      }
      
      public function onMovePet(param1:MovePetInfo) : void
      {
         API.world.petHandler.addPetMovement(param1);
      }
      
      public function onPetUpdateZhufuState(param1:int, param2:int, param3:int) : void
      {
         API.petHandler.onPetUpdateZhufuState(param1,param2,param3);
      }
      
      public function onCopy_stopCopyEffect(param1:int) : void
      {
         if(API.ui.content.singleModeCopyWindow)
         {
            API.ui.content.singleModeCopyWindow.onCloseBtnClick(null);
         }
         if(param1 == 9)
         {
            API.ui.content.hideXiuLianWindow();
         }
      }
      
      public function requestConformPortalPanel(param1:int, param2:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestConformPortalPanel(param1,param2);
         }
      }
      
      public function onShowBaoxiangGainInfo(param1:int, param2:int) : void
      {
         if(API.ui.content.treasureBoxWindow)
         {
            API.ui.content.treasureBoxWindow.setTakeData(param1,param2);
         }
      }
      
      public function requestMoneySell_add(param1:Boolean, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.moneySellProcessor.requestMoneySell_add(param1,param2,param3,param4);
         }
      }
      
      public function requestVip_openStore() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_openStore();
         }
      }
      
      public function onChujieHuodong_chunJieQianDaoResult(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean) : void
      {
         ChunJieHuoDongManager.getInstance().onQianDaoResult(param1,param2,param3,param4,param5,param6);
      }
      
      public function requestWarPanel_championInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_championInfo(param1);
         }
      }
      
      public function requestCopy_getHistory() : void
      {
         if(this.channelClient)
         {
            this.channelClient.copyProcessor.requestCopy_getHistory();
         }
      }
      
      public function requestXiuLianAction(param1:int, param2:Object) : void
      {
         if(this.channelClient)
         {
            this.channelClient.copyProcessor.requestXiuLianAction(param1,param2);
         }
      }
      
      public function onNPCTalkSelection(param1:NPCTalkSelection) : void
      {
      }
      
      public function onStartQuest(param1:int) : void
      {
         _logger.debug("onStartQuest questId = {0}",param1);
         QuestDataManager.getInstance().startQuest(param1);
      }
      
      public function requestBanghuiChangeFlagStyle(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeFlagStyle(param1,param2);
         }
      }
      
      public function onBaoXiang_updateStatus(param1:int, param2:Boolean) : void
      {
         ChestHandler.getInstance().update(param1,param2);
      }
      
      private function __shop_response__() : void
      {
      }
      
      private function __mai_response__() : void
      {
      }
      
      public function requestChannelChat(param1:String, param2:* = null) : void
      {
      }
      
      public function requestBanghuiRejectInvitation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestRejectInvitation(param1);
         }
      }
      
      private function __heal_request__() : void
      {
      }
      
      public function onPk_showBattlePrize(param1:Boolean, param2:int) : void
      {
         PvpManager.getInstance().onPk_showBattlePrize(param1,param2);
      }
      
      public function onAllQuestsInfo(param1:Int32List) : void
      {
      }
      
      public function onMinxinPlayerKilledFailed(param1:int, param2:int, param3:String, param4:String) : void
      {
         HuSongQuestManager.getInstance().receiveQuestResult(param1,param2,param3,param4);
      }
      
      public function onPlayerDeadBox(param1:int, param2:int) : void
      {
         API.ui.content.showReliveWindow(param1,param2);
         TargetHandler.getInstance().petTarget = null;
      }
      
      public function requestStartHangOff() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestStartHangOff();
         }
      }
      
      public function onSendWishList(param1:Int32List) : void
      {
      }
      
      public function onUpdateFirstLoginGift(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:* = API.ui.content;
         _loc4_.setPrizeViewGetState(param1,param2,param3);
      }
      
      public function requestDisbandParty() : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestDisbandParty();
         }
      }
      
      public function onGenderChanged(param1:String, param2:int) : void
      {
      }
      
      public function PK_killCdAndStart(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_killCdAndStart(param1,param2);
         }
      }
      
      public function requestCharacterList(param1:int, param2:int) : void
      {
         if(this.loginClient)
         {
            this.loginClient.loginProcessor.requestCharacterList(param1,param2);
         }
      }
      
      public function requestBaoXiang_getItem(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.baoxiangProcessor.requestBaoXiang_getItem(param1,param2);
         }
      }
      
      public function onWarBag_updateInventory(param1:ItemList) : void
      {
         KuaFuManager.getInstance().onWarBag_updateInventory(param1);
      }
      
      public function onStartedQuestList(param1:Array) : void
      {
         _logger.debug("questStatusInfoList = {0}",ObjectUtil.toString(param1));
         QuestDataManager.getInstance().onStartedQuestList(param1);
      }
      
      public function requestPaiHangSearch(param1:int, param2:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.paihangProcessor.requestPaiHangSearch(param1,param2);
         }
      }
      
      public function Tutor_requestFetchItem() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestFetchItem();
         }
      }
      
      public function requestSecondLevelPassword_sendContactInfo(param1:String, param2:String, param3:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.sendContactInfo(param1,param2,param3);
         }
      }
      
      public function onHeroEnterInfo(param1:int, param2:Array) : void
      {
         API.ui.content.showEliteCopyWindow(param1,param2);
      }
      
      public function requestMinxin_update() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_updateStatus();
         }
      }
      
      public function requestHeroEnter(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.heroProcessor.requestHeroEnter(param1);
         }
      }
      
      public function onLingEquipKaiGuangResult(param1:int) : void
      {
         LingQiManager.getInstance().onLingEquipKaiGuangResult(param1);
      }
      
      public function onAddMessengerPlayer(param1:int, param2:CharacterLook, param3:int, param4:String, param5:int) : void
      {
      }
      
      public function onBuddyEntryUpdate(param1:BuddyEntry) : void
      {
      }
      
      public function requestXiuXing_clearCooldown() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestXiuXing_clearCooldown();
         }
      }
      
      public function onShowQuestCompletion(param1:int) : void
      {
         _logger.debug("onShowQuestCompletion, questId = {0}",param1);
         QuestDataManager.getInstance().showOverQuest(param1);
      }
      
      public function onMinxinLuckyFactor(param1:int) : void
      {
         HuSongQuestManager.getInstance().receiveFanPaiResult(param1);
      }
      
      public function requestExitMessenger() : void
      {
         if(this.channelClient)
         {
            this.channelClient.messengerProcessor.requestExitMessenger();
         }
      }
      
      public function onCopy_visitHistory(param1:Array, param2:int) : void
      {
         API.ui.content.showCopyWindow();
         if(API.ui.content.coypWindow)
         {
            API.ui.content.coypWindow.setData(param1,param2);
         }
      }
      
      private function checkValue(param1:Object) : Boolean
      {
         var _loc2_:* = undefined;
         for(var _loc3_ in param1.activities)
         {
            _loc2_ = _loc3_;
            _loc3_;
            if(param1.activities[_loc2_])
            {
               return true;
            }
         }
         return false;
      }
      
      public function onMovePlayer(param1:MovePlayerInfo) : void
      {
         var _loc2_:int = param1.characterId;
         var _loc3_:MovementList = param1.movements;
         var _loc4_:Character = API.characterHandler.characters[_loc2_];
         if(_loc4_)
         {
            (_loc4_.controller as CommandController).addMovements(_loc3_);
         }
      }
      
      public function onBanghuiShowInfo(param1:Object) : void
      {
         API.characterHandler.onBanghuiShowInfo(param1);
      }
      
      public function requestBanghuiChangeMemberNick(param1:int, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeMemberNick(param1,param2);
         }
      }
      
      public function requestRecoverEquip(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestRecoverEquip(param1);
         }
      }
      
      public function requestAddPlayerShopItem(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function Friend_requestDeleteFriend(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestDeleteFriend(param1);
         }
      }
      
      public function onFriend_receiveMarryList(param1:Array) : void
      {
         MarryTableManager.getInstance().receiveMarryList(param1);
      }
      
      public function onSword_updateStatus(param1:int, param2:int) : void
      {
      }
      
      public function requestXiuXing_answerQuestion(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestXiuXing_answerQuestion(param1);
         }
      }
      
      public function onCharFlowerInfo(param1:FlowerCharInfo) : void
      {
         MarryTableManager.getInstance().receiveRefreshFlowerWindow(param1);
      }
      
      public function requestDeclineInviteToMessenger(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.messengerProcessor.requestDeclineInviteToMessenger(param1);
         }
      }
      
      public function onJoinMessenger(param1:int) : void
      {
      }
      
      public function requestQueryActivation(param1:int) : void
      {
         if(this.loginClient)
         {
            this.loginClient.loginProcessor.requestQueryActivation(param1);
         }
      }
      
      public function requestBanghuiChangeAutoAcceptMember(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeAutoAcceptMember(param1);
         }
      }
      
      public function onTutor_removeTutor(param1:Object) : void
      {
      }
      
      public function onTutor_updateTutorDataSelf(param1:Object) : void
      {
         ShituListManage.getIntance().expAndFameData = param1;
      }
      
      public function requestCard_gain(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.cardProcessor.requestCard_gain(param1,param2);
         }
      }
      
      public function onVisitedMaps(param1:Int32List) : void
      {
         API.dataCenter.worldMapOpen = param1;
         var _loc2_:Object = ImgUtil.getWorldMapObject();
         API.ui.content.showWorldMap();
      }
      
      public function requestSpirit_lightSpecial(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_lightSpecial(param1);
         }
      }
      
      public function requestCopy_finishEscort() : void
      {
         if(this.channelClient)
         {
            this.channelClient.copyProcessor.requestCopy_finishEscort();
         }
      }
      
      public function requestSetTradePet(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestSetTradePet(param1,param2);
         }
      }
      
      public function onOpenPvp_removeDefencePlayer(param1:int) : void
      {
         PVPHandler.getInstance().removeEnemy(param1);
      }
      
      public function onChengJiu_searchList(param1:int, param2:int, param3:int, param4:Array) : void
      {
         if(API.ui.content.efforDesignationWindow)
         {
            API.ui.content.efforDesignationWindow.setData(param1,param2,param3,param4);
         }
      }
      
      public function onGeneratedCharName(param1:String) : void
      {
      }
      
      public function requestNPCMoreTalk(param1:NPCTalkCommand) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcTalkProcessor.requestNPCMoreTalk(param1);
         }
      }
      
      public function onMonsterCarnivalSummon(param1:int, param2:int, param3:String) : void
      {
         _logger.debug("onMonsterCarnivalSummon tab = {0}, number = {1}, name = {2}",param1,param2,param3);
      }
      
      public function onShowCocoNutsBindGain(param1:GainInfo) : void
      {
      }
      
      public function onExchange_searchList(param1:Array) : void
      {
      }
      
      public function requestExitPlayerShop() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestExitPlayerShop();
         }
      }
      
      public function requestNPCMoreTalkEx(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcTalkProcessor.requestNPCMoreTalkEx(param1,param2);
         }
      }
      
      public function onFriend_receiveAddMarryTable(param1:Array) : void
      {
         MarryTableManager.getInstance().receiveAddMarryTable(param1);
      }
      
      public function onTradeCashSet(param1:int, param2:int) : void
      {
         if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.setYuanbao(param2,param1);
         }
      }
      
      public function Tutor_requestFetchExp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestFetchExp();
         }
      }
      
      public function onReactorDestroy(param1:ReactorInfo) : void
      {
      }
      
      public function onSysBuff_showBuff(param1:SystemBuffStat) : void
      {
         SkillHandler.getInstance().addSysBuff(param1);
      }
      
      public function onMonsterCarnivalObtainedCp(param1:int, param2:int) : void
      {
         _logger.debug("onMonsterCarnivalObtainedCp currCp = {0}, totalCp = {1}",param1,param2);
      }
      
      public function requestLeaveWar3V3() : void
      {
         if(this.channelClient)
         {
            this.channelClient.war3V3StaticsEndWarProcessor.requestLeaveWar3V3();
         }
      }
      
      public function requestPetEffect(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetEffect(param1,param2);
         }
      }
      
      public function requestCashShopGift(param1:int, param2:String, param3:String) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestWashPlusValue(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestWashPlusValue(param1,param2);
         }
      }
      
      public function Tutor_requestLeaveTutor() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestLeaveTutor();
         }
      }
      
      public function onBanghuiCreateResult(param1:Object) : void
      {
         FamillyManager.getInstance().onBanghuiCreateResult(param1);
      }
      
      public function onMuyeBattle_selfStatic(param1:int, param2:int, param3:int) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_selfStatic(param1,param2,param3);
      }
      
      public function onChujieHuodong_multigainCardSubmitResult(param1:int) : void
      {
      }
      
      public function onYueLi_updateStatus(param1:Object) : void
      {
         UIConfig.yuelishenfu_status = param1;
         UIConfig.yuelishenfu_status_yueli = param1.yueli;
         if(API.ui.content.charactorInfoPane)
         {
            API.ui.content.charactorInfoPane.updateYuelishenfuVisible();
         }
         if(API.ui.content.smallMapWindow)
         {
            API.ui.content.smallMapWindow.updateYuelishenfuVisible();
            API.ui.content.smallMapWindow.updateYuelishenfuData(param1.count - param1.index);
         }
         if(param1.loginFlag != 2)
         {
            if(param1.loginFlag != 1)
            {
               API.ui.content.showYueliShenfuWindow(param1);
            }
            if(param1.count == param1.index && Boolean(API.ui.content.yuelishenfuWindow))
            {
               API.ui.content.yuelishenfuWindow.onCloseBtnClick(null);
            }
         }
      }
      
      public function onPetUpdateName(param1:int, param2:Number, param3:String) : void
      {
         API.petHandler.onPetUpdateName(param1,param2,param3);
      }
      
      public function requestTakeOffEquip(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestTakeOffEquip(param1,param2);
         }
      }
      
      public function onUpdateQuestItemUses(param1:int, param2:Array) : void
      {
      }
      
      public function onShowPortalPanel(param1:int, param2:String) : void
      {
         API.ui.onShowPortalPanel(param1,param2);
      }
      
      public function onSecondLevelPassword_isFirstTimeResult(param1:int) : void
      {
         TwoPasswordManager.isSetPasswordType = param1;
         API.ui.content.reverseDisplay(UIConfig.TWOPASSWORD_SAY_WINDOW);
         if(API.ui.content.twoPasswordSayWindow)
         {
            API.ui.content.twoPasswordSayWindow.updateView();
         }
      }
      
      public function onTutor_gainItem(param1:Object) : void
      {
      }
      
      public function on_muyevsxiao_countdown(param1:int) : void
      {
         API.player.player_showCopyEnterClock(0,param1,false,LangUtilCore.get("ENDING_LINGDANG_DAOJISHI"));
      }
      
      public function onGiveFameErrorResponseNotThisMonth() : void
      {
      }
      
      public function requestItemSplit(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestItemSplit(param1,param2);
         }
      }
      
      public function onBagInfo(param1:ItemList) : void
      {
         API.dataCenter.initCommonItems(param1);
         UIConfig._isDataItemWindow = true;
         if(Boolean(API.ui.content.itemFrame) && Boolean(API.ui.content.itemFrame.parent))
         {
            API.ui.content.itemFrame.setData();
         }
      }
      
      public function onGiveBuff(param1:CocoBuffStatList) : void
      {
         API.skillHandler.applyBuff(param1);
      }
      
      public function requestForgeAdditive(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestForgeAdditive(param1);
         }
      }
      
      public function requestQuestReqLevelDecrease(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestQuestReqLevelDecrease(param1);
         }
      }
      
      public function onBuddyRecentListUpdate(param1:BuddyEntryList) : void
      {
      }
      
      public function onEventStatusList(param1:Array) : void
      {
      }
      
      public function onBanghuiLeaveMember(param1:Object) : void
      {
         FamillyManager.getInstance().exitFamillyResult(param1);
      }
      
      public function requestWarPanel_warServerList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_warServerList();
         }
      }
      
      public function onUpdateQuestMobKills(param1:int, param2:MobKillInfoList) : void
      {
      }
      
      public function onRemoveMessengerPlayer(param1:int) : void
      {
      }
      
      public function requestEnlargeInventoryWithItem(param1:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestMuyeBattle_enter() : void
      {
         if(this.channelClient)
         {
            this.channelClient.muyeBattleProcessor.requestEnter();
         }
      }
      
      public function requestAttackOut(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestAttackOut(param1);
         }
      }
      
      public function onTradeItemAdd(param1:int, param2:IItem) : void
      {
         if(param1 == 0)
         {
            if(API.ui.content.tradeWindow)
            {
               API.ui.content.tradeWindow.setMyItemData(ItemFactory.IItem2ItemData(param2));
            }
         }
         else if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.setOtherItemData(ItemFactory.IItem2ItemData(param2));
         }
      }
      
      public function onPk_showPaiHangPrize(param1:int, param2:int) : void
      {
         PvpManager.getInstance().onPk_showPaiHangPrize(param1,param2);
      }
      
      public function requestSpecialMove(param1:SkillInfo, param2:Point, param3:Array = null, param4:int = 0) : void
      {
         var _loc5_:MagnetMonster = null;
         if(this.channelClient)
         {
            if(param3)
            {
               for each(_loc5_ in param3)
               {
                  API.monsterHandler.placeAggroAtPlayer(_loc5_.mobid);
                  API.monsterHandler.invalidPosition(_loc5_.mobid);
               }
            }
            this.channelClient.allInOneProcessor.requestSpecialMove(param1,param2,param3,param4);
         }
      }
      
      public function onSkillCooldownCancel(param1:int) : void
      {
         SkillHandler.getInstance().cancelSkillCooltime(param1);
      }
      
      public function requestDistributeAp(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestDistributeAp(param1,param2,param3,param4);
         }
      }
      
      public function onFacialExpression(param1:int, param2:int) : void
      {
      }
      
      public function onTradePetAdd(param1:int, param2:CocoPet) : void
      {
         if(param1 == 0)
         {
            if(API.ui.content.tradeWindow)
            {
               API.ui.content.tradeWindow.setMyPetData(param2);
            }
         }
         else if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.setOtherPetData(param2);
         }
         TraceUtil.debugTrace("添加宠物");
      }
      
      public function requestReomveTradeItem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestReomveTradeItem(param1);
         }
      }
      
      public function onSpirit_pickedList(param1:Array) : void
      {
         YiZhiManager.getInstance().onSpirit_pickedList(param1);
      }
      
      public function onCanStartQuestList(param1:Int32List) : void
      {
         QuestDataManager.getInstance().onCanStartQuestList(param1);
      }
      
      public function requestStrengthKunChong(param1:int, param2:Boolean, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestStrengthKunChong(param1,param2,param3);
         }
      }
      
      public function onCashShopOpen() : void
      {
      }
      
      public function requestMoveItem(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.inventoryProcessor.requestMoveItem(param1,param2,param3);
         }
      }
      
      public function requestExpel(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestExpel(param1);
         }
      }
      
      public function requestWashBorn(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestWashBorn(param1);
         }
      }
      
      public function onShowExpGain(param1:GainInfo) : void
      {
      }
      
      public function onSpawnPlayerMonster(param1:PlayerMonsterSpawnInfo) : void
      {
         API.world.monsterHandler.addPlayerMonster(param1);
      }
      
      public function onReturnActivityManyFriendGiftUpdateStatus(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Array) : void
      {
         OldPlayerActivityManager.getInstance().onReturnActivityManyFriendGiftUpdateStatus(param1,param2,param3,param4,param5,param6);
      }
      
      public function onPetChat(param1:PetChatInfo) : void
      {
      }
      
      public function requestBanghuiApply(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestApply(param1);
         }
      }
      
      public function on_muyevsxiao_prizePopup(param1:int, param2:int) : void
      {
         PvpManager.getInstance().on_muyevsxiao_prizePopup(param1,param2);
      }
      
      public function on_showJinShuState(param1:int, param2:int) : void
      {
         MuVsXiaoHandler.getInstance().setJinshuEffect(param1,param2,true);
      }
      
      public function requestAddFame(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestAddFame(param1);
         }
      }
      
      public function onMinxinKillPlayer(param1:int, param2:int, param3:String, param4:String, param5:int) : void
      {
         HuSongQuestManager.getInstance().daJieChengGong(param1,param2,param3,param4,param5);
      }
      
      public function Tutor_requestGiveItem() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestGiveItem();
         }
      }
      
      public function requestZhenqidanExtract(param1:Object) : void
      {
         if(this.channelClient)
         {
            this.channelClient.itemEffectProcessor.requestZhenqidanExtract(param1);
         }
      }
      
      public function requestBanghuiExpel(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestExpel(param1);
         }
      }
      
      public function onAnQi_damageInfo(param1:AnQiDamageInfo) : void
      {
         AttackHandler.getInstance().addSLJAttack(param1);
      }
      
      public function requestGeneralChat(param1:String, param2:* = null) : void
      {
         var _loc3_:ChatMessage = null;
         if(this.channelClient)
         {
            _loc3_ = new ChatMessage(ChatMessageType.GENERAL,param1,"",param2);
            this.channelClient.chatProcessor.requestChatMessage(_loc3_);
         }
      }
      
      public function onWar3V3_statics_during(param1:War3V3Statics) : void
      {
         KuaFuManager.getInstance().onWar3V3_statics_during(param1);
      }
      
      public function onGetInventoryFull(param1:int) : void
      {
         ItemManager.getInstance().getInventoryFull(param1);
      }
      
      public function onUpdateLevelupGift(param1:int) : void
      {
         UIConfig.prizeUpdateLevelupGiftStateIndex = param1;
      }
      
      public function onAddInventorySlot(param1:AddInventorySlotInfo) : void
      {
         ItemManager.getInstance().addInventorySlot(param1);
      }
      
      public function onZhongQiuHuodongGetPrizeResult(param1:int) : void
      {
         API.ui.content.guoqinglibaoWindow.removeTfBtn();
      }
      
      public function requestSongHongBaoCount(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestSongHongBaoCount(param1,param2);
         }
      }
      
      public function onWarFlag_destory(param1:int, param2:int) : void
      {
         BgFlagHandler.getInstance().removeFlag(param1);
      }
      
      public function requestReviveToReturnMap() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestReviveToReturnMap();
         }
      }
      
      private function __reactor_request__() : void
      {
      }
      
      public function requestFudaiOpen(param1:int = -1) : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestFudaiOpen(param1);
         }
      }
      
      public function requestGainWaSaiJingHua() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainWaSaiJingHua();
         }
      }
      
      public function onSecondLevelPassword_Questions(param1:String, param2:String, param3:int) : void
      {
         TwoPasswordManager.problem1 = param1;
         TwoPasswordManager.problem2 = param2;
         TwoPasswordManager.deleteCount = param3;
         API.ui.content.reverseDisplay(UIConfig.SETPASSWORD_PANE3);
         if(API.ui.content.setPasswordPane3)
         {
            API.ui.content.setPasswordPane3.updateView(TwoPasswordManager.setPasswordPane3_Type3);
         }
      }
      
      public function requestWarPanel_action_gainChampionAward() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_action_gainChampionAward();
         }
      }
      
      public function requestBuyPlayerShopItem(param1:int, param2:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestChunjieHuodong_requestGetKillDaSheWanPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestGetKillDaSheWanPrize();
         }
      }
      
      public function onFlag_updateWarStartTime(param1:int) : void
      {
         FlagHandler.getInstance().timeToFlagFighting = param1;
      }
      
      public function onSecondLevelPassword_modifyPasswordResult(param1:int, param2:int) : void
      {
         TwoPasswordManager.updateCount = param2;
         if(Boolean(API.ui.content.updatePasswordWindow) && param1 != 1)
         {
            API.ui.content.updatePasswordWindow.updateView();
         }
         else if(Boolean(API.ui.content.updatePasswordWindow) && param1 == 1)
         {
            API.ui.content.updatePasswordWindow.onCloseBtnClick(null);
         }
      }
      
      public function onMuyeBattle_updateFamePoint(param1:int) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_updateFamePoint(param1);
      }
      
      public function requestTargetMonsterInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTargetMonsterInfo(param1);
         }
      }
      
      public function requestStartEventLoop(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getEventProcessor().requestStartEventLoop(param1,param2);
         }
      }
      
      public function requestMergeJade(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestMergeJade(param1);
         }
      }
      
      public function requestRemoveBuddy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.requestRemoveBuddy(param1);
         }
      }
      
      private function canTransferPlayer() : Boolean
      {
         if(API.attackHandler.isBossFighting())
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("WORLD_AS_NOTICE_4"),API.attackHandler.getBossFightingTimeRemain()));
            return false;
         }
         if(HuSongQuestManager.getInstance().isInHuSong)
         {
            API.ui.addNotice(LangUtil.get("HUSONG_BUNENG_CHUANSONG"));
         }
         return !HuSongQuestManager.getInstance().isInHuSong;
      }
      
      public function PK_requestAddPkCount() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_requestAddPkCount();
         }
      }
      
      public function requestGainWeeklyGift(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainWeeklyGift(param1);
            this.requestQueryWeeklyGift();
         }
      }
      
      public function onSpawnPet(param1:PetSpawnInfo) : void
      {
         var _loc2_:PetWindow = null;
         _logger.debug("onSpawnPet showPetInfo = {0}",ObjectUtil.toString(param1));
         PetDataManage.getInstance().setShow(param1.petUniqueId,CocoPet.STATUS_ATTACK,param1.slot);
         API.world.petHandler.addPet(param1);
         if(param1.charId == API.dataCenter.playerId)
         {
            _loc2_ = API.ui.content.petWindow;
            if(_loc2_)
            {
               _loc2_.updateCurPet(param1.petUniqueId);
            }
            API.ui.content.menuPane.setPetSkill(PetDataManage.getInstance().getPetActiveSkills(param1.petUniqueId));
            if(API.ui.content.guajiWindow)
            {
               API.ui.content.guajiWindow.update();
            }
         }
      }
      
      public function requestHuoyuedu_requestGetGain() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huoyueduProcessor.requestGetGain();
         }
      }
      
      public function onJieYin_showBuffEffect(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int) : void
      {
         JieYinManager.getInstance().onJieYin_showBuffEffect(param1,param2,param3,param4,param5,param6);
      }
      
      public function requestBanghuiCheckBanghuiName(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestCheckBanghuiName(param1);
         }
      }
      
      public function onMultiChatForBuddy(param1:String, param2:String, param3:*) : void
      {
         var _loc4_:ChatTextInfo = new ChatTextInfo();
         _loc4_.charIdFrom = API.dataCenter.friendListData.getIDfromName(param1);
         _loc4_.text = param2;
         _loc4_.tag = param3;
         FriendChatManage.getInstance().addMsg(_loc4_);
      }
      
      public function onPartyLeave(param1:int, param2:String, param3:PartyStatus) : void
      {
         RelationShipHandler.getInstance().onPartyLeave(param1,param2,param3);
      }
      
      public function onChengJiu_hideTitle(param1:int) : void
      {
         CharacterHandler.getInstance().hideChengjiuTitle(param1);
      }
      
      public function onUpdateInventory(param1:Array) : void
      {
         var _loc2_:ItemList = API.dataCenter.updateInventoryNewItemList(param1);
         API.dataCenter.initCommonItems(_loc2_);
         if(API.ui.content.itemFrame.parent)
         {
            API.ui.content.itemFrame.updateData();
         }
         EquipManager.getInstance().onItemDataChanged();
      }
      
      public function requestHotGoods(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestHotGoods(param1,param2);
         }
      }
      
      public function onHuodong_todayMobs(param1:Array) : void
      {
         API.monsterHandler.todayMob(param1);
      }
      
      public function onPlayerShopVisitorLeave(param1:int) : void
      {
         _logger.debug("onPlayerShopVisitorLeave = {0}",param1);
      }
      
      public function onPartyChangeLeader(param1:int, param2:int) : void
      {
         RelationShipHandler.getInstance().onPartyChangeLeader(param1,param2);
      }
      
      private function __skill_request() : void
      {
      }
      
      public function onStorageClearItem(param1:int) : void
      {
         API.dataCenter.removeStorageItme(param1);
         if(API.ui.content.storageWindow)
         {
            API.ui.content.storageWindow.clearSlot(param1);
         }
      }
      
      public function requestTakeDamage(param1:TakeDamageInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTakeDamage(param1);
         }
      }
      
      public function requestCard_commitItems(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.cardProcessor.requestCard_commitItems(param1,param2);
         }
      }
      
      public function onBuddyChannelUpdate(param1:int, param2:int) : void
      {
      }
      
      public function requestRewashAp(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestRewashAp(param1,param2,param3,param4);
         }
      }
      
      public function onRouQuan_foreignStatus(param1:int, param2:int) : void
      {
         RouQuanManager.getInstance().onRouQuan_foreignStatus(param1,param2);
      }
      
      public function onDoubleHealDeny(param1:int) : void
      {
      }
      
      public function onBuddyListRequestAdd(param1:BuddyEntry) : void
      {
      }
      
      private function __heal_response__() : void
      {
      }
      
      public function requestUnequipItem(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.inventoryProcessor.requestUnequipItem(param1,param2);
         }
      }
      
      public function requestStorageMove(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestStorageMove(param1,param2);
         }
      }
      
      public function onConnectionLost() : void
      {
         if(this.loginClient)
         {
            this.loginClient = null;
         }
         else if(this.channelClient)
         {
            this.channelClient = null;
         }
         if(!this.nowChangingChannel)
         {
            API.world.handleConnectLost();
         }
      }
      
      public function requestLabaMessage(param1:String, param2:String, param3:* = null) : void
      {
         var _loc4_:ChatMessage = null;
         if(this.channelClient)
         {
            _loc4_ = new ChatMessage(ChatMessageType.LABA,param2,param1,param3);
            this.channelClient.chatProcessor.requestChatMessage(_loc4_);
         }
      }
      
      public function requestDamageReactor(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.reactorProcessor.requestDamageReactor(param1,param2,param3);
         }
      }
      
      public function requestJiQingManManInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestJiQingManManInfo();
         }
      }
      
      public function requestCashShopBuy(param1:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      private function __pet_response__() : void
      {
      }
      
      public function onFriend_removeFriendEntry(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_removeFriendEntry(param1);
      }
      
      public function onWar3V3_registerResult(param1:int) : void
      {
      }
      
      public function Friend_requestFindEnemy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestFindEnemy(param1);
         }
      }
      
      public function onTradeCocoNutsSet(param1:int, param2:int) : void
      {
         if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.setCoin(param2,param1);
         }
      }
      
      public function requestCheatReportMessage(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCheatReportMessage(param1);
         }
      }
      
      public function requestSpirit_sellAll() : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_sellAll();
         }
      }
      
      public function requestShowCashShop(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestShowCashShop(param1);
         }
      }
      
      public function requestBanghuiAcceptInvitation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestAcceptInvitation(param1);
         }
      }
      
      public function onSpirit_updateInventoryLimit(param1:int, param2:int) : void
      {
         YiZhiManager.getInstance().onSpirit_updateInventoryLimit(param1,param2);
      }
      
      public function onUpdateEverydayGift(param1:int, param2:int) : void
      {
         UIConfig.prizeCheckInData = {
            "gained":param1,
            "accumulateDays":param2
         };
         var _loc3_:* = API.ui.content.prizeWindow;
         if(_loc3_)
         {
            _loc3_.onCheckInUpdate(param1,param2);
         }
      }
      
      public function requestStageUpHuiZhang(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestStageUpHuiZhang(param1);
         }
      }
      
      public function onCashSearchGoodList(param1:int, param2:Array) : void
      {
         var _loc3_:* = API.ui.content.cashShopWindow;
         if(_loc3_)
         {
            _loc3_.setSearchData(param1,ItemFactory.cashItemListToArray(param2));
         }
      }
      
      public function onNPCTalkAcceptDecline(param1:NPCTalkAcceptDecline) : void
      {
      }
      
      public function requestStorageExtend() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestStorageExtend();
         }
      }
      
      public function requestStallBuyItem(param1:int, param2:String, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallBuyItem(param1,param2,param3);
         }
      }
      
      public function requestAuctionOpenPanel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestAuctionOpenPanel();
         }
      }
      
      public function requestAuctionListItem(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestAuctionListItem(param1,param2,param3,param4,param5);
         }
      }
      
      public function requestAuctionBid(param1:int, param2:int, param3:Boolean = false) : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestAuctionBid(param1,param2,param3);
         }
      }
      
      public function requestAuctionClaim(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestAuctionClaim(param1);
         }
      }
      
      public function requestAuctionCancel(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestAuctionCancel(param1);
         }
      }
      
      public function onSecondLevelPassword_contactResult(param1:int) : void
      {
         API.ui.content.reverseDisplay(UIConfig.SETPASSWORD_PANE3);
      }
      
      public function onReceiveAddFame(param1:String) : void
      {
      }
      
      public function PK_requestStartPk(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_requestStartPk(param1,param2);
         }
      }
      
      public function onBanghuiInfo(param1:Object) : void
      {
         var _loc2_:* = undefined;
         if(param1)
         {
            API.dataCenter.guildName = param1.name;
            API.dataCenter.guildId = param1.id;
            _loc2_ = API.ui.content.charWindow;
            if(_loc2_)
            {
               _loc2_.setFamilyName(param1.name);
            }
         }
         FamillyManager.getInstance().updateMyFamillyInfo(param1);
      }
      
      public function onCashUpdtCategoryCapacity(param1:int) : void
      {
         API.dataCenter.resetItemFrameSlotNum(param1);
         if(API.ui.content.itemFrame.parent)
         {
            API.ui.content.itemFrame.addSlotsCount(param1);
         }
      }
      
      public function onChooseGender(param1:String) : void
      {
      }
      
      public function onFriend_addFriendApply(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_addFriendApply(param1);
      }
      
      private function __lianzhan_response__() : void
      {
      }
      
      public function on_muyevsxiao_warfieldStat(param1:int) : void
      {
         API.ui.content.on_muyevsxiao_warfieldStat(param1);
      }
      
      public function onMinxinAskHelp(param1:int, param2:String) : void
      {
         HuSongQuestManager.getInstance().receiveFamillyHelp(param1,param2);
      }
      
      public function onShowFameGain(param1:GainInfo) : void
      {
      }
      
      public function requestStallSearch(param1:int, param2:String, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallSearch(param1,param2,param3,param4);
         }
      }
      
      public function onOpenPvp_stopHangProtected(param1:int) : void
      {
         PVPHandler.getInstance().removeGuajiProtection(param1);
      }
      
      public function requestQueryParyInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestQueryParyInfo(param1);
         }
      }
      
      public function onSecondLevelPassword_QAResult(param1:int) : void
      {
         if(param1 == 1)
         {
            API.ui.content.setPasswordPane3.updateView(TwoPasswordManager.setPasswordPane3_Type2);
         }
      }
      
      public function requestUserBalanceQuery() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestUserBalanceQuery();
         }
      }
      
      public function Friend_requestDeleteMsg(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestDeleteMsg(param1);
         }
      }
      
      public function requestReomveTradePet(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestReomveTradePet(param1);
         }
      }
      
      public function onEquipPickup(param1:int, param2:Number) : void
      {
         var _loc4_:ItemData = null;
         var _loc3_:IItem = API.dataCenter.getItemByUniqueId(param2);
         if(_loc3_)
         {
            _loc4_ = ItemFactory.IItem2ItemData(_loc3_);
            TraceUtil.debugTrace("捡起装备啦=================================================");
            API.ui.content.checkGetEquipTip(_loc4_);
         }
      }
      
      public function onRangedAttack(param1:AttackInfo, param2:int, param3:int) : void
      {
      }
      
      public function onEquipStatChanged(param1:EquipStatInfo) : void
      {
      }
      
      private function __event_request__() : void
      {
      }
      
      public function onSpawnPlayerShop(param1:int, param2:int, param3:String, param4:int, param5:Boolean) : void
      {
         _logger.debug("onSpawnPlayerShop, charId = {0}, shopid = {1}",param1,param2);
      }
      
      public function requestDoubleHealDeny(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.healProcessor.requestDoubleHealDeny(param1);
         }
      }
      
      public function onFangChenmiOnlineSec(param1:int) : void
      {
         ChengMiSystemManager.getInstance().onFangChenmiOnlineSec(param1);
      }
      
      public function onStorageUpdate(param1:int, param2:Number, param3:Array) : void
      {
         API.dataCenter.storageSlots = param1;
         API.dataCenter.storageNuts = param2;
         var _loc4_:ItemList = API.dataCenter.storageUpdateNewItemList(param3);
         API.dataCenter.storageItemArray = _loc4_;
         if(API.ui.content.storageWindow)
         {
            API.ui.content.storageWindow.updateData();
         }
      }
      
      public function onWarWorldCup_countDown(param1:int) : void
      {
         PvpManager.getInstance().onPk_showZhongRenBattleCountDown(param1);
      }
      
      public function onTmpSkillChange(param1:Array) : void
      {
         DataCenter.getInstance().setAddedSkillLevelList(param1);
      }
      
      public function requestNpcShopSellAllNormalEquips(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestNpcShopSellAllNormalEquips(param1,param2);
         }
      }
      
      public function onPartyPortal(param1:int, param2:int, param3:Point) : void
      {
      }
      
      public function onGiveForeignBuff(param1:int, param2:CocoBuffStatList, param3:int) : void
      {
         API.skillHandler.applyOtherPlayerBuff(param1,param2);
      }
      
      public function onSword_updateZhuFu(param1:int) : void
      {
      }
      
      public function onChannelChat(param1:ChannelChatInfo) : void
      {
         if(API.dataCenter.isBlocked(param1.charId))
         {
            return;
         }
         API.ui.content.chatPane.addChatText(param1.text,param1.charName,param1.charId == API.world.player.objectId,param1.tag);
         var _loc2_:Character = CharacterHandler.getInstance().getCharacter(param1.charId);
         if(_loc2_)
         {
            _loc2_.speakWords(param1.text);
         }
      }
      
      public function reqeustUnbanBuddy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.requestUnbanBuddy(param1);
         }
      }
      
      public function onFriend_receiveTaWhenLogin(param1:Object) : void
      {
         var _loc2_:Object = null;
         DataCenter.getInstance().spouseId = param1.charId;
         DataCenter.getInstance().addCoupleSkills(param1.item);
         WeddingWindowController.getInstance().isWedding = param1.charId <= 0 ? false : true;
         _loc2_ = {
            "charId":param1.charId,
            "name":param1.name,
            "face":0,
            "job":param1.job,
            "hunjieId":param1.item
         };
         WeddingWindowController.getInstance().Data = _loc2_;
      }
      
      public function onChargeUrlParams(param1:Object) : void
      {
         Config.CZObj = param1;
         Config.gotoCZNow();
         if(API.ui.content.smallMapWindow)
         {
            API.ui.content.smallMapWindow.createCzButton();
         }
      }
      
      public function onChatText(param1:ChatTextInfo) : void
      {
         if(API.dataCenter.isBlocked(param1.charIdFrom))
         {
            return;
         }
         API.ui.content.chatPane.addNNeapChatText(param1.text,CharacterHandler.getInstance().getCharacterName(param1.charIdFrom),param1.charIdFrom == API.world.player.objectId,param1.tag);
         var _loc2_:Character = CharacterHandler.getInstance().getCharacter(param1.charIdFrom);
         if(_loc2_)
         {
            _loc2_.speakWords(param1.text);
         }
      }
      
      public function onFriend_chatWithFriend(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_chatWithFriend(param1);
      }
      
      public function onMultiChatForAlliance(param1:String, param2:String, param3:*) : void
      {
      }
      
      public function onBossEnvInfo(param1:BossEnvInfo) : void
      {
      }
      
      public function requestCreateTrade() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestCreateTrade();
         }
      }
      
      public function onTradeChat(param1:int, param2:String, param3:String, param4:*) : void
      {
         var _loc5_:String = param2.concat(":",param3);
      }
      
      public function requestSpecialStageUp(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestSpecialStageUp(param1);
         }
      }
      
      public function onDropInventoryItem(param1:DropInventoryItemInfo) : void
      {
         ItemManager.getInstance().dropInventoryItem(param1);
      }
      
      public function onCopy_startSingleMode(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         if(API.ui.content.coypWindow)
         {
            API.ui.content.coypWindow.onCloseBtnClick(null);
         }
         if(param1 == 9)
         {
            API.ui.content.showXiuLianWindow();
         }
         else
         {
            API.ui.content.startSingleMode(param1,param4,param5,param2,param3);
         }
      }
      
      public function onOpenPvp_stopProtected(param1:int) : void
      {
         PVPHandler.getInstance().removePlayerProtection(param1);
      }
      
      public function onOpenPvp_startProtected(param1:int, param2:String, param3:int, param4:int) : void
      {
         PVPHandler.getInstance().addPlayerProtection(param1,param2,param3,param4);
      }
      
      public function requestTakeOutOfStorage(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestTakeOutOfStorage(param1,param2);
         }
      }
      
      public function onLocalPk_shutDown(param1:int) : void
      {
         trace("大点了");
         JueDouManager.getInstance().onLocalPk_shutDown(param1);
      }
      
      public function onMonsterCarnivalDied(param1:int, param2:String, param3:int) : void
      {
         _logger.debug("onMonsterCarnivalDied team = {0}, name = {1}, lostCp = {2}",param1,param2,param3);
      }
      
      public function requestForfeitEventLoop(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getEventProcessor().requestForfeitEventLoop(param1,param2);
         }
      }
      
      public function onTutor_refuseTutor(param1:Object) : void
      {
      }
      
      public function onBanghuiContriValue(param1:Object) : void
      {
         FamillyManager.getInstance().onUpdateGongXianLeafValue(param1);
      }
      
      public function onCzHuodong_updateData(param1:Object) : void
      {
         ImgManager.getInstance().data[ImgType.CzHuodong] = param1;
         if(API.ui.content.prizeWindow)
         {
            API.ui.content.prizeWindow.onCzHuodong_updateData(param1);
         }
      }
      
      public function onBanghuiContriResult(param1:Object) : void
      {
         FamillyManager.getInstance().onGongXianLingPaiResult(param1);
      }
      
      public function requestRegisterPk() : void
      {
         if(this.channelClient)
         {
            this.channelClient.localPkProcessor.requestRegisterPk();
         }
      }
      
      public function onDropInventoryItemUpdate(param1:DropInventoryItemUpdateInfo) : void
      {
         ItemManager.getInstance().dropInventoryItemUpdate(param1);
      }
      
      public function requestSecondLevelPassword_addPasswordFirstTime(param1:String, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.addPasswordFirstTime(param1,param2);
         }
      }
      
      public function requestCopy_gainPrize(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.copyProcessor.requestCopy_gainPrize(param1);
         }
      }
      
      public function onSpawnMist(param1:MistSpawnInfo) : void
      {
      }
      
      public function onMinxinInvicible(param1:int) : void
      {
         HuSongQuestManager.getInstance().addBuff(param1);
      }
      
      public function requestRemovePlayerShopItem(param1:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestMultiChatForBuddy(param1:Int32List, param2:String, param3:* = null) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMultiChatForBuddy(param1,param2,param3);
         }
      }
      
      public function onXianFa_updateStatus(param1:Object) : void
      {
         UIConfig.xianfa_status = param1;
         API.ui.content.showXianfaWindow(param1);
      }
      
      public function requestCanJuanHeCheng(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCanJuanHeCheng(param1,param2);
         }
      }
      
      public function requestOnekeySellEquips(param1:int, param2:int, param3:int, param4:int = 1) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestNpcShopOnekeySellEquips(param1,param2,param3,param4);
         }
      }
      
      public function requestAutoSellConfig(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestAutoSellConfig(param1,param2,param3,param4);
         }
      }
      
      public function requestNews() : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestNews();
         }
      }
      
      public function requestEffectSwitch(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.requestEffectSwitch(param1,param2);
         }
      }
      
      public function onShowMagnet(param1:int, param2:int) : void
      {
      }
      
      public function onCreatePortal(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Point) : void
      {
         API.map.addPortal(param1,param2,param3,param4,param5,param6);
      }
      
      public function requestSpirit_gainFromNpc(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_gainFromNpc(param1);
         }
      }
      
      public function onEquipedKunChong(param1:ItemList) : void
      {
         KunChongManager.getInstance().onRecieveKunChongList(param1);
      }
      
      public function requestSearchStat() : void
      {
         if(this.channelClient)
         {
            this.channelClient.localPkProcessor.requestSearchStat();
         }
      }
      
      public function requestCatchPet(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestCatchPet(param1);
         }
      }
      
      public function onBanghuiCharOnline(param1:Object) : void
      {
         FamillyManager.getInstance().onMemberOnline(param1);
      }
      
      public function onSysBuff_removeBuff(param1:int) : void
      {
         SkillHandler.getInstance().removeSysBuff(param1);
      }
      
      public function onPvePlayerInfo(param1:PvePlayerInfo) : void
      {
         if(API.ui.content.bailianWindow)
         {
            API.ui.content.bailianWindow.setData(param1);
         }
         YiZhiManager.getInstance().yueLi = param1.point;
         UIConfig.yuelishenfu_status_yueli = param1.point;
         if(API.ui.content.yuelishenfuWindow)
         {
            API.ui.content.yuelishenfuWindow.setCurYueliValue();
         }
      }
      
      public function onBuddyChat(param1:ChatTextInfo) : void
      {
      }
      
      private function __huo_dong__() : void
      {
      }
      
      public function onCharInfo(param1:CharacterFullInfo) : void
      {
         var _loc2_:Array = ItemFactory.createInitEqpedItems(param1.equippedItems);
         var _loc3_:Array = ItemFactory.createInitShenQitems(param1.shenqiItems);
         var _loc4_:Array = ItemFactory.createInitHunjietems(param1.ringItems);
         var _loc5_:Array = ItemFactory.createInitLingQiItems(param1.lingQiItems);
         var _loc6_:Array = ItemFactory.createInitRenJuItems(param1.renJuItems);
         UIConfig.otherCharData = API.dataCenter.getCharacterInfo(param1);
         UIConfig.otherEquipData = _loc2_;
         UIConfig.otherShenqiData = _loc3_;
         UIConfig.otherHunjieData = _loc4_;
         UIConfig.otherLingQiData = _loc5_;
         UIConfig.otherRenJuData = _loc6_;
         var _loc7_:* = API.ui.content;
         if(!_loc7_.otherCharWindow)
         {
            _loc7_.setDOShow(UIConfig.CHAR_OTHER_WINDOW_F,true);
         }
         else
         {
            _loc7_.otherCharWindow.setData(UIConfig.otherCharData);
            _loc7_.otherCharWindow.setEquipData(_loc2_);
            _loc7_.otherCharWindow.setShenqiData(_loc3_);
            _loc7_.otherCharWindow.setHunjieData(_loc4_);
            _loc7_.otherCharWindow.setLingQiData(_loc5_);
            _loc7_.otherCharWindow.setRenJuData(_loc6_);
         }
         if(_loc7_.worldBossWindow && _loc7_.contains(_loc7_.worldBossWindow) && _loc7_.otherCharWindow)
         {
            _loc7_.worldBossWindow.subWindow = _loc7_.otherCharWindow;
            _loc7_.otherCharWindow.parentWindow = _loc7_.worldBossWindow;
            _loc7_.bringMWindowToTop(_loc7_.otherCharWindow);
         }
         var ninjaInvite:* = _loc7_.windowMap[UIConfig.NINJA_3V3_INVITE_WINDOW];
         if(ninjaInvite && _loc7_.contains(ninjaInvite) && _loc7_.otherCharWindow)
         {
            ninjaInvite.subWindow = _loc7_.otherCharWindow;
            _loc7_.otherCharWindow.parentWindow = ninjaInvite;
            _loc7_.bringMWindowToTop(_loc7_.otherCharWindow);
         }
      }
      
      public function onLoginOK() : void
      {
         SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName("Skill_100_skill_1001001_hit_0"),true,true,true);
         SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName("Skill_200_skill_2001001_hit_0"),true,true,true);
         SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName("Skill_300_skill_3001001_hit_0"),true,true,true);
         SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName("Skill_400_skill_4001001_hit_0"),true,true,true);
      }
      
      public function requestQuestActLevelIncrease(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestQuestActLevelIncrease(param1);
         }
      }
      
      public function requestDistributeAutoAp(param1:CocoStatItemList) : void
      {
         var _loc7_:CocoStatItem = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            _loc7_ = param1[_loc6_];
            switch(_loc7_.type)
            {
               case CocoStatType.AP_ATK:
                  _loc2_ = _loc7_.value;
                  break;
               case CocoStatType.AP_DEX:
                  _loc4_ = _loc7_.value;
                  break;
               case CocoStatType.AP_DEF:
                  _loc3_ = _loc7_.value;
                  break;
               case CocoStatType.AP_PHY:
                  _loc5_ = _loc7_.value;
            }
            _loc6_++;
         }
         this.requestDistributeAp(_loc2_,_loc3_,_loc4_,_loc5_);
      }
      
      public function onHuodong_todayBossTimes(param1:Array) : void
      {
         API.ui.content.showWeishoulaixiWindow(param1);
      }
      
      public function onBuddyOtherCapacityFull() : void
      {
      }
      
      public function requestMoveToNpcMap(param1:int, param2:int) : void
      {
         if(Boolean(this.channelClient) && this.canTransferPlayer())
         {
            this.channelClient.allInOneProcessor.requestMoveToNpcMap(param1,param2);
         }
      }
      
      public function onAnQi_stageupResult(param1:int, param2:Boolean) : void
      {
         JingMaiSource.getInstance().onAnQi_stageupResult(param1,param2);
      }
      
      public function onPk_showBattleCountDown(param1:int) : void
      {
         PvpManager.getInstance().onPk_showBattleCountDown(param1);
      }
      
      public function requestGenerateCharName(param1:int) : void
      {
         if(this.loginClient)
         {
            this.loginClient.loginProcessor.requestGenerateCharName(param1);
         }
      }
      
      public function requestMagicAttack(param1:AttackInfo) : void
      {
         var _loc2_:MobDamage = null;
         if(!this.localTest)
         {
            if(this.channelClient)
            {
               this.applyClientPveAttack(param1);
               if(param1.allDamage)
               {
                  for each(_loc2_ in param1.allDamage)
                  {
                     API.monsterHandler.placeAggroAtPlayer(_loc2_.mobId);
                     API.monsterHandler.invalidPosition(_loc2_.mobId);
                  }
               }
               this.channelClient.allInOneProcessor.requestMagicAttack(param1);
            }
         }
      }
      
      public function onPlayerHint(param1:String, param2:int, param3:int) : void
      {
      }
      
      private function getLeaderData(param1:int, param2:Array) : Object
      {
         var _loc3_:PartyCharacter = null;
         for each(var _loc4_ in param2)
         {
            _loc3_ = _loc4_;
            _loc4_;
            if(param1 == _loc3_.partyCharId)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function onUpateMonthlyGift(param1:int, param2:int, param3:int, param4:Boolean) : void
      {
         UIConfig.prizeOnlineData = {
            "lastWeekOnlineMinutes":param1,
            "lastWeekRMB":param2,
            "currentWeeklineMinutes":param3,
            "gainable":param4
         };
         var _loc5_:* = API.ui.content.prizeWindow;
         if(_loc5_)
         {
            _loc5_.setOnlineData(UIConfig.prizeOnlineData);
         }
         if(param4 && !_loc5_.parent)
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_LING_JIANG,1);
         }
      }
      
      public function requestWhisperFindPlayer(param1:String) : void
      {
      }
      
      public function onJieYin_updateStatus(param1:int, param2:int) : void
      {
         JieYinManager.getInstance().onJieYin_updateStatus(param1,param2);
      }
      
      public function onFriend_upgradeJade(param1:Object) : void
      {
         DataCenter.getInstance().addCoupleSkills(param1.item);
         if(WeddingWindowController.getInstance().Data)
         {
            WeddingWindowController.getInstance().Data.hunjieId = param1.item;
         }
         else
         {
            WeddingWindowController.getInstance().Data = {"hunjieId":param1.item};
         }
         UpdateHunjieWindowController.getInstance().setCurHunjieData();
         UpdateHunjieWindowController.getInstance().requestTaInf();
         ConsorPaneController.getInstance().updateConsortPane();
         API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_SHOU_UPDATE_JIEHUN_SUCCEED);
      }
      
      public function requestDistributeSp(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestDistributeSp(param1);
         }
      }
      
      public function requestMinxin_complete() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_completeQuest();
         }
      }
      
      public function onChujieHuodong_multigainCardInfoResult(param1:int, param2:int) : void
      {
         ChunJieHuoDongManager.getInstance().onChujieHuodong_multigainCardInfoResult(param1,param2);
      }
      
      public function Friend_requestTaInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestTaInfo();
         }
      }
      
      public function requestCallBackPet(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestCallBackPet(param1);
         }
      }
      
      public function requestHuoDongPanelList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestHuoDongPanelList();
         }
      }
      
      public function requestMonsterAttack(param1:MonsterAttackInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMonsterAttack(param1);
         }
      }
      
      public function Tutor_requestApplyStudent(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestApplyStudent(param1);
         }
      }
      
      public function onShowMergeStrength() : void
      {
      }
      
      public function requestWarWorldcup_registerPlayer() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.registerPlayer();
         }
      }
      
      public function onTradeCompletion(param1:int) : void
      {
         var _loc2_:UI = API.ui;
         if(_loc2_.content.tradeWindow)
         {
            _loc2_.content.tradeWindow.closeWindow();
         }
         if(_loc2_.content.suiShenPet)
         {
            _loc2_.content.suiShenPet.onCloseBtnClick(null);
         }
         if(_loc2_.content.suiShenPet)
         {
            _loc2_.content.suiShenPet.setData();
         }
      }
      
      public function requestTakePlayerDamage(param1:TakePlayerDamageInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTakePlayerDamage(param1);
         }
      }
      
      public function onWar3V3_SomeoneLeaveMatching(param1:int) : void
      {
         KuaFuManager.getInstance().onWar3V3_SomeoneLeaveMatching(param1);
      }
      
      public function PK_requestKillCd() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_requestKillCd();
         }
      }
      
      public function requestCharSearch(param1:int, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCharSearch(param1,param2);
         }
      }
      
      private function __canjuan__() : void
      {
      }
      
      public function requestRouQuan_StageUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.rouquanProcessor.requestRouQuan_StageUp();
         }
      }
      
      private function __shop_request__() : void
      {
      }
      
      public function requestBuffHeCheng_makeBuff(param1:Object) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buffHeChengProcessor.requestBuffHeCheng_makeBuff(param1);
         }
      }
      
      public function requestBindItem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestBindItem(param1);
         }
      }
      
      private function __openpvp__() : void
      {
      }
      
      public function onFriend_updateFriendList(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_updateFriendList(param1);
      }
      
      public function onRouQuan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void
      {
         RouQuanManager.getInstance().onRouQuan_updateZhuFuStatus(param1,param2,param3,param4);
      }
      
      public function onPartySilentUpdateLogOnOff(param1:PartyStatus) : void
      {
         RelationShipHandler.getInstance().onPartySilentUpdateLogOnOff(param1);
      }
      
      public function requestKeYing(param1:int, param2:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestKeYing(param1,param2);
         }
      }
      
      public function requestCreatePet(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestCreatePet(param1);
         }
      }
      
      public function loginTestToDel(param1:int, param2:int) : void
      {
         var _loc3_:int = this.serverIPTimeStamp + Math.floor((getTimer() - this.serverIPTime) / 1000);
         this.channelClient = null;
         this.channelClient = new ChannelClient("127.0.0.1",19184);
         this.channelClient.macAddress = LocalGUID.getMacAddress();
         this.channelClient.channelListener = this;
         this.channelClient.connect();
         this.nowChangingChannel = false;
         this.serverIPChannelId = param1;
         this.channelClient.allInOneProcessor.requestPlayerLoggedIn(this.charIdSelected,param1,_loc3_);
      }
      
      public function onNPCTalkGeneral(param1:int, param2:String, param3:Object) : void
      {
         _logger.debug("npcid = {0}, text = {1}, data = {2}",param1,param2,ObjectUtil.toString(param3));
         QuestDataManager.getInstance().onNPCTalkGeneral(param1,param2,param3);
      }
      
      public function onPaiHang_updateTitles(param1:int, param2:Array) : void
      {
         CharacterHandler.getInstance().updatePaiHangTitle(param1,param2);
      }
      
      public function Friend_requestSendFlower(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestSendFlower(param1,param2);
         }
      }
      
      public function requestLingEquipHeCheng() : void
      {
         if(this.channelClient)
         {
            this.channelClient.lingEquipKaiGuang.requestLingEquipHeCheng();
         }
      }
      
      public function requestRenJuHeCheng() : void
      {
         if(this.channelClient)
         {
            this.channelClient.renJuProcessor.requestRenJuHeCheng();
         }
      }
      
      public function requestRenJuKaiGuang(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.renJuProcessor.requestRenJuKaiGuang(param1,param2);
         }
      }
      
      public function requestRenJuResistance(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.renJuProcessor.requestRenJuResistance(param1);
         }
      }
      
      public function onCloseRangeAttack(param1:AttackInfo) : void
      {
      }
      
      public function requestHang_startHang() : void
      {
         if(this.channelClient)
         {
            this.channelClient.hangProcessor.requestStartHang();
         }
      }
      
      public function onTutor_queryStudents(param1:Object) : void
      {
         ShituListManage.getIntance().studentsArr = param1["students"];
         API.ui.content.showAcceptPrenticeOrTeacherWindow(AcceptPrenticeOrTeacherWindow.TEACHER_TYPE);
      }
      
      public function requestKeymapChange(param1:Dictionary, param2:Dictionary) : void
      {
         var _loc3_:CocoKeyChangeList = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         if(this.channelClient)
         {
            _loc3_ = new CocoKeyChangeList();
            _loc4_ = null;
            _loc5_ = null;
            _loc6_ = null;
            for(_loc6_ in param1)
            {
               _loc4_ = param1[_loc6_];
               _loc5_ = param2[_loc6_];
               if(Boolean(_loc4_) && !_loc5_)
               {
                  _loc3_.push(new CocoKeyChange(_loc6_ as int,0,_loc4_.action));
               }
            }
            for(_loc6_ in param2)
            {
               _loc4_ = param1[_loc6_];
               _loc5_ = param2[_loc6_];
               if(_loc5_)
               {
                  if(!_loc4_ || _loc4_.type != _loc5_.type || _loc4_.action != _loc5_.action)
                  {
                     _loc3_.push(new CocoKeyChange(_loc6_ as int,_loc5_.type,_loc5_.action));
                  }
               }
            }
            this.channelClient.allInOneProcessor.requestKeymapChange(_loc3_);
         }
      }
      
      public function onAnQi_updateStatus(param1:int, param2:int, param3:int, param4:Boolean) : void
      {
         JingMaiSource.getInstance().onAnQi_updateStatus(param1,param2,param3,param4);
      }
      
      public function onLunHuiYan_updateStatus(param1:int, param2:int) : void
      {
         LunHuiYanManager.getInstance().onLunHuiYan_updateStatus(param1,param2);
      }
      
      public function requestStallRename(param1:int, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallRename(param1,param2);
         }
      }
      
      public function requestWangList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestWangList();
         }
      }
      
      public function requestWorldBossPanel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestWorldBossPanel();
         }
      }
      
      public function requestTowerPanel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerPanel();
         }
      }
      
      public function requestTowerChallenge(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerChallenge(param1);
         }
      }
      
      public function requestTowerExit() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerExit();
         }
      }
      
      public function requestTowerRefreshRank() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerRefreshRank();
         }
      }
      
      public function requestTowerClaimMilestone(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerClaimMilestone(param1);
         }
      }
      
      public function requestTowerRecords() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerRecords();
         }
      }
      
      public function requestTowerPurchaseAttempt() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTowerPurchaseAttempt();
         }
      }
      
      public function requestBountyList(param1:int = 0, param2:String = "", param3:int = 0) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyList(param1,param2,param3);
         }
      }
      
      public function requestBountySearchTarget(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountySearchTarget(param1);
         }
      }
      
      public function requestBountyPublish(param1:int, param2:Number, param3:int, param4:int, param5:int, param6:Array, param7:Boolean = false, param8:String = "") : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyPublish(param1,param2,param3,param4,param5,param6,param7,param8);
         }
      }
      
      public function requestBountyAccept(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyAccept(param1);
         }
      }
      
      public function requestBountyAbort(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyAbort(param1);
         }
      }
      
      public function requestBountyCancel(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyCancel(param1);
         }
      }
      
      public function requestBountyClaim(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyClaim(param1);
         }
      }
      
      public function requestBountyMine() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyMine();
         }
      }
      
      public function requestBountyTracking() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBountyTracking();
         }
      }
      
      public function requestWorldBossClaimDamage(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestWorldBossClaimDamage(param1);
         }
      }
      
      public function requestWorldBossClaimKill() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestWorldBossClaimKill();
         }
      }
      
      public function requestWorldBossWorship(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestWorldBossWorship(param1);
         }
      }
      
      public function onBanghuiNewMember(param1:Object) : void
      {
         FamillyManager.getInstance().joinFamillyResult(param1);
      }
      
      public function on_updateJinShuState(param1:int, param2:int) : void
      {
         MuVsXiaoHandler.getInstance().updateJinShuBuff(param2);
      }
      
      public function requestPvePaiHang() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pveProcessor.requestPvePaiHang();
         }
      }
      
      public function requestWar3V3Panel_registerTeam_refuse() : void
      {
         if(this.channelClient)
         {
            this.channelClient.war3V3PanelProcessor.requestWar3V3Panel_registerTeam_refuse();
         }
      }
      
      public function Tutor_requestLeaveStudent(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestLeaveStudent(param1);
         }
      }
      
      public function onXiuXing_updateStatus(param1:Object) : void
      {
         UIConfig.clearCd_status = param1;
         API.ui.content.showXiuxingWindow(param1);
      }
      
      public function requestWarPanel_gainAll() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_gainAll();
         }
      }
      
      public function requestInlay(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestInlay(param1,param2);
         }
      }
      
      public function onLocalPk_endCountDown(param1:int) : void
      {
         JueDouManager.getInstance().onLocalPk_endCountDown(param1);
      }
      
      public function onRemovePlayerShop(param1:int, param2:int) : void
      {
         _logger.debug("onRemovePlayerShop, charId = {0}, shopid = {1}",param1,param2);
      }
      
      public function requestPlayerShopSaleInfo() : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function onUpateShuxingState(param1:int, param2:int, param3:int) : void
      {
         SkillHandler.getInstance().onUpateShuxingState(param1,param2,param3);
      }
      
      public function onAlreadyInAParty() : void
      {
      }
      
      public function onWeatherChange(param1:int) : void
      {
         var _loc2_:CocoPet = PetDataManage.getInstance().getAttachPet();
         var _loc3_:PetAddValue = null;
         if(_loc2_)
         {
            _loc3_ = new PetAddValue(_loc2_);
            DataCenter.getInstance().addedPetAttribute.removePetAttribute(_loc3_);
         }
         this._weatherCurrentType = param1;
         API.healHandler.setWeatherBuff(param1);
         if(_loc2_)
         {
            _loc3_ = new PetAddValue(_loc2_);
            DataCenter.getInstance().addedPetAttribute.addPetAttribute(_loc3_);
            UI.getInstance().setCharacterData(DataCenter.getInstance().getDataForCharacterInfoWindow());
         }
         this.applyWeatherVisual(this.hasWaveMemorialSnowVisual() ? 5 : param1);
      }
      
      private function hasWaveMemorialSnowVisual() : Boolean
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:String = null;
         if(!API.world || !API.world.map || !API.world.map.data)
         {
            return false;
         }
         _loc1_ = CharacterConfig.getInstance().mapData;
         _loc2_ = _loc1_ && _loc1_.hasOwnProperty("_waveMemorialSnowMapIds") ? _loc1_._waveMemorialSnowMapIds : null;
         _loc3_ = String(API.world.map.data.id);
         return _loc2_ != null && _loc2_.hasOwnProperty(_loc3_) && Boolean(_loc2_[_loc3_]);
      }
      
      private function applyWeatherVisual(param1:int) : void
      {
         var _loc2_:Array = null;
         var _loc3_:MapObjectRender = null;
         var _loc4_:int = 0;
         var _loc5_:String = "";
         var _loc6_:Number = 1;
         var _loc7_:Boolean = false;
         var _loc8_:MapObject = null;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Boolean = false;
         var _loc13_:Boolean = false;
         var _loc14_:Boolean = false;
         this.clearWeatherDynamicVisual();
         this.clearWeatherSnowVisual();
         if(!API.world || !API.world.map || !API.world.map.mapRender)
         {
            return;
         }
         _loc11_ = API.world.map.data ? int(API.world.map.data.id) : 0;
         _loc12_ = _loc11_ == 109010000 || _loc11_ == 109020000 || _loc11_ == 109040000 || _loc11_ == 110010000 || _loc11_ == 110020000 || _loc11_ == 110040000 || _loc11_ >= 111010000 && _loc11_ <= 111040000 || _loc11_ >= 112010000 && _loc11_ <= 112040000;
         _loc13_ = _loc11_ == 107010000 || _loc11_ == 107020000 || _loc11_ == 107030000 || _loc11_ >= 108010000 && _loc11_ <= 108040000 || _loc11_ == 110030000 || _loc11_ >= 112010000 && _loc11_ <= 112040000;
         _loc14_ = _loc11_ == 109010000 || _loc11_ == 109020000 || _loc11_ == 109040000 || _loc11_ == 110010000 || _loc11_ == 110020000 || _loc11_ == 110040000 || _loc11_ >= 112010000 && _loc11_ <= 112040000;
         _loc2_ = API.world.map.mapRender.objectRenders;
         _loc4_ = _loc2_.length - 1;
         while(_loc4_ >= 0)
         {
            _loc3_ = _loc2_[_loc4_] as MapObjectRender;
            if(_loc3_ && _loc3_.data && _loc3_.data.oS == "acc" && _loc3_.data.l0 == "shuizhiguo" && _loc3_.data.l1 == "nature" && (_loc3_.data.l2 == "16" || _loc3_.data.l2 == "17" || _loc3_.data.l2 == "18"))
            {
               if(_loc3_.data["weatherDynamic"])
               {
                  if(_loc3_.parent)
                  {
                     _loc3_.parent.removeChild(_loc3_);
                  }
                  _loc2_.splice(_loc4_,1);
                  _loc9_ = API.world.map.mapRender.tickableObjectRenders;
                  if(_loc9_)
                  {
                     _loc10_ = _loc9_.indexOf(_loc3_);
                     if(_loc10_ >= 0)
                     {
                        _loc9_.splice(_loc10_,1);
                     }
                  }
               }
               else
               {
                  _loc3_.visible = _loc12_;
               }
            }
            _loc4_--;
         }
         if(_loc13_ || _loc14_ && param1 >= 4 && param1 <= 6)
         {
            return;
         }
         if(param1 >= 1 && param1 <= 3)
         {
            _loc5_ = "18";
            _loc6_ = param1 == 1 ? 0.45 : (param1 == 2 ? 0.7 : 1);
         }
         else if(param1 >= 4 && param1 <= 6)
         {
            this.startWeatherSnowVisual(param1);
            _loc5_ = "16";
            _loc6_ = param1 == 4 ? 0.08 : (param1 == 5 ? 0.13 : 0.18);
         }
         else if(param1 >= 7 && param1 <= 9)
         {
            _loc5_ = "16";
            _loc6_ = param1 == 7 ? 0.35 : (param1 == 8 ? 0.6 : 0.85);
         }
         if(_loc5_ == "")
         {
            return;
         }
         _loc8_ = MapObject.fromObject({
            "oS":"acc",
            "l0":"shuizhiguo",
            "l1":"nature",
            "l2":_loc5_,
            "x":25,
            "y":1,
            "z":0,
            "zM":0,
            "weatherDynamic":1
         });
         _loc3_ = new MapObjectRender(_loc8_);
         _loc3_.x = _loc8_.x;
         _loc3_.y = _loc8_.y;
         _loc3_.alpha = _loc6_;
         API.world.addChild(_loc3_);
         this._weatherDynamicRender = _loc3_;
         this._weatherDynamicObjectRenders = _loc2_;
         _loc2_.push(_loc3_);
         _loc9_ = API.world.map.mapRender.tickableObjectRenders;
         if(_loc9_ && _loc3_.tickable)
         {
            this._weatherDynamicTickableRenders = _loc9_;
            _loc9_.push(_loc3_);
         }
      }
      
      private function clearWeatherDynamicVisual() : void
      {
         var _loc1_:int = 0;
         if(this._weatherDynamicObjectRenders && this._weatherDynamicRender)
         {
            _loc1_ = this._weatherDynamicObjectRenders.indexOf(this._weatherDynamicRender);
            if(_loc1_ >= 0)
            {
               this._weatherDynamicObjectRenders.splice(_loc1_,1);
            }
         }
         if(this._weatherDynamicTickableRenders && this._weatherDynamicRender)
         {
            _loc1_ = this._weatherDynamicTickableRenders.indexOf(this._weatherDynamicRender);
            if(_loc1_ >= 0)
            {
               this._weatherDynamicTickableRenders.splice(_loc1_,1);
            }
         }
         if(this._weatherDynamicRender && this._weatherDynamicRender.parent)
         {
            this._weatherDynamicRender.parent.removeChild(this._weatherDynamicRender);
         }
         this._weatherDynamicRender = null;
         this._weatherDynamicObjectRenders = null;
         this._weatherDynamicTickableRenders = null;
      }
      
      private function startWeatherSnowVisual(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Number = 0;
         var _loc5_:Number = 0;
         var _loc6_:Number = 0;
         var _loc7_:Sprite = null;
         var _loc8_:Object = null;
         if(!API.world)
         {
            return;
         }
         this._weatherSnowType = param1;
         this._weatherSnowFrame = 0;
         this._weatherSnowLayer = new Sprite();
         this._weatherSnowLayer.name = "weatherSnowLayer";
         this._weatherSnowLayer.mouseEnabled = false;
         this._weatherSnowLayer.mouseChildren = false;
         API.world.addChild(this._weatherSnowLayer);
         _loc2_ = param1 == 4 ? 38 : (param1 == 5 ? 68 : 104);
         _loc4_ = API.stage ? API.stage.stageWidth : Config.STAGE_WIDTH;
         _loc5_ = API.stage ? API.stage.stageHeight : Config.STAGE_HEIGHT;
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc6_ = 0.9 + Math.random() * (param1 == 6 ? 3.6 : 2.8);
            _loc7_ = new Sprite();
            _loc7_.graphics.beginFill(16777215,0.58 + Math.random() * 0.36);
            _loc7_.graphics.drawCircle(0,0,_loc6_);
            _loc7_.graphics.endFill();
            if(_loc6_ > 2.3)
            {
               _loc7_.graphics.lineStyle(0.6,16777215,0.48);
               _loc7_.graphics.moveTo(-_loc6_ * 1.35,0);
               _loc7_.graphics.lineTo(_loc6_ * 1.35,0);
               _loc7_.graphics.moveTo(0,-_loc6_ * 1.35);
               _loc7_.graphics.lineTo(0,_loc6_ * 1.35);
            }
            _loc7_.x = Math.random() * _loc4_;
            _loc7_.y = Math.random() * _loc5_;
            this._weatherSnowLayer.addChild(_loc7_);
            _loc8_ = {
               "view":_loc7_,
               "speedX":-0.22 + Math.random() * 0.44,
               "speedY":0.65 + Math.random() * (param1 == 4 ? 0.9 : (param1 == 5 ? 1.35 : 1.9)),
               "sway":0.12 + Math.random() * (param1 == 6 ? 0.62 : 0.42),
               "phase":Math.random() * Math.PI * 2,
               "phaseSpeed":0.018 + Math.random() * 0.035,
               "spin":-0.45 + Math.random() * 0.9
            };
            this._weatherSnowflakes.push(_loc8_);
            _loc3_++;
         }
         this._weatherSnowLayer.addEventListener(Event.ENTER_FRAME,this.onWeatherSnowFrame,false,0,true);
      }
      
      private function onWeatherSnowFrame(param1:Event) : void
      {
         var _loc2_:Number = API.stage ? API.stage.stageWidth : Config.STAGE_WIDTH;
         var _loc3_:Number = API.stage ? API.stage.stageHeight : Config.STAGE_HEIGHT;
         var _loc4_:Number = 0;
         var _loc5_:Object = null;
         var _loc6_:Sprite = null;
         ++this._weatherSnowFrame;
         _loc4_ = Math.sin(this._weatherSnowFrame * 0.015) * (this._weatherSnowType == 6 ? 0.35 : 0.18);
         for each(_loc5_ in this._weatherSnowflakes)
         {
            _loc6_ = _loc5_.view as Sprite;
            if(_loc6_)
            {
               _loc5_.phase += _loc5_.phaseSpeed;
               _loc6_.x += _loc5_.speedX + Math.sin(_loc5_.phase) * _loc5_.sway + _loc4_;
               _loc6_.y += _loc5_.speedY;
               _loc6_.rotation += _loc5_.spin;
               if(_loc6_.y > _loc3_ + 24)
               {
                  _loc6_.y = -24 - Math.random() * (_loc3_ * 0.12);
                  _loc6_.x = Math.random() * _loc2_;
               }
               else if(_loc6_.x < -30)
               {
                  _loc6_.x = _loc2_ + 30;
               }
               else if(_loc6_.x > _loc2_ + 30)
               {
                  _loc6_.x = -30;
               }
            }
         }
      }
      
      private function clearWeatherSnowVisual() : void
      {
         if(this._weatherSnowLayer)
         {
            this._weatherSnowLayer.removeEventListener(Event.ENTER_FRAME,this.onWeatherSnowFrame);
            if(this._weatherSnowLayer.parent)
            {
               this._weatherSnowLayer.parent.removeChild(this._weatherSnowLayer);
            }
         }
         this._weatherSnowLayer = null;
         this._weatherSnowflakes = [];
         this._weatherSnowType = 0;
         this._weatherSnowFrame = 0;
      }
      
      public function onPetAttack(param1:PetAttackInfo) : void
      {
         AttackHandler.getInstance().addPetAttack(param1);
      }
      
      public function onSpirit_panelItems(param1:Array) : void
      {
         YiZhiManager.getInstance().onSpirit_panelItems(param1);
      }
      
      public function requestSkillEffect(param1:SkillEffectInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestSkillEffect(param1);
         }
      }
      
      public function onCharSimpleInfo(param1:CharacterSimpleInfo) : void
      {
         var _loc2_:* = undefined;
         if(param1.cid != -1)
         {
            _loc2_ = API.ui.content;
            if(_loc2_.rankWindow)
            {
               _loc2_.rankWindow.onCharSimpleInfo(param1);
            }
            if(_loc2_.rankWindow2)
            {
               RankWindowManager.getInstance().onCharSimpleInfo(param1);
            }
            KuaFuManager.getInstance().onCharSimpleInfo(param1);
         }
      }
      
      public function requestUpdatePartyName(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestUpdatePartyName(param1);
         }
      }
      
      public function onCancelBuff(param1:Array) : void
      {
         API.skillHandler.cancelBuff(param1);
      }
      
      public function onKeyMap(param1:Dictionary) : void
      {
         var _loc2_:* = API.ui.content;
         API.dataCenter.keyMap = param1;
         CharacterConfig.getInstance().updateKeyData(param1);
         if(_loc2_.keyboardFrame)
         {
            _loc2_.keyboardFrame.setData(param1);
         }
         _loc2_.menuPane.setToolTip(param1);
         _loc2_.menuPane.shortcutColumnPane.setInitData(KeyDef.getShortcutKeyData(param1));
         if(API.player)
         {
            API.player.initCombo();
         }
      }
      
      public function onCopy_finish(param1:int, param2:Array) : void
      {
         var _loc3_:Array = null;
         if(API.ui.content.singleModeCopyWindow)
         {
            API.ui.content.singleModeCopyWindow.stopTimer();
            API.ui.content.showCopyFinishWindow(param1,API.ui.content.singleModeCopyWindow.getTimer(),param2);
         }
         else
         {
            _loc3_ = [];
            API.ui.content.showCopyFinishWindow(param1,_loc3_,param2);
         }
         if(API.ui.content.windowMap[UIConfig.XIULIAN_WINDOW])
         {
            API.ui.content.windowMap[UIConfig.XIULIAN_WINDOW].resetStats();
         }
      }
      
      public function requestWhisperTalk(param1:String, param2:String, param3:* = null) : void
      {
         var _loc4_:ChatMessage = null;
         if(this.channelClient)
         {
            _loc4_ = new ChatMessage(ChatMessageType.WHISPER,param2,param1,param3);
            this.channelClient.chatProcessor.requestChatMessage(_loc4_);
         }
      }
      
      public function onStallList(param1:int, param2:Array) : void
      {
         StallDataManager.getInstance().onStallList(param1,param2);
      }
      
      public function Tutor_requestRefuseTutor(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestRefuseTutor(param1);
         }
      }
      
      public function requestQianDaoInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestQianDaoInfo();
         }
      }
      
      public function requestBaoxiangOpen(param1:int, param2:int = -1) : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestBaoxiangOpen(param1,param2);
         }
      }
      
      public function requestLingEquipKaiGuang(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.lingEquipKaiGuang.requestLingEquipKaiGuang(param1,param2);
         }
      }
      
      public function onWarPanel_warServerInfo(param1:Array, param2:int) : void
      {
         KuaFuManager.getInstance().onWarPanel_warServerInfo(param1,param2);
      }
      
      public function onCashUpdtStorageCapacity(param1:int) : void
      {
         API.dataCenter.resetStorageSlotNum(param1);
         if(API.ui.content.storageWindow)
         {
            API.ui.content.storageWindow.setGridCount();
         }
      }
      
      public function requestGiftWithCode(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGiftWithCode(param1);
         }
      }
      
      public function requestQueryBiguanGain() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestQueryBiguanGain();
         }
      }
      
      public function onChengJiu_gainedList(param1:Array) : void
      {
         if(API.ui.content.efforDesignationWindow)
         {
            API.ui.content.efforDesignationWindow.setYiwanchengData(param1);
         }
      }
      
      public function onTutor_recommendedStudents(param1:Object) : void
      {
         if(!Config.SHITU_OFF)
         {
            CueManage.getInstance().addMsg(CueGird.TYPE_SHOUTU,param1);
         }
      }
      
      public function onMessengerChat(param1:String) : void
      {
      }
      
      public function requestBuddyChat(param1:ChatTextInfo) : void
      {
      }
      
      private function hideRoleIcon() : void
      {
         var _loc1_:Character = API.world.player;
         if(_loc1_)
         {
            _loc1_.showIcon(null);
         }
      }
      
      public function onOpenStorage(param1:OpenStorageInfo) : void
      {
         TraceUtil.debugTrace(param1);
         _logger.debug(ObjectUtil.toString(param1));
         API.dataCenter.storageSlots = 0;
         API.dataCenter.storageNuts = 0;
         API.dataCenter.storageItemArray = null;
         API.dataCenter.storageSlots = param1.slots;
         API.dataCenter.storageNuts = param1.cocoNuts;
         API.dataCenter.storageItemArray = param1.items;
         API.ui.content.setStorageWindowVisible();
      }
      
      public function onOpenPvp_startHangProtected(param1:int, param2:int) : void
      {
         PVPHandler.getInstance().addGuajiProtection(param1,param2);
      }
      
      public function onAttachPet(param1:PetSpawnInfo) : void
      {
         API.petHandler.onAttachPet(param1);
      }
      
      public function requestBanghuiChangeFlagName(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeFlagName(param1);
         }
      }
      
      public function requestPartyMemberApplication(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestPartyMemberApplication(param1);
         }
      }
      
      public function Friend_requestAddTa(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestAddTa(param1,param2);
         }
      }
      
      public function requestCharFullInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCharFullInfo(param1);
         }
      }
      
      public function onPk_updateAwardStat(param1:int, param2:int) : void
      {
         PvpManager.getInstance().onPk_updateAwardStat(param1,param2);
      }
      
      public function requestWar3V3Panel_selectWar3V3Server() : void
      {
         if(this.channelClient)
         {
            this.channelClient.war3V3PanelProcessor.requestWar3V3Panel_registerTeam_anouce();
         }
      }
      
      public function onFriend_updateFriendEntry(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_updateFriendEntry(param1);
      }
      
      public function requestHealStart() : void
      {
         if(this.channelClient)
         {
            if(!API.map.nowInNotFindPathMap)
            {
               this.channelClient.healProcessor.requestHealStart();
            }
         }
      }
      
      public function onGainEverydayGiftResult() : void
      {
         var _loc1_:* = API.ui.content.prizeWindow;
         if(_loc1_)
         {
            _loc1_.onCheckInSucess();
         }
      }
      
      public function requestNPCShopSellItem(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestNPCShopSellItem(param1,param2,param3);
         }
      }
      
      public function onRemovePortal(param1:int) : void
      {
         API.map.removePortal(param1);
      }
      
      public function requestMoveToMapPortal(param1:int, param2:int, param3:Boolean, param4:Boolean = true) : void
      {
         this.requestMoveToNpcMapPortal(0,param1,param2,param3,param4);
      }
      
      public function requestFlowerInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestFlowerInfo(param1);
         }
      }
      
      public function requestMixin_askBanghuiHelp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_askBanghuiHelp();
         }
      }
      
      public function requestBanghuiRejectApply(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestRejectApply(param1);
         }
      }
      
      public function onUpdateWishList(param1:Int32List) : void
      {
      }
      
      public function onChujieHuodong_killDaSheWanList(param1:Array, param2:int) : void
      {
         ChunJieHuoDongManager.getInstance().onChujieHuodong_killDaSheWanList(param1,param2);
      }
      
      public function onShowCheckName() : void
      {
      }
      
      public function requestSecretShopOpen() : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestSecretShopOpen();
         }
      }
      
      public function onMuyeBattle_showPanel(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         MuYeDaZhanManager.getInstance().receiveZhanChangWindowInfo(param1,param2,param3,param4,param5);
      }
      
      public function onLoginFailed(param1:int) : void
      {
         API.ui.showLoginReson(param1);
      }
      
      public function requestQueryActivity(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestQueryActivity(param1);
         }
      }
      
      public function onFriend_receiveCanJiaMarryTable(param1:int, param2:int, param3:int) : void
      {
         MarryTableManager.getInstance().receiveCanJiaMarryTable(param1,param2,param3);
      }
      
      public function requestQueryWeeklyGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestQueryWeeklyGift();
         }
      }
      
      public function onChangeChannelToMap(param1:String, param2:int, param3:int, param4:int, param5:int, param6:int) : void
      {
         this.onChangeChannel(param1,param2,param3,param4,param5);
         this._targetMap = param6;
      }
      
      public function onTutor_updateList(param1:Object) : void
      {
         ShituListManage.getIntance().setData(param1);
         if(Boolean(API.ui.content.friendWindow) && API.ui.content.friendWindow.curTabType == FriendWindow2.TYPE_TEACHER_PRENTICE)
         {
            API.ui.content.friendWindow.setType(FriendWindow2.TYPE_TEACHER_PRENTICE);
         }
      }
      
      public function requestStallAddMoneyToStall(param1:Boolean, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallAddMoneyToStall(param1,param2,param3);
         }
      }
      
      public function onMuyeBattle_stopBattleRemainSec(param1:int) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_stopBattleRemainSec(param1);
      }
      
      public function Tutor_requestQueryStudents() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestQueryStudents();
         }
      }
      
      public function onFriend_sendMsgFail(param1:Object) : void
      {
      }
      
      public function requestChunjieHuodong_requestGetMultigainCardInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestGetMultigainCardInfo();
         }
      }
      
      public function requestMoveToMap(param1:int) : void
      {
         this.requestMoveToNpcMap(0,param1);
      }
      
      public function Friend_requestAcceptTa(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestAcceptTa(param1,param2);
         }
      }
      
      public function reqeustBanBuddy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.requestBanBuddy(param1);
         }
      }
      
      public function onDoubleHealInvite(param1:int) : void
      {
         var _loc2_:SpawnPlayerInfo = API.world.characterHandler.getCharacter(param1).charinfo;
         var _loc3_:Object = {
            "id":_loc2_.charId,
            "name":_loc2_.name,
            "level":_loc2_.level,
            "guildName":_loc2_.guildName,
            "job":_loc2_.job,
            "look":_loc2_.look,
            "face":_loc2_.look.face
         };
         CueManage.getInstance().addMsg(CueGird.TYPE_HEAL,_loc3_);
      }
      
      public function onPk_showHeroList(param1:Array) : void
      {
         PvpManager.getInstance().onPk_showHeroList(param1);
      }
      
      public function requestInviteTrade(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestInviteTrade(param1);
         }
      }
      
      public function requestPetRelease(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetRelease(param1);
         }
      }
      
      public function requestUninlay(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestUninlay(param1,param2);
         }
      }
      
      public function onTutor_refuseStudent(param1:Object) : void
      {
      }
      
      public function requestXieLunYan_StageUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.xieLunYanProcessor.requestXieLunYan_StageUp();
         }
      }
      
      public function onShowFudaiGainItemInfo(param1:int, param2:int) : void
      {
         if(API.ui.content.successWindow)
         {
            API.ui.content.successWindow.setTakeData(param1,param2);
         }
      }
      
      public function requestCharSimpleInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCharSimpleInfo(param1);
         }
      }
      
      public function onUpdateSkills(param1:SkillInfo) : void
      {
         var _loc7_:SkillHandler = null;
         this.replaceTransferredJobSkillBindings(param1.id);
         var _loc2_:Object = API.dataCenter.createSkillObject(API.dataCenter.updateSkill(param1));
         var _loc3_:* = API.ui.content;
         _loc3_.removeSkillRightTips(MessageTipPane2.TYPE_NEW_SKILL,_loc2_.studyReqSkillId);
         _loc3_.menuPane.updateCharSkill(_loc2_.id);
         if(_loc3_.keyboardFrame)
         {
            _loc3_.keyboardFrame.updateCharSkill(_loc2_.id);
         }
         if(Boolean(API.dataCenter.isSkillCanUpgrade(_loc2_)) && (!this.canUpdateSkill || !this.canUpdateSkill[_loc2_.id] || _loc2_.floor != this.canUpdateSkill[_loc2_.id].floor || _loc2_.id != this.canUpdateSkill[_loc2_.id].id))
         {
            _loc7_ = SkillHandler.getInstance();
            if(_loc7_.autoUpgradeSkill)
            {
               _loc7_.upgradeSkill(_loc2_.id);
            }
            else
            {
               _loc3_.showMessageTipPane2(MessageTipPane2.TYPE_SKILL_LEVEL_UP,_loc2_.id);
            }
            if(!this.canUpdateSkill)
            {
               this.canUpdateSkill = new Object();
            }
            this.canUpdateSkill[_loc2_.id] = _loc2_;
         }
         var _loc4_:* = API.ui.content.skillWindow;
         if(_loc4_)
         {
            _loc4_.updateSingleData(_loc2_);
         }
         if(API.dataCenter.applyPassiveSkill(param1))
         {
            API.ui.setCharacterData(API.dataCenter.getDataForCharacterInfoWindow());
         }
         var _loc5_:int = int(API.dataCenter.getTotalSkillLevel());
         API.player.setTotalSkillLevel(_loc5_);
         if(_loc4_)
         {
            _loc4_.setTotalFloor(_loc5_);
         }
         var _loc6_:* = API.ui.content.charWindow.lunHuiYanPanel;
         if(Boolean(API.ui.content.charWindow) && _loc6_)
         {
            _loc6_.updateSkillData(_loc2_);
         }
      }
      
      private function replaceTransferredJobSkillBindings(param1:int) : void
      {
         var _loc2_:Dictionary = null;
         var _loc3_:* = undefined;
         var _loc4_:Object = null;
         var _loc5_:int = this.getJobSkillSlot(param1);
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         if(_loc5_ == -1)
         {
            return;
         }
         _loc2_ = API.dataCenter.keyMap;
         if(!_loc2_)
         {
            return;
         }
         for(_loc3_ in _loc2_)
         {
            _loc4_ = _loc2_[_loc3_];
            if(Boolean(_loc4_) && _loc4_.type == KeyDef.KEY_TYPE_SKILL && this.getJobSkillSlot(_loc4_.action) == _loc5_ && _loc4_.action != param1)
            {
               _loc4_.action = param1;
               _loc6_ = true;
            }
         }
         if(TargetHandler.getInstance().defaultSkill != 0 && this.getJobSkillSlot(TargetHandler.getInstance().defaultSkill) == _loc5_ && TargetHandler.getInstance().defaultSkill != param1)
         {
            TargetHandler.getInstance().setDefaultSkill(param1,false);
            CharacterConfig.getInstance().updateDefaultSkill(param1);
            _loc7_ = true;
         }
         if(_loc6_)
         {
            CharacterConfig.getInstance().updateKeyData(_loc2_);
            API.ui.content.menuPane.setToolTip(_loc2_);
            API.ui.content.menuPane.shortcutColumnPane.setInitData(KeyDef.getShortcutKeyData(_loc2_));
            if(API.ui.content.keyboardFrame)
            {
               API.ui.content.keyboardFrame.setData(_loc2_);
            }
            this.requestKeyChange(_loc2_);
         }
         if(_loc6_ || _loc7_)
         {
            CharacterConfig.getInstance().synch();
         }
      }
      
      private function getJobSkillSlot(param1:int) : int
      {
         var _loc2_:int = int(param1 % 10000);
         var _loc3_:int = int(param1 / 10000) * 10000;
         if((_loc3_ == 1000000 || _loc3_ == 2000000 || _loc3_ == 3000000 || _loc3_ == 4000000) && _loc2_ >= 1001 && _loc2_ <= 1003)
         {
            return _loc2_ - 1001;
         }
         return -1;
      }
      
      public function onQueryBiguanResult(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(API.ui.content.biGuanWindow)
         {
            API.ui.content.biGuanWindow.setData(param1,param2,param3,param4);
         }
         else if(Math.floor(param1 / 3600) >= 12)
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_GET_BI_GUAN_SHOW_YI);
         }
      }
      
      public function requestExchange_exchange(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.exchangeProcessor.requestExchange_exchange(param1);
         }
      }
      
      public function requestChengJiuHideTitle() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chengjiuProcessor.requestChengJiuHideTitle();
         }
      }
      
      public function requestWar3V3Panel_registerTeam_conform() : void
      {
         if(this.channelClient)
         {
            this.channelClient.war3V3PanelProcessor.requestWar3V3Panel_registerTeam_conform();
         }
      }
      
      public function onNPCTalkStyle(param1:NPCTalkStyle) : void
      {
      }
      
      public function onXieLunYan_updateStatus(param1:int, param2:int) : void
      {
         TongshuSource.getInstance().onXieLunYan_updateStatus(param1,param2);
         API.characterHandler.updateXieLunYanState(-1,param1);
      }
      
      public function requestReduceFame(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestReduceFame(param1);
         }
      }
      
      public function onWar3V3_statics_end(param1:War3V3EndStatics) : void
      {
         KuaFuManager.getInstance().onWar3V3_statics_end(param1);
      }
      
      public function requestBanghuiChangeMemberRank(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeMemberRank(param1,param2);
         }
      }
      
      public function onFriend_sendMsgSuccess(param1:Object) : void
      {
         ConsorPaneController.getInstance().setTip(param1);
      }
      
      public function requestStrengthPotential(param1:Number, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestStrengthPotential(param1,param2,param3);
         }
      }
      
      public function requestCopyEnergeBean(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.useCashItemProcessor.requestCopyEnergeBean(param1,param2,param3);
         }
      }
      
      public function onPartyJoin(param1:String, param2:PartyStatus) : void
      {
         RelationShipHandler.getInstance().onPartyJoin(param1,param2);
      }
      
      public function onCopy_stopTiming(param1:int) : void
      {
         if(API.ui.content.singleModeCopyWindow)
         {
            API.ui.content.singleModeCopyWindow.stopTimer();
         }
         if(API.ui.content.windowMap[UIConfig.XIULIAN_WINDOW])
         {
            API.ui.content.windowMap[UIConfig.XIULIAN_WINDOW].setRunning(false);
         }
      }
      
      public function requestMaiLevelUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.maiProcessor.requestMaiLevelUp();
         }
      }
      
      public function requestWarPanel_selectWarServer(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_selectWarServer(param1);
         }
      }
      
      public function onTradeItemRemove(param1:int, param2:IItem) : void
      {
         if(param1 == 0)
         {
            if(API.ui.content.tradeWindow)
            {
               API.ui.content.tradeWindow.clearSlot(param2.position);
            }
         }
         else if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.clearSlotOther(param2.position);
         }
      }
      
      public function onSecondLevelPassword_requestPassword() : void
      {
         API.ui.content.showUnchainLookWindow();
      }
      
      public function onMoveInventoryItem(param1:MoveInventoryItemInfo) : void
      {
         ItemManager.getInstance().moveItem(param1);
      }
      
      public function requestStoreInStorage(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestStoreInStorage(param1,param2);
         }
      }
      
      public function onFriend_receiveTaMai(param1:MaiStatistic) : void
      {
         if(param1)
         {
            API.ui.content.showOtherBaMenWindow(param1);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("DUIFANG_BUZAIXIAN"));
         }
      }
      
      public function onFlag_destroyFlag(param1:int, param2:Boolean) : void
      {
         FlagHandler.getInstance().removeFlag(param1);
      }
      
      public function onPk_showBattleRemainTime(param1:int) : void
      {
         PvpManager.getInstance().onPk_showBattleRemainTime(param1);
      }
      
      public function onFriend_acceptTa(param1:Object) : void
      {
         var _loc2_:Object = null;
         DataCenter.getInstance().spouseId = param1.charId;
         DataCenter.getInstance().addCoupleSkills(param1.item);
         _loc2_ = {
            "charId":param1.charId,
            "name":param1.name,
            "face":param1.face,
            "job":param1.job,
            "hunjieId":param1.item
         };
         WeddingWindowController.getInstance().setData(_loc2_);
      }
      
      public function requestUpdateWishList(param1:Int32List) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function on_muyevsxiao_prizeResult(param1:int) : void
      {
         PvpManager.getInstance().on_muyevsxiao_prizeResult(param1);
      }
      
      public function onLunHuiYan_updateZhuFu(param1:int) : void
      {
         LunHuiYanManager.getInstance().onLunHuiYan_updateZhuFu(param1);
      }
      
      public function requestAnQi_SpeedUp(param1:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.anqiProcessor.requestAnQi_SpeedUp(param1);
         }
      }
      
      public function onQuestLoopLevelChange(param1:QuestStatusInfo) : void
      {
         var _loc2_:QuestInfoData = QuestDataManager.getInstance().onQuestProgessUpdateAll(param1);
         QuestDataManager.getInstance().showDailyMessageTip(_loc2_);
      }
      
      public function requestDropItem(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.inventoryProcessor.requestDropItem(param1,param2,param3);
         }
      }
      
      public function requestSongHongBao(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestSongHongBao(param1,param2,param3);
         }
      }
      
      public function onWarWorldCup_popWin() : void
      {
         KuaFuManager.getInstance().onWarWorldCup_popWin();
      }
      
      public function requestTakePetDamage(param1:TakePetDamageInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTakePetDamage(param1);
         }
      }
      
      public function onCharSearchResult(param1:int, param2:Array) : void
      {
         var _loc4_:Array = null;
         var _loc5_:CharSearchData = null;
         var _loc6_:Object = null;
         var _loc3_:* = API.ui.content;
         if(param1 == 0)
         {
            if(_loc3_.selectPlayerWindowInChatPane)
            {
               _loc3_.selectPlayerWindowInChatPane.setData(param2);
            }
         }
         else if(param1 == 1)
         {
            if(_loc3_.selectPlayerWindow)
            {
               _loc3_.selectPlayerWindow.setData(param2);
            }
         }
         else if(param1 == 2)
         {
            if(_loc3_.selectPlayerWindowInTroopWindow)
            {
               _loc3_.selectPlayerWindowInTroopWindow.setData(param2);
            }
         }
         else if(param1 == 3)
         {
            _loc4_ = [];
            for each(var _loc7_ in param2)
            {
               _loc5_ = _loc7_;
               _loc7_;
               _loc6_ = {
                  "charId":_loc5_.charId,
                  "channelId":_loc5_.channelId,
                  "jobId":_loc5_.jobId,
                  "charLevel":_loc5_.charLevel,
                  "charName":_loc5_.charName,
                  "banghuiName":_loc5_.banghuiName,
                  "charTitle":_loc5_.charTitle
               };
               _loc4_.push(_loc6_);
            }
            if(_loc3_.troopWindow)
            {
               _loc3_.troopWindow.setNearCharsData(_loc4_);
            }
         }
         else if(param1 == 4)
         {
            _loc3_.showShuangxiuWindow();
            if(_loc3_.selectPlayerWindowInShuangxiuWindow)
            {
               _loc3_.selectPlayerWindowInShuangxiuWindow.setData(param2);
               _loc3_.selectPlayerWindowInShuangxiuWindow.setEnabledBtn();
            }
         }
         else if(param1 == 100)
         {
            FamillyManager.getInstance().searchPlayerResult(param2);
         }
      }
      
      public function onShowStatusInfo() : void
      {
      }
      
      public function requestEnlargeStorage(param1:Boolean = false) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestSkillLearn(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.skillChangeProcessor.requestLearnSkill(param1);
         }
      }
      
      public function onOpenPvp_warfieldStat(param1:int, param2:String, param3:int) : void
      {
         API.ui.content.onOpenPvp_warfieldStat(param1,param2,param3);
      }
      
      public function onAddNewCharacterEntry(param1:CharacterEntry) : void
      {
      }
      
      public function requestBaoxiangStart() : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestBaoxiangStart();
         }
      }
      
      private function __fuben__() : void
      {
      }
      
      public function requestQueryMapFlagList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.mapFlagProcessor.requestQueryMapFlagList();
         }
      }
      
      public function requestWarBag_commonToWar(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warBagProcessor.requestWarBag_commonToWar(param1,param2);
         }
      }
      
      public function onPaiHang_hideResult(param1:int, param2:int, param3:Array) : void
      {
         KuaFuManager.getInstance().onPaiHang_hideResult(param1,param2,param3);
      }
      
      public function onUpdateQuestStatusPacket(param1:int, param2:int) : void
      {
         if(param1 != API.world.player.objectId)
         {
            NPCHandler.getInstance().updateQuestStatusPacket(param1,param2);
         }
      }
      
      public function onPetUpdateStats(param1:int, param2:Number, param3:PetStatItemList) : void
      {
         API.petHandler.onPetUpdateStats(param1,param2,param3);
      }
      
      public function requestPetAttack(param1:PetAttackInfo) : void
      {
         if(!this.localTest)
         {
            if(this.channelClient)
            {
               ++SkillHandler.getInstance().fired_not_replay_count;
               this.channelClient.allInOneProcessor.requestPetAttack(param1);
            }
         }
      }
      
      public function requestForgeStrength(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestForgeStrength(param1);
         }
      }
      
      public function requestWashMythAttr(param1:int, param2:int = 1) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestWashMythAttr(param1,param2);
         }
      }
      
      public function requestSelectMythAttr(param1:int, param2:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestSelectMythAttr(param1,param2);
         }
      }
      
      public function requestResetMythWuxing(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestResetMythWuxing(param1);
         }
      }
      
      public function requestResetMythForge(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestResetMythForge(param1);
         }
      }
      
      public function requestInvite(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestInvite(param1);
         }
      }
      
      public function onWarPanel_updateGainInfo(param1:int, param2:int, param3:int, param4:int) : void
      {
         KuaFuManager.getInstance().onWarPanel_updateGainInfo(param1,param2,param3,param4);
      }
      
      public function requestKickBanghuiLeader() : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestKickBanghuiLeader();
         }
      }
      
      public function onWindowNotice(param1:Object) : void
      {
         API.ui.content.createPopupTip(param1);
      }
      
      private function __paihang__() : void
      {
      }
      
      public function onBuddyListUpdate(param1:BuddyEntryList) : void
      {
      }
      
      public function requestStallList(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallList(param1,param2);
         }
      }
      
      public function onPk_challengedReport(param1:BattleReportItem) : void
      {
         PvpManager.getInstance().onPk_challengedReport(param1);
      }
      
      public function onShowPartyInfo(param1:PartyStatus) : void
      {
      }
      
      public function requestLingEquipLingHua(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.lingEquipKaiGuang.requestLingEquipLingHua(param1,param2);
         }
      }
      
      public function onPetEvulutionUp(param1:CocoPet) : void
      {
         API.petHandler.onPetEvulutionUp(param1);
      }
      
      public function requestPetLearnSkill(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetLearnSkill(param1,param2);
         }
      }
      
      public function onCard_NodeInfo(param1:int, param2:int, param3:Boolean, param4:Boolean, param5:Array) : void
      {
         if(API.ui.content.guwanshouji)
         {
            API.ui.content.guwanshouji.onCard_NodeInfo(param1,param2,param3,param4,param5);
         }
      }
      
      private function __chengjiu__() : void
      {
      }
      
      public function onShowNotes(param1:Array) : void
      {
         var _loc2_:NoteInfo = null;
         var _loc3_:String = null;
         var _loc4_:Date = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         for each(_loc2_ in param1)
         {
            _loc3_ = _loc2_.from;
            _loc4_ = TimeAD.timestampToDate(_loc2_.timestamp);
            _loc6_ = _loc2_.noteid;
            _loc5_ = _loc2_.message;
         }
         if(param1.length > 0)
         {
         }
      }
      
      public function requestAcceptTradeInvitation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestAcceptTradeInvitation(param1);
         }
      }
      
      public function requestPveEnter(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.pveProcessor.requestPveEnter(param1);
         }
      }
      
      public function requestMoneySell_buy(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.moneySellProcessor.requestMoneySell_buy(param1,param2,param3);
         }
      }
      
      public function requestCopy_conform(param1:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.copyProcessor.requestCopy_conform(param1);
         }
      }
      
      public function on_cancelJinShuState(param1:int) : void
      {
         MuVsXiaoHandler.getInstance().setJinshuEffect(param1,0,false);
      }
      
      public function onChengJiu_updateItem(param1:int, param2:int, param3:Boolean, param4:int) : void
      {
         if(param3)
         {
            API.ui.content.showDachengEffor();
            if(API.ui.content.dachengEffor)
            {
               API.ui.content.dachengEffor.setData(param1,param2,param4);
            }
            if(API.ui.content.efforDesignationWindow)
            {
               API.ui.content.efforDesignationWindow.setYiwanchengEffor(param1,param2);
            }
         }
      }
      
      public function onOpenPvp_equipCrash(param1:Array) : void
      {
         EquipManager.getInstance().onOpenPvp_equipCrash(param1);
      }
      
      public function onSecondLevelPassword_passwordReusltFirstTime(param1:int) : void
      {
         if(param1 == 1)
         {
            API.ui.content.reverseDisplay(UIConfig.SETPASSWORD_PANE2);
         }
      }
      
      public function requestSummonAttack(param1:SummonAttackInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestSummonAttack(param1);
         }
      }
      
      public function requestSpirit_learnAll() : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_learnAll();
         }
      }
      
      public function onBackChannel(param1:int) : void
      {
         this.onChangeChannel(this._chanelIp,this._channelPort,this._channelId,param1,0);
         this._exitBattleIng = true;
      }
      
      public function onLunHuiYan_stageupResult(param1:int, param2:Boolean) : void
      {
         LunHuiYanManager.getInstance().onLunHuiYan_stageupResult(param1,param2);
      }
      
      public function Tutor_requestRefuseStudent(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestRefuseStudent(param1);
         }
      }
      
      public function onServerIp(param1:String, param2:int, param3:int, param4:int, param5:int) : void
      {
         if(this.loginClient != null)
         {
            try
            {
               this.loginClient.loginListener = null;
               if(this.loginClient.connected)
               {
                  this.loginClient.disconnect();
               }
            }
            catch(error:Error)
            {
            }
            this.loginClient = null;
         }
         _logger.debug("server = {0}:{1}, clientId = {2}",param1,param2,param3);
         this._chanelIp = param1;
         this._channelPort = param2;
         this._channelId = param4;
         this.serverIPChannelId = param4;
         this.serverIPTimeStamp = param5;
         this.serverIPTime = getTimer();
         this.charIdSelected = param3;
         this.channelClient = null;
         this.channelClient = new ChannelClient(param1,param2);
         this.channelClient.macAddress = LocalGUID.getMacAddress();
         this.channelClient.channelListener = this;
         this.channelClient.connect();
      }
      
      public function onSpirit_moveSpiritItem(param1:int, param2:int) : void
      {
         YiZhiManager.getInstance().onSpirit_moveSpiritItem(param1,param2);
      }
      
      public function onShowItemGain(param1:ItemGainInfo) : void
      {
         API.ui.showItemGain(param1.itemId);
      }
      
      public function onShowCouponRedeemedItem(param1:int) : void
      {
      }
      
      public function onUpdateInventorySlot(param1:UpdateInventorySlotInfo) : void
      {
         ItemManager.getInstance().updateInventorySlot(param1);
      }
      
      public function onLunHuiYan_sorbJingHun(param1:int, param2:int) : void
      {
         new LunhuiyanJingpoEffect(param1,param2);
      }
      
      public function requestMinxin_cancel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_cancelQuest();
         }
      }
      
      public function requestCashItemInfo(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCashItemInfo(param1,param2);
         }
      }
      
      public function requestUserBalanceDraw(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestUserBalanceDraw(param1);
         }
      }
      
      public function onMonsterCarnivalPartyCp(param1:int, param2:int, param3:int) : void
      {
         _logger.debug("onMonsterCarnivalPartyCp currCp = {0}, totalCp = {1}, team = {2}",param2,param3,param1);
      }
      
      public function onOpenPvp_flagwarStartUnprotected(param1:int, param2:int) : void
      {
         PVPHandler.getInstance().addFlagNoProtection(param1,param2);
      }
      
      public function onOtherBuddyAddedYou(param1:BuddyEntry) : void
      {
      }
      
      public function onShowPartiesOnMap(param1:Array) : void
      {
         var _loc3_:PartyStatus = null;
         var _loc4_:* = undefined;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc2_:Array = [];
         for each(var _loc7_ in param1)
         {
            _loc3_ = _loc7_;
            _loc7_;
            _loc5_ = this.getLeaderData(_loc3_.leaderId,_loc3_.partyCharacters);
            if(_loc5_)
            {
               _loc6_ = {
                  "troopId":_loc3_.partyId,
                  "leaderId":_loc3_.leaderId,
                  "leaderName":_loc5_.partyCharName,
                  "averageLevel":this.getTroopAverageLevel(_loc3_.partyCharacters),
                  "manifesto":_loc3_.partyName,
                  "members":this.getPartyMembers(_loc3_.partyCharacters)
               };
               _loc2_.push(_loc6_);
            }
         }
         _loc4_ = API.ui.content.troopWindow;
         if(_loc4_)
         {
            _loc4_.setNearTroopsData(_loc2_);
         }
      }
      
      public function onMagicAttack(param1:AttackInfo) : void
      {
      }
      
      public function onUpdateWeeklyGift(param1:Dictionary, param2:int) : void
      {
      }
      
      public function requestSelectCharacter(param1:int) : void
      {
         this.charIdSelected = param1;
         if(this.loginClient)
         {
            this.loginClient.loginProcessor.requestSelectCharacter(param1);
         }
      }
      
      public function onUpdateMaiStatus(param1:int, param2:int, param3:int) : void
      {
         JingMaiSource.getInstance().updateMai(param1,param2,param3);
      }
      
      public function onVip_updateStatus(param1:Object) : void
      {
         API.ui.content.onVip_updateStatus(param1);
      }
      
      public function onVip_sweepResult(param1:Object) : void
      {
         API.ui.content.onVip_sweepResult(param1);
      }
      
      public function onVip_pveSweepResult(param1:Object) : void
      {
         API.ui.content.onVip_pveSweepResult(param1);
      }
      
      public function onMobSkillInfo(param1:MobSkillInfo) : void
      {
         AttackHandler.getInstance().addMobSkill(param1);
      }
      
      public function onCzHuodong_updateFCStatus(param1:Object) : void
      {
         API.dataCenter.firstCZData = param1;
         if(API.ui.content.prizeWindow)
         {
            API.ui.content.prizeWindow.onCzHuodong_updateFCStatus();
         }
      }
      
      public function requestQueryPartyInMap() : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestQueryPartyInMap();
         }
      }
      
      public function Friend_requestAcceptFriend(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestAcceptFriend(param1);
         }
      }
      
      public function requestSecondLevelPassword_sendQuestionsAndAnswers(param1:String, param2:String, param3:String, param4:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.sendQuestionsAndAnswers(param1,param2,param3,param4);
         }
      }
      
      public function onPlayerShopItemUpdate(param1:Array) : void
      {
         _logger.debug("onPlayerShopItemUpdate = {0}",ObjectUtil.toString(param1));
      }
      
      public function onFriend_acceptFriendApply(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_acceptFriendApply(param1);
      }
      
      public function onPk_panelInfo(param1:int, param2:Array, param3:Array, param4:PkCharInfo) : void
      {
         PvpManager.getInstance().onPk_panelInfo(param1,param2,param3,param4);
      }
      
      public function onFriend_deleteTaMsg(param1:Object) : void
      {
         ConsorPaneController.getInstance().deleteMsg(param1.msgId);
      }
      
      public function onLocalPk_beginCountDown(param1:int) : void
      {
         JueDouManager.getInstance().onLocalPk_beginCountDown(param1);
      }
      
      public function requestQueryBanghuiBossTime(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestQueryBanghuiBossTime(param1);
         }
      }
      
      public function onBuddyCharNotExist() : void
      {
      }
      
      public function requestSpirit_bagExtend(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_bagExtend(param1);
         }
      }
      
      public function onLianzhanCount(param1:int) : void
      {
         if(param1 == 0)
         {
            API.ui.content.lianzhanMC.setVisible(false);
         }
         else
         {
            API.ui.content.lianzhanMC.setCount(param1);
         }
      }
      
      public function onPetRemoveEquip(param1:int, param2:Number, param3:int) : void
      {
         API.petHandler.onPetRemoveEquip(param1,param2,param3);
      }
      
      public function requestAnQi_StageUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.anqiProcessor.requestAnQi_StageUp();
         }
      }
      
      public function onSkillEffectInfo(param1:SkillEffectInfo) : void
      {
      }
      
      public function onSecondLevelPassword_requestModifyPasswordResult(param1:int) : void
      {
         TwoPasswordManager.updateCount = param1;
         API.ui.content.reverseDisplay(UIConfig.UPDATEPASSWORD_WINDOW);
         if(API.ui.content.updatePasswordWindow)
         {
            API.ui.content.updatePasswordWindow.updateView();
         }
      }
      
      public function onWarBag_removeItem(param1:int) : void
      {
         KuaFuManager.getInstance().onWarBag_removeItem(param1);
      }
      
      public function onWarPanel_updateBangShenQi(param1:int, param2:String) : void
      {
         KuaFuManager.getInstance().onWarPanel_updateBangShenQi(param1,param2);
      }
      
      public function onKillMonster(param1:int, param2:int) : void
      {
         if(this._pendingMonsterKillIds[param1])
         {
            return;
         }
         if(param2 == 0)
         {
            API.world.monsterHandler.removeMonster(param1,param2);
            return;
         }
         MonsterHandler.getInstance().beginPendingMonsterDeath(param1);
         this._pendingMonsterKillIds[param1] = true;
         this._pendingMonsterKills.push({
            "objectId":param1,
            "animation":param2
         });
         if(this._killMonsterDrainTimer == 0)
         {
            this._killMonsterDrainTimer = setTimeout(this.drainPendingMonsterKills,0);
         }
      }
      
      private function drainPendingMonsterKills() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         this._killMonsterDrainTimer = 0;
         _loc1_ = int(Math.min(KILL_MONSTERS_PER_SLICE,this._pendingMonsterKills.length));
         while(_loc1_ > 0)
         {
            _loc2_ = this._pendingMonsterKills.shift();
            _loc3_ = int(_loc2_.objectId);
            _loc4_ = int(_loc2_.animation);
            delete this._pendingMonsterKillIds[_loc3_];
            API.world.monsterHandler.removeMonster(_loc3_,_loc4_);
            _loc1_--;
         }
         if(this._pendingMonsterKills.length > 0)
         {
            this._killMonsterDrainTimer = setTimeout(this.drainPendingMonsterKills,KILL_MONSTER_SLICE_MS);
         }
      }
      
      private function clearPendingMonsterKills() : void
      {
         if(this._killMonsterDrainTimer != 0)
         {
            clearTimeout(this._killMonsterDrainTimer);
            this._killMonsterDrainTimer = 0;
         }
         this._pendingMonsterKills.length = 0;
         this._pendingMonsterKillIds = {};
      }
      
      public function onShowItemChange() : void
      {
      }
      
      public function requestSendNote(param1:int, param2:int, param3:String, param4:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.useCashItemProcessor.requestSendNote(param1,param2,param3,param4);
         }
      }
      
      private function __card_collection() : void
      {
      }
      
      public function onMoveSummon(param1:MoveSummonInfo) : void
      {
      }
      
      public function onPersonMessage(param1:int, param2:Object) : void
      {
      }
      
      public function requestFeedBack(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestFeedBack(param1);
         }
      }
      
      public function onPk_updatePkInfo(param1:PkCharInfo) : void
      {
         PvpManager.getInstance().onPk_updatePkInfo(param1);
      }
      
      public function onNPCTalkYesNo(param1:NPCTalkYesNo) : void
      {
      }
      
      public function onSecondLevelPassword_QAConformResultForDelete(param1:int, param2:int) : void
      {
         TwoPasswordManager.deleteCount = param2;
         if(Boolean(API.ui.content.setPasswordPane3) && param1 == 1)
         {
            API.ui.content.setPasswordPane3.onCloseBtnClick(null);
            API.ui.addNotice(LangUtil.get("TWOPASSWORD_NOTICE_7"));
         }
         else if(Boolean(API.ui.content.setPasswordPane3) && param1 != 1)
         {
            API.ui.content.setPasswordPane3.updateView(TwoPasswordManager.setPasswordPane3_Type3);
            API.ui.addNotice(CN.replaceString(LangUtil.get("TWOPASSWORD_NOTICE_8"),param2));
         }
      }
      
      public function Tutor_requestAcceptStudent(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestAcceptStudent(param1);
         }
      }
      
      public function onSpawnMonster(param1:MonsterSpawnInfo) : void
      {
         API.world.monsterHandler.addMonster(param1);
      }
      
      public function requestSecondLevelPassword_conformDeletePassword(param1:String, param2:String, param3:String, param4:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.conformDeletePassword(param1,param2,param3,param4);
         }
      }
      
      public function onOpenPvp_updateMode(param1:int, param2:int) : void
      {
         var _loc3_:Character = null;
         _loc3_ = CharacterHandler.getInstance().getCharacter(param1);
         if(Boolean(_loc3_) && Boolean(_loc3_.charinfo))
         {
            _loc3_.charinfo.pvpMode = param2;
         }
         if(param1 == World.getInstance().player.objectId)
         {
            PVPHandler.getInstance().pvpMode = param2;
         }
      }
      
      public function requestSecretShopRefresh() : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestSecretShopRefresh();
         }
      }
      
      public function Tutor_requestApplyTutor(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestApplyTutor(param1);
         }
      }
      
      public function requestAcceptInvitation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestAcceptInvitation(param1);
         }
      }
      
      public function onLocalPk_result(param1:Boolean, param2:int, param3:int) : void
      {
         JueDouManager.getInstance().onLocalPk_result(param1,param2,param3);
      }
      
      public function requestJadeInlay(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestJadeInlay(param1,param2);
         }
      }
      
      public function onPartyExpel(param1:int, param2:String, param3:PartyStatus) : void
      {
         RelationShipHandler.getInstance().onPartyExpel(param1,param2,param3);
      }
      
      public function requestChatMessage(param1:ChatMessage) : void
      {
         if(this.channelClient)
         {
            this.channelClient.chatProcessor.requestChatMessage(param1);
         }
      }
      
      public function requestPetRewash(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetRewash(param1,param2);
         }
      }
      
      public function requestExtendPetLimit(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestExtendPetLimit(param1);
         }
      }
      
      public function requestPetChat(param1:Number, param2:int, param3:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetChat(param1,param2,param3);
         }
      }
      
      public function onCompleteQuest(param1:int, param2:Number) : void
      {
         var _loc3_:String = TimeAD.timestampToString(param2);
         _logger.debug("onCompleteQuest, questId = {0}, time = {1}",param1,_loc3_);
         QuestDataManager.getInstance().finishedQuest(param1,_loc3_);
         this.requestCanStartQuestInfo();
      }
      
      public function onBuddyBanListUpdate(param1:BuddyEntryList) : void
      {
      }
      
      public function requestDeleteChar(param1:int) : void
      {
         if(this.loginClient)
         {
            this.loginClient.loginProcessor.requestDeleteChar(param1,"");
         }
         else
         {
            this.onDeleteChar(false);
         }
      }
      
      public function onBanghuiCharOffline(param1:Object) : void
      {
         FamillyManager.getInstance().onMemberOffline(param1);
      }
      
      public function onShowNpcTriggerPanel(param1:int, param2:int) : void
      {
         var _loc3_:* = API.ui.content;
         switch(param2)
         {
            case 1:
               _loc3_.showEquipStrengthWindow();
               break;
            case 2:
               _loc3_.showEquipUpgradeWindow();
               break;
            case 3:
               API.ui.content.showStoneWindowWithType(0);
               break;
            case 4:
               _loc3_.setDOShow(UIConfig.WASH_POINT_WINDOW_F,true);
               break;
            case 5:
               _loc3_.setDOShow(UIConfig.GU_WAN_SHOU_JI_WINDOW_F,true);
               if(_loc3_.guwanshouji)
               {
                  _loc3_.guwanshouji.setTreeData();
               }
               break;
            case 6:
               _loc3_.showBailianWindow();
               this.requestPvePlayerInfo();
               break;
            case 7:
               _loc3_.showYuLianJinJieWindow(0);
               break;
            case 8:
               API.ui.content.showTreasureBoxWindow();
               break;
            case 9:
               API.ui.content.showStoneWindowWithType(1);
               break;
            case 10:
               this.requestExchange_listAll();
               API.ui.content.showExchageShopWindow();
               break;
            case 11:
               API.ui.content.showBeastBadgeCreateWindow();
               break;
            case 50:
               LingQiManager.getInstance().showLingQiJieShao();
               break;
            case 51:
               API.ui.content.showDuiHuanWindow();
               break;
            case 61:
               API.ui.content.showRenJuDuiHuanWindow();
               break;
            case 60:
               API.ui.content.showTransformCardSwapWindow();
               break;
            case 102:
               API.ui.content.showTransformCardSpecialSwapWindow();
               break;
            case 100:
               API.ui.content.showJobTransferWindow();
               break;
            case 101:
               API.ui.content.showEquipConvertWindow();
         }
      }
      
      public function onTradeConfirmation() : void
      {
         if(API.ui.content.tradeWindow)
         {
            API.ui.content.tradeWindow.lockTrade();
         }
      }
      
      public function requestJieYin_EatUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.jieyinProcessor.requestJieYin_EatUp();
         }
      }
      
      public function onPlayerHpInfo(param1:int, param2:int, param3:int) : void
      {
         if(param1 == API.player.objectId)
         {
            return;
         }
         CharacterHandler.getInstance().getCharacter(param1).setHpBarValue(param3,param2);
         CharacterHandler.getInstance().getCharacter(param1).showHpBar(true);
      }
      
      public function requestCanStartQuestInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestCanStartQuestInfo();
         }
      }
      
      public function onUpdateEquipSlot(param1:UpdateEquipSlotInfo) : void
      {
         var _loc2_:ItemData = ItemFactory.IItem2ItemData(param1.item);
         var _loc3_:* = API.ui.content;
         if(param1.position > 0)
         {
            API.dataCenter.updateCommonItems(param1.item);
            if(API.ui.content.itemFrame.parent)
            {
               API.ui.content.itemFrame.setSingleData(_loc2_);
            }
            if(_loc2_ is EqpData)
            {
               if(_loc2_.stageup120Persent > 0)
               {
                  EquipJinJieManager.getInstance().shengJie120(_loc2_);
               }
            }
         }
         else if(param1.position == EquipmentPosition.LingQi)
         {
            API.dataCenter.updateSpecialEquipItem(param1.item,API.dataCenter.lingQiItems);
            if(_loc3_.charWindow)
            {
               _loc3_.charWindow.setEquipSingleLingQiData(_loc2_);
            }
         }
         else if(param1.position == EquipmentPosition.RenJu)
         {
            API.dataCenter.updateSpecialEquipItem(param1.item,API.dataCenter.renJuItems);
            if(_loc3_.charWindow)
            {
               _loc3_.charWindow.setEquipSingleRenJuData(_loc2_);
            }
         }
         else
         {
            API.dataCenter.updateEquipItem(param1.item);
            if(_loc3_.charWindow)
            {
               _loc3_.charWindow.updateEquipSingleData(_loc2_);
            }
            if(_loc2_.endure == 0 && (!this.curUpdateEquipItem || this.curUpdateEquipItem && _loc2_.id != this.curUpdateEquipItem.id))
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_REPAIR_EQUIP,_loc2_);
               this.curUpdateEquipItem = _loc2_;
            }
         }
         EquipManager.getInstance().onItemDataChanged();
      }
      
      public function onPetUpdateAllSkills(param1:int, param2:Number, param3:Array) : void
      {
         API.petHandler.onPetUpdateAllSkills(param1,param2,param3);
      }
      
      public function requestBanghuiChangeLeader(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeLeader(param1);
         }
      }
      
      private function __pet_request__() : void
      {
      }
      
      public function requestJuBanMarry(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestJuBanMarry(param1,param2);
         }
      }
      
      public function onCancelMonsterStatus(param1:int, param2:Array) : void
      {
         MonsterHandler.getInstance().cancelMonsterStatus(param1,param2);
      }
      
      public function requestFudaiGain() : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestFudaiGain();
         }
      }
      
      public function requestWarPanel_getGainInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_getGainInfo();
         }
      }
      
      public function requestSpirit_openPanel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_openPanel();
         }
      }
      
      public function onLingEquipHeChengResult(param1:int) : void
      {
      }
      
      public function onRenJuKaiGuangResult(param1:int) : void
      {
         RenJuManager.getInstance().onRenJuKaiGuangResult(param1);
      }
      
      public function onRenJuHeChengResult(param1:int) : void
      {
      }
      
      public function requestBaoXiang_getAll(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.baoxiangProcessor.requestBaoXiang_getAll(param1);
         }
      }
      
      public function PK_searchHeroPaiHang() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_searchHeroPaiHang();
         }
      }
      
      public function onLockUI(param1:int) : void
      {
      }
      
      public function onCharacterList(param1:CharacterEntryList, param2:int) : void
      {
      }
      
      public function onBanghuiShopData(param1:Object) : void
      {
         FamillyShopManager.getInstance().setItems(param1);
      }
      
      public function requestOpenPlayerShop() : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestSpirit_sellOne(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_sellOne(param1);
         }
      }
      
      public function onPetCreate(param1:CocoPet) : void
      {
         PetDataManage.getInstance().addPet(param1);
         var _loc2_:PetWindow = API.ui.content.petWindow;
         if(!_loc2_)
         {
            return;
         }
         if(_loc2_.currentPet == 0)
         {
            _loc2_.selectedPet(param1.uniqueId);
         }
         else
         {
            _loc2_.updateShouLanList();
         }
      }
      
      public function onApplyMonsterStatus(param1:int, param2:CocoBuffStatList, param3:int) : void
      {
         var buffStat:CocoBuffStat = null;
         var objectId:int = param1;
         var buffStatList:CocoBuffStatList = param2;
         var delay:int = param3;
         try
         {
            MonsterHandler.getInstance().applyMonsterStatus(objectId,buffStatList,delay);
         }
         catch(e:Error)
         {
            for each(buffStat in buffStatList)
            {
            }
         }
      }
      
      public function onSpawnSpecialMapobject(param1:SpawnSpecialMapobjectInfo) : void
      {
      }
      
      public function buildMapNow() : void
      {
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         var _loc7_:Portal = null;
         var _loc1_:int = this._tempWarpToMapInfo.mapId;
         var _loc2_:int = this._tempWarpToMapInfo.spawnPoint;
         API.world.visible = false;
         API.ui.content.visible = false;
         API.map.setMiniMap(_loc1_);
         SamllMapSwaper.getInstance().urlNowMap = PicTool.getMiniMapUrl(_loc1_);
         SamllMapSwaper.getInstance().mapClassName = PicTool.getMiniMapClassName(_loc1_);
         if(_loc2_ == 128)
         {
            API.world.buildMapPosition(_loc1_,this._tempWarpToMapInfo.posX,this._tempWarpToMapInfo.posY);
         }
         else
         {
            API.world.buildMap(_loc1_,_loc2_);
         }
         SwfCal.getInstance().skillInfoList = null;
         SwfCal.getInstance().mapData = API.map.data;
         API.world.maploading = true;
         var _loc3_:* = API.ui.content;
         var _loc4_:Object = PicTool.getMiniMap(API.map.data.idGetData);
         if(null == _loc4_)
         {
            _loc3_.setDOShow2(_loc3_.smallMapWindow,false);
         }
         else
         {
            _loc3_.setDOShow2(_loc3_.smallMapWindow,true);
            _loc5_ = API.map.data.getPortalsByFilter({"pt":2});
            _loc6_ = null;
            if(_loc5_)
            {
               _loc6_ = [];
               for each(_loc7_ in _loc5_)
               {
                  _loc6_.push({
                     "name":StringTool.getMapString(_loc7_.tm),
                     "x":_loc7_.x,
                     "y":_loc7_.y
                  });
               }
            }
            _loc3_.smallMapWindow.setMap(_loc4_,_loc6_);
         }
         this.swapMap();
      }
      
      public function onCashCategoryGoodList(param1:int, param2:Array) : void
      {
         var _loc3_:* = API.ui.content.cashShopWindow;
         if(_loc3_)
         {
            _loc3_.setCashShopBodyData(param1,ItemFactory.cashItemListToArray(param2));
         }
      }
      
      public function requestStrength(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestStrength(param1,param2);
         }
      }
      
      public function onBanghuiContriList(param1:Object) : void
      {
         FamillyManager.getInstance().updateGongXianInfo(param1);
      }
      
      public function requestChangeAptitude(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestChangeAptitude(param1,param2);
         }
      }
      
      public function requestPetAutoPot(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetAutoPot(param1,param2);
         }
      }
      
      public function onCooperatorItem(param1:int) : void
      {
         API.ui.content.smallMapWindow.onCooperatorItem(param1);
      }
      
      public function requestSendMessageInMessenger(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.messengerProcessor.requestSendMessageInMessenger(param1);
         }
      }
      
      public function onWhisperReply(param1:WhisperReply) : void
      {
         if(!param1.success)
         {
            API.ui.content.chatPane.addSendWhisperFailWarning(param1.targetPlayerName);
         }
      }
      
      public function onWarPanel_updateExpRateInWar(param1:int) : void
      {
         KuaFuManager.getInstance().onWarPanel_updateAreaExpRate(param1);
      }
      
      public function onShowReturnActivityIcon(param1:int) : void
      {
         OldPlayerActivityManager.getInstance().onShowReturnActivityIcon(param1);
      }
      
      public function onBangHuiBoss_showRoundPrize(param1:int) : void
      {
         API.ui.content.showFamillyBossTip(param1);
      }
      
      public function onPk_updateBattleReports(param1:Array) : void
      {
         PvpManager.getInstance().onPk_updateBattleReports(param1);
      }
      
      public function onWarpToMap(param1:WarpToMapInfo) : void
      {
         this._tempWarpToMapInfo = param1;
         API.dataCenter.updateByWarpToMapInfo(param1);
         this.clearPendingMonsterKills();
         API.world.clearMap();
         var _loc2_:int = param1.mapId;
         var _loc3_:int = param1.spawnPoint;
         if(API.world.weatherClearMapMemory(API.map.data.id,_loc2_))
         {
            API.world.clearMapMemory();
         }
         this.buildMapNow();
         PvpManager.getInstance().onEnterMap(_loc2_);
      }
      
      public function onUpdateCharAttackColor(param1:int, param2:int) : void
      {
         CharacterHandler.getInstance().onUpdateCharAttackColor(param1,param2);
      }
      
      public function onMuyeBattle_popEnterIcon(param1:int, param2:int) : void
      {
         MuYeDaZhanManager.getInstance().showMuYeDaZhanIcon(param1,param2);
      }
      
      public function onBanghuiMemberData(param1:Object) : void
      {
         FamillyManager.getInstance().onUpdateMemberData(param1);
      }
      
      public function onBuddyCapacityFull() : void
      {
      }
      
      public function requestVip_openMedicine() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_openMedicine();
         }
      }
      
      public function onStorageUpdateItem(param1:IItem) : void
      {
         var _loc2_:ItemData = ItemFactory.IItem2ItemData(param1);
         API.dataCenter.addStorageItem(param1);
         TraceUtil.debugTrace("仓库物品个数 === " + API.dataCenter.storageItemArray.length);
         if(API.ui.content.storageWindow)
         {
            API.ui.content.storageWindow.setSingleData(_loc2_);
         }
      }
      
      public function requestWorldChat(param1:String, param2:* = null) : void
      {
         var _loc3_:ChatMessage = null;
         if(this.channelClient)
         {
            _loc3_ = new ChatMessage(ChatMessageType.WORLD,param1,"",param2);
            this.channelClient.chatProcessor.requestChatMessage(_loc3_);
         }
      }
      
      public function onTradeInvitation(param1:int, param2:String) : void
      {
         var _loc3_:Object = {
            "id":param1,
            "name":param2
         };
         CueManage.getInstance().addMsg(CueGird.TYPE_TRADE,_loc3_);
      }
      
      public function requestMoveToNpcMapPortal(param1:int, param2:int, param3:int, param4:Boolean, param5:Boolean) : void
      {
         if(Boolean(this.channelClient) && this.canTransferPlayer())
         {
            this.channelClient.allInOneProcessor.requestMoveToNpcMapPortal(param1,param2,param3,param4,param5);
         }
      }
      
      public function requestMinxin_getGain() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_getGain();
         }
      }
      
      public function onChengJiu_updateTitle(param1:int, param2:String) : void
      {
         API.dataCenter.curEfforName = param2;
         if(API.ui.content.efforDesignationWindow)
         {
            API.ui.content.efforDesignationWindow.setUseEfforName(param2);
         }
         CharacterHandler.getInstance().showChengJiuTitle(param1,param2);
      }
      
      public function onMuyeBattle_updateTopRanker(param1:int) : void
      {
         MuYeDaZhanManager.getInstance().setFirstTitle(param1);
      }
      
      public function onFriend_receiveTaMsg(param1:Object) : void
      {
         ConsorPaneController.getInstance().setTip(param1);
      }
      
      public function onFriend_sendDongSuccess(param1:Object) : void
      {
      }
      
      public function onUpateShuangbeiState(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         SkillHandler.getInstance().onUpateShuangbeiState(param1,param2,param3,param4,param5);
      }
      
      public function onSecondLevelPassword_QAConformResult(param1:int) : void
      {
         if(param1 == 0)
         {
            API.ui.content.setPasswordPane3.updateView(TwoPasswordManager.setPasswordPane3_Type2);
            API.ui.addNotice(LangUtil.get("TWOPASSWORD_NOTICE_1"));
         }
         else
         {
            API.ui.content.setPasswordPane3.onCloseBtnClick(null);
            API.ui.addNotice(LangUtil.get("TWOPASSWORD_NOTICE_2"));
         }
      }
      
      public function requestCzHuodong_gainFC() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestCzHuodong_gainFC();
         }
      }
      
      public function onSpawnNPC(param1:NPCSpawnInfo) : void
      {
         var _loc3_:* = undefined;
         var _loc2_:Object = PicTool.getNPCObject(param1.npcId);
         if(ObjectAccessor.getFromObject(_loc2_,["info","hideName"]) != 1)
         {
            API.npcHandler.addItem(param1);
            _loc3_ = 0;
            API.ui.content.smallMapWindow.addNpc({
               "name":StringTool.getNpcString(param1.npcId),
               "funcType":_loc3_,
               "id":param1.objectId,
               "x":param1.position.x,
               "y":param1.position.y
            });
         }
      }
      
      public function onShowMonsterHp(param1:int, param2:int) : void
      {
         MonsterHandler.getInstance().showMobHp(param1,param2);
      }
      
      public function requestWarBag_useItem(param1:int, param2:int, param3:Object = null, param4:Boolean = false) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warBagProcessor.requestWarBag_useItem(param1,param2,param3,param4);
         }
      }
      
      public function onWhisperText(param1:WhisperText) : void
      {
      }
      
      public function onOpenPvp_updateShenQiStat(param1:int, param2:Array) : void
      {
         API.characterHandler.updateCharacterShenQiStat(param1,param2);
      }
      
      public function onStoneMergeResponse(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int) : void
      {
         EquipManager.getInstance().onStoneMergeResponse(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      public function onSword_stageupResult(param1:int) : void
      {
      }
      
      public function requestStallAddPetToStall(param1:Number, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallAddPetToStall(param1,param2,param3);
         }
      }
      
      public function onGainMay7thGiftpData(param1:Object) : void
      {
         if(param1)
         {
            API.ui.addNotice(LangUtil.get("TAOBAO_LINGQUCHENGONG"));
         }
         else
         {
            API.ui.addNotice(LangUtil.get("TAOBAO_LINGQUSHIBAI"));
         }
      }
      
      public function onFriend_receiveDivorceRequest(param1:Object) : void
      {
         DataCenter.getInstance().spouseId = 0;
         DataCenter.getInstance().removeCoupleSkills();
      }
      
      public function onFriend_receiveLingQuHongBao(param1:int, param2:int, param3:int, param4:Array) : void
      {
         MarryTableManager.getInstance().receiveLingQuHongBao(param1,param2,param3,param4);
      }
      
      public function requestSetTradeItem(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestSetTradeItem(param1,param2);
         }
      }
      
      public function onUpdateActivityGift(param1:Object) : void
      {
         if(this.checkValue(param1))
         {
            API.ui.content.smallMapWindow.onShandong(true);
            UIConfig.isActivityItemData = true;
         }
         else
         {
            API.ui.content.smallMapWindow.onShandong(false);
            UIConfig.isActivityItemData = false;
         }
         var _loc2_:* = API.ui.content.prizeWindow;
         if(_loc2_)
         {
            _loc2_.setCompensatoryData(param1);
         }
      }
      
      public function requestVip_openStoreByYuanBao() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_openStoreByYuanBao();
         }
      }
      
      public function onShowFudaiInfo(param1:int, param2:ItemNode, param3:Array, param4:int) : void
      {
         var _loc10_:int = 0;
         var _loc11_:ItemNode = null;
         var _loc12_:ItemData = null;
         var _loc5_:Array = [];
         var _loc6_:int = param2.itemid;
         var _loc7_:int = 0;
         while(_loc7_ < param3.length)
         {
            _loc11_ = param3[_loc7_];
            _loc12_ = ItemFactory.IItem2ItemData(_loc11_.item);
            _loc5_.push(_loc12_);
            _loc7_++;
         }
         var _loc8_:* = API.ui.content;
         if(!_loc8_.successWindow)
         {
            _loc8_.reverseDisplay(UIConfig.SUCCESS_WINDOW_F);
         }
         var _loc9_:ItemData = ItemFactory.IItem2ItemData(param2.item);
         if(_loc8_.successWindow)
         {
            _loc8_.successWindow.setData(param1,_loc9_,_loc5_,param4);
         }
      }
      
      public function onCharCocoPoints(param1:int, param2:int) : void
      {
      }
      
      public function onServerStatus(param1:int) : void
      {
         _logger.debug("server status = {0}",param1);
         this.loginClient.loginProcessor.requestCharacterList(this.serverList.serverId,0);
      }
      
      public function onCzHuodong_updateXfStatus(param1:Object) : void
      {
         API.dataCenter.xinFuData = param1;
         API.ui.content.smallMapWindow.onCzHuodong_updateXfStatus(param1);
         if(API.ui.content.prizeWindow)
         {
            API.ui.content.prizeWindow.onCzHuodong_updateXfStatus(param1);
         }
      }
      
      public function requestBuyBanghuiShopItem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestBuyBanghuiShopItem(param1);
         }
      }
      
      public function onRemoveNpc(param1:int) : void
      {
         API.npcHandler.removeItem(param1);
      }
      
      public function onPartyCreated() : void
      {
         RelationShipHandler.getInstance().onPartyCreated();
      }
      
      public function requestStallAddItemToStall(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallAddItemToStall(param1,param2,param3,param4,param5);
         }
      }
      
      public function requestSetTradeCash(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestSetTradeCash(param1);
         }
      }
      
      public function onUpdateMobInvincible(param1:int, param2:Boolean) : void
      {
         MonsterHandler.getInstance().onUpdateMobInvinceble(param1,param2);
      }
      
      public function requestWarBag_removeItem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warBagProcessor.requestWarBag_removeItem(param1);
         }
      }
      
      public function onCopy_showEnterClock(param1:int, param2:int) : void
      {
         if(API.ui.content.remitCoypWindow)
         {
            API.ui.content.remitCoypWindow.onCloseBtnClick(null);
         }
         if(param1 == -100020)
         {
            API.player.player_showCopyEnterClock(0,param2,false,LangUtilCore.get("ENTER_WARCHAMPION_DAOJISHI"));
         }
         else
         {
            API.player.player_showCopyEnterClock(param1,param2);
         }
      }
      
      public function onFriend_divorceSuccess(param1:Object) : void
      {
         var _loc2_:Object = null;
         WeddingWindowController.getInstance().isWedding = false;
         DataCenter.getInstance().spouseId = 0;
         DataCenter.getInstance().removeCoupleSkills();
         _loc2_ = {
            "charId":-1,
            "name":"",
            "face":0,
            "job":-1,
            "hunjieId":-1
         };
         WeddingWindowController.getInstance().Data = _loc2_;
         ConsorPaneController.getInstance().updateConsortPane();
         API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_SHOU_DIVORCE_SUCCEED);
      }
      
      public function onFlag_addFlagToPanel(param1:MapFlagInfo) : void
      {
         FamillyManager.getInstance().onFlag_addFlagToPanel(param1);
      }
      
      public function onTutor_recommendedTutors(param1:Object) : void
      {
         if(!Config.SHITU_OFF)
         {
            CueManage.getInstance().addMsg(CueGird.TYPE_BAISHI,param1);
         }
      }
      
      public function onWarFlag_update(param1:int, param2:int) : void
      {
         BgFlagHandler.getInstance().updateFlag(param1,param2);
      }
      
      public function onForgeAdditive(param1:int, param2:int) : void
      {
         EquipManager.getInstance().onForgeAdditive(param2);
      }
      
      public function onFriend_updateFriendInfo(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_updateFriendInfo(param1);
      }
      
      public function requestDropCocoNuts(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestDropCocoNuts(param1);
         }
      }
      
      public function requestVip_openMedicineForWaSai() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_openMedicineForWaSai();
         }
      }
      
      public function onMoneySell_sellResult(param1:Boolean, param2:int, param3:int, param4:Boolean) : void
      {
         API.ui.content.onGoldSoldReport(param1,param2,param3,param4);
      }
      
      public function requestChangeToOrange(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestChangeToOrange(param1);
         }
      }
      
      public function onXieLunYan_stageupResult(param1:int, param2:Boolean) : void
      {
         TongshuSource.getInstance().onXieLunYan_stageupResult(param1,param2);
      }
      
      public function Tutor_requestAcceptTutor(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestAcceptTutor(param1);
         }
      }
      
      public function onBaoXiang_updateItems(param1:int, param2:ItemList) : void
      {
         API.ui.content.showPrizeBoxPropWindow(param1,param2);
      }
      
      public function onAnQi_updateZhuFu(param1:int) : void
      {
         JingMaiSource.getInstance().onAnQi_updateZhuFu(param1);
      }
      
      public function onPlayerAttackInfo(param1:PlayerAttackInfo) : void
      {
         AttackHandler.getInstance().addAttack(param1);
      }
      
      public function onFriend_addTaSuccess(param1:Object) : void
      {
         var _loc2_:Object = null;
         DataCenter.getInstance().spouseId = param1.charId;
         DataCenter.getInstance().addCoupleSkills(param1.item);
         _loc2_ = {
            "charId":param1.charId,
            "name":param1.name,
            "face":param1.face,
            "job":param1.job,
            "hunjieId":param1.item
         };
         WeddingWindowController.getInstance().setData(_loc2_);
      }
      
      public function onSecondLevelPassword_releaseLockResult(param1:int) : void
      {
         TwoPasswordManager.isunchainLook = param1 == 1 ? true : false;
         if(param1 == 1)
         {
         }
      }
      
      private function __fudai_response__() : void
      {
      }
      
      public function requestChangeChannel(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestChangeChannel(param1);
         }
      }
      
      public function onScrolledItem(param1:ScrolledItemInfo) : void
      {
      }
      
      public function requestChengJiuGainedList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chengjiuProcessor.requestChengJiuGainedList();
         }
      }
      
      public function requestStorageTakeMoney(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestStorageTakeMoney(param1);
         }
      }
      
      public function onCopy_inviteFail(param1:int, param2:int) : void
      {
         if(API.ui.content.remitCoypWindow)
         {
            API.ui.content.remitCoypWindow.onCopy_inviteFail(param1,param2);
         }
      }
      
      public function onWarWorldCup_popFlyNotice(param1:int) : void
      {
         KuaFuManager.getInstance().onWarWorldCup_popFlyNotice(param1);
      }
      
      public function onMinxinShowFlag(param1:int, param2:int) : void
      {
         HuSongQuestManager.getInstance().receiveOtherHuSong(param1,param2);
      }
      
      public function requestSecondLevelPassword_requestDeletePassword() : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.requestDeletePassword();
         }
      }
      
      public function requestGainMay7thGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainMay7thGift();
         }
      }
      
      public function onZidongXiaohao(param1:int, param2:int, param3:int) : void
      {
         API.ui.content.addAutoConsumeBuff(param1,param2,param3);
      }
      
      public function requestChangeLeader(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestChangeLeader(param1);
         }
      }
      
      public function onFlag_startFlagBuff(param1:int, param2:int, param3:int) : void
      {
         SkillHandler.getInstance().addFlagBuff(param1,param2,param3);
      }
      
      public function requestExitTrade() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestExitTrade();
         }
      }
      
      public function onBuddyAdded(param1:BuddyEntry) : void
      {
      }
      
      public function onLianzhanStage(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         API.lianzhanHandler.onLianzhanStage(param1,param2,param3,param4,param5);
      }
      
      public function onStallTeadeLog(param1:String, param2:String, param3:int, param4:int) : void
      {
         StallDataManager.getInstance().onStallTeadeLog(param1,param2,param3,param4);
      }
      
      public function onBanghuiMemberList(param1:Array) : void
      {
         FamillyManager.getInstance().onBanghuiMemberList(param1);
      }
      
      public function requestShopping(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestShopping(param1,param2,param3);
         }
      }
      
      public function Friend_requestBanFriend(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestBanFriend(param1);
         }
      }
      
      public function requestKeyChange(param1:Dictionary) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestKeymapChange(ShortCutFacotry.convert2CocoKeyChange(param1));
         }
      }
      
      public function requestAcceptPartyApplication(param1:int, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestAcceptPartyApplication(param1,param2);
         }
      }
      
      public function requestReturnActivityManyFriendGift(param1:int) : void
      {
         this.channelClient.returnActivityProcessor.requestReturnActivityManyFriendGift(param1);
      }
      
      public function onTargetInfo(param1:TargetInfo) : void
      {
         var _loc4_:Monster = null;
         var _loc5_:Character = null;
         var _loc6_:Flag = null;
         var _loc2_:Object = {};
         _loc2_.id = param1.Id;
         _loc2_.objectId = param1.objectId;
         _loc2_.hp = param1.hp;
         _loc2_.maxHp = param1.maxHp;
         _loc2_.mp = param1.mp;
         _loc2_.maxMp = param1.maxMp;
         if(param1.type == 0)
         {
            _loc4_ = MonsterHandler.getInstance().monsters[param1.objectId];
            if(_loc4_ == null || _loc4_.mobInfo == null)
            {
               return;
            }
            _loc2_.type = 0;
            _loc2_.name = _loc4_.getMobName();
            _loc2_.level = _loc4_.mobInfo.level;
            _loc2_.jingying = _loc4_.jingyings;
            if(_loc4_ is PlayerMonster)
            {
               _loc2_.face = (_loc4_ as PlayerMonster).playerSpawnInfo.face;
               _loc2_.type = 4;
            }
            _loc2_.mp = 1;
            _loc2_.maxMp = 1;
         }
         else if(param1.type == 1)
         {
            _loc5_ = CharacterHandler.getInstance().getCharacter(param1.objectId);
            if(!_loc5_)
            {
               return;
            }
            _loc2_.type = 1;
            _loc2_.name = _loc5_.charinfo.name;
            _loc2_.level = _loc5_.charinfo.level;
            _loc2_.jobId = _loc5_.charinfo.job;
            _loc2_.gender = _loc5_.charinfo.look.gender;
            _loc2_.face = _loc5_.charinfo.look.face;
            _loc2_.objid = param1.objectId;
         }
         else if(param1.type == 2)
         {
            _loc6_ = FlagHandler.getInstance().getFlag(param1.objectId);
            if(!_loc6_)
            {
               return;
            }
            _loc2_.type = 3;
            _loc2_.name = _loc6_.info.flag_name + "[" + LangUtil.get("FAMILY_FLAG_LEVEL").replace("%1",_loc6_.info.flag_level) + "]";
            _loc2_.level = param1.Id;
         }
         var _loc3_:* = API.ui.content;
         _loc3_.setDOShow2(_loc3_.detailsWindow,true);
         _loc3_.detailsWindow.setData(_loc2_);
      }
      
      public function onShowBaoxiangWindow() : void
      {
      }
      
      public function requestWarWorldcup_getWinnerInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.getWinnerInfo(param1);
         }
      }
      
      private function _buff() : void
      {
      }
      
      public function requestYueLi_buy() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestYueLi_buy();
         }
      }
      
      public function requestSecondLevelPassword_queryFirstTime() : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.queryFirstTime();
         }
      }
      
      public function onUserBalance(param1:int, param2:int) : void
      {
      }
      
      public function onOpenPvp_warfieldEnterBuff(param1:int) : void
      {
         PVPHandler.getInstance().addWarFieldBuff(param1);
      }
      
      public function onSkillCooldown(param1:int, param2:int) : void
      {
      }
      
      public function onTradePetRemove(param1:int, param2:CocoPet) : void
      {
         TraceUtil.debugTrace("删除宠物");
      }
      
      public function onWar3V3_updateEnteringStat(param1:int, param2:int) : void
      {
         if(API.ui.content.remitKuafu3v3Window)
         {
            API.ui.content.remitKuafu3v3Window.updateEnteringStat(-1,param1,param2);
         }
      }
      
      public function Friend_requestUpgradeJade(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestUpgradeJade(param1);
         }
      }
      
      public function onPartyNotExist(param1:int) : void
      {
      }
      
      public function onReceiveReduceFame(param1:String) : void
      {
      }
      
      public function onTutor_requestStudent(param1:Object) : void
      {
         ShituListManage.getIntance().onTutor_requestStudent(param1);
      }
      
      public function onCashHotGoodList(param1:int, param2:Array) : void
      {
      }
      
      public function onBanghuiExpelMember(param1:Object) : void
      {
         FamillyManager.getInstance().fireMemberResult(param1);
      }
      
      public function requestWarBag_moveInWar(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warBagProcessor.requestWarBag_moveInWar(param1,param2);
         }
      }
      
      public function onMuyeBattle_enterPlayer(param1:MuYeBattlePlayerInfo) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_enterPlayer(param1);
      }
      
      public function onWarPanel_updateWarChampionList(param1:Array) : void
      {
         KuaFuManager.getInstance().onWarPanel_updateWarChampionList(param1);
      }
      
      private function __fudai_request__() : void
      {
      }
      
      public function onEnlargeSlotResult(param1:int, param2:int, param3:int) : void
      {
         _logger.debug("invType = {0}, slotLimit = {1}, result = {2}",param1,param2,param3);
         if(param3 == 0)
         {
            API.dataCenter.resetItemFrameSlotNum(param2);
            if(API.ui.content.itemFrame.parent)
            {
               API.ui.content.itemFrame.addSlotsCount(param2);
            }
         }
      }
      
      public function requestSetTradeCocoNuts(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestSetTradeCocoNuts(param1);
         }
      }
      
      public function requestEnterCashShop() : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestReturnActivityCheckInGift(param1:int) : void
      {
         this.channelClient.returnActivityProcessor.requestReturnActivityCheckInGift(param1);
      }
      
      public function onCharConfig(param1:Object) : void
      {
         var _loc5_:Dictionary = null;
         var previousMapData:Object = null;
         var currentMapId:String = null;
         var previousMapBgm:Object = null;
         var nextMapBgm:Object = null;
         var _loc2_:* = API.ui.content;
         var _loc3_:CharacterConfig = CharacterConfig.getInstance();
         previousMapData = _loc3_.mapData;
         var _loc4_:GuaJiSettingInfoData = GuaJiSettingInfoData.fromObject(param1);
         SysCfg.getInstance().guajiConfig = _loc4_;
         _loc3_.updateGuaji(_loc4_);
         TargetHandler.getInstance().setDefaultSkill(_loc3_.autoSkillId,false);
         if(API.ui.content.guajiWindow)
         {
            API.ui.content.guajiWindow.setData(_loc3_);
         }
         API.ui.content.charactorInfoPane.setReplyMpAndHp(_loc3_.auotReplyHpValue,_loc3_.auotReplyMpValue);
         GuajiHandler.getInstance().setConfig();
         _loc3_.keyData = param1.keyData;
         var _loc6_:Dictionary = KeyDef.objToDict(param1.keyData);
         if(Boolean(_loc6_) && BaseUtil.getDictionaryLength(_loc6_) > 0)
         {
            _loc5_ = _loc6_;
         }
         else
         {
            _loc5_ = GameKey.getDefaultKeyData();
            this.requestKeyChange(_loc5_);
         }
         API.dataCenter.keyMap = _loc5_;
         _loc3_.initKeySchemes(param1.keySchemes,_loc5_,int(param1.activeKeyScheme));
         if(_loc2_.keyboardFrame)
         {
            _loc2_.keyboardFrame.setData(_loc5_);
         }
         _loc2_.menuPane.setToolTip(_loc5_);
         _loc2_.menuPane.shortcutColumnPane.setInitData(KeyDef.getShortcutKeyData(_loc5_));
         if(API.player)
         {
            API.player.initCombo();
         }
         _loc3_.forbidWhisper = param1.forbidWhisper;
         _loc3_.forbidAddFriend = param1.forbidAddFriend;
         _loc3_.forbidTradeInvite = param1.forbidTradeInvite;
         _loc3_.forbidFamilyInvite = param1.forbidFamilyInvite;
         _loc3_.forbidTroopInvite = param1.forbidTroopInvite;
         _loc3_.closeCommitQuest = param1.closeCommitQuest;
         _loc3_.hideCharAnimation = param1.hasOwnProperty("hideCharAnimation") && Boolean(param1.hideCharAnimation);
         _loc3_.hideCharName = param1.hasOwnProperty("hideCharName") && Boolean(param1.hideCharName);
         _loc3_.hideOthersSkillEffect = param1.hasOwnProperty("hideOthersSkillEffect") && Boolean(param1.hideOthersSkillEffect);
         _loc3_.forbidEarthQuake = param1.hasOwnProperty("forbidEarthQuake") && Boolean(param1.forbidEarthQuake);
         _loc3_.forbidHeartBreak = param1.hasOwnProperty("forbidHeartBreak") && Boolean(param1.forbidHeartBreak);
         _loc3_.hideQuestTrackPane = param1.hasOwnProperty("hideQuestTrackPane") && Boolean(param1.hideQuestTrackPane);
         _loc3_.hideTroopInfoPane = param1.hasOwnProperty("hideTroopInfoPane") && Boolean(param1.hideTroopInfoPane);
         _loc3_.forbidMapBackgoundMusic = param1.hasOwnProperty("forbidMapBackgoundMusic") && Boolean(param1.forbidMapBackgoundMusic);
         _loc3_.forbidActionVoice = param1.hasOwnProperty("forbidActionVoice") && Boolean(param1.forbidActionVoice);
         _loc3_.bgmVolume = param1.hasOwnProperty("bgmVolume") && !isNaN(Number(param1.bgmVolume)) ? Math.max(0,Math.min(1,Number(param1.bgmVolume))) : 1;
         _loc3_.sfxVolume = param1.hasOwnProperty("sfxVolume") && !isNaN(Number(param1.sfxVolume)) ? Math.max(0,Math.min(1,Number(param1.sfxVolume))) : 1;
         _loc3_.isCloseLingQiTeXiao = param1.hasOwnProperty("isCloseLingQiTeXiao") && Boolean(param1.isCloseLingQiTeXiao);
         _loc3_.simplifiedChinese = !param1.hasOwnProperty("simplifiedChinese") || Boolean(param1.simplifiedChinese);
         _loc3_.hidePetTransformAppearance = param1.hidePetTransformAppearance;
         _loc3_.splitEquipExtraTooltip = param1.hasOwnProperty("splitEquipExtraTooltip") ? Boolean(param1.splitEquipExtraTooltip) : true;
         _loc3_.equipExtraTooltipColumns = param1.hasOwnProperty("equipExtraTooltipColumns") && int(param1.equipExtraTooltipColumns) == 3 ? 3 : 4;
         _loc3_.mapData = param1.hasOwnProperty("mapData") && param1.mapData != null ? param1.mapData : {};
         if(API.world && API.world.map && API.world.map.data)
         {
            currentMapId = String(API.world.map.data.id);
            previousMapBgm = previousMapData && previousMapData._mapBgmChoices ? previousMapData._mapBgmChoices[currentMapId] : null;
            nextMapBgm = _loc3_.mapData && _loc3_.mapData._mapBgmChoices ? _loc3_.mapData._mapBgmChoices[currentMapId] : null;
            if(String(previousMapBgm) != String(nextMapBgm))
            {
               API.world.playBGM();
            }
            this.applyWeatherVisual(this.hasWaveMemorialSnowVisual() ? 5 : this._weatherCurrentType);
         }
         _loc3_.banghuiAutoAcceptMember = param1.banghuiAutoAcceptMember;
         _loc3_.banghuiAutoAcceptInvite = param1.banghuiAutoAcceptInvite;
         _loc3_.banghuiAutoEnterFlagWindow = param1.banghuiAutoEnterFlagWindow;
         _loc3_.updateKeyData(_loc5_);
         SysCfg.getInstance().initConfig();
         if(API.world && API.map)
         {
            API.world.refreshBGM();
         }
         if(API.petHandler)
         {
            API.petHandler.refreshLocalPetAppearance();
         }
         _loc3_.synch();
         FamillyManager.getInstance().onUpdateCharConfig();
      }
      
      public function onShowCombo(param1:int) : void
      {
      }
      
      public function requestCloseRangeAttack(param1:AttackInfo) : void
      {
         if(this.channelClient)
         {
            this.applyClientPveAttack(param1);
            this.channelClient.allInOneProcessor.requestCloseRangeAttack(param1);
         }
      }
      
      public function requestBanghuiChangeNotice(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestChangeNotice(param1);
         }
      }
      
      public function requestWarWorldcup_playerLeave() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.playerLeave();
         }
      }
      
      public function requestLingEquipWashUp(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.lingEquipKaiGuang.requestLingEquipWashUp(param1,param2);
         }
      }
      
      public function requestCharSearchInMapWithoutParty(param1:int) : void
      {
         this.requestCharSearchInMap(param1,{"partyId":-1});
      }
      
      public function requestQueryEverydayGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestQueryEverydayGift();
         }
      }
      
      public function onClearInventoryItem(param1:ClearInventoryItemInfo) : void
      {
         ItemManager.getInstance().clearInventoryItem(param1);
      }
      
      public function requestRemoveMatch() : void
      {
         if(this.channelClient)
         {
            this.channelClient.localPkProcessor.requestRemoveRegister();
         }
      }
      
      public function requestStorateRemoveItem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestStorateRemoveItem(param1);
         }
      }
      
      public function requestCard_getLevelInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.cardProcessor.requestCard_getLevelInfo(param1);
         }
      }
      
      public function requestHokageCollectionInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestInfo();
         }
      }
      
      public function requestHokageCollectionStore(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestStore(param1,param2);
         }
      }
      
      public function requestHokageCollectionRemove(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestRemove(param1,param2);
         }
      }
      
      public function requestHokageCollectionEquip(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestEquip(param1,param2);
         }
      }
      
      public function requestHokageCollectionClaimReward(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestClaimReward(param1);
         }
      }
      
      public function requestHokageCollectionRewardInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestRewardInfo();
         }
      }
      
      public function requestHokageCollectionSetChatColor(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.hokageCollectionProcessor.requestSetChatColor(param1,param2);
         }
      }
      
      public function requestBanghuiInvite(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestInvite(param1);
         }
      }
      
      public function onTradeCancel(param1:int) : void
      {
         var _loc2_:UI = API.ui;
         if(_loc2_.content.tradeWindow)
         {
            _loc2_.content.tradeWindow.removeData();
         }
         _loc2_.content.setTradeInviteBtnEnabled(true);
         if(_loc2_.content.tradeWindow)
         {
            _loc2_.content.tradeWindow.closeWindow();
         }
         if(_loc2_.content.suiShenPet)
         {
            _loc2_.content.suiShenPet.onCloseBtnClick(null);
         }
         if(API.ui.content.itemFrame.parent)
         {
            _loc2_.content.itemFrame.onCloseBtnClick(null);
         }
      }
      
      public function onMinxinFlyNotice(param1:int) : void
      {
         HuSongQuestManager.getInstance().receiveDoubleHuSongStart(param1);
      }
      
      public function onPlayerAliveCountdown(param1:int) : void
      {
         if(API.player)
         {
            API.player.player_aliveCountDown(param1);
         }
      }
      
      public function onLocalPk_startPk(param1:int, param2:int, param3:int) : void
      {
         JueDouManager.getInstance().onLocalPk_startPk(param1,param2,param3);
      }
      
      public function onSpawnNPCRequestController(param1:NPCSpawnInfo, param2:Boolean) : void
      {
      }
      
      public function Tutor_requestCharInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestCharInfo(param1);
         }
      }
      
      public function onMessengerInviteNote(param1:String) : void
      {
         var _loc2_:* = API.ui.content.chatPane;
         _loc2_.addSysMsg(CN.replaceString(CN.UNION_QUITE_CHAT_TIP_SENDED_INVITE,param1));
      }
      
      public function requestCreatChar(param1:CharacterCreateInfo) : void
      {
         if(this.loginClient)
         {
            this.loginClient.loginProcessor.requestCreateCharacter(param1);
         }
      }
      
      public function requestNPCShopBuyItem(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestNPCShopBuyItem(param1,param2);
         }
      }
      
      public function onBangHuiBoss_udpateStat(param1:int) : void
      {
         if(param1 > 0)
         {
            API.ui.content.smallMapWindow.smallMapButtonBox.showFamillyPetButton(true);
            if(param1 == 60)
            {
               API.ui.addNotice(LangUtil.get("FAMILLY_PET_WINDOW_ONEMINITETIP"));
            }
            if(param1 == 10)
            {
               API.ui.addNotice(LangUtil.get("FAMILLY_PET_WINDOW_TENSECENDSTIP"));
            }
         }
         else if(param1 == 0)
         {
            API.ui.content.smallMapWindow.smallMapButtonBox.showFamillyPetButton(false);
         }
      }
      
      public function requestQueryMonthlyGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestQueryMonthlyGift();
         }
      }
      
      public function requestGainFirstLoginGift(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainFirstLoginGift(param1);
         }
      }
      
      public function requestMaiExplode(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.maiProcessor.requestMaiExplode(param1,param2,param3);
         }
      }
      
      public function requestChangeMap(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestChangeMap(param1,param2,param3);
         }
      }
      
      public function requestHuoyuedu_ShowPanel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huoyueduProcessor.requestShowPanel();
         }
      }
      
      public function onTutor_updateInfo(param1:Object) : void
      {
         ShituListManage.getIntance().onTutor_updateInfo(param1);
      }
      
      public function onServerList(param1:ServerList) : void
      {
         this.serverList = param1;
         this.serverArr.push(param1);
         _logger.debug("onServerList serverId = {0}",this.serverList.serverId);
         API.dataCenter.channelList = param1.channelLoads;
         var _loc2_:* = API.ui.content;
         var _loc3_:* = _loc2_.changeChannelFrame;
         if(_loc3_)
         {
            _loc3_.setData(param1.channelLoads);
         }
         _loc2_.smallMapWindow.setChannelData(param1.channelLoads);
      }
      
      public function requestBaoXiang_close(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.baoxiangProcessor.requestBaoXiang_close(param1);
         }
      }
      
      public function Tutor_autoAcceptStudent(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestAutoAcceptStudent(param1);
         }
      }
      
      public function onTutor_addTutor(param1:Object) : void
      {
      }
      
      public function requestQueryLevelupGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestQueryLevelupGift();
         }
      }
      
      private function getPartyMembers(param1:Array) : Array
      {
         var _loc2_:Object = null;
         var _loc4_:PartyCharacter = null;
         var _loc3_:Array = [];
         for each(var _loc5_ in param1)
         {
            _loc4_ = _loc5_;
            _loc5_;
            _loc2_ = {
               "id":_loc4_.partyCharId,
               "name":_loc4_.partyCharName,
               "level":_loc4_.level,
               "job":JobTool.getJobString(_loc4_.jobId)
            };
            _loc3_.push(_loc2_);
         }
         return _loc3_;
      }
      
      public function requestPetFeed(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetFeed(param1,param2);
         }
      }
      
      public function requestEatMarryTable(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestEatMarryTable(param1,param2,param3);
         }
      }
      
      public function requestSword_Info() : void
      {
         if(this.channelClient)
         {
            this.channelClient.swordProcessor.requestSword_Info();
         }
      }
      
      public function requestStartedQuestInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestStartedQuestInfo();
         }
      }
      
      public function onXieLunYan_updateZhuFu(param1:int) : void
      {
         TongshuSource.getInstance().onXieLunYan_updateZhuFu(param1);
      }
      
      public function requestDenyPartyApplication(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestDenyPartyApplication(param1);
         }
      }
      
      public function requestWarWorldcup_zhuWei(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.zhuWei(param1);
         }
      }
      
      public function requestMuyeBattle_leave() : void
      {
         if(this.channelClient)
         {
            this.channelClient.muyeBattleProcessor.requestLeave();
         }
      }
      
      public function onUpdateStats(param1:CocoStatItemList) : void
      {
         API.dataCenter.updatePlayerStats(param1);
      }
      
      public function requestEnlargeInventory(param1:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestMovePlayer(param1:int, param2:int, param3:MovementList) : void
      {
         if(!this.localTest)
         {
            if(this.channelClient)
            {
               this.channelClient.allInOneProcessor.requestMovePlayer(param2,param3);
            }
         }
      }
      
      public function requestBaoxiangShow() : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestBaoxiangShow();
         }
      }
      
      public function onPetUpdateEquip(param1:int, param2:Number, param3:CocoEquip) : void
      {
         API.petHandler.onPetUpdateEquip(param1,param2,param3);
      }
      
      public function onSummonAttack(param1:SummonAttackInfo) : void
      {
         var _loc2_:Object = PicTool.getSkillObject(param1.summonId);
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,"summon");
         var _loc4_:int = ObjectAccessor.getFromObject(_loc3_,["attack1","info","attackAfter"]);
         API.attackHandler.addSummonAttack(_loc2_,_loc4_,param1);
      }
      
      public function requestMaiStatistics() : void
      {
         if(this.channelClient)
         {
            this.channelClient.maiProcessor.requestMaiStatistics();
         }
      }
      
      public function onFlyNotice(param1:int, param2:int) : void
      {
         ActivityShowStartIconManager.getInstance().onFlyNotice(param1,param2);
      }
      
      public function onBanghuiUpdatePlugFlagCnt(param1:Object) : void
      {
         FamillyManager.getInstance().myFlagCount = param1.plugFlagCnt;
      }
      
      public function onMonsterCarnivalStart(param1:int) : void
      {
         _logger.debug("onMonsterCarnivalStart team = {0}",param1);
      }
      
      public function requestBanPlayerForShop(param1:String) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestMobDamageMob(param1:MobDamageMobInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMobDamageMob(param1);
         }
      }
      
      public function Friend_requestUnbanFriend(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestUnbanFriend(param1);
         }
      }
      
      public function requestCategoryExtend() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCategoryExtend();
         }
      }
      
      public function onBuddyCapacityUpdate(param1:int) : void
      {
      }
      
      public function requestStage120(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestStageUp120(param1,param2);
         }
      }
      
      public function onChatMessage(param1:ChatMessage) : void
      {
         _logger.debug("chatMessage = {0}",ObjectUtil.toString(param1));
         API.ui.onChatMessage(param1);
      }
      
      public function onCashItemInfo(param1:CashItemInfo) : void
      {
         API.ui.content.addBuyWindow(param1);
         WaiGuaHandler.getInstance().autoBuyItemFromSC(param1);
      }
      
      public function Friend_requestChatWithFriend(param1:int, param2:String, param3:*) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestChatWithFriend(param1,param2,param3);
         }
      }
      
      public function onItemMisc_ZhenqidanExtract(param1:Object) : void
      {
         if(Config.FORBID_XIAOFEI)
         {
            API.ui.addNotice(CN.ZAN_SHI_WEI_KAI_FANG);
            return;
         }
         var _loc2_:* = API.ui.content;
         _loc2_.setDOShow(UIConfig.DISTIL_ZQ_WINDOW,true);
         if(_loc2_.distilZQWindow)
         {
            _loc2_.distilZQWindow.setData(param1);
         }
      }
      
      public function onFlashEffect(param1:int) : void
      {
         API.ui.showBeginnerEffect(param1);
      }
      
      public function onPartyInvite(param1:int, param2:String) : void
      {
         RelationShipHandler.getInstance().onPartyInvite(param1,param2);
      }
      
      public function requestBanghuiUpgradeFlag(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestUpgradeFlag(param1,param2);
         }
      }
      
      public function requestDamageMapFlag(param1:FlagDamageInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.mapFlagProcessor.requestDamageMapFlag(param1);
         }
      }
      
      private function __skill_response() : void
      {
      }
      
      public function onFlag_damageFlag(param1:FlagDamageInfo) : void
      {
         FlagHandler.getInstance().applyDamage(param1);
      }
      
      public function requestCoupleAttack(param1:CoupleAttackInfo) : void
      {
         if(!this.localTest)
         {
            if(this.channelClient)
            {
               this.channelClient.allInOneProcessor.requestCoupleAttack(param1);
            }
         }
      }
      
      public function requestTaMai() : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestTaMai();
         }
      }
      
      public function requestForfeitQuest(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestForfeitQuest(param1);
         }
      }
      
      public function onPetLevelUp(param1:int, param2:Number) : void
      {
         API.petHandler.onPetLevelUp(param1,param2);
      }
      
      public function onFriend_receiveTaRequest(param1:Object) : void
      {
         ProposalWindowController.getInstance().receiveTaRequest(param1);
      }
      
      public function onPk_updateCandidates(param1:Array) : void
      {
         PvpManager.getInstance().onPk_updateCandidates(param1);
      }
      
      public function requestXinfaShow() : void
      {
         if(this.channelClient)
         {
            this.channelClient.healProcessor.requestXinfaShow();
         }
      }
      
      public function requestMaiLevelUpInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.maiProcessor.requestMaiLevelUpInfo();
         }
      }
      
      public function requestStorageStoreMoney(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestStorageStoreMoney(param1);
         }
      }
      
      public function requestDoubleHealInvite(param1:int) : void
      {
         if(this.channelClient)
         {
            if(!API.map.nowInNotFindPathMap)
            {
               this.channelClient.healProcessor.requestDoubleHealInvite(param1);
            }
         }
      }
      
      public function onStallItemList(param1:int, param2:String, param3:String, param4:Array, param5:Array) : void
      {
         StallDataManager.getInstance().onStallItemList(param1,param2,param3,param4,param5);
      }
      
      public function requestChengJiuSearch(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.chengjiuProcessor.requestChengJiuSearch(param1,param2,param3,param4);
         }
      }
      
      public function onCopy_gianPrizeResult(param1:int, param2:Boolean) : void
      {
         if(param2)
         {
            if(API.ui.content.copyFinishWindow)
            {
               API.ui.content.copyFinishWindow.onCloseBtnClick(null);
            }
         }
      }
      
      public function onMonsterAttackInfo(param1:MonsterAttackInfo) : void
      {
         AttackHandler.getInstance().addMonsterAttack(param1);
      }
      
      private function __cashshop_request__() : void
      {
      }
      
      public function onPlayerUpdateLevel(param1:int, param2:int) : void
      {
      }
      
      public function requestWarBag_warToCommon(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.warBagProcessor.requestWarBag_warToCommon(param1,param2);
         }
      }
      
      public function requestBaoxiangGain() : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestBaoxiangGain();
         }
      }
      
      public function onPartyApplication(param1:PartyCharacter) : void
      {
         var _loc2_:DataCenter = API.dataCenter;
         if(_loc2_.isPartyLeader(_loc2_.stats.id))
         {
            if(CharacterConfig.getInstance().troopAutoAcceptApply)
            {
               this.requestAcceptPartyApplication(_loc2_.partyStatus.partyId,param1.partyCharName);
            }
            else
            {
               CueManage.getInstance().addMsg(CueGird.TYPE_TEAM_APPLY,param1);
            }
         }
      }
      
      public function requestPetChangeName(param1:Number, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetChangeName(param1,param2);
         }
      }
      
      public function requestLingQuHongBao(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestLingQuHongBao(param1);
         }
      }
      
      public function requestQueryCharConfig() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestQueryCharConfig();
         }
      }
      
      public function onShowItemGainInChat(param1:ShowItemGainInChatInfo) : void
      {
      }
      
      public function requestHang_stopHang() : void
      {
         if(this.channelClient)
         {
            this.channelClient.hangProcessor.requestStopHang();
         }
      }
      
      public function onDefaultXinfaId(param1:int) : void
      {
         API.ui.content.reverseDisplay(UIConfig.XIN_FA_WINDOW_F);
         var _loc2_:Object = API.dataCenter.getSkillObject(param1);
         if(API.ui.content.xinfaWindow)
         {
            API.ui.content.xinfaWindow.setSeleclSkillData(_loc2_);
         }
      }
      
      public function onNPCTalkText(param1:NPCTalkText) : void
      {
      }
      
      public function onRouQuan_updateZhuFu(param1:int) : void
      {
         RouQuanManager.getInstance().onRouQuan_updateZhuFu(param1);
      }
      
      public function requestCzHuodong_gainXf(param1:String, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestCzHuodong_gainXf(param1,param2);
         }
      }
      
      public function onCashShopUpdate(param1:int, param2:int) : void
      {
      }
      
      public function requestMuyeVsXiao_getGain() : void
      {
         if(this.channelClient)
         {
            this.channelClient.muyeVsXiaoProcessor.request_getGain();
         }
      }
      
      public function requestChatInTrade(param1:String, param2:* = null) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestChatInTrade(param1,param2);
         }
      }
      
      public function requestJoinMessenger(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.messengerProcessor.requestJoinMessenger(param1);
         }
      }
      
      public function requestQianDaoTenDayPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestQianDaoTenDayPrize();
         }
      }
      
      public function onClockInfo(param1:ClockInfo) : void
      {
      }
      
      public function onEquipedInfo(param1:ItemList) : void
      {
         API.dataCenter.initEquippedItems(param1);
         UIConfig._isDataEquipWindow = true;
         var _loc2_:Array = ItemFactory.createInitEqpedItems(param1);
         API.ui.setEquipedItemsData(_loc2_);
      }
      
      public function onForeignPetInfo(param1:CocoPet) : void
      {
         var _loc2_:PetAddValue = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:SkillInfo = null;
         var _loc6_:Object = null;
         var _loc7_:* = undefined;
         var _loc8_:* = undefined;
         var _loc9_:Object = null;
         if(param1)
         {
            _loc2_ = new PetAddValue(param1);
            _loc3_ = ItemFactory.createInitEqpedItemsArr(param1.equips);
            _loc4_ = [];
            for each(var _loc10_ in param1.skills)
            {
               _loc5_ = _loc10_;
               _loc10_;
               _loc9_ = API.dataCenter.createPetSkillObject(_loc5_.id,_loc5_.skillLevel);
               _loc4_.push(_loc9_);
            }
            _loc6_ = {};
            _loc6_.charId = param1.charId;
            _loc6_.id = param1.itemId;
            _loc6_.petSkin = param1.petSkin;
            _loc6_.name = _loc2_.detailName;
            _loc6_.aptitude = param1.aptitude;
            _loc6_.dreamCurrent = _loc2_.mengHuanDu;
            _loc6_.dreamMax = _loc2_.totalMengHuanDu;
            _loc6_.equips = _loc3_;
            _loc6_.wuXing = param1.savvy;
            _loc6_.atkPotential = param1.potentialRealApAtk;
            _loc6_.atkPotentialMax = param1.potentialTotalApAtk;
            _loc6_.defPotential = param1.potentialRealApDef;
            _loc6_.defPotentialMax = param1.potentialTotalApDef;
            _loc6_.dexPotential = param1.potentialRealApDex;
            _loc6_.dexPotentialMax = param1.potentialTotalApDex;
            _loc6_.phyPotential = param1.potentialRealApStr;
            _loc6_.phyPotentialMax = param1.potentialTotalApStr;
            _loc6_.skills = _loc4_;
            _loc7_ = API.ui.content.rankWindow;
            if(_loc7_)
            {
               _loc7_.setPetData(_loc6_);
            }
            _loc8_ = API.ui.content.rankWindow2;
            if(_loc8_)
            {
               RankWindowManager.getInstance().onPetInfo(_loc6_);
            }
         }
      }
      
      public function onSpawnPlayerNPC(param1:PlayerNPCSpawnInfo) : void
      {
      }
      
      public function action_updateOneEntry(param1:int, param2:int, param3:int) : void
      {
         ActivityTaskManager.getInstance().updateOneItem(param1,param2,param3);
      }
      
      public function onMultiChatForParty(param1:String, param2:String, param3:*) : void
      {
         var _loc4_:* = API.ui.content.chatPane;
         _loc4_.addTroopChatText(param2,param1,param1 == API.dataCenter.stats.name,param3);
      }
      
      public function requestCancelHide() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCancelHide();
         }
      }
      
      private function __buddy_response__() : void
      {
      }
      
      public function onSpawnPlayer(param1:SpawnPlayerInfo) : void
      {
         _logger.debug("onSpawnPlayer, info = {0}",ObjectUtil.toString(param1));
         API.characterHandler.addCharacter(param1);
         KuaFuManager.getInstance().setPlayerNameColor();
      }
      
      public function onBanghuiMemberApply(param1:Object) : void
      {
         FamillyManager.getInstance().onFamillyApply(param1);
      }
      
      public function requestMobSkill(param1:MobSkillInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMobSkill(param1);
         }
      }
      
      public function requestBanghuiContribution(param1:Array) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestContribution(param1);
         }
      }
      
      public function requestCreateMessenger() : void
      {
         if(this.channelClient)
         {
            this.channelClient.messengerProcessor.requestCreateMessenger();
         }
      }
      
      public function requestChengJiuUseTitle(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.chengjiuProcessor.requestChengJiuUseTitle(param1,param2);
         }
      }
      
      public function onSpirit_addSpiritItem(param1:CocoSpirit) : void
      {
         YiZhiManager.getInstance().onSpirit_addSpiritItem(param1);
      }
      
      public function onMuyeBattle_countDown(param1:int) : void
      {
         MuYeDaZhanManager.getInstance().showMuYeBattleCountDown(param1);
      }
      
      public function requestAddMapFlag(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.mapFlagProcessor.requestAddMapFlag(param1);
         }
      }
      
      public function onXieLunYan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void
      {
         SkillHandler.getInstance().onUpateShuxingState(param1,param3,param4);
      }
      
      public function onMoveAndMergeInventoryItem(param1:MoveAndMergeInventoryItemInfo) : void
      {
         ItemManager.getInstance().moveAndMergeInventoryItem(param1);
      }
      
      public function requestItemSort(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestItemSort(param1);
         }
      }
      
      public function requestMoneySell_search(param1:Boolean, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.moneySellProcessor.requestMoneySell_search(param1,param2,param3,param4);
         }
      }
      
      public function requestFlagQuest(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestFlagQuest(param1);
         }
      }
      
      public function onJieYin_eatUpResult(param1:int, param2:int) : void
      {
         if(JieYinManager.getInstance().tiShengWindow)
         {
            JieYinManager.getInstance().tiShengWindow.onJieYin_stageupResult(param1);
         }
      }
      
      public function onHuoDongPanelInfoList(param1:Array) : void
      {
         var _loc2_:* = API.ui.content;
         _loc2_.setDOShow(UIConfig.ACTIVITY_WINDOW,true);
         if(_loc2_.activityWindow)
         {
            _loc2_.activityWindow.setCopyData(param1);
         }
      }
      
      public function onOpenPvp_addDefencePlayer(param1:int, param2:int, param3:int) : void
      {
         PVPHandler.getInstance().signEnemy(param1,param2);
      }
      
      public function onStallAddItem(param1:StallItemInfo) : void
      {
         StallDataManager.getInstance().onStallAddItem(param1);
      }
      
      public function onExchange_updateItemInfo(param1:int, param2:int, param3:int) : void
      {
         if(API.ui.content.exchageShopWindow)
         {
            API.ui.content.exchageShopWindow.updateIteminfo(param1,param2,param3);
         }
      }
      
      public function onBanghuiDisband(param1:Object) : void
      {
         FamillyManager.getInstance().disbandFamillyResult(param1);
      }
      
      public function onShowBaoxiangInfo(param1:int, param2:ItemNode, param3:Array, param4:int) : void
      {
         var _loc8_:int = 0;
         var _loc9_:ItemNode = null;
         var _loc10_:ItemData = null;
         var _loc5_:Array = [];
         var _loc6_:int = 0;
         while(_loc6_ < param3.length)
         {
            _loc9_ = param3[_loc6_];
            _loc10_ = ItemFactory.IItem2ItemData(_loc9_.item);
            _loc5_.push(_loc10_);
            _loc6_++;
         }
         var _loc7_:ItemData = ItemFactory.IItem2ItemData(param2.item);
         if(API.ui.content.treasureBoxWindow)
         {
            API.ui.content.treasureBoxWindow.setData(param1,_loc7_,_loc5_,param4);
         }
      }
      
      public function requestCzHuodong_gainWildcard(param1:String, param2:String, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestCzHuodong_gainWildcard(param1,param2,param3);
         }
      }
      
      public function requestWarWorldcup_getPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.getPrize();
         }
      }
      
      public function onMuyeBattle_updatePlayerPoint(param1:int, param2:int, param3:int) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_updatePlayerPoint(param1,param2,param3);
      }
      
      public function onUpdateQuestCopyComplets(param1:int, param2:Array) : void
      {
         var _loc4_:CopyCompleteInfo = null;
         var _loc5_:* = undefined;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc3_:* = API.dataCenter.getQuest(param1);
         if(!_loc3_)
         {
            return;
         }
         _loc3_.resetItemsAndMobs(null,null,param2);
         var _loc8_:int = 0;
         var _loc9_:* = param2;
         for each(var _loc10_ in _loc9_)
         {
            _loc4_ = _loc10_;
            _loc10_;
            _loc6_ = PicTool.getCopyFullNameFromId(_loc4_.copyId);
            _loc7_ = int(_loc3_.getCopyCount(_loc4_.copyId));
            API.ui.addNotice("已通关" + _loc6_ + "  " + _loc4_.completeCount + "/" + _loc7_,CN.COLOR_MID_PROM);
         }
         _loc5_ = API.ui.content.questWindow;
         if(_loc5_)
         {
            _loc5_.updateData(param1,_loc3_.require,_loc3_.requireWithPic);
         }
      }
      
      public function onSkillMacro() : void
      {
      }
      
      public function requestAttackBack(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestAttackBack(param1);
         }
      }
      
      private function __pve() : void
      {
      }
      
      public function requestSpirit_pickUpAll() : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_pickUpAll();
         }
      }
      
      public function requestGainHanghuiBossPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestGainHanghuiBossPrize();
         }
      }
      
      public function onWarpCharInfo(param1:int, param2:int, param3:CharacterWarpInfo) : void
      {
         var _loc12_:* = undefined;
         var _loc13_:Array = null;
         var _loc14_:Array = null;
         var _loc15_:Portal = null;
         API.dataCenter.systemTime = param3.systemTime;
         var _loc4_:* = API.ui.content;
         if(param3.cash_bind < 0)
         {
            param3.cash_bind = 0;
         }
         API.dataCenter.isMergeWorld = param3.isMergeWorld;
         API.dataCenter.channelId = param1;
         API.dataCenter.isInitUpdate = true;
         API.dataCenter.firstInitTime = 0;
         API.dataCenter.updateByCharWarpInfo(param3);
         API.pvpHandler.checkAddCrimeBuff(param3.stats.crime);
         ActivityShowStartIconManager.getInstance().changeChannelSuccess();
         if(this._channelType == 0)
         {
            _loc12_ = API.ui.content.changeChannelFrame;
            if(_loc12_)
            {
               _loc12_.setChannel(param1);
            }
            API.ui.content.smallMapWindow.setChannel(param1);
         }
         else
         {
            KuaFuManager.getInstance().onEnterBattle(param1);
         }
         if(this._exitBattleIng)
         {
            this._exitBattleIng = false;
            KuaFuManager.getInstance().onExitBattle();
         }
         this.clearPendingMonsterKills();
         API.world.clearMap();
         var _loc5_:int = param3.stats.mapId;
         API.world.visible = false;
         API.ui.content.visible = false;
         API.world.createPlayer();
         API.map.setMiniMap(_loc5_);
         SamllMapSwaper.getInstance().urlNowMap = PicTool.getMiniMapUrl(_loc5_);
         SamllMapSwaper.getInstance().mapClassName = PicTool.getMiniMapClassName(_loc5_);
         API.world.buildMapPosition(_loc5_,param3.stats.initSpX,param3.stats.initSpY);
         API.player.walkSpeedFactor = FightValue.walkSpeedFactor;
         API.dataCenter.updatePassiveSkills();
         API.dataCenter.updateTaoZhuangAddedAttribute();
         API.ui.content.initInGame();
         if(_loc4_.cashShopWindow)
         {
            _loc4_.cashShopWindow.updateBandMoney(param3.cash_bind);
         }
         var _loc6_:Array = ItemFactory.createInitShenQitems(param3.shenqiItems);
         API.ui.setShenqiItemsData(_loc6_);
         var _loc7_:Array = ItemFactory.createInitHunjietems(param3.ringItems);
         API.ui.setHunjieItemsData(_loc7_);
         var _loc8_:Array = ItemFactory.createInitLingQiItems(param3.lingQiItems);
         API.ui.setLingQiItemsData(_loc8_);
         var _loc16_:Array = ItemFactory.createInitRenJuItems(param3.renJuItems);
         API.ui.setRenJuItemsData(_loc16_);
         API.ui.setCharacterData(API.dataCenter.getDataForCharacterInfoWindow());
         var _loc9_:* = new CharacterInfoDecorator(param3.stats);
         API.ui.content.charactorInfoPane.setData(_loc9_);
         API.ui.content.charactorInfoPane.pvpMode = API.pvpHandler.pvpMode;
         API.ui.content.menuPane.setEXP(_loc9_.exp,_loc9_.maxExp);
         API.ui.content.menuPane.setDefaultSkill(KeyDef.KEY_TYPE_SKILL,0);
         SwfCal.getInstance().skillInfoList = null;
         SwfCal.getInstance().mapData = API.map.data;
         API.world.maploading = true;
         var _loc10_:int = int(API.dataCenter.getTotalSkillLevel());
         API.player.setTotalSkillLevel(_loc10_);
         if(_loc4_.skillWindow)
         {
            _loc4_.skillWindow.setTotalFloor(_loc10_);
         }
         var _loc11_:Object = PicTool.getMiniMap(API.map.data.idGetData);
         if(null == _loc11_)
         {
            API.ui.content.setDOShow2(API.ui.content.smallMapWindow,false);
         }
         else
         {
            API.ui.content.setDOShow2(API.ui.content.smallMapWindow,true);
            _loc13_ = API.map.data.getPortalsByFilter({"pt":2});
            _loc14_ = null;
            if(_loc13_)
            {
               _loc14_ = [];
               for each(_loc15_ in _loc13_)
               {
                  _loc14_.push({
                     "name":StringTool.getMapString(_loc15_.tm),
                     "x":_loc15_.x,
                     "y":_loc15_.y
                  });
               }
            }
            API.ui.content.smallMapWindow.setMap(_loc11_,_loc14_);
         }
         this.swapMap();
         if(_loc5_ == 466100002)
         {
            API.ui.content.showXiuLianWindow();
         }
         else
         {
            API.ui.content.hideXiuLianWindow();
         }
         this.requestQueryLevelupGift();
         this.requestQueryWeeklyGift();
         this.requestQueryMonthlyGift();
         this.requestQueryBiguanGain();
         SkillHandler.getInstance().removeAllBuffs();
         AppHandler.getInstance().connect();
         CommonLoading.getInstance().level = param3.stats.level;
         SkillHandler.getInstance().fired_not_replay_count = 0;
      }
      
      public function requestMixin_answerHelp(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_answerHelp(param1);
         }
      }
      
      public function requestJieYin_eatUpAutoConsumeAllZq() : void
      {
         if(this.channelClient)
         {
            this.channelClient.jieyinProcessor.requestJieYin_eatUpAutoConsumeAllZq();
         }
      }
      
      public function requestGainMonthlyGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainMonthlyGift();
         }
      }
      
      public function onShowInventoryStatus(param1:int) : void
      {
      }
      
      public function requestSecondLevelPassword_sendConformQA(param1:String, param2:String, param3:String, param4:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.sendConformQA(param1,param2,param3,param4);
         }
      }
      
      public function requestMinxin_start() : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_startQuest();
         }
      }
      
      public function onWar3V3_showEnteringStats(param1:int, param2:CopyPlayerInfo, param3:Array) : void
      {
         API.ui.content.showRemitKuafu3v3Window();
         if(API.ui.content.remitKuafu3v3Window)
         {
            API.ui.content.remitKuafu3v3Window.setData(-1,param1,param2,param3);
         }
      }
      
      public function requestStallRemoveFromStall(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallRemoveFromStall(param1);
         }
      }
      
      public function onSpirit_npcStatus(param1:Array, param2:int, param3:Boolean, param4:int) : void
      {
         YiZhiManager.getInstance().onSpirit_npcStatus(param1,param2,param3,param4);
      }
      
      public function requestForeignPetInfo(param1:int, param2:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestForeignPetInfo(param1,param2);
         }
      }
      
      public function onShowForeignEffect(param1:ForeignEffectInfo) : void
      {
         API.skillHandler.showOtherPlayerEffect(param1);
      }
      
      public function onEquipWashPlusValueResponse(param1:int, param2:int, param3:Array) : void
      {
         EquipManager.getInstance().onEquipWashPlusValueResponse(param1,param2,param3);
      }
      
      public function onEquipWashSpecialAttrResponse(param1:int, param2:int, param3:Array, param4:int, param5:int, param6:int) : void
      {
         EquipManager.getInstance().onEquipWashSpecialAttrResponse(param1,param2,param3,param4,param5,param6);
      }
      
      public function onEquipWashMythAttrResponse(param1:int, param2:int, param3:Array, param4:int = 0, param5:int = 0, param6:int = 0, param7:int = 0, param8:int = 0) : void
      {
         EquipManager.getInstance().onEquipWashMythAttrResponse(param1,param2,param3,param4,param5,param6,param7,param8);
      }
      
      public function requestPutOnEquip(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPutOnEquip(param1,param2);
         }
      }
      
      public function onUpdateCocoNutsStorage(param1:UpdateCocoNutsStorageInfo) : void
      {
         var _loc2_:Number = param1.cocoNuts;
         var _loc3_:Number = param1.slots;
         API.dataCenter.storageNuts = _loc2_;
         if(API.ui.content.storageWindow)
         {
            API.ui.content.storageWindow.setGoldCoin(_loc2_);
         }
         if(_loc3_ != API.dataCenter.storageSlots)
         {
            API.dataCenter.storageSlots = _loc3_;
         }
      }
      
      public function onPartyFull() : void
      {
         API.ui.addNotice("队伍已满");
      }
      
      public function onLocalPk_matchStat(param1:Boolean) : void
      {
         JueDouManager.getInstance().onLocalPk_matchStat(param1);
      }
      
      public function onMessengerDeclineNote(param1:String) : void
      {
         var _loc2_:* = API.ui.content.chatPane;
         _loc2_.addSysMsg(CN.replaceString(CN.UNION_QUITE_CHAT_TIP_REFUSE_INVITE,param1));
      }
      
      public function requestCashMoney() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCashMoney();
         }
      }
      
      public function onUpdateMaiExplodedCount(param1:int, param2:int, param3:int) : void
      {
         CharacterHandler.getInstance().onUpdateMaiExplodedCount(param1,param2,param3);
      }
      
      public function onCashUpdtGoodInfo(param1:int, param2:CashItemInfo) : void
      {
         var _loc3_:* = API.ui.content.cashShopWindow;
         if(_loc3_)
         {
            _loc3_.updateGoodInfo(param1,param2);
         }
      }
      
      public function requestPaiHangHide(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.paihangProcessor.requestPaiHangHide(param1);
         }
      }
      
      public function onVip_levelUpdateStatus(param1:Object) : void
      {
         VIPManager.getInstance().onYuanBaoTotalChanged(param1);
      }
      
      public function onVip_sweepClaimResult(param1:Object) : void
      {
         API.ui.content.onVip_sweepClaimResult(param1);
      }
      
      public function onOpenSecretShop(param1:SecretShopInfo) : void
      {
         MysteryManager.getInstance().receiveRefItem(param1);
      }
      
      public function requestSword_StageUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.swordProcessor.requestSword_StageUp();
         }
      }
      
      public function logOff() : void
      {
         if(this.loginClient)
         {
            this.loginClient.baseListener = null;
            this.loginClient.disconnect();
            this.loginClient = null;
         }
         else if(this.channelClient)
         {
            this.channelClient.baseListener = null;
            this.channelClient.disconnect();
            this.channelClient = null;
         }
      }
      
      public function onShowFudaiWindow() : void
      {
      }
      
      public function Friend_requestGetHalfRing(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestGetHalfRing(param1);
         }
      }
      
      public function onWarWorldCup_updateCupResults(param1:Array, param2:int, param3:int, param4:int, param5:int) : void
      {
         KuaFuManager.getInstance().onWarWorldCup_updateCupResults(param1,param2,param3,param4,param5);
      }
      
      public function onBanghuiRejectInvitation(param1:Object) : void
      {
         FamillyManager.getInstance().onRejectFamillyAplly(param1);
      }
      
      public function requestLingQuJiQingManManPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestLingQuJiQingManManPrize();
         }
      }
      
      public function requestBanghuiCreate(param1:BanghuiCreateInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestCreate(param1);
         }
      }
      
      public function onCard_levelInfo(param1:int, param2:Array) : void
      {
         if(API.ui.content.guwanshouji)
         {
            API.ui.content.guwanshouji.onCard_levelInfo(param1,param2);
         }
      }
      
      public function onHokageCollectionInfo(param1:Object) : void
      {
         if(Boolean(param1) && Boolean(param1.rewardInfoOnly))
         {
            HokageCharmWindow.updateIfShowing(param1);
            HokageCharmColorWindow.updateIfShowing(param1);
         }
         else if(API.ui.content.charWindow)
         {
            API.ui.content.charWindow.setHokageCollectionData(param1);
         }
      }
      
      public function onServerMessage(param1:ServerMessage) : void
      {
         _logger.debug("onServerMessage msg = {0}",ObjectUtil.toString(param1));
         if(param1.message.indexOf("__EDO_CONTROL__|") == 0)
         {
            this.showEdoControlPrompt(param1.message);
            return;
         }
         if(param1.message.indexOf("__EDO_STATE__|") == 0)
         {
            this.setEdoControlState(param1.message.split("|")[1] == "1");
            return;
         }
         API.ui.addNotice(param1.message,CN.COLOR_MID_ERR,true);
         if(param1.type == ServerMessage.LOGIN_ELSEWHERE)
         {
            API.world.loginElseWhere = true;
         }
         if(param1.type == ServerMessage.MESSAGE_BOX)
         {
            API.ui.content.createCharFail(param1.message);
         }
         if(param1.type == ServerMessage.XIU_XING && !SwitchController.AUTOGET_XIUXING)
         {
            API.ui.content.createCharFail(param1.message);
         }
      }
      
      private function showEdoControlPrompt(param1:String) : void
      {
         var nonce:int;
         var targetName:String;
         var parts:Array = param1.split("|");
         if(parts.length < 3 || !this.channelClient)
         {
            return;
         }
         nonce = int(parts[1]);
         targetName = String(parts[2]);
         MDialog.showMessageDialog("是否控制复活后的【" + targetName + "】？取消将正常复活该玩家。",API.stage,function(result:int):void
         {
            if(channelClient)
            {
               channelClient.requestEdoTenseiControl(nonce,result == MDialog.OK);
            }
         },true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function setEdoControlState(param1:Boolean) : void
      {
         if(!API.player)
         {
            return;
         }
         if(param1)
         {
            if(ReliveWindow.getWindow())
            {
               ReliveWindow.getWindow().onCloseBtnClick(null);
            }
            API.player.controller.setDirInControl(false,"edo_tensei");
            if(!this._edoControlVisual)
            {
               Darkness.applyTo(API.map,0.45);
               this._edoControlVisual = true;
            }
         }
         else
         {
            API.player.controller.setDirInControl(true,"edo_tensei");
            if(this._edoControlVisual)
            {
               Darkness.clearupFrom(API.map);
               this._edoControlVisual = false;
            }
         }
      }
      
      public function Friend_requestDivorce(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestDivorce(param1);
         }
      }
      
      public function onWarWorldCup_popRule() : void
      {
         KuaFuManager.getInstance().onWarWorldCup_popRule();
      }
      
      public function onZhongQiuHuodong(param1:int) : void
      {
         API.ui.content.showGuoQingLiBaoWindow(param1);
      }
      
      public function requestAnswerBiguanProblem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestAnswerBiguanProblem(param1);
         }
      }
      
      private function __hang__() : void
      {
      }
      
      public function requestDeclineTradeInvitation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestDeclineTradeInvitation(param1);
         }
      }
      
      public function onActivateQueryResult(param1:Boolean, param2:String) : void
      {
      }
      
      public function requestBanghuiQueryBanghuiFlag(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestQueryBanghuiFlag(param1);
         }
      }
      
      public function onExchange_allList(param1:Array) : void
      {
         if(API.ui.content.exchageShopWindow)
         {
            API.ui.content.exchageShopWindow.setData(param1);
         }
      }
      
      public function onEventStatus(param1:EventStatus) : void
      {
      }
      
      public function requestBanghuiDisband() : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestDisband();
         }
      }
      
      public function requestMixin_fefresh(param1:int = 0) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestMixin_refresh(param1);
         }
      }
      
      public function onIpFavorable() : void
      {
         SkillHandler.getInstance().addNetbarBuff();
      }
      
      public function requestSpirit_oneEatOne(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_oneEatOne(param1,param2);
         }
      }
      
      public function onReactorHit(param1:ReactorInfo) : void
      {
      }
      
      public function onNPCTalkMessage(param1:NPCTalkMessage) : void
      {
      }
      
      public function requestGainActivity(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainActivity(param1);
         }
      }
      
      public function onRouQuan_updateStatus(param1:int, param2:int) : void
      {
         RouQuanManager.getInstance().onRouQuan_updateStatus(param1,param2);
      }
      
      public function onMultiChatForGuild(param1:String, param2:String, param3:*) : void
      {
         var _loc4_:* = API.ui.content.chatPane;
         _loc4_.addUnionChatText(param2,param1,param1 == API.dataCenter.stats.name,param3);
      }
      
      public function onEnlargeStorageResult(param1:int, param2:int) : void
      {
         _logger.debug("onEnlargeStorageResult slotLimit = {0}, result = {1}",param1,param2);
         if(param2 == 0)
         {
            API.dataCenter.resetStorageSlotNum(param1);
         }
      }
      
      public function onConfirmShopTransaction(param1:ShopConfirmInfo) : void
      {
         API.ui.confirmShopTransaction(param1);
      }
      
      public function PK_gainPaiHangPrize() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_gainPaiHangPrize();
         }
      }
      
      public function onWarWorldCup_getInvicible(param1:int) : void
      {
         KuaFuManager.getInstance().onWarWorldCup_getInvicible(param1);
      }
      
      public function requestMultiExpGain(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.useCashItemProcessor.requestMultiExpGain(param1,param2,param3,param4);
         }
      }
      
      public function requestPlayerParams() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestPlayerParams();
         }
      }
      
      public function onInviteToMessenger(param1:String, param2:int) : void
      {
      }
      
      public function requestSetBanghuiBossTime(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestSetBanghuiBossTime(param1,param2);
         }
      }
      
      public function onCashMoneyInfo(param1:MoneyInfo) : void
      {
         var _loc2_:Boolean = DataCenter.getInstance().isInitUpdate;
         var _loc3_:* = API.ui.content;
         param1.cashMoney = param1.cashMoney > 0 ? param1.cashMoney : 0;
         var _loc4_:int = param1.cashMoney - API.dataCenter.cashMoney;
         if(!_loc2_ && _loc4_ != 0)
         {
            UI.getInstance().content.noticePnl.addNotice(CN.replaceString(CN.PROM_YUANBAO_GET,_loc4_ > 0 ? "+" + _loc4_ : _loc4_));
         }
         API.dataCenter.cashMoney = param1.cashMoney;
         if(_loc3_.cashShopWindow)
         {
            _loc3_.cashShopWindow.updateCashAndPoints(param1.cashMoney);
         }
         if(API.ui.content.itemFrame.parent)
         {
            API.ui.content.itemFrame.setCashMoney(param1.cashMoney);
         }
         if(API.ui.content.gouMaiWindow)
         {
            API.ui.content.gouMaiWindow.setBuyInfo(CN.COIN);
         }
      }
      
      public function onLunHuiYan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void
      {
         LunHuiYanManager.getInstance().onLunHuiYan_updateZhuFuStatus(param1,param2,param3,param4);
      }
      
      public function onWarBag_moveItem(param1:int, param2:int) : void
      {
         KuaFuManager.getInstance().onWarBag_moveItem(param1,param2);
      }
      
      public function onPingTimeStamp(param1:Number) : void
      {
         API.world.setSysTimeStamp(param1);
         API.dataCenter.systemTime = param1 / 1000;
      }
      
      public function Friend_requestTaStart(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestTaStart(param1);
         }
      }
      
      public function requestMuyeBattle_requestPrize(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.muyeBattleProcessor.requestPrize(param1,param2);
         }
      }
      
      public function onBuffHeCheng_updateStatus(param1:Object) : void
      {
         EquipManager.getInstance().onBuffHeCheng_updateStatus(param1);
      }
      
      public function requestSpirit_bagMergeAll() : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_bagMergeAll();
         }
      }
      
      public function requestMultiChatForParty(param1:String, param2:* = null) : void
      {
         var _loc3_:ChatMessage = null;
         if(this.channelClient)
         {
            _loc3_ = new ChatMessage(ChatMessageType.PARTY,param1,"",param2);
            this.channelClient.chatProcessor.requestChatMessage(_loc3_);
         }
      }
      
      public function onPetUpdateSkill(param1:int, param2:Number, param3:int, param4:int, param5:int) : void
      {
         API.petHandler.onPetUpdateSkill(param1,param2,param3,param4,param5);
      }
      
      public function requestChunjieHuodong_getKillDaSheWanList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.chunjieHuodongProcessor.requestGetKillDaSheWanList();
         }
      }
      
      public function onGiveFameErrorResponseNotToday() : void
      {
      }
      
      public function onFlag_spawnFlag(param1:int, param2:MapFlagInfo) : void
      {
         FlagHandler.getInstance().addFlag(param1,param2);
      }
      
      public function requestStallOpen(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getStallProcessor().requestStallOpen(param1);
         }
      }
      
      public function requestCreatePlayerShop(param1:String, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestCreatePlayerShop(param1,param2);
         }
      }
      
      public function onMonsterTalk(param1:int, param2:String, param3:int) : void
      {
         MonsterHandler.getInstance().onMonsterTalk(param1,param2,param3);
      }
      
      public function onMoneySell_list(param1:int, param2:Boolean, param3:int, param4:int, param5:int, param6:Array) : void
      {
         API.ui.content.cashShopWindow.jiShouPane.setData(param1,param2,param3,param4,param5,param6);
      }
      
      public function onStorageFull() : void
      {
      }
      
      public function requestEnterBanghuiBossMap() : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestEnterBanghuiBossMap();
         }
      }
      
      public function requestCompleteEventLoop(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getEventProcessor().requestCompleteEventLoop(param1,param2);
         }
      }
      
      public function onSpawnPlayerMonsterControl(param1:Boolean, param2:PlayerMonsterSpawnInfo) : void
      {
         API.world.monsterHandler.addPlayerMobControl(param1,param2);
      }
      
      public function requestDenyPartyInvitation(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestDenyPartyInvitation(param1);
         }
      }
      
      public function requestGetShowItemInfo(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function onPlayerShopSaleInfo(param1:SaleInfo, param2:Array) : void
      {
         var _loc5_:SaleInfo = null;
         var _loc6_:ItemData = null;
         var _loc3_:Array = new Array();
         var _loc4_:int = 1;
         for each(var _loc7_ in param2)
         {
            _loc5_ = _loc7_;
            _loc7_;
            _loc6_ = ItemFactory.createSingleItem(_loc5_.itemId);
            _loc6_.count = 1;
            _loc6_.position = _loc4_++;
            _loc6_.sellDesc = CN.PLAYER_SHOP_SALE_ARTICLE.concat(_loc5_.sales,CN.PLAYER_SHOP_REVENUE_ARTICLE,_loc5_.gains,CN.PLAYER_SHOP_SALEALL_COIN,param1.sales,CN.PLAYER_SHOP_REVENUE_COIN,param1.gains,CN.CHARACTOR_GOLD_COIN);
            _loc3_.push(_loc6_);
         }
      }
      
      public function onBuddyNonVisible() : void
      {
      }
      
      public function onPlayerDamageByPlayer(param1:int, param2:TakePlayerDamageInfo) : void
      {
         AbstractSkillEffect.applyPlayerSkillHit(param1,param2);
      }
      
      public function onDropItemFromMap(param1:ItemDropInfo) : void
      {
         DropItemHandler.getInstance().addDropItem(param1);
      }
      
      public function onMinxinUpdate(param1:Object) : void
      {
         HuSongQuestManager.getInstance().receiveRefurbishLevel(param1);
      }
      
      public function onMoveAndMergeWithRestInventoryItem(param1:MoveAndMergeWithRestInventoryItemInfo) : void
      {
         ItemManager.getInstance().moveAndMergeWithRestInventoryItem(param1);
      }
      
      public function onPlayerShopFull() : void
      {
         _logger.debug("onPlayerShopFull");
      }
      
      public function onRouQuan_stageupResult(param1:int, param2:Boolean) : void
      {
         RouQuanManager.getInstance().onRouQuan_stageupResult(param1,param2);
      }
      
      public function onCzHuodong_updateWildcardStatus(param1:Object) : void
      {
         OldPlayerActivityManager.getInstance().onCzHuodong_updateWildcardStatus(param1);
      }
      
      public function onPetDelete(param1:Number) : void
      {
         PetDataManage.getInstance().delPet(param1);
         var _loc2_:PetWindow = API.ui.content.petWindow;
         if(!_loc2_)
         {
            return;
         }
         if(_loc2_.currentPet == param1)
         {
            _loc2_.selectedPet(0);
         }
         else
         {
            _loc2_.updateShouLanList();
         }
      }
      
      private function __buddy_request__() : void
      {
      }
      
      public function requestMarryList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestMarryList();
         }
      }
      
      public function Friend_requestDongta() : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestDongta();
         }
      }
      
      public function requestChatInPlayerShop(param1:String, param2:*) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestChatInPlayerShop(param1,param2);
         }
      }
      
      public function onFangChenmiTimeout() : void
      {
         ChengMiSystemManager.getInstance().onFangChenmiTimeout();
      }
      
      public function requestStageUp(param1:int, param2:int, param3:Boolean, param4:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestStageUp(param1,param2,param3,param4);
         }
      }
      
      public function onLingEquipWashUpResult(param1:int, param2:int, param3:Array) : void
      {
         LingQiManager.getInstance().onLingEquipWashUpResult(param1,param2,param3);
      }
      
      public function requestExchange_search(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.exchangeProcessor.requestExchange_search(param1);
         }
      }
      
      private function __party_request__() : void
      {
      }
      
      public function onShowCocoNutsGain(param1:GainInfo) : void
      {
      }
      
      public function requestMoveMonster(param1:MoveMonsterInfo) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMoveMonster(param1);
         }
      }
      
      public function onHealStateChange(param1:int, param2:int, param3:int) : void
      {
         HealHandler.getInstance().healStateChange(param1,param2,param3);
      }
      
      public function onQuestProgessUpdateAll(param1:QuestStatusInfo) : void
      {
         var _loc2_:int = param1.questId;
         var _loc3_:int = param1.status;
         var _loc4_:Object = param1.data;
         _logger.debug("questId = {0}, status = {1}, data = {2}",_loc2_,_loc3_,ObjectUtil.toString(_loc4_));
         QuestDataManager.getInstance().onQuestProgessUpdateAll(param1);
      }
      
      public function requestXinfaChange(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.healProcessor.requestXinfaChange(param1);
         }
      }
      
      public function onWar3V3_CountDown(param1:int, param2:int) : void
      {
         KuaFuManager.getInstance().onWar3V3_CountDown(param1,param2);
      }
      
      public function onWrongCouponCode() : void
      {
      }
      
      public function reqeustBanBuddyByName(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.requestBanBuddyByName(param1);
         }
      }
      
      public function Friend_requestSendMsg(param1:String, param2:*) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestSendMsg(param1,param2);
         }
      }
      
      public function requestBanghuiQueryBanghuiList(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestQueryBanghuiList(param1,param2);
         }
      }
      
      public function onChangeChannelToPlayer(param1:String, param2:int, param3:int, param4:int, param5:int, param6:int) : void
      {
         this.onChangeChannel(param1,param2,param3,param4,param5);
         this._playerId = param6;
      }
      
      public function requestWarWorldcup_enterZhuWei() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.enterZhuWei();
         }
      }
      
      public function requestSecondLevelPassword_modifyPassword(param1:String, param2:String, param3:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.modifyPassword(param1,param2,param3);
         }
      }
      
      public function onWarBag_updateItem(param1:int, param2:IItem) : void
      {
         KuaFuManager.getInstance().onWarBag_updateItem(param1,param2);
      }
      
      public function onLunHuiYan_foreignStatus(param1:int, param2:int) : void
      {
         LunHuiYanManager.getInstance().onLunHuiYan_foreignStatus(param1,param2);
      }
      
      private function __gift__() : void
      {
      }
      
      public function onBangHuiBoss_showPrize(param1:int, param2:int, param3:int) : void
      {
         API.ui.content.showFamillyPetFinisheWindow(param1,param2,param3);
      }
      
      public function requestSecondLevelPassword_requestModifyPassword() : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.requestModifyPassword();
         }
      }
      
      private function __wang__() : void
      {
      }
      
      public function onMobRealAttack(param1:AttackInfo) : void
      {
         if(param1 && param1.isPlayer == 1 && param1.characterId == API.player.objectId)
         {
            return;
         }
         AbstractSkillEffect.applySkillHitMob(param1);
      }
      
      public function requestConfirmTradeComplete() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestConfirmTradeComplete();
         }
      }
      
      public function onFriend_taStart(param1:Object) : void
      {
         ProposalWindowController.getInstance().setData(param1);
      }
      
      public function Friend_requestDeleteRecent(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestDeleteRecent(param1);
         }
      }
      
      public function requestStopMonsterAggro(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestStopMonsterAggro(param1);
         }
      }
      
      public function onEquipInlayInfo(param1:int, param2:Array) : void
      {
         if(API.ui.content.stoneCarryWindow)
         {
            API.ui.content.stoneCarryWindow.handlerReslut(param1,param2);
         }
         else if(API.ui.content.gouYuCarryWindow)
         {
            API.ui.content.gouYuCarryWindow.handlerReslut(param1,param2);
         }
      }
      
      public function onGiftFinish(param1:String, param2:int, param3:int) : void
      {
      }
      
      public function requestBanghuiShopData() : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestBanghuiShopData();
         }
      }
      
      public function onFriend_receiveDong(param1:Object) : void
      {
         Earthquake.go(API.map,10,ConsorPaneController.DONG_TA_TIME);
      }
      
      public function onForgeStrength(param1:int, param2:int) : void
      {
         EquipManager.getInstance().onForgeStrength(param2);
      }
      
      public function requestLockTrade() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestLockTrade();
         }
      }
      
      public function requestMultiChatForGuild(param1:String, param2:* = null) : void
      {
         var _loc3_:ChatMessage = null;
         if(this.channelClient)
         {
            _loc3_ = new ChatMessage(ChatMessageType.GUILD,param1,"",param2);
            this.channelClient.chatProcessor.requestChatMessage(_loc3_);
         }
      }
      
      public function onPlayerShopChat(param1:int, param2:String, param3:*) : void
      {
      }
      
      public function requestSecondLevelPassword_releaseLock(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.secondLevelPasswordProcessor.releaseLock(param1);
         }
      }
      
      public function onDenyPartyApplication(param1:PartyCharacter) : void
      {
         API.ui.addNotice(CN.replaceString(CN.TROOP_REFUSE_APPLY_TIP,param1.partyCharName));
      }
      
      public function onFriend_receiveChatList(param1:Object) : void
      {
         ConsorPaneController.getInstance().setChatList(param1);
      }
      
      public function requestCreateParty() : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestCreateParty();
         }
      }
      
      public function requestGainEverydayGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestGainEverydayGift();
         }
      }
      
      public function requestInviteToMessenger(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.messengerProcessor.requestInviteToMessenger(param1);
         }
      }
      
      public function onNotFindChar() : void
      {
         API.ui.addNotice("没找到该玩家");
      }
      
      private function __itemEffect__() : void
      {
      }
      
      public function requestCard_getNodeInfo(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.cardProcessor.requestCard_getNodeInfo(param1,param2);
         }
      }
      
      public function disconnectFromServer() : void
      {
         this.clearPendingMonsterKills();
         if(this.loginClient)
         {
            this.loginClient.baseListener = null;
            this.loginClient.disconnect();
            this.loginClient = null;
         }
         else if(this.channelClient)
         {
            this.channelClient.baseListener = null;
            this.channelClient.disconnect();
            this.channelClient = null;
         }
      }
      
      public function onFriend_taErrMsg(param1:Object) : void
      {
      }
      
      public function onTutor_updateGainList(param1:Object) : void
      {
         ShituListManage.getIntance().gainList = param1["gains"];
      }
      
      public function onCanJuanHeChengResult(param1:Boolean) : void
      {
         API.ui.content.equipUpgrageWindow.operationResultHandler(param1);
      }
      
      public function onPlayerDamageByPet(param1:int, param2:TakePetDamageInfo) : void
      {
         AbstractSkillEffect.applyPetSkillHit(param1,param2);
      }
      
      public function requestPvePlayerInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pveProcessor.requestPvePlayerInfo();
         }
      }
      
      public function requestBaoXiang_open(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.baoxiangProcessor.requestBaoXiang_open(param1);
         }
      }
      
      public function onTutor_gainFameExp(param1:Object) : void
      {
      }
      
      public function requestEvolutionUp(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestEvolutionUp(param1,param2);
         }
      }
      
      public function requestSpirit_move(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.spiritProcessor.requestSpirit_move(param1,param2);
         }
      }
      
      public function requestCharSearchInMap(param1:int, param2:Object = null) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestCharSearchInMap(param1);
         }
      }
      
      public function requestXianFa_buy() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestXianFa_buy();
         }
      }
      
      public function onMobDamageMob(param1:MobDamageMobInfo) : void
      {
         this.onDamageMonster(param1.monsterOid,param1.damage);
      }
      
      public function onPaiHang_searchResult(param1:int, param2:Boolean, param3:int, param4:Array) : void
      {
         var _loc5_:* = API.ui.content.rankWindow;
         if(_loc5_)
         {
            _loc5_.setData(param1,param2,param4);
         }
         var _loc6_:* = API.ui.content.rankWindow2;
         if(_loc6_)
         {
            RankWindowManager.getInstance().onPaiHang_searchResult(param1,param2,param3,param4);
         }
      }
      
      public function onPartyDisband(param1:int, param2:int) : void
      {
         RelationShipHandler.getInstance().onPartyDisband(param1,param2);
      }
      
      public function requestAddPlusCnt(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestAddPlusCnt(param1,param2);
         }
      }
      
      public function requestWar3V3_flagOccupation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.war3V3FlagOccupationProcessor.sendFlagOccupationMessage(param1);
         }
      }
      
      public function requestBanghuiLeave() : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestLeave();
         }
      }
      
      public function onShowBoughtCashShopQuestItem(param1:int, param2:int) : void
      {
      }
      
      public function requestPlayerAttackInfo(param1:PlayerAttackInfo) : void
      {
         if(this.channelClient)
         {
            ++SkillHandler.getInstance().fired_not_replay_count;
            this.channelClient.allInOneProcessor.requestPlayerAttackInfo(param1);
         }
      }
      
      public function requestGetZhongQiuLiBao() : void
      {
         if(this.channelClient)
         {
            this.channelClient.zhongQiuHuodongProcessor.requestGetLiBao();
         }
      }
      
      private function __trade_response__() : void
      {
      }
      
      public function onTutor_updateTutorData(param1:Object) : void
      {
         ShituListManage.getIntance().updataGainList(param1);
      }
      
      public function requestCloseStorage() : void
      {
         if(this.channelClient)
         {
            this.channelClient.storageProcessor.requestCloseStorage();
         }
      }
      
      public function requestMergeHuiZhangStone(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestMergeHuiZhangStone(param1);
         }
      }
      
      public function requestEquipItem(param1:int, param2:int, param3:Boolean = false) : void
      {
         if(this.channelClient)
         {
            this.channelClient.inventoryProcessor.requestEquipItem(param1,param2,param3);
         }
      }
      
      public function onVersionOK() : void
      {
         var _loc1_:Object = null;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(this.loginClient)
         {
            if(Config.TO_LOGIN_FROM_PAGE)
            {
               _loc1_ = Config.Page_params;
               this.loginClient.loginProcessor.loginFromUrl(_loc1_);
            }
            else
            {
               _loc2_ = Config.DEBUG_USERNAME;
               _loc3_ = Config.DEBUG_PASSWORD;
               _loc4_ = int(parseInt(Config.DEBUG_SERVERID));
               _logger.debug("loginClient version check ok, do login, user = {0}, pass = {1}",_loc2_,_loc3_);
               this.loginClient.loginProcessor.login(_loc2_,_loc3_,_loc4_);
            }
         }
         else if(this.channelClient)
         {
            _logger.debug("channelClient version check ok, requestPlayerLoggedIn, selectedId = {0}",this.charIdSelected);
            _loc5_ = this.serverIPChannelId;
            _loc6_ = this.serverIPTimeStamp;
            this.channelClient.allInOneProcessor.requestPlayerLoggedIn(this.charIdSelected,_loc5_,_loc6_,this._playerId,this._targetMap);
            this._playerId = -1;
            this._targetMap = -1;
         }
      }
      
      public function onMaiLevelupInfo(param1:MaiLevelupInfo) : void
      {
      }
      
      public function onStallRemoveItem(param1:int, param2:int) : void
      {
         StallDataManager.getInstance().onStallRemoveItem(param1,param2);
      }
      
      public function onNPCTalkJobTransfer(param1:NPCTalkJobTransfer) : void
      {
         JobTransferWindow.showWindow(param1);
      }
      
      public function requestReviveInplace(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestReviveInplace(param1);
         }
      }
      
      public function requestNPCTalk(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcTalkProcessor.requestNPCTalk(param1);
            WaiGuaHandler.getInstance().onBeforeTalkToNpc(param1);
         }
      }
      
      public function onCoupleAttack(param1:CoupleAttackInfo) : void
      {
         AttackHandler.getInstance().addAttack(param1);
      }
      
      public function Friend_requestDeleteEnemy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestDeleteEnemy(param1);
         }
      }
      
      public function onFriend_receiveMarryOver() : void
      {
         MarryTableManager.getInstance().receiveMarryOver();
      }
      
      public function onSelectChar(param1:int) : void
      {
         this.charIdSelected = param1;
      }
      
      private function __trade_request__() : void
      {
      }
      
      public function onForfeitQuest(param1:int) : void
      {
         QuestDataManager.getInstance().giveUpQuest(param1);
      }
      
      public function Tutor_requestFetchFame() : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestFetchFame();
         }
      }
      
      public function onChujieHuodong_chunJieQianDaoSuccess(param1:Boolean) : void
      {
         ChunJieHuoDongManager.getInstance().onChujieHuodong_chunJieQianDaoSuccess(param1);
      }
      
      public function requestHealStop() : void
      {
         if(this.channelClient)
         {
            this.channelClient.healProcessor.requestHealStop();
         }
      }
      
      public function requestBanghuiQueryBanghuiSummary(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestQueryBanghuiSummary(param1);
         }
      }
      
      public function onReduceFameResponse(param1:String, param2:int) : void
      {
      }
      
      public function onMoveMonsterResponse(param1:MoveMonsterResponse) : void
      {
      }
      
      public function onDamageMonster(param1:int, param2:int) : void
      {
         MonsterHandler.getInstance().addMonsterDamage(param1,param2);
      }
      
      public function Friend_requestRefuseTa(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestRefuseTa(param1);
         }
      }
      
      public function requestBiguan(param1:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestBiguan(param1);
         }
      }
      
      public function onWarBag_addItem(param1:int, param2:IItem) : void
      {
         KuaFuManager.getInstance().onWarBag_addItem(param1,param2);
      }
      
      public function onFlag_stopFlagBuff(param1:int, param2:int) : void
      {
         SkillHandler.getInstance().removeFlagBuff(param1,param2);
      }
      
      public function PK_requestOpenPanel() : void
      {
         if(this.channelClient)
         {
            this.channelClient.pkProcessor.PK_requestOpenPanel();
         }
      }
      
      public function onPlayFilm(param1:int) : void
      {
      }
      
      public function requestBanghuiAcceptApply(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestAcceptApply(param1);
         }
      }
      
      public function requestSkillLevelUp(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.skillChangeProcessor.requestSkillLevelUp(param1);
         }
      }
      
      public function onHuiZhangStoneMergeResponse(param1:int, param2:int, param3:int, param4:int) : void
      {
         API.ui.content.beastBadgeCreateWindow.stoneComposePane.updateResultAndLeftCel(param1,param2,param3,param4);
      }
      
      public function onShowStrength() : void
      {
      }
      
      public function onHueyueduShowPanel(param1:Array, param2:int, param3:int) : void
      {
         ActivityTaskManager.getInstance().updateShowPanel(param1,param2,param3);
      }
      
      public function onStopControllingMonster(param1:int) : void
      {
         API.world.monsterHandler.stopControl(param1);
      }
      
      public function requestBanghuiQueryBanghuiMemberList(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestQueryBanghuiMemberList(param1);
         }
      }
      
      public function onBaoXiang_destory(param1:int) : void
      {
         ChestHandler.getInstance().remove(param1);
      }
      
      public function onBanghuiFlag(param1:Object) : void
      {
         API.ui.content.addFamilyFlagBuff(param1);
         FamillyManager.getInstance().onUpgradeFamilly(param1);
      }
      
      public function onFriend_divorceFail(param1:Object) : void
      {
      }
      
      public function requestFudaiStart() : void
      {
         if(this.channelClient)
         {
            this.channelClient.fudaiProcessor.requestFudaiStart();
         }
      }
      
      public function requestVip_openMedicineByYuanBao() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_openMedicineByYuanBao();
         }
      }
      
      public function requestVip_sweep(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_sweep(param1);
         }
      }
      
      public function requestVip_sweepClaim(param1:int, param2:int = 0) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_sweepClaim(param1,param2);
         }
      }
      
      public function requestVip_sweepLoadPending() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_sweepLoadPending();
         }
      }
      
      public function requestVip_pveSweep() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVip_pveSweep();
         }
      }
      
      public function onSpirit_updateSpiritItem(param1:CocoSpirit) : void
      {
         YiZhiManager.getInstance().onSpirit_updateSpiritItem(param1);
      }
      
      public function onDecodingError(param1:Error) : void
      {
         _logger.error("packet decoding error, msg = {0}",param1.message);
         throw param1;
      }
      
      public function onPk_updatePkLevel(param1:int) : void
      {
         PvpManager.getInstance().onPk_updatePkLevel(param1);
      }
      
      public function onMuyeBattle_leavePlayer(param1:int) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_leavePlayer(param1);
      }
      
      public function onCzHuodong_updateStatus(param1:Object) : void
      {
         DataCenter.getInstance().activityPrizes = param1;
         if(API.ui.content.prizeWindow)
         {
            API.ui.content.prizeWindow.onCzHuodong_updateStatus(param1);
         }
         API.ui.content.smallMapWindow.showActivityPrizeView(param1);
      }
      
      public function onBanghuiCheckNameResult(param1:Object) : void
      {
         FamillyManager.getInstance().checkNameResult(param1);
      }
      
      public function onOpenPvp_warfieldClock(param1:int) : void
      {
         if(API.player)
         {
            API.player.player_warfieldClock(param1);
         }
      }
      
      public function requestAnQi_SetOpenStatus(param1:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.anqiProcessor.requestAnQi_SetOpenStatus(param1);
         }
      }
      
      public function requestCanJiaMarryTable(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestCanJiaMarryTable(param1,param2,param3);
         }
      }
      
      public function onFriend_receiveTaInfo(param1:CharacterFullInfo, param2:CharApInfo) : void
      {
         ConsorPaneController.getInstance().setData(param1,param2);
      }
      
      public function onConnection() : void
      {
         _logger.debug("connection established to server");
      }
      
      public function onFlag_flagList(param1:Array) : void
      {
         FamillyManager.getInstance().onFlag_flagList(param1);
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.anchorFalg(param1);
         }
      }
      
      public function requestShowCategoryGoods(param1:int, param2:int, param3:int, param4:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestShowCategoryGoods(param1,param2,param3,param4);
         }
      }
      
      public function requestGainPrize(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.localPkProcessor.requestGainPrize(param1);
         }
      }
      
      public function onChujieHuodong_JiQingManManInfo(param1:int) : void
      {
         ChunJieHuoDongManager.getInstance().onSiQingManManResult(param1);
      }
      
      public function requestWisperToAllFriends(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestWisperToAllFriends(param1);
         }
      }
      
      public function requestJadeUninlay(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestJadeUninlay(param1,param2);
         }
      }
      
      public function onShowInlay() : void
      {
      }
      
      public function onTransferFromCashShopToInventory(param1:int, param2:IItem) : void
      {
      }
      
      private function initClass() : void
      {
      }
      
      public function onShowUninlay() : void
      {
      }
      
      public function onFriend_refuseTa(param1:Object) : void
      {
         API.ui.addNotice(CN.replaceString(LangUtil.get("DUIFANG_JUJUE_JIEHUN_QINGQIU"),param1.name));
      }
      
      public function requestAddBuddy(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.requestAddBuddy(param1);
         }
      }
      
      public function requestTaSkill() : void
      {
         if(this.channelClient)
         {
            this.channelClient.friendProcessor.requestTaSkill();
         }
      }
      
      public function requestTargetCharacterInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTargetCharacterInfo(param1);
         }
      }
      
      public function onWarFlag_spawn(param1:WarFlag) : void
      {
         BgFlagHandler.getInstance().addFlag(param1);
      }
      
      public function requestLeaveParty() : void
      {
         if(this.channelClient)
         {
            this.channelClient.partyProcessor.requestLeaveParty();
         }
      }
      
      public function requestNPCShopRechargeItem(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestNPCShopRechargeItem(param1);
         }
      }
      
      public function onBanghuiInvitation(param1:Object) : void
      {
         FamillyManager.getInstance().onAcceptFamillyInvite(param1);
      }
      
      public function reqeustAcceptBuddy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.reqeustAcceptBuddy(param1);
         }
      }
      
      public function onCashShopInventory(param1:Array, param2:Int32List) : void
      {
      }
      
      private function __huodongpanel__() : void
      {
      }
      
      public function onGloblePaihang_showPaihangList(param1:Array) : void
      {
         KuaFuChargeManager.getInstance().receiveChargeRankList(param1);
      }
      
      public function onUpdatePortalStat(param1:int, param2:int, param3:Boolean, param4:String) : void
      {
         API.map.onUpdatePortalStat(param1,param2,param3,param4);
      }
      
      public function onChujieHuodong_showChunjieHuodong() : void
      {
         ChunJieHuoDongManager.getInstance().startChunJieHuoDong();
      }
      
      public function onWarPanel_updateAreaExpRate(param1:int) : void
      {
         KuaFuManager.getInstance().onWarPanel_updateAreaExpRate(param1);
      }
      
      public function onMuyeBattle_totalList(param1:Array) : void
      {
         MuYeDaZhanManager.getInstance().onMuyeBattle_totalList(param1);
      }
      
      public function requestVisitPlayerShop(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tradeProcessor.requestVisitPlayerShop(param1);
         }
      }
      
      public function requestRepairEquip(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestRepairEquip(param1);
         }
      }
      
      public function onBaoXiang_spawn(param1:BaoXiang) : void
      {
         ChestHandler.getInstance().add(param1);
      }
      
      public function onFriend_receiveTaSkill(param1:int, param2:SkillInfoList) : void
      {
         if(param2)
         {
            API.dataCenter.otherSkillInfoList = param2;
            API.dataCenter.taLevel = param1;
            API.ui.content.showOtherSkillWinow();
         }
         else
         {
            API.ui.addNotice(LangUtil.get("DUIFANG_BUZAIXIAN"));
         }
      }
      
      public function onPlayerShopVisitorAdd(param1:VisitorInfo) : void
      {
         _logger.debug("onPlayerShopVisitorAdd = {0}",ObjectUtil.toString(param1));
      }
      
      public function requestMonsterRemove(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestMonsterRemove(param1);
         }
      }
      
      public function onRemoveDropItemOwner(param1:int) : void
      {
         DropItemHandler.getInstance().removeDropItemOwner(param1);
      }
      
      public function onDamagePlayer(param1:DamagePlayerInfo) : void
      {
         DamageHandler.getInstance().addDamage(param1);
      }
      
      public function onWar3V3_StartInfo(param1:int) : void
      {
         BgFlagHandler.getInstance().setMyFlagColor(param1);
         KuaFuManager.getInstance().onWar3V3_StartInfo(param1);
      }
      
      private function __party_response__() : void
      {
      }
      
      public function Tutor_autoAcceptTutor(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestAutoAcceptTutor(param1);
         }
      }
      
      public function requestCzHuodong_updateStatus() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestCzHuodong_updateStatus();
         }
      }
      
      private function __banghui__() : void
      {
      }
      
      public function onSword_foreignStatus(param1:int, param2:int) : void
      {
      }
      
      public function onWhisperFindData(param1:WhisperFindData) : void
      {
         if(param1.resultType == WhisperFindData.RESULT_TYPE_FAILED)
         {
            API.ui.content.chatPane.addOfflineWarning(param1.targetPlayerName);
         }
         else
         {
            API.ui.content.chatPane.setWhisperInput(param1.targetPlayerName);
         }
      }
      
      private function swapMap() : void
      {
         var _loc2_:String = null;
         var _loc1_:Array = SwfCal.getInstance().fullAllSwfNames();
         for each(_loc2_ in _loc1_)
         {
            SwfLibManager.getInstance().addSwfToLoad(_loc2_,true,true,true);
         }
         SamllMapSwaper.getInstance().clear();
         SamllMapSwaper.getInstance().fadeIn();
         MapSwaper.getInstance().clear();
         MapSwaper.getInstance().fadeIn();
         API.waiGuaHandler.onTransferSuccess();
         HuSongQuestManager.getInstance().onTransferSuccess();
         ActivityTaskManager.getInstance().onTransferSuccess();
      }
      
      public function onFriend_addTaFail(param1:Object) : void
      {
      }
      
      public function requestPetPickUp(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestPetPickUp(param1,param2);
         }
      }
      
      public function requestExchange_listAll() : void
      {
         if(this.channelClient)
         {
            this.channelClient.exchangeProcessor.requestExchange_listAll();
         }
      }
      
      public function requestVisitedMaps() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestVisitedMaps();
         }
      }
      
      public function onUpdateCharLook(param1:CharLookUpdateInfo) : void
      {
         CharacterHandler.getInstance().updateCharLook(param1);
      }
      
      public function onRemovePet(param1:int, param2:Number, param3:int) : void
      {
         API.petHandler.onRemovePet(param1,param2,param3);
      }
      
      public function requestCallOutPet(param1:Number) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestCallOutPet(param1);
         }
      }
      
      public function onRemoveMist(param1:int) : void
      {
      }
      
      public function onPveEnterInfo(param1:Array) : void
      {
         UIConfig.bailianEnterInfoList = param1;
         if(API.ui.content.bailianWindow)
         {
            API.ui.content.bailianWindow.updatePveEnterInfo();
         }
      }
      
      public function onForeignCharAllskillLevel(param1:int, param2:int) : void
      {
         CharacterHandler.getInstance().onForeignCharAllskillLevel(param1,param2);
      }
      
      public function onMovePlayerByServer(param1:int, param2:Point) : void
      {
         var _loc3_:Character = World.getInstance().player;
         if(param1 == _loc3_.objectId)
         {
            _loc3_.grounded = _loc3_.landed = false;
            _loc3_.currFoothold = null;
            _loc3_.setPosition(param2);
            _loc3_.cameraTurnThisTick = true;
         }
      }
      
      public function onDeleteChar(param1:Boolean) : void
      {
      }
      
      public function requestCureMapFlag(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.mapFlagProcessor.requestCureMapFlag(param1);
         }
      }
      
      public function Tutor_requestFetchFameExp(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestFetchFameExp(param1);
         }
      }
      
      public function onMaiStatistic(param1:MaiStatistic) : void
      {
         JingMaiSource.getInstance().maiData = param1;
      }
      
      public function onServerListEnd() : void
      {
         var _loc1_:Object = new Object();
         _loc1_.areaName = CN.AREA_NAME;
         _loc1_.serverList = this.serverArr;
      }
      
      public function requestMergeStone(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestMergeStone(param1);
         }
      }
      
      public function requestMergeStoneLucky(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestMergeStoneLucky(param1,param2);
         }
      }
      
      public function requestRongHun(param1:Number, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.petProcessor.requestRongHun(param1,param2);
         }
      }
      
      public function requestWarWorldcup_queryMatchResult() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warWorldcupProcessor.queryMatchResult();
         }
      }
      
      public function requestCopy_open(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.copyProcessor.requestCopy_open(param1);
         }
      }
      
      public function onUpdatePartyMemberStats(param1:PartyMemberStats) : void
      {
         RelationShipHandler.getInstance().onUpdatePartyMemberStats(param1);
      }
      
      public function onBanghuiSummary(param1:Object) : void
      {
         FamillyManager.getInstance().onBanghuiSummary(param1);
      }
      
      public function onTutor_addStudent(param1:Object) : void
      {
      }
      
      public function requestWarPanel_gain3v3Award() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_gain3v3Award();
         }
      }
      
      public function onQuestProgessUpdate(param1:int, param2:int, param3:String, param4:Object) : void
      {
         _logger.debug("questId = {0}, updateId = {1}, name = {2}, data = {3}",param1,param2,param3,ObjectUtil.toString(param4));
         QuestDataManager.getInstance().onQuestProgessUpdate(param1,param2,param3,param4);
      }
      
      public function onCopy_updateEnteringStat(param1:int, param2:int, param3:int) : void
      {
         if(API.ui.content.remitCoypWindow)
         {
            API.ui.content.remitCoypWindow.updateEnteringStat(param1,param2,param3);
         }
      }
      
      public function requestCzHuodong_gain(param1:String, param2:String, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestCzHuodong_gain(param1,param2,param3);
         }
      }
      
      private function getTroopAverageLevel(param1:Array) : int
      {
         var _loc2_:int = 0;
         var _loc3_:PartyCharacter = null;
         for each(var _loc4_ in param1)
         {
            _loc3_ = _loc4_;
            _loc4_;
            _loc2_ += _loc3_.level;
         }
         return Math.floor(_loc2_ / param1.length);
      }
      
      public function onItemCooldown(param1:int, param2:int, param3:int) : void
      {
         API.dataCenter.setItemsCoolWithCoolType(param1,param3);
      }
      
      public function onBanghuiList(param1:int, param2:int, param3:int, param4:Array) : void
      {
         FamillyManager.getInstance().onBanghuiList(param1,param2,param3,param4);
      }
      
      public function onCopy_showEnteringStats(param1:int, param2:int, param3:CopyPlayerInfo, param4:Array) : void
      {
         if(API.ui.content.coypWindow)
         {
            API.ui.content.coypWindow.onCloseBtnClick(null);
         }
         API.ui.content.showRemitCopyWindow();
         if(API.ui.content.remitCoypWindow)
         {
            API.ui.content.remitCoypWindow.setData(param1,param2,param3,param4);
         }
      }
      
      public function requestQuestLoopComplete(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.questProcessor.requestQuestLoopComplete(param1);
         }
      }
      
      public function onBuffHeCheng_showPanel(param1:Object) : void
      {
         API.ui.content.showLiaoLiWindow();
      }
      
      public function onUpdateMessengerPlayer(param1:int, param2:CharacterLook, param3:int, param4:String, param5:int) : void
      {
      }
      
      public function onCopy_startCopyEffect(param1:int) : void
      {
         if(API.ui.content.coypWindow)
         {
            API.ui.content.coypWindow.onCloseBtnClick(null);
         }
      }
      
      public function onXiuLianAction(param1:int, param2:Object) : void
      {
         var _loc3_:* = API.ui.content.windowMap[UIConfig.XIULIAN_WINDOW];
         if(!_loc3_)
         {
            API.ui.content.showXiuLianWindow();
            _loc3_ = API.ui.content.windowMap[UIConfig.XIULIAN_WINDOW];
         }
         switch(param1)
         {
            case 0:
               _loc3_.resetStats();
               break;
            case 1:
               _loc3_.updateStats(param2);
               break;
            case 2:
               _loc3_.setRunning(Boolean(param2.running));
               _loc3_.updateStats(param2);
               break;
            case 3:
               _loc3_.showCollapsedSummary(String(param2.summary));
               break;
            case 5:
               _loc3_.updateStats(param2);
         }
      }
      
      private function __cashshop_response() : void
      {
      }
      
      public function requestRemoveRecentBuddy(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.buddyProcessor.requestRemoveRecentBuddy(param1);
         }
      }
      
      public function requestLunHuiYan_StageUp() : void
      {
         if(this.channelClient)
         {
            this.channelClient.lunhuiyanProcessor.requestLunHuiYan_StageUp();
         }
      }
      
      public function onTutor_queryTutors(param1:Object) : void
      {
         ShituListManage.getIntance().tutorsArr = param1["tutors"];
         API.ui.content.showAcceptPrenticeOrTeacherWindow(AcceptPrenticeOrTeacherWindow.PRENTICE_TYPE);
      }
      
      public function onFriend_requestTaFail(param1:Object) : void
      {
      }
      
      public function requestQueryFirstLoginGift() : void
      {
         if(this.channelClient)
         {
            this.channelClient.giftProcessor.requestQueryFirstLoginGift();
         }
      }
      
      public function onAddBuddyFailure() : void
      {
      }
      
      public function onWarBag_moveAndMergeItem(param1:MoveAndMergeInventoryItemInfo) : void
      {
         KuaFuManager.getInstance().onWarBag_moveAndMergeItem(param1);
      }
      
      public function onFlag_changeFlagHp(param1:int, param2:int, param3:int) : void
      {
         FamillyManager.getInstance().onFlag_changeFlagHp(param1,param2,param3);
         FlagHandler.getInstance().showHp(param1,param2,param3);
      }
      
      public function onLocalPk_status(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Array, param7:int, param8:int, param9:int, param10:int) : void
      {
         JueDouManager.getInstance().onLocalPk_status(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10);
      }
      
      public function onXieLunYan_foreignStatus(param1:int, param2:int) : void
      {
         API.characterHandler.updateXieLunYanState(param1,param2);
      }
      
      public function requestTargetFlagInfo(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestTargetFlagInfo(param1);
         }
      }
      
      public function onHuodong_activeList(param1:Array) : void
      {
         EquipManager.getInstance().onHuodong_activeList(param1);
      }
      
      public function requestMuyeBattle_clickIcon() : void
      {
         if(this.channelClient)
         {
            this.channelClient.muyeBattleProcessor.requestPanelInfo();
         }
      }
      
      public function requestItemPickup(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.inventoryProcessor.requestItemPickup(param1);
         }
      }
      
      public function onKunChongStrength(param1:int, param2:int) : void
      {
         KunChongManager.getInstance().onKunChongStrength(param1,param2);
      }
      
      public function requestBanghuiQueryBanghuiContribution(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.banghuiProcessor.requestQueryBanghuiContribution(param1);
         }
      }
      
      public function login() : void
      {
         this.loginClient = new LoginClient(Config.IP,Config.PORT);
         this.loginClient.macAddress = LocalGUID.getMacAddress();
         this.loginClient.loginListener = this;
         this.loginClient.connect();
      }
      
      public function onTutor_removeStudent(param1:Object) : void
      {
      }
      
      public function onMoveMonster(param1:MoveMonsterInfo) : void
      {
         var _loc2_:int = param1.objectId;
         var _loc3_:MovementList = param1.movements;
         API.world.monsterHandler.addMonsterMovement(_loc2_,_loc3_);
      }
      
      public function onRemoveItemFromMap(param1:RemoveItemInfo) : void
      {
         DropItemHandler.getInstance().removeDropItem(param1);
      }
      
      public function requestHeroPlayerInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.heroProcessor.requestHeroPlayerInfo();
         }
      }
      
      public function requestOpenPvp_changeMode(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.openPvpProcessor.requestOpenPvp_changeMode(param1);
         }
      }
      
      public function onFriend_findEnemyResult(param1:Object) : void
      {
         FriendChatManage.getInstance().onFriend_findEnemyResult(param1);
      }
      
      public function onDenyRequest(param1:String) : void
      {
         API.ui.addNotice(param1 + " 拒绝了你的组队邀请！");
      }
      
      public function requestTouchReactor(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.reactorProcessor.requestTouchReactor(param1);
         }
      }
      
      public function onChangeChannel(param1:String, param2:int, param3:int, param4:int, param5:int) : void
      {
         this.nowChangingChannel = true;
         this.serverIPChannelId = param3;
         this.serverIPTimeStamp = param4;
         this.serverIPTime = getTimer();
         this._channelType = param5;
         if(param5 == 0)
         {
            this._chanelIp = param1;
            this._channelPort = param2;
            this._channelId = param3;
         }
         this.channelClient.disconnect();
         this.channelClient = null;
         this.channelClient = new ChannelClient(param1,param2);
         this.channelClient.macAddress = LocalGUID.getMacAddress();
         this.channelClient.channelListener = this;
         this.channelClient.connect();
         this.nowChangingChannel = false;
         KuaFuManager.getInstance().channelType = param5;
      }
      
      public function onVersionFailed() : void
      {
         _logger.debug("server version wrong");
         if(this.loginClient)
         {
            this.loginClient.disconnect();
         }
         else if(this.channelClient)
         {
            this.channelClient.disconnect();
         }
      }
      
      public function requestMobAttack(param1:AttackInfo) : void
      {
         if(this.channelClient)
         {
            this.applyClientPveAttack(param1);
            this.channelClient.allInOneProcessor.requestMobAttack(param1);
         }
      }
      
      private function eliteCombatMultiplier(param1:Monster, param2:int) : Number
      {
         var _loc3_:Number = 1;
         var _loc4_:MobJingYingInfo = null;
         if(param1 && param1.jingyings)
         {
            for each(_loc4_ in param1.jingyings)
            {
               if(_loc4_.attrType == param2)
               {
                  _loc3_ *= Math.max(1,_loc4_.value);
               }
               else if(_loc4_.attrType == 16)
               {
                  _loc3_ *= 2;
               }
            }
         }
         return _loc3_;
      }
      
      private function isFiveHitMouse(param1:int) : Boolean
      {
         return param1 >= 4100000 && param1 <= 4100019 || param1 >= 4200000 && param1 <= 4200019 || param1 == 4300000;
      }
      
      private function applyClientPveAttack(param1:AttackInfo) : void
      {
         var _loc2_:MobDamage = null;
         var _loc3_:Monster = null;
         var _loc4_:Number = 0;
         var _loc5_:Number = 0;
         var _loc6_:Number = 0;
         var _loc7_:Number = 0;
         var _loc8_:Number = 0;
         var _loc9_:Number = 0;
         var _loc10_:Number = 0;
         var _loc11_:Number = 0;
         var _loc12_:* = 0;
         var _loc13_:Boolean = false;
         var _loc14_:Boolean = false;
         var _loc15_:PetAddValue = null;
         if(!param1 || !param1.allDamage || param1.allDamage.length == 0)
         {
            return;
         }
         param1.numDamage = 1;
         param1.numAttacked = param1.allDamage.length;
         for each(_loc2_ in param1.allDamage)
         {
            _loc3_ = API.monsterHandler.getMonsterById(_loc2_.mobId);
            if(!_loc3_ || !_loc3_.mobInfo || _loc3_.isDie)
            {
               _loc2_.alive = false;
               _loc2_.damages = [new MobDamageItem(0,0)];
            }
            else
            {
               if(_loc3_.clientCombatHp < 0)
               {
                  _loc3_.clientCombatHp = Math.max(1,Math.round(_loc3_.clientCombatMaxHp * _loc3_.percentHp / 100));
               }
               _loc4_ = FightValue.atk;
               _loc5_ = FightValue.bsk;
               _loc6_ = SkillDataTool.getSkillAddedAtk(param1.skill,Math.max(1,param1.skillLevel));
               if(param1.isPlayer == 0)
               {
                  _loc15_ = FightValue.getPetValue(int(param1.petUid));
                  if(_loc15_)
                  {
                     _loc4_ = _loc15_.attack;
                     _loc5_ = _loc15_.baoJi;
                  }
                  _loc6_ = SkillDataTool.getPetSkillAddedAtk(param1.skill,Math.max(1,param1.skillLevel));
               }
               if(param1.skill == 4009)
               {
                  _loc6_ = 10 + Math.max(1,param1.skillLevel);
               }
               _loc7_ = Math.max(25,100 + _loc6_);
               _loc8_ = Math.max(0,_loc3_.mobInfo.eva * this.eliteCombatMultiplier(_loc3_,7));
               _loc8_ = Math.round(_loc8_ * Math.max(0,100 - _loc3_.buff_reduceAvd) / 100);
               _loc9_ = Math.max(100,API.dataCenter.stats.level * 100 + Math.max(0,API.dataCenter.stats.ap_DEX) * 10);
               _loc10_ = Math.max(55,Math.min(98,95 - Math.round(_loc8_ * 35 / Math.max(1,_loc8_ + _loc9_)) - Math.max(0,_loc3_.mobInfo.level - API.dataCenter.stats.level) * 2 + Math.min(10,Math.max(0,API.dataCenter.stats.ap_DEX) / Math.max(1,API.dataCenter.stats.level * 20))));
               _loc13_ = param1.skill == 4009 || Math.random() * 100 < _loc10_;
               _loc14_ = false;
               _loc12_ = 0;
               if(_loc13_ && (!_loc3_.spawnInfo || !_loc3_.spawnInfo.invincible))
               {
                  _loc11_ = Math.max(0,_loc3_.mobInfo.def * this.eliteCombatMultiplier(_loc3_,5));
                  _loc11_ = Math.round(_loc11_ * Math.max(0,100 - _loc3_.buff_reduceDef) / 100);
                  _loc12_ = Math.max(1,Math.round(Math.max(1,_loc4_ - Math.max(0,_loc11_ - API.dataCenter.stats.ap_DEX / 2)) * _loc7_ / 100));
                  _loc14_ = Math.random() * 1000 < Math.min(500,Math.max(0,_loc5_));
                  if(_loc14_)
                  {
                     _loc12_ *= 2;
                  }
                  if(this.isFiveHitMouse(_loc3_.mobId))
                  {
                     _loc12_ = int(Math.min(_loc12_,Math.max(1,_loc3_.clientCombatMaxHp / 5)));
                  }
                  if(_loc3_.mobInfo.fixDamage > 0)
                  {
                     if(_loc3_.mobInfo.fixDamage <= 10)
                     {
                        _loc12_ = _loc3_.mobInfo.fixDamage;
                        _loc14_ = false;
                     }
                  }
                  _loc12_ = int(Math.min(_loc3_.clientCombatHp,_loc12_));
               }
               _loc3_.clientCombatHp = Math.max(0,_loc3_.clientCombatHp - _loc12_);
               _loc2_.alive = _loc3_.clientCombatHp > 0;
               _loc2_.damages = [new MobDamageItem(_loc12_,_loc14_ ? 1 : 0)];
               _loc11_ = _loc3_.clientCombatHp;
               _loc3_.showHp(Math.round(_loc11_ * 100 / _loc3_.clientCombatMaxHp));
               _loc3_.clientCombatHp = _loc11_;
            }
         }
         AbstractSkillEffect.applySkillHitMob(param1);
         for each(_loc2_ in param1.allDamage)
         {
            if(!_loc2_.alive)
            {
               _loc3_ = API.monsterHandler.getMonsterById(_loc2_.mobId);
               if(!(_loc3_ && !_loc3_.isDie))
               {
                  API.world.monsterHandler.beginPendingMonsterDeath(_loc2_.mobId);
               }
            }
         }
      }
      
      public function requestWarPanel_searchChapions() : void
      {
         if(this.channelClient)
         {
            this.channelClient.warPanelProcessor.requestWarPanel_searchChapions();
         }
      }
      
      public function onPetUpdate(param1:CocoPet) : void
      {
         PetHandler.getInstance().onPetUpdate(param1);
      }
      
      public function requestUseItem(param1:int, param2:int, param3:Object = null, param4:Boolean = false) : void
      {
         if(this.channelClient)
         {
            this.channelClient.inventoryProcessor.requestUseItem(param1,param2,param3,param4);
         }
      }
      
      public function onShowCannotToMe() : void
      {
      }
      
      public function requestChangeTaleAttribute(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestChangeTaleAttribute(param1);
         }
      }
      
      public function requestWashSpecialAttr(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestWashSpecialAttr(param1);
         }
      }
      
      public function requestSelectSpecialAttr(param1:int, param2:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestSelectSpecialAttr(param1,param2);
         }
      }
      
      public function onOpenPvp_warfieldEnterCardEffect(param1:int, param2:Boolean) : void
      {
         API.characterHandler.warfieldEnterCardEffect(param1,param2);
      }
      
      public function onFriend_receiveFlower(param1:Object) : void
      {
         MarryTableManager.getInstance().receiveFlower(param1);
      }
      
      public function Tutor_requestBuyExp(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.tutorProcessor.requestBuyExp(param1);
         }
      }
      
      public function requestChangeJade(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestChangeJade(param1);
         }
      }
      
      public function onSkillBack(param1:int) : void
      {
         var _loc2_:* = SkillHandler.getInstance();
         var _loc3_:* = _loc2_.fired_not_replay_count - 1;
         _loc2_.fired_not_replay_count = _loc3_;
      }
      
      public function onPetIniList(param1:int, param2:Array) : void
      {
         PetHandler.getInstance().onPetIniList(param1,param2);
      }
      
      public function onBangHuiBoss_updateTime(param1:int, param2:int, param3:int, param4:Array) : void
      {
         FamillyManager.getInstance().onFamillyPetData(param1,param2,param3,param4);
      }
      
      public function requestKuaFuChargeRankInfo() : void
      {
         if(this.channelClient)
         {
            this.channelClient.globlePaihangProcess.requestGetPrize();
         }
      }
      
      public function requestCashShopBuyQuestItem(param1:int) : void
      {
         if(!this.channelClient)
         {
         }
      }
      
      public function requestSelectPlusValue(param1:int, param2:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestSelectPlusValue(param1,param2);
         }
      }
      
      public function requestNpcShopBuyXiaoHao(param1:Boolean) : void
      {
         if(this.channelClient)
         {
            this.channelClient.npcShopProcessor.requestNpcShopBuyXiaoHao(param1);
         }
      }
      
      public function onUpdateForeignStats(param1:int, param2:CocoStatItemList) : void
      {
         DataCenter.getInstance().updateOtherPlayerStats(param1,param2);
      }
      
      public function onTutor_charInfo(param1:CharacterFullInfo, param2:CharXieOnlineInfo) : void
      {
         if(API.ui.content.acceptPrenticeOrTeacherWindow)
         {
            API.ui.content.acceptPrenticeOrTeacherWindow.setEquipPane(param1,param2);
         }
      }
      
      public function requestFullPlusValue(param1:int, param2:int, param3:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestFullPlusValue(param1,param2,param3);
         }
      }
      
      public function requestTransformCardSwap(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestTransformCardSwap(param1,param2);
         }
      }
      
      public function requestTransformCardSpecialSwap(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestTransformCardSpecialSwap(param1,param2);
         }
      }
      
      public function requestEquipJobConvert(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.getItemChangeProcessor().requestEquipJobConvert(param1);
         }
      }
      
      public function onReturnActivityCheckInGiftUpdateStatus(param1:int, param2:int, param3:Number, param4:Array) : void
      {
         OldPlayerActivityManager.getInstance().onReturnActivityCheckInGiftUpdateStatus(param1,param2,param3,param4);
      }
      
      public function onLingEquipLingHuaResult(param1:int, param2:Array) : void
      {
         LingQiManager.getInstance().onLingEquipLingHuaResult(param1,param2);
      }
      
      public function requestLingQiFaceList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.lingEquipKaiGuang.requestLingQiFaceList();
         }
      }
      
      public function requestChangeLingQiFace(param1:int) : void
      {
         if(this.channelClient)
         {
            this._pendingLingQiFace = param1;
            this.channelClient.lingEquipKaiGuang.requestChangeLingQiFace(param1);
         }
      }
      
      public function requestChangeLingQiColor(param1:int) : void
      {
         if(this.channelClient)
         {
            this._pendingLingQiColor = param1;
            this.channelClient.lingEquipKaiGuang.requestChangeLingQiColor(param1);
         }
      }
      
      public function onLingFaceListResult(param1:Array, param2:Array) : void
      {
         UIConfig.lingQiColorData = param2;
         LingQiFaceSelectWindow.showWindow(param1,param2);
      }
      
      public function onLingChangeFaceResult(param1:int, param2:int) : void
      {
         if(param1 == 1)
         {
            DataCenter.getInstance().stats.lingFace = param2;
            if(this._pendingLingQiFace == param2)
            {
               this._pendingLingQiFace = -1;
            }
            if(this._pendingLingQiFace > 0)
            {
               this.previewLingQiFace(this._pendingLingQiFace);
            }
            else
            {
               this.applyLingQiFaceToPlayer(param2);
            }
         }
         else if(this._pendingLingQiFace == param2)
         {
            this._pendingLingQiFace = -1;
            this.restoreLingQiFacePreview();
         }
      }
      
      public function onLingChangeColorResult(param1:int, param2:int) : void
      {
         if(param1 == 1)
         {
            DataCenter.getInstance().stats.lingQiColor = param2;
            if(this._pendingLingQiColor == param2)
            {
               this._pendingLingQiColor = -1;
            }
            if(this._pendingLingQiColor >= 0)
            {
               this.previewLingQiColor(this._pendingLingQiColor);
            }
            else
            {
               this.applyLingQiColorToPlayer(param2);
            }
         }
         else if(this._pendingLingQiColor == param2)
         {
            this._pendingLingQiColor = -1;
            this.restoreLingQiColorPreview();
         }
      }
      
      public function previewLingQiFace(param1:int) : void
      {
         this.applyLingQiFaceToPlayer(param1);
      }
      
      public function restoreLingQiFacePreview() : void
      {
         this.applyLingQiFaceToPlayer(DataCenter.getInstance().stats.lingFace);
      }
      
      public function previewLingQiColor(param1:int) : void
      {
         this.applyLingQiColorToPlayer(param1);
      }
      
      private function mergeLingQiColorList(param1:Array) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Array = UIConfig.lingQiColorData;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         if(!_loc3_ || _loc3_.length == 0)
         {
            return param1;
         }
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = {};
            for(var _loc8_ in _loc4_)
            {
               _loc5_[_loc8_] = _loc4_[_loc8_];
            }
            _loc5_.name = "颜色" + _loc5_.id;
            if(param1)
            {
               _loc7_ = 0;
               while(_loc7_ < param1.length)
               {
                  _loc6_ = param1[_loc7_];
                  if(_loc6_ && int(_loc6_.id) == int(_loc5_.id))
                  {
                     if(_loc6_.name != null)
                     {
                        _loc5_.name = _loc6_.name;
                     }
                     break;
                  }
                  _loc7_++;
               }
            }
            _loc2_.push(_loc5_);
         }
         return _loc2_;
      }
      
      public function restoreLingQiColorPreview() : void
      {
         this.applyLingQiColorToPlayer(DataCenter.getInstance().stats.lingQiColor);
      }
      
      private function applyLingQiFaceToPlayer(param1:int) : void
      {
         var _loc2_:CharacterSprite = null;
         if(World.getInstance() && World.getInstance().player)
         {
            _loc2_ = World.getInstance().player.animation as CharacterSprite;
            if(_loc2_)
            {
               _loc2_.lingQiFace = param1;
               _loc2_.refreshLingQiAppearance();
            }
         }
      }
      
      private function applyLingQiColorToPlayer(param1:int) : void
      {
         var _loc2_:CharacterSprite = null;
         if(World.getInstance() && World.getInstance().player)
         {
            _loc2_ = World.getInstance().player.animation as CharacterSprite;
            if(_loc2_)
            {
               _loc2_.lingQiColor = param1;
               _loc2_.refreshLingQiAppearance();
            }
         }
      }
      
      public function onUpdatePartyName(param1:int, param2:String) : void
      {
         if(DataCenter.getInstance().partyStatus)
         {
            DataCenter.getInstance().partyStatus.partyName = param2;
         }
         var _loc3_:* = API.ui.content.troopWindow;
         if(_loc3_)
         {
            _loc3_.updateManifesto(param2);
         }
      }
      
      public function requestHuoDong_activeList() : void
      {
         if(this.channelClient)
         {
            this.channelClient.huodongProcessor.requestHuodong_activeHuodong();
         }
      }
      
      public function onShowZqGain(param1:GainInfo) : void
      {
      }
      
      public function requestHistoryNames() : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestHistoryNames();
         }
      }
      
      public function requestOtherHistoryNamesByName(charName:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.allInOneProcessor.requestOtherHistoryNamesByName(charName);
         }
      }
      
      public function onMaiDelayExplode(param1:int, param2:int, param3:Boolean) : void
      {
         var uiMain:* = undefined;
         var playerId:int = param1;
         var delaySeconds:int = param2;
         var lastPt:Boolean = param3;
         _logger.debug("onMaiDelayExplode lastPt = {0}",lastPt);
         CharacterHandler.getInstance().maiDelayExplode(playerId,delaySeconds,lastPt);
         uiMain = API.ui.content;
         if(playerId == API.dataCenter.stats.id)
         {
            if(uiMain.charWindow)
            {
               uiMain.charWindow.visible = false;
            }
            setTimeout(function():void
            {
               if(uiMain.charWindow)
               {
                  uiMain.charWindow.visible = true;
               }
            },delaySeconds * 1000 + 1000);
         }
      }
      
      public function onItemCooldownCancel(param1:int, param2:int) : void
      {
         SkillHandler.getInstance().cancelItemCooltime(param1,param2);
      }
      
      public function requestNinja3v3Snapshot() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestSnapshot();
         }
      }
      
      public function requestNinja3v3StartMatching() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestStartMatching();
         }
      }
      
      public function requestNinja3v3CancelMatching() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestCancelMatching();
         }
      }
      
      public function requestNinja3v3RefreshTeams() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestRefreshTeams();
         }
      }
      
      public function requestNinja3v3ClaimReward(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestClaimReward(param1);
         }
      }
      
      public function requestNinja3v3FlagOccupation(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestFlagOccupation(param1);
         }
      }
      
      public function requestNinja3v3Challenge(param1:int, param2:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestChallenge(param1,param2);
         }
      }
      
      public function requestNinja3v3AcceptChallenge(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestAcceptChallenge(param1);
         }
      }
      
      public function requestNinja3v3RefuseChallenge(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestRefuseChallenge(param1);
         }
      }
      
      public function onNinja3v3_snapshot(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onSnapshot(param1);
         }
         else
         {
            var view:* = API.ui.content.windowMap[UIConfig.NINJA_3V3_WINDOW];
            if(view)
            {
               view.setData(param1);
            }
         }
      }
      
      public function requestNinja3v3CreateTeam(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestCreateTeam(param1);
         }
      }
      
      public function requestNinja3v3SearchPlayers(param1:String) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestSearchPlayers(param1);
         }
      }
      
      public function requestNinja3v3InvitePlayer(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestInvitePlayer(param1);
         }
      }
      
      public function requestNinja3v3AcceptTeamInvite(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestAcceptTeamInvite(param1);
         }
      }
      
      public function requestNinja3v3RefuseTeamInvite(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestRefuseTeamInvite(param1);
         }
      }
      
      public function requestNinja3v3LeaveTeam() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestLeaveTeam();
         }
      }
      
      public function requestNinja3v3KickMember(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestKickMember(param1);
         }
      }
      
      public function requestNinja3v3DisbandTeam() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestDisbandTeam();
         }
      }
      
      public function requestNinja3v3TeamDetail(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestTeamDetail(param1);
         }
      }
      
      public function requestNinja3v3ApplyTeam(param1:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestApplyTeam(param1);
         }
      }
      
      public function requestNinja3v3AcceptApplication(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestAcceptApplication(param1,param2);
         }
      }
      
      public function requestNinja3v3RefuseApplication(param1:int, param2:int) : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestRefuseApplication(param1,param2);
         }
      }
      
      public function requestNinja3v3Rankings() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestRankings();
         }
      }
      
      public function requestNinja3v3Bracket() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestBracket();
         }
      }
      
      public function requestNinja3v3TournamentReady() : void
      {
         if(this.channelClient)
         {
            this.channelClient.ninja3v3Processor.requestTournamentReady();
         }
      }
      
      public function onNinja3v3_queueState(param1:int, param2:int, param3:String) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onQueueState(param1,param2,param3);
         }
      }
      
      public function onNinja3v3_rewardResult(param1:int, param2:int) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onRewardResult(param1,param2);
         }
      }
      
      public function onNinja3v3_matchCountdown(param1:int) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onMatchCountdown(param1);
         }
      }
      
      public function onNinja3v3_battleStart(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onBattleStart(param1);
         }
      }
      
      public function onNinja3v3_battleUpdate(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onBattleUpdate(param1);
         }
      }
      
      public function onNinja3v3_battleResult(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onBattleResult(param1);
         }
      }
      
      public function onNinja3v3_flags(param1:Array) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onFlags(param1);
         }
      }
      
      public function onNinja3v3_flagUpdate(param1:int, param2:int) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onFlagUpdate(param1,param2);
         }
      }
      
      public function onNinja3v3_challenge(param1:int, param2:String, param3:String, param4:String, param5:int) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onChallenge(param1,param2,param3,param4,param5);
         }
      }
      
      public function onNinja3v3_searchResults(param1:Array) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onSearchResults(param1);
         }
      }
      
      public function onNinja3v3_teamInvite(param1:int, param2:String, param3:int, param4:String, param5:int) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onTeamInvite(param1,param2,param3,param4,param5);
         }
      }
      
      public function onNinja3v3_teamDetail(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onTeamDetail(param1);
         }
      }
      
      public function onNinja3v3_teamApplication(param1:int, param2:int, param3:String, param4:int) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onTeamApplication(param1,param2,param3,param4);
         }
      }
      
      public function onNinja3v3_rankings(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onRankings(param1);
         }
      }
      
      public function onNinja3v3_bracket(param1:Object) : void
      {
         var manager:* = this.getNinja3v3ClientManager();
         if(manager)
         {
            manager.onBracket(param1);
         }
      }
      
      private function getNinja3v3ClientManager() : *
      {
         var managerClass:Class;
         try
         {
            managerClass = getDefinitionByName("com.mxw.uifl.controls.ninja3v3.Ninja3v3ClientManager") as Class;
            return managerClass ? managerClass["getInstance"]() : null;
         }
         catch(error:Error)
         {
            return null;
         }
      }
   }
}

