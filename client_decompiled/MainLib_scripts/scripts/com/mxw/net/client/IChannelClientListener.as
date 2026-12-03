package com.mxw.net.client
{
   import com.mxw.data.AnQiDamageInfo;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.CharApInfo;
   import com.mxw.data.CharLookUpdateInfo;
   import com.mxw.data.CharXieOnlineInfo;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.CharacterLook;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.CharacterWarpInfo;
   import com.mxw.data.CocoStatItemList;
   import com.mxw.data.CoupleAttackInfo;
   import com.mxw.data.DamagePlayerInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.GainInfo;
   import com.mxw.data.Int32List;
   import com.mxw.data.ItemGainInfo;
   import com.mxw.data.ItemNode;
   import com.mxw.data.MobDamageMobInfo;
   import com.mxw.data.MobSkillInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.MonsterSpawnInfo;
   import com.mxw.data.MoveMonsterInfo;
   import com.mxw.data.MoveMonsterResponse;
   import com.mxw.data.MovePlayerInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.PlayerMonsterSpawnInfo;
   import com.mxw.data.SpawnPlayerInfo;
   import com.mxw.data.TakePetDamageInfo;
   import com.mxw.data.TakePlayerDamageInfo;
   import com.mxw.data.TargetInfo;
   import com.mxw.data.WarpToMapInfo;
   import com.mxw.data.baoxiang.BaoXiang;
   import com.mxw.data.boss.BossEnvInfo;
   import com.mxw.data.buddy.BuddyEntry;
   import com.mxw.data.buddy.BuddyEntryList;
   import com.mxw.data.buff.CocoBuffStatList;
   import com.mxw.data.buff.SystemBuffStat;
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.cashshop.MoneyInfo;
   import com.mxw.data.chat.ChannelChatInfo;
   import com.mxw.data.chat.ChatMessage;
   import com.mxw.data.chat.ChatTextInfo;
   import com.mxw.data.chat.WhisperFindData;
   import com.mxw.data.chat.WhisperReply;
   import com.mxw.data.chat.WhisperText;
   import com.mxw.data.clock.ClockInfo;
   import com.mxw.data.copy.CopyPlayerInfo;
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
   import com.mxw.data.mai.MaiLevelupInfo;
   import com.mxw.data.mai.MaiStatistic;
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
   import com.mxw.data.war.War3V3EndStatics;
   import com.mxw.data.war.War3V3Statics;
   import com.mxw.data.war.WarFlag;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public interface IChannelClientListener extends IBaseClientListener
   {
      
      function onXianFa_updateStatus(param1:Object) : void;
      
      function onWarBag_moveItem(param1:int, param2:int) : void;
      
      function onShowMagnet(param1:int, param2:int) : void;
      
      function onWhisperReply(param1:WhisperReply) : void;
      
      function onCooperatorItem(param1:int) : void;
      
      function onFriend_sendDongFail(param1:Object) : void;
      
      function onBanghuiCharOnline(param1:Object) : void;
      
      function onPvePlayerInfo(param1:PvePlayerInfo) : void;
      
      function onBuffHeCheng_updateStatus(param1:Object) : void;
      
      function onSpirit_updateSpiritInventory(param1:Boolean, param2:Array) : void;
      
      function onShowReturnActivityIcon(param1:int) : void;
      
      function onSysBuff_removeBuff(param1:int) : void;
      
      function onEquipedKunChong(param1:ItemList) : void;
      
      function onPvePaiHangInfo(param1:Array) : void;
      
      function onPk_updateBattleReports(param1:Array) : void;
      
      function onWarpToMap(param1:WarpToMapInfo) : void;
      
      function onMuyeBattle_popEnterIcon(param1:int, param2:int) : void;
      
      function onUpdateCharAttackColor(param1:int, param2:int) : void;
      
      function onSpawnMonsterControl(param1:Boolean, param2:MonsterSpawnInfo) : void;
      
      function onReturnActivityCheckInGiftUpdateStatus(param1:int, param2:int, param3:Number, param4:Array) : void;
      
      function onWarPanel_updateExpRateInWar(param1:int) : void;
      
      function onCharInfo(param1:CharacterFullInfo) : void;
      
      function onBangHuiBoss_showRoundPrize(param1:int) : void;
      
      function onPetUpdateSkill(param1:int, param2:Number, param3:int, param4:int, param5:int) : void;
      
      function onBanghuiMemberData(param1:Object) : void;
      
      function onWarPanel_championFullInfo(param1:CharacterFullInfo) : void;
      
      function onBuddyCapacityFull() : void;
      
      function onBuddyOtherCapacityFull() : void;
      
      function onFlag_spawnFlag(param1:int, param2:MapFlagInfo) : void;
      
      function onGiveFameErrorResponseNotToday() : void;
      
      function onHuodong_todayBossTimes(param1:Array) : void;
      
      function onStorageUpdateItem(param1:IItem) : void;
      
      function onUpdateServerInfo(param1:Boolean, param2:int, param3:int) : void;
      
      function onMinxinUpdate(param1:Object) : void;
      
      function onAnQi_stageupResult(param1:int, param2:Boolean) : void;
      
      function onTradeInvitation(param1:int, param2:String) : void;
      
      function onWangList(param1:Array) : void;
      
      function onWorldBossPanel(param1:Object) : void;
      
      function onTowerPanel(param1:Object) : void;
      
      function onTowerChallengeStart(param1:int, param2:int, param3:int) : void;
      
      function onTowerClearResult(param1:int, param2:int, param3:int, param4:Boolean, param5:int) : void;
      
      function onTowerHideHud() : void;
      
      function onTowerRecords(param1:Object) : void;
      
      function onBountyList(param1:Object) : void;
      
      function onBountySearch(param1:Array) : void;
      
      function onBountyOpResult(param1:int, param2:Number, param3:String) : void;
      
      function onBountyMine(param1:Object) : void;
      
      function onBountyProgress(param1:Number, param2:int, param3:int, param4:Boolean) : void;
      
      function onBountyComplete(param1:Object) : void;
      
      function onBountyPublisherNotify(param1:int, param2:Number, param3:String, param4:String) : void;
      
      function onBountyTracking(param1:Array) : void;
      
      function onRemoveSpecialMapobject(param1:RemoveSpecialMapobjectInfo) : void;
      
      function onPk_showBattleCountDown(param1:int) : void;
      
      function onPlayerHint(param1:String, param2:int, param3:int) : void;
      
      function onMoneySell_list(param1:int, param2:Boolean, param3:int, param4:int, param5:int, param6:Array) : void;
      
      function onStorageFull() : void;
      
      function onUpateMonthlyGift(param1:int, param2:int, param3:int, param4:Boolean) : void;
      
      function onCreatePortal(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Point) : void;
      
      function onCancelForeignBuff(param1:int, param2:Array) : void;
      
      function onJieYin_updateStatus(param1:int, param2:int) : void;
      
      function onMuyeBattle_updateTopRanker(param1:int) : void;
      
      function onFriend_upgradeJade(param1:Object) : void;
      
      function onChengJiu_updateTitle(param1:int, param2:String) : void;
      
      function onFriend_sendDongSuccess(param1:Object) : void;
      
      function onAddFameResponse(param1:String, param2:int) : void;
      
      function onNPCTalkNum(param1:NPCTalkNumber) : void;
      
      function onFriend_receiveTaMsg(param1:Object) : void;
      
      function onFriend_receiveLingQuHongBao(param1:int, param2:int, param3:int, param4:Array) : void;
      
      function onUpateShuangbeiState(param1:int, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onMonsterTalk(param1:int, param2:String, param3:int) : void;
      
      function onSpawnPlayerMonsterControl(param1:Boolean, param2:PlayerMonsterSpawnInfo) : void;
      
      function onMoveAndMergeWithRestInventoryItem(param1:MoveAndMergeWithRestInventoryItemInfo) : void;
      
      function onSpawnNPC(param1:NPCSpawnInfo) : void;
      
      function onShowMonsterHp(param1:int, param2:int) : void;
      
      function onPlayerDamageByPlayer(param1:int, param2:TakePlayerDamageInfo) : void;
      
      function onPlayerShopSaleInfo(param1:SaleInfo, param2:Array) : void;
      
      function onBuddyNonVisible() : void;
      
      function onGainMay7thGiftpData(param1:Object) : void;
      
      function onOpenNPCShop(param1:NPCShopInfo) : void;
      
      function onSecondLevelPassword_QAConformResult(param1:int) : void;
      
      function onWhisperText(param1:WhisperText) : void;
      
      function onDropItemFromMap(param1:ItemDropInfo) : void;
      
      function onUpateStoneMerge(param1:int, param2:int, param3:int) : void;
      
      function onStoneMergeResponse(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int) : void;
      
      function onPlayerShopFull() : void;
      
      function onSword_stageupResult(param1:int) : void;
      
      function onReactorSpawn(param1:ReactorInfo) : void;
      
      function onFriend_receiveDivorceRequest(param1:Object) : void;
      
      function onShowMergeStrength() : void;
      
      function onHuoyueduUpdateGotLevel(param1:int) : void;
      
      function onPetEffect(param1:Number, param2:int) : void;
      
      function onTradeCompletion(param1:int) : void;
      
      function onCzHuodong_updateWildcardStatus(param1:Object) : void;
      
      function onMuyeBattle_showBattleResult(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int) : void;
      
      function onUpdateActivityGift(param1:Object) : void;
      
      function onRouQuan_stageupResult(param1:int, param2:Boolean) : void;
      
      function onOpenPvp_updateShenQiStat(param1:int, param2:Array) : void;
      
      function onPetDelete(param1:Number) : void;
      
      function onShowFudaiInfo(param1:int, param2:ItemNode, param3:Array, param4:int) : void;
      
      function onCharCocoPoints(param1:int, param2:int) : void;
      
      function onWar3V3_SomeoneLeaveMatching(param1:int) : void;
      
      function onOpenPvp_flagwarStopUnprotected(param1:int) : void;
      
      function onTutor_requestTutor(param1:Object) : void;
      
      function onCancelSkillEffectInfo(param1:int, param2:int) : void;
      
      function onPetEvolutionResult(param1:int, param2:Number, param3:int) : void;
      
      function onTradeStart(param1:VisitorInfo, param2:VisitorInfo) : void;
      
      function onRemoveNpc(param1:int) : void;
      
      function onCzHuodong_updateXfStatus(param1:Object) : void;
      
      function onFriend_receiveHongBaoCount(param1:int, param2:int) : void;
      
      function onPartyCreated() : void;
      
      function onPetUpdateZhufuState(param1:int, param2:int, param3:int) : void;
      
      function onCopy_showEnterClock(param1:int, param2:int) : void;
      
      function onUpdateMobInvincible(param1:int, param2:Boolean) : void;
      
      function onFriend_updateFriendList(param1:Object) : void;
      
      function onTutor_recommendedTutors(param1:Object) : void;
      
      function onRouQuan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void;
      
      function onFangChenmiTimeout() : void;
      
      function onRemovePlayerFromMap(param1:int) : void;
      
      function onMovePet(param1:MovePetInfo) : void;
      
      function onFlag_addFlagToPanel(param1:MapFlagInfo) : void;
      
      function onPartySilentUpdateLogOnOff(param1:PartyStatus) : void;
      
      function onLingEquipWashUpResult(param1:int, param2:int, param3:Array) : void;
      
      function onCopy_stopCopyEffect(param1:int) : void;
      
      function onForgeAdditive(param1:int, param2:int) : void;
      
      function onFriend_divorceSuccess(param1:Object) : void;
      
      function onFriend_updateFriendInfo(param1:Object) : void;
      
      function onPaiHang_updateTitles(param1:int, param2:Array) : void;
      
      function onShowCocoNutsGain(param1:GainInfo) : void;
      
      function onNPCTalkGeneral(param1:int, param2:String, param3:Object) : void;
      
      function onMoneySell_sellResult(param1:Boolean, param2:int, param3:int, param4:Boolean) : void;
      
      function onHealStateChange(param1:int, param2:int, param3:int) : void;
      
      function onShowBaoxiangGainInfo(param1:int, param2:int) : void;
      
      function onChujieHuodong_multigainCardInfoResult(param1:int, param2:int) : void;
      
      function onWarFlag_update(param1:int, param2:int) : void;
      
      function onCloseRangeAttack(param1:AttackInfo) : void;
      
      function onXieLunYan_stageupResult(param1:int, param2:Boolean) : void;
      
      function onQuestProgessUpdateAll(param1:QuestStatusInfo) : void;
      
      function onAnQi_updateZhuFu(param1:int) : void;
      
      function onPlayerAttackInfo(param1:PlayerAttackInfo) : void;
      
      function onFriend_addTaSuccess(param1:Object) : void;
      
      function onTutor_queryStudents(param1:Object) : void;
      
      function onWar3V3_CountDown(param1:int, param2:int) : void;
      
      function onSecondLevelPassword_releaseLockResult(param1:int) : void;
      
      function onAnQi_updateStatus(param1:int, param2:int, param3:int, param4:Boolean) : void;
      
      function onNPCTalkSelection(param1:NPCTalkSelection) : void;
      
      function onStartQuest(param1:int) : void;
      
      function onWrongCouponCode() : void;
      
      function onBaoXiang_updateStatus(param1:int, param2:Boolean) : void;
      
      function onWarWorldCup_popFlyNotice(param1:int) : void;
      
      function onScrolledItem(param1:ScrolledItemInfo) : void;
      
      function onBaoXiang_updateItems(param1:int, param2:ItemList) : void;
      
      function onLunHuiYan_updateStatus(param1:int, param2:int) : void;
      
      function onBangHuiBoss_showPrize(param1:int, param2:int, param3:int) : void;
      
      function onChangeChannelToPlayer(param1:String, param2:int, param3:int, param4:int, param5:int, param6:int) : void;
      
      function onCopy_inviteFail(param1:int, param2:int) : void;
      
      function onMinxinShowFlag(param1:int, param2:int) : void;
      
      function onBanghuiNewMember(param1:Object) : void;
      
      function on_updateJinShuState(param1:int, param2:int) : void;
      
      function onPk_showBattlePrize(param1:Boolean, param2:int) : void;
      
      function onWarBag_updateItem(param1:int, param2:IItem) : void;
      
      function onChujieHuodong_chunJieQianDaoResult(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean) : void;
      
      function onLunHuiYan_foreignStatus(param1:int, param2:int) : void;
      
      function onAllQuestsInfo(param1:Int32List) : void;
      
      function onZidongXiaohao(param1:int, param2:int, param3:int) : void;
      
      function onMobRealAttack(param1:AttackInfo) : void;
      
      function onXiuXing_updateStatus(param1:Object) : void;
      
      function onSendWishList(param1:Int32List) : void;
      
      function onFlag_startFlagBuff(param1:int, param2:int, param3:int) : void;
      
      function onPlayerDeadBox(param1:int, param2:int) : void;
      
      function onUpdateFirstLoginGift(param1:int, param2:int, param3:int) : void;
      
      function onSpirit_panelItems(param1:Array) : void;
      
      function onFriend_taStart(param1:Object) : void;
      
      function onStallTeadeLog(param1:String, param2:String, param3:int, param4:int) : void;
      
      function onLocalPk_endCountDown(param1:int) : void;
      
      function onBanghuiExpelMember(param1:Object) : void;
      
      function onRemovePlayerShop(param1:int, param2:int) : void;
      
      function onEquipInlayInfo(param1:int, param2:Array) : void;
      
      function onBanghuiMemberList(param1:Array) : void;
      
      function onStartedQuestList(param1:Array) : void;
      
      function onUpateShuxingState(param1:int, param2:int, param3:int) : void;
      
      function onBuddyAdded(param1:BuddyEntry) : void;
      
      function onLianzhanStage(param1:int, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onGiftFinish(param1:String, param2:int, param3:int) : void;
      
      function onAlreadyInAParty() : void;
      
      function onTargetInfo(param1:TargetInfo) : void;
      
      function onMinxinPlayerKilledFailed(param1:int, param2:int, param3:String, param4:String) : void;
      
      function onPetAttack(param1:PetAttackInfo) : void;
      
      function onForgeStrength(param1:int, param2:int) : void;
      
      function onEquipWashMythAttrResponse(param1:int, param2:int, param3:Array, param4:int = 0, param5:int = 0, param6:int = 0, param7:int = 0, param8:int = 0) : void;
      
      function onWarBag_updateInventory(param1:ItemList) : void;
      
      function onCancelBuff(param1:Array) : void;
      
      function onHeroEnterInfo(param1:int, param2:Array) : void;
      
      function onHokageCollectionInfo(param1:Object) : void;
      
      function onPlayerShopChat(param1:int, param2:String, param3:*) : void;
      
      function onLingEquipKaiGuangResult(param1:int) : void;
      
      function onUserBalance(param1:int, param2:int) : void;
      
      function onBuddyEntryUpdate(param1:BuddyEntry) : void;
      
      function onDenyPartyApplication(param1:PartyCharacter) : void;
      
      function onFriend_receiveChatList(param1:Object) : void;
      
      function onAddMessengerPlayer(param1:int, param2:CharacterLook, param3:int, param4:String, param5:int) : void;
      
      function onOpenPvp_warfieldEnterBuff(param1:int) : void;
      
      function onKeyMap(param1:Dictionary) : void;
      
      function onSkillCooldown(param1:int, param2:int) : void;
      
      function onTradePetRemove(param1:int, param2:CocoPet) : void;
      
      function onStallList(param1:int, param2:Array) : void;
      
      function onShowQuestCompletion(param1:int) : void;
      
      function onNotFindChar() : void;
      
      function onReceiveReduceFame(param1:String) : void;
      
      function onCopy_finish(param1:int, param2:Array) : void;
      
      function onChengJiu_gainedList(param1:Array) : void;
      
      function onShowBaoxiangWindow() : void;
      
      function onPartyNotExist(param1:int) : void;
      
      function onCopy_visitHistory(param1:Array, param2:int) : void;
      
      function onCharSimpleInfo(param1:CharacterSimpleInfo) : void;
      
      function onTutor_updateGainList(param1:Object) : void;
      
      function onMinxinLuckyFactor(param1:int) : void;
      
      function onCanJuanHeChengResult(param1:Boolean) : void;
      
      function onMovePlayer(param1:MovePlayerInfo) : void;
      
      function onWeatherChange(param1:int) : void;
      
      function onTutor_requestStudent(param1:Object) : void;
      
      function onWarPanel_warServerInfo(param1:Array, param2:int) : void;
      
      function onCashHotGoodList(param1:int, param2:Array) : void;
      
      function onBanghuiShowInfo(param1:Object) : void;
      
      function onCashUpdtStorageCapacity(param1:int) : void;
      
      function onPlayerDamageByPet(param1:int, param2:TakePetDamageInfo) : void;
      
      function onFriend_taErrMsg(param1:Object) : void;
      
      function onSword_updateStatus(param1:int, param2:int) : void;
      
      function onFriend_receiveDong(param1:Object) : void;
      
      function onPaiHang_searchResult(param1:int, param2:Boolean, param3:int, param4:Array) : void;
      
      function onWar3V3_updateEnteringStat(param1:int, param2:int) : void;
      
      function onWarPanel_updateWarChampionList(param1:Array) : void;
      
      function onTutor_gainFameExp(param1:Object) : void;
      
      function onMuyeBattle_enterPlayer(param1:MuYeBattlePlayerInfo) : void;
      
      function onFriend_receiveMarryList(param1:Array) : void;
      
      function onJoinMessenger(param1:int) : void;
      
      function onTutor_recommendedStudents(param1:Object) : void;
      
      function onMessengerChat(param1:String) : void;
      
      function onCharFlowerInfo(param1:FlowerCharInfo) : void;
      
      function onEnlargeSlotResult(param1:int, param2:int, param3:int) : void;
      
      function onMobDamageMob(param1:MobDamageMobInfo) : void;
      
      function onTutor_removeTutor(param1:Object) : void;
      
      function onShowCombo(param1:int) : void;
      
      function onCharConfig(param1:Object) : void;
      
      function onOpenPvp_startHangProtected(param1:int, param2:int) : void;
      
      function onOpenStorage(param1:OpenStorageInfo) : void;
      
      function onAttachPet(param1:PetSpawnInfo) : void;
      
      function onPartyDisband(param1:int, param2:int) : void;
      
      function onClearInventoryItem(param1:ClearInventoryItemInfo) : void;
      
      function onVisitedMaps(param1:Int32List) : void;
      
      function onPk_updateAwardStat(param1:int, param2:int) : void;
      
      function onShowBoughtCashShopQuestItem(param1:int, param2:int) : void;
      
      function onMinxinFlyNotice(param1:int) : void;
      
      function onChengJiu_searchList(param1:int, param2:int, param3:int, param4:Array) : void;
      
      function onTutor_updateTutorDataSelf(param1:Object) : void;
      
      function onFriend_receiveCanJiaMarryTable(param1:int, param2:int, param3:int) : void;
      
      function onGainEverydayGiftResult() : void;
      
      function onUpdateWishList(param1:Int32List) : void;
      
      function onMonsterCarnivalSummon(param1:int, param2:int, param3:String) : void;
      
      function onOpenPvp_removeDefencePlayer(param1:int) : void;
      
      function onFriend_updateFriendEntry(param1:Object) : void;
      
      function onMuyeBattle_showPanel(param1:int, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onSysBuff_showBuff(param1:SystemBuffStat) : void;
      
      function onShowCocoNutsBindGain(param1:GainInfo) : void;
      
      function onShowCheckName() : void;
      
      function onStallRemoveItem(param1:int, param2:int) : void;
      
      function onNPCTalkJobTransfer(param1:NPCTalkJobTransfer) : void;
      
      function onChujieHuodong_killDaSheWanList(param1:Array, param2:int) : void;
      
      function onMaiLevelupInfo(param1:MaiLevelupInfo) : void;
      
      function onTradeCancel(param1:int) : void;
      
      function onExchange_searchList(param1:Array) : void;
      
      function onPlayerAliveCountdown(param1:int) : void;
      
      function onLocalPk_startPk(param1:int, param2:int, param3:int) : void;
      
      function onSpawnNPCRequestController(param1:NPCSpawnInfo, param2:Boolean) : void;
      
      function onCoupleAttack(param1:CoupleAttackInfo) : void;
      
      function onFriend_receiveAddMarryTable(param1:Array) : void;
      
      function onTradeCashSet(param1:int, param2:int) : void;
      
      function onChangeChannelToMap(param1:String, param2:int, param3:int, param4:int, param5:int, param6:int) : void;
      
      function onForfeitQuest(param1:int) : void;
      
      function onMessengerInviteNote(param1:String) : void;
      
      function onFriend_receiveMarryOver() : void;
      
      function onTutor_updateTutorData(param1:Object) : void;
      
      function onBangHuiBoss_udpateStat(param1:int) : void;
      
      function onFriend_sendMsgFail(param1:Object) : void;
      
      function onTutor_updateList(param1:Object) : void;
      
      function onReactorDestroy(param1:ReactorInfo) : void;
      
      function onReduceFameResponse(param1:String, param2:int) : void;
      
      function onPk_showHeroList(param1:Array) : void;
      
      function onRemovePortal(param1:int) : void;
      
      function onTutor_addTutor(param1:Object) : void;
      
      function onMonsterCarnivalObtainedCp(param1:int, param2:int) : void;
      
      function onTutor_updateInfo(param1:Object) : void;
      
      function onDoubleHealInvite(param1:int) : void;
      
      function onMuyeBattle_stopBattleRemainSec(param1:int) : void;
      
      function onBanghuiCreateResult(param1:Object) : void;
      
      function onChujieHuodong_chunJieQianDaoSuccess(param1:Boolean) : void;
      
      function onMoveMonsterResponse(param1:MoveMonsterResponse) : void;
      
      function onDamageMonster(param1:int, param2:int) : void;
      
      function onMuyeBattle_selfStatic(param1:int, param2:int, param3:int) : void;
      
      function onChujieHuodong_multigainCardSubmitResult(param1:int) : void;
      
      function onYueLi_updateStatus(param1:Object) : void;
      
      function onPetUpdateName(param1:int, param2:Number, param3:String) : void;
      
      function onFlag_stopFlagBuff(param1:int, param2:int) : void;
      
      function onPlayFilm(param1:int) : void;
      
      function onUpdateQuestItemUses(param1:int, param2:Array) : void;
      
      function onTutor_gainItem(param1:Object) : void;
      
      function onWarBag_addItem(param1:int, param2:IItem) : void;
      
      function onShowPortalPanel(param1:int, param2:String) : void;
      
      function onShowStrength() : void;
      
      function onSecondLevelPassword_requestPassword() : void;
      
      function onTutor_refuseStudent(param1:Object) : void;
      
      function onShowFudaiGainItemInfo(param1:int, param2:int) : void;
      
      function on_muyevsxiao_countdown(param1:int) : void;
      
      function onHuiZhangStoneMergeResponse(param1:int, param2:int, param3:int, param4:int) : void;
      
      function onXieLunYan_updateZhuFu(param1:int) : void;
      
      function onHueyueduShowPanel(param1:Array, param2:int, param3:int) : void;
      
      function onStopControllingMonster(param1:int) : void;
      
      function onUpdateSkills(param1:SkillInfo) : void;
      
      function onSecondLevelPassword_isFirstTimeResult(param1:int) : void;
      
      function onBaoXiang_destory(param1:int) : void;
      
      function onQueryBiguanResult(param1:int, param2:int, param3:int, param4:int) : void;
      
      function onBanghuiFlag(param1:Object) : void;
      
      function onFriend_divorceFail(param1:Object) : void;
      
      function onGiveFameErrorResponseNotThisMonth() : void;
      
      function onUpdateStats(param1:CocoStatItemList) : void;
      
      function onPk_updatePkLevel(param1:int) : void;
      
      function onSpirit_updateSpiritItem(param1:CocoSpirit) : void;
      
      function onOpenPvp_warfieldClock(param1:int) : void;
      
      function onBanghuiUpdatePlugFlagCnt(param1:Object) : void;
      
      function onFacialExpression(param1:int, param2:int) : void;
      
      function onXieLunYan_updateStatus(param1:int, param2:int) : void;
      
      function onFlag_flagList(param1:Array) : void;
      
      function onBagInfo(param1:ItemList) : void;
      
      function onPetUpdateEquip(param1:int, param2:Number, param3:CocoEquip) : void;
      
      function onSummonAttack(param1:SummonAttackInfo) : void;
      
      function onBuddyRecentListUpdate(param1:BuddyEntryList) : void;
      
      function onGiveBuff(param1:CocoBuffStatList) : void;
      
      function onEventStatusList(param1:Array) : void;
      
      function onBanghuiLeaveMember(param1:Object) : void;
      
      function onUpdateQuestMobKills(param1:int, param2:MobKillInfoList) : void;
      
      function onTradeItemAdd(param1:int, param2:IItem) : void;
      
      function onPartyJoin(param1:String, param2:PartyStatus) : void;
      
      function onNPCTalkStyle(param1:NPCTalkStyle) : void;
      
      function onFriend_sendMsgSuccess(param1:Object) : void;
      
      function onMonsterCarnivalStart(param1:int) : void;
      
      function onSkillCooldownCancel(param1:int) : void;
      
      function onRemoveMessengerPlayer(param1:int) : void;
      
      function onCzHuodong_updateStatus(param1:Object) : void;
      
      function onBanghuiCheckNameResult(param1:Object) : void;
      
      function onFlyNotice(param1:int, param2:int) : void;
      
      function onTradeItemRemove(param1:int, param2:IItem) : void;
      
      function onCopy_stopTiming(param1:int) : void;
      
      function onMoveInventoryItem(param1:MoveInventoryItemInfo) : void;
      
      function onShowExpGain(param1:GainInfo) : void;
      
      function onWar3V3_statics_end(param1:War3V3EndStatics) : void;
      
      function onPk_showPaiHangPrize(param1:int, param2:int) : void;
      
      function onFriend_receiveTaInfo(param1:CharacterFullInfo, param2:CharApInfo) : void;
      
      function onReturnActivityManyFriendGiftUpdateStatus(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Array) : void;
      
      function onTradePetAdd(param1:int, param2:CocoPet) : void;
      
      function on_muyevsxiao_prizePopup(param1:int, param2:int) : void;
      
      function onBuddyCapacityUpdate(param1:int) : void;
      
      function onChujieHuodong_JiQingManManInfo(param1:int) : void;
      
      function onSpirit_pickedList(param1:Array) : void;
      
      function onFriend_receiveTaMai(param1:MaiStatistic) : void;
      
      function onCanStartQuestList(param1:Int32List) : void;
      
      function onPartyInvite(param1:int, param2:String) : void;
      
      function onMuyeBattle_leavePlayer(param1:int) : void;
      
      function onCashShopOpen() : void;
      
      function onCashItemInfo(param1:CashItemInfo) : void;
      
      function onChatMessage(param1:ChatMessage) : void;
      
      function onPetChat(param1:PetChatInfo) : void;
      
      function onFlag_destroyFlag(param1:int, param2:Boolean) : void;
      
      function onPk_showBattleRemainTime(param1:int) : void;
      
      function onSpawnPlayerMonster(param1:PlayerMonsterSpawnInfo) : void;
      
      function onFriend_acceptTa(param1:Object) : void;
      
      function onAnQi_damageInfo(param1:AnQiDamageInfo) : void;
      
      function onItemMisc_ZhenqidanExtract(param1:Object) : void;
      
      function onShowInlay() : void;
      
      function onTransferFromCashShopToInventory(param1:int, param2:IItem) : void;
      
      function onLunHuiYan_updateZhuFu(param1:int) : void;
      
      function onUpdateLevelupGift(param1:int) : void;
      
      function onMinxinKillPlayer(param1:int, param2:int, param3:String, param4:String, param5:int) : void;
      
      function onShowUninlay() : void;
      
      function onQuestLoopLevelChange(param1:QuestStatusInfo) : void;
      
      function onFlag_damageFlag(param1:FlagDamageInfo) : void;
      
      function onWarFlag_spawn(param1:WarFlag) : void;
      
      function onFriend_refuseTa(param1:Object) : void;
      
      function onWar3V3_statics_during(param1:War3V3Statics) : void;
      
      function onGetInventoryFull(param1:int) : void;
      
      function onWarWorldCup_popWin() : void;
      
      function onAddInventorySlot(param1:AddInventorySlotInfo) : void;
      
      function onCharSearchResult(param1:int, param2:Array) : void;
      
      function on_showJinShuState(param1:int, param2:int) : void;
      
      function onShowStatusInfo() : void;
      
      function onZhongQiuHuodongGetPrizeResult(param1:int) : void;
      
      function onBanghuiInvitation(param1:Object) : void;
      
      function onPetLevelUp(param1:int, param2:Number) : void;
      
      function onFriend_receiveTaRequest(param1:Object) : void;
      
      function on_muyevsxiao_prizeResult(param1:int) : void;
      
      function onOpenPvp_warfieldStat(param1:int, param2:String, param3:int) : void;
      
      function onPk_updateCandidates(param1:Array) : void;
      
      function onWindowNotice(param1:Object) : void;
      
      function onPk_challengedReport(param1:BattleReportItem) : void;
      
      function onWarFlag_destory(param1:int, param2:int) : void;
      
      function onMonsterAttackInfo(param1:MonsterAttackInfo) : void;
      
      function onStallItemList(param1:int, param2:String, param3:String, param4:Array, param5:Array) : void;
      
      function onPaiHang_hideResult(param1:int, param2:int, param3:Array) : void;
      
      function onCashShopInventory(param1:Array, param2:Int32List) : void;
      
      function onCopy_gianPrizeResult(param1:int, param2:Boolean) : void;
      
      function onPetUpdateStats(param1:int, param2:Number, param3:PetStatItemList) : void;
      
      function onWarPanel_updateGainInfo(param1:int, param2:int, param3:int, param4:int) : void;
      
      function onUpdateQuestStatusPacket(param1:int, param2:int) : void;
      
      function onMuyeBattle_updateFamePoint(param1:int) : void;
      
      function onSecondLevelPassword_Questions(param1:String, param2:String, param3:int) : void;
      
      function onPlayerUpdateLevel(param1:int, param2:int) : void;
      
      function onWarPanel_updateAreaExpRate(param1:int) : void;
      
      function onFlag_updateWarStartTime(param1:int) : void;
      
      function onSecondLevelPassword_modifyPasswordResult(param1:int, param2:int) : void;
      
      function onGloblePaihang_showPaihangList(param1:Array) : void;
      
      function onUpdatePortalStat(param1:int, param2:int, param3:Boolean, param4:String) : void;
      
      function onPartyApplication(param1:PartyCharacter) : void;
      
      function onShowItemGainInChat(param1:ShowItemGainInChatInfo) : void;
      
      function onBuddyListUpdate(param1:BuddyEntryList) : void;
      
      function onChujieHuodong_showChunjieHuodong() : void;
      
      function onDefaultXinfaId(param1:int) : void;
      
      function onBaoXiang_spawn(param1:BaoXiang) : void;
      
      function onMuyeBattle_totalList(param1:Array) : void;
      
      function onShowPartyInfo(param1:PartyStatus) : void;
      
      function onNPCTalkText(param1:NPCTalkText) : void;
      
      function onPetEvulutionUp(param1:CocoPet) : void;
      
      function onChengJiu_updateItem(param1:int, param2:int, param3:Boolean, param4:int) : void;
      
      function onCard_NodeInfo(param1:int, param2:int, param3:Boolean, param4:Boolean, param5:Array) : void;
      
      function onSpawnPet(param1:PetSpawnInfo) : void;
      
      function onShowNotes(param1:Array) : void;
      
      function on_cancelJinShuState(param1:int) : void;
      
      function onRouQuan_updateZhuFu(param1:int) : void;
      
      function onPlayerShopVisitorAdd(param1:VisitorInfo) : void;
      
      function onFriend_receiveTaSkill(param1:int, param2:SkillInfoList) : void;
      
      function onRemoveDropItemOwner(param1:int) : void;
      
      function onDamagePlayer(param1:DamagePlayerInfo) : void;
      
      function onPartyLeave(param1:int, param2:String, param3:PartyStatus) : void;
      
      function onCashShopUpdate(param1:int, param2:int) : void;
      
      function onChengJiu_hideTitle(param1:int) : void;
      
      function onUpdateInventory(param1:Array) : void;
      
      function onOpenPvp_equipCrash(param1:Array) : void;
      
      function onMultiChatForBuddy(param1:String, param2:String, param3:*) : void;
      
      function onForeignPetInfo(param1:CocoPet) : void;
      
      function onHuodong_todayMobs(param1:Array) : void;
      
      function onBackChannel(param1:int) : void;
      
      function onEquipedInfo(param1:ItemList) : void;
      
      function onPlayerShopVisitorLeave(param1:int) : void;
      
      function onPartyChangeLeader(param1:int, param2:int) : void;
      
      function onJieYin_showBuffEffect(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int) : void;
      
      function onSpawnPlayerNPC(param1:PlayerNPCSpawnInfo) : void;
      
      function onBuddyChannelUpdate(param1:int, param2:int) : void;
      
      function onWhisperFindData(param1:WhisperFindData) : void;
      
      function onWar3V3_StartInfo(param1:int) : void;
      
      function onLunHuiYan_stageupResult(param1:int, param2:Boolean) : void;
      
      function onFriend_addTaFail(param1:Object) : void;
      
      function onStorageClearItem(param1:int) : void;
      
      function onUpdateCharLook(param1:CharLookUpdateInfo) : void;
      
      function onPveEnterInfo(param1:Array) : void;
      
      function onShowItemGain(param1:ItemGainInfo) : void;
      
      function onMultiChatForParty(param1:String, param2:String, param3:*) : void;
      
      function onShowCouponRedeemedItem(param1:int) : void;
      
      function onRouQuan_foreignStatus(param1:int, param2:int) : void;
      
      function onUpdateInventorySlot(param1:UpdateInventorySlotInfo) : void;
      
      function onDoubleHealDeny(param1:int) : void;
      
      function onSword_foreignStatus(param1:int, param2:int) : void;
      
      function onClockInfo(param1:ClockInfo) : void;
      
      function onBanghuiMemberApply(param1:Object) : void;
      
      function onBuddyListRequestAdd(param1:BuddyEntry) : void;
      
      function onSecondLevelPassword_passwordReusltFirstTime(param1:int) : void;
      
      function onRemovePet(param1:int, param2:Number, param3:int) : void;
      
      function onSpawnPlayer(param1:SpawnPlayerInfo) : void;
      
      function onRemoveMist(param1:int) : void;
      
      function onMuyeBattle_countDown(param1:int) : void;
      
      function onSpirit_addSpiritItem(param1:CocoSpirit) : void;
      
      function onMonsterCarnivalPartyCp(param1:int, param2:int, param3:int) : void;
      
      function onForeignCharAllskillLevel(param1:int, param2:int) : void;
      
      function onMovePlayerByServer(param1:int, param2:Point) : void;
      
      function onFriend_acceptFriendApply(param1:Object) : void;
      
      function onFriend_removeFriendEntry(param1:Object) : void;
      
      function onLunHuiYan_sorbJingHun(param1:int, param2:int) : void;
      
      function onOpenPvp_flagwarStartUnprotected(param1:int, param2:int) : void;
      
      function onOtherBuddyAddedYou(param1:BuddyEntry) : void;
      
      function onShowPartiesOnMap(param1:Array) : void;
      
      function onMagicAttack(param1:AttackInfo) : void;
      
      function action_updateOneEntry(param1:int, param2:int, param3:int) : void;
      
      function onWar3V3_registerResult(param1:int) : void;
      
      function onUpdateWeeklyGift(param1:Dictionary, param2:int) : void;
      
      function onMaiStatistic(param1:MaiStatistic) : void;
      
      function onVip_updateStatus(param1:Object) : void;
      
      function onVip_sweepResult(param1:Object) : void;
      
      function onVip_pveSweepResult(param1:Object) : void;
      
      function onXieLunYan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void;
      
      function onMoveAndMergeInventoryItem(param1:MoveAndMergeInventoryItemInfo) : void;
      
      function onTradeCocoNutsSet(param1:int, param2:int) : void;
      
      function onLocalPk_beginCountDown(param1:int) : void;
      
      function onBanghuiSummary(param1:Object) : void;
      
      function onTutor_addStudent(param1:Object) : void;
      
      function onMobSkillInfo(param1:MobSkillInfo) : void;
      
      function onUpdateMaiStatus(param1:int, param2:int, param3:int) : void;
      
      function onUpdatePartyMemberStats(param1:PartyMemberStats) : void;
      
      function onJieYin_eatUpResult(param1:int, param2:int) : void;
      
      function onHuoDongPanelInfoList(param1:Array) : void;
      
      function onSpirit_moveSpiritItem(param1:int, param2:int) : void;
      
      function onPk_panelInfo(param1:int, param2:Array, param3:Array, param4:PkCharInfo) : void;
      
      function onOpenPvp_addDefencePlayer(param1:int, param2:int, param3:int) : void;
      
      function onQuestProgessUpdate(param1:int, param2:int, param3:String, param4:Object) : void;
      
      function onPlayerShopItemUpdate(param1:Array) : void;
      
      function onStallAddItem(param1:StallItemInfo) : void;
      
      function onCashSearchGoodList(param1:int, param2:Array) : void;
      
      function onCzHuodong_updateFCStatus(param1:Object) : void;
      
      function onSpirit_updateInventoryLimit(param1:int, param2:int) : void;
      
      function onCopy_updateEnteringStat(param1:int, param2:int, param3:int) : void;
      
      function onItemCooldown(param1:int, param2:int, param3:int) : void;
      
      function onBanghuiDisband(param1:Object) : void;
      
      function onFriend_deleteTaMsg(param1:Object) : void;
      
      function onNPCTalkAcceptDecline(param1:NPCTalkAcceptDecline) : void;
      
      function onBuddyCharNotExist() : void;
      
      function onShowBaoxiangInfo(param1:int, param2:ItemNode, param3:Array, param4:int) : void;
      
      function onCopy_startCopyEffect(param1:int) : void;
      
      function onUpdateEverydayGift(param1:int, param2:int) : void;
      
      function onExchange_updateItemInfo(param1:int, param2:int, param3:int) : void;
      
      function onBanghuiList(param1:int, param2:int, param3:int, param4:Array) : void;
      
      function onLianzhanCount(param1:int) : void;
      
      function onPetRemoveEquip(param1:int, param2:Number, param3:int) : void;
      
      function onCopy_showEnteringStats(param1:int, param2:int, param3:CopyPlayerInfo, param4:Array) : void;
      
      function onSecondLevelPassword_requestModifyPasswordResult(param1:int) : void;
      
      function onReceiveAddFame(param1:String) : void;
      
      function onSkillEffectInfo(param1:SkillEffectInfo) : void;
      
      function onBuffHeCheng_showPanel(param1:Object) : void;
      
      function onUpdateMessengerPlayer(param1:int, param2:CharacterLook, param3:int, param4:String, param5:int) : void;
      
      function onCashUpdtCategoryCapacity(param1:int) : void;
      
      function onUpdateQuestCopyComplets(param1:int, param2:Array) : void;
      
      function onWarBag_removeItem(param1:int) : void;
      
      function onFriend_addFriendApply(param1:Object) : void;
      
      function onSecondLevelPassword_contactResult(param1:int) : void;
      
      function onSkillMacro() : void;
      
      function onWarPanel_updateBangShenQi(param1:int, param2:String) : void;
      
      function on_muyevsxiao_warfieldStat(param1:int) : void;
      
      function onKillMonster(param1:int, param2:int) : void;
      
      function onShowItemChange() : void;
      
      function onMuyeBattle_updatePlayerPoint(param1:int, param2:int, param3:int) : void;
      
      function onBanghuiInfo(param1:Object) : void;
      
      function onTutor_queryTutors(param1:Object) : void;
      
      function onWarBag_moveAndMergeItem(param1:MoveAndMergeInventoryItemInfo) : void;
      
      function onAddBuddyFailure() : void;
      
      function onFriend_requestTaFail(param1:Object) : void;
      
      function onMinxinAskHelp(param1:int, param2:String) : void;
      
      function onXieLunYan_foreignStatus(param1:int, param2:int) : void;
      
      function onWarpCharInfo(param1:int, param2:int, param3:CharacterWarpInfo) : void;
      
      function onShowFameGain(param1:GainInfo) : void;
      
      function onFlag_changeFlagHp(param1:int, param2:int, param3:int) : void;
      
      function onMoveSummon(param1:MoveSummonInfo) : void;
      
      function onShowInventoryStatus(param1:int) : void;
      
      function onPersonMessage(param1:int, param2:Object) : void;
      
      function onSecondLevelPassword_QAConformResultForDelete(param1:int, param2:int) : void;
      
      function onPk_updatePkInfo(param1:PkCharInfo) : void;
      
      function onLocalPk_status(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Array, param7:int, param8:int, param9:int, param10:int) : void;
      
      function onNPCTalkYesNo(param1:NPCTalkYesNo) : void;
      
      function onOpenPvp_stopHangProtected(param1:int) : void;
      
      function onSpawnMonster(param1:MonsterSpawnInfo) : void;
      
      function onKunChongStrength(param1:int, param2:int) : void;
      
      function onWar3V3_showEnteringStats(param1:int, param2:CopyPlayerInfo, param3:Array) : void;
      
      function onLocalPk_matchStat(param1:Boolean) : void;
      
      function onHuodong_activeList(param1:Array) : void;
      
      function onSpirit_npcStatus(param1:Array, param2:int, param3:Boolean, param4:int) : void;
      
      function onSecondLevelPassword_QAResult(param1:int) : void;
      
      function onEquipWashPlusValueResponse(param1:int, param2:int, param3:Array) : void;
      
      function onEquipWashSpecialAttrResponse(param1:int, param2:int, param3:Array, param4:int, param5:int, param6:int) : void;
      
      function onShowForeignEffect(param1:ForeignEffectInfo) : void;
      
      function onMoveMonster(param1:MoveMonsterInfo) : void;
      
      function onEquipPickup(param1:int, param2:Number) : void;
      
      function onRangedAttack(param1:AttackInfo, param2:int, param3:int) : void;
      
      function onEquipStatChanged(param1:EquipStatInfo) : void;
      
      function onOpenPvp_updateMode(param1:int, param2:int) : void;
      
      function onSpawnPlayerShop(param1:int, param2:int, param3:String, param4:int, param5:Boolean) : void;
      
      function onMessengerDeclineNote(param1:String) : void;
      
      function onUpdateCocoNutsStorage(param1:UpdateCocoNutsStorageInfo) : void;
      
      function onPartyFull() : void;
      
      function onCashUpdtGoodInfo(param1:int, param2:CashItemInfo) : void;
      
      function onFriend_findEnemyResult(param1:Object) : void;
      
      function onRemoveItemFromMap(param1:RemoveItemInfo) : void;
      
      function onPartyExpel(param1:int, param2:String, param3:PartyStatus) : void;
      
      function onTutor_removeStudent(param1:Object) : void;
      
      function onUpdateMaiExplodedCount(param1:int, param2:int, param3:int) : void;
      
      function onFangChenmiOnlineSec(param1:int) : void;
      
      function onDenyRequest(param1:String) : void;
      
      function onStorageUpdate(param1:int, param2:Number, param3:Array) : void;
      
      function onWarWorldCup_countDown(param1:int) : void;
      
      function onBanghuiCharOffline(param1:Object) : void;
      
      function onTmpSkillChange(param1:Array) : void;
      
      function onCompleteQuest(param1:int, param2:Number) : void;
      
      function onWarWorldCup_updateCupResults(param1:Array, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onSword_updateZhuFu(param1:int) : void;
      
      function onVip_levelUpdateStatus(param1:Object) : void;
      
      function onVip_sweepClaimResult(param1:Object) : void;
      
      function onBuddyBanListUpdate(param1:BuddyEntryList) : void;
      
      function onShowFudaiWindow() : void;
      
      function onPartyPortal(param1:int, param2:int, param3:Point) : void;
      
      function onChangeChannel(param1:String, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onPlayerHpInfo(param1:int, param2:int, param3:int) : void;
      
      function onGiveForeignBuff(param1:int, param2:CocoBuffStatList, param3:int) : void;
      
      function onShowNpcTriggerPanel(param1:int, param2:int) : void;
      
      function onPetUpdateAllSkills(param1:int, param2:Number, param3:Array) : void;
      
      function onChannelChat(param1:ChannelChatInfo) : void;
      
      function onBanghuiRejectInvitation(param1:Object) : void;
      
      function onFriend_chatWithFriend(param1:Object) : void;
      
      function onTradeConfirmation() : void;
      
      function onCard_levelInfo(param1:int, param2:Array) : void;
      
      function onWarWorldCup_popRule() : void;
      
      function onChatText(param1:ChatTextInfo) : void;
      
      function onLingEquipHeChengResult(param1:int) : void;
      
      function onRenJuKaiGuangResult(param1:int) : void;
      
      function onRenJuHeChengResult(param1:int) : void;
      
      function onUpdateEquipSlot(param1:UpdateEquipSlotInfo) : void;
      
      function onFriend_receiveTaWhenLogin(param1:Object) : void;
      
      function onPetUpdate(param1:CocoPet) : void;
      
      function onZhongQiuHuodong(param1:int) : void;
      
      function onMultiChatForAlliance(param1:String, param2:String, param3:*) : void;
      
      function onBossEnvInfo(param1:BossEnvInfo) : void;
      
      function onOpenPvp_warfieldEnterCardEffect(param1:int, param2:Boolean) : void;
      
      function onChargeUrlParams(param1:Object) : void;
      
      function onShowCannotToMe() : void;
      
      function onCancelMonsterStatus(param1:int, param2:Array) : void;
      
      function onOpenPvp_stopProtected(param1:int) : void;
      
      function onSkillBack(param1:int) : void;
      
      function onLocalPk_result(param1:Boolean, param2:int, param3:int) : void;
      
      function onFriend_receiveFlower(param1:Object) : void;
      
      function onTradeChat(param1:int, param2:String, param3:String, param4:*) : void;
      
      function onLockUI(param1:int) : void;
      
      function onDropInventoryItem(param1:DropInventoryItemInfo) : void;
      
      function onPetIniList(param1:int, param2:Array) : void;
      
      function onBangHuiBoss_updateTime(param1:int, param2:int, param3:int, param4:Array) : void;
      
      function onBanghuiShopData(param1:Object) : void;
      
      function onCopy_startSingleMode(param1:int, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onXiuLianAction(param1:int, param2:Object) : void;
      
      function onOpenPvp_startProtected(param1:int, param2:String, param3:int, param4:int) : void;
      
      function onTutor_charInfo(param1:CharacterFullInfo, param2:CharXieOnlineInfo) : void;
      
      function onEventStatus(param1:EventStatus) : void;
      
      function onLocalPk_shutDown(param1:int) : void;
      
      function onReactorHit(param1:ReactorInfo) : void;
      
      function onMonsterCarnivalDied(param1:int, param2:String, param3:int) : void;
      
      function onIpFavorable() : void;
      
      function onUpdateForeignStats(param1:int, param2:CocoStatItemList) : void;
      
      function onRouQuan_updateStatus(param1:int, param2:int) : void;
      
      function onNPCTalkMessage(param1:NPCTalkMessage) : void;
      
      function onCzHuodong_updateData(param1:Object) : void;
      
      function onPetCreate(param1:CocoPet) : void;
      
      function onApplyMonsterStatus(param1:int, param2:CocoBuffStatList, param3:int) : void;
      
      function onSpawnSpecialMapobject(param1:SpawnSpecialMapobjectInfo) : void;
      
      function onLunHuiYan_updateZhuFuStatus(param1:int, param2:int, param3:int, param4:int) : void;
      
      function onLingEquipLingHuaResult(param1:int, param2:Array) : void;
      
      function onLingFaceListResult(param1:Array, param2:Array) : void;
      
      function onLingChangeFaceResult(param1:int, param2:int) : void;
      
      function onLingChangeColorResult(param1:int, param2:int) : void;
      
      function onTutor_refuseTutor(param1:Object) : void;
      
      function onOpenSecretShop(param1:SecretShopInfo) : void;
      
      function onMultiChatForGuild(param1:String, param2:String, param3:*) : void;
      
      function onExchange_allList(param1:Array) : void;
      
      function onEnlargeStorageResult(param1:int, param2:int) : void;
      
      function onConfirmShopTransaction(param1:ShopConfirmInfo) : void;
      
      function onUpdatePartyName(param1:int, param2:String) : void;
      
      function onDropInventoryItemUpdate(param1:DropInventoryItemUpdateInfo) : void;
      
      function onCashCategoryGoodList(param1:int, param2:Array) : void;
      
      function onBanghuiContriList(param1:Object) : void;
      
      function onInviteToMessenger(param1:String, param2:int) : void;
      
      function onWarWorldCup_getInvicible(param1:int) : void;
      
      function onShowZqGain(param1:GainInfo) : void;
      
      function onMinxinInvicible(param1:int) : void;
      
      function onMaiDelayExplode(param1:int, param2:int, param3:Boolean) : void;
      
      function onItemCooldownCancel(param1:int, param2:int) : void;
      
      function onSpawnMist(param1:MistSpawnInfo) : void;
      
      function onBanghuiContriResult(param1:Object) : void;
      
      function onBanghuiContriValue(param1:Object) : void;
      
      function onCashMoneyInfo(param1:MoneyInfo) : void;
      
      function onSpirit_removeSpiritItem(param1:int) : void;
      
      function onNinja3v3_snapshot(param1:Object) : void;
      
      function onNinja3v3_queueState(param1:int, param2:int, param3:String) : void;
      
      function onNinja3v3_rewardResult(param1:int, param2:int) : void;
      
      function onNinja3v3_matchCountdown(param1:int) : void;
      
      function onNinja3v3_battleStart(param1:Object) : void;
      
      function onNinja3v3_battleUpdate(param1:Object) : void;
      
      function onNinja3v3_battleResult(param1:Object) : void;
      
      function onNinja3v3_flags(param1:Array) : void;
      
      function onNinja3v3_flagUpdate(param1:int, param2:int) : void;
      
      function onNinja3v3_challenge(param1:int, param2:String, param3:String, param4:String, param5:int) : void;
      
      function onNinja3v3_rankings(param1:Object) : void;
      
      function onNinja3v3_bracket(param1:Object) : void;
   }
}

